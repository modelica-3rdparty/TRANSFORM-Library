"""Starter hints file: every component and connection of the model, with empty relations.

Keys starting with `_` are notes for the person or agent filling it in; the placer ignores
them.
"""
from __future__ import annotations

import re

from .extract import side_of


def _class_side(c, local):
    ce = c.get("class_extent") or [[-100, -100], [100, 100]]
    cx, cy = (ce[0][0] + ce[1][0]) / 2, (ce[0][1] + ce[1][1]) / 2
    hw, hh = (ce[1][0] - ce[0][0]) / 2 or 1, (ce[1][1] - ce[0][1]) / 2 or 1
    return side_of((local[0] - cx) / hw, (local[1] - cy) / hh)


def template(scene: dict) -> dict:
    comps = [c for c in scene["components"] if c.get("visible", True) and not c.get("inherited_from")]
    about = {}
    for c in comps:
        conns = {}
        for ref, ci in scene["connectors"].items():
            if ci.get("component") != c["name"] or ci.get("local") is None:
                continue
            member = ref.split(".", 1)[1] if "." in ref else ref
            member = re.sub(r"\[.*?\]", "[]", member)
            kind = ci.get("causality") or "acausal"
            conns.setdefault(member, f"{_class_side(c, ci['local'])} ({kind})")
        desc = c["short"]
        if conns:
            desc += ": " + ", ".join(f"{k} {v}" for k, v in sorted(conns.items()))
        if c.get("has_placement"):
            desc += "  [already placed]"
        about[c["name"]] = desc
    lines = []
    for cn in scene["connections"]:
        if cn.get("inherited_from"):
            continue
        lines.append(f"{cn['from']} -- {cn['to']}")
    return {
        "spacing": "normal",
        "components": {c["name"]: {} for c in comps},
        "relations": [],
        "groups": [],
        "_about": {
            "how": "Fill in relations ([a, left_of|right_of|above|below|same_row|same_column, b, gap]), "
                   "per-component flow/orient/port/size, and groups. Delete component entries you leave "
                   "empty if you like. Keys starting with _ are ignored. The model's own inputs go on "
                   "the left edge and outputs on the right; 'edge': left|right|top|bottom|none on one "
                   "of its connectors (or a group) changes that.",
            "components (class: connector side in the unrotated icon)": about,
            "connections": lines,
        },
    }
