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
  python3 - "$root/codegen" "$revision" "$tag" "${GENERATOR_EXCLUDED[@]}" <<'PYTHON'
import hashlib
import os
import sys

workspace, revision, tag, *excluded = sys.argv[1:]
digest = hashlib.sha256(f'{revision}\0{tag}\0'.encode())
for directory, subdirectories, files in os.walk(workspace):
    for name in sorted(subdirectories + files):
        path = os.path.join(directory, name)
        if name in excluded:
            continue
        relative = os.path.relpath(path, workspace)
        if os.path.islink(path):
            digest.update(f'link\0{relative}\0{os.readlink(path)}\0'.encode())
        elif os.path.isfile(path):
            with open(path, 'rb') as source:
                digest.update(f'file\0{relative}\0{hashlib.sha256(source.read()).hexdigest()}\0'.encode())
    # In name order: the order a directory lists its entries in is its file
    # system's, and differs between two checkouts of one commit.
    subdirectories[:] = sorted(name for name in subdirectories
                               if name not in excluded and not os.path.islink(os.path.join(directory, name)))
print(digest.hexdigest())
PYTHON
}
