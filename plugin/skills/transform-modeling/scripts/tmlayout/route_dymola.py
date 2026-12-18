"""Routing by Dymola (the fallback when Node is not available).

Dymola's ModelManagement.Structure.AST.Connections.SetConnectionRoute routes one connect
line of a loaded class from its components' placements, and works headless
(`dymola -nowindow`). Here: a copy of the class, renamed `<Name>__tmroute` and given the
placed scene's Placements, is added to its own package in Dymola's memory (setClassText,
so relative class names resolve as in the original); checkModel instantiates it (without
that, SetConnectionRoute returns true but leaves the points at zero); each wanted line is
routed; getClassText returns the routed text and the Line points are read from it. Dymola
loads the model's own file (openModel, with the libraries) but never saves it; only the
renamed copy is edited, in memory. No Dymola option is changed.
"""
from __future__ import annotations

import copy
import os
import re
import shutil
import signal
import subprocess
import time

from . import motext as mt
from .route import routable
from .writeback import build_text

TIMEOUT_S = 280
SUFFIX = "__tmroute"
_PT = re.compile(r"\{\s*([-+0-9.eE]+)\s*,\s*([-+0-9.eE]+)\s*\}")


def _run(exe, script, work):
    log = os.path.join(work, "tm_route_dymola.out")
    cmd = ([shutil.which("nice"), "-n", "10"] if shutil.which("nice") else []) + [exe, "-nowindow", script]
    with open(log, "w") as out:
        p = subprocess.Popen(cmd, cwd=work, stdout=out, stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL,
                             start_new_session=True)
        t0 = time.perf_counter()
        try:
            p.wait(timeout=TIMEOUT_S)
        except subprocess.TimeoutExpired:
            os.killpg(p.pid, signal.SIGKILL)  # only the process group started here
            p.wait()
            raise RuntimeError(f"Dymola routing timed out after {time.perf_counter() - t0:.0f} s")


def route_with_dymola(scene, only, path, libs, files, work, exe="dymola"):
    """Returns (scene with routed lines, note). only: connection indices (None: all)."""
    if not shutil.which(exe):
        raise RuntimeError(f"Dymola ({exe}) not found")
    os.makedirs(work, exist_ok=True)
    model = scene["model"]
    text = mt.read_text(path)
    placed_text, _, _ = build_text(scene, text, conns=set(), extent=False)
    node = mt.find_class(placed_text, model)
    if node.name_span is None or node.end_name is None:
        raise RuntimeError("class header not understood")
    cls = placed_text[node.start:node.stop]
    new_name = node.name + SUFFIX
    off = node.start
    (a, b), (c, d) = node.name_span, node.end_name
    cls = cls[:a - off] + new_name + cls[b - off:c - off] + new_name + cls[d - off:]
    pkg = model.rsplit(".", 1)[0] if "." in model else ""
    full = f"{pkg}.{new_name}" if pkg else new_name
    out_mo = os.path.join(work, new_name + ".routed.mo")
    status = os.path.join(work, "tm_route_status.txt")
    for p in (out_mo, status):
        if os.path.exists(p):
            os.remove(p)
    ks = [k for k in range(len(scene["connections"])) if (only is None or k in only) and routable(scene, k)]
    raw = {}  # Dymola wants the connector references as the connect clause spells them
    for t in node.connects:
        raw.setdefault((t.a, t.b), tuple(t.raw))
        raw.setdefault((t.b, t.a), tuple(t.raw[::-1]))
    lines = [f'openModel({mt_str(p)}, changeDirectory=false);' for p in libs + files]
    lines.append(f'okSet := setClassText("{pkg}", {mo_literal(cls)});')
    lines.append(f'okCheck := checkModel("{full}");')
    for k in ks:
        cn = scene["connections"][k]
        ra, rb = raw.get((cn["from"], cn["to"]), (cn["from"], cn["to"]))
        lines.append(f'ok{k} := ModelManagement.Structure.AST.Connections.SetConnectionRoute('
                     f'"{full}", "{ra}", "{rb}");')
        lines.append(f'Modelica.Utilities.Streams.print("{k} " + String(ok{k}), {mt_str(status)});')
    lines.append(f'routed := getClassText("{full}", includeAnnotations=true);')
    lines.append(f'Modelica.Utilities.Streams.print(routed, {mt_str(out_mo)});')
    lines.append(f'Modelica.Utilities.Streams.print("set " + String(okSet) + " check " + String(okCheck), '
                 f'{mt_str(status)});')
    lines.append("exit();")
    script = os.path.join(work, "tm_route.mos")
    with open(script, "w") as f:
        f.write("\n".join(lines) + "\n")
    _run(exe, script, work)
    if not os.path.exists(out_mo) or not mt.read_text(out_mo).strip():
        raise RuntimeError("Dymola returned no routed class (see tm_route_status.txt in " + work + ")")
    saved = mt.read_text(out_mo)
    snode = mt.find_class(saved, new_name)
    got = {}
    for t in snode.connects:
        if not t.ann:
            continue
        its = mt.items(saved, t.ann.open + 1, t.ann.close)
        ln = mt.find_item(its, "Line")
        if not ln or ln.args_open is None:
            continue
        sub = mt.items(saved, ln.args_open + 1, ln.args_close)
        p = mt.find_item(sub, "points")
        if not p:
            continue
        pts = [[float(x), float(y)] for x, y in _PT.findall(saved[p.s:p.e])]
        got[(t.a, t.b)] = pts
        got.setdefault((t.b, t.a), pts[::-1])
    new = copy.deepcopy(scene)
    n = 0
    for k in ks:
        cn = new["connections"][k]
        pts = got.get((cn["from"], cn["to"]))
        if pts and len(pts) >= 2:
            cn["points"], cn["has_line"], cn["smooth"], cn["routed"] = pts, True, "None", True
            n += 1
    return new, f"Dymola SetConnectionRoute ({n} of {len(ks)} lines routed)"


def mo_literal(text):
    """A Modelica string literal holding text."""
    return '"' + text.replace("\\", "\\\\").replace('"', '\\"').replace("\r", "").replace("\n", "\\n") + '"'


def mt_str(p):
    return '"' + p.replace("\\", "/").replace('"', '\\"') + '"'
