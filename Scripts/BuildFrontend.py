#!/usr/bin/env python3
"""Compiles the frontend, from FrontendSource into Sources/Frontend, which Run.py and Distribute.py pack into the
cassette.

It generates the TypeScript of the window with sd-cli generate, installs the frontend's dependencies if they're missing, empties
the destination, keeping its .gitignore, and builds the page with Vite.
"""

import shutil
import subprocess
import sys
from pathlib import Path

root = Path(__file__).resolve().parent.parent
source = root / "FrontendSource"
destination = root / "Sources/Frontend"
npm = shutil.which("npm")


def run(command, cwd):
    """Runs a command, and stops the script if it fails."""
    if subprocess.run(command, cwd=cwd).returncode != 0:
        sys.exit(1)


run(["swift", "run", "sd-cli", "generate", "Sources/CassetteApp", "-e", "ts", "-r", "."], root)
if not (source / "node_modules").is_dir():
    run([npm, "ci"], source)

destination.mkdir(parents=True, exist_ok=True)
for item in destination.iterdir():
    if item.name != ".gitignore":
        shutil.rmtree(item) if item.is_dir() else item.unlink()

run([npm, "run", "build"], source)
