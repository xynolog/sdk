#!/usr/bin/env bash
set -euo pipefail

# The persistent uv cache is a mounted volume while builds run under /tmp, so
# cached files and the environment live on different filesystems. Copying is
# therefore the supported link mode; making it explicit avoids uv's fallback
# warning without changing the resulting environment.
export UV_LINK_MODE=copy

# The version this build gives the package (scripts/sdk_version.py python).
VERSION="${1:?usage: publish-python-local.sh <version>}"
ROOT=/source
SCRATCH="$(mktemp -d /tmp/xynolog-sdk-python.XXXXXX)"
trap 'rm -rf "$SCRATCH"' EXIT

mkdir -p "$SCRATCH/python"
cp -a "$ROOT/python/sdk" "$SCRATCH/python/sdk"
cp -a /protocol "$SCRATCH/protocol"
mkdir -p "$SCRATCH/scripts"
# What the checkout's pyproject.toml derives its version from, until
# build-python-sdk.sh states this build's.
cp "$ROOT/scripts/sdk_version.py" "$SCRATCH/scripts/"
cp "$ROOT/LICENSE" "$ROOT/version.json" "$ROOT/Makefile" "$SCRATCH/"

cd "$SCRATCH"
python/sdk/scripts/build-python-sdk.sh "$VERSION"

mkdir -p /artifacts
cp -f python/sdk/dist/* /artifacts/

printf '\nPython SDK distribution files are ready under /artifacts\n'
