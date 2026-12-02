# A checkout's own build directories: package builds that outlive the
# containers building them, as SwiftPM's and Cabal's do
# (scripts/make-target.sh), and the packages make build stages
# (scripts/local-state.sh). Each checkout has its own, so two worktrees never
# build into one directory, at once or one after the other. CI caches a
# checkout's (.github/workflows/ci.yml). A checkout's are all under one
# directory, which names the checkout it serves and goes when it does
# (prune_checkout_dirs).

CHECKOUT_DIRS="$HOME/.cache/xynolog/checkouts"

# checkout_build_dir ROOT NAME: the host directory of build NAME of the
# checkout at ROOT, named by its directory and a digest of its path.
checkout_build_dir() {
  local digest dir
  digest="$(printf '%s' "$1" | shasum -a 256 | cut -c1-12)"
  dir="$CHECKOUT_DIRS/$(basename "$1")-$digest"
  mkdir -p "$dir"
  printf '%s\n' "$1" > "$dir/checkout"
  printf '%s/%s\n' "$dir" "$2"
}

# prune_checkout_dirs: removes the build directories of every checkout that
# is gone. A directory that names no checkout is left as it is.
prune_checkout_dirs() {
  local named dir
  for named in "$CHECKOUT_DIRS"/*/checkout; do
    [[ -f "$named" ]] || continue
    [[ -d "$(cat "$named")" ]] && continue
    dir="$(dirname "$named")"
    chmod -R u+w "$dir"
    rm -rf "$dir"
  done
}
