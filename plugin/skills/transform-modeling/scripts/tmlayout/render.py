#!/usr/bin/env python3
"""Scene renderer: scene JSON -> SVG, and a PNG drawn with Pillow from the same
primitives when Pillow is installed (without it: SVG only).

What is drawn: the diagram extent (grey frame), component boxes (the class
icon extent after placement) with instance name and short class name, a small
filled corner marking where the class's own top-left corner landed (shows
flips and rotation), connector dots with a tick on their outward side
(blue = causal signal, grey = acausal, red ring = unresolved position), and
the connection lines in their own colour (Smooth.Bezier drawn as the spline).
With --problems, line ends off their connector get a red ring and lines through
a component box are drawn dashed red.

"""
from __future__ import annotations

import json
import math
import os

from .score import bezier_polyline, score_scene

try:
    from PIL import Image, ImageDraw, ImageFont
except ImportError:  # PNG is optional
    Image = None


def rgb(c, default=(0, 0, 0)):
    try:
        return tuple(int(v) for v in c[:3])
    except Exception:  # noqa: BLE001
        return default


class View:
    def __init__(self, scene, scale, pad=12):
        xs, ys = [], []
        (ex1, ey1), (ex2, ey2) = scene["diagram"]["extent"]
        xs += [ex1, ex2]; ys += [ey1, ey2]
        for c in scene["components"]:
            if c.get("bbox"):
                xs += [c["bbox"][0], c["bbox"][2]]; ys += [c["bbox"][1], c["bbox"][3]]
        for c in scene["connections"]:
            for p in c.get("points") or []:
                xs.append(p[0]); ys.append(p[1])
        for ci in scene["connectors"].values():
            if ci.get("pos"):
                xs.append(ci["pos"][0]); ys.append(ci["pos"][1])
        self.x0, self.x1 = min(xs) - pad, max(xs) + pad
        self.y0, self.y1 = min(ys) - pad, max(ys) + pad
        self.s = scale
        self.W = int((self.x1 - self.x0) * scale)
        self.H = int((self.y1 - self.y0) * scale) + 18

    def p(self, x, y):
        return ((x - self.x0) * self.s, (self.y1 - y) * self.s + 18)


def primitives(scene, problems=False):
    """Yield drawing primitives shared by the SVG and PNG back ends."""
    prims = []
    (ex1, ey1), (ex2, ey2) = scene["diagram"]["extent"]
    prims.append(("rect", [(ex1, ey1), (ex2, ey1), (ex2, ey2), (ex1, ey2)], (200, 200, 200), None, 1))
    bad_ends, bad_lines = set(), set()
    if problems:
        r = score_scene(scene)
        for p in r["problems"]:
            if p["kind"] == "end_off":
                bad_ends.add(p["where"])
            if p["kind"] == "through_box":
                bad_lines.add(p["where"])
    for c in scene["components"]:
        if not c.get("corners"):
            continue
        cs = [tuple(p) for p in c["corners"]]
        fill = (235, 242, 250) if not c.get("is_connector") else (250, 240, 220)
        prims.append(("rect", cs, (90, 110, 140), fill, 1))
        # class top-left corner (cx1, cy2) is corners[3]; mark it with a small triangle
        a, b, d = cs[3], cs[2], cs[0]
        f = 0.18
        tri = [a, (a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f),
               (a[0] + (d[0] - a[0]) * f, a[1] + (d[1] - a[1]) * f)]
        prims.append(("poly", tri, None, (90, 110, 140), 1))
        bx = c["bbox"]
        cx, cy = (bx[0] + bx[2]) / 2, (bx[1] + bx[3]) / 2
        prims.append(("text", (cx, cy), c["name"], (20, 20, 20), 1.0))
        prims.append(("text", (cx, cy - (bx[3] - bx[1]) * 0.22 - 2), c["short"][:18], (90, 90, 90), 0.8))
    for k, c in enumerate(scene["connections"]):
        pts = c.get("points")
        if not pts:
            a = scene["connectors"].get(c["from"], {}).get("pos")
            b = scene["connectors"].get(c["to"], {}).get("pos")
            if a and b:
                prims.append(("line", [tuple(a), tuple(b)], (220, 0, 220), None, 1, True))
            continue
        dp = bezier_polyline(pts) if c.get("smooth") == "Bezier" else [tuple(p) for p in pts]
        col = rgb(c.get("color"), (0, 0, 0))
        dashed = f"{c['from']}->{c['to']}" in bad_lines
        prims.append(("line", dp, (220, 0, 0) if dashed else col, None, 2 if dashed else 1, dashed))
    for ref, ci in scene["connectors"].items():
        if not ci.get("pos"):
            continue
        x, y = ci["pos"]
        col = (0, 0, 160) if ci.get("causality") else (110, 110, 110)
        prims.append(("dot", (x, y), col, 1.2))
        tick = {"left": (-3, 0), "right": (3, 0), "top": (0, 3), "bottom": (0, -3)}.get(ci.get("side"))
        if tick:
            prims.append(("line", [(x, y), (x + tick[0], y + tick[1])], col, None, 1, False))
    for c in scene["connections"]:
        pts = c.get("points")
        if not pts:
            continue
        for end, ref in ((pts[0], c["from"]), (pts[-1], c["to"])):
            if ref in bad_ends:
                prims.append(("ring", tuple(end), (220, 0, 0), 2.5))
    return prims


def to_svg(scene, scale=4.0, problems=False):
    v = View(scene, scale)
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{v.W}" height="{v.H}" '
           f'viewBox="0 0 {v.W} {v.H}" font-family="sans-serif">',
           f'<rect width="{v.W}" height="{v.H}" fill="white"/>',
           f'<text x="4" y="13" font-size="12">{esc(scene["model"])}</text>']
    for pr in primitives(scene, problems):
        k = pr[0]
        if k in ("rect", "poly"):
            pts = " ".join(f"{a:.1f},{b:.1f}" for a, b in (v.p(*p) for p in pr[1]))
            stroke = f'rgb{pr[2]}' if pr[2] else "none"
            fill = f'rgb{pr[3]}' if pr[3] else "none"
            out.append(f'<polygon points="{pts}" stroke="{stroke}" fill="{fill}" stroke-width="{pr[4]}"/>')
        elif k == "line":
            pts = " ".join(f"{a:.1f},{b:.1f}" for a, b in (v.p(*p) for p in pr[1]))
            dash = ' stroke-dasharray="4,3"' if pr[5] else ""
            out.append(f'<polyline points="{pts}" stroke="rgb{pr[2]}" fill="none" stroke-width="{pr[4]}"{dash}/>')
        elif k == "dot":
            x, y = v.p(*pr[1])
            out.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{pr[3] * scale / 2:.1f}" fill="rgb{pr[2]}"/>')
        elif k == "ring":
            x, y = v.p(*pr[1])
            out.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{pr[3] * scale / 2:.1f}" fill="none" '
                       f'stroke="rgb{pr[2]}" stroke-width="2"/>')
        elif k == "text":
            x, y = v.p(*pr[1])
            fs = max(7, 2.6 * scale * pr[4])
            out.append(f'<text x="{x:.1f}" y="{y:.1f}" font-size="{fs:.0f}" text-anchor="middle" '
                       f'fill="rgb{pr[3]}">{esc(pr[2])}</text>')
    out.append("</svg>")
    return "\n".join(out)


def esc(s):
    return str(s).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def _font(size):
    try:
        return ImageFont.load_default(size=size)
    except TypeError:
        return ImageFont.load_default()


def to_png_image(scene, scale=4.0, problems=False, title=None):
    v = View(scene, scale)
    img = Image.new("RGB", (max(v.W, 200), v.H), "white")
    d = ImageDraw.Draw(img)
    d.text((4, 2), title or scene["model"], fill=(0, 0, 0), font=_font(12))
    for pr in primitives(scene, problems):
        k = pr[0]
        if k in ("rect", "poly"):
            d.polygon([v.p(*p) for p in pr[1]], outline=pr[2], fill=pr[3], width=pr[4])
        elif k == "line":
            pts = [v.p(*p) for p in pr[1]]
            if pr[5]:
                for i in range(len(pts) - 1):
                    _dashed(d, pts[i], pts[i + 1], pr[2], pr[4])
            else:
                d.line(pts, fill=pr[2], width=pr[4])
        elif k == "dot":
            x, y = v.p(*pr[1]); r = pr[3] * scale / 2
            d.ellipse([x - r, y - r, x + r, y + r], fill=pr[2])
        elif k == "ring":
            x, y = v.p(*pr[1]); r = pr[3] * scale / 2
            d.ellipse([x - r, y - r, x + r, y + r], outline=pr[2], width=2)
        elif k == "text":
            x, y = v.p(*pr[1])
            f = _font(int(max(8, 2.6 * scale * pr[4])))
            d.text((x, y), str(pr[2]), fill=pr[3], font=f, anchor="mm")
    return img


def _dashed(d, a, b, col, w, on=5, off=4):
    L = math.hypot(b[0] - a[0], b[1] - a[1])
    if L == 0:
        return
    t = 0.0
    while t < L:
        t2 = min(L, t + on)
        d.line([(a[0] + (b[0] - a[0]) * t / L, a[1] + (b[1] - a[1]) * t / L),
                (a[0] + (b[0] - a[0]) * t2 / L, a[1] + (b[1] - a[1]) * t2 / L)], fill=col, width=w)
        t += on + off


def render(scene, base, scale=4.0, problems=False, png=True):
    os.makedirs(os.path.dirname(os.path.abspath(base)), exist_ok=True)
    with open(base + ".svg", "w") as f:
        f.write(to_svg(scene, scale, problems))
    paths = [base + ".svg"]
    if png and Image is not None:
        to_png_image(scene, scale, problems).save(base + ".png")
        paths.append(base + ".png")
    return paths


def side_by_side(scenes, titles, out_png, scale=4.0, problems=True):
    if Image is None:
        raise RuntimeError("a side-by-side sheet needs Pillow (pip install pillow); single SVGs do not")
    imgs = [to_png_image(s, scale, problems, t) for s, t in zip(scenes, titles)]
    W = sum(i.width for i in imgs) + 10 * (len(imgs) - 1)
    H = max(i.height for i in imgs)
    sheet = Image.new("RGB", (W, H), (255, 255, 255))
    x = 0
    for i in imgs:
        sheet.paste(i, (x, 0))
        x += i.width + 10
        if x < W:
            ImageDraw.Draw(sheet).line([(x - 5, 0), (x - 5, H)], fill=(120, 120, 120), width=2)
    sheet.save(out_png)
    return out_png
