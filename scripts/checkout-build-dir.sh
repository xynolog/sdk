# A package's build directory that outlives the containers building it, as
# SwiftPM's and Cabal's do (scripts/make-target.sh). Each checkout has its
# own, so two worktrees never build into one directory, at once or one after
# the other. CI caches a checkout's (.github/workflows/ci.yml); a checkout's
# are all under one directory, which can go when it does.

# checkout_build_dir ROOT NAME: the host directory of build NAME of the
# checkout at ROOT, named by its directory and a digest of its path.
checkout_build_dir() {
  local digest
  digest="$(printf '%s' "$1" | shasum -a 256 | cut -c1-12)"
  printf '%s/.cache/xynolog/checkouts/%s-%s/%s\n' "$HOME" "$(basename "$1")" "$digest" "$2"
}
