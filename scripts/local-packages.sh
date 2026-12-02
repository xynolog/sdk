#!/usr/bin/env bash
# Prints the directory make build stages this checkout's packages in, for a
# reader that is not a shell script (scripts/create-artifact-bundle.py, CI).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
source "$ROOT/scripts/local-state.sh"
printf '%s\n' "$LOCAL_PACKAGES"
