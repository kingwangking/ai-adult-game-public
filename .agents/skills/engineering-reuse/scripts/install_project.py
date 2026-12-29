#!/usr/bin/env python3
"""Offline, scoped installer for the project-local engineering-reuse Agent Skill.

Dry-run by default. Never changes AGENTS.md, docs/agent/skills.md, source code,
permissions, private assets, or an existing different skill without --update.
Requires Python 3.9+ and a local personal-assets clone.
"""
from __future__ import annotations

import argparse
import hashlib
import shutil
import sys
from pathlib import Path

FILES = (
    "SKILL.md",
    "references/REUSE-MODES.md",
    "references/PROJECT-ADOPTION.md",
    "references/MATURE-REFERENCES.md",
    "scripts/install_project.py",
)


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", required=True, type=Path, help="Existing engineering project root")
    parser.add_argument("--apply", action="store_true", help="Write missing skill files (default: dry-run)")
    parser.add_argument("--update", action="store_true", help="Allow overwriting different skill files, with --apply")
    parser.add_argument("--verify", action="store_true", help="Verify installed skill bytes; do not write")
    args = parser.parse_args()

    source = Path(__file__).resolve().parents[1]
    project = args.project.expanduser().resolve()
    target = project / ".agents" / "skills" / "engineering-reuse"
    if not project.is_dir():
        parser.error("project must be an existing directory")
    if (args.update or args.apply) and args.verify:
        parser.error("--verify cannot be combined with --apply or --update")
    if args.update and not args.apply:
        parser.error("--update requires --apply")
    if any(part.is_symlink() for part in (project / ".agents", project / ".agents" / "skills", target)):
        parser.error("refusing to write through a project skill-directory symlink")

    planned = []
    conflict = False
    for rel in FILES:
        src, dst = source / rel, target / rel
        if not src.is_file():
            parser.error("missing skill source file: " + str(src))
        if dst.is_symlink():
            parser.error("refusing to overwrite symlink: " + str(dst))
        if dst.is_file():
            if sha256(src) == sha256(dst):
                status = "UNCHANGED"
            else:
                status = "DIFFERENT"
                if not (args.apply and args.update):
                    conflict = True
        else:
            status = "MISSING"
            if args.verify:
                conflict = True
        planned.append((rel, src, dst, status))

    for rel, src, dst, status in planned:
        action = ("INSTALL" if status == "MISSING" else
                  "UPDATE" if status == "DIFFERENT" else "KEEP")
        print(f"{status:10} {rel}")
        if args.apply and action in ("INSTALL", "UPDATE") and not conflict:
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(src, dst)

    if conflict:
        print("FAIL: destination differs/missing; review the diff and use --apply --update only when authorized",
              file=sys.stderr)
        return 2
    if args.verify:
        print("VERIFIED: all expected files have identical bytes")
    elif args.apply:
        print("INSTALLED: update AGENTS.md and docs/agent/skills.md in the owning project PR, then verify discovery")
    else:
        print("DRY_RUN: pass --apply to install; existing different files require reviewed --update")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
