#!/usr/bin/env bash
# Standard-library launcher: no virtual environment or pip installation required.
set -euo pipefail
project_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if ! command -v python3 >/dev/null 2>&1; then
    printf 'Python 3 is required for the development launcher. Install Python 3 and retry.\n' >&2
    exit 1
fi
exec python3 "$project_dir/scripts/tools/launch_menu.py" "$@"
