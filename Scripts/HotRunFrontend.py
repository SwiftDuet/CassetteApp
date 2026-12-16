#!/usr/bin/env python3
"""Runs Vite's development server, with hot module replacement, and opens the page in the browser.

The server is at http://localhost:5173. Stop it with Ctrl+C. HotRun.py runs it with the application, which shows the
page from the server instead of the browser.
"""

import shutil
import subprocess
import sys
import threading
import webbrowser
from pathlib import Path

root = Path(__file__).resolve().parent.parent
source = root / "FrontendSource"
npm = shutil.which("npm")

generate = ["swift", "run", "sd-cli", "generate", "Sources/CassetteApp", "-e", "ts", "-r", "."]
if subprocess.run(generate, cwd=root).returncode != 0:
    sys.exit(1)
if not (source / "node_modules").is_dir() and subprocess.run([npm, "ci"], cwd=source).returncode != 0:
    sys.exit(1)

threading.Timer(1.5, webbrowser.open, ["http://localhost:5173/"]).start()
try:
    sys.exit(subprocess.run([npm, "run", "dev", "--", "--clearScreen", "false"], cwd=source).returncode)
except KeyboardInterrupt:
    pass
