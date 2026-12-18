#!/usr/bin/env python3
"""Diagram layout scorer.

Scene JSON (from extract.py) -> problem list + numbers; several scenes -> a summary.

Hard problems (any one makes the verdict "bad"):
  no_placement    graphical component without a Placement
  overlap         two component icons overlapping by more than --overlap-tol in both x and y
                  (icon = bounding box of the class's non-Text Icon graphics, else its extent)
  end_off         Line end farther than --end-tol from its connector centre
  through_box     Line segment crossing the interior (shrunk by --box-margin) of a component
                  that is not one of the line's two ends: one problem per part a line passes
                  through (the count and the listed problems are the same thing)
Counted separately (tools draw a straight line):
  no_line         connect() without a Line annotation (or with no points)
Soft (numbers, no verdict):
  outside_extent  Line point or component box outside the diagram coordinate-system extent
                  (soft: 25 of the library's 317 examples place parts outside
                  the extent, and the tools display them anyway). A connector of
                  the model itself is outside only when its box does not reach the extent: by
                  the MSL and TRANSFORM convention it sits just outside the border, touching it
                  (an input's tip, an output's back), and the line end at its centre is exempt
  diagonal        non-axis-aligned segments (Bezier lines excluded)
  crossings       proper crossings between segments of different connections
  bends           interior points per line (mean, max)
  off_grid        interior Line points off the grid (diagram grid, default 2)
  off_grid_centres  components whose centre is not on a crossing of the pitch grid (opts
                  "pitch", default 20, the default 20 x 20 icon; 0 turns it off). The centre
                  is the class extent's centre as drawn: the Placement extent's midpoint,
                  rotated, plus the origin. Inherited components are not counted (their base
                  class draws them). A connector of the model itself on its edge (see
                  interface_off_edge) is checked along the edge only: across it the border
                  rule places it (the MSL convention), and a 20-wide
                  RealOutput with its back on the border has its centre 10 outside it. Not in
                  soft_score, like interface_off_edge: existing drawings, the library's own
                  examples among them, are often off this grid, and extend's not-worse check
                  must not start refusing them
  signal_rtl      causal output->input connections running right to left that are not
                  part of a feedback loop
  oversized_connector  a connector of the model itself placed more than OVERSIZE (2.5) times
                  its class's default size (class extent x initialScale) on either side.
                  In the library's own examples every such connector is at or below its
                  default (20 x 20 for ports and outputs, 40 x 40 for RealInput and the
                  signal buses, whose initialScale is 0.2; drawn library examples, 317). One
                  read without its initialScale shows 2x, so the bound is 2.5: it flags only
                  a connector drawn larger than a whole default component (20 x 20)
  interface_off_edge  a causal connector of the model itself (not inherited) that is not on
                  its edge of the diagram extent: inputs on the left, outputs on the right,
                  or the edge a hint names (scene["layout"]["edges"]; `score` of a file has no
                  hints, so it counts against the default). On the edge = its box reaches the
                  extent's border line on that side (within EDGE_TOL) and its centre lies
                  within the border's span. Measured convention (208 connectors of
                  60 MSL 4.1.0 and 45 TRANSFORM classes): 108 of 125 inputs on the left, 73 of
                  83 outputs on the right; on those edges 163 of 181 touch the border from
                  outside (gap 0), the rest sit 6-80 units inside. Not in soft_score: it is a
                  convention, not a readability cost, and extend's not-worse check must not
                  start refusing drawings that predate it

"""
from __future__ import annotations

import math
import re
import statistics
from collections import defaultdict

HARD = ("no_placement", "overlap", "end_off", "through_box")
SOFT = ("outside_extent", "diagonal", "crossings", "bends_total", "off_grid", "signal_rtl",
        "oversized_connector", "interface_off_edge", "off_grid_centres")
DEFAULTS = {"end_tol": 1.0, "overlap_tol": 2.0, "box_margin": 1.0, "grid": 2.0, "rtl_tol": 1.0, "pitch": 20.0}
OVERSIZE = 2.5  # placed size / class default size of a model connector; see the docstring
EDGE_TOL = 2.0  # a model connector is on an edge when its box reaches the border line within this
EDGES = ("left", "right", "top", "bottom")
DEFAULT_EDGE = {"input": "left", "output": "right"}


# ---------------------------------------------------------------- geometry

def bezier_polyline(pts, n=8):
    """Modelica Smooth.Bezier: points are control points of a quadratic spline whose
    joints are the midpoints between interior control points."""
    if len(pts) < 3:
        return [tuple(p) for p in pts]
    out = [tuple(pts[0])]
    start = pts[0]
    for i in range(1, len(pts) - 1):
        ctrl = pts[i]
        end = pts[-1] if i == len(pts) - 2 else ((pts[i][0] + pts[i + 1][0]) / 2, (pts[i][1] + pts[i + 1][1]) / 2)
        for k in range(1, n + 1):
            t = k / n
            x = (1 - t) ** 2 * start[0] + 2 * (1 - t) * t * ctrl[0] + t * t * end[0]
            y = (1 - t) ** 2 * start[1] + 2 * (1 - t) * t * ctrl[1] + t * t * end[1]
            out.append((x, y))
        start = end
    return out


def drawn_points(conn):
    pts = conn.get("points") or []
    if conn.get("smooth") == "Bezier":
        return bezier_polyline(pts)
    return [tuple(p) for p in pts]


def segments(pts):
    return [(pts[i], pts[i + 1]) for i in range(len(pts) - 1)
            if (pts[i][0], pts[i][1]) != (pts[i + 1][0], pts[i + 1][1])]


def _orient(a, b, c):
    v = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
    return 0 if abs(v) < 1e-9 else (1 if v > 0 else -1)


def proper_cross(s, t):
    """Segments cross at a single interior point of both (touching/collinear excluded)."""
    a, b = s
    c, d = t
    o1, o2, o3, o4 = _orient(a, b, c), _orient(a, b, d), _orient(c, d, a), _orient(c, d, b)
    return o1 * o2 < 0 and o3 * o4 < 0


def seg_hits_box(s, box):
    """Liang-Barsky: does segment s pass through the open box interior?"""
    (x0, y0), (x1, y1) = s
    xmin, ymin, xmax, ymax = box
    if xmax <= xmin or ymax <= ymin:
        return False
    dx, dy = x1 - x0, y1 - y0
    t0, t1 = 0.0, 1.0
    for p, q in ((-dx, x0 - xmin), (dx, xmax - x0), (-dy, y0 - ymin), (dy, ymax - y0)):
        if abs(p) < 1e-12:
            if q <= 0:
                return False
        else:
            r = q / p
            if p < 0:
                t0 = max(t0, r)
            else:
                t1 = min(t1, r)
            if t0 >= t1:
                return False
    return t1 - t0 > 1e-9


def body(c):
    """The drawn icon box (non-Text graphics) if the extractor found one, else the extent box."""
    return c.get("body") or c["bbox"]


def shrink(box, m):
    return [box[0] + m, box[1] + m, box[2] - m, box[3] - m]


def oversize(c):
    """(ratio, w, h, default w, default h) of a placed connector: its placement extent
    against its class extent x initialScale (the size a tool gives it when dropped in), the
    larger of the two sides' ratios; None without the geometry."""
    ext, ce = c.get("extent"), c.get("class_extent")
    if not ext or not ce:
        return None
    sc = c.get("initial_scale") or 0.1  # Modelica spec 18.6.1.1 default
    w, h = abs(ext[1][0] - ext[0][0]), abs(ext[1][1] - ext[0][1])
    dw, dh = abs(ce[1][0] - ce[0][0]) * sc, abs(ce[1][1] - ce[0][1]) * sc
    if not dw or not dh:
        return None
    return max(w / dw, h / dh), w, h, dw, dh


def top_causality(c, scene):
    """'input'/'output'/None for a connector of the model itself: its record's causality
    (extract), else a connection end's, else its class name (scenes from older extracts)."""
    if c.get("causality") in ("input", "output"):
        return c["causality"]
    for ci in scene["connectors"].values():
        if ci.get("component") == c["name"] and str(ci.get("kind", "")).startswith("top connector") \
                and ci.get("causality") in ("input", "output"):
            return ci["causality"]
    m = re.search(r"(Real|Boolean|Integer)(Input|Output)$", c.get("class") or "")
    return m.group(2).lower() if m else None


def wanted_edge(c, scene):
    """The diagram edge a connector of the model itself belongs on: the edge a hint names
    (scene["layout"]["edges"], "none" for no edge), else inputs left and outputs right;
    None for an acausal or inherited connector (its base class draws it) and any other part."""
    if not c.get("is_connector") or c.get("inherited_from"):
        return None
    hint = ((scene.get("layout") or {}).get("edges") or {}).get(c["name"])
    if hint:
        return hint if hint in EDGES else None
    return DEFAULT_EDGE.get(top_causality(c, scene))


def on_edge(box, edge, ext, tol=EDGE_TOL):
    """box reaches the border line of `edge` (within tol) and its centre lies within the
    border's span."""
    (x1, y1), (x2, y2) = ext
    if edge in ("left", "right"):
        x = x1 if edge == "left" else x2
        cy = (box[1] + box[3]) / 2
        return box[0] - tol <= x <= box[2] + tol and y1 - tol <= cy <= y2 + tol
    y = y1 if edge == "bottom" else y2
    cx = (box[0] + box[2]) / 2
    return box[1] - tol <= y <= box[3] + tol and x1 - tol <= cx <= x2 + tol


def problem_key(p):
    """What identifies a problem between two scorings (extend's 'new hard problem'): a
    through_box problem is one line through one part."""
    return (p["kind"], p["where"], p["detail"]) if p["kind"] == "through_box" else (p["kind"], p["where"])


def off_grid(v, g):
    return abs(v / g - round(v / g)) > 1e-6


def centre(c):
    """Where a placed component's class-extent centre is drawn: the Placement extent's
    midpoint, rotated about {0,0}, plus the origin (extract.Placement.apply); None without
    an extent."""
    ext = c.get("extent")
    if not ext:
        return None
    mx, my = (ext[0][0] + ext[1][0]) / 2, (ext[0][1] + ext[1][1]) / 2
    r = math.radians(c.get("rotation") or 0)
    co, si = round(math.cos(r), 12), round(math.sin(r), 12)
    ox, oy = c.get("origin") or (0.0, 0.0)
    return mx * co - my * si + ox, mx * si + my * co + oy


# ---------------------------------------------------------------- feedback

def feedback_edges(scene):
    """Component-level graph: causal connections output->input (directed), acausal
    connections both ways, and each component passes its inputs to its outputs.
    A causal edge u->v is feedback when v reaches u."""
    adj = defaultdict(set)
    cons = scene["connectors"]
    causal = []
    for c in scene["connections"]:
        a, b = cons.get(c["from"], {}), cons.get(c["to"], {})
        ua, ub = a.get("component"), b.get("component")
        if not ua or not ub:
            continue
        ca, cb = a.get("causality"), b.get("causality")
        if ca == "output" and cb == "input":
            adj[ua].add(ub); causal.append((c, a, b))
        elif ca == "input" and cb == "output":
            adj[ub].add(ua); causal.append((c, b, a))
        elif ca is None and cb is None:
            adj[ua].add(ub); adj[ub].add(ua)
        else:
            # input-input / output-output (top-level pass-through) : treat both ways
            adj[ua].add(ub); adj[ub].add(ua)

    def reaches(src, dst):
        seen, stack = {src}, [src]
        while stack:
            n = stack.pop()
            if n == dst:
                return True
            for m in adj[n]:
                if m not in seen:
                    seen.add(m); stack.append(m)
        return False

    return [(c, out, inp, reaches(inp["component"], out["component"])) for c, out, inp in causal]


# ---------------------------------------------------------------- scorer

def score_scene(scene, opts=None):
    o = dict(DEFAULTS, **(opts or {}))
    probs = []
    m = {k: 0 for k in HARD + SOFT}
    m.update({"no_line": 0, "end_unresolved": 0, "end_in_connector_box": 0, "bends_max": 0,
              "lines": 0, "components": len(scene["components"]), "connections": len(scene["connections"]),
              "end_dist_max": 0.0, "off_grid_ends": 0, "bezier_lines": 0})
    comps = [c for c in scene["components"]]
    cons = scene["connectors"]
    grid = (scene.get("diagram") or {}).get("grid") or [o["grid"], o["grid"]]
    gx, gy = (grid[0] or o["grid"]), (grid[1] or o["grid"])
    (ex1, ey1), (ex2, ey2) = scene["diagram"]["extent"]

    def outside(x, y):
        return x < ex1 - 1e-6 or x > ex2 + 1e-6 or y < ey1 - 1e-6 or y > ey2 + 1e-6

    # components
    placed = []
    for c in comps:
        if not c.get("has_placement"):
            m["no_placement"] += 1
            probs.append(("no_placement", c["name"], f"{c['short']} has no Placement"))
            continue
        if c.get("bbox") is None or not c.get("visible", True):
            continue
        placed.append(c)
        b = c["bbox"]
        if o["pitch"] and not c.get("inherited_from"):
            cc = centre(c)
            axes = (0, 1)
            if c.get("is_connector"):
                edge = wanted_edge(c, scene)
                if edge and on_edge(b, edge, scene["diagram"]["extent"]):
                    axes = (1,) if edge in ("left", "right") else (0,)  # along the edge only
            if cc and any(off_grid(cc[i], o["pitch"]) for i in axes):
                m["off_grid_centres"] += 1
                probs.append(("off_grid_centres", c["name"],
                              f"centre ({cc[0]:g},{cc[1]:g}) not on the {o['pitch']:g} grid"))
        if c.get("is_connector"):
            big = oversize(c)
            if big and big[0] > OVERSIZE:
                m["oversized_connector"] += 1
                probs.append(("oversized_connector", c["name"],
                              f"{big[1]:g} x {big[2]:g}, {big[0]:.1f} times its class default "
                              f"{big[3]:g} x {big[4]:g}"))
        if c.get("is_connector"):
            # the model's own connectors sit just outside the border by convention, touching
            # it: outside only when the box does not reach the extent
            if (b[2] < ex1 - o["end_tol"] or b[0] > ex2 + o["end_tol"] or b[3] < ey1 - o["end_tol"]
                    or b[1] > ey2 + o["end_tol"]):
                m["outside_extent"] += 1
                probs.append(("outside_extent", c["name"], f"connector box {fmt_box(b)} does not reach the extent"))
            edge = wanted_edge(c, scene)
            if edge and not on_edge(b, edge, scene["diagram"]["extent"]):
                m["interface_off_edge"] += 1
                probs.append(("interface_off_edge", c["name"],
                              f"{top_causality(c, scene) or 'connector'} {fmt_box(b)} not on the {edge} edge "
                              f"of the extent"))
        elif outside(b[0], b[1]) or outside(b[2], b[3]):
            m["outside_extent"] += 1
            probs.append(("outside_extent", c["name"], f"box {fmt_box(b)} outside extent"))
    for i in range(len(placed)):
        for j in range(i + 1, len(placed)):
            a, b = body(placed[i]), body(placed[j])
            w = min(a[2], b[2]) - max(a[0], b[0])
            h = min(a[3], b[3]) - max(a[1], b[1])
            if w > o["overlap_tol"] and h > o["overlap_tol"]:
                m["overlap"] += 1
                smaller = min((a[2] - a[0]) * (a[3] - a[1]), (b[2] - b[0]) * (b[3] - b[1])) or 1
                probs.append(("overlap", f"{placed[i]['name']}|{placed[j]['name']}",
                              f"boxes overlap {w:.0f}x{h:.0f} ({100 * w * h / smaller:.0f}% of smaller)"))

    # connections
    top_box = {c["name"]: c["bbox"] for c in placed if c.get("is_connector")}
    all_segs = []
    for k, c in enumerate(scene["connections"]):
        pts = c.get("points")
        if not c.get("has_line") or not pts:
            m["no_line"] += 1
            probs.append(("no_line", f"{c['from']}->{c['to']}", "connect without Line points"))
            continue
        m["lines"] += 1
        bez = c.get("smooth") == "Bezier"
        m["bezier_lines"] += bez
        # ends
        for end, ref in ((pts[0], c["from"]), (pts[-1], c["to"])):
            ci = cons.get(ref) or {}
            p = ci.get("pos")
            if p is None:
                m["end_unresolved"] += 1
                probs.append(("end_unresolved", ref, ci.get("kind", "?")))
                continue
            d = math.hypot(end[0] - p[0], end[1] - p[1])
            m["end_dist_max"] = max(m["end_dist_max"], d)
            if d > o["end_tol"]:
                m["end_off"] += 1
                bx = ci.get("box")
                inbox = bx and bx[0] - 1e-6 <= end[0] <= bx[2] + 1e-6 and bx[1] - 1e-6 <= end[1] <= bx[3] + 1e-6
                m["end_in_connector_box"] += bool(inbox)
                probs.append(("end_off", ref, f"line end ({end[0]:g},{end[1]:g}) is {d:.1f} from connector "
                                              f"({p[0]:g},{p[1]:g}){' (inside connector box)' if inbox else ''}"))
            if off_grid(end[0], gx) or off_grid(end[1], gy):
                m["off_grid_ends"] += 1
        for i, p in enumerate(pts):
            # a line end at a model connector sits outside the extent with it (exempt)
            ref = c["from"] if i == 0 else c["to"] if i == len(pts) - 1 else None
            tb = top_box.get((cons.get(ref) or {}).get("component")) if ref else None
            if tb and tb[0] - 1e-6 <= p[0] <= tb[2] + 1e-6 and tb[1] - 1e-6 <= p[1] <= tb[3] + 1e-6:
                continue
            if outside(*p):
                m["outside_extent"] += 1
                probs.append(("outside_extent", f"{c['from']}->{c['to']}", f"point ({p[0]:g},{p[1]:g})"))
                break
        # shape
        interior = pts[1:-1]
        nb = len([1 for i in range(1, len(pts) - 1) if tuple(pts[i]) != tuple(pts[i - 1])])
        m["bends_total"] += nb
        m["bends_max"] = max(m["bends_max"], nb)
        for p in interior:
            if off_grid(p[0], gx) or off_grid(p[1], gy):
                m["off_grid"] += 1
        dp = drawn_points(c)
        segs = segments(dp)
        if not bez:
            for s in segs:
                if abs(s[0][0] - s[1][0]) > 0.5 and abs(s[0][1] - s[1][1]) > 0.5:
                    m["diagonal"] += 1
        ends = {(cons.get(c["from"]) or {}).get("component"), (cons.get(c["to"]) or {}).get("component")}
        hit = set()
        for comp in placed:
            if comp["name"] in ends:
                continue
            bx = shrink(body(comp), o["box_margin"])
            if any(seg_hits_box(s, bx) for s in segs):
                hit.add(comp["name"])
        for h in sorted(hit):  # one problem per part passed through: the list matches the count
            m["through_box"] += 1
            probs.append(("through_box", f"{c['from']}->{c['to']}", f"passes through {h}"))
        all_segs.append((k, c, segs))

    # crossings
    for i in range(len(all_segs)):
        for j in range(i + 1, len(all_segs)):
            n = sum(1 for s in all_segs[i][2] for t in all_segs[j][2] if proper_cross(s, t))
            if n:
                m["crossings"] += n
                probs.append(("crossing", f"{all_segs[i][1]['from']}->{all_segs[i][1]['to']} x "
                                          f"{all_segs[j][1]['from']}->{all_segs[j][1]['to']}", f"{n}"))

    # signal direction
    m["signal_lines"] = 0
    for c, out, inp, fb in feedback_edges(scene):
        m["signal_lines"] += 1
        if out.get("pos") and inp.get("pos") and inp["pos"][0] < out["pos"][0] - o["rtl_tol"] and not fb:
            m["signal_rtl"] += 1
            probs.append(("signal_rtl", f"{out['ref']}->{inp['ref']}",
                          f"output x={out['pos'][0]:g} feeds input x={inp['pos'][0]:g}, not feedback"))

    m["bends_mean"] = round(m["bends_total"] / m["lines"], 3) if m["lines"] else 0.0
    m["hard"] = sum(m[k] for k in HARD)
    m["verdict"] = "good" if m["hard"] == 0 else "bad"
    m["end_dist_max"] = round(m["end_dist_max"], 3)
    return {"model": scene["model"], "metrics": m,
            "problems": [{"kind": a, "where": b, "detail": d} for a, b, d in probs]}


SOFT_WEIGHTS = {"crossings": 1.0, "diagonal": 1.0, "bends_total": 0.25, "signal_rtl": 0.5}


def soft_score(m):
    """One number for the soft problems (lower is better): crossings and diagonal segments
    count 1, a bend 0.25, a signal line running right to left 0.5."""
    return round(sum(w * m.get(k, 0) for k, w in SOFT_WEIGHTS.items()), 3)


# extend's not-worse check: a connect() without a Line costs this much soft score. One routed
# line with 3 bends and 1 crossing costs 1.75, so drawing a missing line that way scores
# better than leaving it undrawn; hard problems are compared separately and may not rise.
MISSING_LINE_COST = 2.0


def extend_cost(m, missing):
    """soft_score plus MISSING_LINE_COST per connection left without a Line."""
    return round(soft_score(m) + MISSING_LINE_COST * missing, 3)


def fmt_box(b):
    return f"({b[0]:g},{b[1]:g})-({b[2]:g},{b[3]:g})"


def report_text(r, max_problems=25):
    m = r["metrics"]
    s = [f"{r['model']}: verdict={m['verdict']} hard={m['hard']} "
         + " ".join(f"{k}={m[k]}" for k in HARD)
         + f" | no_line={m['no_line']} | " + " ".join(f"{k}={m[k]}" for k in SOFT)
         + f" bends_mean={m['bends_mean']} end_dist_max={m['end_dist_max']}"]
    order = {k: i for i, k in enumerate(HARD + ("oversized_connector", "no_line", "end_unresolved", "signal_rtl",
                                                "crossing"))}
    for p in sorted(r["problems"], key=lambda p: order.get(p["kind"], 99))[:max_problems]:
        s.append(f"  - {p['kind']:<15} {p['where']}: {p['detail']}")
    if len(r["problems"]) > max_problems:
        s.append(f"  ... {len(r['problems']) - max_problems} more")
    return "\n".join(s)


def dist(vals):
    if not vals:
        return {}
    v = sorted(vals)
    q = lambda f: v[min(len(v) - 1, int(f * (len(v) - 1) + 0.5))]  # noqa: E731
    return {"n_nonzero": sum(1 for x in v if x), "mean": round(statistics.mean(v), 3), "median": q(0.5),
            "p90": q(0.9), "max": v[-1]}


def summarize(results):
    keys = list(HARD) + ["no_line", "end_unresolved", "end_in_connector_box"] + list(SOFT) + [
        "bends_mean", "bends_max", "end_dist_max", "off_grid_ends", "components", "connections", "lines"]
    out = {"models": len(results), "bad": sum(1 for r in results if r["metrics"]["hard"]),
           "any_no_line": sum(1 for r in results if r["metrics"]["no_line"]),
           "totals": {k: sum(r["metrics"][k] for r in results) for k in keys if k not in ("bends_mean", "end_dist_max")},
           "metrics": {k: dist([r["metrics"][k] for r in results]) for k in keys},
           "models_with": {k: sum(1 for r in results if r["metrics"][k]) for k in keys}}
    return out


def summary_text(sm):
    s = [f"models={sm['models']}  with any hard problem={sm['bad']}  with any no_line={sm['any_no_line']}",
         f"{'metric':<22}{'models>0':>9}{'total':>8}{'mean':>9}{'median':>8}{'p90':>8}{'max':>8}"]
    for k, d in sm["metrics"].items():
        if not d:
            continue
        s.append(f"{k:<22}{sm['models_with'][k]:>9}{sm['totals'].get(k, ''):>8}{d['mean']:>9}"
                 f"{d['median']:>8}{d['p90']:>8}{d['max']:>8}")
    return "\n".join(s)
