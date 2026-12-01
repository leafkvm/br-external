#!/usr/bin/env bash
# Reuse the scripts' environment; install only on creation or requirements changes.
set -euo pipefail

scripts_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
tools_venv=${LEAFKVM_TOOLS_VENV:-$scripts_dir/.venv}
requirements=$scripts_dir/oss-requirements.txt

if [ ! -x "$tools_venv/bin/python" ]; then
    "${PYTHON:-python3}" -m venv "$tools_venv"
fi
if ! cmp -s "$requirements" "$tools_venv/.installed-requirements.txt"; then
    "$tools_venv/bin/python" -m pip install -r "$requirements"
    cp "$requirements" "$tools_venv/.installed-requirements.txt"
fi
echo "Script environment ready: $tools_venv"
