# A checkout's own build directories: package builds that outlive the
# containers building them, as SwiftPM's and Cabal's do
# (scripts/make-target.sh), and the packages make build stages
# (scripts/local-state.sh). Each checkout has its own, so two worktrees never
# build into one directory, at once or one after the other. CI caches a
# checkout's (.github/workflows/ci.yml). A checkout's are all under one
# directory, which names the checkout it serves and goes when it does, or
# when no build has used it for a week (prune_checkout_dirs).

CHECKOUT_DIRS="$HOME/.cache/xynolog/checkouts"

# A worktree outlives the work it was made for, and its builds hold
# gigabytes. A checkout built in again after a week builds them anew.
CHECKOUT_DIRS_IDLE_MINUTES=$((7 * 24 * 60))

# checkout_build_dir ROOT NAME: the host directory of build NAME of the
# checkout at ROOT, named by its directory and a digest of its path. Each
# call writes the checkout's path into the directory anew, so that file's
# mtime is the directory's last use.
checkout_build_dir() {
  local digest dir
  digest="$(printf '%s' "$1" | shasum -a 256 | cut -c1-12)"
  dir="$CHECKOUT_DIRS/$(basename "$1")-$digest"
  mkdir -p "$dir"
  printf '%s\n' "$1" > "$dir/checkout"
  printf '%s/%s\n' "$dir" "$2"
}

# prune_checkout_dirs ROOT: removes the build directories of every checkout
# that is gone, and of every other than the one at ROOT that no build has
# used for CHECKOUT_DIRS_IDLE_MINUTES. A directory that names no checkout is
# left as it is. Each is first moved out of the glob's sight, so of the
# pruners that run at once only the one whose move succeeds removes it.
prune_checkout_dirs() {
  local named checkout claimed
  for named in "$CHECKOUT_DIRS"/*/checkout; do
    checkout="$(cat "$named" 2>/dev/null)" || continue
    if [[ -d "$checkout" ]]; then
      [[ "$checkout" == "$1" ]] && continue
      [[ -z "$(find "$named" -mmin +"$CHECKOUT_DIRS_IDLE_MINUTES" 2>/dev/null)" ]] && continue
    fi
    claimed="$(mktemp -d "$CHECKOUT_DIRS/.pruning.XXXXXX")"
    if mv "$(dirname "$named")" "$claimed/" 2>/dev/null; then
      chmod -R u+w "$claimed"
    fi
    rm -rf "$claimed"
  done
}
