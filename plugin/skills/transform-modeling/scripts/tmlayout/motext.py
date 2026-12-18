"""Modelica source text: find a class's component declarations, connect equations and class
annotation, and edit annotation text only.

Write-back rule: everything outside `annotation(...)` stays byte-identical. `canonical()`
removes every annotation (with the whitespace just before it, and the `;` of a class
annotation that stands alone); a written file is accepted only if its canonical text equals
the original's. That check does not use the parser below, so a parser mistake cannot hide
a change.

Files are read and written with `read_text` / `write_text` (UTF-8 with surrogateescape, no
newline translation), so bytes that are not touched round-trip exactly.
"""
from __future__ import annotations

import os
import re
import tempfile

_TOK = re.compile(r"""
 (?P<ws>[\s﻿]+)
|(?P<cmt>//[^\n]*|/\*.*?\*/)
|(?P<str>"(?:\\.|[^"\\])*")
|(?P<id>'(?:\\.|[^'\\])*'|[A-Za-z_][A-Za-z0-9_]*)
|(?P<num>(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?)
|(?P<op>.)
""", re.S | re.X)

CLASS_KW = {"model", "block", "class", "connector", "package", "record", "function", "type", "operator"}
EL_PREFIX = {"encapsulated", "partial", "replaceable", "redeclare", "final", "inner", "outer",
             "expandable", "impure", "pure"}
TYPE_PREFIX = {"flow", "stream", "discrete", "parameter", "constant", "input", "output"}
OPEN, CLOSE = "([{", ")]}"


class ParseError(Exception):
    pass


class Tok:
    __slots__ = ("kind", "s", "e", "text")

    def __init__(self, kind, s, e, text):
        self.kind, self.s, self.e, self.text = kind, s, e, text

    def __repr__(self):
        return f"Tok({self.kind},{self.text!r}@{self.s})"


def read_text(path: str) -> str:
    with open(path, encoding="utf-8", errors="surrogateescape", newline="") as f:
        return f.read()


def write_text(path: str, text: str) -> None:
    """Write atomically (temp file in the same folder, then rename), keeping the file mode."""
    d = os.path.dirname(os.path.abspath(path))
    mode = os.stat(path).st_mode & 0o7777 if os.path.exists(path) else None
    fd, tmp = tempfile.mkstemp(prefix=".tm_layout.", suffix=".mo", dir=d)
    try:
        with os.fdopen(fd, "w", encoding="utf-8", errors="surrogateescape", newline="") as f:
            f.write(text)
        if mode is not None:
            os.chmod(tmp, mode)
        os.replace(tmp, path)
    except BaseException:
        if os.path.exists(tmp):
            os.remove(tmp)
        raise


def tokenize(text: str, offset: int = 0, end: int | None = None) -> list[Tok]:
    out = []
    end = len(text) if end is None else end
    pos = offset
    while pos < end:
        m = _TOK.match(text, pos, end)
        k = m.lastgroup
        out.append(Tok(k, m.start(), m.end(), m.group()))
        pos = m.end()
    return out


def significant(toks: list[Tok]) -> list[Tok]:
    return [t for t in toks if t.kind not in ("ws", "cmt")]


def _is(t: Tok, word: str) -> bool:
    return t.kind in ("id", "op") and t.text == word


def match(T: list[Tok], i: int) -> int:
    """T[i] opens a bracket; index of the bracket that closes it."""
    depth = 0
    for j in range(i, len(T)):
        t = T[j]
        if t.kind != "op":
            continue
        if t.text in OPEN:
            depth += 1
        elif t.text in CLOSE:
            depth -= 1
            if depth == 0:
                return j
    raise ParseError(f"unbalanced bracket at offset {T[i].s}")


def skip_to_semicolon(T: list[Tok], i: int) -> int:
    while i < len(T):
        t = T[i]
        if t.kind == "op" and t.text in OPEN:
            i = match(T, i) + 1
            continue
        if _is(t, ";"):
            return i
        i += 1
    raise ParseError("missing ';'")


# --------------------------------------------------------------------------
# canonical form (the byte-identity proof)
# --------------------------------------------------------------------------

def canonical(text: str) -> str:
    """The text with every annotation removed: `annotation (...)` plus the whitespace right
    before it; when the annotation stands alone (the previous significant token is `;`) and
    a `;` follows it (only whitespace between), that `;` too."""
    out, pos = [], 0
    for s, e, _, _ in _annotation_cuts(text):
        out.append(text[pos:s])
        pos = e
    out.append(text[pos:])
    return "".join(out)


def _annotation_cuts(text: str) -> list[tuple[int, int, int, int]]:
    """(start, end) of each cut canonical() makes, with the offsets of the annotation's
    `(` and `)`."""
    toks = tokenize(text)
    cut = []
    n = len(toks)
    i = 0
    while i < n:
        t = toks[i]
        if t.kind == "id" and t.text == "annotation":
            j = i + 1
            while j < n and toks[j].kind in ("ws", "cmt"):
                j += 1
            if j < n and _is(toks[j], "("):
                depth, k = 0, j
                while k < n:
                    if toks[k].kind == "op" and toks[k].text in OPEN:
                        depth += 1
                    elif toks[k].kind == "op" and toks[k].text in CLOSE:
                        depth -= 1
                        if depth == 0:
                            break
                    k += 1
                if k >= n:
                    raise ParseError("unbalanced annotation")
                s = t.s
                p = i - 1
                while p >= 0 and toks[p].kind == "ws":
                    s = toks[p].s
                    p -= 1
                q = p
                while q >= 0 and toks[q].kind in ("ws", "cmt"):
                    q -= 1
                e = toks[k].e
                po, pc = toks[j].s, toks[k].s
                if q >= 0 and _is(toks[q], ";"):
                    r = k + 1
                    while r < n and toks[r].kind == "ws":
                        r += 1
                    if r < n and _is(toks[r], ";"):
                        e = toks[r].e
                        k = r
                cut.append((s, e, po, pc))
                i = k + 1
                continue
        i += 1
    return cut


# the fields a layout writes; every other piece of annotation content must survive a write
LAYOUT_FIELDS = (("Placement", "transformation"), ("Line", "points"), ("Line", "smooth"), ("Line", "color"),
                 ("Diagram", "coordinateSystem", "extent"))


def _flat(text: str, s: int, e: int) -> str:
    return "".join(t.text for t in significant(tokenize(text, s, e)))


def _norm_args(text: str, s: int, e: int, path: tuple, colors: list) -> str:
    out = []
    for it in items(text, s, e):
        p = path + (it.name,)
        if p == ("Line", "color"):
            colors.append(_flat(text, it.s, it.e))
        if p in LAYOUT_FIELDS:
            continue
        if it.args_open is not None:
            inner = _norm_args(text, it.args_open + 1, it.args_close, p, colors)
            if not inner and p[0] in ("Placement", "Line", "Diagram"):
                continue  # emptied by removing layout fields: nothing of the author's is left
            out.append(_flat(text, it.s, it.args_open) + "(" + inner + ")" + _flat(text, it.args_close + 1, it.e))
        else:
            out.append(_flat(text, it.s, it.e))
    return ",".join(out)


def annotation_contents(text: str) -> dict:
    """{position in the canonical text: [(content, Line colours)]} for every annotation, its
    layout fields (LAYOUT_FIELDS) removed, whitespace and comments dropped; annotations left
    empty are omitted. Two texts with equal canonical forms keep the same non-layout
    annotation content exactly when these are equal. Uses the tokenizer only, not the class
    parser."""
    out = {}
    removed = 0
    for s, e, po, pc in _annotation_cuts(text):
        colors = []
        content = _norm_args(text, po + 1, pc, (), colors)
        if content or colors:
            out.setdefault(s - removed, []).append((content, tuple(colors)))
        removed += e - s
    return out


def annotation_changes(old: str, new: str) -> list[str]:
    """Annotation content other than layout fields that differs between two texts (whose
    canonical forms are equal); a Line colour may be added where there was none, never
    changed or removed."""
    a, b = annotation_contents(old), annotation_contents(new)
    bad = []
    for pos in sorted(set(a) | set(b)):
        ca = [c for c, _ in a.get(pos, [])]
        cb = [c for c, _ in b.get(pos, [])]
        ka = [k for _, k in a.get(pos, [])]
        kb = [k for _, k in b.get(pos, [])]
        if [x for x in ca if x] != [x for x in cb if x]:
            bad.append(f"at canonical offset {pos}: {ca or '(none)'} -> {cb or '(none)'}")
        for x, y in zip(ka, kb):
            if x and x != y:
                bad.append(f"at canonical offset {pos}: Line colour {x} -> {y or '(none)'}")
        if len(ka) > len(kb) and any(ka[len(kb):]):
            bad.append(f"at canonical offset {pos}: Line colour {ka[len(kb):]} removed")
    return bad


# --------------------------------------------------------------------------
# class structure
# --------------------------------------------------------------------------

class Ann:
    """An `annotation(...)`: start of the keyword, end after `)`, positions of `(` and `)`."""
    __slots__ = ("s", "e", "open", "close")

    def __init__(self, s, e, o, c):
        self.s, self.e, self.open, self.close = s, e, o, c


class Decl:
    def __init__(self, name, ann, insert_at, indent, stmt_s, stmt_e):
        self.name, self.ann, self.insert_at, self.indent = name, ann, insert_at, indent
        self.stmt_s, self.stmt_e = stmt_s, stmt_e


class Connect:
    def __init__(self, a, b, ann, insert_at, indent, in_loop, stmt_s, stmt_e):
        self.a, self.b, self.ann, self.insert_at, self.indent = a, b, ann, insert_at, indent
        self.in_loop, self.stmt_s, self.stmt_e = in_loop, stmt_s, stmt_e


class ClassNode:
    def __init__(self, name, kind, start):
        self.name, self.kind, self.start = name, kind, start
        self.decls: list[Decl] = []
        self.connects: list[Connect] = []
        self.class_anns: list[Ann] = []
        self.children: list[ClassNode] = []
        self.last_semi = None   # end offset of the last ';' of the body
        self.end_pos = None     # start offset of `end NAME;`
        self.end_name = None    # (start, end) of NAME in `end NAME;`
        self.name_span = None   # (start, end) of the name in the class header
        self.stop = None        # end offset of `end NAME;`
        self.indent = ""


def line_indent(text: str, pos: int) -> str:
    ls = text.rfind("\n", 0, pos) + 1
    m = re.match(r"[ \t]*", text[ls:pos])
    return m.group() if m else ""


class _Parser:
    def __init__(self, text):
        self.text = text
        self.T = significant(tokenize(text))

    def parse_file(self):
        T, i = self.T, 0
        within = None
        top = ClassNode("<file>", "file", 0)
        if i < len(T) and _is(T[i], "within"):
            j = skip_to_semicolon(T, i)
            within = "".join(t.text for t in T[i + 1:j]) or None
            i = j + 1
        while i < len(T):
            if _is(T[i], "final"):
                i += 1
            i = self.element(i, top, top_level=True)
        return within, top.children

    def body(self, i, node):
        T, text = self.T, self.text
        section = "element"
        stack = []
        while i < len(T):
            t = T[i]
            w = t.text if t.kind in ("id", "op") else None
            if w == "end" and i + 2 < len(T) and T[i + 1].kind == "id" and T[i + 1].text == node.name \
                    and _is(T[i + 2], ";") and not stack:
                node.end_pos = t.s
                node.end_name = (T[i + 1].s, T[i + 1].e)
                node.stop = T[i + 2].e
                return i + 3
            if w in ("public", "protected"):
                section = "element"; i += 1; continue
            if w in ("equation", "algorithm"):
                section = "equation"; i += 1; continue
            if w == "initial" and i + 1 < len(T) and T[i + 1].text in ("equation", "algorithm"):
                section = "equation"; i += 2; continue
            if w == "external":
                section = "external"
                j = skip_to_semicolon(T, i)
                node.last_semi = T[j].e
                i = j + 1
                continue
            if w == "annotation" and not stack and i + 1 < len(T) and _is(T[i + 1], "("):
                c = match(T, i + 1)
                if c + 1 < len(T) and _is(T[c + 1], ";"):
                    node.class_anns.append(Ann(t.s, T[c].e, T[i + 1].s, T[c].s))
                    node.last_semi = T[c + 1].e
                    i = c + 2
                    continue
            if section == "equation":
                i = self.equation(i, node, stack)
            else:
                i = self.element(i, node)
        raise ParseError(f"no `end {node.name};`")

    def element(self, i, node, top_level=False):
        T = self.T
        j = i
        while j < len(T) and T[j].kind == "id" and T[j].text in EL_PREFIX:
            j += 1
        w = T[j].text
        if w == "operator" and j + 1 < len(T) and T[j + 1].text in CLASS_KW:
            j += 1
            w = T[j].text
        if T[j].kind == "id" and w in CLASS_KW:
            k = j + 1
            if _is(T[k], "extends"):
                k += 1
            cname = T[k].text
            name_span = (T[k].s, T[k].e)
            k += 1
            if _is(T[k], "="):
                semi = skip_to_semicolon(T, k)
                node.last_semi = T[semi].e
                return semi + 1
            child = ClassNode(cname, w, T[i].s)
            child.name_span = name_span
            child.indent = line_indent(self.text, T[i].s)
            if _is(T[k], "("):  # class extends X(modification)
                k = match(T, k) + 1
            while k < len(T) and (T[k].kind == "str" or _is(T[k], "+")):
                k += 1
            end = self.body(k, child)
            node.children.append(child)
            node.last_semi = T[end - 1].e
            return end
        if top_level:
            raise ParseError(f"unexpected `{w}` at offset {T[j].s}")
        semi = skip_to_semicolon(T, i)
        node.last_semi = T[semi].e
        if w in ("extends", "import"):
            return semi + 1
        self.component_clause(i, j, semi, node)
        return semi + 1

    def component_clause(self, i, j, semi, node):
        T, text = self.T, self.text
        k = j
        while k < semi and T[k].kind == "id" and T[k].text in TYPE_PREFIX:
            k += 1
        if k < semi and _is(T[k], "."):
            k += 1
        k += 1  # first part of the type name
        while k + 1 < semi and _is(T[k], ".") and T[k + 1].kind == "id":
            k += 2
        if k < semi and _is(T[k], "["):
            k = match(T, k) + 1
        parts, start, d = [], k, k
        while d < semi:
            if T[d].kind == "op" and T[d].text in OPEN:
                d = match(T, d) + 1
                continue
            if _is(T[d], ","):
                parts.append((start, d))
                start = d + 1
            d += 1
        parts.append((start, semi))
        indent = line_indent(text, T[i].s)
        for a, b in parts:
            if a >= b or T[a].kind != "id":
                continue
            ann = None
            q = a
            while q < b:
                if T[q].kind == "op" and T[q].text in OPEN:
                    q = match(T, q) + 1
                    continue
                if T[q].kind == "id" and T[q].text == "annotation" and q + 1 < b and _is(T[q + 1], "("):
                    c = match(T, q + 1)
                    ann = Ann(T[q].s, T[c].e, T[q + 1].s, T[c].s)
                    break
                q += 1
            node.decls.append(Decl(T[a].text, ann, T[b - 1].e, indent, T[i].s, T[semi].e))

    def _find(self, i, word):
        T = self.T
        while i < len(T):
            if T[i].kind == "op" and T[i].text in OPEN:
                i = match(T, i) + 1
                continue
            if _is(T[i], word):
                return i
            i += 1
        raise ParseError(f"missing `{word}`")

    def equation(self, i, node, stack):
        T, text = self.T, self.text
        t = T[i]
        w = t.text if t.kind in ("id", "op") else None
        if w in ("for", "while"):
            stack.append(w)
            return self._find(i, "loop") + 1
        if w in ("if", "when"):
            stack.append(w)
            return self._find(i, "then") + 1
        if w in ("elseif", "elsewhen"):
            return self._find(i, "then") + 1
        if w == "else":
            return i + 1
        if w == "end" and i + 1 < len(T) and T[i + 1].text in ("for", "while", "if", "when"):
            if stack:
                stack.pop()
            semi = skip_to_semicolon(T, i)
            node.last_semi = T[semi].e
            return semi + 1
        if w == "connect" and i + 1 < len(T) and _is(T[i + 1], "("):
            op = i + 1
            cl = match(T, op)
            args, cur, d = [], [], op + 1
            while d < cl:
                if T[d].kind == "op" and T[d].text in OPEN:
                    e = match(T, d)
                    cur += T[d:e + 1]
                    d = e + 1
                    continue
                if _is(T[d], ","):
                    args.append(cur); cur = []
                else:
                    cur.append(T[d])
                d += 1
            args.append(cur)
            semi = skip_to_semicolon(T, cl + 1)
            ann = None
            q = cl + 1
            while q < semi:
                if T[q].kind == "id" and T[q].text == "annotation" and _is(T[q + 1], "("):
                    c = match(T, q + 1)
                    ann = Ann(T[q].s, T[c].e, T[q + 1].s, T[c].s)
                    break
                if T[q].kind == "op" and T[q].text in OPEN:
                    q = match(T, q) + 1
                    continue
                q += 1
            names = ["".join(x.text for x in a) for a in args]
            if len(names) == 2:
                c = Connect(names[0], names[1], ann, T[semi - 1].e, line_indent(text, t.s),
                            any(s in ("for", "while") for s in stack), t.s, T[semi].e)
                c.raw = [text[a[0].s:a[-1].e] if a else "" for a in args]
                node.connects.append(c)
            node.last_semi = T[semi].e
            return semi + 1
        semi = skip_to_semicolon(T, i)
        node.last_semi = T[semi].e
        return semi + 1


def parse(text: str):
    return _Parser(text).parse_file()


def find_class(text: str, full_name: str) -> ClassNode:
    """The class `full_name` defined in this file (its `within` clause is taken into account;
    a file without `within` matches on the trailing part of the name)."""
    within, classes = parse(text)
    parts = full_name.split(".")
    if within:
        wp = within.split(".")
        if parts[:len(wp)] != wp:
            raise ParseError(f"{full_name} is not inside `within {within};`")
        parts = parts[len(wp):]
    allc = []

    def walk(nodes, path):
        for c in nodes:
            p = path + [c.name]
            allc.append((p, c))
            walk(c.children, p)
    walk(classes, [])
    exact = [c for p, c in allc if p == parts]
    if len(exact) == 1:
        return exact[0]
    if not within and not exact:
        tail = [c for p, c in allc if p == parts[-len(p):]]
        if len(tail) == 1:
            return tail[0]
    raise ParseError(f"class {full_name} not found once in the file ({len(exact)} matches)")


# --------------------------------------------------------------------------
# annotation items
# --------------------------------------------------------------------------

class Item:
    """One argument inside an annotation-like call: `Name(...)` or `name=value`."""

    def __init__(self, name, s, e, args_open=None, args_close=None):
        self.name, self.s, self.e = name, s, e
        self.args_open, self.args_close = args_open, args_close


def items(text: str, s: int, e: int) -> list[Item]:
    """Arguments of the call whose parentheses enclose text[s:e] (s just after `(`)."""
    T = significant(tokenize(text, s, e))
    out, cur = [], []
    i = 0
    while i < len(T):
        t = T[i]
        if t.kind == "op" and t.text in OPEN:
            j = match(T, i)
            cur.append((i, j))
            i = j + 1
            continue
        if _is(t, ","):
            out.append(cur); cur = []
        else:
            cur.append((i, i))
        i += 1
    out.append(cur)
    res = []
    for grp in out:
        if not grp:
            continue
        a, b = grp[0][0], grp[-1][1]
        first = T[a]
        it = Item(first.text, first.s, T[b].e)
        if len(grp) >= 2 and grp[1][0] != grp[1][1] and _is(T[grp[1][0]], "("):
            it.args_open, it.args_close = T[grp[1][0]].s, T[grp[1][1]].s
        res.append(it)
    return res


def find_item(its: list[Item], name: str) -> Item | None:
    for it in its:
        if it.name == name:
            return it
    return None


class Editor:
    def __init__(self, text: str):
        self.text = text
        self.edits = []

    def replace(self, s, e, new):
        self.edits.append((s, e, new))

    def result(self) -> str:
        ed = sorted(self.edits, key=lambda x: (x[0], x[1]))
        for (s1, e1, _), (s2, e2, _) in zip(ed, ed[1:]):
            if s2 < e1:
                raise ParseError(f"overlapping edits at offsets {s1}-{e1} and {s2}-{e2}")
        out, pos = [], 0
        for s, e, new in ed:
            out.append(self.text[pos:s])
            out.append(new)
            pos = e
        out.append(self.text[pos:])
        return "".join(out)


def fmt(v: float) -> str:
    v = float(v)
    if abs(v - round(v)) < 1e-9:
        r = int(round(v))
        return str(0 if r == 0 else r)
    return f"{v:.4f}".rstrip("0").rstrip(".")


def pts_text(pts) -> str:
    return "{" + ",".join("{" + fmt(x) + "," + fmt(y) + "}" for x, y in pts) + "}"


def transformation_text(extent, rotation, origin) -> str:
    """Dymola's style: a rotated component gets an extent about {0,0} plus origin and
    rotation; an unrotated one an absolute extent."""
    (x1, y1), (x2, y2) = extent
    ox, oy = origin
    rot = float(rotation) % 360
    if abs(rot) < 1e-9:
        return f"transformation(extent={{{{{fmt(x1 + ox)},{fmt(y1 + oy)}}},{{{fmt(x2 + ox)},{fmt(y2 + oy)}}}}})"
    s = f"transformation(extent={{{{{fmt(x1)},{fmt(y1)}}},{{{fmt(x2)},{fmt(y2)}}}}}, rotation={fmt(rot)}"
    if abs(ox) > 1e-9 or abs(oy) > 1e-9:
        s += f", origin={{{fmt(ox)},{fmt(oy)}}}"
    return s + ")"


def newline_of(text: str) -> str:
    return "\r\n" if "\r\n" in text else "\n"


def set_placement(ed: Editor, decl: Decl, tr: str, nl: str) -> None:
    text = ed.text
    if decl.ann:
        its = items(text, decl.ann.open + 1, decl.ann.close)
        pl = find_item(its, "Placement")
        if pl and pl.args_open is not None:
            sub = items(text, pl.args_open + 1, pl.args_close)
            t = find_item(sub, "transformation")
            if t:
                ed.replace(t.s, t.e, tr)
            elif sub:
                ed.replace(sub[0].s, sub[0].s, tr + ", ")
            else:
                ed.replace(pl.args_open + 1, pl.args_close, tr)
        elif its:
            ed.replace(its[-1].e, its[-1].e, f", Placement({tr})")
        else:
            ed.replace(decl.ann.open + 1, decl.ann.close, f"Placement({tr})")
    else:
        ed.replace(decl.insert_at, decl.insert_at, f"{nl}{decl.indent}  annotation (Placement({tr}))")


def set_line(ed: Editor, conn: Connect, points: str, color, nl: str) -> None:
    text = ed.text
    col = "{" + ",".join(str(int(c)) for c in color) + "}" if color else None
    new_line = f"Line(points={points}" + (f", color={col}" if col else "") + ")"
    if conn.ann:
        its = items(text, conn.ann.open + 1, conn.ann.close)
        ln = find_item(its, "Line")
        if ln and ln.args_open is not None:
            sub = items(text, ln.args_open + 1, ln.args_close)
            p = find_item(sub, "points")
            sm = find_item(sub, "smooth")
            c = find_item(sub, "color")
            keep = [x for x in sub if x is not sm]
            if not keep:
                ed.replace(ln.args_open + 1, ln.args_close, new_line[len("Line("):-1])
                return
            if p:
                ed.replace(p.s, p.e, f"points={points}")
            else:
                ed.replace(keep[0].s, keep[0].s, f"points={points}, ")
            if sm:  # a new route is a polyline, not a Bezier spline
                k = sub.index(sm)
                if k > 0:
                    ed.replace(sub[k - 1].e, sm.e, "")
                else:
                    ed.replace(sm.s, sub[1].s, "")
            if not c and col:
                ed.replace(keep[-1].e, keep[-1].e, f", color={col}")
        elif its:
            ed.replace(its[-1].e, its[-1].e, ", " + new_line)
        else:
            ed.replace(conn.ann.open + 1, conn.ann.close, new_line)
    else:
        ed.replace(conn.insert_at, conn.insert_at, f"{nl}{conn.indent}  annotation ({new_line})")


def set_diagram_extent(ed: Editor, node: ClassNode, extent, nl: str) -> bool:
    text = ed.text
    (x1, y1), (x2, y2) = extent
    ext = f"extent={{{{{fmt(x1)},{fmt(y1)}}},{{{fmt(x2)},{fmt(y2)}}}}}"
    if node.class_anns:
        ann = node.class_anns[-1]
        its = items(text, ann.open + 1, ann.close)
        dg = find_item(its, "Diagram")
        if dg and dg.args_open is not None:
            sub = items(text, dg.args_open + 1, dg.args_close)
            cs = find_item(sub, "coordinateSystem")
            if cs and cs.args_open is not None:
                csi = items(text, cs.args_open + 1, cs.args_close)
                ex = find_item(csi, "extent")
                if ex:
                    ed.replace(ex.s, ex.e, ext)
                elif csi:
                    ed.replace(csi[-1].e, csi[-1].e, ", " + ext)
                else:
                    ed.replace(cs.args_open + 1, cs.args_close, ext)
            elif sub:
                ed.replace(sub[0].s, sub[0].s, f"coordinateSystem({ext}), ")
            else:
                ed.replace(dg.args_open + 1, dg.args_close, f"coordinateSystem({ext})")
        elif its:
            ed.replace(its[-1].e, its[-1].e, f", Diagram(coordinateSystem({ext}))")
        else:
            ed.replace(ann.open + 1, ann.close, f"Diagram(coordinateSystem({ext}))")
        return True
    if node.last_semi is None:
        return False
    ed.replace(node.last_semi, node.last_semi,
               f"{nl}{node.indent}  annotation (Diagram(coordinateSystem({ext})));")
    return True


def annotation_map(text: str, node: ClassNode) -> dict:
    """{key: annotation text or None} for every declaration, connect and class annotation of
    a class: what an edit may change, statement by statement."""
    out = {}
    for d in node.decls:
        out[("decl", d.name)] = text[d.ann.s:d.ann.e] if d.ann else None
    seen = {}
    for c in node.connects:
        k = (c.a, c.b)
        seen[k] = seen.get(k, 0) + 1
        out[("connect", c.a, c.b, seen[k])] = text[c.ann.s:c.ann.e] if c.ann else None
    for i, a in enumerate(node.class_anns):
        out[("class", i)] = text[a.s:a.e]
    return out
