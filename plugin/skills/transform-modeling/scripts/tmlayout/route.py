"""Line routing.

Node back end (layout.mjs): libavoid-js routes lines orthogonally around the component
boxes (two passes: pins leave on their connector's side, then lines libavoid could only
draw straight get free pin directions); elkjs places the members of a signal_flow group.
The Node packages are installed on first use into a cache folder outside the skill
(pinned versions, `npm install --ignore-scripts`).

Bend points are snapped to the grid (default 2) except coordinates shared with a line end,
which stay exactly on the connector.
"""
from __future__ import annotations

import copy
import json
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
NODE_PACKAGES = {"elkjs": "0.12.1", "libavoid-js": "0.4.5"}  # versions the layout was tested with
NODE_TIMEOUT_S = 280


class RouterUnavailable(Exception):
    pass


def node_dir() -> str:
    return os.environ.get("TM_LAYOUT_NODE") or os.path.expanduser("~/.cache/transform-modeling/node")


def _installed(nd: str) -> bool:
    for pkg, ver in NODE_PACKAGES.items():
        p = os.path.join(nd, "node_modules", pkg, "package.json")
        try:
            with open(p) as f:
                if json.load(f).get("version") != ver:
                    return False
        except (OSError, ValueError):
            return False
    return True


def ensure_node(log=None) -> str:
    """Node folder with the pinned packages, installing them on first use. Raises
    RouterUnavailable when Node or npm is missing or the install fails."""
    if not shutil.which("node"):
        raise RouterUnavailable("Node.js (node) not found on PATH")
    nd = node_dir()
    if _installed(nd):
        return nd
    npm = shutil.which("npm")
    if not npm:
        raise RouterUnavailable("npm not found on PATH (needed once to install the router)")
    os.makedirs(nd, exist_ok=True)
    pj = os.path.join(nd, "package.json")
    if not os.path.exists(pj):
        with open(pj, "w") as f:
            json.dump({"name": "transform-modeling-layout", "private": True, "version": "1.0.0"}, f)
    pkgs = [f"{k}@{v}" for k, v in NODE_PACKAGES.items()]
    if log:
        log(f"installing {' '.join(pkgs)} into {nd} (first use)")
    try:
        p = subprocess.run([npm, "install", "--ignore-scripts", "--no-audit", "--no-fund", "--save-exact", *pkgs],
                           cwd=nd, capture_output=True, text=True, timeout=NODE_TIMEOUT_S)
    except subprocess.TimeoutExpired:
        raise RouterUnavailable("npm install timed out")
    if p.returncode != 0 or not _installed(nd):
        raise RouterUnavailable(f"npm install failed: {(p.stderr or p.stdout).strip()[-800:]}")
    return nd


def run_node(job: dict) -> dict:
    nd = ensure_node()
    p = subprocess.run(["node", os.path.join(HERE, "layout.mjs")], input=json.dumps(job), text=True,
                       capture_output=True, cwd=nd, timeout=NODE_TIMEOUT_S,
                       env=dict(os.environ, TM_LAYOUT_NODE=nd))
    if p.returncode != 0:
        raise RouterUnavailable("layout.mjs failed: " + p.stderr[-2000:])
    if p.stderr.strip():
        sys.stderr.write(p.stderr[-2000:])
    return json.loads(p.stdout)


def node_box(c):
    """Box the router keeps clear: the extent box joined with the drawn icon box."""
    b, d = c["bbox"], c.get("body") or c["bbox"]
    return [min(b[0], d[0]), min(b[1], d[1]), max(b[2], d[2]), max(b[3], d[3])]


def routable(scene, k) -> bool:
    cn = scene["connections"][k]
    cons = scene["connectors"]
    comps = {c["name"]: c for c in scene["components"] if c.get("bbox") and c.get("visible", True)}
    a, b = cons.get(cn["from"]) or {}, cons.get(cn["to"]) or {}
    return bool(a.get("pos") and b.get("pos") and a.get("component") in comps and b.get("component") in comps)


def to_job(scene, mode, options=None, only=None):
    cons = scene["connectors"]
    nodes = {}
    for c in scene["components"]:
        if not c.get("bbox") or not c.get("visible", True):
            continue
        b = node_box(c)
        nodes[c["name"]] = {"id": c["name"], "x": b[0], "y": -b[3], "w": b[2] - b[0], "h": b[3] - b[1],
                            "ports": []}
    port_ids = set()
    edges, skipped = [], []
    for k, cn in enumerate(scene["connections"]):
        if only is not None and k not in only:
            continue
        a, b = cons.get(cn["from"]) or {}, cons.get(cn["to"]) or {}
        if not routable(scene, k):
            skipped.append(k)
            continue
        for ci in (a, b):
            if ci["ref"] not in port_ids:
                port_ids.add(ci["ref"])
                nodes[ci["component"]]["ports"].append(
                    {"id": ci["ref"], "x": ci["pos"][0], "y": -ci["pos"][1], "side": ci.get("side")})
        src, dst, rev = a, b, False
        if mode == "elk":
            # orient for a left-to-right flow: signals output->input; acausal right side -> left side
            if a.get("causality") == "input" and b.get("causality") == "output":
                src, dst, rev = b, a, True
            elif not a.get("causality") and not b.get("causality"):
                if a.get("side") in ("left", "top") and b.get("side") in ("right", "bottom"):
                    src, dst, rev = b, a, True
        edges.append({"id": f"e{k}", "src": src["ref"], "dst": dst["ref"], "k": k, "rev": rev})
    return {"mode": mode, "options": options or {}, "nodes": list(nodes.values()),
            "edges": [{"id": e["id"], "src": e["src"], "dst": e["dst"]} for e in edges]}, edges, skipped


def snap(v, g):
    return round(v / g) * g


def snap_route(pts, g):
    """Snap interior coordinates to the grid, except values shared with an end point."""
    if len(pts) <= 2:
        return pts
    s, e = pts[0], pts[-1]
    out = [list(s)]
    for p in pts[1:-1]:
        q = []
        for ax in (0, 1):
            v = p[ax]
            q.append(v if abs(v - s[ax]) < 1e-6 or abs(v - e[ax]) < 1e-6 else snap(v, g))
        out.append(q)
    out.append(list(e))
    clean = [out[0]]
    for p in out[1:]:
        if abs(p[0] - clean[-1][0]) < 1e-9 and abs(p[1] - clean[-1][1]) < 1e-9:
            continue
        clean.append(p)
    i = 1
    while i < len(clean) - 1:
        a, b, c = clean[i - 1], clean[i], clean[i + 1]
        if (abs(a[0] - b[0]) < 1e-9 and abs(b[0] - c[0]) < 1e-9) or (abs(a[1] - b[1]) < 1e-9 and abs(b[1] - c[1]) < 1e-9):
            clean.pop(i)
        else:
            i += 1
    return clean


def reattach(pts, new_start, new_end):
    """Put the line ends exactly on the connectors. Where that makes the first or last
    segment diagonal, insert an elbow that keeps the segment's original direction."""
    pts = [list(p) for p in pts]
    if len(pts) < 2:
        return [list(new_start), list(new_end)]
    horiz_first = abs(pts[0][1] - pts[1][1]) <= abs(pts[0][0] - pts[1][0])
    horiz_last = abs(pts[-1][1] - pts[-2][1]) <= abs(pts[-1][0] - pts[-2][0])
    pts[0], pts[-1] = list(new_start), list(new_end)
    out = [pts[0]]
    for i in range(1, len(pts)):
        a, b = out[-1], pts[i]
        if abs(a[0] - b[0]) > 1e-6 and abs(a[1] - b[1]) > 1e-6:
            if i == 1:
                out.append([b[0], a[1]] if horiz_first else [a[0], b[1]])
            elif i == len(pts) - 1:
                out.append([a[0], b[1]] if horiz_last else [b[0], a[1]])
            else:
                out.append([b[0], a[1]])
        out.append(b)
    return out


def shift_component(c, dx, dy):
    c["bbox"] = [c["bbox"][0] + dx, c["bbox"][1] + dy, c["bbox"][2] + dx, c["bbox"][3] + dy]
    if c.get("body"):
        c["body"] = [c["body"][0] + dx, c["body"][1] + dy, c["body"][2] + dx, c["body"][3] + dy]
    c["corners"] = [[x + dx, y + dy] for x, y in c["corners"]]
    c["origin"] = [c["origin"][0] + dx, c["origin"][1] + dy]


def relayout(scene, variant="B", do_snap=True, options=None, only=None):
    """variant "B"/"avoid": keep placement, route lines (all, or the connection indices in
    `only`) with libavoid. variant "A"/"elk": ELK layered layout of everything."""
    g = ((scene.get("diagram") or {}).get("grid") or [2, 2])[0] or 2
    mode = "elk" if variant in ("elk", "A") else "avoid"
    job, edges, skipped = to_job(scene, mode, options, only)
    new = copy.deepcopy(scene)
    if not edges and mode == "avoid":
        new["layout"] = dict(new.get("layout") or {}, engine="none (nothing to route)", skipped_connections=skipped)
        return new
    res = run_node(job)
    new["layout"] = {"variant": variant, "engine": res["engine"], "snap": do_snap, "skipped_connections": skipped}
    deltas = {}
    if mode == "elk":
        for c in new["components"]:
            if c["name"] in res["nodes"] and c.get("bbox"):
                X, Y = res["nodes"][c["name"]]["x"], res["nodes"][c["name"]]["y"]
                nb = node_box(c)
                dx, dy = X - nb[0], -(Y) - nb[3]
                if do_snap:
                    dx, dy = snap(c["bbox"][0] + dx, g) - c["bbox"][0], snap(c["bbox"][3] + dy, g) - c["bbox"][3]
                deltas[c["name"]] = (dx, dy)
                shift_component(c, dx, dy)
        for ref, ci in new["connectors"].items():
            d = deltas.get(ci.get("component"))
            if d and ci.get("pos"):
                ci["pos"] = [ci["pos"][0] + d[0], ci["pos"][1] + d[1]]
                if ci.get("box"):
                    b = ci["box"]
                    ci["box"] = [b[0] + d[0], b[1] + d[1], b[2] + d[0], b[3] + d[1]]
    for e in edges:
        pts = [[x, -y] for x, y in res["edges"].get(e["id"], [])]
        cn = new["connections"][e["k"]]
        if not pts:
            cn["points"] = None
            cn["has_line"] = False
            continue
        if e["rev"]:
            pts = pts[::-1]
        a, b = new["connectors"][cn["from"]]["pos"], new["connectors"][cn["to"]]["pos"]
        pts = reattach(pts, a, b)
        if do_snap:
            pts = snap_route(pts, g)
        cn["points"] = [[round(x, 4), round(y, 4)] for x, y in pts]
        cn["has_line"] = True
        cn["smooth"] = "None"
        cn["routed"] = True
    if mode == "elk":
        xs, ys = [], []
        for c in new["components"]:
            if c.get("bbox"):
                xs += [c["bbox"][0], c["bbox"][2]]; ys += [c["bbox"][1], c["bbox"][3]]
        for cn in new["connections"]:
            for p in cn.get("points") or []:
                xs.append(p[0]); ys.append(p[1])
        if xs:
            cx, cy = snap((min(xs) + max(xs)) / 2, 10), snap((min(ys) + max(ys)) / 2, 10)
            for c in new["components"]:
                if c.get("bbox"):
                    shift_component(c, -cx, -cy)
            for ci in new["connectors"].values():
                if ci.get("pos") and ci.get("component") in deltas:
                    ci["pos"] = [ci["pos"][0] - cx, ci["pos"][1] - cy]
                    if ci.get("box"):
                        b = ci["box"]
                        ci["box"] = [b[0] - cx, b[1] - cy, b[2] - cx, b[3] - cy]
            for cn in new["connections"]:
                if cn.get("points"):
                    cn["points"] = [[p[0] - cx, p[1] - cy] for p in cn["points"]]
            w = max(max(xs) - min(xs), max(ys) - min(ys)) / 2
            half = max(100, snap(w + 10, 20))
            new["diagram"]["extent"] = [[-half, -half], [half, half]]
    return new
