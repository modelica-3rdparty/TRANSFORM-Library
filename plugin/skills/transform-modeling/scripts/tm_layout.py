#!/usr/bin/env python3
"""Lay out a Modelica model's diagram: read its geometry, place components from a
relation hints file, route the lines, score the result, and write the annotations into
the .mo file (annotation text only).

    tm_layout.py extract MODEL            [-o SCENE.json]
    tm_layout.py score SCENE.json|MODEL   [--json OUT] [--pitch P]
    tm_layout.py hints-template MODEL     [-o HINTS.json]
    tm_layout.py place MODEL --hints H.json [-o PLACED.json] [--router auto|node|dymola|none]
                                          [--render BASE] [--apply [--allow-hard]] [--relayout]
                                          [--pitch P]
    tm_layout.py apply PLACED.json        [--file X.mo] [-o OUT.mo] [--relayout]
    tm_layout.py extend MODEL [--hints H.json] [--file X.mo] [-o OUT.mo] [--dry-run] [--repair-ends]
                              [--free NAME,...] [--allow-hard] [--pitch P]
    tm_layout.py render SCENE.json|MODEL  [-o BASE] [--problems]

Common: --library DIR (TRANSFORM folder; default $TRANSFORM_LIBRARY), --extra PATH (another
package folder or .mo file to load, e.g. the file holding MODEL; repeatable), --omc EXE.

MODEL is a full class name; omc (OpenModelica) reads its geometry (getModelInstance).
The model's own inputs go on the left edge of the diagram and its outputs on the right
(`place`; `extend` for new ones only), ordered as what they connect to; an "edge" hint
changes that.
`place` puts every component's centre on a crossing of the --pitch grid (default 20, the
default 20 x 20 icon; 0 turns it off; an even number up to 100); `extend` only the
components it places (new and --free ones), never one already placed. The model's own
inputs and outputs on their edge are on the grid along the edge only: across it the border
rule places them (MSL's convention). `score` counts centres off that grid
(off_grid_centres, soft; edge connectors along the edge only). Line points stay on the
2-unit grid.
`place` and `apply` refuse a model that already has a layout unless --relayout is given;
`place --apply` writes nothing while hard problems remain unless --allow-hard is given;
`extend` writes nothing that adds a hard problem the drawing did not have unless
--allow-hard is given, and never when the hard-problem count rises.
`extend` keeps every placed component and existing line and places only the new
components; a line whose end is off its connector is reported, and re-routed only with
--repair-ends. `extend --free a,b` places the named components again (as if new) with their
lines, keeping everything else. `place` and `extend` list every hard problem and every
connection left without a Line, by name. `apply` and `extend` write nothing unless the text outside annotations is
byte-identical, the other annotation content is kept, omc loads the new text and reads it
back to the same scores, and omc's checkModel passes.

Routing: libavoid-js through Node (installed on first use into
~/.cache/transform-modeling/node, or $TM_LAYOUT_NODE); without Node, Dymola's
SetConnectionRoute; without either, components are placed and lines left unrouted.

Exit codes: 0 done (place/score: no hard problem), 1 hard problems remain or a check
refused the write, 2 refused (the model already has a layout; use extend or --relayout),
3 setup error (omc, library, model or file not found; a hints file that is not a JSON
object; a JSON file that is not a scene), 5 internal error.
"""
from __future__ import annotations

import argparse
import json
import os
import shutil
import sys
import traceback

sys.dont_write_bytecode = True  # keep the skill folder free of __pycache__
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from tm_class import find_library  # noqa: E402
from tmlayout import motext as mt  # noqa: E402
from tmlayout import route  # noqa: E402
from tmlayout.extract import ToolError, find_omc, get_instance, scene_from_instance, summary_text  # noqa: E402
from tmlayout.hints import template  # noqa: E402
from tmlayout.place import extend as extend_scene, fill_colors, place as place_scene, set_extent  # noqa: E402
from tmlayout.place import PITCH, unknown_end_reason  # noqa: E402
from tmlayout.render import render  # noqa: E402
from tmlayout.score import HARD, MISSING_LINE_COST, SOFT, extend_cost, problem_key, report_text, score_scene  # noqa: E402
from tmlayout.score import soft_score  # noqa: E402
from tmlayout.writeback import build_text, unwritable_lines, verify  # noqa: E402

EXIT_OK, EXIT_HARD, EXIT_REFUSED, EXIT_SETUP, EXIT_INTERNAL = 0, 1, 2, 3, 5


class SetupError(Exception):
    pass


def cache_dir() -> str:
    d = os.environ.get("TM_LAYOUT_CACHE") or os.path.expanduser("~/.cache/transform-modeling/layout")
    os.makedirs(d, exist_ok=True)
    return d


def work_dir(a, model: str) -> str:
    if a.work:
        w = os.path.abspath(os.path.expanduser(a.work))
        os.makedirs(w, exist_ok=True)
        return w
    d = os.path.join(cache_dir(), f"{model.rsplit('.', 1)[-1]}-{os.getpid()}")
    os.makedirs(d, exist_ok=True)
    return d


def libs_files(a):
    lib = find_library(a.library)
    if a.library and lib is None:
        raise SetupError(f"--library {a.library}: no TRANSFORM package.mo there")
    libs = [os.path.join(lib, "package.mo")] if lib else []
    files = []
    for e in a.extra:
        p = os.path.abspath(os.path.expanduser(e))
        if os.path.isdir(p):
            p = os.path.join(p, "package.mo")
        if not os.path.isfile(p):
            raise SetupError(f"--extra {e}: not found")
        files.append(p)
    if not libs and not files:
        raise SetupError("nothing to load: pass --library DIR (or set TRANSFORM_LIBRARY) and/or --extra FILE")
    return libs, files


def load_json(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def load_hints(path):
    """A hints file: a JSON object. Empty, unreadable or another JSON type is a setup error."""
    with open(path, encoding="utf-8") as f:
        txt = f.read()
    if not txt.strip():
        raise SetupError(f"hints file {path} is empty (start from `hints-template`)")
    try:
        h = json.loads(txt)
    except json.JSONDecodeError as ex:
        raise SetupError(f"hints file {path} is not valid JSON: {ex}")
    if not isinstance(h, dict):
        raise SetupError(f"hints file {path} must hold a JSON object, not {type(h).__name__}")
    if isinstance(h.get("hints"), dict):
        h = h["hints"]
    return h


def save_json(obj, path):
    os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(obj, f, indent=1)


SCENE_KEYS = ("model", "diagram", "components", "connectors", "connections")


def load_scene(path):
    """A scene JSON (extract, place -o, extend --scene-out); anything else is a setup error."""
    try:
        s = load_json(path)
    except json.JSONDecodeError as ex:
        raise SetupError(f"{path} is not valid JSON: {ex}")
    if not isinstance(s, dict) or any(k not in s for k in SCENE_KEYS):
        what = ("a list (a `score --json` output is a list of score results)" if isinstance(s, list)
                else f"a JSON {type(s).__name__}" if not isinstance(s, dict)
                else "an object without " + ", ".join(k for k in SCENE_KEYS if k not in s))
        raise SetupError(f"{path} is not a scene: it is {what}. Pass a scene from `extract -o`, "
                         "`place -o` or `extend --scene-out`, or a model name")
    return s


def get_scene(a, arg):
    """A scene from a .json file, or extracted from a model name with omc."""
    if arg.endswith(".json") and os.path.isfile(arg):
        return load_scene(arg), None
    libs, files = libs_files(a)
    omc = find_omc(a.omc)
    work = work_dir(a, arg)
    inst, msgs, _ = get_instance(arg, libs, files, work, omc)
    scene = scene_from_instance(inst, arg)
    scene["omc_messages"] = msgs[:4000]
    if not a.work:
        shutil.rmtree(work, ignore_errors=True)
    return scene, (libs, files, omc)


def default_out(model, suffix):
    return os.path.join(cache_dir(), f"{model}.{suffix}")


def scored(a, scene):
    """score_scene with the command's --pitch (commands without one: the default)."""
    p = getattr(a, "pitch", None)
    return score_scene(scene, None if p is None else {"pitch": p})


def metrics_line(m):
    return (f"hard={m['hard']} (" + " ".join(f"{k}={m[k]}" for k in HARD) + f") no_line={m['no_line']} | "
            + " ".join(f"{k}={m[k]}" for k in SOFT) + f" soft_score={soft_score(m)}")


def line_reason(scene, k, unwritable=None):
    """Why connection k has no Line after this run. unwritable: {index: why} from
    writeback.unwritable_lines."""
    cn = scene["connections"][k]
    lay = scene.get("layout") or {}
    kept = lay.get("kept") or {}
    if str(k) in kept:
        return kept[str(k)]
    if k in (unwritable or {}):
        return unwritable[k]
    if cn.get("inherited_from"):
        return f"declared in {cn['inherited_from']} without a Line; left to the base class"
    if k in set(lay.get("skipped_connections") or []):
        return unknown_end_reason(scene, k)
    if str(lay.get("router_note", "")).startswith("lines not routed"):
        return "not routed: no router (tools draw it straight)"
    if str(k) in (lay.get("routed") or {}) or lay.get("mode") == "place":
        return "the router returned no route"
    return "not routed"


def print_problems(a, scene, metrics, unwritable=None):
    """Every hard problem and every connection without a Line, by name (not only totals)."""
    probs = scored(a, scene)["problems"]
    hard = [p for p in probs if p["kind"] in HARD]
    print(f"hard problems ({len(hard)}):" if hard else "hard problems: none")
    for p in hard:
        print(f"  {p['kind']:<12} {p['where']}: {p['detail']}")
    bare = [k for k, cn in enumerate(scene["connections"]) if not cn.get("has_line") or not cn.get("points")]
    print(f"connections without a Line ({len(bare)}):" if bare else "connections without a Line: none")
    for k in bare:
        cn = scene["connections"][k]
        print(f"  {cn['from']} -- {cn['to']}: {line_reason(scene, k, unwritable)}")
    for p in probs:
        if p["kind"] == "oversized_connector":
            print(f"  soft: oversized connector {p['where']}: {p['detail']}")
        elif p["kind"] == "interface_off_edge":
            print(f"  soft: interface connector off its edge {p['where']}: {p['detail']}")
        elif p["kind"] == "off_grid_centres":
            print(f"  soft: centre off the pitch grid {p['where']}: {p['detail']}")


def pick_router(a):
    if a.router in ("node", "none", "dymola"):
        return a.router
    try:
        route.ensure_node(lambda s: print("router:", s))
        return "node"
    except route.RouterUnavailable as ex:
        print(f"router: libavoid unavailable ({ex})")
    if shutil.which(a.dymola or "dymola"):
        return "dymola"
    print("router: neither Node nor Dymola found; components are placed and lines left unrouted "
          "(tools draw them straight)")
    return "none"


def route_scene(a, scene, router, only=None):
    """Route with the chosen back end; Dymola needs the model file."""
    from tmlayout.place import do_route
    if router == "dymola":
        from tmlayout.route_dymola import route_with_dymola
        libs, files = libs_files(a)
        path = target_file(a, scene)
        out, note = route_with_dymola(scene, only, path, libs, files, work_dir(a, scene["model"]),
                                      a.dymola or "dymola")
        fill_colors(out, only)
        return out, note
    return do_route(scene, router, only=only)


def lines_unwritable(a, scene):
    """{connection index: why} for the lines write-back cannot give a Line in the model's
    file (writeback.unwritable_lines): place and extend leave them as the file has them, so
    the score they print is the score of what gets written. {} when the file is not found
    (nothing can be written then either)."""
    try:
        path = target_file(a, scene)
    except SetupError:
        return {}
    return unwritable_lines(scene, mt.read_text(path))


def target_file(a, scene):
    path = a.file or scene.get("source_file")
    if not path or not os.path.isfile(path):
        raise SetupError(f"model file not found ({path}); pass --file")
    return os.path.abspath(path)


# ------------------------------------------------------------------ commands

def cmd_extract(a):
    scene, _ = get_scene(a, a.model)
    out = a.out or default_out(scene["model"], "scene.json")
    save_json(scene, out)
    print(summary_text(scene))
    print(f"scene: {out}")
    return EXIT_OK


def cmd_score(a):
    worst = 0
    results = []
    for s in a.scenes:
        scene, _ = get_scene(a, s)
        r = scored(a, scene)
        results.append(r)
        print(report_text(r))
        print("  " + metrics_line(r["metrics"]))
        worst = max(worst, r["metrics"]["hard"])
    if a.json:
        save_json(results, a.json)
    return EXIT_HARD if worst else EXIT_OK


def cmd_hints_template(a):
    scene, _ = get_scene(a, a.model)
    t = template(scene)
    out = a.out or default_out(scene["model"], "hints.json")
    save_json(t, out)
    n = len(t["components"])
    print(f"hints template: {out} ({n} components, {len(t['_about']['connections'])} connections)")
    return EXIT_OK


def _existing_layout(scene):
    return [c["name"] for c in scene["components"] if c.get("has_placement") and not c.get("inherited_from")]


def cmd_place(a):
    scene, _ = get_scene(a, a.model)
    have = _existing_layout(scene)
    if have and not a.relayout:
        print(f"REFUSED: {scene['model']} already has a layout ({len(have)} components placed). "
              "Use `extend` to place new components only, or pass --relayout to discard the existing "
              "layout (only when asked to).")
        return EXIT_REFUSED
    hints = load_hints(a.hints)
    unw = lines_unwritable(a, scene)
    router = pick_router(a)
    placed, stripped = place_scene(scene, hints, router="none" if router == "dymola" else router,
                                   unwritable=unw, pitch=a.pitch)
    if router == "dymola":
        placed, note = route_scene(a, placed, "dymola", only=set(placed["layout"]["route_only"]))
        placed["layout"]["router_note"] = note
        set_extent(placed)
    # never shrink an extent the class already has
    old = (scene.get("diagram") or {}).get("extent")
    placed["diagram"]["extent_in"] = old
    if old:
        ne = placed["diagram"]["extent"]
        placed["diagram"]["extent"] = [[min(ne[0][0], old[0][0]), min(ne[0][1], old[0][1])],
                                       [max(ne[1][0], old[1][0]), max(ne[1][1], old[1][1])]]
    out = a.out or default_out(scene["model"], "placed.scene.json")
    save_json(placed, out)
    m = scored(a, placed)["metrics"]
    print(f"placed: {out}")
    print(f"router: {placed['layout'].get('router_note')}")
    print("score: " + metrics_line(m))
    print_problems(a, placed, m, unw)
    for g in placed["layout"]["guesses"]:
        print("  note:", g)
    if a.render:
        for p in render(placed, a.render, problems=True):
            print("render:", p)
    if a.apply and m["hard"] and not a.allow_hard:
        print(f"NOT WRITTEN: {m['hard']} hard problem(s) remain; fix the hints and place again, or pass "
              "--allow-hard to write this layout anyway")
        return EXIT_HARD
    if a.apply:
        rc, held = do_apply(a, placed, out_path=a.out_mo)
        if rc:
            return rc
        save_json(held, out)  # the scene as the file now holds it
    return EXIT_HARD if m["hard"] else EXIT_OK


def do_apply(a, scene, comps=None, conns=None, extent=True, out_path=None):
    """Write the scene into the model file after the checks. Returns (exit code, the scene
    as the file holds it: lines that could not be written have none)."""
    path = target_file(a, scene)
    libs, files = libs_files(a)
    omc = find_omc(a.omc)
    old = mt.read_text(path)
    new, notes, unwritten = build_text(scene, old, comps=comps, conns=conns, extent=extent)
    for n in notes:
        print("  note:", n)
    if unwritten:  # what the file will hold: those connections keep no Line
        scene = json.loads(json.dumps(scene))
        for k in unwritten:
            scene["connections"][k].update(points=None, has_line=False)
    work = work_dir(a, scene["model"])
    ok, rep, _ = verify(scene, old, new, scene["model"], libs, files, path, work, omc)
    for r in rep:
        print(r)
    if not ok:
        print(f"NOT WRITTEN: {path} is unchanged")
        return EXIT_HARD, scene
    out = os.path.abspath(out_path) if out_path else path
    if new == old:
        print(f"nothing to change in {path}")
        return EXIT_OK, scene
    mt.write_text(out, new)
    if not a.work:
        shutil.rmtree(work, ignore_errors=True)
    print(f"written: {out}")
    return EXIT_OK, scene


def drawn_in_text(text, model):
    """Components of `model` whose declaration in the text already has a Placement with a
    transformation (or iconTransformation): the same test `place` makes on omc's reading."""
    node = mt.find_class(text, model)
    out = []
    for d in node.decls:
        if not d.ann:
            continue
        pl = mt.find_item(mt.items(text, d.ann.open + 1, d.ann.close), "Placement")
        if pl and pl.args_open is not None:
            sub = mt.items(text, pl.args_open + 1, pl.args_close)
            if mt.find_item(sub, "transformation") or mt.find_item(sub, "iconTransformation"):
                out.append(d.name)
    return out


def cmd_apply(a):
    scene = load_scene(a.scene)
    have = drawn_in_text(mt.read_text(target_file(a, scene)), scene["model"])
    if have and not a.relayout:
        print(f"REFUSED: {scene['model']} already has a layout ({len(have)} components placed). "
              "Use `extend` to place new components only, or pass --relayout to replace the existing "
              "layout (only when asked to).")
        return EXIT_REFUSED
    return do_apply(a, scene, out_path=a.out)[0]


def free_names(a, scene):
    """--free a,b (repeatable): placed components of this class to place again."""
    names = [n.strip() for f in a.free for n in f.split(",") if n.strip()]
    comps = {c["name"]: c for c in scene["components"]}
    bad = [n for n in names if n not in comps]
    if bad:
        raise SetupError(f"--free: no component {', '.join(bad)} in {scene['model']}")
    inh = [n for n in names if comps[n].get("inherited_from")]
    if inh:
        raise SetupError(f"--free: {', '.join(inh)} declared in a base class; it cannot be moved here")
    return [n for n in dict.fromkeys(names)]


def cmd_extend(a):
    scene, _ = get_scene(a, a.model)
    free = free_names(a, scene)
    hints = load_hints(a.hints) if a.hints else {}
    target_file(a, scene)  # extend always reads the model's file: a missing one is a setup error
    unw = lines_unwritable(a, scene)
    router = pick_router(a)
    if router == "dymola":
        out, new_names, only = extend_scene(scene, hints, router="none", unwritable=unw,
                                            repair_ends=a.repair_ends, free=free, pitch=a.pitch)
        out, note = route_scene(a, out, "dymola", only=set(only))
        out["layout"]["router_note"] = note
    else:
        out, new_names, only = extend_scene(scene, hints, router=router, unwritable=unw,
                                            repair_ends=a.repair_ends, free=free, pitch=a.pitch)
    kept = out["layout"].get("kept") or {}
    if not new_names and not only:
        for k, why in kept.items():
            cn = out["connections"][int(k)]
            print(f"  line {cn['from']} -- {cn['to']}: {why}")
        print_problems(a, out, scored(a, out)["metrics"], unw)
        for g in out["layout"]["guesses"]:
            print("  note:", g)
        print(f"{scene['model']}: no component to place and no line to draw; nothing written")
        return EXIT_OK
    # baseline: the existing drawing alone (new components and their lines left out; a freed
    # component counts where it is drawn now)
    base = json.loads(json.dumps(scene))
    newset = set(new_names) - set(free)

    def old_conn(cn):  # a connection of the existing drawing (no end on a new component)
        return ((scene["connectors"].get(cn["from"]) or {}).get("component") not in newset
                and (scene["connectors"].get(cn["to"]) or {}).get("component") not in newset)

    base["components"] = [c for c in base["components"] if c["name"] not in newset]
    base["connections"] = [cn for cn in base["connections"] if old_conn(cn)]
    sb, sa = scored(a, base), scored(a, out)
    mb, ma = sb["metrics"], sa["metrics"]
    # an undrawn line of the existing drawing costs MISSING_LINE_COST before and after, so
    # drawing it cleanly is an improvement and lines left undrawn (unwritable ones, unknown ends) cancel
    miss_b = mb["no_line"]
    miss_a = sum(1 for cn in out["connections"]
                 if old_conn(cn) and (not cn.get("has_line") or not cn.get("points")))
    cb, ca = extend_cost(mb, miss_b), extend_cost(ma, miss_a)
    margin = a.margin if a.margin is not None else 1.0 + 1.5 * len(only)
    print(f"new components: {[n for n in new_names if n not in free] or 'none'}")
    if free:
        print(f"freed (placed again): {free}")
    for k, why in list(out["layout"]["routed"].items()) + list(kept.items()):
        cn = out["connections"][int(k)]
        print(f"  line {cn['from']} -- {cn['to']}: {why}")
    print(f"router: {out['layout'].get('router_note')}")
    print("before (existing drawing): " + metrics_line(mb))
    print("after:                     " + metrics_line(ma))
    print(f"not-worse check: before {soft_score(mb)} + {miss_b} lines missing x {MISSING_LINE_COST:g} = {cb}; "
          f"after {soft_score(ma)} + {miss_a} x {MISSING_LINE_COST:g} = {ca}; allowed rise {margin:g}")
    print_problems(a, out, ma, unw)
    for g in out["layout"]["guesses"]:
        print("  note:", g)
    save_json(out, a.scene_out or default_out(scene["model"], "extended.scene.json"))
    if a.render:
        for p in render(out, a.render, problems=True):
            print("render:", p)
    worse = []
    if ma["hard"] > mb["hard"]:
        worse.append(f"hard problems rise {mb['hard']} -> {ma['hard']}")
    if ca > cb + margin:
        worse.append(f"soft score with missing lines worsens {cb} -> {ca} (margin {margin:g})")
    had = {problem_key(p) for p in sb["problems"]}
    new_hard = [p for p in sa["problems"] if p["kind"] in HARD and problem_key(p) not in had]
    for p in new_hard:  # which lines or parts cause a hard problem the drawing did not have
        print(f"  new hard problem: {p['kind']} {p['where']}: {p['detail']}")
    # refused per problem: a hard problem removed elsewhere (e.g. by --free) does not pay for a new one
    if new_hard and not a.allow_hard:
        worse.append(f"{len(new_hard)} new hard problem(s) (--allow-hard writes anyway)")
    if worse:
        print("NOT WRITTEN (worse than before): " + "; ".join(worse))
        return EXIT_HARD
    if a.dry_run:
        print("dry run: nothing written")
        return EXIT_OK
    # the extent is written only when an interface connector needed a larger one (extent_in)
    return do_apply(a, out, comps=set(new_names), conns=set(only), extent=True, out_path=a.out_mo)[0]


def cmd_render(a):
    scene, _ = get_scene(a, a.scene)
    base = a.out or default_out(scene["model"], "render")
    for p in render(scene, base, problems=a.problems, png=not a.no_png):
        print(p)
    return EXIT_OK


# ------------------------------------------------------------------ main

PITCH_MAX = 100  # five default icons: the placer's searches are sized for up to this


def pitch_arg(s):
    """--pitch: 0 or an even number up to PITCH_MAX (even: icon corners and connectors stay
    on the 2-unit line grid)."""
    try:
        v = int(s)
    except ValueError:
        raise argparse.ArgumentTypeError(f"{s!r} is not a whole number")
    if v < 0 or v % 2 or v > PITCH_MAX:
        raise argparse.ArgumentTypeError(f"{v} must be 0 or an even number up to {PITCH_MAX}")
    return v


class _Parser(argparse.ArgumentParser):
    def error(self, message):
        self.print_usage(sys.stderr)
        print(f"SETUP ERROR: {message}")
        sys.exit(EXIT_SETUP)


def main(argv=None) -> int:
    ap = _Parser(description="Lay out a Modelica model's diagram (see the module docstring).")
    sub = ap.add_subparsers(dest="cmd", required=True, parser_class=_Parser)

    def common(p):
        p.add_argument("--library", help="TRANSFORM folder (default: $TRANSFORM_LIBRARY)")
        p.add_argument("--extra", action="append", default=[], help="another package folder or .mo file to load")
        p.add_argument("--omc", help="omc executable (default: omc on PATH)")
        p.add_argument("--work", help="keep omc's work files here")
        return p

    p = common(sub.add_parser("extract", help="model -> scene JSON"))
    p.add_argument("model")
    p.add_argument("-o", "--out")
    def pitch(p):
        p.add_argument("--pitch", type=pitch_arg, default=PITCH, metavar="P",
                       help=f"grid for component centres (default {PITCH}, the default 20 x 20 icon; 0: off)")

    p = common(sub.add_parser("score", help="problems and numbers of a scene or model"))
    p.add_argument("scenes", nargs="+")
    p.add_argument("--json")
    pitch(p)
    p = common(sub.add_parser("hints-template", help="starter hints file"))
    p.add_argument("model")
    p.add_argument("-o", "--out")
    for name in ("place", "extend"):
        p = common(sub.add_parser(name, help="place from hints" if name == "place" else
                                  "place only the components without a Placement"))
        p.add_argument("model")
        p.add_argument("--hints", required=(name == "place"))
        p.add_argument("--router", choices=["auto", "node", "dymola", "none"], default="auto")
        p.add_argument("--dymola", help="Dymola executable for --router dymola (default: dymola on PATH)")
        p.add_argument("--render", help="also write BASE.svg (+ BASE.png with Pillow)")
        p.add_argument("--file", help="the .mo file to write (default: the file omc read the class from)")
        pitch(p)
        if name == "place":
            p.add_argument("-o", "--out", help="placed scene JSON")
            p.add_argument("--apply", action="store_true", help="also write the annotations into the file")
            p.add_argument("--out-mo", help="with --apply: write the new text here instead of in place")
            p.add_argument("--relayout", action="store_true", help="discard an existing layout (only when asked)")
            p.add_argument("--allow-hard", action="store_true",
                           help="with --apply: write even though hard problems remain")
        else:
            p.add_argument("-o", "--out-mo", help="write the new text here instead of in place")
            p.add_argument("--scene-out", help="extended scene JSON")
            p.add_argument("--margin", type=float, help="allowed soft-score rise (default 1 + 1.5 per routed line); a missing line counts "
                           f"{MISSING_LINE_COST:g} before and after")
            p.add_argument("--dry-run", action="store_true")
            p.add_argument("--allow-hard", action="store_true",
                           help="write even though a hard problem the drawing did not have appears "
                                "(the hard-problem count still may not rise)")
            p.add_argument("--repair-ends", action="store_true",
                           help="also re-route existing lines whose ends are off their connectors")
            p.add_argument("--free", action="append", default=[], metavar="NAME,...",
                           help="placed components to place again, with their lines (only when asked)")
    p = common(sub.add_parser("apply", help="write a placed scene's annotations into the .mo file"))
    p.add_argument("scene")
    p.add_argument("--file", help="the .mo file (default: the scene's source file)")
    p.add_argument("-o", "--out", help="write the new text here instead of in place")
    p.add_argument("--relayout", action="store_true", help="replace an existing layout (only when asked)")
    p = common(sub.add_parser("render", help="SVG (+PNG) of a scene or model"))
    p.add_argument("scene")
    p.add_argument("-o", "--out")
    p.add_argument("--problems", action="store_true")
    p.add_argument("--no-png", action="store_true")
    a = ap.parse_args(argv)
    try:
        return {"extract": cmd_extract, "score": cmd_score, "hints-template": cmd_hints_template,
                "place": cmd_place, "apply": cmd_apply, "extend": cmd_extend, "render": cmd_render}[a.cmd](a)
    except (SetupError, ToolError, mt.ParseError, FileNotFoundError) as ex:
        print(f"SETUP ERROR: {ex}")
        return EXIT_SETUP
    except KeyboardInterrupt:
        return 130
    except Exception:  # a bug here must not look like a layout result
        traceback.print_exc()
        print(f"internal error in tm_layout.py (exit {EXIT_INTERNAL})")
        return EXIT_INTERNAL


if __name__ == "__main__":
    sys.exit(main())
