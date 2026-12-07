#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
source "$ROOT/build-tools/container-runtime.sh"
source "$ROOT/scripts/ocaml-opam-switch.sh"
source "$ROOT/scripts/local-state.sh"
CACHE_ROOT="${XDG_CACHE_HOME:-$HOME/.cache}/xynolog-sdk"
LANGUAGES=(typescript python rust go csharp haskell kotlin ocaml swift)

remove_path() {
  local path="$1"
  [[ -e "$path" || -L "$path" ]] || return 0
  # Go marks module-cache directories read-only. Make directories writable by
  # their owner so removing SDK-owned outputs works on macOS and Linux alike.
  if [[ -d "$path" ]]; then
    find "$path" -type d -exec chmod u+rwx {} +
  fi
  rm -rf "$path"
}

clean_language() {
  local language="$1"
  local source_root="$ROOT/$language" build
  # A build's own directories, claimed by runs that never handed them back
  # (claim_build_dir), go with it.
  local -a cache_paths=()

  case "$language" in
    typescript) cache_paths=("$LOCAL_PACKAGES/npm") ;;
    python) cache_paths=("$LOCAL_PACKAGES/python" "$LOCAL_CACHES/uv-cache") ;;
    rust) cache_paths=("$LOCAL_PACKAGES/rust" "$LOCAL_CACHES/rust") ;;
    go) cache_paths=("$LOCAL_PACKAGES/go-proxy" "$LOCAL_CACHES/go-mod-cache" "$LOCAL_CACHES/go-build-cache") ;;
    csharp) cache_paths=("$LOCAL_PACKAGES/nuget" "$LOCAL_CACHES/nuget-cache") ;;
    haskell)
      build="$(checkout_build_dir "$ROOT" haskell-build)"
      cache_paths=("$LOCAL_PACKAGES/haskell" "$build" "$build".run.*) ;;
    kotlin) cache_paths=("$LOCAL_PACKAGES/kotlin-maven" "$LOCAL_CACHES/gradle-cache") ;;
    ocaml) cache_paths=("$LOCAL_PACKAGES/opam-repo") ;;
    swift)
      build="$(checkout_build_dir "$ROOT" swift-build)"
      cache_paths=("$LOCAL_PACKAGES/swift" "$LOCAL_CACHES/swift-cache" "$build" "$build".run.*) ;;
    *) echo "Unknown SDK language: $language" >&2; return 2 ;;
  esac

  printf '==> Cleaning %s build outputs and local artifacts\n' "$language"
  if [[ -d "$source_root" ]]; then
    while IFS= read -r -d '' output; do
      remove_path "$output"
    done < <(find "$source_root" -type d \
      \( -name node_modules -o -name dist -o -name target -o -name .gradle \
      -o -name build -o -name obj -o -name .build -o -name dist-newstyle \
      -o -name _build -o -name __pycache__ -o -name .pytest_cache \
      -o -name .mypy_cache -o -name .ruff_cache -o -name .tox -o -name .venv \
      -o -name coverage -o -name .coverage \) \
      -prune -print0)
  fi
  for path in "${cache_paths[@]}"; do
    remove_path "$path"
  done
  if [[ "$language" == ocaml ]]; then
    remove_named_volume "$OCAML_OPAM_SWITCH"
  fi
}

remove_named_volume() {
  local name="$1" runtime
  runtime="$(detect_container_runtime 2>/dev/null || true)"
  [[ -n "$runtime" ]] || return 0
  if "$runtime" volume inspect "$name" >/dev/null 2>&1; then
    printf '    Removing container volume %s\n' "$name"
    "$runtime" volume rm "$name" >/dev/null
  fi
}

clean_local_artifacts() {
  printf '==> Cleaning local packages, shared caches and cached bundles\n'
  remove_path "$LOCAL_PACKAGES"
  remove_path "$LOCAL_CACHES"
  remove_path "$CACHE_ROOT/bundles"
  remove_named_volume "$OCAML_OPAM_SWITCH"
}

clean_temporary_outputs() {
  local temp_root="${TMPDIR:-/tmp}"
  printf '==> Cleaning interrupted SDK temporary build directories\n'
  remove_path /tmp/xynolog-sdk-rust
  if [[ -d "$temp_root" ]]; then
    while IFS= read -r -d '' output; do
      remove_path "$output"
    done < <(find "$temp_root" -mindepth 1 -maxdepth 1 -type d \
      \( -name 'xynolog-sdk-python.*' -o -name 'xynolog-go-proxy.*' \) \
      -prune -print0)
  fi
}

clean_all() {
  local language
  for language in "${LANGUAGES[@]}"; do
    clean_language "$language"
  done
  rm -rf "$ROOT/coverage"
  clean_local_artifacts
  clean_temporary_outputs
  echo 'Clean complete. Downloaded container images and external SDK_ARTIFACTS destinations were left untouched.'
}

case "${1:-all}" in
  all) clean_all ;;
  local)
    clean_local_artifacts
    clean_temporary_outputs
    ;;
  typescript|python|rust|go|csharp|haskell|kotlin|ocaml|swift)
    clean_language "$1"
    ;;
  *) echo 'Usage: clean-sdk.sh {all|local|typescript|python|rust|go|csharp|haskell|kotlin|ocaml|swift}' >&2; exit 2 ;;
esac
