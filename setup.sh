#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
if [[ $(uname -s) == Darwin ]]; then
    if ! command -v brew >/dev/null; then
        echo 'Install Homebrew first: https://brew.sh/' >&2
        exit 1
    fi
    brew list --versions gcc >/dev/null || brew install gcc
fi
python3 - <<'PY'
import glob, os, re, shutil, json, platform
from pathlib import Path
mac = platform.system() == 'Darwin'
if mac:
    paths = glob.glob('/opt/homebrew/bin/g++-*') + glob.glob('/usr/local/bin/g++-*')
    paths = [p for p in paths if re.fullmatch(r'g\+\+-\d+', os.path.basename(p)) and os.access(p, os.X_OK)]
    compiler = max(paths, key=lambda p: int(p.rsplit('-',1)[1])) if paths else None
else:
    compiler = shutil.which('g++')
if not compiler:
    raise SystemExit('GNU C++ compiler not found.')
arch = 'arm64' if platform.machine() in ('arm64','aarch64') else 'x64'
config = {'configurations':[{'name':'GNU C++','compilerPath':compiler,'intelliSenseMode':('macos' if mac else 'linux')+'-gcc-'+arch,'cppStandard':'c++17','cStandard':'c17','includePath':['${workspaceFolder}/**']}],'version':4}
Path('.vscode').mkdir(exist_ok=True)
Path('.vscode/c_cpp_properties.json').write_text(json.dumps(config,indent=2)+'\n')
print('VS Code compiler configured:', compiler)
PY
