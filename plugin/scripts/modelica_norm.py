#!/usr/bin/env python3
"""Hash Modelica sources by their simulation-relevant content, not their bytes or mtimes.

A gate that asks "was this result / FMU made from the current sources?" cannot use
file timestamps (tools rewrite .mo files on open; checkouts reset mtimes) or raw
bytes (a documentation edit or a reflowed annotation would flag everything). This
strips a WHITELIST of constructs known to be cosmetic and keeps everything else, so
an unknown construct causes a false STALE (a wasted re-run), not a false FRESH.
Known limit: a class of your own named like a graphics primitive (`Text`, `Line`,
`Polygon`, ...) is stripped as graphics — rename it or trim _COSMETIC_GROUPS. `experiment(...)` stays significant: it defines the run.

Commands:
  show <file>                       print the normalized form (to see what counts)
  hash <files...>                   normalized sha256 per file
  fingerprint <root> [-o rec.json]  {basis, files: {relpath: sha256}} for every .mo
  check <rec.json> <root>           FRESH / STALE with the moved files; exit 1 if stale

Record BASIS with every hash. If you change what is stripped, bump BASIS and keep the
old behaviour selectable under its old number, so an old record can be verified
against the recorded commit's tree (`git archive`) under the basis it was written
with before it is migrated; never re-stamp. `check` reads a record's `files` or
`sources` map, so it also reads an FMU provenance sidecar; for a sidecar it compares
only the listed sources, and reads UNKNOWN if it has `submodules` (not verified).
Stdlib only.

Add your library's own graphical-only modifiers to _COSMETIC_MODIFIERS (TRANSFORM's
`showName` is there). Edit the whitelists, never the walk.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

BASIS = 1

# Graphical/documentation-only constructs, stripped wherever they appear as
# `Name(...)` (or `graphics={...}`). Diagram/Icon subsume the primitives nested
# inside them; the primitives are listed for standalone occurrences.
_COSMETIC_GROUPS = frozenset({
    "Placement", "transformation", "iconTransformation",
    "Line", "Text", "Polygon", "Rectangle", "Ellipse", "Bitmap",
    "Diagram", "Icon", "coordinateSystem", "graphics",
    "Documentation", "__Dymola_Commands",
})

# Graphical-only MODIFIERS — `Name = <literal>` in MODIFIER POSITION, i.e. right
# after the `(` or the `,` of a modifier list. `showName` is TRANSFORM's
# icon-label switch: it moves nothing in the equations.
#
# The position test is what keeps the strip from eating real code: a DECLARATION
# (`parameter Boolean showName = true;`) or an equation (`showName = x;`) is not
# in modifier position and survives. `each showName=` and `x.showName=` are
# deliberately NOT stripped either — they are rare enough that recognising them
# buys nothing, and the cost of missing one is a false STALE (a wasted
# re-export), the safe direction of this filter.
_COSMETIC_MODIFIERS = frozenset({"showName"})

_IDENT_RE = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")
_STRING_RE = re.compile(r'"(?:\\.|[^"\\])*"', re.S)
_COSMETIC_MODIFIER_RE = re.compile(
    r"(?:" + "|".join(sorted(_COSMETIC_MODIFIERS)) + r")\s*=\s*(?:true|false)\b")


def _skip_string(text: str, i: int) -> int:
    """text[i] == '\"'; return index one past the closing quote."""
    n = len(text)
    j = i + 1
    while j < n:
        if text[j] == "\\":
            j += 2
            continue
        if text[j] == '"':
            return j + 1
        j += 1
    return n


def _strip_comments(text: str) -> str:
    """Remove // and /* */ comments, string-aware."""
    out, i, n = [], 0, len(text)
    while i < n:
        c = text[i]
        if c == '"':
            j = _skip_string(text, i)
            out.append(text[i:j])
            i = j
        elif c == "/" and text[i + 1:i + 2] == "/":
            j = text.find("\n", i)
            i = n if j < 0 else j  # keep the newline
        elif c == "/" and text[i + 1:i + 2] == "*":
            j = text.find("*/", i + 2)
            i = n if j < 0 else j + 2
            out.append(" ")  # a/*c*/b is two tokens, not `ab`
        else:
            out.append(c)
            i += 1
    return "".join(out)


def _match_close(text: str, start: int, open_ch: str, close_ch: str) -> int | None:
    """Index of the close bracket matching text[start] == open_ch, string-aware."""
    depth, i, n = 0, start, len(text)
    while i < n:
        c = text[i]
        if c == '"':
            i = _skip_string(text, i)
            continue
        if c == open_ch:
            depth += 1
        elif c == close_ch:
            depth -= 1
            if depth == 0:
                return i
        i += 1
    return None


def _strip_cosmetic_groups(text: str) -> str:
    """Remove every `Name(...)` / `Name={...}` whose Name is in _COSMETIC_GROUPS."""
    out, i, n = [], 0, len(text)
    while i < n:
        c = text[i]
        if c == '"':
            j = _skip_string(text, i)
            out.append(text[i:j])
            i = j
            continue
        m = _IDENT_RE.match(text, i)
        if not m:
            out.append(c)
            i += 1
            continue
        name = m.group(0)
        if name in _COSMETIC_GROUPS:
            j = m.end()
            while j < n and text[j] in " \t\r\n":
                j += 1
            if j < n and text[j] == "(":
                k = _match_close(text, j, "(", ")")
                if k is not None:
                    i = k + 1
                    continue
            elif j < n and text[j] == "=":
                k2 = j + 1
                while k2 < n and text[k2] in " \t\r\n":
                    k2 += 1
                if k2 < n and text[k2] == "{":
                    k = _match_close(text, k2, "{", "}")
                    if k is not None:
                        i = k + 1
                        continue
        out.append(name)
        i = m.end()
    return "".join(out)


def _strip_cosmetic_modifiers(text: str) -> str:
    """Remove every `Name = true|false` in MODIFIER POSITION whose Name is in
    _COSMETIC_MODIFIERS — the previous non-whitespace character must be `(` or
    `,`, so declarations and equations of the same name are untouched.

    Same string-aware walk as `_strip_cosmetic_groups`, and the same clean-up
    afterwards: the comma sweep in `normalize_modelica` removes whatever comma
    the removal leaves dangling. Empty `()` is deliberately NOT collapsed — in
    Modelica a call and a reference differ, and a false STALE is the safe
    direction (see the module docstring).
    """
    out, i, n = [], 0, len(text)
    prev = ""          # last non-whitespace character emitted
    while i < n:
        c = text[i]
        if c == '"':
            j = _skip_string(text, i)
            chunk = text[i:j]
            out.append(chunk)
            prev = chunk[-1]
            i = j
            continue
        m = _IDENT_RE.match(text, i)
        if not m:
            out.append(c)
            if not c.isspace():
                prev = c
            i += 1
            continue
        name = m.group(0)
        if name in _COSMETIC_MODIFIERS and prev in ("(", ","):
            m2 = _COSMETIC_MODIFIER_RE.match(text, i)
            if m2:
                i = m2.end()
                continue
        out.append(name)
        prev = name[-1]
        i = m.end()
    return "".join(out)


def normalize_modelica(text: str) -> str:
    """Canonical simulation-relevant form of a Modelica source.

    Insensitive to line endings, whitespace, comments and the cosmetic groups and
    modifiers above. Sensitive to everything else, `experiment(...)` included.
    """
    text = text.replace("\r\n", "\n").replace("\r", "\n")
    text = _strip_comments(text)
    text = _strip_cosmetic_groups(text)
    text = _strip_cosmetic_modifiers(text)
    # Protect surviving strings, then sweep the syntax husks the removals leave
    # (dangling commas, empty annotation shells) so a MOVED block and its
    # original normalize identically regardless of argument order.
    stash: list[str] = []

    def _stash(m: re.Match) -> str:
        stash.append(m.group(0))
        return f"\x00{len(stash) - 1}\x00"

    text = _STRING_RE.sub(_stash, text)
    prev = None
    while prev != text:
        prev = text
        text = re.sub(r"\(\s*,", "(", text)
        text = re.sub(r",\s*\)", ")", text)
        text = re.sub(r",\s*,", ",", text)
        text = re.sub(r"annotation\s*\(\s*\)", "", text)
    text = re.sub(r"\s+", " ", text)
    # Whitespace AT a delimiter carries no meaning (nothing can merge across one),
    # so a reflowed argument list (`R=10)` -> `R=10 )`) normalizes to its original.
    text = re.sub(r"\s*([(),;{}\[\]=])\s*", r"\1", text)
    text = re.sub(r"\x00(\d+)\x00", lambda m: stash[int(m.group(1))], text)
    return text.strip()


def file_hash(path: Path) -> str:
    """sha256 of a file's normalized content."""
    text = path.read_text(encoding="utf-8", errors="replace")
    return hashlib.sha256(normalize_modelica(text).encode("utf-8")).hexdigest()


def fingerprint(root: Path) -> dict[str, str]:
    """{relative path: normalized sha256} for every .mo file under root.

    Raises if root is not a directory or holds no .mo files: an empty fingerprint
    would compare equal to another empty one and read FRESH while covering nothing.
    """
    if not root.is_dir():
        raise SystemExit(f"UNKNOWN: {root} is not a directory")
    fp = {p.relative_to(root).as_posix(): file_hash(p)
          for p in sorted(root.rglob("*.mo"))}
    if not fp:
        raise SystemExit(f"UNKNOWN: no .mo files under {root}")
    return fp


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    sub = ap.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("show", help="print the normalized form of one file")
    s.add_argument("file", type=Path)
    s = sub.add_parser("hash", help="normalized sha256 of each file")
    s.add_argument("files", type=Path, nargs="+")
    s = sub.add_parser("fingerprint", help="write {path: hash} JSON for a tree")
    s.add_argument("root", type=Path)
    s.add_argument("-o", "--out", type=Path, help="JSON file (default: stdout)")
    s = sub.add_parser("check", help="compare a tree against a fingerprint JSON; "
                                     "exit 1 if anything moved")
    s.add_argument("record", type=Path)
    s.add_argument("root", type=Path)
    a = ap.parse_args(argv)

    if a.cmd == "show":
        print(normalize_modelica(a.file.read_text(encoding="utf-8", errors="replace")))
    elif a.cmd == "hash":
        for f in a.files:
            print(f"{file_hash(f)}  {f}")
    elif a.cmd == "fingerprint":
        rec = {"basis": BASIS, "files": fingerprint(a.root)}
        out = json.dumps(rec, indent=1, sort_keys=True)
        if a.out:
            a.out.write_text(out + "\n", encoding="utf-8")
        else:
            print(out)
    else:
        rec = json.loads(a.record.read_text(encoding="utf-8"))
        if rec.get("basis") != BASIS:
            print(f"UNKNOWN: record basis {rec.get('basis')!r} != {BASIS}; "
                  "migrate it, do not re-stamp")
            return 1
        old = rec.get("files", rec.get("sources"))
        if not old:
            print(f"UNKNOWN: {a.record} has no `files` or `sources` map")
            return 1
        new = fingerprint(a.root)
        if "files" not in rec:
            # A sidecar's `sources` lists what the unit was built from, often a
            # subset of the tree: compare only those (a missing one is `removed`).
            new = {k: v for k, v in new.items() if k in old}
            if rec.get("submodules"):
                # Not implemented, so never FRESH: a false STALE/UNKNOWN, not a false FRESH.
                print("UNKNOWN: the sidecar's `submodules` are not verified by this check")
                return 1
        moved = sorted(k for k in old.keys() & new.keys() if old[k] != new[k])
        added, gone = sorted(new.keys() - old.keys()), sorted(old.keys() - new.keys())
        for tag, items in (("changed", moved), ("added", added), ("removed", gone)):
            for k in items:
                print(f"{tag}: {k}")
        print("STALE" if moved or added or gone else "FRESH")
        return 1 if moved or added or gone else 0
    return 0


if __name__ == "__main__":
    sys.exit(main())
