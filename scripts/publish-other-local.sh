#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
source "$ROOT/build-tools/container-runtime.sh"
source "$ROOT/scripts/run-container-quietly.sh"
source "$ROOT/scripts/checkout-archive.sh"
source "$ROOT/scripts/require-protocol-pin.sh"
source "$ROOT/scripts/local-state.sh"
RUNTIME="$(detect_container_runtime)"
PROTOCOL="$ROOT/protocol"
LANGUAGE="${1:-all}"
case "$LANGUAGE" in
  all|go|csharp|haskell|kotlin|ocaml|swift) ;;
  *) echo "Unsupported language for this artifact script: $LANGUAGE" >&2; exit 2 ;;
esac
PROTOCOL_REVISION="$(require_protocol_pin "$ROOT")"
mkdir -p "$LOCAL_PACKAGES"/{go-proxy,nuget,haskell,kotlin-maven,opam-repo,swift} \
  "$LOCAL_CACHES"/{nuget-cache,gradle-cache,swift-cache,go-mod-cache,go-build-cache}
# The version this build gives a language's packages: the release's, or a
# development version. Each container is handed its own.
version_of() { python3 "$ROOT/scripts/sdk_version.py" "$1"; }
SDK_SOURCE_TIME="$(git -C "$ROOT" log -1 --format=%cI)"

case "$LANGUAGE" in
  all|go|csharp|kotlin)
    [[ -d "$PROTOCOL/definitions" ]] || exit 1
    ;;
esac

if [[ "$LANGUAGE" == all || "$LANGUAGE" == go ]]; then
echo 'Building the Go module proxy packages in a Go container…'
image="$(bash "$ROOT/scripts/artifact-image.sh" go)"
go_package_version="$(version_of go)"
# What a commit of this tree would hold of the modules and what Go's packager
# reads beside them: go/ and LICENSE, tracked or new and not ignored.
GO_MODULE_SOURCE="$(mktemp -d)"
trap 'rm -rf "$GO_MODULE_SOURCE"' EXIT
git -C "$ROOT" ls-files -z --cached --others --exclude-standard -- go LICENSE \
  | while IFS= read -r -d '' path; do if [[ -e "$ROOT/$path" ]]; then printf '%s\0' "$path"; fi; done \
  | tar -C "$ROOT" --null -T - -cf - | unpack_archive "$GO_MODULE_SOURCE"
checkout_archive "$ROOT" . | run_container_quietly "$RUNTIME" run --rm --interactive \
  --volume "$GO_MODULE_SOURCE:/module-source:ro" \
  --volume "$LOCAL_PACKAGES/go-proxy:/out" --volume "$LOCAL_CACHES/go-mod-cache:/go/pkg/mod" \
  --volume "$LOCAL_CACHES/go-build-cache:/root/.cache/go-build" \
  --env "SDK_SOURCE_TIME=$SDK_SOURCE_TIME" --env "XYNOLOG_SDK_VERSION=$go_package_version" \
  --workdir /tmp "$image" bash -euc '
    version="$XYNOLOG_SDK_VERSION"
    mkdir /tmp/sdk && tar -C /tmp/sdk -xf -
    # Go packages a module from a commit: commit the staged tree in a scratch repository.
    cp -R /module-source /tmp/module-repository
    git -C /tmp/module-repository init -q
    git -C /tmp/module-repository add -A -f
    git -C /tmp/module-repository -c user.name=go-module-zip -c user.email=go-module-zip@localhost commit -q -m "go-module-zip"
    # The SDK, and the reader of the printed tree that tests take, each a
    # module of its own at its directory.
    for directory in go go/protocoldata; do
      module="github.com/xynolog/sdk/$directory"
      (cd "/tmp/sdk/$directory" && go build ./...)
      mkdir -p "/out/$module/@v"
      printf "{\"Version\":\"v%s\",\"Time\":\"%s\"}\n" "$version" "$SDK_SOURCE_TIME" > "/out/$module/@v/v$version.info"
      cp "/tmp/sdk/$directory/go.mod" "/out/$module/@v/v$version.mod"
      printf "v%s\\n" "$version" > "/out/$module/@v/list"
      (cd /tmp/sdk/scripts/go-module-zip && go run . "$module" "v$version" /tmp/module-repository HEAD "$directory" "/out/$module/@v/v$version.zip")
    done
  '
fi
if [[ "$LANGUAGE" == all || "$LANGUAGE" == csharp ]]; then
echo 'Packing the .NET SDK in a .NET container…'
csharp_package_version="$(version_of csharp)"
image="$(bash "$ROOT/scripts/artifact-image.sh" csharp)"
checkout_archive "$ROOT" . | run_container_quietly "$RUNTIME" run --rm --interactive \
  --volume "$LOCAL_PACKAGES/nuget:/out" --volume "$LOCAL_CACHES/nuget-cache:/root/.nuget/packages" --workdir /tmp \
  --env "XYNOLOG_SDK_VERSION=$csharp_package_version" \
  "$image" bash -euc '
    version="$XYNOLOG_SDK_VERSION"
    mkdir /tmp/sdk
    tar -C /tmp/sdk -xf -
    # ContinuousIntegrationBuild writes /_/ into the PDBs in place of the
    # paths of the container, so two builds of one commit write the same bytes.
    dotnet pack /tmp/sdk/csharp/sdk/src/Xynolog/Xynolog.csproj -c Release --verbosity quiet \
      -p:IsPackable=true -p:PackageId=Xynolog -p:PackageVersion="$version" \
      -p:ContinuousIntegrationBuild=true -p:CheckRefusals=false -o /out
  '
fi

if [[ "$LANGUAGE" == all || "$LANGUAGE" == haskell ]]; then
echo 'Creating the Haskell source distribution in a GHC container…'
image="$(bash "$ROOT/scripts/artifact-image.sh" haskell)"
haskell_package_version="$(version_of haskell)"
# The source distribution is written, not built: scripts/clean-room.sh builds
# it on the newest GHC tested-with names, and the tests job builds the
# package on cabal.project's.
checkout_archive "$ROOT" haskell/sdk haskell/scripts/cabal-version.sh |
  run_container_quietly "$RUNTIME" run --rm --interactive --volume "$LOCAL_PACKAGES/haskell:/out" --workdir /tmp \
  --env "XYNOLOG_SDK_VERSION=$haskell_package_version" \
  "$image" bash -euc 'mkdir /tmp/checkout && tar -C /tmp/checkout -xf - && mv /tmp/checkout/haskell/sdk /tmp/sdk && bash /tmp/checkout/haskell/scripts/cabal-version.sh "$XYNOLOG_SDK_VERSION" /tmp/sdk/xynolog.cabal && cd /tmp/sdk && printf "packages: .\\n" > cabal.project && cabal sdist --output-directory=/out'
fi

if [[ "$LANGUAGE" == all || "$LANGUAGE" == kotlin ]]; then
# The build's own publication (kotlin/sdk/build.gradle.kts), written to its
# build directory and copied into the local Maven repository.
echo 'Building and publishing the Kotlin SDK to a local Maven repository in a JDK container…'
kotlin_package_version="$(version_of kotlin)"
image="$(bash "$ROOT/scripts/artifact-image.sh" kotlin)"
checkout_archive "$ROOT" . | run_container_quietly "$RUNTIME" run --rm --interactive --memory 4g \
  --volume "$LOCAL_PACKAGES/kotlin-maven:/out" \
  --volume "$LOCAL_CACHES/gradle-cache:/root/.gradle" \
  --env "XYNOLOG_SDK_VERSION=$kotlin_package_version" \
  --workdir /tmp "$image" bash -euc '
    mkdir /tmp/sdk && tar -C /tmp/sdk -xf -
    cd /tmp/sdk/kotlin/sdk
    ./gradlew --no-daemon -Pversion="$XYNOLOG_SDK_VERSION" assemble -x checkKotlinAbi publishMavenPublicationToBuildRepository
    cp -R build/repository/. /out/
  '
fi

if [[ "$LANGUAGE" == all || "$LANGUAGE" == ocaml ]]; then
echo 'Building and archiving the OCaml SDK in an OCaml container…'
ocaml_package_version="$(version_of ocaml)"
image="$(bash "$ROOT/scripts/artifact-image.sh" ocaml)"
opam_archive_uri="file://$LOCAL_PACKAGES/opam-repo/repo/archives/xynolog.$ocaml_package_version.tar.gz"
opam_archive_uri="${opam_archive_uri// /%20}"
# The OCaml image runs as its opam user, who writes the repository here.
chmod 0777 "$LOCAL_PACKAGES/opam-repo"
checkout_archive "$ROOT" ocaml/sdk | run_container_quietly "$RUNTIME" run --rm --interactive --memory 4g \
  --volume "$LOCAL_PACKAGES/opam-repo:/out" \
  --env "XYNOLOG_SDK_VERSION=$ocaml_package_version" --env "XYNOLOG_OPAM_ARCHIVE_URI=$opam_archive_uri" \
  --workdir /tmp \
  "$image" bash -euc '
    mkdir /tmp/checkout && tar -C /tmp/checkout -xf - && mv /tmp/checkout/ocaml/sdk /tmp/sdk && cd /tmp/sdk
    eval "$(opam env)"
    dune build -p xynolog @install
    version="$XYNOLOG_SDK_VERSION"
    rm -rf /out/repo && mkdir -p "/out/repo/packages/xynolog/xynolog.$version" "/out/repo/archives"
    cp xynolog.opam "/out/repo/packages/xynolog/xynolog.$version/opam"
    # The tests, the probes and the conformance driver run from the checkout,
    # where they read the tree Protocol prints: the archive carries none.
    tar --exclude=.git --exclude=_build --exclude=./test --exclude=./probes --exclude=./conformance -czf "/out/repo/archives/xynolog.$version.tar.gz" .
    checksum=$(sha256sum "/out/repo/archives/xynolog.$version.tar.gz" | cut -d" " -f1)
    printf "\nurl {\n  src: \"%s\"\n  checksum: [ \"sha256=%s\" ]\n}\n" \
      "$XYNOLOG_OPAM_ARCHIVE_URI" "$checksum" >> "/out/repo/packages/xynolog/xynolog.$version/opam"
    printf "opam-version: \"2.0\"\n" > /out/repo/repo
    cd /out/repo && opam admin index
  '
fi

if [[ "$LANGUAGE" == all || "$LANGUAGE" == swift ]]; then
echo 'Building the Swift packages of the distribution in a Swift container…'
swift_package_version="$(version_of swift)"
image="$(bash "$ROOT/scripts/artifact-image.sh" swift)"
# The container holds the repository as a checkout lays it out: swift/ and the
# LICENSE.
# Its dependencies resolve as an application's do, to the newest versions
# Package.swift allows; the tests job builds against Package.resolved.
checkout_archive "$ROOT" LICENSE swift |
  run_container_quietly "$RUNTIME" run --rm --interactive --memory "$(sh "$ROOT/swift/scripts/container-memory.sh")" \
  --volume "$LOCAL_PACKAGES/swift:/out" --volume "$LOCAL_CACHES/swift-cache:/root/.cache" \
  --env "XYNOLOG_SDK_VERSION=$swift_package_version" --workdir /tmp "$image" bash -euc '
    mkdir /tmp/sdk
    tar -C /tmp/sdk -xf -
    if ! sh /tmp/sdk/swift/scripts/distribution.sh "$XYNOLOG_SDK_VERSION" /tmp/distribution > /out/distribution.log 2>&1; then tail -n 100 /out/distribution.log; exit 1; fi
    cd /tmp/distribution
    for package in sdk-swift protocol-data; do
      rm -f "/out/$package-$XYNOLOG_SDK_VERSION.zip"
      zip -qr "/out/$package-$XYNOLOG_SDK_VERSION.zip" "$package"
    done
  '
fi
