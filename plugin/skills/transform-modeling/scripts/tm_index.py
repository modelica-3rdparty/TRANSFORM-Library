#!/usr/bin/env python3
"""Build and search an index of the TRANSFORM example models.

    tm_index.py build  [--library DIR] [--test-spec FILE] [--om-skips FILE]
                       [--check-names FILE] [--out FILE]
    tm_index.py search TEXT [--index FILE] [--limit N]

build: one record per example model, i.e. a non-partial class under any
package named `Examples` that has an `experiment` annotation, or that has
none but has a stored Dymola baseline (it is tested; its stop time is the
Modelica default 1 s and its record says so in stop_time_note). A record holds
the class path, its description string, the component types it declares at
top level (resolved to full names where the scanner can), the experiment
settings, and the tools it is known to pass in. The tools come from the
DSTF test list: a test whose baseline is stored for a backend passes there;
an OpenModelica `skip` mark in test_spec.json (or a name in --om-skips) makes
it "Dymola only". --check-names FILE (one class name per line, # comments)
makes build exit 1 if any named class is missing from the library.

search: ranks records by how well TEXT's words match the class name,
description and component types. All words must match somewhere; if no
record matches them all, records matching any word are shown.

Index file: --out / --index, else $TM_INDEX, else
~/.cache/transform-modeling/examples_index.json.

Exit codes: 0 ok, 1 a --check-names class is missing (build) or no hits
(search), 3 setup error.
"""

from __future__ import annotations

import argparse
import datetime as _dt
import hashlib
import json
import os
import re
import sys

sys.dont_write_bytecode = True  # keep the skill folder free of __pycache__
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tm_class import Root, find_library, own_body, string_at  # noqa: E402

EXIT_OK, EXIT_FAIL, EXIT_SETUP = 0, 1, 3

BUILTIN_TYPES = {"Real", "Integer", "Boolean", "String"}
ELEMENT_PREFIXES = {
    "public", "protected", "final", "inner", "outer", "replaceable", "redeclare",
    "each", "discrete", "input", "output", "flow", "stream",
}
SECTION_RE = re.compile(r"\b(?:initial\s+)?(?:equation|algorithm)\b")
IMPORT_RE = re.compile(r"^\s*import\s+(?:([A-Za-z_]\w*)\s*=\s*)?([\w.]+?)(\.\*)?\s*$")


def default_index_path() -> str:
    return os.environ.get("TM_INDEX") or os.path.expanduser(
        "~/.cache/transform-modeling/examples_index.json")


# --------------------------------------------------------------------------
# Experiment annotation
# --------------------------------------------------------------------------

EXPERIMENT_RE = re.compile(r"\bexperiment\s*\(")
_NUM_EXPR_RE = re.compile(r"^[0-9eE.+\-*/() ]+$")


def _number(expr: str):
    expr = expr.strip()
    if _NUM_EXPR_RE.match(expr):
        try:
            return float(eval(expr, {"__builtins__": {}}, {}))  # digits and + - * / only
        except Exception:
            pass
    return expr  # leave a non-literal as text


def experiment_of(masked_body: str, text_body: str) -> dict | None:
    """Parse the last experiment(...) annotation in a class's own body.
    Keys keep their annotation spelling (StopTime, Interval, Tolerance,
    __Dymola_NumberOfIntervals, __Dymola_Algorithm, ...)."""
    hits = list(EXPERIMENT_RE.finditer(masked_body))
    if not hits:
        return None
    start = hits[-1].end()
    depth, j = 1, start
    while j < len(masked_body) and depth:
        if masked_body[j] == "(":
            depth += 1
        elif masked_body[j] == ")":
            depth -= 1
        j += 1
    inner_m = masked_body[start:j - 1]
    inner_t = text_body[start:j - 1]
    out: dict = {}
    # split on top-level commas
    depth, last = 0, 0
    pieces = []
    for i, ch in enumerate(inner_m):
        if ch in "([{":
            depth += 1
        elif ch in ")]}":
            depth -= 1
        elif ch == "," and depth == 0:
            pieces.append((last, i))
            last = i + 1
    pieces.append((last, len(inner_m)))
    for a, b in pieces:
        piece_m, piece_t = inner_m[a:b], inner_t[a:b]
        if "=" not in piece_m:
            continue
        k = piece_m.index("=")
        key = piece_m[:k].strip()
        # read the value from the masked text, so a trailing comment
        # (`StopTime=10 // seconds`) is not part of it; only a string's
        # contents come from the raw text
        val_m = piece_m[k + 1:].strip()
        if val_m.startswith('"') and val_m.endswith('"'):
            q = piece_m.index('"', k + 1)
            out[key] = string_at(piece_t, q)
        else:
            out[key] = _number(val_m)
    return out


# --------------------------------------------------------------------------
# Component declarations (top level of a class)
# --------------------------------------------------------------------------


def _split_statements(masked: str) -> list[str]:
    out, depth, last = [], 0, 0
    for i, ch in enumerate(masked):
        if ch in "([{":
            depth += 1
        elif ch in ")]}":
            depth -= 1
        elif ch == ";" and depth == 0:
            out.append(masked[last:i])
            last = i + 1
    return out


def declarations(masked_body: str):
    """Yield ('import', alias, target) and ('component', type, name) for the
    declaration section of a class body (before equation/algorithm)."""
    m = SECTION_RE.search(masked_body)
    decl = masked_body[: m.start()] if m else masked_body
    for stmt in _split_statements(decl):
        s = " ".join(stmt.split())
        if not s:
            continue
        im = IMPORT_RE.match(s)
        if im:
            alias, target, star = im.groups()
            if not star:
                yield ("import", alias or target.rsplit(".", 1)[-1], target)
            continue
        words = s.split(" ")
        while words and words[0] in ELEMENT_PREFIXES:
            words.pop(0)
        if not words or words[0] in ("parameter", "constant", "extends", "annotation", "import"):
            continue
        typ = words[0]
        if not re.fullmatch(r"[A-Za-z_][\w.]*", typ) or typ in BUILTIN_TYPES:
            continue
        name = words[1] if len(words) > 1 else ""
        name = re.match(r"[A-Za-z_]\w*", name)
        if name:
            yield ("component", typ, name.group(0))


# --------------------------------------------------------------------------
# Build
# --------------------------------------------------------------------------


def baseline_code(model: str) -> str:
    """DSTF names a baseline file ref_<first 12 hex of sha256(model id)>.json."""
    return hashlib.sha256(model.encode()).hexdigest()[:12]


def load_tests(test_spec: str | None, om_skips: str | None):
    """(set of backends per model via stored baselines, OM skip reasons,
    whether baselines were found at all)."""
    skips: dict[str, str] = {}
    baselines: dict[str, set] = {}
    found_any = False
    if test_spec:
        with open(test_spec, encoding="utf-8") as fh:
            spec = json.load(fh)
        for t in spec.get("tests", []):
            om = (t.get("backends") or {}).get("OpenModelica") or {}
            if om.get("skip"):
                skips[t["model"]] = str(om["skip"])
        ref_root = os.path.dirname(os.path.abspath(test_spec))
        for backend in sorted(os.listdir(ref_root)):
            bdir = os.path.join(ref_root, backend)
            if not os.path.isdir(bdir):
                continue
            codes = set()
            for osdir in os.listdir(bdir):
                full = os.path.join(bdir, osdir)
                if os.path.isdir(full):
                    codes.update(f[4:-5] for f in os.listdir(full)
                                 if f.startswith("ref_") and f.endswith(".json"))
            if codes:
                baselines[backend] = codes
                found_any = True
    if om_skips:
        with open(om_skips, encoding="utf-8") as fh:
            for line in fh:
                name, _, why = line.partition("#")
                name = name.strip()
                if name:
                    skips.setdefault(name, why.strip() or "listed in --om-skips")
    return baselines, skips, found_any


def tools_for(model: str, baselines: dict, skips: dict, have_baselines: bool) -> str:
    code = baseline_code(model)
    passing = [b for b in sorted(baselines) if code in baselines[b]]
    if model in skips:
        return "Dymola only"
    if not have_baselines:
        return "unknown"
    if not passing:
        return "not tested"
    return " + ".join(passing)


def resolve_type(name: str, scope: str, imports: dict, names: set) -> str:
    """Modelica-style lookup of a type name from inside class `scope`."""
    head, _, rest = name.partition(".")
    parts = scope.split(".")
    while parts:
        if ".".join(parts + [head]) in names:
            return ".".join(parts + [name])
        parts.pop()
    if head in imports:
        return imports[head] + ("." + rest if rest else "")
    return name


def build(args) -> int:
    lib = find_library(args.library)
    if lib is None:
        print("SETUP ERROR: no library. Pass --library DIR or set TRANSFORM_LIBRARY.")
        return EXIT_SETUP
    try:
        root = Root(lib)
        baselines, skips, have_baselines = load_tests(args.test_spec, args.om_skips)
    except (OSError, ValueError) as exc:
        print(f"SETUP ERROR: {exc}")
        return EXIT_SETUP

    catalog = {}
    for pf, cls in root.walk():
        catalog[cls.name] = (pf, cls)
    names = set(catalog)

    # imports declared by each class (TRANSFORM declares SI etc. at the top)
    imports_of: dict[str, dict] = {}
    for name, (pf, cls) in catalog.items():
        if cls.short:
            continue
        body = own_body(pf, cls)
        imp = {alias: target for kind, alias, target in declarations(body) if kind == "import"}
        if imp:
            imports_of[name] = imp

    records = []
    for name, (pf, cls) in sorted(catalog.items()):
        segs = name.split(".")
        if "Examples" not in segs[:-1] or cls.short or cls.partial or cls.kind == "package":
            continue
        body_m = own_body(pf, cls)
        body_t = pf.text[cls.body_start:cls.body_end]
        exp = experiment_of(body_m, body_t)
        stop_note = ""
        if exp is None:
            # a tested example without the annotation still runs (to the
            # Modelica default stop time, 1 s); index it and say so
            if baseline_code(name) not in baselines.get("Dymola", ()):
                continue
            exp = {}
            stop_note = "no experiment annotation: Modelica default 1 s"
        scope_imports: dict = {}
        for i in range(1, len(segs) + 1):
            scope_imports.update(imports_of.get(".".join(segs[:i]), {}))
        comps = []
        for kind, typ, _ in declarations(body_m):
            if kind != "component":
                continue
            full = resolve_type(typ, name, scope_imports, names)
            if full.startswith(("Modelica.Units.", "TRANSFORM.Units.", "Modelica.SIunits.")):
                continue
            if full not in comps:
                comps.append(full)
        records.append({
            "class": name,
            "description": cls.description,
            "file": os.path.relpath(cls.file, os.path.dirname(root.path)).replace(os.sep, "/"),
            "line": cls.line,
            "components": comps,
            # Modelica's default StopTime is 1
            "stop_time": exp.get("StopTime", exp.get("stopTime", 1.0)),
            "stop_time_note": stop_note,
            "experiment": exp,
            "tools": tools_for(name, baselines, skips, have_baselines),
            "om_skip_reason": skips.get(name, ""),
        })

    out = args.out or default_index_path()
    os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
    meta = {
        "built": _dt.datetime.now(_dt.timezone.utc).isoformat(timespec="seconds"),
        "library_version": _library_version(root),
        "classes_scanned": len(catalog),
        "records": len(records),
        "test_spec": bool(args.test_spec),
    }
    with open(out, "w", encoding="utf-8") as fh:
        json.dump({"meta": meta, "records": records}, fh, indent=1)
    by_tools: dict[str, int] = {}
    for r in records:
        by_tools[r["tools"]] = by_tools.get(r["tools"], 0) + 1
    print(f"wrote {len(records)} example records ({len(catalog)} classes scanned) to {out}")
    print("  tools: " + ", ".join(f"{k}: {v}" for k, v in sorted(by_tools.items())))

    if args.check_names:
        missing = []
        with open(args.check_names, encoding="utf-8") as fh:
            for line in fh:
                n = line.split("#", 1)[0].strip()
                if n and n not in names:
                    missing.append(n)
        if missing:
            print(f"MISSING {len(missing)} named class(es) from --check-names:")
            for n in missing:
                print(f"  {n}")
            return EXIT_FAIL
        print("  check-names: all named classes exist")
    return EXIT_OK


def _library_version(root: Root) -> str:
    pf = root.parsed_for(root.cls)
    m = re.search(r'\bversion\s*=\s*"([^"]*)"', pf.text)
    return m.group(1) if m else ""


# --------------------------------------------------------------------------
# Search
# --------------------------------------------------------------------------


def _words(s: str) -> list[str]:
    # split CamelCase and snake_case so "pressurizer" finds Pressurizer_withWall
    s = re.sub(r"([a-z0-9])([A-Z])", r"\1 \2", s)
    return [w for w in re.split(r"[^A-Za-z0-9]+", s.lower()) if w]


def score(rec: dict, terms: list[str]) -> tuple[int, int]:
    """(number of terms matched, weighted score)."""
    last = rec["class"].rsplit(".", 1)[-1].lower()
    path = rec["class"].lower()
    desc = rec["description"].lower()
    comps = " ".join(rec["components"]).lower()
    matched, total = 0, 0
    for t in terms:
        s = 0
        if t in last:
            s += 6
        elif t in path:
            s += 3
        if t in desc:
            s += 2
        if t in comps:
            s += 1 + min(comps.count(t), 3)
        if s:
            matched += 1
        total += s
    return matched, total


def search(args) -> int:
    path = args.index or default_index_path()
    try:
        with open(path, encoding="utf-8") as fh:
            data = json.load(fh)
    except OSError:
        print(f"SETUP ERROR: no index at {path}; run `tm_index.py build` first.")
        return EXIT_SETUP
    terms = [t.lower() for t in args.text.split() if t.strip()]
    scored = [(score(r, terms), r) for r in data["records"]]
    full = [(s, r) for s, r in scored if s[0] == len(terms)]
    partial = False
    if not full:
        full = [(s, r) for s, r in scored if s[0] > 0]
        partial = True
    full.sort(key=lambda x: (-x[0][0], -x[0][1], x[1]["class"]))
    if not full:
        print(f"no example matches {args.text!r}")
        return EXIT_FAIL
    note = " (no record matches every word; showing partial matches)" if partial else ""
    print(f"{len(full)} match(es) for {args.text!r}{note}; showing {min(len(full), args.limit)}")
    for (_, sc), r in full[: args.limit]:
        st = r["stop_time"]
        st = f"{st:g}" if isinstance(st, float) else (st if st is not None else "?")
        note = f" ({r['stop_time_note']})" if r.get("stop_time_note") else ""
        print(f"\n{r['class']}  [stop {st} s{note}; {r['tools']}]")
        if r["description"]:
            print(f"  {r['description']}")
        comps = [c for c in r["components"] if not c.startswith("Modelica.Blocks.")] or r["components"]
        if comps:
            shown = ", ".join(comps[:8]) + (f", ... (+{len(comps) - 8})" if len(comps) > 8 else "")
            print(f"  uses: {shown}")
        print(f"  file: {r['file']}:{r['line']}")
    return EXIT_OK


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description="Index and search TRANSFORM example models.")
    sub = ap.add_subparsers(dest="cmd", required=True)
    b = sub.add_parser("build", help="scan the library and write the index")
    b.add_argument("--library", help="TRANSFORM package folder (default: $TRANSFORM_LIBRARY)")
    b.add_argument("--test-spec", help="DSTF test_spec.json; baselines are looked for beside it")
    b.add_argument("--om-skips", help="extra OpenModelica skips: one class per line, '# reason' optional")
    b.add_argument("--check-names", help="file of class names that must exist (one per line)")
    b.add_argument("--out", help="index file to write")
    s = sub.add_parser("search", help="search the index")
    s.add_argument("text")
    s.add_argument("--index", help="index file to read")
    s.add_argument("--limit", type=int, default=10)
    args = ap.parse_args(argv)
    return build(args) if args.cmd == "build" else search(args)


if __name__ == "__main__":
    sys.exit(main())
