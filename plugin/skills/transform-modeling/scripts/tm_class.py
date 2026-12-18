#!/usr/bin/env python3
"""Check that a Modelica class exists in the TRANSFORM library tree.

    tm_class.py TRANSFORM.Fluid.Volumes.SimpleVolume [--library DIR] [--extra DIR ...]

Found: prints the class kind, its file and line, and its description string
(and, for a package, its members). Not found: prints the deepest part of the
name that does exist, the closest member names there, and that package's
members.

Exit codes: 0 found, 1 not found, 3 setup error (no library given or found).

The library is the TRANSFORM package directory (the folder holding
package.mo), or a folder that contains it. It comes from --library or the
environment variable TRANSFORM_LIBRARY. --extra adds more top-level packages
(a package folder or a single .mo file), e.g. a scratch package of your own.

The parser here is a light scanner, not a Modelica compiler: it finds class
declarations (long and short form, nested ones too) and skips comments,
strings and modifiers. It does not follow `extends`, so a class inherited from
a base class is reported as not declared here. tm_index.py and tm_run.py
import it.
"""

from __future__ import annotations

import argparse
import difflib
import os
import re
import sys
from dataclasses import dataclass, field

sys.dont_write_bytecode = True  # keep the skill folder free of __pycache__

EXIT_FOUND, EXIT_MISSING, EXIT_SETUP = 0, 1, 3

# --------------------------------------------------------------------------
# Text masking: comments and string contents become spaces, so offsets and
# line numbers stay the same and keyword scans never look inside them.
# --------------------------------------------------------------------------


def mask(text: str) -> str:
    """Return text with comments blanked and string contents blanked
    (the quotes themselves are kept, so a string's position is still known)."""
    out = list(text)
    i, n = 0, len(text)
    while i < n:
        c = text[i]
        if c == "/" and i + 1 < n and text[i + 1] == "/":
            j = text.find("\n", i)
            j = n if j < 0 else j
            for k in range(i, j):
                out[k] = " "
            i = j
        elif c == "/" and i + 1 < n and text[i + 1] == "*":
            j = text.find("*/", i + 2)
            j = n if j < 0 else j + 2
            for k in range(i, j):
                if out[k] != "\n":
                    out[k] = " "
            i = j
        elif c == '"':
            j = i + 1
            while j < n and text[j] != '"':
                j += 2 if text[j] == "\\" else 1
            for k in range(i + 1, min(j, n)):
                if out[k] != "\n":
                    out[k] = " "
            i = j + 1
        elif c == "'":  # quoted identifier
            j = text.find("'", i + 1)
            j = n if j < 0 else j
            for k in range(i + 1, j):
                out[k] = "_"
            i = j + 1
        else:
            i += 1
    return "".join(out)


def string_at(text: str, i: int) -> str:
    """The Modelica string literal starting at text[i] == '"', unescaped."""
    j = i + 1
    buf = []
    while j < len(text) and text[j] != '"':
        if text[j] == "\\" and j + 1 < len(text):
            buf.append(text[j + 1])
            j += 2
        else:
            buf.append(text[j])
            j += 1
    return " ".join("".join(buf).split())


# --------------------------------------------------------------------------
# Class scanner
# --------------------------------------------------------------------------

KINDS = r"(?:operator\s+record|operator\s+function|expandable\s+connector|model|block|package|function|record|connector|type|class|operator)"
PREFIX = r"(?:(?:encapsulated|partial|final|replaceable|redeclare|inner|outer|pure|impure)\s+)*"
HEADER_RE = re.compile(r"\b" + PREFIX + r"(" + KINDS + r")\s+(extends\s+)?([A-Za-z_]\w*)")
END_RE = re.compile(r"\bend\s+([A-Za-z_]\w*)\s*;")
WITHIN_RE = re.compile(r"^\s*within\s*([\w.]*)\s*;")
TOKEN_RE = re.compile(r"[()\[\]{};]|" + HEADER_RE.pattern + r"|" + END_RE.pattern)


@dataclass
class ClassInfo:
    name: str  # full dotted name
    kind: str  # model, block, package, ...
    file: str
    line: int
    description: str
    short: bool  # short class definition (type X = Y(...);)
    start: int  # offset of the header in the file text
    body_start: int  # offset just after the header (long) or of '=' (short)
    end: int  # offset just after `end X;` (long) or ';' (short)
    body_end: int = -1  # offset of `end X;` (long); same as end (short)
    partial: bool = False
    children: dict = field(default_factory=dict)  # short name -> ClassInfo
    source_dir: str | None = None  # set for packages stored as folders

    @property
    def short_name(self) -> str:
        return self.name.rsplit(".", 1)[-1]


@dataclass
class ParsedFile:
    path: str
    text: str
    masked: str
    within: str
    classes: list  # top-level ClassInfo (normally one)


def _line_of(text: str, offset: int) -> int:
    return text.count("\n", 0, offset) + 1


def parse_file(path: str) -> ParsedFile:
    with open(path, encoding="utf-8-sig", errors="replace") as fh:
        text = fh.read()
    return parse_text(text, path)


def parse_text(text: str, path: str = "<text>") -> ParsedFile:
    m = mask(text)
    wm = WITHIN_RE.match(m)
    within = wm.group(1) if wm else ""
    top: list[ClassInfo] = []
    stack: list[ClassInfo] = []
    depth = 0
    pending_short: list[tuple[ClassInfo, int]] = []  # (class, depth at start)
    pos = wm.end() if wm else 0
    for tok in TOKEN_RE.finditer(m, pos):
        s = tok.group(0)
        if s in "([{":
            depth += 1
            continue
        if s in ")]}":
            depth = max(0, depth - 1)
            continue
        if s == ";":
            if pending_short and depth == pending_short[-1][1]:
                cls, _ = pending_short.pop()
                cls.end = cls.body_end = tok.end()
            continue
        if depth != 0 or pending_short:
            continue
        if tok.group(4) is not None:  # end X;
            name = tok.group(4)
            if any(c.short_name == name for c in stack):
                while stack[-1].short_name != name:  # unclosed inner class
                    inner = stack.pop()
                    inner.end = inner.body_end = tok.start()
                cls = stack.pop()
                cls.body_end, cls.end = tok.start(), tok.end()
            continue
        kind = " ".join(tok.group(1).split())
        name = tok.group(3)
        header = tok.group(0)
        prefix = (stack[-1].name + ".") if stack else (within + "." if within else "")
        after = tok.end()
        k = after
        while k < len(m) and m[k].isspace():
            k += 1
        is_short = k < len(m) and m[k] == "=" and not tok.group(2)
        desc = ""
        if is_short:
            # first string at depth 0 after '=' is the description
            d = 0
            j = k + 1
            while j < len(m) and not (m[j] == ";" and d == 0):
                ch = m[j]
                if ch in "([{":
                    d += 1
                elif ch in ")]}":
                    d -= 1
                elif ch == '"' and d == 0:
                    desc = string_at(text, j)
                    break
                j += 1
        elif k < len(m) and m[k] == '"':
            desc = string_at(text, k)
        cls = ClassInfo(
            name=prefix + name,
            kind=kind,
            file=path,
            line=_line_of(text, tok.start()),
            description=desc,
            short=is_short,
            start=tok.start(),
            body_start=k if is_short else after,
            end=len(text),
            partial="partial" in header.split(),
        )
        if stack:
            stack[-1].children.setdefault(name, cls)
        else:
            top.append(cls)
        if is_short:
            pending_short.append((cls, depth))
        else:
            stack.append(cls)
    for cls in stack + [c for c, _ in pending_short]:  # unclosed at end of file
        cls.body_end = len(text)
    return ParsedFile(path, text, m, within, top)


def own_body(pf: ParsedFile, cls: ClassInfo) -> str:
    """The masked text of a long class's body with its nested classes
    blanked out, so a scan sees only what the class itself declares."""
    stop = cls.body_end if cls.body_end >= 0 else cls.end
    body = list(pf.masked[cls.body_start:stop])
    for ch in cls.children.values():
        if ch.file != cls.file:  # a member stored in its own file
            continue
        a = max(ch.start - cls.body_start, 0)
        b = min(ch.end - cls.body_start, len(body))
        for i in range(a, b):
            if body[i] != "\n":
                body[i] = " "
    return "".join(body)


# --------------------------------------------------------------------------
# Library tree
# --------------------------------------------------------------------------


def find_library(arg: str | None) -> str | None:
    """Resolve --library / TRANSFORM_LIBRARY to the TRANSFORM package folder."""
    path = arg or os.environ.get("TRANSFORM_LIBRARY")
    if not path:
        return None
    path = os.path.abspath(os.path.expanduser(path))
    if os.path.isfile(os.path.join(path, "package.mo")):
        return path
    sub = os.path.join(path, "TRANSFORM")
    if os.path.isfile(os.path.join(sub, "package.mo")):
        return sub
    return None


class Root:
    """One top-level package: a folder with package.mo, or a single .mo file."""

    def __init__(self, path: str):
        self.path = os.path.abspath(os.path.expanduser(path))
        self._parsed: dict[str, ParsedFile] = {}
        self._listing: dict[str, dict] = {}
        if os.path.isdir(self.path):
            pf = self.parse(os.path.join(self.path, "package.mo"))
        else:
            pf = self.parse(self.path)
        if not pf.classes:
            raise ValueError(f"no class declared in {self.path}")
        self.cls = pf.classes[0]
        if os.path.isdir(self.path):
            self.cls.source_dir = self.path
        self.name = self.cls.name

    def parse(self, path: str) -> ParsedFile:
        if path not in self._parsed:
            self._parsed[path] = parse_file(path)
        return self._parsed[path]

    def parsed_for(self, cls: ClassInfo) -> ParsedFile:
        return self.parse(cls.file)

    def members(self, cls: ClassInfo) -> dict:
        """Short name -> ClassInfo, or the path of a not-yet-parsed entry."""
        out: dict = {}
        if cls.source_dir:
            out.update(self._list_dir(cls.source_dir))
        for k, v in cls.children.items():
            out.setdefault(k, v)
        return out

    def _list_dir(self, d: str) -> dict:
        if d not in self._listing:
            found: dict = {}
            with os.scandir(d) as it:
                entries = sorted(it, key=lambda e: e.name)
            for e in entries:
                if e.is_dir() and os.path.isfile(os.path.join(e.path, "package.mo")):
                    found[e.name] = e.path
                elif e.name.endswith(".mo") and e.name != "package.mo":
                    found[e.name[:-3]] = e.path
            self._listing[d] = found
        return self._listing[d]

    def load_member(self, parent: ClassInfo, name: str):
        entry = self.members(parent).get(name)
        if entry is None or isinstance(entry, ClassInfo):
            return entry
        is_dir = os.path.isdir(entry)
        pf = self.parse(os.path.join(entry, "package.mo") if is_dir else entry)
        cls = next((c for c in pf.classes if c.short_name == name), None)
        if cls is None:
            return None
        if is_dir:
            cls.source_dir = entry
        expected = parent.name + "." + name
        if cls.name != expected:  # a `within` that disagrees with the folder
            _rename(cls, expected)
        parent.children[name] = cls
        return cls

    def resolve(self, dotted: str):
        """Return (found ClassInfo or None, deepest ClassInfo that exists,
        the first missing segment or None)."""
        parts = dotted.split(".")
        if parts[0] != self.name:
            return None, None, parts[0]
        cur = self.cls
        for seg in parts[1:]:
            nxt = self.load_member(cur, seg)
            if nxt is None:
                return None, cur, seg
            cur = nxt
        return cur, cur, None

    def walk(self):
        """Yield (ParsedFile, ClassInfo) for every class in the tree."""
        stack = [self.cls]
        while stack:
            cls = stack.pop()
            yield self.parsed_for(cls), cls
            for name in list(self.members(cls)):
                child = self.load_member(cls, name)
                if child is not None:
                    stack.append(child)


def _rename(cls: ClassInfo, name: str) -> None:
    cls.name = name
    for short, child in cls.children.items():
        _rename(child, name + "." + short)


def make_roots(library: str | None, extras: list[str] | None) -> list[Root]:
    roots = []
    if library:
        roots.append(Root(library))
    for e in extras or []:
        roots.append(Root(e))
    return roots


def lookup(roots: list[Root], dotted: str):
    """(root, found, deepest, missing segment) over several top-level packages."""
    first = dotted.split(".")[0]
    for r in roots:
        if r.name == first:
            found, deepest, missing = r.resolve(dotted)
            return r, found, deepest, missing
    return None, None, None, first


def rel(root: Root, path: str) -> str:
    base = os.path.dirname(root.path) if os.path.isdir(root.path) else os.path.dirname(root.path)
    try:
        return os.path.relpath(path, base)
    except ValueError:
        return path


def same_name_elsewhere(root: Root, name: str, limit: int = 8) -> list[str]:
    """Class files (`name.mo`) or package folders (`name/package.mo`) anywhere
    in a folder library (names only, nothing parsed) — catches a right class
    under the wrong package. Other folders (Resources, ...) are not classes."""
    hits = []
    if not os.path.isdir(root.path):
        return hits
    top = os.path.dirname(root.path)
    for dirpath, dirnames, filenames in os.walk(root.path):
        if name + ".mo" in filenames or (
                name in dirnames and os.path.isfile(os.path.join(dirpath, name, "package.mo"))):
            hits.append(os.path.relpath(os.path.join(dirpath, name), top).replace(os.sep, "."))
            if len(hits) >= limit:
                break
    return sorted(hits)


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description="Check that a Modelica class exists in TRANSFORM.")
    ap.add_argument("name", help="dotted class name, e.g. TRANSFORM.Fluid.Volumes.SimpleVolume")
    ap.add_argument("--library", help="TRANSFORM package folder (default: $TRANSFORM_LIBRARY)")
    ap.add_argument("--extra", action="append", default=[], help="another top-level package (folder or .mo); repeatable")
    args = ap.parse_args(argv)

    lib = find_library(args.library)
    if lib is None and not args.extra:
        print("SETUP ERROR: no library. Pass --library DIR or set TRANSFORM_LIBRARY "
              "(the folder holding TRANSFORM/package.mo).")
        return EXIT_SETUP
    try:
        roots = make_roots(lib, args.extra)
    except (OSError, ValueError) as exc:
        print(f"SETUP ERROR: {exc}")
        return EXIT_SETUP

    root, found, deepest, missing = lookup(roots, args.name)
    if root is None:
        print(f"NOT FOUND {args.name}: no loaded top-level package is called {missing!r} "
              f"(loaded: {', '.join(r.name for r in roots)}). Only these packages are searched.")
        return EXIT_MISSING
    if found is not None:
        print(f"FOUND {found.name}")
        print(f"  kind: {'partial ' if found.partial else ''}{found.kind}"
              f"{' (short definition)' if found.short else ''}")
        print(f"  file: {rel(root, found.file)}:{found.line}")
        print(f"  description: {found.description or '(none)'}")
        if found.kind == "package":
            mem = list(root.members(found))
            print(f"  members ({len(mem)}): {', '.join(mem[:60])}{' ...' if len(mem) > 60 else ''}")
        return EXIT_FOUND

    members = list(root.members(deepest))
    close = difflib.get_close_matches(missing, members, n=5, cutoff=0.6)
    if not close:
        low = {m.lower(): m for m in members}
        close = [low[m] for m in difflib.get_close_matches(missing.lower(), list(low), n=5, cutoff=0.5)]
    print(f"NOT FOUND {args.name}")
    print(f"  deepest existing: {deepest.name} ({deepest.kind}, {rel(root, deepest.file)}:{deepest.line})")
    print(f"  missing part: {missing}")
    if close:
        print("  did you mean: " + ", ".join(f"{deepest.name}.{c}" for c in close))
    else:
        print("  did you mean: (no close name in this package)")
    elsewhere = same_name_elsewhere(root, missing)
    if elsewhere:
        print("  same name elsewhere: " + ", ".join(elsewhere))
    if deepest.kind != "package":
        print("  note: members inherited through `extends` are not listed")
    print(f"  members of {deepest.name} ({len(members)}): "
          f"{', '.join(members[:60])}{' ...' if len(members) > 60 else ''}")
    return EXIT_MISSING


if __name__ == "__main__":
    sys.exit(main())
