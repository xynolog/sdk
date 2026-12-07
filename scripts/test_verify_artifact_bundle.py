#!/usr/bin/env python3
"""verify-artifact-bundle.py refuses a bundle without Protocol's printed tree, and one whose tree is not the one its
manifest records: by count, or by digest. It checks the tree whatever languages it is asked to check.

    python3 scripts/test_verify_artifact_bundle.py
"""

import hashlib
import io
import json
import subprocess
import sys
import tarfile
import tempfile
import unittest
from pathlib import Path
from typing import override

VERIFIER = Path(__file__).resolve().parent / "verify-artifact-bundle.py"
SDK_COMMIT = "1" * 40
PROTOCOL_COMMIT = "2" * 40
TREE = "protocol/tree.tar"
FILES = {
    "specs/src/a.json": b'{\n  "a": 1\n}\n',
    "specs/openapi.json": b'{\n  "openapi": "3.1.0"\n}\n',
    "conformance/sdk/wire/b.json": b'{\n  "b": 2\n}\n',
}


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def archive(files: dict[str, bytes], extra: list[tarfile.TarInfo] | None = None) -> bytes:
    """A tree as the printer's archive holds it: each file a member, by its path from Protocol's root."""
    written = io.BytesIO()
    with tarfile.open(fileobj=written, mode="w", format=tarfile.USTAR_FORMAT) as tree:
        for path, data in sorted(files.items()):
            member = tarfile.TarInfo(path)
            member.size = len(data)
            tree.addfile(member, io.BytesIO(data))
        for member in extra or []:
            tree.addfile(member)
    return written.getvalue()


class Bundle:
    """A bundle that carries the generator and Protocol's printed tree, as create-artifact-bundle.py writes one."""

    def __init__(self, root: Path) -> None:
        self.root = root
        generator = b"xynolog-codegen"
        (root / "codegen").mkdir()
        (root / "codegen/xynolog-codegen").write_bytes(generator)
        self.generator = sha256(generator)
        self.write_tree(archive(FILES))
        self.records_tree = True
        self.tree: dict[str, object] = {"path": TREE, "files": len(FILES), "sha256": sha256(archive(FILES))}
        self.write_manifest()

    def write_tree(self, data: bytes) -> None:
        (self.root / "protocol").mkdir(exist_ok=True)
        (self.root / TREE).write_bytes(data)

    def write_manifest(self) -> None:
        protocol: dict[str, object] = {"commit": PROTOCOL_COMMIT}
        if self.records_tree:
            protocol["tree"] = self.tree
        manifest = {
            "schema": "xynolog-sdk-artifacts/v2",
            "sdk": {"commit": SDK_COMMIT},
            "protocol": protocol,
            "languages": ["codegen"],
            "artifacts": [
                {
                    "ecosystem": "codegen-binary",
                    "package": "xynolog-codegen",
                    "version": SDK_COMMIT,
                    "path": "codegen/xynolog-codegen",
                    "sha256": self.generator,
                }
            ],
        }
        (self.root / "artifacts.json").write_text(json.dumps(manifest, indent=2, sort_keys=True) + "\n")

    def verify(self, *languages: str) -> subprocess.CompletedProcess[str]:
        selection = [argument for language in languages for argument in ("--language", language)]
        return subprocess.run(
            [
                sys.executable,
                str(VERIFIER),
                str(self.root),
                "--sdk-commit",
                SDK_COMMIT,
                "--protocol-commit",
                PROTOCOL_COMMIT,
                *selection,
            ],
            capture_output=True,
            text=True,
            check=False,
        )


class VerifyArtifactBundle(unittest.TestCase):
    @override
    def setUp(self) -> None:
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.bundle = Bundle(Path(directory.name))

    def refused(self, why: str) -> None:
        for languages in ((), ("codegen",)):
            with self.subTest(languages=languages):
                result = self.bundle.verify(*languages)
                assert result.returncode != 0, result.stdout
                assert why in result.stderr, result.stderr

    def test_takes_a_bundle_whose_tree_is_its_manifests(self) -> None:
        for languages in ((), ("codegen",)):
            with self.subTest(languages=languages):
                result = self.bundle.verify(*languages)
                assert result.returncode == 0, result.stderr

    def test_refuses_a_bundle_that_records_no_tree(self) -> None:
        self.bundle.records_tree = False
        (self.bundle.root / TREE).unlink()
        self.bundle.write_manifest()
        self.refused("records no printed Protocol tree")

    def test_refuses_a_bundle_without_the_tree_it_records(self) -> None:
        (self.bundle.root / TREE).unlink()
        self.refused("Protocol's printed tree is missing")

    def test_refuses_a_tree_whose_digest_is_not_its_manifests(self) -> None:
        changed = dict(FILES, **{"specs/src/a.json": b'{\n  "a": 2\n}\n'})
        self.bundle.write_tree(archive(changed))
        self.refused("Protocol's printed tree is not the one its manifest records")

    def test_refuses_a_tree_with_a_file_fewer_than_its_manifest_counts(self) -> None:
        fewer = archive({path: data for path, data in FILES.items() if path != "specs/openapi.json"})
        self.bundle.write_tree(fewer)
        self.bundle.tree["sha256"] = sha256(fewer)
        self.bundle.write_manifest()
        self.refused("Protocol's printed tree holds 2 files, and its manifest counts 3")

    def test_refuses_a_tree_with_a_file_more_than_its_manifest_counts(self) -> None:
        more = archive(dict(FILES, **{"specs/src/extra.json": b"{}\n"}))
        self.bundle.write_tree(more)
        self.bundle.tree["sha256"] = sha256(more)
        self.bundle.write_manifest()
        self.refused("Protocol's printed tree holds 4 files, and its manifest counts 3")

    def test_refuses_a_manifest_whose_count_is_not_its_trees(self) -> None:
        self.bundle.tree["files"] = len(FILES) + 1
        self.bundle.write_manifest()
        self.refused("Protocol's printed tree holds 3 files, and its manifest counts 4")

    def test_refuses_a_tree_member_outside_protocols_root(self) -> None:
        escape = tarfile.TarInfo("../outside.json")
        tree = archive(FILES, [escape])
        self.bundle.write_tree(tree)
        self.bundle.tree["sha256"] = sha256(tree)
        self.bundle.write_manifest()
        self.refused("Protocol's printed tree holds ../outside.json")

    def test_refuses_a_tree_member_that_is_not_a_file(self) -> None:
        directory = tarfile.TarInfo("specs/src")
        directory.type = tarfile.DIRTYPE
        tree = archive(FILES, [directory])
        self.bundle.write_tree(tree)
        self.bundle.tree["sha256"] = sha256(tree)
        self.bundle.write_manifest()
        self.refused("Protocol's printed tree holds specs/src, which is not a file")


if __name__ == "__main__":
    unittest.main()
