#!/usr/bin/env python3
"""Compiles the frontend with BuildFrontend.py, packs it into the cassette, and runs the debug build, which has no
bundle."""

import subprocess
import sys
from pathlib import Path

root = Path(__file__).resolve().parent.parent
pack = [
    "swift", "run", "sd-cli", "cassette", "pack", "Sources/Frontend",
    "--output", "Sources/FrontendCassette/Main.cassette", "--c-source", "--name", "Main",
]  # fmt: skip

for command in (
    [sys.executable, "Scripts/BuildFrontend.py"],
    pack,
    ["swift", "run", "CassetteApp"],
):
    if subprocess.run(command, cwd=root).returncode != 0:
        sys.exit(1)
