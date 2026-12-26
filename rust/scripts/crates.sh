#!/usr/bin/env bash
# crates.sh bundled|published — the workspace's crates, one name a line, each
# after the ones it depends on:
#
#   bundled    the crates an SDK bundle carries: the members whose manifest
#              takes the workspace's version (`version.workspace = true`)
#   published  those of them crates.io takes: all but the ones whose manifest
#              says `publish = false`
set -euo pipefail
cd "$(dirname "$0")/.."

case "${1:-}" in
  bundled | published) which=$1 ;;
  *) echo 'usage: crates.sh bundled|published' >&2; exit 2 ;;
esac

while IFS= read -r member; do
  manifest="$member/Cargo.toml"
  grep -q '^version\.workspace = true$' "$manifest" || continue
  if [[ "$which" == published ]] && grep -q '^publish = false$' "$manifest"; then continue; fi
  awk -F'"' '/^name = / { print $2; exit }' "$manifest"
done < <(awk '/^members = \[/ { listed = 1; next } listed && /^\]/ { exit } listed { gsub(/[", ]/, ""); print }' Cargo.toml)
