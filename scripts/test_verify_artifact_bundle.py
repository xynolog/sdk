#!/usr/bin/env python3
"""verify-artifact-bundle.py refuses a bundle without Protocol's printed tree, and one whose tree is not the one its
manifest records: by count, or by digest. It checks the tree whatever languages it is asked to check. It refuses an
artifact that does not say whether release publishes it, and a loader of Protocol's printed tree in a published
artifact.

    python3 scripts/test_verify_artifact_bundle.py
"""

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
GO_MODULE = "github.com/xynolog/sdk/go"
GO_LOADER_MODULE = f"{GO_MODULE}/protocoldata"
SWIFT_PACKAGE = "sdk-swift"
SWIFT_LOADER_PACKAGE = "protocol-data"
ASSEMBLY = "lib/net11.0/Xynolog.dll"
FILES = {
    "specs/src/a.json": b'{\n  "a": 1\n}\n',
    "specs/openapi.json": b'{\n  "openapi": "3.1.0"\n}\n',
    "conformance/sdk/wire/b.json": b'{\n  "b": 2\n}\n',
}


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def verifier() -> ModuleType:
    """The verifier as a module, so that a test can ask it of a name."""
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
        (self.root / path).parent.mkdir(parents=True, exist_ok=True)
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

    def add_go_module(self, module: str, files: list[str], *, published: bool) -> str:
        """The zip of a Go module of the given files, each empty, as the Go proxy names them; its path in the bundle."""
        path = f"go/go-proxy/{module}/@v/v{VERSION}.zip"
        members = {f"{module}@v{VERSION}/{file}": b"" for file in files}
        self.add_zip(path, "go-module-proxy", module, members, published=published)
        return path

    def add_swift_package(self, package: str, files: list[str], *, published: bool) -> str:
        """The zip of a Swift package of the given files, each empty, in the package's directory; its path in the bundle."""
        path = f"swift/{package}-{VERSION}.zip"
        self.add_zip(path, "swiftpm-package", package, {f"{package}/{file}": b"" for file in files}, published=published)
        return path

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


class VerifyArtifactBundle(unittest.TestCase):
    @override
    def setUp(self) -> None:
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.bundle = Bundle(Path(directory.name))

    def refused(self, why: str) -> None:
        self.refused_for("haskell", why)

    def refused_for(self, language: str, why: str) -> None:
        """Refused both whole and asked of the language alone."""
        for languages in ((), (language,)):
            with self.subTest(languages=languages):
                result = self.bundle.verify(*languages)
                assert result.returncode != 0, result.stdout
                assert why in result.stderr, result.stderr

    def taken_for(self, language: str) -> None:
        """Taken both whole and asked of the language alone."""
        for languages in ((), (language,)):
            with self.subTest(languages=languages):
                result = self.bundle.verify(*languages)
                assert result.returncode == 0, result.stderr

    def test_takes_a_bundle_whose_tree_is_its_manifests(self) -> None:
        self.taken_for("haskell")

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

    def test_refuses_a_loader_in_a_published_artifact(self) -> None:
        self.bundle.add_wheel(["xynolog/__init__.py", "xynolog/protocol_data.py"], published=True)
        self.refused_for("python", f"{WHEEL} carries a loader (xynolog/protocol_data.py); no published artifact carries one")

    def test_refuses_a_loader_in_the_published_go_module(self) -> None:
        path = self.bundle.add_go_module(GO_MODULE, ["client.go", "protocoldata/loaders_gen.go"], published=True)
        member = f"{GO_MODULE}@v{VERSION}/protocoldata/loaders_gen.go"
        self.refused_for("go", f"{path} carries a loader ({member}); no published artifact carries one")

    def test_refuses_a_loader_among_the_types_of_a_published_assembly(self) -> None:
        self.bundle.add_nupkg(b"MZ\x00Session\x00ProtocolData\x00")
        self.refused_for("csharp", f"{NUPKG} carries a loader (ProtocolData in {ASSEMBLY}); no published artifact carries one")

    def test_takes_a_published_assembly_with_no_loader(self) -> None:
        self.bundle.add_nupkg(b"MZ\x00Session\x00ProtocolTables\x00")
        self.taken_for("csharp")

    def test_takes_a_loader_in_a_package_no_registry_takes(self) -> None:
        self.bundle.add_wheel(["xynolog_protocol_data/__init__.py", "xynolog_protocol_data/protocol_data.py"], published=False)
        self.taken_for("python")

    def test_takes_the_go_module_of_loaders_beside_the_published_one(self) -> None:
        self.bundle.add_go_module(GO_MODULE, ["client.go"], published=True)
        self.bundle.add_go_module(GO_LOADER_MODULE, ["loaders_gen.go"], published=False)
        self.taken_for("go")

    def test_refuses_a_loader_in_the_published_swift_package(self) -> None:
        loader = "Sources/XynologProtocolData/Generated/ProtocolData.swift"
        path = self.bundle.add_swift_package(SWIFT_PACKAGE, ["Sources/Xynolog/Client.swift", loader], published=True)
        self.refused_for("swift", f"{path} carries a loader ({SWIFT_PACKAGE}/{loader}); no published artifact carries one")

    def test_takes_the_swift_package_of_loaders_beside_the_published_one(self) -> None:
        self.bundle.add_swift_package(SWIFT_PACKAGE, ["Sources/Xynolog/Client.swift"], published=True)
        self.bundle.add_swift_package(SWIFT_LOADER_PACKAGE, ["Sources/XynologProtocolData/PrintedTree.swift"], published=False)
        self.taken_for("swift")

    def test_refuses_the_swift_package_of_loaders_as_one_release_publishes(self) -> None:
        path = self.bundle.add_swift_package(SWIFT_LOADER_PACKAGE, ["Sources/XynologProtocolData/PrintedTree.swift"], published=True)
        self.refused_for("swift", f"{path} carries a loader (")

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
