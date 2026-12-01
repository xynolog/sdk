#!/usr/bin/env bash
# The generator's dune workspace, codegen/, which vendors the pinned Protocol
# through its protocol symlink. The Protocol bundles (bundle-protocol.sh) and
# the generator's binary (make-target.sh codegen-binary) are each built from
# it on the OCaml toolchain's image, so each is named by the workspace's
# fingerprint: of the pinned Protocol's commit, the toolchain image's tag, and
# the workspace as a container is handed it. The caller sources
# require-protocol-pin.sh.

# What a container is handed of the workspace leaves these out.
GENERATOR_EXCLUDED=(_build .git)

# generator_fingerprint ROOT: the fingerprint of the generator's workspace in
# the checkout ROOT.
generator_fingerprint() {
  local root="$1" revision tag
  revision="$(require_protocol_pin "$root")"
  tag="$(bash "$root/build-tools/ocaml/toolchain-image.sh" --tag)"
  python3 "$root/scripts/generator-fingerprint.py" "$root/codegen" "$revision" "$tag" "${GENERATOR_EXCLUDED[@]}"
}
