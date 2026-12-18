"""Diagram geometry of a Modelica model, from OpenModelica's instance API.

`omc` returns the instantiated model (getModelInstance): every component's
class, the classes' extends chains, connector Placements and the connect()
Line annotations in one call. This module does the coordinate arithmetic on
top of it and writes a "scene" (JSON): component boxes, connector positions
and sides, lines.

Placement transform (Modelica spec 18.6, Placement / Transformation):
  1. the component class's Icon coordinate-system extent (inherited through
     extends, default {{-100,-100},{100,100}}) is mapped onto the placement
     extent; reversed extent corners give a flip;
  2. rotation (degrees, counter-clockwise) about {0,0};
  3. shift so {0,0} lands on origin.
A connector of a component is placed by its iconTransformation if given,
else by its transformation, both in the component class's icon coordinates.
A top-level connector of the model itself is placed by its transformation,
and drawn with the connector class's Diagram layer.

Class-level geometry (icon extent, drawn icon box, connector positions in
the class's own coordinates, initialScale) is recorded for every component,
placed or not, so a model without any layout can be placed.
"""
from __future__ import annotations

import gzip
import json
import math
import os
import re
import shutil
import subprocess
import time

DEFAULT_EXTENT = [[-100.0, -100.0], [100.0, 100.0]]
DEFAULT_INITIAL_SCALE = 0.1  # Modelica spec 18.6.1.1: coordinateSystem.initialScale default
OMC_TIMEOUT_S = float(os.environ.get("TM_LAYOUT_OMC_TIMEOUT", "290"))
# Optional guard: stop omc when free memory falls below this many GB (off unless set).
MIN_MEM_AVAILABLE_KB = float(os.environ.get("TM_LAYOUT_MIN_MEM_GB", "0")) * 1024 * 1024


# --------------------------------------------------------------------------
# omc driver
# --------------------------------------------------------------------------

class ToolError(Exception):
    pass


class OverrideLoadError(ToolError):
    """omc could not load the override text (loadString returned false or reported an
    error): the instance it would give is the old class, not the new text."""


def mem_available_kb() -> int:
    try:
        with open("/proc/meminfo") as f:
            for line in f:
                if line.startswith("MemAvailable:"):
                    return int(line.split()[1])
    except OSError:
        pass
    return 1 << 40


def mo_str(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def find_omc(explicit: str | None = None) -> str:
    exe = explicit or os.environ.get("OMC") or shutil.which("omc")
    if not exe or not (os.path.isfile(exe) or shutil.which(exe)):
        raise ToolError("omc (OpenModelica) not found: install it or pass --omc; it is needed to read "
                        "the model's geometry")
    return exe


def run_omc(mos_text: str, work: str, omc: str, timeout: float = OMC_TIMEOUT_S) -> str:
    """Run one omc session (nice 10, 4 threads) on a script; kill only this process on timeout
    or, if TM_LAYOUT_MIN_MEM_GB is set, when free memory drops below it. Returns omc's output."""
    os.makedirs(work, exist_ok=True)
    mos = os.path.join(work, "tm_layout.mos")
    log = os.path.join(work, "tm_layout.omc.log")
    with open(mos, "w", encoding="utf-8") as f:
        f.write(mos_text)
    env = dict(os.environ, OMP_NUM_THREADS="4")
    cmd = ([shutil.which("nice"), "-n", "10"] if shutil.which("nice") else []) + [omc, os.path.basename(mos)]
    t0 = time.perf_counter()
    with open(log, "w") as out:
        p = subprocess.Popen(cmd, cwd=work, stdout=out, stderr=subprocess.STDOUT, env=env,
                             stdin=subprocess.DEVNULL)
        while True:
            try:
                p.wait(timeout=1.0)
                break
            except subprocess.TimeoutExpired:
                pass
            if time.perf_counter() - t0 > timeout:
                p.kill(); p.wait()
                raise ToolError(f"omc timed out after {timeout:.0f} s (log: {log})")
            if MIN_MEM_AVAILABLE_KB and mem_available_kb() < MIN_MEM_AVAILABLE_KB:
                p.kill(); p.wait()
                raise ToolError("free memory below TM_LAYOUT_MIN_MEM_GB: stopped this omc process")
    with open(log, encoding="utf-8", errors="replace") as f:
        return f.read()


def load_lines(libs: list[str], files: list[str]) -> str:
    s = 'loadModel(Modelica); getErrorString();\n'
    for lib in libs + files:
        s += f'loadFile({mo_str(lib)}); getErrorString();\n'
    return s


def get_instance(model: str, libs: list[str], files: list[str], work: str, omc: str,
                 override: tuple[str, str] | None = None, check: bool = False) -> tuple[dict, str, str | None]:
    """Instance JSON of `model`. override = (file name, text): loaded with loadString after the
    libraries, replacing the class it defines (used to read back a written file without
    touching the original). check: also run checkModel. Returns (instance, omc messages,
    checkModel result or None)."""
    work = os.path.abspath(work)
    os.makedirs(work, exist_ok=True)
    out = os.path.join(work, "instance.json")
    err = os.path.join(work, "instance.err")
    chk = os.path.join(work, "check.txt")
    ld = os.path.join(work, "override.load.txt")
    for p in (out, err, chk, ld):
        if os.path.exists(p):
            os.remove(p)
    body = load_lines(libs, files)
    if override:
        ov = os.path.join(work, "override.mo")
        with open(ov, "w", encoding="utf-8", newline="") as f:
            f.write(override[1])
        # a text omc cannot parse leaves the old class loaded: its result must be read
        body += (f'tmLoadOk := loadString(readFile({mo_str(ov)}), {mo_str(override[0])});\n'
                 f'tmLoadErr := getErrorString();\n'
                 f'writeFile({mo_str(ld)}, String(tmLoadOk) + "\\n" + tmLoadErr);\n')
    body += (f'writeFile({mo_str(out)}, getModelInstance({model}, prettyPrint=false));\n'
             f'writeFile({mo_str(err)}, getErrorString());\n')
    if check:
        body += f'writeFile({mo_str(chk)}, checkModel({model}) + "\\n" + getErrorString());\n'
    log = run_omc(body, work, omc)
    if override:
        res = open(ld, encoding="utf-8", errors="replace").read() if os.path.exists(ld) else ""
        first, _, rest = res.partition("\n")
        if first.strip() != "true" or re.search(r"\bError\b", rest):
            raise OverrideLoadError(f"omc could not load the new text of {override[0]}: "
                                    f"loadString returned {first.strip() or 'nothing'}; "
                                    f"{rest.strip()[:800] or log[-800:]}")
    msgs = open(err).read().strip().strip('"').strip() if os.path.exists(err) else ""
    if not os.path.exists(out):
        raise ToolError(f"omc did not return an instance of {model}: {msgs[:1500] or log[-1500:]}")
    txt = open(out, encoding="utf-8").read().strip()
    if not txt or txt in ("{}", "null"):
        raise ToolError(f"omc could not instantiate {model}: {msgs[:1500] or log[-1500:]}")
    try:
        inst = json.loads(txt)
    except json.JSONDecodeError as ex:
        raise ToolError(f"omc returned unreadable JSON for {model}: {ex}")
    if not inst.get("elements") and inst.get("name") != model:
        raise ToolError(f"omc could not instantiate {model}: {msgs[:1500]}")
    check_txt = open(chk, encoding="utf-8", errors="replace").read() if check and os.path.exists(chk) else None
    fill_disabled(inst, libs, files, work, omc, override)
    return inst, msgs, check_txt


_INT = re.compile(r"-?\d+")


def fill_disabled(inst: dict, libs: list[str], files: list[str], work: str, omc: str,
                  override: tuple[str, str] | None = None) -> list[str]:
    """A component whose condition is false (`if use_x` with use_x = false) comes from
    getModelInstance with its Placement and its class's annotation but without the class's
    elements, so its connectors have no position. Read each such class on its own (one more
    omc session; integer modifiers such as nPorts=2 passed on, so connector arrays keep
    their size) and put its elements in. Tools draw these parts and their lines whatever
    the condition, so the layout must place them too. Returns the names filled."""
    comps, _ = collect_top(inst)
    todo = []
    for e, _via in comps:
        t = type_dict(e)
        if e.get("condition") is not False or not t or not t.get("name") or is_connector_type(t):
            continue
        mods = e.get("modifiers") if isinstance(e.get("modifiers"), dict) else {}
        lit = [f"{k}={v.strip()}" for k, v in mods.items() if isinstance(v, str) and _INT.fullmatch(v.strip())]
        todo.append((e, t["name"], "(" + ",".join(lit) + ")" if lit else ""))
    if not todo:
        return []
    # each class with its modifiers, and plain too: a modifier the class refuses on its own
    # (a final parameter, say) must not cost the connectors
    keys = sorted({(c, m) for _, c, m in todo} | {(c, "") for _, c, _ in todo})
    outs = {k: os.path.join(work, f"disabled_{i}.json") for i, k in enumerate(keys)}
    for p in outs.values():
        if os.path.exists(p):
            os.remove(p)
    body = load_lines(libs, files)
    if override:
        body += f'loadString(readFile({mo_str(os.path.join(work, "override.mo"))}), {mo_str(override[0])});\n'
    for (cls, mod), p in outs.items():
        arg = f", modifier={mo_str(mod)}" if mod else ""
        body += f'writeFile({mo_str(p)}, getModelInstance({cls}{arg}, prettyPrint=false)); getErrorString();\n'
    run_omc(body, os.path.join(work, "disabled"), omc)
    def read(p):
        try:
            ci = json.loads(open(p, encoding="utf-8").read()) if os.path.exists(p) else None
        except json.JSONDecodeError:
            return None
        return ci if isinstance(ci, dict) and ci.get("elements") else None

    filled = []
    for e, cls, mod in todo:
        ci = read(outs[(cls, mod)]) or read(outs[(cls, "")])
        if ci:
            e["type"] = ci
            filled.append(e.get("name"))
    return filled


# --------------------------------------------------------------------------
# instance JSON helpers
# --------------------------------------------------------------------------

class Unresolved(Exception):
    pass


def num(v) -> float:
    if isinstance(v, bool):
        raise Unresolved(repr(v))
    if isinstance(v, (int, float)):
        return float(v)
    if isinstance(v, str):
        try:
            return float(v)
        except ValueError:
            pass
    if isinstance(v, dict) and v.get("$kind") == "unary" and v.get("op") == "-":
        return -num(v.get("exp"))
    raise Unresolved(json.dumps(v)[:120])


def pt(v) -> list[float]:
    return [num(v[0]), num(v[1])]


def type_dict(el) -> dict | None:
    t = el.get("type")
    return t if isinstance(t, dict) else None


def find_element(cls: dict, name: str):
    for e in cls.get("elements", []) or []:
        if e.get("$kind") == "component" and e.get("name") == name:
            return e
    for e in cls.get("elements", []) or []:
        if e.get("$kind") == "extends" and isinstance(e.get("baseClass"), dict):
            r = find_element(e["baseClass"], name)
            if r is not None:
                return r
    return None


def coordinate_system(cls: dict, layer: str) -> dict:
    """extent / preserveAspectRatio / grid / initialScale for a class layer, each inherited
    from the first class (itself, then base classes depth first) that gives it.
    Spec defaults: extent {{-100,-100},{100,100}}, preserveAspectRatio=true, initialScale 0.1."""
    found: dict = {}

    def visit(c: dict, path: str):
        ann = c.get("annotation") or {}
        lay = ann.get(layer) if isinstance(ann, dict) else None
        cs = lay.get("coordinateSystem") if isinstance(lay, dict) else None
        if isinstance(cs, dict):
            for k in ("extent", "preserveAspectRatio", "grid", "initialScale"):
                if k in cs and k not in found:
                    found[k] = cs[k]
                    found[k + "_from"] = c.get("name", path)
        for e in c.get("elements", []) or []:
            if e.get("$kind") == "extends" and isinstance(e.get("baseClass"), dict):
                visit(e["baseClass"], path)

    visit(cls, cls.get("name", "?"))
    out = {"extent": DEFAULT_EXTENT, "preserveAspectRatio": True, "grid": None,
           "extent_from": "default", "initialScale": DEFAULT_INITIAL_SCALE}
    try:
        if "extent" in found:
            e = found["extent"]
            out["extent"] = [pt(e[0]), pt(e[1])]
            out["extent_from"] = found["extent_from"]
    except Unresolved:
        pass
    if "preserveAspectRatio" in found and isinstance(found["preserveAspectRatio"], bool):
        out["preserveAspectRatio"] = found["preserveAspectRatio"]
    if "grid" in found:
        try:
            out["grid"] = pt(found["grid"])
        except Unresolved:
            pass
    if "initialScale" in found:
        try:
            v = num(found["initialScale"])
            if v > 0:
                out["initialScale"] = v
        except Unresolved:
            pass
    return out


SHAPE_FIELDS = {  # record name -> (index of extent or points, kind), Modelica spec 18.5
    "Rectangle": (9, "extent"), "Ellipse": (8, "extent"), "Polygon": (8, "points"),
    "Line": (3, "points"), "Bitmap": (3, "extent"),
}
COLOR_FIELD = {"Rectangle": 3, "Ellipse": 3, "Polygon": 3, "Line": 4}  # lineColor / color


def _graphics(cls: dict, layer: str):
    """The layer's graphics, base classes first (they are drawn underneath)."""
    for e in cls.get("elements", []) or []:
        if e.get("$kind") == "extends" and isinstance(e.get("baseClass"), dict):
            yield from _graphics(e["baseClass"], layer)
    ann = cls.get("annotation") or {}
    lay = ann.get(layer) if isinstance(ann, dict) else None
    for g in (lay or {}).get("graphics", []) or [] if isinstance(lay, dict) else []:
        if isinstance(g, dict) and g.get("$kind") == "record":
            yield g


def icon_body_box(cls: dict, layer: str = "Icon"):
    """Bounding box (class coordinates) of the class's layer graphics other than Text,
    including inherited ones; None if there are none. Each graphic's own origin and
    rotation are applied."""
    xs, ys = [], []
    for g in _graphics(cls, layer):
        spec = SHAPE_FIELDS.get(g.get("name"))
        el = g.get("elements") or []
        if spec is None or len(el) <= spec[0] or el[0] is False:
            continue
        try:
            o = pt(el[1]) if el[1] is not None else [0.0, 0.0]
            rot = math.radians(num(el[2]))
            pts = [pt(p) for p in el[spec[0]]]
        except (Unresolved, TypeError, IndexError):
            continue
        if spec[1] == "extent" and len(pts) == 2:
            (a, b), (c2, d) = pts
            pts = [(a, b), (c2, b), (c2, d), (a, d)]
        cr, sr = math.cos(rot), math.sin(rot)
        for x, y in pts:
            xs.append(o[0] + x * cr - y * sr)
            ys.append(o[1] + x * sr + y * cr)
    if not xs:
        return None
    return [min(xs), min(ys), max(xs), max(ys)]


def connector_color(cls: dict):
    """Colour a tool gives a new connection line: the line colour of the connector icon's
    first graphic (Dymola's rule for new connections)."""
    for g in _graphics(cls, "Icon"):
        k = COLOR_FIELD.get(g.get("name"))
        el = g.get("elements") or []
        if k is None or len(el) <= k:
            continue
        c = el[k]
        if isinstance(c, list) and len(c) == 3 and all(isinstance(v, (int, float)) for v in c):
            return [int(v) for v in c]
        return None
    return None


def norm_extent(e):
    (x1, y1), (x2, y2) = e
    return [[min(x1, x2), min(y1, y2)], [max(x1, x2), max(y1, y2)]]


class Placement:
    """Maps points of a class's coordinate system into the parent's coordinates."""

    def __init__(self, transformation: dict, class_extent, preserve_aspect: bool):
        ext = transformation.get("extent")
        if ext is None:
            raise Unresolved("no extent")
        (self.x1, self.y1), (self.x2, self.y2) = pt(ext[0]), pt(ext[1])
        self.rotation = num(transformation.get("rotation", 0))
        o = transformation.get("origin")
        self.ox, self.oy = pt(o) if o is not None else (0.0, 0.0)
        (cx1, cy1), (cx2, cy2) = norm_extent(class_extent)
        self.cx1, self.cy1, self.cx2, self.cy2 = cx1, cy1, cx2, cy2
        w, h = cx2 - cx1, cy2 - cy1
        self.sx = (self.x2 - self.x1) / w if w else 0.0
        self.sy = (self.y2 - self.y1) / h if h else 0.0
        self.mx, self.my = (self.x1 + self.x2) / 2, (self.y1 + self.y2) / 2  # extent centre
        self.ccx, self.ccy = (cx1 + cx2) / 2, (cy1 + cy2) / 2               # class centre
        if preserve_aspect and self.sx and self.sy and abs(abs(self.sx) - abs(self.sy)) > 1e-9:
            s = min(abs(self.sx), abs(self.sy))
            self.sx = math.copysign(s, self.sx)
            self.sy = math.copysign(s, self.sy)
        self.flip_x = self.x1 > self.x2
        self.flip_y = self.y1 > self.y2
        r = math.radians(self.rotation)
        self.c, self.s = math.cos(r), math.sin(r)

    def linear(self, dx: float, dy: float) -> tuple[float, float]:
        """Direction vector through scale/flip and rotation (no translation)."""
        x, y = dx * self.sx, dy * self.sy
        return x * self.c - y * self.s, x * self.s + y * self.c

    def apply(self, px: float, py: float) -> tuple[float, float]:
        # 1. class extent -> placement extent (centre to centre; flips via sign of sx, sy)
        x = self.mx + (px - self.ccx) * self.sx
        y = self.my + (py - self.ccy) * self.sy
        # 2. rotation about {0,0}; 3. shift to origin
        return (x * self.c - y * self.s + self.ox, x * self.s + y * self.c + self.oy)

    def corners(self):
        return [self.apply(x, y) for x, y in ((self.cx1, self.cy1), (self.cx2, self.cy1),
                                              (self.cx2, self.cy2), (self.cx1, self.cy2))]


def side_of(vx: float, vy: float) -> str:
    if abs(vx) < 1e-9 and abs(vy) < 1e-9:
        return "center"
    if abs(vx) >= abs(vy):
        return "right" if vx > 0 else "left"
    return "top" if vy > 0 else "bottom"


def short_class(name: str) -> str:
    return name.rsplit(".", 1)[-1] if name else "?"


def causality(t: dict | None, el: dict) -> str | None:
    """'input', 'output' or None: the element's own prefix, else its connector class's
    (an `input`/`output` prefix, or a Real/Boolean/Integer Input/Output by name), else the
    first base class's that says (a connector that extends RealInput)."""
    d = (el.get("prefixes") or {}).get("direction")
    if d in ("input", "output"):
        return d
    seen = 0
    while t and seen < 20:
        seen += 1
        d = (t.get("prefixes") or {}).get("direction")
        if d in ("input", "output"):
            return d
        n = t.get("name", "")
        if re.search(r"(Real|Boolean|Integer)Input$", n):
            return "input"
        if re.search(r"(Real|Boolean|Integer)Output$", n):
            return "output"
        t = next((e["baseClass"] for e in t.get("elements", []) or []
                  if e.get("$kind") == "extends" and isinstance(e.get("baseClass"), dict)), None)
    return None


def is_connector_type(t: dict | None) -> bool:
    return bool(t) and "connector" in str(t.get("restriction", ""))


GRAPHIC_RESTRICTIONS = ("model", "block", "connector", "expandable connector", "class")


def cref_str(c: dict) -> str:
    out = []
    for p in c.get("parts", []):
        s = p.get("name", "?")
        if p.get("subscripts"):
            s += "[" + ",".join(sub_str(x) for x in p["subscripts"]) + "]"
        out.append(s)
    return ".".join(out)


def array_element(sub: dict, part: dict):
    """(k, n): 1-based flat index of a subscripted connector-array element and the array
    size, or (None, None) if not a literal element of a known-size array."""
    subs = part.get("subscripts")
    dims = (sub.get("dims") or {}).get("typed")
    if not subs or not dims or len(subs) != len(dims):
        return None, None
    try:
        size = [int(str(d)) for d in dims]
        idx = [int(s) if isinstance(s, int) else int(str(s)) for s in subs]
    except (ValueError, TypeError):
        return None, None
    k = 0
    for i, d in zip(idx, size):
        if not 1 <= i <= d:
            return None, None
        k = k * d + (i - 1)
    n = 1
    for d in size:
        n *= d
    return k + 1, n


def sub_str(x) -> str:
    if isinstance(x, (int, str)):
        return str(x)
    if isinstance(x, dict) and x.get("$kind") == "cref":
        return cref_str(x)
    if isinstance(x, dict) and x.get("$kind") == "range":
        mid = [sub_str(x["step"])] if x.get("step") is not None else []
        return ":".join([sub_str(x.get("start"))] + mid + [sub_str(x.get("stop"))])
    return json.dumps(x)


def enum_name(v):
    if isinstance(v, dict):
        return v.get("name")
    return v


def _box(pts):
    return [min(p[0] for p in pts), min(p[1] for p in pts), max(p[0] for p in pts), max(p[1] for p in pts)]


# --------------------------------------------------------------------------
# instance -> scene
# --------------------------------------------------------------------------

def collect_top(inst: dict):
    """Top-level components and connections, including those inherited via extends."""
    comps, conns = [], []

    def visit(c: dict, via: str | None):
        for e in c.get("elements", []) or []:
            k = e.get("$kind")
            if k == "extends" and isinstance(e.get("baseClass"), dict):
                visit(e["baseClass"], e["baseClass"].get("name"))
            elif k == "component":
                comps.append((e, via))
        for cn in c.get("connections", []) or []:
            conns.append((cn, via))

    visit(inst, None)
    return comps, conns


def scene_from_instance(inst: dict, source: str | None = None) -> dict:
    warnings: list[str] = []
    model = inst.get("name", "?")
    dcs = coordinate_system(inst, "Diagram")
    src = inst.get("source") if isinstance(inst.get("source"), dict) else {}
    scene = {
        "model": model,
        "source": source,
        "source_file": src.get("filename"),
        "source_lines": [src.get("lineStart"), src.get("lineEnd")] if src else None,
        "diagram": {"extent": norm_extent(dcs["extent"]), "extent_from": dcs["extent_from"],
                    "grid": dcs["grid"]},
        "components": [],
        "connectors": {},
        "connections": [],
        "warnings": warnings,
    }
    comps, conns = collect_top(inst)
    placements: dict[str, Placement | None] = {}
    elems: dict[str, dict] = {}
    classgeo: dict[str, dict] = {}

    for e, via in comps:
        if e.get("generated"):
            continue
        t = type_dict(e)
        name = e.get("name")
        ann = e.get("annotation") or {}
        plc = ann.get("Placement") if isinstance(ann, dict) else None
        restriction = (t or {}).get("restriction", "")
        graphic = restriction in GRAPHIC_RESTRICTIONS or "connector" in restriction
        if not plc and not graphic:
            continue
        if (e.get("prefixes") or {}).get("variability") in ("parameter", "constant") and not plc:
            continue
        top_conn = is_connector_type(t)
        rec = {"name": name, "class": (t or {}).get("name", str(e.get("type"))),
               "short": short_class((t or {}).get("name", str(e.get("type")))),
               "restriction": restriction, "has_placement": bool(plc), "inherited_from": via,
               "is_connector": top_conn, "dims": (e.get("dims") or {}).get("typed"),
               "visible": True, "bbox": None}
        if top_conn:
            rec["causality"] = causality(t, e)  # the edge rule: inputs left, outputs right
        if e.get("condition") is False:
            rec["conditional_off"] = True  # declared `if <cond>`, off with the default parameters
        # class-level geometry, placed or not: a top-level connector is drawn with its class's
        # Diagram layer (spec 18.6.1), anything else with its Icon layer
        if t:
            cs = coordinate_system(t, "Diagram" if top_conn else "Icon")
            icon_cs = coordinate_system(t, "Icon")
            bb = icon_body_box(t, "Diagram") if top_conn else None
            if bb is None:
                bb = icon_body_box(t, "Icon")
        else:
            cs = icon_cs = {"extent": DEFAULT_EXTENT, "preserveAspectRatio": True, "extent_from": "default",
                            "initialScale": DEFAULT_INITIAL_SCALE}
            bb = None
        rec.update({"class_extent": norm_extent(cs["extent"]), "class_extent_from": cs.get("extent_from"),
                    "preserveAspectRatio": cs["preserveAspectRatio"],
                    "initial_scale": icon_cs.get("initialScale", DEFAULT_INITIAL_SCALE), "body_local": bb})
        classgeo[name] = cs
        elems[name] = e
        placements[name] = None
        if plc:
            if plc.get("visible") is False:
                rec["visible"] = False
            tr = plc.get("transformation")
            if tr is None and not top_conn:
                tr = plc.get("iconTransformation")
                if tr is not None:
                    warnings.append(f"{name}: Placement has only iconTransformation")
            if tr is None:
                rec["has_placement"] = False
                warnings.append(f"{name}: Placement without transformation")
            else:
                try:
                    P = Placement(tr, cs["extent"], cs["preserveAspectRatio"])
                    placements[name] = P
                    cs_ = P.corners()
                    if bb is not None:
                        rec["body"] = _box([P.apply(bb[0], bb[1]), P.apply(bb[2], bb[1]),
                                            P.apply(bb[2], bb[3]), P.apply(bb[0], bb[3])])
                    rec.update({
                        "bbox": _box(cs_),
                        "corners": [list(c) for c in cs_],
                        "extent": [[P.x1, P.y1], [P.x2, P.y2]], "rotation": P.rotation,
                        "origin": [P.ox, P.oy], "flip_x": P.flip_x, "flip_y": P.flip_y,
                    })
                except Unresolved as ex:
                    rec["has_placement"] = True
                    rec["unresolved"] = str(ex)
                    warnings.append(f"{name}: unresolved placement {ex}")
        scene["components"].append(rec)

    def connector_info(cref: dict) -> dict:
        parts = cref.get("parts", [])
        key = cref_str(cref)
        info = {"ref": key, "component": None, "pos": None, "side": None, "box": None,
                "class": None, "causality": None, "array": False, "kind": "unresolved"}
        if not parts:
            return info
        top = parts[0]["name"]
        info["component"] = top
        P = placements.get(top)
        e = elems.get(top)
        if e is None:
            info["kind"] = "unknown component"
            return info
        t = type_dict(e)
        if is_connector_type(t):
            info["class"] = t.get("name")
            info["causality"] = causality(t, e)
            info["color"] = connector_color(t)
            info["kind"] = "top connector" if len(parts) == 1 else "top connector member"
            ce = classgeo[top]["extent"]
            info["local"] = [(ce[0][0] + ce[1][0]) / 2, (ce[0][1] + ce[1][1]) / 2]
            if P is not None:
                info["pos"] = list(P.apply(P.ccx, P.ccy))
                info["box"] = _box(P.corners())
                # outward side of a top-level connector: towards the nearest diagram border
                (dx1, dy1), (dx2, dy2) = scene["diagram"]["extent"]
                x, y = info["pos"]
                d = {"left": x - dx1, "right": dx2 - x, "bottom": y - dy1, "top": dy2 - y}
                info["side"] = min(d, key=d.get)
            return info
        if len(parts) < 2 or t is None:
            info["kind"] = "not a connector"
            return info
        sub = find_element(t, parts[1]["name"])
        if sub is None:
            info["kind"] = "connector not found"
            return info
        st = type_dict(sub)
        if not is_connector_type(st):
            info["kind"] = "nested component"
            return info
        info["class"] = st.get("name")
        info["causality"] = causality(st, sub)
        info["color"] = connector_color(st)
        info["array"] = bool(sub.get("dims")) or bool(parts[1].get("subscripts"))
        info["kind"] = "component connector" if len(parts) == 2 else "component connector member"
        sann = sub.get("annotation") or {}
        splc = sann.get("Placement") if isinstance(sann, dict) else None
        if not splc:
            info["kind"] += " (no placement in class)"
            return info
        tr = splc.get("iconTransformation") or splc.get("transformation")
        info["layer"] = "iconTransformation" if splc.get("iconTransformation") is not None else "transformation"
        try:
            ccs = coordinate_system(st, "Icon")
            Q = Placement(tr, ccs["extent"], ccs["preserveAspectRatio"])
        except Unresolved as ex:
            info["kind"] += f" (unresolved: {ex})"
            return info
        # connector centre in the component class's coordinates, then to the diagram.
        # An element of a connector array (ports[i]) is drawn by Dymola "evenly distributed
        # on the connector, according to index number ... from the first extent point"
        # (Dymola User Manual, "Array of connectors"); taken along the longer side of the
        # connector's placement extent (its height when square), element k of n at
        # fraction (k - 0.5)/n from the first extent point.
        lx, ly = Q.ccx, Q.ccy
        k, n = array_element(sub, parts[1])
        if k is not None:
            f = (k - 0.5) / n
            if abs(Q.x2 - Q.x1) > abs(Q.y2 - Q.y1) and Q.sx:
                lx = Q.ccx + ((Q.x1 + f * (Q.x2 - Q.x1)) - Q.mx) / Q.sx
            elif Q.sy:
                ly = Q.ccy + ((Q.y1 + f * (Q.y2 - Q.y1)) - Q.my) / Q.sy
            info["array_index"] = [k, n]
        lc = Q.apply(lx, ly)
        info["local"] = list(lc)
        info["box_local"] = _box(Q.corners())
        if P is None:
            return info
        info["pos"] = list(P.apply(*lc))
        info["box"] = _box([P.apply(*c) for c in Q.corners()])
        # outward side: where the connector sits relative to the class centre
        hw = (P.cx2 - P.cx1) / 2 or 1.0
        hh = (P.cy2 - P.cy1) / 2 or 1.0
        lside = side_of((lc[0] - P.ccx) / hw, (lc[1] - P.ccy) / hh)
        unit = {"right": (1, 0), "left": (-1, 0), "top": (0, 1), "bottom": (0, -1)}.get(lside)
        if unit is None:
            info["side"] = "center"
        else:
            wx, wy = P.linear(*unit)
            info["side"] = side_of(round(wx, 9), round(wy, 9))
        return info

    for cn, via in conns:
        lhs, rhs = cn.get("lhs", {}), cn.get("rhs", {})
        a, b = connector_info(lhs), connector_info(rhs)
        for c in (a, b):
            scene["connectors"].setdefault(c["ref"], c)
        ann = cn.get("annotation") or {}
        line = ann.get("Line") if isinstance(ann, dict) else None
        rec = {"from": a["ref"], "to": b["ref"], "inherited_from": via, "has_line": bool(line),
               "points": None, "smooth": None, "color": None, "thickness": None}
        if line:
            try:
                rec["points"] = [pt(p) for p in line.get("points", [])] or None
            except Unresolved as ex:
                rec["points_unresolved"] = str(ex)  # its author drew it; unreadable here, never re-routed
                warnings.append(f"connect({a['ref']},{b['ref']}): unresolved points {ex}")
            rec["smooth"] = (enum_name(line.get("smooth")) or "Smooth.None").split(".")[-1]
            rec["color"] = line.get("color")
            rec["thickness"] = line.get("thickness")
        scene["connections"].append(rec)
    return scene


def summary_text(scene: dict) -> str:
    comps = scene["components"]
    conns = scene["connections"]
    placed = sum(1 for c in comps if c.get("bbox"))
    lines = [f"{scene['model']}: {len(comps)} components ({placed} placed), "
             f"{len(conns)} connections ({sum(1 for c in conns if c['points'])} with Line points), "
             f"diagram extent {scene['diagram']['extent']} (from {scene['diagram']['extent_from']})"]
    for c in comps:
        if c.get("bbox"):
            b = c["bbox"]
            fl = ("x" if c.get("flip_x") else "") + ("y" if c.get("flip_y") else "")
            lines.append(f"  {c['name']:<22} {c['short']:<26} box=({b[0]:.0f},{b[1]:.0f})-({b[2]:.0f},{b[3]:.0f})"
                         f" rot={c.get('rotation', 0):.0f} flip={fl or '-'}")
        else:
            lines.append(f"  {c['name']:<22} {c['short']:<26} NO PLACEMENT")
    for w in scene["warnings"]:
        lines.append(f"  ! {w}")
    return "\n".join(lines)


def load_instance(path: str) -> dict:
    op = gzip.open if path.endswith(".gz") else open
    with op(path, "rt") as f:
        txt = f.read().strip()
    if not txt:
        raise ValueError("empty instance")
    return json.loads(txt)
