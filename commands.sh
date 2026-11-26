#!/usr/bin/env bash
runcode() (
    set -e
    cd "$(git rev-parse --show-toplevel)"
    local source="${1:-}" compiler="${CXX:-g++}" binary
    if [[ -z "$source" ]]; then
        source=$(python3 - <<'PYCODE'
import os
from pathlib import Path
files = []
for root, dirs, names in os.walk('.'):
    dirs[:] = [d for d in dirs if d not in {'.git', '.vscode', 'build', 'node_modules'}]
    for name in names:
        p = Path(root) / name
        if p.suffix in {'.cpp', '.cc', '.cxx'}:
            files.append(p)
if files:
    print(max(files, key=lambda p: (p.stat().st_mtime_ns, str(p))))
PYCODE
        )
    fi
    if [[ -z "$source" || ! -f "$source" ]]; then
        echo "No C++ source file found: $source" >&2
        return 1
    fi
    printf 'Running: %s\n' "$source"
    if [[ "$(uname -s)" == Darwin && -z "${CXX:-}" ]]; then
        compiler=$(python3 - <<'PYCODE'
import glob, os, re
paths = glob.glob('/opt/homebrew/bin/g++-*') + glob.glob('/usr/local/bin/g++-*')
paths = [p for p in paths if re.fullmatch(r'g\+\+-\d+', os.path.basename(p)) and os.access(p, os.X_OK)]
if paths:
    print(max(paths, key=lambda p: int(p.rsplit('-', 1)[1])))
PYCODE
        )
        if [[ -z "$compiler" ]]; then
            echo 'GNU GCC not found. Run: brew install gcc' >&2
            return 1
        fi
    fi
    binary=$(mktemp "${TMPDIR:-/tmp}/problem-solving.XXXXXX")
    trap 'rm -f "$binary"' EXIT
    "$compiler" -std=c++17 -O2 -Wall -Wextra "$source" -o "$binary"
    "$binary"
)
push() (
    set -e
    cd "$(git rev-parse --show-toplevel)"
    local message="$*"
    if [[ -z "$message" || "$message" == this ]]; then
        message="Update problem solving"
    fi
    local branch
    branch=$(git symbolic-ref --short HEAD)
    git add -A
    if ! git diff --cached --quiet; then
        git commit -m "$message"
    fi
    git push -u origin "$branch"
)
