#!/usr/bin/env bash
# The gateway the conformance suites run the SDKs' drivers against: images'
# gateway, of the commit conformance/images.commit names, compiled on this
# checkout's Rust SDK. The gateway takes every channel and payload it knows
# from the Rust SDK, so this one speaks the Protocol this checkout pins,
# where a published one speaks the Protocol of its release and refuses what
# is newer.
#
# conformance/images.commit names any commit of images, one of a branch among
# them, and moves when the suites need a gateway that behaves otherwise, or
# when that commit's no longer compiles on the Rust SDK.
#
# It is built once into a store outside the checkout, named by the
# fingerprint of all it is built from (workspace-fingerprint.py): images'
# commit, the toolchain's image, this script and the Rust SDK's workspace. A
# later run with the same fingerprint takes it from there. CI's gateway job
# caches the store and hands it to the run's conformance jobs. The binary is
# written beside where it goes and renamed into place, so runs started
# together never take one half written.
#
#   conformance-gateway.sh            print the binary's path, building it
#                                     into the store first when the store
#                                     lacks it
#   conformance-gateway.sh --store    print the store's directory and its
#                                     fingerprint, as the lines CI adds to a
#                                     step's outputs
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
source "$ROOT/build-tools/container-runtime.sh"
source "$ROOT/scripts/checkout-archive.sh"
source "$ROOT/scripts/ci-image.sh"

usage() {
  echo 'Usage: conformance-gateway.sh [--store]' >&2
  exit 2
}
(($# <= 1)) || usage

commit="$(cat "$ROOT/conformance/images.commit")"
if [[ ! "$commit" =~ ^[0-9a-f]{40}$ ]]; then
  echo "conformance-gateway.sh: conformance/images.commit holds '$commit', not a commit's 40 hex digits" >&2
  exit 1
fi
image="$(ci_image copy rust)"
script="$(git hash-object "$ROOT/scripts/conformance-gateway.sh")"
fingerprint="$(python3 "$ROOT/scripts/workspace-fingerprint.py" "$ROOT/rust" "$commit" "$image $script" target)"
store="$HOME/.cache/xynolog/conformance-gateway/$fingerprint"

case "${1:-}" in
  --store) printf 'path=%s\nfingerprint=%s\n' "$store" "$fingerprint"; exit ;;
  '') ;;
  *) usage ;;
esac

building='' log=''
trap 'rm -f "$building" "$log"' EXIT

if [[ ! -f "$store/xynolog-gateway" ]]; then
  echo "Building the gateway of images $commit on this checkout's Rust SDK…" >&2
  RUNTIME="$(detect_container_runtime)"
  image="$(ci_image pulled rust)"
  mkdir -p "$store"
  building="$(mktemp "$store/xynolog-gateway.XXXXXX")"
  log="$(mktemp "${TMPDIR:-/tmp}/xynolog-conformance-gateway.XXXXXX")"
  # images names each SDK crate by a released version. Here each is the
  # checkout's, by its path, and cargo writes in images' lock what that
  # changes there: those crates' versions, and a dependency they have gained.
  # A crate cargo still takes from crates.io is a released SDK's, so the build
  # fails on it. The build is unoptimized: the suites hold the gateway to what
  # it answers, not to how fast. The binary reaches the host on standard
  # output, so it is the checkout's user's, and the build's progress is kept,
  # and shown if it fails.
  if ! checkout_archive "$ROOT" rust |
    "$RUNTIME" run --rm --interactive --workdir /tmp --memory "$(sh "$ROOT/rust/scripts/container-memory.sh")" \
      --env RUSTUP_TOOLCHAIN="$(sh "$ROOT/rust/scripts/rust-toolchain.sh")" \
      --env CARGO_PROFILE_DEV_DEBUG=0 --env CARGO_INCREMENTAL=0 "$image" bash -euc '
        exec 3>&1 1>&2
        mkdir /tmp/sdk /tmp/images
        tar -C /tmp/sdk -xf -
        cd /tmp/images
        git init --quiet
        git fetch --quiet --depth 1 https://github.com/xynolog/images.git "$1"
        git checkout --quiet FETCH_HEAD
        git apply /tmp/sdk/rust/trial-gateway.patch
        cd packages/rust
        sed -i -E \
          -e "s|^xynolog = \"=.*\"\$|xynolog = { path = \"/tmp/sdk/rust/sdk\" }|" \
          -e "s|^xynolog-([a-z-]+) = \"=.*\"\$|xynolog-\\1 = { path = \"/tmp/sdk/rust/\\1\" }|" Cargo.toml
        cargo build --package xynolog-gateway
        released="$(grep -A 2 "^name = \"xynolog" Cargo.lock | grep "^source = " || true)"
        if [ -n "$released" ]; then
          printf "The gateway was built on a released SDK crate, not the checkout'\''s:\n%s\n" "$released"
          exit 1
        fi
        cat target/debug/xynolog-gateway >&3' bash "$commit" > "$building" 2> "$log"; then
    cat "$log" >&2
    exit 1
  fi
  chmod 0755 "$building"
  mv -f "$building" "$store/xynolog-gateway"
fi
printf '%s\n' "$store/xynolog-gateway"
