#!/usr/bin/env python3
"""Verify an SDK artifact bundle's manifest identities and file digests, and Protocol's printed tree it carries."""

import argparse
import hashlib
import json
import sys
import tarfile
from pathlib import Path, PurePosixPath
from typing import TypedDict


class Tree(TypedDict):
    """Protocol's printed tree, as a bundle's manifest records it under protocol."""

    path: str
    files: int
    sha256: str


def sha256(path: Path) -> str:
    value = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            value.update(block)
    return value.hexdigest()


def tree_files(tree: Path) -> int:
    """The files Protocol's printed tree holds: the archive's members, each a file by its path from Protocol's root."""
    with tarfile.open(tree, "r:") as archive:
        members = archive.getmembers()
    for member in members:
        path = PurePosixPath(member.name)
        if path.is_absolute() or ".." in path.parts:
            sys.exit(f"Protocol's printed tree holds {member.name}, outside Protocol's root")
        if not member.isfile():
            sys.exit(f"Protocol's printed tree holds {member.name}, which is not a file")
    return len(members)


def verify_tree(bundle: Path, tree: Tree) -> None:
    """The tree the bundle carries is the one its manifest records, by file count and digest."""
    relative = Path(tree["path"])
    if relative.is_absolute() or ".." in relative.parts:
        sys.exit(f"invalid printed Protocol tree path in manifest: {relative}")
    path = bundle / relative
    if not path.is_file():
        sys.exit(f"Protocol's printed tree is missing: {path}")
    if sha256(path) != tree["sha256"]:
        sys.exit(f"Protocol's printed tree is not the one its manifest records: {path}")
    files = tree_files(path)
    if files != tree["files"]:
        sys.exit(f"Protocol's printed tree holds {files} files, and its manifest counts {tree['files']}")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("bundle", type=Path)
    parser.add_argument("--sdk-commit", required=True)
    parser.add_argument("--protocol-commit", required=True)
    parser.add_argument("--language", action="append", default=[])
    args = parser.parse_args()
    bundle = args.bundle.resolve()
    manifest_path = bundle / "artifacts.json"
    if not manifest_path.is_file():
        sys.exit(f"SDK artifact manifest not found: {manifest_path}")
    manifest = json.loads(manifest_path.read_text())
    if manifest.get("schema") != "xynolog-sdk-artifacts/v2":
        sys.exit("Unsupported SDK artifact manifest schema")
    if manifest["sdk"]["commit"] != args.sdk_commit:
        sys.exit(f"SDK commit mismatch: expected {args.sdk_commit}, got {manifest['sdk']['commit']}")
    if manifest["protocol"]["commit"] != args.protocol_commit:
        sys.exit(f"Protocol commit mismatch: expected {args.protocol_commit}, got {manifest['protocol']['commit']}")
    # Every bundle carries Protocol's printed tree, whatever languages it carries.
    tree: Tree | None = manifest["protocol"].get("tree")
    if tree is None:
        sys.exit("SDK artifact bundle records no printed Protocol tree")
    verify_tree(bundle, tree)
    selected = set(args.language)
    carried = {Path(artifact["path"]).parts[0] for artifact in manifest["artifacts"] if artifact["ecosystem"] != "bundle-tool"}
    absent = sorted(selected - carried)
    if absent:
        sys.exit(f"SDK artifact bundle carries no artifacts for: {', '.join(absent)}")
    for artifact in manifest["artifacts"]:
        relative = Path(artifact["path"])
        if relative.is_absolute() or ".." in relative.parts:
            sys.exit(f"invalid artifact path in manifest: {relative}")
        if selected and artifact["ecosystem"] != "bundle-tool" and Path(artifact["path"]).parts[0] not in selected:
            continue
        path = bundle / relative
        if not path.is_file():
            sys.exit(f"SDK artifact is missing: {path}")
        actual = sha256(path)
        if actual != artifact["sha256"]:
            sys.exit(f"SDK artifact checksum mismatch: {path}")
    print(f"Verified SDK artifact bundle {manifest['sdk']['commit']} / {manifest['protocol']['commit']}")


if __name__ == "__main__":
    main()
