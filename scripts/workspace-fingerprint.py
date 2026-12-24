#!/usr/bin/env python3
"""The fingerprint of a workspace a container builds a binary from: the
generator's (generator-workspace.sh) and the Rust SDK's, which the
conformance run's gateway is built on (conformance-gateway.sh).

Of all the binary is built from: the commit of the other repository it reads,
the toolchain that builds it, and the workspace as a container is handed it,
every entry of it but those named excluded.

    workspace-fingerprint.py WORKSPACE REVISION TOOLCHAIN [EXCLUDED ...]
"""

import hashlib
import os
import sys


def key(workspace: str, revision: str, toolchain: str, excluded: list[str]) -> str:
    digest = hashlib.sha256(f"{revision}\0{toolchain}\0".encode())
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
            name for name in subdirectories if name not in excluded and not os.path.islink(os.path.join(directory, name))
        )
    return digest.hexdigest()


def main() -> None:
    if len(sys.argv) < 4:
        raise SystemExit("Usage: workspace-fingerprint.py WORKSPACE REVISION TOOLCHAIN [EXCLUDED ...]")
    workspace, revision, toolchain, *excluded = sys.argv[1:]
    print(key(workspace, revision, toolchain, excluded))


if __name__ == "__main__":
    main()
