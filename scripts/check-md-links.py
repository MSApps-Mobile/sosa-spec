#!/usr/bin/env python3
"""Fail if a relative Markdown link points at a path that is not in the tree.

Usage: scripts/check-md-links.py [root]
Known-broken links may be listed in .linkcheck-ignore, one "<file>: <target>" per line.
"""
import re
import sys
from pathlib import Path
from urllib.parse import unquote

root = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
LINK = re.compile(r"(?<!!)\[[^\]]*\]\(\s*<?([^)\s>]+)>?(?:\s+\"[^\"]*\")?\s*\)|!\[[^\]]*\]\(\s*<?([^)\s>]+)>?")
FENCE = re.compile(r"^\s*(```|~~~)")
ignore = set()
ign = root / ".linkcheck-ignore"
if ign.exists():
    ignore = {l.strip() for l in ign.read_text().splitlines() if l.strip() and not l.startswith("#")}

bad = 0
for md in sorted(root.rglob("*.md")):
    if ".git" in md.relative_to(root).parts:
        continue
    rel = md.relative_to(root).as_posix()
    in_fence = False
    for n, line in enumerate(md.read_text(encoding="utf-8").splitlines(), 1):
        if FENCE.match(line):
            in_fence = not in_fence
            continue
        if in_fence:
            continue
        for m in LINK.finditer(line):
            target = m.group(1) or m.group(2)
            if re.match(r"^([a-zA-Z][a-zA-Z0-9+.-]*:|//|#)", target):
                continue
            path = unquote(target.split("#", 1)[0].split("?", 1)[0])
            if not path:
                continue
            dest = (root / path.lstrip("/")) if path.startswith("/") else (md.parent / path)
            if dest.exists() or f"{rel}: {target}" in ignore:
                continue
            print(f"BROKEN {rel}:{n}: {target}")
            bad += 1
print(f"{bad} broken relative link(s)")
sys.exit(1 if bad else 0)
