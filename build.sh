#!/usr/bin/env bash
# Shared release entry point; works from any working directory.
set -euo pipefail
project_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
exec python3 "$project_dir/scripts/tools/build_release.py" "$@"
