#!/usr/bin/env python3
"""Stage current native SDK packages with source and Protocol provenance, and Protocol's printed tree."""

import hashlib
import importlib.util
import json
import os
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile
import zipfile
from pathlib import Path
from typing import NamedTuple

import sdk_version

ROOT = Path(__file__).resolve().parents[1]
STATE = Path(subprocess.check_output(["bash", str(ROOT / "scripts/local-packages.sh")], text=True).strip())
BUNDLES = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache")) / "xynolog-sdk" / "bundles"
SDK_COMMIT = subprocess.check_output(["git", "-C", str(ROOT), "rev-parse", "HEAD"], text=True).strip()
PROTOCOL_COMMIT = subprocess.check_output(["git", "-C", str(ROOT / "protocol"), "rev-parse", "HEAD"], text=True).strip()


def artifact_image(language: str) -> str:
    """The image the language's artifact was built in."""
    return subprocess.check_output(["bash", str(ROOT / "scripts/artifact-image.sh"), language], text=True).strip()


def digest(path: Path) -> str:
    value = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            value.update(block)
    return value.hexdigest()


def protocol_tree() -> Path:
    """Protocol's tree as the printer writes it, the archive scripts/print-protocol.sh keeps in its store."""
    store = Path(subprocess.check_output(["bash", str(ROOT / "scripts/print-protocol.sh"), "--store"], text=True).strip())
    tree = store / "tree.tar"
    if not tree.is_file():
        raise SystemExit(f"Protocol's printed tree is missing: {tree} (scripts/print-protocol.sh prints it)")
    return tree


def tree_files(tree: Path) -> int:
    """The files the tree holds, as the bundle's verifier counts them."""
    spec = importlib.util.spec_from_file_location("verify_artifact_bundle", ROOT / "scripts/verify-artifact-bundle.py")
    if spec is None or spec.loader is None:
        raise SystemExit("scripts/verify-artifact-bundle.py cannot be loaded")
    verifier = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(verifier)
    files: int = verifier.tree_files(tree)
    return files


def working_tree_digest() -> str:
    value = hashlib.sha256()
    diff = subprocess.check_output(["git", "-C", str(ROOT), "diff", "--binary", "HEAD", "--", "."])
    value.update(diff)
    untracked = subprocess.check_output(["git", "-C", str(ROOT), "ls-files", "--others", "--exclude-standard", "-z"]).split(b"\0")
    for raw_path in sorted(path for path in untracked if path and not path.startswith(b"protocol/")):
        path = Path(os.fsdecode(raw_path))
        value.update(raw_path)
        value.update((ROOT / path).read_bytes())
    return value.hexdigest()


class Built(NamedTuple):
    """A package file a language's build staged, its coordinate, and whether release publishes it to a registry."""

    source: Path
    ecosystem: str
    package: str
    published: bool


def files(language: str) -> list[Built]:
    """Return the built files of a language's packages, each with its coordinate."""
    version = sdk_version.version(language)
    if language == "typescript":
        return [
            Built(STATE / "npm/packages" / f"{name.removeprefix('@').replace('/', '-')}-{version}.tgz", "npm", name, package["publish"])
            for name, package in sdk_version.config()["packages"].items()
        ]
    if language == "python":
        packages = STATE / "python/packages"
        return [
            Built(path, "python", name, published)
            for name, (_, published) in sdk_version.python_packages().items()
            for path in sorted(packages.glob(f"{name.replace('-', '_')}-{version}*"))
        ]
    if language == "rust":
        published = sdk_version.crates("published")
        return [
            Built(STATE / "rust/packages" / f"{name}-{version}.crate", "cargo", name, name in published)
            for name in sdk_version.crates("bundled")
        ]
    if language == "go":
        return [
            Built(
                STATE / "go-proxy" / module / "@v" / ("list" if suffix == "list" else f"v{version}.{suffix}"),
                "go-module-proxy",
                module,
                published,
            )
            for module, published in (("github.com/xynolog/sdk/go", True), ("github.com/xynolog/sdk/go/protocoldata", False))
            for suffix in ("zip", "mod", "info", "list")
        ]
    if language == "csharp":
        return [Built(STATE / "nuget" / f"Xynolog.{version}.{suffix}", "nuget", "Xynolog", True) for suffix in ("nupkg", "snupkg")]
    if language == "haskell":
        return [Built(STATE / "haskell" / f"xynolog-{version}.tar.gz", "hackage-sdist", "xynolog", True)]
    if language == "kotlin":
        # What Maven Central takes of a release, before the publisher signs it
        # and sums it: Gradle's own sums are of the files as they were before
        # they were normalized.
        root = STATE / f"kotlin-maven/org/xynolog/xynolog/{version}"
        names = [f"xynolog-{version}{suffix}" for suffix in (".pom", ".module", ".jar", "-sources.jar", "-javadoc.jar")]
        return [Built(root / name, "maven", "org.xynolog:xynolog", True) for name in names]
    if language == "ocaml":
        source = STATE / "opam-repo/repo" / f"archives/xynolog.{version}.tar.gz"
        return [Built(source, "opam-source", "xynolog", True)]
    if language == "swift":
        return [
            Built(STATE / "swift" / f"{package}-{version}.zip", "swiftpm-package", package, published)
            for package, published in (("sdk-swift", True), ("protocol-data", False))
        ]
    raise ValueError(f"unknown SDK language {language}")


def package_version(language: str, path: Path) -> str:
    if language == "typescript":
        with tarfile.open(path, "r:gz") as archive:
            member = next(m for m in archive.getmembers() if m.name.endswith("package/package.json"))
            stream = archive.extractfile(member)
            if stream is None:
                raise ValueError(f"{member.name} in {path} is not a file")
            version: str = json.load(stream)["version"]
            return version
    if language == "python" and path.suffix == ".whl":
        with zipfile.ZipFile(path) as archive:
            metadata = next(n for n in archive.namelist() if n.endswith(".dist-info/METADATA"))
            text = archive.read(metadata).decode()
    elif language == "python":
        with tarfile.open(path, "r:gz") as archive:
            info = next(m for m in archive.getmembers() if m.name.endswith("/PKG-INFO"))
            stream = archive.extractfile(info)
            if stream is None:
                raise ValueError(f"{info.name} in {path} is not a file")
            text = stream.read().decode()
    else:
        return sdk_version.version(language)
    match = re.search(r"(?m)^Version: (.+)$", text)
    if not match:
        raise ValueError(f"package version missing from {path}")
    return match.group(1)


def main() -> None:
    arguments = sys.argv[1:]
    show_path = bool(arguments and arguments[0] == "--path")
    if show_path:
        arguments = arguments[1:]
    languages = list(sdk_version.LANGUAGES) if arguments == ["all"] else arguments
    if not languages:
        raise SystemExit("select at least one SDK language")
    languages = sorted(languages)
    tree_digest = working_tree_digest()
    selection = "-".join(languages)
    default_output = BUNDLES / f"v3-{SDK_COMMIT}-{PROTOCOL_COMMIT}-{tree_digest[:16]}-{selection}"
    configured_output = os.environ.get("SDK_ARTIFACTS")
    output = Path(configured_output or default_output).expanduser().resolve()
    if show_path:
        print(output)
        return

    with tempfile.TemporaryDirectory(prefix="xynolog-sdk-bundle.") as scratch:
        write_bundle(languages, tree_digest, output, Path(scratch))


def write_bundle(languages: list[str], tree_digest: str, output: Path, staged: Path) -> None:
    """Bundle copies of the selected packages, normalized in `staged`.

    The build containers own the cache they write the packages to; the copies are this host's to rewrite.
    """
    selected: list[tuple[str, Built, Path, Path]] = []
    for language in languages:
        for built in files(language):
            if not built.source.is_file():
                raise SystemExit(f"required {language} SDK artifact is missing: {built.source}")
            relative = Path(language) / (built.source.relative_to(STATE) if language == "go" else built.source.name)
            copy = staged / relative
            copy.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(built.source, copy)
            selected.append((language, built, copy, relative))
    subprocess.run(
        [sys.executable, str(ROOT / "scripts/normalize-local-artifacts.py"), *(str(copy) for _, _, copy, _ in selected)],
        check=True,
    )

    artifacts: list[dict[str, str | bool]] = []
    copied: list[tuple[Path, Path]] = []
    for language, built, copy, relative in selected:
        artifacts.append(
            {
                "ecosystem": built.ecosystem,
                "package": built.package,
                "version": package_version(language, copy),
                "path": relative.as_posix(),
                "sha256": digest(copy),
                "published": built.published,
            }
        )
        copied.append((copy, relative))

    release = sdk_version.config()
    verifier_source = ROOT / "scripts/verify-artifact-bundle.py"
    verifier_path = Path("tools/verify-artifact-bundle.py")
    artifacts.append(
        {
            "ecosystem": "bundle-tool",
            "package": "xynolog-sdk-artifact-verifier",
            "version": "1",
            "path": verifier_path.as_posix(),
            "sha256": digest(verifier_source),
            "published": False,
        }
    )
    copied.append((verifier_source, verifier_path))
    tree_source = protocol_tree()
    tree_path = Path("protocol/tree.tar")
    copied.append((tree_source, tree_path))
    manifest: dict[str, object] = {
        "schema": "xynolog-sdk-artifacts/v3",
        "sdk": {
            "commit": SDK_COMMIT,
            "release": release["release"],
            "development": not sdk_version.is_release(release),
            "workingTreeSha256": tree_digest,
        },
        "protocol": {
            "commit": PROTOCOL_COMMIT,
            "tree": {"path": tree_path.as_posix(), "files": tree_files(tree_source), "sha256": digest(tree_source)},
        },
        "languages": languages,
        "toolchains": {language: artifact_image(language) for language in languages},
        "artifacts": artifacts,
    }
    encoded = (json.dumps(manifest, indent=2, sort_keys=True) + "\n").encode()

    existing = output / "artifacts.json"
    if existing.exists():
        if existing.read_bytes() != encoded:
            raise SystemExit(f"immutable artifact bundle already exists with different inputs: {output}")
        for source, relative in copied:
            target = output / relative
            if not target.is_file() or digest(target) != digest(source):
                raise SystemExit(f"artifact bundle checksum mismatch: {target}")
        print(f"Verified existing SDK artifact bundle: {output}")
        return

    if output.exists() and any(output.iterdir()):
        raise SystemExit(f"artifact destination is not empty: {output}")
    output.mkdir(parents=True, exist_ok=True)
    for source, relative in copied:
        target = output / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, target)
    (output / "artifacts.json").write_bytes(encoded)
    print(f"Created SDK artifact bundle: {output}")


if __name__ == "__main__":
    main()
