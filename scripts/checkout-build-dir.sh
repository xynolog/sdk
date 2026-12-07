# A checkout's own build directories: package builds that outlive the
# containers building them, as SwiftPM's and Cabal's do
# (scripts/make-target.sh), each conformance run's image context
# (make-target.sh), and the packages make build stages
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
# mtime is the directory's last use. It is written beside and renamed into
# place, so a pruner reading it at once reads the path, never an empty file.
checkout_build_dir() {
  local digest dir named
  digest="$(printf '%s' "$1" | shasum -a 256 | cut -c1-12)"
  dir="$CHECKOUT_DIRS/$(basename "$1")-$digest"
  mkdir -p "$dir"
  named="$(mktemp "$dir/checkout.XXXXXX")"
  printf '%s\n' "$1" > "$named"
  mv -f "$named" "$dir/checkout"
  printf '%s/%s\n' "$dir" "$2"
}

# claim_build_dir ROOT NAME: claims build NAME of the checkout at ROOT for
# this run alone, and prints the directory the run builds in. Neither SwiftPM
# nor Cabal can share a build directory between two containers building at
# once: SwiftPM's lock on it is a file lock, which no container's kernel sees
# another's take, and Cabal takes none. So the run moves the build out of the
# checkout's directory into one of its own, a fresh one beside it. Of the
# runs that move it at once, one succeeds; the others find none and build
# into an empty directory, from nothing.
claim_build_dir() {
  local build run
  build="$(checkout_build_dir "$1" "$2")"
  run="$(mktemp -d "$build.run.XXXXXX")"
  if ! mv "$build" "$run/" 2>/dev/null; then
    if [[ -e "$build" ]]; then
      echo "checkout-build-dir.sh: cannot move $build into $run" >&2
      return 1
    fi
    mkdir "$run/$2"
  fi
  printf '%s/%s\n' "$run" "$2"
}

# return_build_dir DIR: hands the build at DIR, which claim_build_dir
# printed, back to its checkout, for the next run to claim. It is moved into
# the checkout's directory under its own name, which fails when another run
# handed its build back first: the build is then removed, and the checkout
# keeps the other. A run killed before it hands its build back leaves it in
# its own directory beside the checkout's build, which goes with the
# checkout's directory (prune_checkout_dirs) or with clean-sdk.sh.
return_build_dir() {
  local run build
  run="$(dirname "$1")"
  build="$(dirname "$run")/$(basename "$1")"
  if ! mv "$1" "$(dirname "$run")/" 2>/dev/null; then
    if [[ ! -d "$build" ]]; then
      echo "checkout-build-dir.sh: cannot move $1 back to $build" >&2
      return 1
    fi
    chmod -R u+w "$run"
  fi
  rm -rf "$run"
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
