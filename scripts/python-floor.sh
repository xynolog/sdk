#!/usr/bin/env bash

# The oldest Python the SDK supports: the X.Y of `requires-python` in
# python/sdk/pyproject.toml, where it is stated once. The Python checks, the
# build of the Python archives and the clean room's install each run in a
# container of it. With no single floor it says so and fails.
python_floor() {
  local root="$1" floor
  floor="$(sed -nE 's/^requires-python = ">=([0-9]+\.[0-9]+)"$/\1/p' "$root/python/sdk/pyproject.toml")"
  if [[ -z "$floor" || "$floor" == *$'\n'* ]]; then
    echo 'python/sdk/pyproject.toml states no single requires-python = ">=X.Y"' >&2
    return 1
  fi
  printf '%s\n' "$floor"
}
