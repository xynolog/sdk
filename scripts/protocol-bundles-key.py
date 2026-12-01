#!/usr/bin/env python3
"""The key bundle-protocol.sh keeps the Protocol bundles under.

A fingerprint of all the reader is built and run from: the pinned Protocol's
commit, the toolchain image's tag, and the generator's workspace as its
container is handed it, every entry of it but those named excluded.

    protocol-bundles-key.py WORKSPACE REVISION TAG [EXCLUDED ...]
"""

import hashlib
import os
import sys


def key(workspace: str, revision: str, tag: str, excluded: list[str]) -> str:
    digest = hashlib.sha256(f"{revision}\0{tag}\0".encode())
    for directory, subdirectories, files in os.walk(workspace):
        for name in sorted(subdirectories + files):
            path = os.path.join(directory, name)
            if name in excluded:
                continue
            relative = os.path.relpath(path, workspace)
            if os.path.islink(path):
                digest.update(f"link\0{relative}\0{os.readlink(path)}\0".encode())
            elif os.path.isfile(path):
                with open(path, "rb") as source:
                    content = hashlib.sha256(source.read()).hexdigest()
                digest.update(f"file\0{relative}\0{content}\0".encode())
        # In name order: the order a directory lists its entries in is its file
        # system's, and differs between two checkouts of one commit.
        subdirectories[:] = sorted(
            name
            for name in subdirectories
            if name not in excluded and not os.path.islink(os.path.join(directory, name))
        )
    return digest.hexdigest()


def main() -> None:
    if len(sys.argv) < 4:
        raise SystemExit("Usage: protocol-bundles-key.py WORKSPACE REVISION TAG [EXCLUDED ...]")
    workspace, revision, tag, *excluded = sys.argv[1:]
    print(key(workspace, revision, tag, excluded))


if __name__ == "__main__":
    main()
