#!/usr/bin/env python3
"""Copies the template into a project.

    python3 adopt.py <target> --project "Name" --owner "Name" [--force]

The target may be a new directory or an existing repository. A file that
already exists there is left alone and reported, unless --force is given, so
adopting into a project with its own AGENTS.md or Makefile never destroys
work: merge those by hand. The placeholders the template carries are filled
in from the arguments. Running it twice is safe.

Standard library only, Python 3.9 or later.
"""

import argparse
import datetime
import os
import shutil
import stat
import subprocess
import sys
from pathlib import Path

PAYLOAD = Path(__file__).resolve().parent / "template"
OPEN, CLOSE = "{" * 2, "}" * 2


def substitute(text, values):
    for key, value in values.items():
        text = text.replace(f"{OPEN}{key}{CLOSE}", value)

    return text


def entries(root):
    """Yields every file and symlink under root, relative to it."""
    for base, dirs, files in os.walk(root):
        dirs[:] = [d for d in dirs if d != "__pycache__"]

        for name in list(dirs):
            if os.path.islink(os.path.join(base, name)):
                dirs.remove(name)
                yield Path(base, name).relative_to(root)

        for name in files:
            if name != ".DS_Store":
                yield Path(base, name).relative_to(root)


def adopt(target, values, force):
    copied, skipped = [], []

    for rel in sorted(entries(PAYLOAD)):
        source, dest = PAYLOAD / rel, target / rel

        if (dest.exists() or dest.is_symlink()) and not force:
            skipped.append(rel)
            continue

        dest.parent.mkdir(parents=True, exist_ok=True)

        if dest.is_symlink() or dest.is_file():
            dest.unlink()

        if source.is_symlink():
            os.symlink(os.readlink(source), dest)
        else:
            try:
                text = source.read_text(encoding="utf-8")
                dest.write_text(substitute(text, values), encoding="utf-8")
            except UnicodeDecodeError:
                shutil.copyfile(source, dest)

            dest.chmod(stat.S_IMODE(source.stat().st_mode))

        copied.append(rel)

    return copied, skipped


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("target", help="the project directory (created if missing)")
    parser.add_argument("--project", help="the project's name (default: the directory's name)")
    parser.add_argument("--owner", required=True, help="the person whose word gates production and spend")
    parser.add_argument("--force", action="store_true", help="overwrite files that already exist")
    args = parser.parse_args(argv)

    target = Path(args.target).expanduser().resolve()
    target.mkdir(parents=True, exist_ok=True)

    if target == PAYLOAD or PAYLOAD in target.parents:
        sys.exit("adopt: the target is inside the template itself")

    values = {
        "PROJECT": args.project or target.name,
        "OWNER": args.owner,
        "DATE": datetime.date.today().isoformat(),
    }
    copied, skipped = adopt(target, values, args.force)

    (target / "scratch").mkdir(exist_ok=True)

    inside = subprocess.run(
        ["git", "-C", str(target), "rev-parse", "--is-inside-work-tree"],
        capture_output=True,
    )

    if inside.returncode != 0:
        subprocess.run(["git", "-C", str(target), "init", "-q"], check=True)
        print("adopt: initialised a git repository")

    print(f"adopt: copied {len(copied)} files into {target}")

    if skipped:
        print(f"adopt: left {len(skipped)} existing files alone; merge these by hand:")

        for rel in skipped:
            print(f"    {rel}    (template copy: {PAYLOAD / rel})")

    print(
        "\nNext:\n"
        f"  cd {target}\n"
        "  make test-tools                the checkers' own tests; these pass now\n"
        "  make docs-check                lists every part still to be filled in\n"
        f"  then generate the project: {PAYLOAD.parent / 'bootstrap' / 'generate.md'}\n"
    )

    return 0


if __name__ == "__main__":
    sys.exit(main())
