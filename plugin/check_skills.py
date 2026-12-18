#!/usr/bin/env python3
"""Check that the agent skills still match the library they ship with.

Run from anywhere:  python3 plugin/check_skills.py

1. Every TRANSFORM class named in a skill's Markdown exists in TRANSFORM/.
2. Every relative link between the skill files points at a file that exists,
   and at a heading that exists when it names one; every path written as
   ${CLAUDE_PLUGIN_ROOT}/... or ${CLAUDE_SKILL_DIR}/... exists; both marketplace
   lists point at this folder.
3. The Codex manifest carries the library's version from TRANSFORM/package.mo; the
   Claude Code manifest has no version, so Claude Code takes each commit as a new
   version and an update brings every change to main.
4. If the `claude` command is installed, `claude plugin validate` passes.

Exit 0 when all pass, 1 otherwise. Python 3 standard library only.
"""
from __future__ import annotations

import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

PLUGIN = Path(__file__).resolve().parent
REPO = PLUGIN.parent
SKILLS = PLUGIN / "skills"

sys.dont_write_bytecode = True
sys.path.insert(0, str(SKILLS / "transform-modeling" / "scripts"))
import tm_class  # noqa: E402  (the skill's own class lookup)

CLASS = re.compile(r"\bTRANSFORM(?:\.[A-Za-z_][A-Za-z0-9_]*)+")
LINK = re.compile(r"\]\(([^)\s]+)\)")


def slug(heading: str) -> str:
    """GitHub's anchor for a Markdown heading."""
    s = heading.strip().lower()
    s = re.sub(r"[^\w\- ]", "", s)
    return s.replace(" ", "-")


def anchors(md: Path) -> set[str]:
    out = set()
    for line in md.read_text(encoding="utf-8").splitlines():
        m = re.match(r"#+\s+(.*)", line)
        if m:
            out.add(slug(m.group(1)))
    return out


def check_classes(files: list[Path]) -> list[str]:
    names: dict[str, Path] = {}
    for f in files:
        for n in CLASS.findall(f.read_text(encoding="utf-8")):
            names.setdefault(n.rstrip("."), f)
    roots = [tm_class.Root(str(REPO / "TRANSFORM"))]
    bad = []
    for n, f in sorted(names.items()):
        found = tm_class.lookup(roots, n)
        if not (found and found[1]):
            bad.append(f"class not in the library: {n} (named in {f.relative_to(PLUGIN)})")
    print(f"classes: {len(names)} named, {len(bad)} missing")
    return bad


def check_links(files: list[Path]) -> list[str]:
    bad, n = [], 0
    for f in files:
        for target in LINK.findall(f.read_text(encoding="utf-8")):
            if re.match(r"[a-z]+:", target):
                continue
            path, _, anchor = target.partition("#")
            dest = (f.parent / path).resolve() if path else f
            n += 1
            if not dest.exists():
                bad.append(f"link to a missing file: {target} (in {f.relative_to(PLUGIN)})")
            elif anchor and dest.suffix == ".md" and anchor not in anchors(dest):
                bad.append(f"link to a missing heading: {target} (in {f.relative_to(PLUGIN)})")
    print(f"links: {n} checked, {len(bad)} broken")
    return bad


VARPATH = re.compile(r"\$\{(CLAUDE_PLUGIN_ROOT|CLAUDE_SKILL_DIR)\}/([\w./-]*\w)")


def check_paths(files: list[Path]) -> list[str]:
    """Paths written as ${CLAUDE_PLUGIN_ROOT}/... or ${CLAUDE_SKILL_DIR}/... must exist."""
    bad, n = [], 0
    for f in files:
        skill_dir = SKILLS / f.relative_to(SKILLS).parts[0]
        for var, rest in VARPATH.findall(f.read_text(encoding="utf-8")):
            n += 1
            base = PLUGIN if var == "CLAUDE_PLUGIN_ROOT" else skill_dir
            if not (base / rest).exists():
                bad.append(f"path to a missing file: ${{{var}}}/{rest} (in {f.relative_to(PLUGIN)})")
    print(f"plugin paths: {n} checked, {len(bad)} missing")
    return bad


def check_sources() -> list[str]:
    """Each marketplace entry must point at a folder that holds this plugin."""
    bad = []
    for m in (REPO / ".claude-plugin" / "marketplace.json", REPO / ".agents" / "plugins" / "marketplace.json"):
        for entry in json.loads(m.read_text(encoding="utf-8")).get("plugins", []):
            src = entry.get("source")
            if isinstance(src, str) and (REPO / src).resolve() != PLUGIN:
                bad.append(f"{m.relative_to(REPO)}: source {src} is not the plugin folder")
    print(f"marketplace sources: {len(bad)} wrong")
    return bad


def check_versions() -> list[str]:
    text = (REPO / "TRANSFORM" / "package.mo").read_text(encoding="utf-8")
    lib = re.search(r'^\s*version\s*=\s*"([^"]+)"', text, re.M).group(1)
    bad = []
    codex = PLUGIN / ".codex-plugin" / "plugin.json"
    v = json.loads(codex.read_text(encoding="utf-8")).get("version")
    if v != lib:
        bad.append(f"{codex.relative_to(REPO)} has version {v}, the library {lib}")
    claude = PLUGIN / ".claude-plugin" / "plugin.json"
    if "version" in json.loads(claude.read_text(encoding="utf-8")):
        bad.append(f"{claude.relative_to(REPO)} has a version: installed copies would stop "
                   "updating until it changes; leave it out")
    print(f"versions: library {lib}, {len(bad)} problems")
    return bad


def check_validate() -> list[str]:
    exe = shutil.which("claude")
    if not exe:
        print("claude plugin validate: not run (claude is not installed)")
        return []
    bad = []
    for target in (PLUGIN, REPO):
        r = subprocess.run([exe, "plugin", "validate", str(target)], capture_output=True, text=True)
        ok = r.returncode == 0
        print(f"claude plugin validate {target.relative_to(REPO.parent)}: {'passed' if ok else 'FAILED'}")
        if not ok:
            bad.append((r.stdout + r.stderr).strip())
    return bad


def main() -> int:
    files = sorted(SKILLS.rglob("*.md"))
    bad = (check_classes(files) + check_links(files) + check_paths(files) + check_sources()
           + check_versions() + check_validate())
    for b in bad:
        print("  " + b)
    print("PASS" if not bad else "FAIL")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
