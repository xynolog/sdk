#!/usr/bin/env bash
# Install one language's packages from an SDK artifact bundle as a consumer
# installs them from the registry, in a clean container on each runtime the
# packages admit at their edges, and build a program against them.
#
#   scripts/clean-room.sh <language> <bundle dir>
#
# Only the packages the bundle's manifest says are published are there: one
# that takes a package the bundle alone carries fails here, as it would for
# its consumers.
# Nothing of the checkout's build is reused: no cache, no lockfile, no
# toolchain of the repository's own. Each package resolves its dependencies
# from their registry, newest first, as a consumer's fresh install does. The
# runtimes are read from what the packages declare (clean-room-runtimes.sh),
# never written here a second time.
# The consumer programs are scripts/clean-room/<language>.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
source "$ROOT/build-tools/container-runtime.sh"
source "$ROOT/scripts/ci-image.sh"
(($# == 2)) || { echo 'Usage: clean-room.sh <language> <bundle dir>' >&2; exit 2; }
LANGUAGE=$1
PUBLISHED="$(mktemp -d)"
trap 'rm -rf "$PUBLISHED"' EXIT
CONSUMER="$ROOT/scripts/clean-room/$LANGUAGE"
RUNTIME="$(detect_container_runtime)"

# Lay the language's published artifacts at their paths in the bundle, and
# print the version every one of its artifacts carries; they agree, or the
# bundle is refused.
VERSION="$(python3 - "$2" "$LANGUAGE" "$PUBLISHED" <<'PY'
import json, shutil, sys
from pathlib import Path
bundle, language, published = Path(sys.argv[1]), sys.argv[2], Path(sys.argv[3])
data = json.loads((bundle / "artifacts.json").read_text())
if language not in data["languages"]:
    sys.exit(f"clean-room.sh: the bundle holds no {language} artifacts")
artifacts = [a for a in data["artifacts"] if a["path"].startswith(f"{language}/")]
versions = {a["version"] for a in artifacts}
if len(versions) != 1:
    sys.exit(f"clean-room.sh: the {language} artifacts carry versions {sorted(versions)}, not one")
for artifact in artifacts:
    if artifact["published"]:
        laid = published / artifact["path"]
        laid.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(bundle / artifact["path"], laid)
print(versions.pop())
PY
)"

# Run `script` in a fresh container of `image`, given `memory`.
in_clean_room() {
  local memory=$1 image=$2 script=$3
  shift 3
  echo "== $LANGUAGE $VERSION on $image"
  "$RUNTIME" run --rm --memory "$memory" \
    --volume "$PUBLISHED/$LANGUAGE:/bundle:ro" --volume "$CONSUMER:/consumer:ro" \
    --env "VERSION=$VERSION" "$@" --workdir /tmp "$image" bash -euc "$script"
}

case "$LANGUAGE" in
  typescript)
    image="$(ci_image pulled clean-room-typescript)"
    in_clean_room 4g "$image" '
      mkdir app && cd app && cp /consumer/package.json /consumer/consume.mjs .
      npm install --no-audit --no-fund /bundle/*.tgz
      node consume.mjs'
    ;;
  python)
    image="$(ci_image pulled clean-room-python)"
    in_clean_room 4g "$image" '
      python -m venv /tmp/venv
      /tmp/venv/bin/pip install --quiet --find-links /bundle "xynolog==$VERSION"
      /tmp/venv/bin/python /consumer/consume.py'
    ;;
  rust)
    # Each crate as crates.io serves it, checked with every feature on the
    # lowest Rust the crates declare, its dependencies resolved afresh by the
    # MSRV-aware resolver, and a program built on them; the crates name each
    # other, and the program names them, through the patch.
    image="$(ci_image pulled clean-room-rust)"
    in_clean_room 4g "$image" '
      mkdir crates && for crate in /bundle/*.crate; do tar -xzf "$crate" -C crates; done
      mkdir -p app/src && cp /consumer/main.rs app/src/
      {
        echo "[package]"; echo "name = \"consumer\""; echo "version = \"0.0.0\""; echo "edition = \"2024\""
        echo "[dependencies]"
        for crate in xynolog xynolog-http-transport; do echo "$crate = \"=$VERSION\""; done
      } > app/Cargo.toml
      {
        echo "[workspace]"; echo "resolver = \"3\""
        printf "members = [\"app\", "; for dir in crates/*; do printf "\"%s\", " "$dir"; done; echo "]"
        echo "[patch.crates-io]"
        for dir in crates/*; do name="${dir#crates/}"; echo "${name%-$VERSION} = { path = \"$dir\" }"; done
      } > Cargo.toml
      cargo check --workspace --all-features --lib
      cargo build --package consumer'
    ;;
  go)
    # The module on the lowest Go its go line admits, from the bundle's module
    # proxy, every package of it built, and a program built on it. The
    # packages are listed in the module itself: github.com/xynolog/sdk/go/...
    # would name those of the modules nested in it, too.
    # Tidying the program also resolves what the SDK's tests import: the
    # module protocoldata, from the public proxy, at the commit the SDK's
    # go.mod names. When it fails, those tests import a package that commit
    # lacks, or that commit imports a package the SDK no longer has, and
    # go/go.mod has to name a later commit.
    image="$(ci_image pulled clean-room-go)"
    in_clean_room 4g "$image" '
      export GOTOOLCHAIN=local GOFLAGS=-mod=mod GOPROXY=file:///bundle/go-proxy,https://proxy.golang.org GONOSUMDB=github.com/xynolog/sdk/go
      mkdir app && cd app && go mod init consumer && cp /consumer/main.go .
      go get "github.com/xynolog/sdk/go@v$VERSION"
      go build ./...
      go vet ./...
      sdk="$(go list -m -f "{{.Dir}}" github.com/xynolog/sdk/go)"
      packages="$(cd "$sdk" && GOFLAGS=-mod=readonly go list -find ./...)"
      go build $packages
      go mod tidy
      go build ./...'
    ;;
  csharp)
    # A console application of each framework the package targets, on the
    # .NET SDK of that framework: the newest one's is the repository's own.
    package="$PUBLISHED/csharp/Xynolog.$VERSION.nupkg"
    frameworks="$(python3 -c 'import sys, zipfile; print("\n".join(sorted({n.split("/")[1] for n in zipfile.ZipFile(sys.argv[1]).namelist() if n.startswith("lib/")})))' "$package")"
    versions="$(bash "$ROOT/scripts/clean-room-runtimes.sh" csharp)"
    images="$(ci_image pulled clean-room-csharp)"
    [[ "$(sed 's/^net//' <<< "$frameworks")" == "$(sed -E 's/^([0-9]+\.[0-9]+).*$/\1/' <<< "$versions")" ]] ||
      { echo "clean-room.sh: the package's frameworks, $frameworks, are not those of the .NET SDKs it is tried on, $versions" >&2; exit 1; }
    while read -r framework image <&3; do
      in_clean_room 4g "$image" '
        export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
        dotnet new console --framework "$FRAMEWORK" --output app >/dev/null && cd app
        cp /consumer/nuget.config /consumer/Program.cs .
        dotnet add package Xynolog --version "$VERSION"
        dotnet build -warnaserror' --env "FRAMEWORK=$framework"
    done 3< <(paste -d ' ' <(printf '%s\n' "$frameworks") <(printf '%s\n' "$images"))
    ;;
  kotlin)
    # A Java program that names the types the public API takes and returns
    # (JsonObject, StateFlow) compiles against the publication alone, read by
    # Gradle (its module metadata) and by Maven (the POM).
    java="$(sh "$ROOT/kotlin/scripts/jdk-version.sh")"
    gradle_image="$(ci_image pulled jdk)"
    maven_image="$(ci_image pulled clean-room-maven)"
    repository='mkdir -p "/tmp/repo/org/xynolog/xynolog/$VERSION" && cp /bundle/* "/tmp/repo/org/xynolog/xynolog/$VERSION/"'
    in_clean_room 4g "$gradle_image" "$repository"'
      mkdir app && cd app && cp -R /consumer/gradle/. . && cp /kotlin/gradlew . && mkdir gradle && cp -R /kotlin/gradle/wrapper gradle/ && mkdir -p src/main/java && cp /consumer/Consumer.java src/main/java/
      ./gradlew --no-daemon --quiet -PxynologVersion="$VERSION" -PjavaRelease="$JAVA" compileJava' \
      --env "JAVA=$java" --volume "$ROOT/kotlin/sdk:/kotlin:ro"
    in_clean_room 4g "$maven_image" "$repository"'
      mkdir app && cd app && cp /consumer/maven/pom.xml . && mkdir -p src/main/java && cp /consumer/Consumer.java src/main/java/
      mvn --batch-mode --quiet -Dxynolog.version="$VERSION" -Djava.release="$JAVA" compile' --env "JAVA=$java"
    ;;
  haskell)
    # The source distribution as Hackage builds it: on the newest GHC
    # tested-with names, from a fresh index, with its documentation. cabal
    # haddock builds every dependency with its documentation, as a unit apart
    # from one built without, so the build builds them with it too, and each
    # is built once.
    image="$(ci_image pulled clean-room-haskell)"
    in_clean_room 4g "$image" '
      bash /scripts/cabal-download.sh update
      mkdir app && cd app && cp /consumer/consumer.cabal /consumer/Main.hs .
      printf "packages: . /bundle/xynolog-%s.tar.gz\n" "$VERSION" > cabal.project
      bash /scripts/cabal-download.sh build --enable-documentation --only-download exe:consumer
      cabal build --enable-documentation --jobs exe:consumer
      cabal haddock --jobs xynolog' --volume "$ROOT/haskell/scripts:/scripts:ro"
    ;;
  ocaml)
    # The source archive as opam-repository's CI installs it: a repository of
    # this one package, whose opam file is the archive's own, on the lowest
    # compiler that opam file admits.
    image="$(ci_image pulled clean-room-ocaml)"
    in_clean_room 4g "$image" 'bash /consumer/install.sh'
    ;;
  swift)
    # The distribution as an application takes it, by URL at exactly its
    # version, on the lowest Swift its manifest's tools version admits.
    CONSUMER="$ROOT/swift/distribution/consumer"
    DISTRIBUTION="$(mktemp -d)"
    trap 'rm -rf "$PUBLISHED" "$DISTRIBUTION"' EXIT
    unzip -q "$PUBLISHED/swift/sdk-swift-$VERSION.zip" -d "$DISTRIBUTION"
    lowest="$(bash "$ROOT/scripts/clean-room-runtimes.sh" swift)"
    [[ "$(head -n 1 "$DISTRIBUTION/sdk-swift/Package.swift")" == "// swift-tools-version: $lowest" ]] ||
      { echo "clean-room.sh: the distribution's Package.swift does not name the tools version $lowest" >&2; exit 1; }
    memory="$(sh "$ROOT/swift/scripts/container-memory.sh")"
    image="$(ci_image pulled clean-room-swift)"
    # git refuses a tree another user owns, as the host's user does the mount.
    in_clean_room "$memory" "$image" '
      cp -R /distribution/sdk-swift .
      sh /scripts/consume-distribution.sh "$PWD/sdk-swift" "$VERSION" /consumer' \
      --volume "$ROOT/swift/scripts:/scripts:ro" --volume "$DISTRIBUTION:/distribution:ro"
    ;;
  *) echo "clean-room.sh: unknown SDK language $LANGUAGE" >&2; exit 2 ;;
esac
