"""Write a laid-out scene back into the model's .mo text, annotations only.

- each component declaration gets its `Placement(transformation(...))` added or replaced
  (other Placement arguments, e.g. iconTransformation or visible, and every other
  annotation item such as Dialog stay as they are);
- each connect equation gets `Line(points=...)` added or replaced; its colour, thickness
  and pattern stay; a missing colour becomes the connector's colour; `smooth` is dropped
  (a routed line is a polyline);
- the class annotation gets a Diagram coordinateSystem extent when the layout needs a
  larger one.
Nothing else in the file changes. `verify` proves it: the annotation-free text before and
after must be identical (motext.canonical), the annotation content other than the layout
fields must be identical (motext.annotation_changes), omc must load the new text without
an error and read it back to the same scores, and checkModel must pass. A failed check
means nothing is written.
"""
from __future__ import annotations

import os

from . import motext as mt
from .extract import OverrideLoadError, get_instance, scene_from_instance
from .score import HARD, SOFT, score_scene

COMPARE_KEYS = HARD + SOFT + ("no_line", "bends_max", "end_unresolved")


class WriteError(Exception):
    pass


def _color(scene, cn):
    for ref in (cn["from"], cn["to"]):
        c = (scene["connectors"].get(ref) or {}).get("color")
        if c:
            return c
    return None


def _match_connects(scene, node):
    """connection index -> (index into node.connects, reversed) for each connection of the
    scene declared in this class (inherited ones are left out); a connection not found in
    the class text is absent. Equal pairs match the connect equations in text order."""
    out, used = {}, set()
    for k, cn in enumerate(scene["connections"]):
        if cn.get("inherited_from"):
            continue
        for i, t in enumerate(node.connects):
            if i in used:
                continue
            if (t.a, t.b) == (cn["from"], cn["to"]) or (t.b, t.a) == (cn["from"], cn["to"]):
                out[k] = (i, (t.a, t.b) != (cn["from"], cn["to"]))
                used.add(i)
                break
    return out


def unwritable_lines(scene, text):
    """Connections of `scene` declared in this class that write-back cannot give a Line, as
    {connection index: why}: a connect inside a for loop (one Line cannot serve every
    iteration) or one not found in the class text. `place` and `extend` leave these lines
    as the file has them, so the score they print is the score of what gets written.
    Inherited connections are not listed: their Line belongs to the base class, and place
    and extend keep it as it is."""
    node = mt.find_class(text, scene["model"])
    hits = _match_connects(scene, node)
    out = {}
    for k, cn in enumerate(scene["connections"]):
        if cn.get("inherited_from"):
            continue
        if k not in hits:
            out[k] = "not found in the class text: write-back cannot give it a Line"
        elif node.connects[hits[k][0]].in_loop:
            out[k] = "inside a for loop: one Line cannot serve every iteration (tools draw it straight)"
    return out


def _has_line(text, t):
    """The connect equation t carries a Line annotation in the text."""
    if not t.ann:
        return False
    return mt.find_item(mt.items(text, t.ann.open + 1, t.ann.close), "Line") is not None


def build_text(scene, text, comps=None, conns=None, extent=True):
    """New text with the scene's placements and lines. comps: names to write (None: every
    placed component declared in this class); conns: connection indices to write (None:
    every connection with points declared here). Returns (text, notes, unwritten): unwritten
    is the set of connection indices whose Line could not be written (e.g. inside a for
    loop) and that the file leaves without a Line. One inside a for loop whose connect
    already carries a Line keeps that Line, as the scene from place or extend does."""
    node = mt.find_class(text, scene["model"])
    nl = mt.newline_of(text)
    ed = mt.Editor(text)
    notes = []
    unwritten = set()
    decls = {d.name: d for d in node.decls}
    for c in scene["components"]:
        if comps is not None and c["name"] not in comps:
            continue
        if not c.get("extent") or c.get("inherited_from"):
            continue
        d = decls.get(c["name"])
        if d is None:
            notes.append(f"{c['name']}: declaration not found in the class text, not written")
            continue
        mt.set_placement(ed, d, mt.transformation_text(c["extent"], c.get("rotation", 0), c["origin"]), nl)
    hits = _match_connects(scene, node)
    for k, cn in enumerate(scene["connections"]):
        if conns is not None and k not in conns:
            continue
        if cn.get("inherited_from") or not cn.get("points"):
            continue
        if k not in hits:
            notes.append(f"connect({cn['from']}, {cn['to']}): not found in the class text, not written")
            unwritten.add(k)
            continue
        i, rev = hits[k]
        t = node.connects[i]
        if t.in_loop:
            if not _has_line(text, t):
                notes.append(f"connect({t.a}, {t.b}): inside a for loop, left without a Line (tools draw it straight)")
                unwritten.add(k)
            continue
        pts = cn["points"][::-1] if rev else cn["points"]
        mt.set_line(ed, t, mt.pts_text(pts), _color(scene, cn), nl)
    if extent:
        new_ext = scene["diagram"].get("extent")
        old_ext = scene["diagram"].get("extent_in")
        if new_ext and old_ext is not None and _ext_key(new_ext) != _ext_key(old_ext):
            if not mt.set_diagram_extent(ed, node, new_ext, nl):
                notes.append("diagram extent not written (empty class body)")
    return ed.result(), notes, unwritten


def _ext_key(e):
    return tuple(round(float(v), 6) for p in e for v in p)


def verify(scene, old_text, new_text, model, libs, files, path, work, omc, conns_written=None):
    """Checks a new text before it is written. Returns (ok, report lines, re-read scene)."""
    rep = []
    ok = True
    if mt.canonical(old_text) != mt.canonical(new_text):
        return False, ["FAIL: text outside annotations changed (canonical forms differ) - not written"], None
    rep.append("ok: text outside annotations byte-identical")
    lost = mt.annotation_changes(old_text, new_text)
    if lost:
        return False, (["FAIL: annotation content other than the layout changed - not written"]
                       + ["  " + x for x in lost[:10]]), None
    rep.append("ok: other annotation content kept")
    try:
        inst, msgs, chk = get_instance(model, libs, files, work, omc, override=(path, new_text), check=True)
    except OverrideLoadError as ex:
        return False, rep + [f"FAIL: {ex}"[:900]], None
    rep.append("ok: omc loads the new text")
    back = scene_from_instance(inst, path)
    # the edge hints the layout was made with (score: interface_off_edge) are not in the file
    back["layout"] = {"edges": (scene.get("layout") or {}).get("edges") or {}}
    if chk is None or "completed successfully" not in chk:
        # the same check on the original text: a failure it already has is not the layout's
        try:
            _, _, chk0 = get_instance(model, libs, files, work, omc, override=(path, old_text), check=True)
        except OverrideLoadError:
            chk0 = None
        if chk0 is not None and "completed successfully" not in chk0:
            rep.append("note: omc checkModel fails on the original text too (not caused by the layout): "
                       + chk0.strip()[:300])
        else:
            ok = False
            rep.append("FAIL: omc checkModel of the new text: " + (chk or "no result").strip()[:600])
    else:
        rep.append("ok: omc checkModel passed")
    a = score_scene(scene)["metrics"]
    b = score_scene(back)["metrics"]
    diff = {k: (a.get(k), b.get(k)) for k in COMPARE_KEYS if a.get(k) != b.get(k)}
    if diff:
        ok = False
        rep.append(f"FAIL: omc reads the new text back differently from the layout: {diff}")
    else:
        rep.append(f"ok: read back with the same scores (hard={b['hard']} crossings={b['crossings']} "
                   f"bends={b['bends_total']})")
    return ok, rep, back
