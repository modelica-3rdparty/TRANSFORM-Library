#!/usr/bin/env python3
"""Translate or simulate a Modelica model in Dymola or OpenModelica and
print a short report.

    tm_run.py check|simulate MODEL [--library DIR] [--extra DIR ...]
              [--tool dymola|om] [--stop-time T] [--work DIR] [--timeout S]
              [--dymola EXE] [--omc EXE]

check     translate only: did it translate, and the first errors.
simulate  translate and run with the model's own experiment annotation
          (StartTime, StopTime, Interval / __Dymola_NumberOfIntervals,
          Tolerance, __Dymola_Algorithm), or --stop-time; report the last
          time reached against the stop time and the first run-time warnings.

The library is the TRANSFORM package folder (or a folder holding it), from
--library or $TRANSFORM_LIBRARY. --extra loads another package (a folder with
package.mo, or a .mo file), e.g. your own scratch package; repeatable.
OpenModelica loads a library many times faster from a native Linux disk than
from a Windows drive mounted in WSL (/mnt/...): give it a copy there.

Dymola is run as `dymola -nowindow script.mos`; omc as `omc script.mos`.
Executables come from --dymola / --omc or PATH. The work folder defaults to
$TM_WORK/<model>-<tool>-<time>-<pid>, else ~/.cache/transform-modeling/runs/...

Exit codes: 0 reached the stop time and the tool reported success (check:
translated), 1 translation failed, 2 simulation stopped before the stop time
or the tool reported the run failed, 3 setup error (tool, library or model
file not found; the tool never loaded the script; no readable stop time),
4 timed out (--timeout; the report says whether in translation or
simulation), 5 internal error in this script.
"""

from __future__ import annotations

import argparse
import datetime as _dt
import glob
import os
import re
import shutil
import signal
import struct
import subprocess
import sys
import time
import traceback

sys.dont_write_bytecode = True  # keep the skill folder free of __pycache__
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tm_class import find_library, lookup, make_roots, own_body  # noqa: E402
from tm_index import experiment_of  # noqa: E402

EXIT_OK, EXIT_TRANSLATE, EXIT_EARLY, EXIT_SETUP, EXIT_TIMEOUT, EXIT_INTERNAL = 0, 1, 2, 3, 4, 5
MAX_ERRORS, MAX_WARNINGS = 10, 5
RESULT = "tm_result"  # result file stem in the work folder


class SetupError(Exception):
    pass


# --------------------------------------------------------------------------
# Result file: last time in a Dymola-format MAT v4 file (Dymola and OpenModelica)
# --------------------------------------------------------------------------

_ELSIZE = {0: 8, 1: 4, 2: 4, 3: 2, 4: 2, 5: 1}
_ELFMT = {0: "d", 1: "f", 2: "i", 3: "h", 4: "H", 5: "B"}


def _mat4_matrices(fh):
    """Yield (name, type, mrows, ncols, data offset) for each matrix."""
    while True:
        head = fh.read(20)
        if len(head) < 20:
            return
        typ, mrows, ncols, imagf, namlen = struct.unpack("<5i", head)
        if typ > 9999 or typ < 0:
            typ, mrows, ncols, imagf, namlen = struct.unpack(">5i", head)
        name = fh.read(namlen).rstrip(b"\0").decode("latin-1")
        prec = (typ // 10) % 10
        off = fh.tell()
        size = mrows * ncols * _ELSIZE.get(prec, 8) * (2 if imagf else 1)
        yield name, typ, mrows, ncols, off
        fh.seek(off + size)


def last_time(path: str):
    """Time of the last stored point, or None (no file, no points)."""
    try:
        with open(path, "rb") as fh:
            trans = True
            for name, typ, mrows, ncols, off in _mat4_matrices(fh):
                prec = (typ // 10) % 10
                el, fmt = _ELSIZE.get(prec, 8), _ELFMT.get(prec, "d")
                endian = ">" if typ >= 1000 else "<"
                if name == "Aclass":
                    fh.seek(off)
                    raw = fh.read(mrows * ncols * el)
                    vals = struct.unpack(f"{endian}{mrows * ncols}{fmt}", raw)
                    rows = ["".join(chr(int(vals[c * mrows + r])) for c in range(ncols))
                            for r in range(mrows)]
                    trans = not (len(rows) > 3 and rows[3].strip().startswith("binNormal"))
                elif name == "data_2":
                    if trans:  # mrows = variables, ncols = time points
                        nvar, nt = mrows, ncols
                        pos = off + (nt - 1) * nvar * el
                    else:
                        nt = mrows
                        pos = off + (nt - 1) * el
                    if nt < 1:
                        return None
                    fh.seek(pos)
                    return struct.unpack(endian + fmt, fh.read(el))[0]
    except (OSError, struct.error):
        return None
    return None


# --------------------------------------------------------------------------
# Experiment settings
# --------------------------------------------------------------------------


def model_experiment(roots, model: str):
    """(experiment dict or None, model file path or None)."""
    root, found, _, _ = lookup(roots, model)
    if found is None:
        return None, None
    pf = root.parsed_for(found)
    if found.short:  # `model A = B(...) "..." annotation(experiment(...));`
        return experiment_of(pf.masked[found.body_start:found.end],
                             pf.text[found.body_start:found.end]), found.file
    body_t = pf.text[found.body_start:found.body_end]
    return experiment_of(own_body(pf, found), body_t), found.file


_NUMERIC_KEYS = ("StartTime", "StopTime", "Interval", "Tolerance",
                 "__Dymola_NumberOfIntervals", "NumberOfIntervals")


def settings(exp: dict | None, stop_override: float | None, tool: str) -> dict:
    """The settings passed to the tool, and where each came from."""
    exp = exp or {}
    for key in _NUMERIC_KEYS:
        if key in exp and not isinstance(exp[key], float):
            if key == "StopTime" and stop_override is not None:
                continue
            # never fall back to a default for a value that is there but
            # unreadable: a wrong stop time makes a wrong exit code
            raise SetupError(f"experiment annotation: {key}={exp[key]!s} is not a plain number; "
                             "write a number there" + (" or pass --stop-time" if key == "StopTime" else ""))

    def num(key, default=None):
        v = exp.get(key)
        return float(v) if isinstance(v, float) else default

    s = {"source": "the model's experiment annotation" if exp else "tool defaults"}
    s["start"] = num("StartTime", 0.0)
    if stop_override is not None:
        s["stop"] = float(stop_override)
        s["source"] = "--stop-time" + (" and the experiment annotation" if exp else "")
    elif num("StopTime") is not None:
        s["stop"] = num("StopTime")
    elif exp:
        s["stop"] = 1.0  # Modelica's default when the annotation omits StopTime
        s["source"] += " (no StopTime: Modelica default 1)"
    else:
        raise SetupError("the model has no experiment annotation; pass --stop-time")
    s["interval"] = num("Interval")
    n = num("__Dymola_NumberOfIntervals", num("NumberOfIntervals"))
    s["intervals"] = int(n) if n else None
    if s["interval"] is None and s["intervals"] is None:
        s["intervals"] = 500
    tol = num("Tolerance")
    s["tolerance"] = tol if tol is not None else (1e-4 if tool == "dymola" else 1e-6)
    s["tolerance_default"] = tol is None
    alg = exp.get("__Dymola_Algorithm")
    if tool == "dymola":
        s["method"] = alg if isinstance(alg, str) and alg else "Dassl"
    else:
        s["method"] = "dassl"
        s["method_note"] = f" (Dymola algorithm {alg} not used)" if isinstance(alg, str) and alg else ""
    return s


def describe_settings(s: dict) -> str:
    parts = [f"StartTime={s['start']:g}", f"StopTime={s['stop']:g}"]
    if s["interval"] is not None:
        parts.append(f"Interval={s['interval']:g}")
    else:
        parts.append(f"NumberOfIntervals={s['intervals']}")
    parts.append(f"Tolerance={s['tolerance']:g}{' (tool default)' if s['tolerance_default'] else ''}")
    parts.append(f"method={s['method']}{s.get('method_note', '')}")
    return " ".join(parts) + f"  [from {s['source']}]"


# --------------------------------------------------------------------------
# Process
# --------------------------------------------------------------------------


def run_tool(cmd: list[str], cwd: str, log_path: str, timeout: float):
    """Run cmd in its own process group; kill that group on timeout.
    Returns (return code or None on timeout, seconds)."""
    t0 = time.perf_counter()
    with open(log_path, "w", encoding="utf-8", errors="replace") as out:
        try:
            proc = subprocess.Popen(cmd, cwd=cwd, stdout=out, stderr=subprocess.STDOUT,
                                    stdin=subprocess.DEVNULL, start_new_session=True)
        except OSError as exc:
            raise SetupError(f"cannot start {cmd[0]}: {exc.strerror or exc}")
        try:
            rc = proc.wait(timeout=timeout)
        except subprocess.TimeoutExpired:
            _kill_group(proc)
            rc = None
        except KeyboardInterrupt:
            _kill_group(proc)
            raise
    return rc, time.perf_counter() - t0


def _kill_group(proc) -> None:
    for sig in (signal.SIGTERM, signal.SIGKILL):
        try:
            os.killpg(proc.pid, sig)  # only the group this call started
        except ProcessLookupError:
            break
        try:
            proc.wait(timeout=10)
            break
        except subprocess.TimeoutExpired:
            continue


def read(path: str) -> str:
    try:
        with open(path, encoding="utf-8", errors="replace") as fh:
            return fh.read()
    except OSError:
        return ""


def mo_str(path: str) -> str:
    return '"' + path.replace("\\", "/").replace('"', '\\"') + '"'


def fmt_num(x: float) -> str:
    return repr(float(x))


def condense(msg: str, width: int = 400) -> str:
    msg = " ".join(msg.split())
    return msg if len(msg) <= width else msg[: width - 3] + "..."


# --------------------------------------------------------------------------
# Dymola
# --------------------------------------------------------------------------

DYMOLA_FLAG = "Advanced.TranslationInCommandLog"


def dymola_setup_files() -> list[str]:
    return glob.glob(os.path.expanduser("~/.dassaultsystemes/dymola/*/setup.dymx"))


# setup.dymx keeps the saved global flags as <global-flag name="..." value="..."/>; it also
# keeps the command history, where old `...TranslationInCommandLog := true;` lines stay
# after the flag is reset, so only the global-flag entry counts
_FLAG_ENTRY = re.compile(r"<global-flag\b[^>]*>")
_ATTR = re.compile(r'(\w+)\s*=\s*"([^"]*)"')


def flag_set_in(text: str) -> bool:
    """True when a setup.dymx text saves the log flag (Advanced.[UI.]TranslationInCommandLog)
    as a global flag with a value other than false."""
    for el in _FLAG_ENTRY.findall(text):
        at = dict(_ATTR.findall(el))
        if at.get("name", "").split(".")[-1] == "TranslationInCommandLog" and \
                at.get("value", "").strip().lower() != "false":
            return True
    return False


def dymola_flag_left(files: list[str] | None = None) -> list[str]:
    """The setup files (default: the user's) whose saved global flags leave the log flag on."""
    return [f for f in (dymola_setup_files() if files is None else files) if flag_set_in(read(f))]


def dymola_reset(exe: str, work: str) -> str:
    """If a run left the log flag in setup.dymx (Dymola saves global flags on
    exit), run a one-line script that sets it back to false."""
    if not dymola_flag_left():
        return "ok (not left in setup.dymx)"
    script = os.path.join(work, "tm_reset.mos")
    with open(script, "w", encoding="utf-8") as fh:
        fh.write(f"{DYMOLA_FLAG} := false;\nexit();\n")
    run_tool([exe, "-nowindow", script], work, os.path.join(work, "tm_reset.out"), 120)
    left = dymola_flag_left()
    return "reset by a second Dymola run" if not left else \
        f"STILL SET in {', '.join(left)}: run `{DYMOLA_FLAG} := false; exit();` in Dymola"


def dymola_script(model, lib_pkg, extras, work, mode, s) -> str:
    status = mo_str(os.path.join(work, "tm_status.txt"))
    w = lambda what: f"Modelica.Utilities.Streams.print({what}, {status});"  # noqa: E731
    lines = [
        "// written by tm_run.py",
        f"{DYMOLA_FLAG} := true;",
        f"cd({mo_str(work)});",
    ]
    for i, pkg in enumerate([lib_pkg] + extras):
        if pkg:
            lines.append(f"okLoad{i} := openModel({mo_str(pkg)}, changeDirectory=false);")
            lines.append(w(f'"load {i} " + String(okLoad{i})'))
    lines.append(f'okT := translateModel("{model}");')
    lines.append(w('"translate " + String(okT)'))
    if mode == "simulate":
        args = [f'"{model}"', f"startTime={fmt_num(s['start'])}", f"stopTime={fmt_num(s['stop'])}"]
        if s["interval"] is not None:
            args += ["numberOfIntervals=0", f"outputInterval={fmt_num(s['interval'])}"]
        else:
            args.append(f"numberOfIntervals={s['intervals']}")
        args += [f"tolerance={fmt_num(s['tolerance'])}", f'method="{s["method"]}"',
                 f'resultFile="{RESULT}"']
        lines += ["if okT then",
                  f"  okS := simulateModel({', '.join(args)});",
                  "  " + w('"simulate " + String(okS)'),
                  "end if;"]
    lines += [
        f"savelog({mo_str(os.path.join(work, 'tm_dymola_log.txt'))});",
        f"{DYMOLA_FLAG} := false;",
        "exit();",
    ]
    return "\n".join(lines) + "\n"


_DY_FILE = re.compile(r"^File:\s*(.*?),\s*line\s*(\d+)")
_DY_ERR_START = re.compile(r"^\s*(Error|ERROR)\b:?\s*(.*)$")
_DY_STOP = re.compile(r"^\s*(Warning:|Error:|ERROR:|Translation of|Check of|Errors? |Failed to|Declaring variable|"
                      r"Modelica\.Utilities|okT|okS|okLoad|=\s*(true|false)|translateModel|"
                      r"simulateModel|openModel|savelog|cd\(|\S+ := )")


def dymola_errors(log: str) -> list[str]:
    """Error blocks of the command log, each condensed to one line with the
    file / class lines that belong to it."""
    out: list[str] = []
    lines = log.splitlines()
    i = 0
    while i < len(lines):
        m = _DY_ERR_START.match(lines[i])
        if not m:
            i += 1
            continue
        block = [m.group(2)]
        i += 1
        while i < len(lines) and lines[i].strip() and not _DY_STOP.match(lines[i]):
            block.append(lines[i].strip())
            i += 1
        where = ""
        kept = []
        for b in block:
            fm = _DY_FILE.match(b)
            if fm and not where:
                where = f" ({os.path.basename(fm.group(1))}:{fm.group(2)})"
            elif b:
                kept.append(b)
        text = condense(" ".join(kept) + where)
        if text and text not in out:
            out.append(text)
    return out


_DS_END = re.compile(r'Integration terminated (successfully|before reaching "StopTime") at T = ([-+0-9.eE]+)')
_DS_EVENT = re.compile(r"^(Warning|Error): The following (?:error )?was detected at time: ?([-+0-9.eE]*)")


def dslog_events(text: str, kind: str = "Warning", asserts: bool | None = None) -> list[str]:
    """Run-time messages from dslog.txt: time, message, head of the function stack.
    asserts: None all, True only 'The following error was detected' (Dymola
    writes a violated assert as a Warning of that form), False all but those."""
    out = []
    lines = text.splitlines()
    for i, line in enumerate(lines):
        m = _DS_EVENT.match(line.strip())
        if not m or m.group(1) != kind:
            continue
        if asserts is not None and ("error was detected" in m.group(0)) != asserts:
            continue
        msg, stack, j = [], [], i + 1
        while j < len(lines) and not lines[j].strip().startswith("The stack of functions is"):
            if _DS_EVENT.match(lines[j].strip()) or lines[j].startswith("Integration") or \
                    lines[j].strip().startswith(("...", "ERROR:", "Error message from")):
                break
            if lines[j].strip():
                msg.append(lines[j].strip())
            j += 1
        if j < len(lines) and lines[j].strip().startswith("The stack of functions is"):
            j += 1
            frames = []
            while j < len(lines) and lines[j].strip() and not _DS_EVENT.match(lines[j].strip()):
                frames.append(lines[j].strip())
                j += 1
            # the innermost function, and the first frame naming a model
            # variable, e.g. boilingcurve_p(downcomer.mediums[10].sat.psat)
            stack = frames[:1] + [f for f in frames[1:] if "(" in f][:1]
        entry = f"t={m.group(2)}: {condense(' '.join(msg), 300)}"
        if stack:
            entry += f"  [stack: {' <- '.join(stack)}]"
        out.append(entry)
    return out


def dslog_errors(text: str) -> list[str]:
    """Error lines of a failed run (initialization, solver), condensed; the
    assert that stopped it first (Dymola writes it as a Warning)."""
    out = dslog_events(text, "Error") + dslog_events(text, "Warning", asserts=True)
    for i, line in enumerate(text.splitlines()):
        s = line.strip()
        if (s.startswith(("Error:", "ERROR:")) and not _DS_EVENT.match(s)) or \
                s.startswith(("Integration terminated before", "Simulation terminated", "Failed to")):
            out.append(condense(s, 300))
    seen, uniq = set(), []
    for e in out:
        if e not in seen:
            seen.add(e)
            uniq.append(e)
    return uniq


def run_dymola(a, model, lib_pkg, extras, work, s, report) -> int:
    exe = a.dymola or shutil.which("dymola")
    if not exe:
        raise SetupError("dymola not found on PATH; pass --dymola EXE")
    script = os.path.join(work, "tm_run.mos")
    with open(script, "w", encoding="utf-8") as fh:
        fh.write(dymola_script(model, lib_pkg, extras, work, a.mode, s))
    out_path = os.path.join(work, "tm_tool_output.txt")
    rc, secs = run_tool([exe, "-nowindow", script], work, out_path, a.timeout)
    timed_out = rc is None
    report.append(f"tool run: {secs:.0f} s" + (" (TIMED OUT, killed)" if timed_out else ""))
    status = [ln.split() for ln in read(os.path.join(work, "tm_status.txt")).splitlines() if ln.strip()]
    st = {ln[0]: ln[-1] for ln in status}
    if not timed_out and not any(ln[0] == "load" for ln in status):
        # the script's first status line is written right after openModel:
        # without it Dymola never ran the script (not Dymola, no licence, crash)
        raise SetupError(f"{exe} never ran the script (no 'load' line in tm_status.txt); "
                         f"check it is Dymola and starts with -nowindow; its output: {out_path}")
    report.append(f"dymola flags: {dymola_reset(exe, work)}")
    log = read(os.path.join(work, "tm_dymola_log.txt"))
    for ln in status:
        if ln[0] == "load" and ln[-1] != "true":
            if lib_pkg and ln[1] == "0":
                raise SetupError(f"Dymola could not load the library {lib_pkg} (openModel returned false)")
            report.append(f"SETUP: openModel failed for package {ln[1]} (0 = the library, then --extra in order)")
    translated = st.get("translate") == "true"
    errors = dymola_errors(log)
    report.insert(0, f"translated: {'yes' if translated else 'no'}")
    if not translated:
        if timed_out:
            report.append(f"TIMED OUT while loading or translating after {secs:.0f} s; "
                          f"raise --timeout (was {a.timeout:g} s)")
            if errors:
                _list(report, "errors", errors, MAX_ERRORS)
            return EXIT_TIMEOUT
        _list(report, "errors", errors, MAX_ERRORS)
        if not errors:
            report.append("no error text found; see " + os.path.join(work, "tm_dymola_log.txt"))
        return EXIT_TRANSLATE
    if errors:
        _list(report, "translation messages", errors, MAX_ERRORS)
    if a.mode == "check":
        if timed_out:
            report.append(f"TIMED OUT after translating; raise --timeout (was {a.timeout:g} s)")
            return EXIT_TIMEOUT
        return EXIT_OK
    dslog = read(os.path.join(work, "dslog.txt"))
    t_res = last_time(os.path.join(work, RESULT + ".mat"))
    ends = [float(m.group(2)) for m in _DS_END.finditer(dslog)]
    t_end = t_res if t_res is not None else (ends[-1] if ends else None)
    report.append("experiment: " + describe_settings(s))
    sim = st.get("simulate")  # "true" / "false" / None (never reported)
    tool_failed = sim == "false" or bool(re.search(r"\bFAILED\b", dslog))
    if timed_out:
        known = [(t, src) for t, src in ((t_res, "result file"), (ends[-1] if ends else None, "dslog.txt"))
                 if t is not None]
        last = max(known) if known else None
        report.append(f"TIMED OUT while simulating after {secs:.0f} s; last time reached: "
                      + (f"{last[0]:g} (from {last[1]})" if last else "unknown")
                      + f" of stop time {s['stop']:g}; raise --timeout (was {a.timeout:g} s)")
        code = EXIT_TIMEOUT
    else:
        code = _stop_report(report, t_end, s["stop"])
        if code == EXIT_OK and tool_failed:
            report.append("tool verdict: Dymola reported the simulation FAILED")
            code = EXIT_EARLY
        elif code == EXIT_OK and sim is None:
            report.append("tool verdict: Dymola never reported a simulation result")
            code = EXIT_EARLY
    _list(report, "run-time warnings",
          dslog_events(dslog, asserts=False if (tool_failed or code != EXIT_OK) else None), MAX_WARNINGS)
    if code != EXIT_OK:
        _list(report, "run errors", dslog_errors(dslog), MAX_ERRORS)
    report.append(f"result: {os.path.join(work, RESULT + '.mat')}")
    return code


# --------------------------------------------------------------------------
# OpenModelica
# --------------------------------------------------------------------------


def om_script(model, lib_pkg, extras, work, mode, s) -> str:
    lines = ["// written by tm_run.py", "loadModel(Modelica); getErrorString();"]
    for i, pkg in enumerate([lib_pkg] + extras):
        if pkg:
            lines.append(f'print("TM_LOAD {i} " + String(loadFile({mo_str(pkg)})) + "\\n");')
            lines.append('print("TM_LOADERR " + getErrorString() + "TM_END\\n");')
    lines.append(f"cd({mo_str(work)});")
    if mode == "check":
        lines.append(f'print("TM_TRANSLATE " + String(translateModel({model}, fileNamePrefix="{RESULT}")) + "\\n");')
        lines.append('print("TM_ERR " + getErrorString() + "TM_END\\n");')
    else:
        n = s["intervals"]
        if n is None:
            n = max(1, int(round((s["stop"] - s["start"]) / s["interval"])))
        args = [model, f"startTime={fmt_num(s['start'])}", f"stopTime={fmt_num(s['stop'])}",
                f"numberOfIntervals={n}", f"tolerance={fmt_num(s['tolerance'])}",
                f'method="{s["method"]}"', 'outputFormat="mat"', f'fileNamePrefix="{RESULT}"']
        # bare call: omc echoes the SimulationResult record (read back below)
        lines.append(f"simulate({', '.join(args)});")
        lines.append('print("TM_ERR " + getErrorString() + "TM_END\\n");')
    return "\n".join(lines) + "\n"


_OM_MSG = re.compile(r"^(?:\[([^\]]*)\]\s*)?(Error|Warning|Notification):\s*(.*)$")


def om_messages(text: str, kinds=("Error",)) -> list[str]:
    """omc's error-string messages: '[file:line:col-...] Error: text', the
    continuation lines folded in; the file part shortened to name:line."""
    out = []
    cur = None
    for line in text.splitlines():
        m = _OM_MSG.match(line.strip())
        if m:
            if cur:
                out.append(cur)
            cur = None
            if m.group(2) in kinds:
                where = ""
                if m.group(1):
                    loc = m.group(1).split(":")
                    where = f" ({os.path.basename(loc[0])}:{loc[1]})" if len(loc) > 1 else ""
                cur = m.group(3).strip() + where
        elif cur is not None and line.strip():
            cur += " " + line.strip()
    if cur:
        out.append(cur)
    seen, uniq = set(), []
    for e in out:
        e = condense(e)
        if e not in seen:
            seen.add(e)
            uniq.append(e)
    return uniq


def _between(text: str, tag: str) -> list[str]:
    return re.findall(re.escape(tag) + r" (.*?)TM_END", text, re.S)


_OM_LOG = re.compile(r"^(LOG_\w+|assert\w*|stdout|\w+)\s*\|\s*(\w+)\s*\|\s*(.*)$")
_OM_LOC = re.compile(r"\[([^\]]*?):(\d+):[^\]]*\]\s*")


def om_log_entries(messages: str) -> list[tuple[str, str, str]]:
    """Simulation-executable messages as (tag, level, text): a
    'LOG_X | level | text' line with its '|  | |  | ...' continuation lines."""
    out: list[list[str]] = []
    for line in messages.splitlines():
        st = line.strip()
        m = _OM_LOG.match(st)
        if m and not st.startswith("|"):
            out.append([m.group(1), m.group(2), m.group(3).strip()])
        elif out and st.startswith("|"):
            out[-1][2] += " " + st.strip("| ").strip()
    entries = []
    for tag, level, text in out:
        loc = _OM_LOC.search(text)
        if loc:  # '[/path/file.mo:6:3-6:30:writable] msg' -> 'msg (file.mo:6)'
            text = _OM_LOC.sub("", text) + f" ({os.path.basename(loc.group(1))}:{loc.group(2)})"
        entries.append((tag, level, condense(text, 300)))
    return entries


def om_runtime(messages: str, which: str) -> list[str]:
    """'warning': warnings and assertion reports; 'error': errors, preceded by
    the last assertion report (the one that stopped the run, if any)."""
    entries = om_log_entries(messages)
    asserts = [t for tag, lvl, t in entries if tag == "LOG_ASSERT" and lvl != "error"]
    if which == "warning":
        items = [t for tag, lvl, t in entries
                 if lvl == "warning" or (tag == "LOG_ASSERT" and lvl != "error")]
    else:
        items = [t for _, lvl, t in entries if lvl == "error"]
        if items and asserts:
            items = [asserts[-1]] + items
    seen, uniq = set(), []
    for e in items:
        if e not in seen:
            seen.add(e)
            uniq.append(e)
    return uniq


def run_om(a, model, lib_pkg, extras, work, s, report) -> int:
    exe = a.omc or shutil.which("omc")
    if not exe:
        raise SetupError("omc not found on PATH; pass --omc EXE")
    if lib_pkg and lib_pkg.startswith("/mnt/"):
        report.append("note: the library is on /mnt/...; OpenModelica loads it many times "
                      "faster from a copy on the Linux disk")
    script = os.path.join(work, "tm_run.mos")
    with open(script, "w", encoding="utf-8") as fh:
        fh.write(om_script(model, lib_pkg, extras, work, a.mode, s))
    out_path = os.path.join(work, "tm_tool_output.txt")
    rc, secs = run_tool([exe, script], work, out_path, a.timeout)
    timed_out = rc is None
    report.append(f"tool run: {secs:.0f} s" + (" (TIMED OUT, killed)" if timed_out else ""))
    out = read(out_path)
    loads = list(re.finditer(r"TM_LOAD (\d+) (\w+)", out))
    if not loads and not timed_out:
        # the first TM_LOAD line is printed right after loadFile: without it
        # omc never ran the script
        raise SetupError(f"{exe} never ran the script (no TM_LOAD line in its output); "
                         f"check it is omc; its output: {out_path}")
    for m in loads:
        if m.group(2) != "true":
            load_errs = om_messages("\n".join(_between(out, "TM_LOADERR")))[:5]
            if lib_pkg and m.group(1) == "0":
                raise SetupError(f"OpenModelica could not load the library {lib_pkg}"
                                 + (": " + "; ".join(load_errs) if load_errs else ""))
            report.append(f"SETUP: loadFile failed for package {m.group(1)}")
            for e in load_errs:
                report.append(f"  {e}")
    err_text = "\n".join(_between(out, "TM_ERR"))
    mm = re.search(r'^\s*messages = "((?:[^"\\]|\\.)*)"', out, re.M)
    msgs = mm.group(1).replace('\\"', '"').replace("\\\\", "\\") if mm else ""
    rf = re.search(r'^\s*resultFile = "((?:[^"\\]|\\.)*)"', out, re.M)
    errors = om_messages(err_text)
    if a.mode == "check":
        m = re.search(r"TM_TRANSLATE (\w+)", out)
        translated = bool(m and m.group(1) == "true")
    else:
        translated = os.path.exists(os.path.join(work, RESULT)) or \
            os.path.exists(os.path.join(work, RESULT + ".exe"))
    report.insert(0, f"translated: {'yes' if translated else 'no'}")
    if not translated:
        if timed_out:
            report.append(f"TIMED OUT while loading or translating after {secs:.0f} s; "
                          f"raise --timeout (was {a.timeout:g} s)")
            if errors:
                _list(report, "errors", errors, MAX_ERRORS)
            return EXIT_TIMEOUT
        _list(report, "errors", errors or [condense(msgs)] if (errors or msgs.strip()) else [],
              MAX_ERRORS)
        if not errors and not msgs.strip():
            report.append("no error text found; see " + out_path)
        return EXIT_TRANSLATE
    if a.mode == "check":
        if errors:
            _list(report, "translation messages", errors, MAX_ERRORS)
        if timed_out:
            report.append(f"TIMED OUT after translating; raise --timeout (was {a.timeout:g} s)")
            return EXIT_TIMEOUT
        return EXIT_OK
    t_end = last_time(os.path.join(work, RESULT + "_res.mat"))
    report.append("experiment: " + describe_settings(s))
    # omc's own verdict: an empty resultFile or "Simulation execution failed"
    # means the run failed even when the result file reaches the stop time
    # (e.g. an assert in the terminal section)
    failed_line = next((ln.strip() for ln in msgs.splitlines() if "Simulation execution failed" in ln), "")
    tool_failed = bool(failed_line) or (rf is not None and not rf.group(1).strip())
    if timed_out:
        report.append(f"TIMED OUT while simulating after {secs:.0f} s; last time reached: "
                      + (f"{t_end:g} (from result file)" if t_end is not None else "unknown")
                      + f" of stop time {s['stop']:g}; raise --timeout (was {a.timeout:g} s)")
        code = EXIT_TIMEOUT
    else:
        code = _stop_report(report, t_end, s["stop"])
        if code == EXIT_OK and tool_failed:
            report.append("tool verdict: OpenModelica reported the simulation FAILED")
            code = EXIT_EARLY
        elif code == EXIT_OK and rf is None:
            report.append("tool verdict: omc never printed a simulation result")
            code = EXIT_EARLY
    _list(report, "run-time warnings", om_runtime(msgs, "warning"), MAX_WARNINGS)
    if code != EXIT_OK:
        _list(report, "run errors", om_runtime(msgs, "error") + ([failed_line] if failed_line else [])
              + errors, MAX_ERRORS)
    report.append(f"result: {os.path.join(work, RESULT + '_res.mat')}")
    return code


# --------------------------------------------------------------------------
# Report helpers and main
# --------------------------------------------------------------------------


def _list(report, title, items, limit):
    if not items:
        report.append(f"{title}: none")
        return
    more = f" (first {limit} of {len(items)})" if len(items) > limit else ""
    report.append(f"{title}{more}:")
    for i, it in enumerate(items[:limit], 1):
        report.append(f"  {i}. {it}")


def _stop_report(report, t_end, stop) -> int:
    if t_end is None:
        report.append(f"last time: none (no result points) of stop time {stop:g}")
        return EXIT_EARLY
    reached = t_end >= stop - 1e-6 * max(1.0, abs(stop))
    report.append(f"last time: {t_end:g} of stop time {stop:g} -> "
                  f"{'reached stop time' if reached else 'STOPPED EARLY'}")
    return EXIT_OK if reached else EXIT_EARLY


def package_file(path: str) -> str:
    path = os.path.abspath(os.path.expanduser(path))
    if os.path.isdir(path):
        pkg = os.path.join(path, "package.mo")
        if not os.path.isfile(pkg):
            raise SetupError(f"{path} has no package.mo")
        return pkg
    if not os.path.isfile(path):
        raise SetupError(f"{path} not found")
    return path


def default_work(model: str, tool: str) -> str:
    base = os.environ.get("TM_WORK") or os.path.expanduser("~/.cache/transform-modeling/runs")
    stamp = _dt.datetime.now().strftime("%Y%m%d-%H%M%S")
    # the PID keeps two runs started in the same second apart
    return os.path.join(base, f"{model.rsplit('.', 1)[-1]}-{tool}-{stamp}-{os.getpid()}")


# files a run reads back; removed first so a stale one is never reported
_RUN_FILES = ["tm_status.txt", "tm_dymola_log.txt", "tm_tool_output.txt", "dslog.txt",
              RESULT + ".mat", RESULT + "_res.mat", RESULT, RESULT + ".exe"]


class _Parser(argparse.ArgumentParser):
    def error(self, message):  # argparse's own exit code, 2, means "stopped early" here
        self.print_usage(sys.stderr)
        print(f"SETUP ERROR: {message}\nRESULT: setup error (exit {EXIT_SETUP})")
        sys.exit(EXIT_SETUP)


def main(argv=None) -> int:
    try:
        return _main(argv)
    except KeyboardInterrupt:
        print("RESULT: interrupted (exit 130)")
        return 130
    except Exception:  # a bug here must not look like a model result (0/1/2)
        traceback.print_exc()
        print(f"RESULT: internal error in tm_run.py (exit {EXIT_INTERNAL})")
        return EXIT_INTERNAL


def _main(argv=None) -> int:
    ap = _Parser(description="Translate or simulate a model; print a short report.")
    ap.add_argument("mode", choices=["check", "simulate"])
    ap.add_argument("model", help="full class name, e.g. TRANSFORM.Fluid.Pipes.Examples.GenericPipe_Tests.nParallel_FlowBoundary")
    ap.add_argument("--library", help="TRANSFORM package folder (default: $TRANSFORM_LIBRARY)")
    ap.add_argument("--extra", action="append", default=[], help="another package to load (folder or .mo); repeatable")
    ap.add_argument("--tool", choices=["dymola", "om"], default="dymola")
    ap.add_argument("--stop-time", type=float, help="override the experiment annotation's StopTime")
    ap.add_argument("--work", help="work folder (default: under $TM_WORK or ~/.cache/transform-modeling/runs)")
    ap.add_argument("--timeout", type=float, default=600, help="seconds before the tool is killed (default 600)")
    ap.add_argument("--dymola", help="Dymola executable (default: dymola on PATH)")
    ap.add_argument("--omc", help="omc executable (default: omc on PATH)")
    a = ap.parse_args(argv)

    head = f"tm_run {a.mode} {a.model} ({'Dymola' if a.tool == 'dymola' else 'OpenModelica'})"
    report: list[str] = []
    try:
        lib = find_library(a.library)
        if lib is None and not a.extra:
            raise SetupError("no library: pass --library DIR or set TRANSFORM_LIBRARY")
        lib_pkg = package_file(lib) if lib else None
        extras = [package_file(e) for e in a.extra]
        try:
            roots = make_roots(lib, a.extra)
        except (OSError, ValueError) as exc:
            raise SetupError(str(exc))
        exp, mfile = model_experiment(roots, a.model)
        if mfile is None and a.model.split(".")[0] in {r.name for r in roots}:
            raise SetupError(f"{a.model} not found in the loaded packages; check it with tm_class.py")
        if a.mode == "simulate" and mfile is None and a.stop_time is None:
            raise SetupError(f"{a.model} is outside the loaded packages, so its experiment "
                             "annotation cannot be read; pass --stop-time")
        s = settings(exp, a.stop_time, a.tool) if a.mode == "simulate" else None
        work = os.path.abspath(os.path.expanduser(a.work or default_work(a.model, a.tool)))
        os.makedirs(work, exist_ok=True)
        for f in _RUN_FILES:
            try:
                os.remove(os.path.join(work, f))
            except OSError:
                pass
        if a.tool == "dymola":
            code = run_dymola(a, a.model, lib_pkg, extras, work, s, report)
        else:
            code = run_om(a, a.model, lib_pkg, extras, work, s, report)
    except SetupError as exc:
        print(head)
        for line in report:
            print(line)
        print(f"SETUP ERROR: {exc}")
        print(f"RESULT: setup error (exit {EXIT_SETUP})")
        return EXIT_SETUP
    print(head)
    for line in report:
        print(line)
    print(f"work dir: {work}")
    early = "SIMULATION FAILED (the tool says so)" if any(
        ln.startswith("tool verdict:") for ln in report) else "SIMULATION STOPPED EARLY"
    verdict = {EXIT_OK: "OK", EXIT_TRANSLATE: "TRANSLATION FAILED", EXIT_EARLY: early,
               EXIT_TIMEOUT: "TIMED OUT"}[code]
    print(f"RESULT: {verdict} (exit {code})")
    return code


if __name__ == "__main__":
    sys.exit(main())
