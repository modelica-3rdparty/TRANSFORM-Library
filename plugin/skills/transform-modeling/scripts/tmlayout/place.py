"""Place components from relation hints (the relation language in
references/diagram-layout.md), then route and score.

The input scene is stripped first (strip_scene): only class-level geometry is kept (icon
extent, drawn icon box and connector positions in the class's own coordinates, connector
causality); the positions of any earlier drawing are dropped, so a drawing reaches the
placer only through the hints.

Steps (place mode):
  1. orientation candidates per component: 4 rotations x (no flip, horizontal flip); a
     `flow`/`port`/`orient` hint (or a group's direction) keeps only the matching ones;
  2. groups are arranged inside their own box (row, column, or ELK layered for signal_flow);
  3. order: left_of/right_of order columns, above/below order rows; same_row/same_column
     align. Relations only order; they never imply a shared row or column. Parts in one row
     that nothing orders get columns of their own (by their connections, else declaration
     order), the same for a column; a same_row + same_column pair (one place) is dropped;
  4. ranks: each related component gets a column and a row rank. Ranks a relation leaves
     free come from the connections: a connector facing down wants its neighbour below,
     two facing connectors on a horizontal line want the same row, and so on. A component
     between two rows (a vertical pipe joining a tank above and a resistance below) gets a
     row of its own between them;
  5. coordinates: a table from the ranks, then compaction: each row and column moves up
     or left until it meets a component it would overlap (or one it is ordered after);
     gaps come from `spacing` and the per-relation gap words;
  6. orientation: each component is turned so its connectors face the components they
     connect to; an upside-down icon (rotation 180) costs more than any line it saves;
     steps 4-6 run three times;
  7. components not named in any relation go next to the placed component they connect
     to; unconnected ones to the corners (System top left, UnitTests top right) or a row
     under the drawing;
  8. straighten: connected connectors facing each other are brought to the same line by
     moving one component, when that overlaps nothing and keeps every accepted relation
     (the last orientation pass is held to the same rule); a relation the final positions
     still break is reported;
  9. every component's centre (its origin: the placer centres the extent on it) on a
     crossing of the pitch grid (default 20, the default 20 x 20 icon; `pitch`), so
     parts in a row or column are whole grid steps apart; set the diagram extent, route
     every line (points on the 2-unit grid), score.

Pitch: the steps above already move parts on the pitch grid (cells, compaction, groups,
parts placed next to others; straighten makes only moves of whole pitch steps), and a last
pass (Placer.snap_centres) moves any centre still off it to the nearest free crossing that
keeps every relation held. pitch 0 turns this off (the 2-unit grid as before).

Interface connectors (the model's own connectors; edge_plan): causal inputs go on the
left edge of the diagram extent and outputs on the right, or on the edge an `edge` hint
names. They take no part in steps 1-8 (a relation or group naming one is dropped, with a
note). The extent is set from the placed body first, then each is pinned to it
(Placer.pin_edges): the side of its box facing the diagram on the border line, as MSL and
TRANSFORM draw them (an input's tip, an output's back), in the order of what it connects
to along the edge; an edge too short for its connectors makes the extent larger.

Extend mode keeps every placed component where it is and places only the others; a new
interface connector goes on its edge of the existing extent. Only the parts extend places
(new ones, and those named with --free) are put on the pitch grid: a placed part is never
moved or snapped, wherever its centre is.

An interface connector's position along its edge is on the pitch grid; across the edge
the border rule decides (a 40-wide RealInput's centre is 20 from the border, so on the grid
of a 20-multiple border; a 20-wide port on an edge is 10 off it).

Default size: class icon extent x the class's initialScale (Modelica default 0.1), times
the `size` hint, rounded to a multiple of 4 so the extent corners land on the 2-grid.
"""
from __future__ import annotations

import copy
import math
import re
import statistics
from collections import defaultdict

from .extract import Placement, side_of
from . import route
from .score import DEFAULT_EDGE, EDGES, top_causality

DEFAULT_INITIAL_SCALE = 0.1
SIZES = {"small": 0.6, "normal": 1.0, "large": 1.5, "xlarge": 2.0}
GAPS = {"tight": 6, "normal": 10, "wide": 20}
REL_GAP = {"close": 0.5, "normal": 1.0, "wide": 2.0}
ORIENTS = [(r, fx) for fx in (False, True) for r in (0, 90, 180, 270)]
DIRV = {"right": (1, 0), "left": (-1, 0), "up": (0, 1), "down": (0, -1)}
SIDEV = {"right": (1, 0), "left": (-1, 0), "top": (0, 1), "bottom": (0, -1)}
RELATIONS = {"left_of", "right_of", "above", "below", "same_row", "same_column"}
FLOW_PAIRS = [("port_a", "port_b"), ("inlet", "outlet"), ("portHP", "portLP"), ("flange_a", "flange_b"),
              ("port_1", "port_2"), ("a", "b")]
GRID = 2
PITCH = 20  # component centres on this grid (the default 20 x 20 icon); 0: off
EPS = 1e-6
# An upside-down icon (rotation 180, mirrored or not) costs more than one connection's whole
# facing range (-1..2): it is chosen only when a hint allows nothing else.
UPSIDE_DOWN = 4.0
INWARD = {"left": "right", "right": "left", "top": "bottom", "bottom": "top"}  # edge -> side facing the diagram
DIR_ROT = {"right": 0, "top": 90, "left": 180, "bottom": 270}  # rotation turning local +x that way


# ---------------------------------------------------------------- stripping

def _inverse(rec):
    """Diagram point -> class coordinates, through the original placement of rec."""
    P = Placement({"extent": rec["extent"], "rotation": rec["rotation"], "origin": rec["origin"]},
                  rec["class_extent"], rec["preserveAspectRatio"])

    def inv(x, y):
        x, y = x - P.ox, y - P.oy
        x, y = x * P.c + y * P.s, -x * P.s + y * P.c
        return (P.ccx + (x - P.mx) / P.sx if P.sx else P.ccx, P.ccy + (y - P.my) / P.sy if P.sy else P.ccy)
    return inv


def _box_of(pts):
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    return [min(xs), min(ys), max(xs), max(ys)]


def strip_scene(scene):
    """Keep class-level geometry only (what a new model without annotations would give)."""
    out = {"model": scene["model"], "stripped": True, "components": [], "connections": [],
           "source_file": scene.get("source_file"), "diagram_in": scene.get("diagram")}
    by = {}
    for c in scene["components"]:
        r = {k: c.get(k) for k in ("name", "class", "short", "restriction", "is_connector", "dims",
                                   "inherited_from")}
        r["visible"] = c.get("visible", True)
        r["causality"] = top_causality(c, scene) if c.get("is_connector") else None
        r["class_extent"] = c.get("class_extent") or [[-100.0, -100.0], [100.0, 100.0]]
        r["preserveAspectRatio"] = c.get("preserveAspectRatio", False)
        r["initial_scale"] = c.get("initial_scale") or DEFAULT_INITIAL_SCALE
        r["body_local"] = c.get("body_local")
        if r["body_local"] is None and c.get("extent") and c.get("body"):
            inv = _inverse(c)
            b = c["body"]
            r["body_local"] = _box_of([inv(b[0], b[1]), inv(b[2], b[1]), inv(b[2], b[3]), inv(b[0], b[3])])
        r["connectors"] = {}
        r["geometry_known"] = bool(c.get("class_extent")) or bool(c.get("extent"))
        out["components"].append(r)
        by[c["name"]] = (r, c)
    for ref, ci in scene["connectors"].items():
        comp = ci.get("component")
        if comp not in by:
            continue
        r, c = by[comp]
        k = {"causality": ci.get("causality"), "class": ci.get("class"), "array_index": ci.get("array_index"),
             "kind": ci.get("kind"), "color": ci.get("color")}
        if ci.get("local") is not None:
            k["local"] = list(ci["local"])
            if ci.get("box_local"):
                k["box_local"] = list(ci["box_local"])
            elif ci.get("box") and c.get("extent"):
                inv = _inverse(c)
                b = ci["box"]
                k["box_local"] = _box_of([inv(b[0], b[1]), inv(b[2], b[1]), inv(b[2], b[3]), inv(b[0], b[3])])
        r["connectors"][ref] = k
    for cn in scene["connections"]:
        out["connections"].append({"from": cn["from"], "to": cn["to"], "color": cn.get("color"),
                                   "thickness": cn.get("thickness"), "inherited_from": cn.get("inherited_from")})
    return out


# ---------------------------------------------------------------- parts

def _snap(v, g=GRID):
    return round(v / g) * g


def _ceil(v, g):
    return math.ceil(v / g - EPS) * g


def _floor(v, g):
    return math.floor(v / g + EPS) * g


def on_pitch(v, pitch):
    return not pitch or abs(v / pitch - round(v / pitch)) < EPS


def _size4(v):
    return max(4.0, round(v / 4) * 4)


class Part:
    def __init__(self, rec, hint, fixed=None):
        self.rec, self.name, self.hint = rec, rec["name"], hint or {}
        ce = rec["class_extent"]
        self.cx1, self.cy1 = min(ce[0][0], ce[1][0]), min(ce[0][1], ce[1][1])
        self.cx2, self.cy2 = max(ce[0][0], ce[1][0]), max(ce[0][1], ce[1][1])
        s = SIZES.get(str(self.hint.get("size", "normal")), 1.0)
        scale = rec.get("initial_scale") or DEFAULT_INITIAL_SCALE
        self.w = _size4((self.cx2 - self.cx1) * scale * s)
        self.h = _size4((self.cy2 - self.cy1) * scale * s)
        self.conns = {ref: k for ref, k in rec["connectors"].items() if k.get("local") is not None}
        self.orient = (0, False)
        self.origin = (0.0, 0.0)
        self.allowed = list(ORIENTS)
        self.group = None
        self.placed = False
        self.locked = {"x": False, "y": False}
        self.fixed = None
        if fixed is not None:  # an existing Placement that must not change (extend mode)
            self.fixed = Placement({"extent": fixed["extent"], "rotation": fixed.get("rotation", 0),
                                    "origin": fixed.get("origin", [0, 0])},
                                   [[self.cx1, self.cy1], [self.cx2, self.cy2]], rec.get("preserveAspectRatio", False))
            self.placed = True
            self.locked = {"x": True, "y": True}

    def P(self, orient=None, origin=None):
        if self.fixed is not None and orient is None and origin is None:
            return self.fixed
        rot, fx = orient or self.orient
        ox, oy = origin or self.origin
        hw, hh = self.w / 2, self.h / 2
        ext = [[hw, -hh], [-hw, hh]] if fx else [[-hw, -hh], [hw, hh]]
        return Placement({"extent": ext, "rotation": rot, "origin": [ox, oy]},
                         [[self.cx1, self.cy1], [self.cx2, self.cy2]], self.rec.get("preserveAspectRatio", False))

    def conn_pos(self, ref, orient=None, origin=None):
        return self.P(orient, origin).apply(*self.conns[ref]["local"])

    def conn_side(self, ref, orient=None):
        P = self.P(orient, None) if orient is not None or self.fixed is not None else self.P()
        lx, ly = self.conns[ref]["local"]
        hw, hh = (self.cx2 - self.cx1) / 2 or 1, (self.cy2 - self.cy1) / 2 or 1
        ls = side_of((lx - P.ccx) / hw, (ly - P.ccy) / hh)
        if ls == "center":
            return "center"
        wx, wy = P.linear(*SIDEV[ls])
        return side_of(round(wx, 9), round(wy, 9))

    def _pts(self, P):
        pts = P.corners()
        b = self.rec.get("body_local")
        if b:
            pts += [P.apply(b[0], b[1]), P.apply(b[2], b[3])]
        pts += [P.apply(*k["local"]) for k in self.conns.values()]
        return pts

    def local_box(self, orient=None):
        """Box around the icon extent, drawn body and connectors, relative to the origin."""
        return _box_of(self._pts(self.P(orient, (0, 0))))

    def box(self):
        if self.fixed is not None:
            return _box_of(self._pts(self.fixed))
        b = self.local_box()
        return [b[0] + self.origin[0], b[1] + self.origin[1], b[2] + self.origin[0], b[3] + self.origin[1]]

    def degree(self, edges):
        return len(edges.get(self.name, []))

    def axis(self):
        """(local vector, directed) - the flow axis through the icon in class coordinates."""
        base = {}
        for ref, k in self.conns.items():
            m = re.sub(r"\[.*?\]", "", ref.split(".", 1)[1]) if "." in ref else ref
            base.setdefault(m, []).append(k["local"])
        mean = lambda L: (sum(p[0] for p in L) / len(L), sum(p[1] for p in L) / len(L))  # noqa: E731
        for a, b in FLOW_PAIRS:
            if a in base and b in base:
                pa, pb = mean(base[a]), mean(base[b])
                return (pb[0] - pa[0], pb[1] - pa[1]), True
        ins = [k["local"] for k in self.conns.values() if k.get("causality") == "input"]
        outs = [k["local"] for k in self.conns.values() if k.get("causality") == "output"]
        acaus = [k["local"] for k in self.conns.values() if not k.get("causality")]
        if ins and (outs or acaus):
            pa, pb = mean(ins), mean(outs or acaus)
            return (pb[0] - pa[0], pb[1] - pa[1]), True
        cc = ((self.cx1 + self.cx2) / 2, (self.cy1 + self.cy2) / 2)
        if len(base) == 1:
            p = mean(next(iter(base.values())))
            v = (p[0] - cc[0], p[1] - cc[1])
            return (v, True) if math.hypot(*v) > 1e-6 else (None, False)
        classes = {k.get("class") for k in self.conns.values()}
        if len(base) == 2:
            # two connectors without inlet/outlet names: an axis without direction; for two
            # different kinds (shaft and electric port, heat port and fluid ports) only when
            # they sit clearly on one axis
            pa, pb = (mean(v) for v in base.values())
            v = (pb[0] - pa[0], pb[1] - pa[1])
            if len(classes) == 1 or min(abs(v[0]), abs(v[1])) < 0.5 * max(abs(v[0]), abs(v[1])):
                return v, False
        return None, False

    def is_signal(self):
        return any(k.get("causality") for k in self.conns.values())

    def apply_hint(self, warn, group_dir=None):
        """Restrict the orientation candidates by the hint (or the group direction)."""
        h = self.hint
        v, directed = self.axis()
        want, axis_only = None, None
        nports = len({re.sub(r"\[.*?\]", "", r) for r in self.conns})
        if h.get("flow"):
            if nports <= 1:
                axis_only = "horizontal" if h["flow"] in ("left", "right") else "vertical"
                warn(f"{self.name}: 'flow' on a part with one connected point read as orient={axis_only}")
            else:
                want = h["flow"]
        elif h.get("port"):
            want = h["port"]
        elif h.get("orient"):
            axis_only = h["orient"]
        elif group_dir and self.is_signal():
            want = group_dir
        if want and v is not None and not directed:
            axis_only = "horizontal" if want in ("left", "right") else "vertical"
            warn(f"{self.name}: no inlet/outlet pair known for its class, '{want}' read as orient={axis_only}")
            want = None
        if (want or axis_only) and v is None:
            warn(f"{self.name}: hint {h or group_dir} ignored, its class has no flow axis")
            return
        keep = []
        for o in ORIENTS:
            wx, wy = self.P(o, (0, 0)).linear(*v) if v is not None else (0, 0)
            s = side_of(round(wx, 9), round(wy, 9))
            d = {"right": "right", "left": "left", "top": "up", "bottom": "down"}.get(s)
            if want and d == want:
                keep.append(o)
            elif axis_only and d in (("left", "right") if axis_only == "horizontal" else ("up", "down")):
                keep.append(o)
        if want or axis_only:
            self.allowed = keep or list(ORIENTS)
        self.allowed.sort(key=orient_penalty)
        self.orient = self.allowed[0]


def orient_penalty(o):
    """Prefer the icon as drawn; a mirror costs a little, a quarter turn a little more, an
    upside-down icon (rotation 180, mirrored or not) more than any line length it saves."""
    rot, fx = o
    return 0.03 * fx + 0.05 * (rot in (90, 270)) + UPSIDE_DOWN * (rot == 180)


# ---------------------------------------------------------------- hints

def load_hints(h, parts, warn):
    names = set(parts)

    def norm(n):
        n = str(n).strip()
        if n in names:
            return n
        if "." in n and n.split(".")[0] in names:
            warn(f"'{n}' read as component '{n.split('.')[0]}'")
            return n.split(".")[0]
        return n
    comps = {}
    for n, v in (h.get("components") or {}).items():
        if str(n).startswith("_"):
            continue
        nn = norm(n)
        if nn not in names:
            warn(f"hint for unknown component '{n}' ignored")
            continue
        comps[nn] = {k: (str(x).lower() if isinstance(x, str) else x) for k, x in (v or {}).items()
                     if not str(k).startswith("_")}
    groups = []
    seen = {}
    for g in h.get("groups") or []:
        mem = []
        for m in g.get("members") or []:
            mm = norm(m)
            if mm not in names:
                warn(f"group {g.get('name')}: unknown member '{m}' ignored")
            elif mm in seen:
                warn(f"group {g.get('name')}: '{mm}' already in group {seen[mm]}, ignored")
            else:
                mem.append(mm)
                seen[mm] = g.get("name")
        if not mem:
            continue
        gname = str(g.get("name") or f"group{len(groups) + 1}")
        if gname in names:
            gname += "_group"
        groups.append({"name": gname, "members": mem, "arrange": str(g.get("arrange") or "row").lower(),
                       "direction": str(g.get("direction") or "").lower() or None})
    rels = []
    gnames = {g["name"] for g in groups}
    for r in h.get("relations") or []:
        if isinstance(r, dict):
            r = [r.get("a"), r.get("rel") or r.get("relation"), r.get("b"), r.get("gap")]
        r = [x for x in r if x is not None]
        if len(r) < 3:
            warn(f"relation {r} ignored: needs [a, relation, b]")
            continue
        a, rel, b = norm(r[0]), str(r[1]).strip().lower().replace(" ", "_"), norm(r[2])
        gap = str(r[3]).lower() if len(r) > 3 else "normal"
        if rel not in RELATIONS:
            warn(f"relation {r} ignored: unknown relation '{rel}'")
            continue
        bad = [x for x in (a, b) if x not in names and x not in gnames]
        if bad:
            warn(f"relation {r} ignored: unknown name {bad}")
            continue
        if a == b:
            warn(f"relation {a} {rel} {b} ignored: a component cannot be placed relative to itself")
            continue
        rels.append((a, rel, b, REL_GAP.get(gap, 1.0)))
    spacing = GAPS.get(str(h.get("spacing") or "normal").lower(), GAPS["normal"])
    return comps, groups, rels, spacing


def edge_plan(stripped, hints, names=None):
    """The model's own connectors that go on an edge of the diagram extent, and which edge:
    the `edge` hint (on the component, or on a group for its connector members; "none"
    keeps one off the edges), else a causal input on the left and an output on the right
    (the MSL and TRANSFORM convention, so signals read left to right). Acausal connectors
    (fluid and heat ports) go on an edge only when a hint names one. names: the components
    that may be put on an edge (extend: the new and freed ones); None: all.
    Returns ({name: edge}, {name: hinted edge or 'none'}, the hints without those
    connectors in relations and groups, notes)."""
    hints = copy.deepcopy(hints or {})
    notes = []
    recs = {r["name"]: r for r in stripped["components"]}

    def eligible(n):
        r = recs.get(n)
        return bool(r and r.get("is_connector") and not r.get("inherited_from") and r.get("visible", True)
                    and r.get("geometry_known", True))

    hinted = {}
    comps = hints.get("components") if isinstance(hints.get("components"), dict) else {}
    asked = [(n, (v or {}).get("edge"), "") for n, v in comps.items()
             if isinstance(v, dict) and v.get("edge") is not None]
    for g in hints.get("groups") or []:
        if isinstance(g, dict) and g.get("edge") is not None:
            asked += [(m, g["edge"], f" (group {g.get('name')})") for m in g.get("members") or []
                      if recs.get(m, {}).get("is_connector")]
    for n, e, via in asked:
        e = str(e).strip().lower()
        if e not in EDGES + ("none",):
            notes.append(f"{n}: edge '{e}'{via} ignored (left, right, top, bottom or none)")
        elif not recs.get(n, {}).get("is_connector"):
            notes.append(f"{n}: edge '{e}'{via} ignored: only the model's own connectors go on an edge")
        elif recs[n].get("inherited_from"):
            notes.append(f"{n}: edge '{e}'{via} ignored: declared in {recs[n]['inherited_from']}, "
                         "drawn by its base class")
        else:
            hinted.setdefault(n, e)
    edges = {}
    for n, r in recs.items():
        if (names is not None and n not in names) or not eligible(n):
            continue
        e = hinted.get(n) or DEFAULT_EDGE.get(r.get("causality"))
        if e and e != "none":
            edges[n] = e
    if not edges:
        return edges, hinted, hints, notes
    why = {n: f"{n} is an interface connector, put on the {e} edge" for n, e in edges.items()}
    dropped = set()
    groups = []
    for g in hints.get("groups") or []:
        mem = [m for m in g.get("members") or [] if str(m).split(".")[0] not in edges]
        if not mem and g.get("members"):
            dropped.add(str(g.get("name")))
            notes.append(f"group {g.get('name')} ignored: all its members are interface connectors on an edge")
            continue
        groups.append(dict(g, members=mem))
    hints["groups"] = groups
    rels = []
    for r in hints.get("relations") or []:
        ends = [r.get("a"), r.get("b")] if isinstance(r, dict) else list(r[:1]) + list(r[2:3])
        hit = [str(x).split(".")[0] for x in ends if x is not None and str(x).split(".")[0] in edges]
        gone = [str(x) for x in ends if x is not None and str(x) in dropped]
        if hit or gone:
            notes.append(f"relation {r} ignored: " + (why[hit[0]] if hit else f"group {gone[0]} is ignored")
                         + " (\"edge\": \"none\" keeps it in the layout)")
            continue
        rels.append(r)
    hints["relations"] = rels
    return edges, hinted, hints, notes


def _edge_slots(items, lo, hi, g=GRID):
    """items: [(target or None, half size along the edge)] in their order along the edge,
    the ones without a target (connected to nothing placed) last. Centres in that order,
    each pair at least their half sizes apart (touching, as the library spaces them), as
    near their targets as that allows (blocks of touching items sit at the mean of their
    targets); the ones without a target follow the last one with a target (all centred on
    the edge when none has one); all inside [lo, hi]; each on the g grid (the pitch), a
    neighbour moved on to the next crossing when touching would put it between two. The
    caller makes hi - lo long enough."""
    n = len(items)
    tg = [t for t, _ in items]
    known = sum(1 for t in tg if t is not None)
    if not known:
        tg, known = [(lo + hi) / 2] * n, n
    off = [0.0] * n  # offset of each item from its block's first centre
    for i in range(1, n):
        off[i] = off[i - 1] + items[i - 1][1] + items[i][1]
    blocks = []  # [first, last, start]: centre of item i = start + off[i] - off[first]
    for i in range(known):
        blocks.append([i, i, tg[i]])
        while len(blocks) > 1:
            a, b = blocks[-2], blocks[-1]
            if a[2] + off[a[1]] - off[a[0]] + items[a[1]][1] + items[b[0]][1] <= b[2] + EPS:
                break
            f, l = a[0], b[1]
            start = sum(tg[k] - (off[k] - off[f]) for k in range(f, l + 1)) / (l - f + 1)
            blocks[-2:] = [[f, l, start]]
    pos = [0.0] * n
    if g == GRID:  # no pitch: the placement as it was before the pitch existed
        for f, l, start in blocks:
            for k in range(f, l + 1):
                pos[k] = _snap(start + off[k] - off[f])
        for k in range(known, n):
            pos[k] = pos[k - 1] + off[k] - off[k - 1]
        for k in range(n):
            low = lo + items[k][1] if k == 0 else pos[k - 1] + items[k - 1][1] + items[k][1]
            pos[k] = max(pos[k], low)
        for k in range(n - 1, -1, -1):
            high = hi - items[k][1] if k == n - 1 else pos[k + 1] - items[k + 1][1] - items[k][1]
            pos[k] = min(pos[k], high)
        return pos
    for f, l, start in blocks:
        pos[f] = _snap(start, g)
        for k in range(f + 1, l + 1):
            pos[k] = _ceil(pos[k - 1] + off[k] - off[k - 1], g)
    for k in range(known, n):
        pos[k] = _ceil(pos[k - 1] + off[k] - off[k - 1], g)
    for k in range(n):  # into the range, keeping the spacing: forwards, then backwards
        low = lo + items[k][1] if k == 0 else pos[k - 1] + items[k - 1][1] + items[k][1]
        pos[k] = max(pos[k], _ceil(low, g))
    for k in range(n - 1, -1, -1):
        high = hi - items[k][1] if k == n - 1 else pos[k + 1] - items[k + 1][1] - items[k][1]
        pos[k] = min(pos[k], _floor(high, g))
    return pos


# ---------------------------------------------------------------- order on one axis

class UF:
    def __init__(self):
        self.p = {}

    def f(self, x):
        self.p.setdefault(x, x)
        while self.p[x] != x:
            self.p[x] = self.p[self.p[x]]
            x = self.p[x]
        return x

    def u(self, a, b):
        self.p[self.f(a)] = self.f(b)


class Axis:
    """Order constraints on one axis: classes (union-find) + 'before' edges, acyclic."""

    def __init__(self, units):
        self.uf = UF()
        for u in units:
            self.uf.f(u)
        self.edges = set()  # (unit_a, unit_b, gapfactor): a before b
        self.touched = set()

    def _cls_edges(self):
        g = defaultdict(set)
        for a, b, _ in self.edges:
            g[self.uf.f(a)].add(self.uf.f(b))
        return g

    def path(self, a, b):
        g, a, b = self._cls_edges(), self.uf.f(a), self.uf.f(b)
        seen, st = {a}, [a]
        while st:
            n = st.pop()
            if n == b:
                return True
            for m in g[n]:
                if m not in seen:
                    seen.add(m); st.append(m)
        return False

    def before(self, a, b, gap=1.0):
        if self.uf.f(a) == self.uf.f(b) or self.path(b, a):
            return False
        self.edges.add((a, b, gap))
        self.touched |= {a, b}
        return True

    def same(self, a, b):
        if self.uf.f(a) == self.uf.f(b):
            return True
        if self.path(a, b) or self.path(b, a):
            return False
        self.uf.u(a, b)
        self.touched |= {a, b}
        return True

    def layers(self, units):
        """Longest-path ranks (a feasible start)."""
        g = self._cls_edges()
        idx = {self.uf.f(u): 0 for u in units}
        order = list(idx)
        for _ in range(len(order) + 1):
            changed = False
            for a in order:
                for b in g[a]:
                    if idx[b] < idx[a] + 1:
                        idx[b] = idx[a] + 1
                        changed = True
            if not changed:
                break
        return idx


def _above(lo, hi):
    v = math.floor(lo + EPS) + 1
    return v if hi is None or v < hi - EPS else (lo + hi) / 2


def _below(hi, lo):
    v = math.ceil(hi - EPS) - 1
    return v if lo is None or v > lo + EPS else (lo + hi) / 2


def _inside(v, lo, hi):
    return (lo is None or v > lo + EPS) and (hi is None or v < hi - EPS)


def _pick(lo, hi, target=None):
    """A rank in the open interval (lo, hi): the target if it fits, else the nearest
    feasible value; without a target the whole number nearest the middle (a value between
    two ranks when no whole number fits)."""
    if target is not None:
        if _inside(target, lo, hi):
            return target
        if lo is not None and target <= lo + EPS:
            return _above(lo, hi)
        return _below(hi, lo)
    if lo is None and hi is None:
        return None
    if lo is None:
        return _below(hi, None)
    if hi is None:
        return _above(lo, None)
    ints = [k for k in range(math.floor(lo) + 1, math.ceil(hi)) if lo + EPS < k < hi - EPS]
    if ints:
        mid = (lo + hi) / 2
        return min(ints, key=lambda k: (abs(k - mid), k))
    return (lo + hi) / 2


# ---------------------------------------------------------------- the placer

class Placer:
    def __init__(self, stripped, hints, pinned=None, edge=None, pitch=PITCH):
        """pinned: {name: component record with extent/rotation/origin} kept as they are.
        edge: {name: edge} interface connectors left out of the placement and put on that
        edge of the extent by pin_edges (edge_plan). pitch: the grid component centres go
        on (0: the 2-unit grid only)."""
        self.s = stripped
        self.pitch = pitch or 0
        self.step = self.pitch or GRID  # what a placed origin is snapped to
        self.edge = dict(edge or {})
        self.warnings = []
        self.parts = {}
        pinned = pinned or {}
        for r in stripped["components"]:
            if not r.get("visible", True):
                continue
            if not r.get("geometry_known", True):
                self.warn(f"{r['name']}: icon geometry unknown, skipped")
                continue
            self.parts[r["name"]] = None
        comps, groups, rels, spacing = load_hints(hints, self.parts, self.warn)
        for r in stripped["components"]:
            if r["name"] in self.parts:
                self.parts[r["name"]] = Part(r, comps.get(r["name"]), pinned.get(r["name"]))
        self.groups = {}
        for g in groups:
            if any(self.parts[m].fixed is not None for m in g["members"]):
                self.warn(f"group {g['name']} ignored: it has an already placed member")
                continue
            self.groups[g["name"]] = g
            for m in g["members"]:
                self.parts[m].group = g["name"]
        self.rels, self.gap = rels, spacing
        self.accepted = []  # (a, relation, b) the placement keeps; set by solve_axes / run_extend
        # connection graph: part -> [(my_ref, other_part, other_ref)]
        self.edges = defaultdict(list)
        for cn in stripped["connections"]:
            a, b = cn["from"], cn["to"]
            pa, pb = self._part_of(a), self._part_of(b)
            if pa and pb and pa != pb and a in self.parts[pa].conns and b in self.parts[pb].conns:
                self.edges[pa].append((a, pb, b))
                self.edges[pb].append((b, pa, a))
        for p in self.parts.values():
            if p.fixed is not None:
                continue
            gd = self.groups[p.group]["direction"] if p.group else None
            if p.group and not gd and self.groups[p.group]["arrange"] in ("row", "signal_flow"):
                gd = "right"
            p.apply_hint(self.warn, gd if p.group else None)

    def warn(self, msg):
        if msg not in self.warnings:
            self.warnings.append(msg)

    def sp(self, v):
        """v on the grid origins (component centres) go on: the pitch, else GRID."""
        return _snap(v, self.step)

    def _part_of(self, ref):
        n = ref.split(".")[0]
        n = re.sub(r"\[.*?\]$", "", n)
        return n if n in self.parts else None

    def unit_of(self, name):
        return self.parts[name].group if name in self.parts and self.parts[name].group else name

    # --- groups -----------------------------------------------------------
    def arrange_group(self, g):
        """Set member origins relative to the group origin; return the group box."""
        mem = [self.parts[m] for m in g["members"]]
        d = g["direction"] or ("down" if g["arrange"] == "column" else "right")
        if g["arrange"] == "signal_flow" and len(mem) > 1:
            self._elk_group(mem, d)
        else:
            horiz = d in ("left", "right")
            seq = mem if d in ("right", "down") else mem[::-1]
            pos = 0.0
            for p in seq:
                pos = self._stack(p, pos, horiz)
        boxes = [p.box() for p in mem]
        return [min(b[0] for b in boxes), min(b[1] for b in boxes), max(b[2] for b in boxes), max(b[3] for b in boxes)]

    def _stack(self, p, pos, horiz):
        """Put p next in a row (horiz) or column starting at pos (its box edge there, the
        centre on the next crossing of the pitch grid at or after it); returns the next pos."""
        b = p.local_box()
        if horiz:
            ox = pos - b[0]
            if self.pitch:
                ox = _ceil(ox, self.pitch)
            p.origin = (ox, self.sp(-(b[1] + b[3]) / 2) if self.pitch else -(b[1] + b[3]) / 2)
            return ox + b[2] + self.gap
        oy = -pos - b[3]
        if self.pitch:
            oy = _floor(oy, self.pitch)
        p.origin = (self.sp(-(b[0] + b[2]) / 2) if self.pitch else -(b[0] + b[2]) / 2, oy)
        return -oy - b[1] + self.gap

    def _elk_group(self, mem, d):
        names = {p.name for p in mem}
        nodes, edges = [], []
        for p in mem:
            b = p.local_box()
            ports = []
            for ref in p.conns:
                if not any(o in names for _, o, _ in [e for e in self.edges[p.name] if e[0] == ref]):
                    continue
                x, y = p.conn_pos(ref, origin=(0, 0))
                ports.append({"id": ref, "x": x, "y": -y, "side": p.conn_side(ref)})
            nodes.append({"id": p.name, "x": b[0], "y": -b[3], "w": b[2] - b[0], "h": b[3] - b[1], "ports": ports})
        k = 0
        done = set()
        for p in mem:
            for ref, o, oref in self.edges[p.name]:
                if o not in names or (oref, ref) in done:
                    continue
                done.add((ref, oref))
                src, dst = ref, oref
                if p.conns[ref].get("causality") == "input":
                    src, dst = oref, ref
                edges.append({"id": f"g{k}", "src": src, "dst": dst})
                k += 1
        try:
            # with a pitch each member is rounded to it afterwards (up to half a step each
            # way), so ELK spaces them a whole step more: the gap survives the rounding
            sp = self.gap + self.pitch
            res = route.run_node({"mode": "elk", "options": {"direction": d.upper(), "nodeNode": sp,
                                                             "betweenLayers": sp},
                                  "nodes": nodes, "edges": edges})
        except route.RouterUnavailable as ex:
            self.warn(f"signal_flow group arranged as a row ({ex})")
            horiz = d in ("left", "right")
            pos = 0.0
            for p in (mem if d in ("right", "down") else mem[::-1]):
                pos = self._stack(p, pos, horiz)
            return
        for p in mem:
            b = p.local_box()
            X, Y = res["nodes"][p.name]["x"], res["nodes"][p.name]["y"]
            p.origin = (self.sp(X - b[0]), self.sp(-Y - b[3]))

    # --- order and ranks ---------------------------------------------------
    def solve_axes(self):
        named = set()
        for a, rel, b, _ in self.rels:
            named |= {self.unit_of(a) if a in self.parts else a, self.unit_of(b) if b in self.parts else b}
        named = {u for u in named if u in self.groups or self.parts[u].fixed is None}
        units = sorted(named, key=lambda u: list(self.parts).index(u) if u in self.parts
                       else len(self.parts) + list(self.groups).index(u))
        cols, rows = Axis(units), Axis(units)
        self.partner = {"col": defaultdict(list), "row": defaultdict(list)}
        self.accepted = []

        def one_place(same_ax, other_ax, x, y):
            # x and y would share a row and a column: one place for two parts
            cx = [u for u in units if same_ax.uf.f(u) == same_ax.uf.f(x)]
            cy = [u for u in units if same_ax.uf.f(u) == same_ax.uf.f(y)]
            return any(other_ax.uf.f(p) == other_ax.uf.f(q) for p in cx for q in cy)
        for a, rel, b, gf in self.rels:
            ua = self.unit_of(a) if a in self.parts else a
            ub = self.unit_of(b) if b in self.parts else b
            if ua not in named or ub not in named:
                continue
            if ua == ub:
                self.warn(f"relation {a} {rel} {b} ignored: both in group {ua}, the group's arrangement decides")
                continue
            ok = True
            if rel == "left_of":
                ok = cols.before(ua, ub, gf)
            elif rel == "right_of":
                ok = cols.before(ub, ua, gf)
            elif rel == "above":
                ok = rows.before(ua, ub, gf)
            elif rel == "below":
                ok = rows.before(ub, ua, gf)
            elif rel in ("same_row", "same_column"):
                same_ax, other_ax = (rows, cols) if rel == "same_row" else (cols, rows)
                if same_ax.uf.f(ua) != same_ax.uf.f(ub) and one_place(same_ax, other_ax, ua, ub):
                    self.warn(f"relation {a} {rel} {b} dropped: with the earlier relations it would put two "
                              f"parts in one place (same row and same column)")
                    continue
                ok = same_ax.same(ua, ub)
            if not ok:
                self.warn(f"relation {a} {rel} {b} dropped: contradicts earlier relations")
                continue
            self.accepted.append((a, rel, b))
            if rel in ("left_of", "right_of"):
                # an x relation gives a fallback row (and above/below a fallback column) to a
                # component nothing else places on that axis
                self.partner["row"][ua].append(ub); self.partner["row"][ub].append(ua)
            elif rel in ("above", "below"):
                self.partner["col"][ua].append(ub); self.partner["col"][ub].append(ua)
        self.units = units
        self.axes = {"col": cols, "row": rows}
        self.spread(rows, cols, "col")
        self.spread(cols, rows, "row")

    def spread(self, same_ax, other_ax, name):
        """Units in one row (same_row) with no order between them on the other axis would
        share a column and be stacked, which breaks the row: order them into columns of their
        own, by their connections (a connector facing right puts its neighbour right of it),
        else in declaration order. The same for a column (same_column) and rows."""
        fwd, back = ("right", "left") if name == "col" else ("bottom", "top")
        classes = defaultdict(list)
        for u in self.units:
            classes[same_ax.uf.f(u)].append(u)
        for mem in classes.values():
            for i, u in enumerate(mem):
                for v in mem[i + 1:]:
                    if other_ax.uf.f(u) == other_ax.uf.f(v) or other_ax.path(u, v) or other_ax.path(v, u):
                        continue
                    vote = 0
                    for m in (self.groups[u]["members"] if u in self.groups else [u]):
                        for ref, o, oref in self.edges[m]:
                            if self.unit_of(o) != v:
                                continue
                            s, so = self.parts[m].conn_side(ref), self.parts[o].conn_side(oref)
                            vote += (s == fwd) + (so == back) - (s == back) - (so == fwd)
                    first, second = (v, u) if vote < 0 else (u, v)
                    if not other_ax.before(first, second):
                        other_ax.before(second, first)

    def unit_links(self):
        """unit -> [(my connector side, other unit, its connector side)] over connections
        between two different ranked units."""
        uset = set(self.units)
        links = defaultdict(list)
        for pname, lst in self.edges.items():
            u = self.unit_of(pname)
            if u not in uset:
                continue
            for ref, o, oref in lst:
                uo = self.unit_of(o)
                if uo not in uset or uo == u:
                    continue
                links[u].append((self.parts[pname].conn_side(ref), uo, self.parts[o].conn_side(oref)))
        return links

    @staticmethod
    def _wish(name, members, links, value, c, uf):
        """What the connections of a unit ask for on one axis (rows grow downwards, columns
        rightwards): a connector facing down wants its neighbour in a later row (an upper
        bound on mine), one facing up an earlier row; two connectors facing each other
        sideways want the same row; two facing the same way (a U-turn) the same row too.
        Returns (lower bound, upper bound, targets), bounds strict, from known ranks only."""
        lo_s = hi_s = None
        targets = []
        if name == "row":
            later, earlier, across = "bottom", "top", ("left", "right")
        else:
            later, earlier, across = "right", "left", ("top", "bottom")
        for u in members:
            for ms, uo, os_ in links[u]:
                r = value(uo)
                if r is None or uf.f(uo) == c:
                    continue
                if ms == os_ and ms in (later, earlier):
                    targets.append(r)
                    continue
                if ms == later or os_ == earlier:
                    hi_s = r if hi_s is None else min(hi_s, r)
                if ms == earlier or os_ == later:
                    lo_s = r if lo_s is None else max(lo_s, r)
                if ms in across and os_ in across:
                    targets.append(r)
        return lo_s, hi_s, targets

    def assign_ranks(self):
        """Rank every unit on both axes. Order relations are hard: a unit is always ranked
        after the units it is ordered after (processing in order pushes later units on).
        Within that, a unit takes the rank its connections ask for (see `_wish`); a unit the
        connections say nothing about takes the rank of the unit its relation on the other
        axis names (a left_of partner's row), else sits right after its predecessors.
        Constrained units settle first, then the rest join."""
        links = self.unit_links()
        self.rank = {}
        for name, ax in self.axes.items():
            uf = ax.uf
            classes = defaultdict(list)
            for u in self.units:
                classes[uf.f(u)].append(u)
            base = ax.layers(self.units)
            preds, succs = defaultdict(set), defaultdict(set)
            for a, b, _ in ax.edges:
                preds[uf.f(b)].add(uf.f(a)); succs[uf.f(a)].add(uf.f(b))
            constrained = {uf.f(u) for u in ax.touched}
            val = {c: None for c in classes}
            degree = {c: sum(len(links[u]) for u in classes[c]) for c in classes}
            order = sorted(classes, key=lambda c: (c not in constrained, base[c], -degree[c]))

            anchored = {c: False for c in classes}

            def solve(c, stage):
                # a successor that only follows (no wish of its own but to come after) never
                # holds a unit back: it is pushed on instead
                lo_h = max((val[p] for p in preds[c] if val[p] is not None), default=None)
                hi_h = min((val[q] for q in succs[c] if val[q] is not None and anchored[q]), default=None)
                if lo_h is not None and hi_h is not None and lo_h >= hi_h - EPS:
                    hi_h = None  # squeezed by its predecessors: push the successors on
                lo_s, hi_s, targets = self._wish(name, classes[c], links, lambda u: val[uf.f(u)], c, uf)
                pr = [val[uf.f(q)] for u in classes[c] for q in self.partner[name][u]
                      if val.get(uf.f(q)) is not None and uf.f(q) != c]
                anchored[c] = bool(targets) or hi_s is not None or bool(pr)
                lo = lo_h if lo_s is None else (lo_s if lo_h is None else max(lo_h, lo_s))
                hi = hi_h if hi_s is None else (hi_s if hi_h is None else min(hi_h, hi_s))
                soft = lo_s is not None or hi_s is not None
                if lo is not None and hi is not None and lo >= hi - EPS:
                    # the connections pull both ways (often an icon still turned the wrong
                    # way): sit between the two sides
                    if not targets and lo_s is not None and hi_s is not None:
                        targets = [(lo_s + hi_s) / 2]
                    lo, hi, soft = lo_h, hi_h, False
                if targets:
                    return _pick(lo, hi, statistics.median_low(targets))
                if soft:
                    return _pick(lo, hi)
                if pr:
                    return _pick(lo_h, hi_h, statistics.median_low(pr))
                if val[c] is not None and _inside(val[c], lo_h, hi_h):
                    return val[c]
                if lo_h is not None:
                    return _above(lo_h, hi_h)
                if hi_h is not None:
                    return _below(hi_h, None)
                if c in constrained or stage == 3:
                    return 0.0
                return None

            for stage, members in ((1, [c for c in order if c in constrained]), (2, order), (3, order)):
                for _ in range(30):
                    changed = False
                    for c in members:
                        v = solve(c, stage)
                        if v is not None:
                            v = round(v, 6)
                        if v != val[c]:
                            val[c] = v
                            changed = True
                    if not changed:
                        break
            for c in classes:
                if val[c] is None:
                    val[c] = 0.0
            self.rank[name] = {u: val[uf.f(u)] for u in self.units}
        # layer index per axis: position among the distinct ranks (empty rows never exist)
        self.lay = {}
        for name in ("col", "row"):
            vals = sorted(set(self.rank[name].values()))
            idx = {v: i for i, v in enumerate(vals)}
            self.lay[name] = {u: idx[self.rank[name][u]] for u in self.units}
        cells = defaultdict(list)
        for u in self.units:
            cells[(self.lay["col"][u], self.lay["row"][u])].append(u)
        self.cells = cells
        for k, us in cells.items():
            if len(us) > 1:
                self.warn(f"cell {k} shared by {us}: stacked top to bottom in that order")

    def gaps_of(self, name):
        out = defaultdict(lambda: 1.0)
        lay = self.lay[name]
        for a, b, gf in self.axes[name].edges:
            i, j = lay[a], lay[b]
            if j > i:
                out[j - 1] = max(out[j - 1], gf)
        return out

    def unit_box(self, u):
        """Box of a unit relative to its own origin (groups are arranged here)."""
        if u in self.groups:
            return self.arrange_group(self.groups[u])
        return self.parts[u].local_box()

    def ubox(self, u):
        if u in self.groups:
            bs = [self.parts[m].box() for m in self.groups[u]["members"]]
            return [min(b[0] for b in bs), min(b[1] for b in bs), max(b[2] for b in bs), max(b[3] for b in bs)]
        return self.parts[u].box()

    def umove(self, u, dx, dy):
        for m in (self.groups[u]["members"] if u in self.groups else [u]):
            p = self.parts[m]
            p.origin = (p.origin[0] + dx, p.origin[1] + dy)

    def grid_coords(self):
        boxes = {u: self.unit_box(u) for u in self.units}
        # a part is aligned on its origin (the centre of its icon extent, what same_row and
        # same_column line up), a group on the centre of its box; the cell is sized
        # symmetrically about that point so connectors sticking out on one side still fit
        anchor = {u: ((b[0] + b[2]) / 2, (b[1] + b[3]) / 2) if u in self.groups else (0.0, 0.0)
                  for u, b in boxes.items()}
        half = {u: (max(anchor[u][0] - b[0], b[2] - anchor[u][0]), max(anchor[u][1] - b[1], b[3] - anchor[u][1]))
                for u, b in boxes.items()}
        if self.pitch:  # a group's offset is rounded to the pitch: room for half a step each way
            half = {u: (h[0] + self.pitch / 2, h[1] + self.pitch / 2) if u in self.groups else h
                    for u, h in half.items()}
        cw, rh = defaultdict(float), defaultdict(float)
        for (ci, ri), us in self.cells.items():
            cw[ci] = max(cw[ci], max(2 * half[u][0] for u in us))
        # Units sharing a cell are stacked in bands across their row. The band belongs to the
        # unit's row class (the units joined by same_row), so a class keeps one height in
        # every cell of the row; classes that share a cell get different bands, everything
        # else sits at the middle of the row.
        ruf = self.axes["row"].uf
        stack_off = {}
        for ri in sorted({r for _, r in self.cells}):
            cells = [us for (_, r), us in self.cells.items() if r == ri]
            clash = defaultdict(set)
            for us in cells:
                cl = [ruf.f(u) for u in us]
                for x in cl:
                    clash[x] |= set(cl) - {x}
            band = {}
            for us in cells:
                for u in us:
                    c = ruf.f(u)
                    if c in band or not clash[c]:
                        continue
                    band[c] = min(k for k in range(len(clash) + 1) if all(band.get(o) != k for o in clash[c]))
            mid = [2 * half[u][1] for us in cells for u in us if ruf.f(u) not in band]
            bh = defaultdict(float)
            for us in cells:
                for u in us:
                    if ruf.f(u) in band:
                        bh[band[ruf.f(u)]] = max(bh[band[ruf.f(u)]], 2 * half[u][1])
            nb = max(bh) + 1 if bh else 0
            stack = sum(bh[k] for k in range(nb)) + self.gap * max(nb - 1, 0)
            rh[ri] = max([stack] + mid)
            tops, y = {}, stack / 2
            for k in range(nb):
                tops[k] = y - bh[k] / 2
                y -= bh[k] + self.gap
            if self.pitch and nb:
                # band centres whole pitch steps apart, each step rounded up so neighbours
                # are never closer than above; the stack centred on the row by a whole step,
                # the row as high as the stack reaches either way
                g = self.pitch
                tops = {0: 0.0}
                for k in range(1, nb):
                    tops[k] = tops[k - 1] - _ceil(bh[k - 1] / 2 + self.gap + bh[k] / 2, g)
                top, bot = bh[0] / 2, tops[nb - 1] - bh[nb - 1] / 2
                sh = _snap(-(top + bot) / 2, g)
                tops = {k: v + sh for k, v in tops.items()}
                rh[ri] = max([2 * max(top + sh, -(bot + sh))] + mid)
            for us in cells:
                for u in us:
                    stack_off[u] = tops[band[ruf.f(u)]] if ruf.f(u) in band else 0.0
        colgap, rowgap = self.gaps_of("col"), self.gaps_of("row")
        ncol, nrow = max(cw) + 1, max(rh) + 1
        # with a pitch, each column (row) centre goes on the next crossing at or after where
        # the cells put it, so neighbours are whole grid steps apart and never closer
        xs, x = {}, 0.0
        for i in range(ncol):
            xs[i] = _ceil(x + cw[i] / 2, self.pitch) if self.pitch else x + cw[i] / 2
            x = xs[i] + cw[i] / 2 + self.gap * colgap[i]
        ys, y = {}, 0.0
        for j in range(nrow):
            ys[j] = _floor(y - rh[j] / 2, self.pitch) if self.pitch else y - rh[j] / 2
            y = ys[j] - rh[j] / 2 - self.gap * rowgap[j]
        for u in self.units:
            cx, cy = xs[self.lay["col"][u]], ys[self.lay["row"][u]] + stack_off[u]
            off = (self.sp(cx - anchor[u][0]), self.sp(cy - anchor[u][1]))
            if u in self.groups:
                for m in self.groups[u]["members"]:
                    p = self.parts[m]
                    p.origin = (p.origin[0] + off[0], p.origin[1] + off[1])
                    p.placed = True
            else:
                self.parts[u].origin = off
                self.parts[u].placed = True

    def compact(self, name):
        """Move each column (row) left (up) until it meets a component it would overlap, one
        it is ordered after, or one it is connected to (connected units in different rows
        were put there by their connectors' sides, so they keep that order); the gap is
        `spacing` (times the relation's gap word)."""
        lay = self.lay[name]
        preds = defaultdict(list)
        for a, b, gf in self.axes[name].edges:
            preds[b].append((a, gf))
        linked = {(u, uo) for u, lst in self.unit_links().items() for _, uo, _ in lst}
        if name == "col":
            fwd = lambda b: (b[0], b[2])  # noqa: E731
            oth = lambda b: (b[1], b[3])  # noqa: E731
        else:
            fwd = lambda b: (-b[3], -b[1])  # noqa: E731
            oth = lambda b: (b[0], b[2])  # noqa: E731
        half = self.gap / 2
        done = []
        for L in sorted(set(lay.values())):
            mem = [u for u in self.units if lay[u] == L]
            move = math.inf
            for u in mem:
                bu = self.ubox(u)
                ou = oth(bu)
                need = -math.inf
                for v in done:
                    bv = self.ubox(v)
                    ov = oth(bv)
                    g = None
                    if (ou[0] < ov[1] + half and ov[0] < ou[1] + half) or (u, v) in linked:
                        g = self.gap
                    rel = [gf for a, gf in preds[u] if a == v]
                    if rel:  # a relation's own gap word decides ("close" may be under spacing)
                        g = self.gap * max(rel)
                    if g is not None:
                        need = max(need, fwd(bv)[1] + g)
                if need > -math.inf:
                    move = min(move, fwd(bu)[0] - need)
            if math.isfinite(move) and move >= self.step:
                d = math.floor(move / self.step) * self.step
                for u in mem:
                    self.umove(u, -d, 0) if name == "col" else self.umove(u, 0, d)
            done += mem

    # --- orientation --------------------------------------------------------
    def facing_cost(self, p, o):
        cost = 0.0
        for ref, other, oref in self.edges[p.name]:
            q = self.parts[other]
            if not q.placed:
                continue
            tx, ty = q.conn_pos(oref)
            mx, my = p.conn_pos(ref, o)
            vx, vy = tx - mx, ty - my
            L = math.hypot(vx, vy)
            s = p.conn_side(ref, o)
            if L < 1e-6 or s == "center":
                continue
            ux, uy = SIDEV[s]
            dot = (ux * vx + uy * vy) / L
            cost += -dot + (1.0 if dot <= 0 else 0.0)
        return cost + orient_penalty(o)

    def orient_pass(self, which, keep_free=False):
        for p in sorted(which, key=lambda p: -p.degree(self.edges)):
            if p.fixed is not None or p.name in self.edge:
                continue
            if len(p.allowed) == 1:
                p.orient = p.allowed[0]
                continue
            if p.group and self.groups[p.group]["arrange"] == "signal_flow" and p.is_signal():
                continue
            old = p.orient
            held = self.held() if keep_free else None
            p.orient = min(p.allowed, key=lambda o: self.facing_cost(p, o))
            if keep_free and (not self.free(p.box(), ignore=p, margin=0) or not held <= self.held()):
                p.orient = old

    # --- unmentioned parts ------------------------------------------------
    def free(self, box, ignore=None, margin=4):
        for q in self.parts.values():
            if not q.placed or q is ignore:
                continue
            b = q.box()
            if (box[0] < b[2] + margin and box[2] > b[0] - margin and
                    box[1] < b[3] + margin and box[3] > b[1] - margin):
                return False
        return True

    def place_near(self, p):
        links = [(ref, o, oref) for ref, o, oref in self.edges[p.name] if self.parts[o].placed]
        if len({o for _, o, _ in links}) >= 2 and self._place_between(p, links):
            return
        cnt = defaultdict(int)
        for _, o, _ in links:
            cnt[o] += 1
        nb = max(cnt, key=lambda o: (cnt[o], self.parts[o].degree(self.edges)))
        ref, _, oref = next(l for l in links if l[1] == nb)
        q = self.parts[nb]
        P = q.conn_pos(oref)
        s = q.conn_side(oref)
        if s == "center":
            qb = q.box()
            s = side_of(P[0] - (qb[0] + qb[2]) / 2, P[1] - (qb[1] + qb[3]) / 2)
            if s == "center":
                s = "right"
        d = SIDEV[s]
        p.placed = True
        p.orient = min(p.allowed, key=lambda o: self._near_cost(p, o, ref, d))
        lx, ly = p.conn_pos(ref, origin=(0, 0))
        b = p.local_box()
        perp = (d[1], d[0])
        if self.pitch:
            # crossings of the pitch grid outward from the aligned spot, fewest grid steps
            # first and, at equal steps, straight out (the line stays straight) first
            g = self.pitch
            bx, by = self.sp(P[0] + d[0] * self.gap - lx), self.sp(P[1] + d[1] * self.gap - ly)
            steps = sorted(((i, k) for i in range(0, max(20, math.ceil(400 / g))) for k in (0, 1, -1, 2, -2)),
                           key=lambda t: (t[0] + abs(t[1]), abs(t[1])))
            cands = ((bx + (d[0] * i + perp[0] * k) * g, by + (d[1] * i + perp[1] * k) * g) for i, k in steps)
        else:
            cands = ((self.sp(P[0] + d[0] * dist - lx + perp[0] * 6 * k),
                      self.sp(P[1] + d[1] * dist - ly + perp[1] * 6 * k))
                     for dist in range(int(self.gap), 400, 4) for k in (0, 1, -1, 2, -2, 3, -3, 4, -4, 6, -6))
        for ox, oy in cands:
            if self.free([b[0] + ox, b[1] + oy, b[2] + ox, b[3] + oy], ignore=p):
                p.origin = (ox, oy)
                self.warn(f"{p.name}: not in any relation, put {s} of {nb} (next to {oref})")
                return
        p.placed = False
        raise RuntimeError(f"no free place for {p.name}")

    def _place_between(self, p, links, radius=80):
        """A part joining two or more placed parts: the free spot nearest the middle of the
        connectors it joins, turned to face them."""
        pts = [self.parts[o].conn_pos(oref) for _, o, oref in links]
        tx, ty = sum(q[0] for q in pts) / len(pts), sum(q[1] for q in pts) / len(pts)
        p.placed = True
        p.origin = (tx, ty)
        p.orient = min(p.allowed, key=lambda o: self.facing_cost(p, o))
        b = p.local_box()
        cx, cy = (b[0] + b[2]) / 2, (b[1] + b[3]) / 2
        # offsets in grid steps, centred on 0, reaching at least `radius` (4 pitch steps
        # for a coarse pitch)
        st = int(self.step)
        n = math.ceil(max(radius, 4 * self.pitch) / st)
        offs = [i * st for i in range(-n, n + 1)]
        cands = sorted(((dx, dy) for dx in offs for dy in offs), key=lambda t: (t[0] ** 2 + t[1] ** 2, t))
        for dx, dy in cands:
            if self.pitch:
                ox, oy = self.sp(tx - cx) + dx, self.sp(ty - cy) + dy
            else:  # no pitch: as before the pitch existed
                ox, oy = _snap(tx - cx + dx), _snap(ty - cy + dy)
            # a part between others sits snug: one grid step of clearance, not two
            if self.free([b[0] + ox, b[1] + oy, b[2] + ox, b[3] + oy], ignore=p, margin=GRID):
                p.origin = (ox, oy)
                self.warn(f"{p.name}: not in any relation, put between "
                          f"{', '.join(sorted({o for _, o, _ in links}))}")
                return True
        p.placed = False
        return False

    def _near_cost(self, p, o, ref, d):
        # the connector should face back towards the neighbour: its side opposite to d
        s = p.conn_side(ref, o)
        want = {(1, 0): "left", (-1, 0): "right", (0, 1): "bottom", (0, -1): "top"}[d]
        return (0 if s == want else 2) + orient_penalty(o)

    def place_rest(self):
        todo = [p for p in self.parts.values() if not p.placed and p.name not in self.edge]
        connected = [p for p in todo if self.edges[p.name]]
        while connected:
            ready = [p for p in connected if any(self.parts[o].placed for _, o, _ in self.edges[p.name])]
            if not ready:
                # a connected cluster with no placed member: start it under the drawing
                p = max(connected, key=lambda p: p.degree(self.edges))
                self._put_row(p, "bottom")
                self.warn(f"{p.name}: its cluster is not in any relation, started under the drawing")
                connected.remove(p)
                continue
            p = max(ready, key=lambda p: sum(self.parts[o].placed for _, o, _ in self.edges[p.name]))
            self.place_near(p)
            connected.remove(p)
        for p in [p for p in todo if not self.edges[p.name]]:
            where = "top-left" if p.rec["short"] == "System" else "top-right" if p.rec["short"] == "UnitTests" \
                else "bottom"
            self._put_row(p, where)
            self.warn(f"{p.name}: unconnected and not in any relation, put {where}")

    def _bounds(self):
        bs = [q.box() for q in self.parts.values() if q.placed]
        if not bs:
            return [0, 0, 0, 0]
        return [min(b[0] for b in bs), min(b[1] for b in bs), max(b[2] for b in bs), max(b[3] for b in bs)]

    def _put_row(self, p, where):
        B = self._bounds()
        b = p.local_box()
        if where == "top-left":
            ox, oy = B[0] - b[0], B[3] + self.gap - b[1]
        elif where == "top-right":
            ox, oy = B[2] - b[2], B[3] + self.gap - b[1]
        else:
            ox, oy = B[0] - b[0], B[1] - self.gap - b[3]
        step, inc = 0, max(4, self.pitch)
        while True:
            o = (self.sp(ox + step), self.sp(oy))
            if self.free([b[0] + o[0], b[1] + o[1], b[2] + o[0], b[3] + o[1]], ignore=p):
                break
            step += inc if where != "top-right" else -inc
        p.origin, p.placed = o, True

    # --- extend mode: place new parts beside fixed ones --------------------
    def place_by_relation(self, p, rels):
        """rels: [(relation as seen from p, other placed part name)]. Scan outward from the
        side the first relation names until the box is free and every relation holds."""
        q = self.parts[rels[0][1]]
        qb = q.box()
        b0 = p.local_box()
        w, h = b0[2] - b0[0], b0[3] - b0[1]
        rel = rels[0][0]
        cx, cy = (qb[0] + qb[2]) / 2, (qb[1] + qb[3]) / 2
        if rel == "left_of":
            start, d = (qb[0] - self.gap - w / 2, cy), (-1, 0)
        elif rel == "right_of":
            start, d = (qb[2] + self.gap + w / 2, cy), (1, 0)
        elif rel == "above":
            start, d = (cx, qb[3] + self.gap + h / 2), (0, 1)
        elif rel == "below":
            start, d = (cx, qb[1] - self.gap - h / 2), (0, -1)
        else:
            self.place_near(p) if any(self.parts[o].placed for _, o, _ in self.edges[p.name]) \
                else self._put_row(p, "bottom")
            start, d = ((p.box()[0] + p.box()[2]) / 2, (p.box()[1] + p.box()[3]) / 2), (1, 0)
        p.placed = True
        p.origin = (start[0] - (b0[0] + b0[2]) / 2, start[1] - (b0[1] + b0[3]) / 2)
        p.orient = min(p.allowed, key=lambda o: self.facing_cost(p, o))
        b = p.local_box()

        def holds(box):
            for r, o in rels:
                ob = self.parts[o].box()
                if r == "left_of" and not box[2] <= ob[0]:
                    return False
                if r == "right_of" and not box[0] >= ob[2]:
                    return False
                if r == "above" and not box[1] >= ob[3]:
                    return False
                if r == "below" and not box[3] <= ob[1]:
                    return False
                if r == "same_row" and not abs((box[1] + box[3]) / 2 - (ob[1] + ob[3]) / 2) < 1e-6:
                    return False
                if r == "same_column" and not abs((box[0] + box[2]) / 2 - (ob[0] + ob[2]) / 2) < 1e-6:
                    return False
            return True
        perp = (d[1], d[0])
        first = None
        # the search reaches 20 pitch steps out and sideways steps of a fifth of the pitch
        # (the same as without a pitch up to a pitch of 20)
        reach, side = max(400, 20 * self.pitch), max(4, self.pitch / 5)
        for dist in range(0, int(reach), 2):
            for k in (0, 1, -1, 2, -2, 3, -3, 4, -4, 6, -6, 8, -8):
                ox = self.sp(start[0] + d[0] * dist + perp[0] * side * k - (b[0] + b[2]) / 2)
                oy = self.sp(start[1] + d[1] * dist + perp[1] * side * k - (b[1] + b[3]) / 2)
                box = [b[0] + ox, b[1] + oy, b[2] + ox, b[3] + oy]
                if self.free(box, ignore=p):
                    if holds(box):
                        p.origin = (ox, oy)
                        return
                    if first is None:
                        first = (ox, oy)
        if first is None:
            p.placed = False
            raise RuntimeError(f"no free place for {p.name}")
        p.origin = first
        self.warn(f"{p.name}: no free place satisfies all its relations; put {rels[0][0]} {rels[0][1]}")

    def run_extend(self):
        new = [p for p in self.parts.values() if p.fixed is None and p.name not in self.edge]
        rel_of = defaultdict(list)
        for a, rel, b, _ in self.rels:
            inv = {"left_of": "right_of", "right_of": "left_of", "above": "below", "below": "above"}
            if a in self.parts and b in self.parts:
                rel_of[a].append((rel, b))
                rel_of[b].append((inv.get(rel, rel), a))
                self.accepted.append((a, rel, b))
        todo = list(new)
        while todo:
            def score(p):
                return (sum(1 for _, o in rel_of[p.name] if self.parts[o].placed),
                        sum(1 for _, o, _ in self.edges[p.name] if self.parts[o].placed))
            p = max(todo, key=score)
            rs = [(r, o) for r, o in rel_of[p.name] if self.parts[o].placed]
            if rs:
                self.place_by_relation(p, rs)
            elif any(self.parts[o].placed for _, o, _ in self.edges[p.name]):
                self.place_near(p)
            else:
                where = "top-left" if p.rec["short"] == "System" else "top-right" \
                    if p.rec["short"] == "UnitTests" else "bottom"
                self._put_row(p, where)
                self.warn(f"{p.name}: not connected to any placed part, put {where}")
            todo.remove(p)
        self.orient_pass(new, keep_free=True)
        self.straighten()
        for p in new:
            p.origin = (_snap(p.origin[0]), _snap(p.origin[1]))
        self.snap_centres(new)
        self.report_unkept()

    # --- relations as placed --------------------------------------------------
    def _rel_box(self, n):
        """A part's icon extent box (same_row/same_column align its centre, the origin); a
        group's box."""
        u = self.unit_of(n) if n in self.parts else n
        if u in self.groups:
            return self.ubox(u)
        return _box_of(self.parts[u].P().corners())

    def rel_holds(self, a, rel, b):
        A, B = self._rel_box(a), self._rel_box(b)
        if rel == "left_of":
            return A[2] <= B[0] + EPS
        if rel == "right_of":
            return A[0] >= B[2] - EPS
        if rel == "above":
            return A[1] >= B[3] - EPS
        if rel == "below":
            return A[3] <= B[1] + EPS
        if rel == "same_row":
            return abs((A[1] + A[3]) - (B[1] + B[3])) / 2 < EPS
        return abs((A[0] + A[2]) - (B[0] + B[2])) / 2 < EPS

    def held(self):
        """Indices of the accepted relations the current positions satisfy."""
        return {i for i, r in enumerate(self.accepted) if self._placed_rel(r) and self.rel_holds(*r)}

    def _placed_rel(self, r):
        for n in (r[0], r[2]):
            mem = self.groups[n]["members"] if n in self.groups else [n]
            if not all(self.parts[m].placed for m in mem):
                return False
        return True

    # --- straighten ---------------------------------------------------------
    def straighten(self):
        order = sorted(self.parts.values(), key=lambda p: -p.degree(self.edges))
        seen = set()
        for p in order:
            for ref, o, oref in self.edges[p.name]:
                key = tuple(sorted([ref, oref]))
                if key in seen:
                    continue
                seen.add(key)
                q = self.parts[o]
                if not (p.placed and q.placed):
                    continue
                sa, sb = p.conn_side(ref), q.conn_side(oref)
                if {sa, sb} == {"left", "right"}:
                    ax, k = "y", 1
                elif {sa, sb} == {"top", "bottom"}:
                    ax, k = "x", 0
                else:
                    continue
                a, b = p.conn_pos(ref), q.conn_pos(oref)
                delta = a[k] - b[k]
                if abs(delta) < 1e-6 or abs(delta) > 40:
                    if abs(delta) < 1e-6:
                        p.locked[ax] = q.locked[ax] = True
                    continue
                if not on_pitch(delta, self.pitch):
                    continue  # a move off the pitch grid: the centre snap would undo it
                for mover, sign in sorted([(q, 1), (p, -1)], key=lambda t: (t[0].locked[ax], t[0].degree(self.edges))):
                    if mover.locked[ax] or mover.fixed is not None:
                        continue
                    old = mover.origin
                    held = self.held()
                    mv = list(old)
                    mv[k] += sign * delta
                    mover.origin = tuple(mv)
                    # never at the cost of a relation: a move that breaks one is not made
                    if self.free(mover.box(), ignore=mover, margin=2) and held <= self.held():
                        p.locked[ax] = q.locked[ax] = True
                        break
                    mover.origin = old

    # --- pitch -------------------------------------------------------------
    def snap_centres(self, parts):
        """Each of `parts` (placed here, not on an edge) whose centre is off the pitch grid
        goes to the nearest crossing where it overlaps nothing and every relation that held
        still holds; with none near, to the nearest crossing, with a note."""
        if not self.pitch:
            return
        g = self.pitch
        for p in parts:
            if p.fixed is not None or p.name in self.edge or not p.placed:
                continue
            ox, oy = p.origin
            if on_pitch(ox, g) and on_pitch(oy, g):
                continue
            held = self.held()
            x0, y0 = _floor(ox, g), _floor(oy, g)
            cands = sorted(((x0 + i * g, y0 + j * g) for i in range(-2, 4) for j in range(-2, 4)),
                           key=lambda o: ((o[0] - ox) ** 2 + (o[1] - oy) ** 2, o))
            for o in cands:
                p.origin = o
                if self.free(p.box(), ignore=p, margin=0) and held <= self.held():
                    break
            else:
                p.origin = (self.sp(ox), self.sp(oy))
                self.warn(f"{p.name}: no free crossing of the {g:g} grid near it; put on the nearest "
                          "(check it for an overlap)")

    # --- run ---------------------------------------------------------------
    def run(self):
        if any(p.fixed is not None for p in self.parts.values()):
            return self.run_extend()
        if self.rels:
            self.solve_axes()
        if self.rels and self.units:
            for it in range(3):
                self.assign_ranks()
                self.grid_coords()
                self.compact("col")
                self.compact("row")
                if it < 2:
                    self.orient_pass([p for p in self.parts.values() if p.placed])
        else:
            self.warn("no relations given: everything placed by the default rule")
        self.place_rest()
        self.orient_pass([p for p in self.parts.values() if not p.group], keep_free=True)
        self.straighten()
        for p in self.parts.values():
            p.origin = (_snap(p.origin[0]), _snap(p.origin[1]))
        self.snap_centres([p for p in self.parts.values() if p.fixed is None])
        self.report_unkept()

    # --- interface connectors on the edges -----------------------------------
    def recentre(self):
        """Move the drawing so its middle is at the origin (multiples of the pitch, else
        of 10)."""
        B = self._bounds()
        g = self.pitch or 10
        cx, cy = _snap((B[0] + B[2]) / 2, g), _snap((B[1] + B[3]) / 2, g)
        for p in self.parts.values():
            if p.fixed is None:
                p.origin = (p.origin[0] - cx, p.origin[1] - cy)

    def body_frame(self, least=None):
        """The extent for the placed body (everything but the edge connectors): its box
        with a margin of two gaps for the lines to the edges, symmetric, half sizes
        multiples of 20 and at least 100 (as set_extent), joined with `least`."""
        B = self._bounds()
        m = 2 * self.gap
        hx = max(100, math.ceil((max(abs(B[0]), abs(B[2])) + m) / 20) * 20)
        hy = max(100, math.ceil((max(abs(B[1]), abs(B[3])) + m) / 20) * 20)
        f = [[-hx, -hy], [hx, hy]]
        if least:
            f = [[min(f[0][0], least[0][0]), min(f[0][1], least[0][1])],
                 [max(f[1][0], least[1][0]), max(f[1][1], least[1][1])]]
        return f

    def _edge_orient(self, p, edge):
        """An input points into the diagram, an output out of it (local +x is the arrow of
        RealInput/RealOutput); an acausal connector keeps its class orientation."""
        caus = p.rec.get("causality")
        if caus == "input":
            return (DIR_ROT[INWARD[edge]], False)
        if caus == "output":
            return (DIR_ROT[edge], False)
        return (0, False)

    def pin_edges(self, frame):
        """Put each connector of self.edge on its edge of `frame`: the side of its extent
        facing the diagram on the border line (an input's tip, an output's back, as MSL and
        TRANSFORM draw them), ordered along the edge as what it connects to is (short lines
        that do not cross), neighbours at least touching. Where an edge is too short, or a
        spot is taken (extend: a part already drawn there), the extent grows by 20 at both
        ends of that edge. Returns the extent used."""
        frame = [list(frame[0]), list(frame[1])]
        on = defaultdict(list)
        order = list(self.parts)
        for n, e in self.edge.items():
            p = self.parts.get(n)
            if p is None:
                continue
            p.orient = self._edge_orient(p, e)
            p.placed = False
            on[e].append(p)
        if not on:
            return frame
        for _ in range(50):
            if self._pin_all(on, frame, order):
                return frame
        self.warn("interface connectors: no free place on their edges; some overlap other parts")
        return frame

    def _pin_all(self, on, frame, order):
        for ps in on.values():
            for p in ps:
                p.placed = False
        # left and right edges first: they may lengthen the frame vertically, which the top
        # and bottom edges then use; a top/bottom growth moves the side borders, so a growth
        # restarts the pinning
        for e in ("left", "right", "top", "bottom"):
            ps = on.get(e)
            if not ps:
                continue
            vert = e in ("left", "right")
            info = []
            for p in ps:
                eb = _box_of(p.P(p.orient, (0, 0)).corners())
                half = ((eb[3] - eb[1]) if vert else (eb[2] - eb[0])) / 2
                pts = [self.parts[o].conn_pos(oref) for _, o, oref in self.edges[p.name]
                       if self.parts[o].placed and o not in self.edge]
                # along the edge in reading order: top to bottom (s = -y), left to right (s = x)
                t = None
                if pts:
                    t = -statistics.fmean(q[1] for q in pts) if vert else statistics.fmean(q[0] for q in pts)
                info.append((p, eb, half, t))
            info.sort(key=lambda r: (r[3] is None, r[3] if r[3] is not None else 0, order.index(r[0].name)))
            lo, hi = (-frame[1][1], -frame[0][1]) if vert else (frame[0][0], frame[1][0])
            need = 2 * sum(r[2] for r in info)
            if need > hi - lo + EPS:
                grow = math.ceil((need - (hi - lo)) / 40) * 20
                if vert:
                    frame[0][1] -= grow; frame[1][1] += grow
                else:
                    frame[0][0] -= grow; frame[1][0] += grow
                return False
            pos = _edge_slots([(r[3], r[2]) for r in info], lo, hi, self.step)
            for (p, eb, half, t), c in zip(info, pos):
                if not self._pin_one(p, eb, e, c, frame, lo + half, hi - half, half):
                    if vert:
                        frame[0][1] -= 20; frame[1][1] += 20
                    else:
                        frame[0][0] -= 20; frame[1][0] += 20
                    return False
        return True

    def _pin_one(self, p, eb, e, c, frame, lo, hi, half):
        """Pin p at along-coordinate c on edge e, or at the nearest free spot in [lo, hi]."""
        def origin(s):
            if e == "left":
                return (frame[0][0] - eb[2], -s - (eb[1] + eb[3]) / 2)
            if e == "right":
                return (frame[1][0] - eb[0], -s - (eb[1] + eb[3]) / 2)
            if e == "top":
                return (s - (eb[0] + eb[2]) / 2, frame[1][1] - eb[1])
            return (s - (eb[0] + eb[2]) / 2, frame[0][1] - eb[3])
        g = self.step
        for k in range(0, int((hi - lo) / g) + 2):
            for s in ((c,) if k == 0 else (c + k * g, c - k * g)):
                if s < lo - EPS or s > hi + EPS:
                    continue
                p.origin = origin(s)
                p.placed = True
                if self.free(p.box(), ignore=p, margin=0):
                    if k:
                        self.warn(f"{p.name}: its spot on the {e} edge is taken; moved {k * g:g} along it")
                    return True
                p.placed = False
        return False

    def report_unkept(self):
        held = self.held()
        for i, (a, rel, b) in enumerate(self.accepted):
            if i not in held:
                self.warn(f"relation {a} {rel} {b} not kept by the final positions")


# ---------------------------------------------------------------- scene out

def _comp_geometry(p, r):
    P = p.P()
    cs = P.corners()
    rec = {"has_placement": True, "visible": True, "bbox": _box_of(cs), "corners": [list(c) for c in cs],
           "extent": [[P.x1, P.y1], [P.x2, P.y2]], "rotation": float(P.rotation),
           "origin": [P.ox, P.oy], "flip_x": P.flip_x, "flip_y": P.flip_y,
           "class_extent": [[p.cx1, p.cy1], [p.cx2, p.cy2]],
           "preserveAspectRatio": r.get("preserveAspectRatio", False),
           "initial_scale": r.get("initial_scale"), "body_local": r.get("body_local")}
    b = r.get("body_local")
    if b:
        bc = [P.apply(b[0], b[1]), P.apply(b[2], b[1]), P.apply(b[2], b[3]), P.apply(b[0], b[3])]
        rec["body"] = _box_of(bc)
    return rec


def _conn_geometry(p, ref, k):
    P = p.P()
    ci = {"ref": ref, "component": p.name, "pos": list(P.apply(*k["local"])), "side": p.conn_side(ref),
          "class": k.get("class"), "causality": k.get("causality"), "kind": k.get("kind"),
          "array": bool(k.get("array_index")), "local": k["local"], "color": k.get("color")}
    if k.get("box_local"):
        bl = k["box_local"]
        ci["box_local"] = bl
        ci["box"] = _box_of([P.apply(bl[0], bl[1]), P.apply(bl[2], bl[3])])
    if k.get("array_index"):
        ci["array_index"] = k["array_index"]
    return ci


def _edge_side(placer, name, ci):
    """A connector pinned to an edge leaves it into the diagram (the router's pin side)."""
    if name in placer.edge:
        ci["side"] = INWARD[placer.edge[name]]
    return ci


def build_scene(stripped, placer, recentre=True, frame=None):
    """The placed scene. recentre: move the drawing's middle to the origin (not when some
    part is pinned, nor after pin_edges). frame: the extent pin_edges used, kept as it is
    (set_extent leaves it)."""
    parts = placer.parts
    if recentre and not any(p.fixed is not None for p in parts.values()):
        placer.recentre()
    comps, conns = [], {}
    for r in stripped["components"]:
        p = parts.get(r["name"])
        if p is None:
            continue
        rec = {k: r.get(k) for k in ("name", "class", "short", "restriction", "is_connector", "dims",
                                     "inherited_from", "causality")}
        rec.update(_comp_geometry(p, r))
        comps.append(rec)
        for ref, k in p.conns.items():
            conns[ref] = _edge_side(placer, p.name, _conn_geometry(p, ref, k))
    for r in stripped["components"]:
        for ref in r["connectors"]:
            conns.setdefault(ref, {"ref": ref, "component": r["name"], "pos": None, "side": None,
                                   "kind": "unresolved"})
    scene = {"model": stripped["model"], "source": "tm_layout place", "source_file": stripped.get("source_file"),
             "diagram": {"extent": [[-100.0, -100.0], [100.0, 100.0]], "extent_from": "tm_layout", "grid": None},
             "components": comps, "connectors": conns,
             "connections": [{"from": c["from"], "to": c["to"], "inherited_from": c.get("inherited_from"),
                              "has_line": False, "points": None, "smooth": None, "color": c.get("color"),
                              "thickness": c.get("thickness")} for c in stripped["connections"]],
             "warnings": [], "layout": {"mode": "place", "guesses": list(placer.warnings)}}
    if frame is not None:
        scene["diagram"].update(extent=[list(frame[0]), list(frame[1])], frame_fixed=True)
    return scene


def set_extent(scene):
    """Smallest symmetric extent (multiple of 20, at least the default 200 x 200) that holds
    every component box and line point. An extent the interface connectors were pinned to
    (diagram.frame_fixed) is kept."""
    if scene["diagram"].get("frame_fixed"):
        return
    xs, ys = [], []
    for c in scene["components"]:
        if c.get("bbox"):
            xs += [c["bbox"][0], c["bbox"][2]]; ys += [c["bbox"][1], c["bbox"][3]]
    for cn in scene["connections"]:
        for p in cn.get("points") or []:
            xs.append(p[0]); ys.append(p[1])
    if not xs:
        return
    hx = max(100, math.ceil((max(abs(min(xs)), abs(max(xs))) + 10) / 20) * 20)
    hy = max(100, math.ceil((max(abs(min(ys)), abs(max(ys))) + 10) / 20) * 20)
    scene["diagram"]["extent"] = [[-hx, -hy], [hx, hy]]


def fill_colors(scene, only=None):
    """A routed line without a colour gets its connector's colour (what apply writes)."""
    for k, cn in enumerate(scene["connections"]):
        if (only is not None and k not in only) or cn.get("color") or not cn.get("points"):
            continue
        for ref in (cn["from"], cn["to"]):
            c = (scene["connectors"].get(ref) or {}).get("color")
            if c:
                cn["color"] = c
                break


def do_route(scene, router, only=None, log=None):
    """Route lines in place: router 'node' (libavoid), 'none'. Returns the new scene and a
    note on what was done."""
    if router == "none":
        return scene, "lines not routed: tools draw them straight"
    layout = scene.get("layout") or {}
    new = route.relayout(scene, "B", only=only)
    new["layout"] = dict(layout, router=new["layout"].get("engine"),
                         skipped_connections=new["layout"].get("skipped_connections"))
    return new, new["layout"]["router"]


def _hide_unwritable(stripped, pinned):
    """An inherited component without a Placement cannot be given one here (it is declared
    in a base class): leave it out of the layout."""
    for r in stripped["components"]:
        if r.get("inherited_from") and r["name"] not in pinned:
            r["visible"] = False


def place(scene, hints, router="node", unwritable=(), pitch=PITCH):
    """Place every component of `scene` from `hints`; returns (placed scene, stripped scene).
    unwritable: indices of connections that cannot carry a Line (writeback.unwritable_lines,
    e.g. a connect inside a for loop): left as `scene` has them, like inherited ones.
    layout["route_only"] lists the connections given new lines. pitch: the grid component
    centres go on (0: off)."""
    stripped = scene if scene.get("stripped") else strip_scene(scene)
    pinned = {c["name"]: c for c in scene.get("components", [])
              if c.get("inherited_from") and c.get("extent") and not scene.get("stripped")}
    _hide_unwritable(stripped, pinned)
    edge, hinted, hints, notes = edge_plan(stripped, hints)
    pl = Placer(stripped, hints, pinned=pinned or None, edge=edge, pitch=pitch)
    for n in notes:
        pl.warn(n)
    if pinned:
        pl.warn(f"inherited components kept where their base class puts them: {sorted(pinned)}")
        pl.run_extend()
    else:
        pl.run()
    frame = None
    if edge:  # the extent from the placed body first, then the interface connectors on it
        if not pinned:
            pl.recentre()
        least = (scene.get("diagram") or scene.get("diagram_in") or {}).get("extent")
        frame = pl.pin_edges(pl.body_frame(least))
    for attempt in range(2):
        new = build_scene(stripped, pl, recentre=not edge, frame=frame)
        new["layout"]["pitch"] = pitch
        if hinted:
            new["layout"]["edges"] = dict(hinted)
        # a connection declared in a base class keeps the Line its base class gives it; one
        # write-back cannot give a Line keeps the one the file has
        only = set()
        skip = set(unwritable)
        for k, (cn, orig) in enumerate(zip(new["connections"], scene.get("connections") or [])):
            if cn.get("inherited_from") or k in skip:
                for key in ("points", "has_line", "smooth", "color", "thickness"):
                    cn[key] = orig.get(key)
            else:
                only.add(k)
        new["layout"]["route_only"] = sorted(only)
        new, note = do_route(new, router, only=only)
        new["layout"]["router_note"] = note
        if not edge or attempt:
            break
        # a routed line that leaves the extent (around the body, say): a larger extent, the
        # connectors pinned to it again, routed again (once)
        grown = _cover(new, frame, only, edge)
        if grown == frame:
            break
        frame = pl.pin_edges(grown)
    fill_colors(new, only)
    set_extent(new)
    return new, stripped


def _cover(scene, frame, only, edge):
    """`frame` grown (by multiples of 20) to hold the interior points of the routed lines
    `only` and every component box but the edge connectors'."""
    (x1, y1), (x2, y2) = frame
    xs, ys = [x1, x2], [y1, y2]
    for c in scene["components"]:
        if c["name"] not in edge and c.get("bbox"):
            xs += [c["bbox"][0], c["bbox"][2]]; ys += [c["bbox"][1], c["bbox"][3]]
    for k in only:
        for p in (scene["connections"][k].get("points") or [])[1:-1]:
            xs.append(p[0]); ys.append(p[1])

    def lo(v, b):
        return b if v >= b - 1 else b - math.ceil((b - v + 10) / 20) * 20

    def hi(v, b):
        return b if v <= b + 1 else b + math.ceil((v - b + 10) / 20) * 20
    return [[lo(min(xs), x1), lo(min(ys), y1)], [hi(max(xs), x2), hi(max(ys), y2)]]


def unknown_end_reason(scene, k):
    """Why connection k cannot be routed: one of its ends has no position. A part declared
    `if <cond>` and off by default gets its own category: its class geometry could not be
    read, which is not the same as a part nobody placed."""
    cn = scene["connections"][k]
    comps = {c["name"]: c for c in scene["components"]}
    for ref in (cn["from"], cn["to"]):
        ci = scene["connectors"].get(ref) or {}
        if not ci.get("pos") and (comps.get(ci.get("component")) or {}).get("conditional_off"):
            return "not routed: conditional, off by default (its connector position is unknown)"
    return "not routed: an end's position is unknown"


def extend(scene, hints, router="node", unwritable=(), repair_ends=False, free=(), pitch=PITCH):
    """Keep every placed component; place the others; route the lines that touch a new
    component or that have no Line yet (and, with repair_ends, lines whose ends are off
    their connectors; without it those are only reported in layout["off_ends"]).
    A component whose Placement omc returns as an expression it cannot evaluate here
    (e.g. origin={x0,0}) is kept as written and left out; so is a Line whose points are
    such an expression.
    unwritable: indices of connections that cannot carry a Line (writeback.unwritable_lines,
    e.g. a connect inside a for loop): left as drawn, like inherited ones.
    free: names of placed components to place again (with their lines), as if new.
    pitch: the grid the parts placed here (new and freed) get their centres on (0: off);
    a placed part is never moved or snapped."""
    from .score import score_scene
    free = set(free)
    stripped = strip_scene(scene)
    pinned = {c["name"]: c for c in scene["components"]
              if c.get("extent") and c.get("has_placement") and c["name"] not in free}
    unknown = sorted(c["name"] for c in scene["components"]
                     if c.get("has_placement") and not c.get("extent") and c["name"] not in free)
    for r in stripped["components"]:
        if r["name"] in unknown:
            r["visible"] = False  # an author's Placement: never moved, never rewritten
    _hide_unwritable(stripped, pinned)
    # a new (or freed) interface connector goes on its edge of the existing extent
    cand = {c["name"] for c in scene["components"] if c["name"] not in pinned and c["name"] not in unknown}
    edge, hinted, hints, notes = edge_plan(stripped, hints or {}, names=cand)
    pl = Placer(stripped, hints, pinned=pinned, edge=edge, pitch=pitch)
    for n in notes:
        pl.warn(n)
    for n in unknown:
        why = next((c.get("unresolved") for c in scene["components"] if c["name"] == n), None)
        pl.warn(f"{n}: has a Placement this tool cannot read ({why or 'not resolved'}); kept as written, "
                "and new parts may land on it")
    new_names = [p.name for p in pl.parts.values() if p.fixed is None]
    if new_names:
        pl.run_extend()
    out = copy.deepcopy(scene)
    if pl.edge:
        frame = [list(v) for v in scene["diagram"]["extent"]]
        grown = pl.pin_edges(frame)
        if grown != frame:  # written only then (writeback: extent_in differs)
            out["diagram"].update(extent=grown, extent_in=frame)
            pl.warn(f"diagram extent grown from {frame} to {grown}: no room on an edge for the interface "
                    "connectors")
    by = {c["name"]: c for c in out["components"]}
    srec = {r["name"]: r for r in stripped["components"]}
    for n in new_names:
        p = pl.parts[n]
        by[n].update(_comp_geometry(p, srec[n]))
        for ref, k in p.conns.items():
            out["connectors"][ref] = _edge_side(pl, n, _conn_geometry(p, ref, k))
    probs = score_scene(scene)["problems"]
    off_refs = {pr["where"] for pr in probs if pr["kind"] == "end_off"}
    only = set()
    reasons = {}
    kept = {}  # connection index -> why an existing line is left as drawn
    skip = set(unwritable)
    for k, cn in enumerate(out["connections"]):
        if cn.get("inherited_from") or k in skip:
            continue
        ends = {(out["connectors"].get(cn["from"]) or {}).get("component"),
                (out["connectors"].get(cn["to"]) or {}).get("component")}
        if cn.get("has_line") and cn.get("points_unresolved"):
            kept[k] = "its Line points are an expression this tool cannot read; left as drawn"
        elif ends & free:
            only.add(k); reasons[k] = "touches a freed component (--free)"
        elif ends & set(new_names):
            only.add(k); reasons[k] = "touches a new component"
        elif cn["from"] in off_refs or cn["to"] in off_refs:
            if not cn.get("points"):
                pass
            elif repair_ends:
                only.add(k); reasons[k] = "an end is off its connector (--repair-ends)"
            else:
                kept[k] = "an end is off its connector; left as drawn (--repair-ends re-routes it)"
        elif not cn.get("has_line") or not cn.get("points"):
            only.add(k); reasons[k] = "has no Line yet"
    for k in sorted(only):
        if not route.routable(out, k):
            only.discard(k)
            kept[k] = unknown_end_reason(out, k)
    out["layout"] = {"mode": "extend", "guesses": list(pl.warnings), "new_components": new_names,
                     "edges": dict(hinted), "pitch": pitch,
                     "freed": sorted(free & set(new_names)),
                     "routed": {str(k): reasons[k] for k in sorted(only)},
                     "kept": {str(k): kept[k] for k in sorted(kept)}}
    out, note = do_route(out, router, only=only)
    out["layout"]["router_note"] = note
    fill_colors(out, only)
    return out, new_names, sorted(only)
