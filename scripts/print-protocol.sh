#!/usr/bin/env bash
# Lay the pinned Protocol's tree over the protocol checkout: each JSON file of
# specs/src, each OpenAPI document's bundle and each case of the conformance
# corpus, as the printer writes them of definitions/ (xynolog-codegen print).
# The SDKs' tests and builds read them there, and every artifact bundle
# carries the tree (create-artifact-bundle.py).
#
# The tree is printed once into a store outside the checkout, as one archive,
# tree.tar, whose members are its files by their paths from Protocol's root.
# The store is named by the generator workspace's fingerprint
# (generator-workspace.sh): of all the printer is built and run from. A later
# run with the same fingerprint lays the tree from the store, and builds no
# image and runs no container. CI's protocol job caches the store
# (.github/actions/restore-protocol-tree) and hands it to the run's other jobs
# (.github/actions/fetch-protocol-tree).
#
# Laid over the checkout, the tree leaves it as Protocol commits it: Protocol
# commits each file the printer writes with the same bytes, or ignores it,
# and commits no file of the tree's that the printer does not write.
#
#   print-protocol.sh            lay the tree, printing it into the store
#                                first when the store lacks it
#   print-protocol.sh --store    print the store's directory, the fingerprint
#                                its name
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
source "$ROOT/build-tools/container-runtime.sh"
source "$ROOT/scripts/run-container-quietly.sh"
source "$ROOT/scripts/require-protocol-pin.sh"
source "$ROOT/scripts/ocaml-dune-cache.sh"
source "$ROOT/scripts/generator-workspace.sh"
source "$ROOT/scripts/checkout-archive.sh"

usage() {
  echo 'Usage: print-protocol.sh [--store]' >&2
  exit 2
}
(($# <= 1)) || usage

revision="$(require_protocol_pin "$ROOT")"
store="$HOME/.cache/xynolog/protocol-tree/$(generator_fingerprint "$ROOT")"

case "${1:-}" in
  --store) echo "$store"; exit ;;
  '') ;;
  *) usage ;;
esac

if [[ ! -f "$store/tree.tar" ]]; then
  echo "Printing Protocol's tree of pinned revision $revision…"
  RUNTIME="$(detect_container_runtime)"
  run_container_quietly bash "$ROOT/build-tools/ocaml/toolchain-image.sh" "$ROOT/codegen"
  ocaml_dune_options codegen
  mkdir -p "$(dirname "$store")"
  staging="$(mktemp -d "$store.XXXXXX")"
  log="$(mktemp "${TMPDIR:-/tmp}/xynolog-protocol-tree.XXXXXX")"
  trap 'rm -rf "$staging" "$log"' EXIT
  # The printer writes into a directory it alone writes, so the archive holds
  # exactly what it printed. The archive reaches the host on standard output,
  # so it is the checkout's user's; the build's progress is kept, and shown
  # if it fails. Its members are in name order, owned by root, read-write by
  # their owner, and dated 1970, so two prints of one fingerprint are one
  # archive.
  if ! checkout_archive "$ROOT" codegen protocol |
    "$RUNTIME" run --rm --interactive --workdir /tmp --memory 4g "${OCAML_DUNE_OPTIONS[@]}" \
      xynolog-ocaml-toolchain bash -euc '
        set -o pipefail
        exec 3>&1 1>&2
        mkdir /tmp/sdk
        tar -C /tmp/sdk -xf -
        cd /tmp/sdk/codegen
        dune build ./bin/main.exe
        ./_build/default/bin/main.exe print /tmp/tree | LC_ALL=C sort > /tmp/printed
        test -s /tmp/printed
        tar -C /tmp/tree --format=ustar --owner=0 --group=0 --numeric-owner --mode=0644 --mtime=@0 \
          -cf - -T /tmp/printed >&3' > "$staging/tree.tar" 2> "$log"; then
    cat "$log" >&2
    exit 1
  fi
  if [[ -e "$store" ]]; then
    rm -rf "$staging"
  else
    mv "$staging" "$store"
  fi
fi

printed="$(tar -tf "$store/tree.tar")"
[[ -n "$printed" ]] || { echo "print-protocol.sh: $store/tree.tar holds no file" >&2; exit 1; }

# Where the tree lies in Protocol's checkout: its JSON files under specs/ and
# under the corpus's two directories. The printer writes nothing elsewhere.
tree_directories=(specs conformance/sdk conformance/worker)
elsewhere="$(printf '%s\n' "$printed" | grep -Ev "^($(IFS='|'; echo "${tree_directories[*]}"))/" || true)"
if [[ -n "$elsewhere" ]]; then
  printf 'The printer writes these files outside %s:\n%s\n' "${tree_directories[*]}" "$elsewhere" >&2
  exit 1
fi

# Protocol commits no JSON file there that the printer does not write.
committed="$(git -C "$ROOT/protocol" ls-files -- "${tree_directories[@]}" | sed -n '/\.json$/p')"
unprinted="$(LC_ALL=C comm -23 <(printf '%s\n' "$committed" | LC_ALL=C sort) <(printf '%s\n' "$printed" | LC_ALL=C sort) | sed '/^$/d')"
if [[ -n "$unprinted" ]]; then
  printf 'Protocol %s commits these files of its tree, and the printer writes none of them:\n%s\n' \
    "$revision" "$unprinted" >&2
  exit 1
fi

# What Protocol ignores there, an earlier tree among it, goes first, so the
# checkout holds this tree's files and no other's. Each file the archive holds
# takes the time it is laid at, as a checkout's would, so no build takes a
# file it changed for one it already built.
git -C "$ROOT/protocol" clean -fdXq -- "${tree_directories[@]}"
tar -C "$ROOT/protocol" -xmf "$store/tree.tar"
changed="$(git -C "$ROOT/protocol" status --porcelain --untracked-files=all)"
if [[ -n "$changed" ]]; then
  printf 'Protocol %s, its tree laid over it as the printer writes it, is not as Protocol commits it:\n%s\n' \
    "$revision" "$changed" >&2
  exit 1
fi
echo "Protocol's tree of pinned revision $revision, $(printf '%s\n' "$printed" | wc -l | tr -d ' ') files, laid over the protocol checkout from $store."
