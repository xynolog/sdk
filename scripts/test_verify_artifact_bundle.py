#!/usr/bin/env python3
"""verify-artifact-bundle.py refuses a bundle without Protocol's printed tree, and one whose tree is not the one its
manifest records: by count, or by digest. It checks the tree whatever languages it is asked to check. It refuses an
artifact that does not say whether release publishes it, and a loader of Protocol's printed tree in a published
artifact of a language whose loaders have left its packages.

    python3 scripts/test_verify_artifact_bundle.py
"""

import contextlib
import hashlib
import importlib.util
import io
import json
import subprocess
import sys
import tarfile
import tempfile
import unittest
import zipfile
from pathlib import Path
from types import ModuleType
from typing import override

VERIFIER = Path(__file__).resolve().parent / "verify-artifact-bundle.py"
SDK_COMMIT = "1" * 40
PROTOCOL_COMMIT = "2" * 40
TREE = "protocol/tree.tar"
VERSION = "1.2.3"
SDIST = f"haskell/xynolog-{VERSION}.tar.gz"
WHEEL = f"python/xynolog-{VERSION}-py3-none-any.whl"
NUPKG = f"csharp/Xynolog.{VERSION}.nupkg"
ASSEMBLY = "lib/net11.0/Xynolog.dll"
FILES = {
    "specs/src/a.json": b'{\n  "a": 1\n}\n',
    "specs/openapi.json": b'{\n  "openapi": "3.1.0"\n}\n',
    "conformance/sdk/wire/b.json": b'{\n  "b": 2\n}\n',
}


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def verifier() -> ModuleType:
    """The verifier as a module, so that a test can name the languages it holds."""
    spec = importlib.util.spec_from_file_location("verify_artifact_bundle", VERIFIER)
    assert spec is not None
    assert spec.loader is not None
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def zipped(members: dict[str, bytes]) -> bytes:
    """A zip that holds each member."""
    written = io.BytesIO()
    with zipfile.ZipFile(written, "w") as archive:
        for member, data in members.items():
            archive.writestr(member, data)
    return written.getvalue()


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
    """A bundle that carries the Haskell SDK and Protocol's printed tree, as create-artifact-bundle.py writes one."""

    def __init__(self, root: Path) -> None:
        self.root = root
        sdist = b"xynolog"
        (root / "haskell").mkdir()
        (root / SDIST).write_bytes(sdist)
        self.sdist = sha256(sdist)
        self.write_tree(archive(FILES))
        self.records_tree = True
        self.tree: dict[str, object] = {"path": TREE, "files": len(FILES), "sha256": sha256(archive(FILES))}
        self.schema = "xynolog-sdk-artifacts/v3"
        self.artifacts: list[dict[str, object]] = [
            {
                "ecosystem": "hackage-sdist",
                "package": "xynolog",
                "version": VERSION,
                "path": SDIST,
                "sha256": self.sdist,
                "published": True,
            }
        ]
        self.write_manifest()

    def add_zip(self, path: str, ecosystem: str, package: str, members: dict[str, bytes], *, published: bool) -> None:
        """A package file that is a zip of the given members, as the bundle's, which release publishes or not."""
        data = zipped(members)
        (self.root / path).parent.mkdir(exist_ok=True)
        (self.root / path).write_bytes(data)
        self.artifacts.append(
            {
                "ecosystem": ecosystem,
                "package": package,
                "version": VERSION,
                "path": path,
                "sha256": sha256(data),
                "published": published,
            }
        )
        self.write_manifest()

    def add_wheel(self, members: list[str], *, published: bool) -> None:
        """A Python wheel of the given members, each empty."""
        self.add_zip(WHEEL, "python", "xynolog", dict.fromkeys(members, b""), published=published)

    def add_nupkg(self, assembly: bytes) -> None:
        """The NuGet package of an assembly, which release publishes."""
        self.add_zip(NUPKG, "nuget", "Xynolog", {"Xynolog.nuspec": b"", ASSEMBLY: assembly}, published=True)

    def write_tree(self, data: bytes) -> None:
        (self.root / "protocol").mkdir(exist_ok=True)
        (self.root / TREE).write_bytes(data)

    def write_manifest(self) -> None:
        protocol: dict[str, object] = {"commit": PROTOCOL_COMMIT}
        if self.records_tree:
            protocol["tree"] = self.tree
        languages = sorted({str(artifact["path"]).split("/")[0] for artifact in self.artifacts})
        manifest = {
            "schema": self.schema,
            "sdk": {"commit": SDK_COMMIT},
            "protocol": protocol,
            "languages": languages,
            "artifacts": self.artifacts,
        }
        (self.root / "artifacts.json").write_text(json.dumps(manifest, indent=2, sort_keys=True) + "\n")

    def arguments(self, *languages: str) -> list[str]:
        selection = [argument for language in languages for argument in ("--language", language)]
        return [str(self.root), "--sdk-commit", SDK_COMMIT, "--protocol-commit", PROTOCOL_COMMIT, *selection]

    def verify(self, *languages: str) -> subprocess.CompletedProcess[str]:
        return subprocess.run(
            [sys.executable, str(VERIFIER), *self.arguments(*languages)],
            capture_output=True,
            text=True,
            check=False,
        )

    def verify_holding(self, held: set[str], *languages: str) -> str | None:
        """The verifier's refusal, holding the languages in `held` to carry no loader where published; None if it
        takes the bundle."""
        try:
            with contextlib.redirect_stdout(io.StringIO()):
                verifier().verify(self.arguments(*languages), frozenset(held))
        except SystemExit as refusal:
            return str(refusal.code)
        return None


class VerifyArtifactBundle(unittest.TestCase):
    @override
    def setUp(self) -> None:
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.bundle = Bundle(Path(directory.name))

    def refused(self, why: str) -> None:
        for languages in ((), ("haskell",)):
            with self.subTest(languages=languages):
                result = self.bundle.verify(*languages)
                assert result.returncode != 0, result.stdout
                assert why in result.stderr, result.stderr

    def test_takes_a_bundle_whose_tree_is_its_manifests(self) -> None:
        for languages in ((), ("haskell",)):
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

    def test_refuses_a_manifest_of_another_schema(self) -> None:
        self.bundle.schema = "xynolog-sdk-artifacts/v2"
        self.bundle.write_manifest()
        self.refused("Unsupported SDK artifact manifest schema")

    def test_refuses_an_artifact_that_does_not_say_whether_release_publishes_it(self) -> None:
        del self.bundle.artifacts[0]["published"]
        self.bundle.write_manifest()
        self.refused(f"{SDIST} does not say whether release publishes it")

    def test_refuses_a_loader_in_a_published_artifact_of_a_language_it_holds(self) -> None:
        self.bundle.add_wheel(["xynolog/__init__.py", "xynolog/protocol_data.py"], published=True)
        for languages in ((), ("python",)):
            with self.subTest(languages=languages):
                refusal = self.bundle.verify_holding({"python"}, *languages)
                assert refusal == f"{WHEEL} carries a loader (xynolog/protocol_data.py); no published artifact carries one", refusal

    def test_refuses_a_loader_among_the_types_of_a_published_assembly(self) -> None:
        self.bundle.add_nupkg(b"MZ\x00Session\x00ProtocolData\x00")
        refusal = self.bundle.verify_holding({"csharp"})
        assert refusal == f"{NUPKG} carries a loader (ProtocolData in {ASSEMBLY}); no published artifact carries one", refusal

    def test_takes_a_published_assembly_with_no_loader(self) -> None:
        self.bundle.add_nupkg(b"MZ\x00Session\x00ProtocolTables\x00")
        assert self.bundle.verify_holding({"csharp"}) is None

    def test_takes_a_loader_in_a_package_no_registry_takes(self) -> None:
        self.bundle.add_wheel(["xynolog_protocol_data/__init__.py", "xynolog_protocol_data/protocol_data.py"], published=False)
        assert self.bundle.verify_holding({"python"}) is None

    def test_takes_a_loader_in_a_language_it_does_not_hold_yet(self) -> None:
        self.bundle.add_wheel(["xynolog/__init__.py", "xynolog/protocol_data.py"], published=True)
        assert self.bundle.verify_holding(set()) is None

    def test_names_a_loader_in_each_language_s_spelling(self) -> None:
        module = verifier()
        loaders = [
            "xynolog/protocol_data.py",
            "package/dist/protocol-data.d.ts",
            "lib/Xynolog/Generated/ProtocolData/Tables.cs",
            "xynolog/protocoldata/ProtocolData.class",
            "github.com/xynolog/sdk/go@v1.2.3/protocoldata/loaders_gen.go",
            "Sources/Xynolog/Generated/ProtocolDataTables.swift",
        ]
        others = ["xynolog/protocol.py", "xynolog/data.py", "Sources/Xynolog/Generated/ServiceTables.swift"]
        assert [name for name in loaders + others if module.loader(name)] == loaders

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
