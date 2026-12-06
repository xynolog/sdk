# The xynolog-ocaml-toolchain containers keep dune's shared cache on the host,
# so that a dune workspace's locked packages, the compiler first, are built
# once and restored after, in this run's other containers and in later runs.
# Dune keeps a package's build only when it caches every rule, and the
# workspace's _build and the mounted cache are on different file systems, so
# entries are copied rather than hard-linked. A cached package can hold the
# path of the workspace that built it (ocamlfind's configuration does), and a
# package built later reads that path. So each workspace has a cache of its
# own, and every container builds a workspace at /tmp/sdk/<its path>. CI
# caches each directory (.github/actions/restore-ocaml-dune-cache).
#
# A cached workspace fetches nothing, menhir's archive, which holds symlinks,
# included. The containers' curl retries a fetch that fails
# (scripts/ocaml-toolchain.curlrc).

# ocaml_dune_cache_dir WORKSPACE: the host directory of the dune workspace's
# cache, WORKSPACE being its path from the checkout's root.
ocaml_dune_cache_dir() {
  printf '%s\n' "$HOME/.cache/xynolog/ocaml-dune/$1"
}

# ocaml_dune_options WORKSPACE: trim the workspace's cache when it is due, in
# a container of the OCaml toolchain's image on RUNTIME, and set
# OCAML_DUNE_OPTIONS to the options a container that builds the workspace runs
# with: the workspace's cache, and curl's retries for the fetches dune makes.
#
# Each build adds what it built to the cache, the workspace's own rules too,
# so a cache never trimmed grows without bound. A container holds a host file
# open for each mounted file it reads until it exits, and a trim reads every
# entry, so a few trims of a large cache at once fill the host's file table.
# So the host measures the cache, which holds nothing open, and only past
# 15 GB is it trimmed, to 10 GB. The 10 GB hold the locked packages and the
# rules of the branches built lately: a run of test-codegen adds about 1 GB
# and one of test-ocaml about 0.65 GB, so a trim comes every five runs or
# more. Dune trims least recently used first, by an entry's ctime
# (trimmer.ml), and restoring an entry by copy updates it.
ocaml_dune_options() {
  local cache kib
  cache="$(ocaml_dune_cache_dir "$1")"
  mkdir -p "$cache"
  kib="$(du -sk "$cache" | cut -f1)"
  if ((kib > 15 * 1000 * 1000 * 1000 / 1024)); then
    "$RUNTIME" run --rm --volume "$cache:/home/opam/.cache/dune" \
      xynolog-ocaml-toolchain dune cache trim --size=10GB
  fi
  OCAML_DUNE_OPTIONS=(
    --volume "$cache:/home/opam/.cache/dune"
    --env DUNE_CACHE=enabled
    --env DUNE_CACHE_STORAGE_MODE=copy
    --volume "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)/ocaml-toolchain.curlrc:/home/opam/.curlrc:ro"
  )
}
