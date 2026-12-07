#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
source "$ROOT/build-tools/container-runtime.sh"
source "$ROOT/scripts/require-protocol-pin.sh"
source "$ROOT/scripts/ocaml-dune-cache.sh"
source "$ROOT/scripts/generator-workspace.sh"
source "$ROOT/scripts/checkout-archive.sh"
source "$ROOT/scripts/checkout-build-dir.sh"

prune_checkout_dirs "$ROOT"

usage() {
  echo 'Usage: make-target.sh test-<language>|conformance-<language>|haskell-dependencies|test-tooling' >&2
  echo '       make-target.sh test-codegen|generate|check-generated [DIRECTORY]' >&2
  echo '       make-target.sh codegen-binary DIRECTORY' >&2
  echo '       make-target.sh --ocaml-toolchain TARGET' >&2
  echo '       make-target.sh --generator-fingerprint' >&2
  exit 2
}

# The dune workspace a run of a target, with its arguments, builds on the
# OCaml toolchain: OCAML_WORKSPACE, whose locked packages its own toolchain
# containers build, so whose cache they mount; none when it runs none.
ocaml_toolchain_use() {
  case "$1" in
    # Handed a directory that holds the generator's binary, it builds none.
    generate|check-generated)
      if (($# == 2)); then OCAML_WORKSPACE=none; else OCAML_WORKSPACE=codegen; fi ;;
    test-codegen|codegen-binary) OCAML_WORKSPACE=codegen ;;
    test-ocaml) OCAML_WORKSPACE=ocaml/sdk ;;
    test-typescript|test-python|test-rust|test-csharp|test-kotlin|test-go|test-swift|test-haskell|haskell-dependencies|test-tooling)
      OCAML_WORKSPACE=none ;;
    # Each builds Protocol's harness, and one language's drivers as the
    # language's tests build its SDK.
    conformance-*) OCAML_WORKSPACE=protocol/conformance/ocaml ;;
    *) usage ;;
  esac
}

# --ocaml-toolchain TARGET prints, as a line CI adds to a step's outputs, the
# dune workspace the target's own containers build, else none. The tests job
# restores the toolchain's image and dune cache for it alone.
if [[ "${1:-}" == --ocaml-toolchain ]]; then
  (($# == 2)) || usage
  ocaml_toolchain_use "$2"
  printf 'workspace=%s\n' "$OCAML_WORKSPACE"
  exit
fi
# --generator-fingerprint prints, as a line CI adds to a step's outputs, the
# fingerprint of the workspace codegen-binary builds the generator from
# (generator-workspace.sh). CI's codegen job hands the binary to the generated
# job under it (.github/actions/fetch-generator).
if [[ "${1:-}" == --generator-fingerprint ]]; then
  (($# == 1)) || usage
  fingerprint="$(generator_fingerprint "$ROOT")"
  printf 'fingerprint=%s\n' "$fingerprint"
  exit
fi
ocaml_toolchain_use "$@"
case "$1" in
  codegen-binary) (($# == 2)) || usage ;;
  test-codegen|generate|check-generated) (($# <= 2)) || usage ;;
esac

RUNTIME="$(detect_container_runtime)"
require_protocol_pin "$ROOT" >/dev/null
PYTHON_IMAGE=python:3.12-bookworm
NODE_MAJOR=26

# A language's tests, and the conformance harness's cases, read Protocol's
# tree, as the printer writes it of the pinned model, laid over the protocol
# checkout (print-protocol.sh). CI's tests job fetches the tree its protocol
# job printed, so its targets print none, and build no OCaml toolchain
# container for it.
case "$1" in
  test-codegen|test-tooling) ;;
  test-*|conformance-*) bash "$ROOT/scripts/print-protocol.sh" ;;
esac

# Run a language's checks in its toolchain's container, on a copy of the
# checkout laid out as the checkout is, handed it on its standard input (checkout-archive.sh), which holds no .git.
# The repository's git directory is mounted where the host has it, and the
# copy's .git is a file naming the checkout's own git directory, which lies
# there: a git worktree's under the repository's. Apple's container mounts a
# --volume whose target is its source, under a .git, at another path, so the
# mount is given as --mount.
#
# A worktree's submodule names its git directory relative to where the
# worktree lies on the host, which the copy does not, and its git directory
# names the submodule's working tree the same way. So each submodule of the
# copy is given a copy of its git directory, which names no working tree: git
# then works in the copy as in the checkout, git status among it.
COPY=/tmp/sdk
GIT_DIRECTORY="$(git -C "$ROOT" rev-parse --path-format=absolute --git-common-dir)"
CHECKOUT_GIT_DIRECTORY="$(git -C "$ROOT" rev-parse --absolute-git-dir)"
SUBMODULE_GIT_DIRECTORIES=""
while IFS=$'\t' read -r path git_directory; do
  copied="$(printf %q "$COPY/$path/.git")"
  SUBMODULE_GIT_DIRECTORIES+="rm -rf $copied
cp -a $(printf %q "$git_directory") $copied
sed -i '/^[[:space:]]*worktree = /d' $copied/config
"
done < <(git -C "$ROOT" submodule foreach --quiet --recursive 'printf "%s\t%s\n" "$displaypath" "$(git rev-parse --absolute-git-dir)"')
in_container() {
  local image="$1" script="$2"
  shift 2
  checkout_archive "$ROOT" . |
    "$RUNTIME" run --rm --interactive \
      --mount "type=bind,source=$GIT_DIRECTORY,target=$GIT_DIRECTORY,readonly" --workdir /tmp "$@" "$image" \
      bash -euc "mkdir $COPY
tar -C $COPY -xf -
echo $(printf %q "gitdir: $CHECKOUT_GIT_DIRECTORY") > $COPY/.git
$SUBMODULE_GIT_DIRECTORIES$script"
}

# What a run holds until it exits, each set as the run takes it, so runs
# started together in one checkout share none of it: its coverage reports
# (measure_coverage, coverage_reports), the build directory it claimed
# (checkout-build-dir.sh), its driver image and the image's context, and
# generate's work directory.
COVERAGE='' REPORTS='' BUILD='' CONTEXT='' IMAGE='' WORK=''
release() {
  [[ -z "$COVERAGE" ]] || rm -rf "$COVERAGE"
  [[ -z "$REPORTS" ]] || rm -rf "$REPORTS"
  [[ -z "$BUILD" ]] || return_build_dir "$BUILD"
  [[ -z "$CONTEXT" ]] || rm -rf "$CONTEXT"
  # The image is named before it is built, and a build that fails tags none.
  if [[ -n "$IMAGE" ]] && "$RUNTIME" image inspect "$IMAGE" > /dev/null 2>&1; then
    "$RUNTIME" image rm "$IMAGE" > /dev/null
  fi
  # The containers write into it as their own users, root among them, so a
  # container empties it.
  if [[ -n "$WORK" ]]; then
    "$RUNTIME" run --rm --volume "$WORK:/work" node:$NODE_MAJOR-bookworm find /work -mindepth 1 -delete
    rmdir "$WORK"
  fi
}
trap release EXIT

# A language's tests measure their coverage, and its container writes each
# report into /coverage, the directory COVERAGE mounts, as its tool names the
# sources. coverage_reports writes them, in a container of its own, into
# coverage/<language>/ by the checkout's paths (coverage-report.py), where CI
# uploads them to Codecov (codecov.py). A container writes its reports there
# flat: a directory it made would be root's, and the trap could not empty it.
#
# The reports are written beside coverage/<language>/, and moved into place
# once the last run's are moved out of it. When another run's land between
# the two moves, this run's go, and the other's stay.
measure_coverage() {
  COVERAGE="$(mktemp -d "${TMPDIR:-/tmp}/xynolog-sdk-coverage.XXXXXX")"
}
coverage_reports() {
  local language="$1" reports="$ROOT/coverage/$1"
  shift
  mkdir -p "$ROOT/coverage"
  REPORTS="$(mktemp -d "$ROOT/coverage/.$language.XXXXXX")"
  mkdir "$REPORTS/$language" "$REPORTS/last"
  "$RUNTIME" run --rm --volume "$ROOT:/source:ro" --volume "$COVERAGE:/reports:ro" \
    --volume "$REPORTS/$language:/out" "$PYTHON_IMAGE" \
    python3 /source/scripts/coverage-report.py "$1" /reports /out "$COPY" "${@:2}"
  mv "$reports" "$REPORTS/last/" 2> /dev/null || [[ ! -e "$reports" ]]
  mv "$REPORTS/$language" "$ROOT/coverage/" 2> /dev/null || [[ -d "$reports" ]]
}

# The OCaml toolchain's image, which the SDK and the generator build on, each
# held to build-tools' pins, then the target's dune cache, as
# ocaml_toolchain_use says.
if [[ "$OCAML_WORKSPACE" != none ]]; then
  bash "$ROOT/build-tools/ocaml/toolchain-image.sh" "$ROOT/ocaml/sdk" "$ROOT/codegen" "$ROOT/protocol/conformance/ocaml"
  ocaml_dune_options "$OCAML_WORKSPACE"
fi

case "${1:-}" in
  test-typescript)
    measure_coverage
    in_container node:$NODE_MAJOR-bookworm '
      # The censuses ask git what the repository holds, and the copy belongs
      # to another user than the container runs as.
      git config --global --add safe.directory /tmp/sdk
      cd /tmp/sdk/typescript
      npm install --no-package-lock
      npm run format:check
      npm run lint
      npm run build:packages
      npm run typecheck --workspaces
      npm run typecheck:conformance --workspaces --if-present
      npm run lint:css --workspace=@xynolog/react-ui
      node react-ui/scripts/check-no-utility-classes-in-react-ui.cjs
      node react-ui/scripts/check-css-variables-defined.cjs
      node react-ui/scripts/check-css-classes-live.cjs
      node scripts/compliance/audit-hooks-ordering.mts
      bash scripts/compliance/audit-gathered-context-component-state.sh
      bash scripts/compliance/audit-session-typed-factories.sh
      bash react-ui/scripts/audit-toolbar-pref-storage.sh
      npm run test:coverage --workspaces
      find . -name node_modules -prune -o -name lcov.info -print | while read -r report; do
        name="${report#./}"
        cp "$report" "/coverage/${name//\//-}"
      done' --memory 4g --volume "$COVERAGE:/coverage"
    coverage_reports typescript lcov .
    ;;
  test-tooling)
    in_container node:$NODE_MAJOR-bookworm '
      # The census asks git what the repository holds, and the copy belongs
      # to another user than the container runs as.
      git config --global --add safe.directory /tmp/sdk
      cd /tmp/sdk/typescript
      npm install --no-package-lock
      npx tsc -p tsconfig.scripts.json
      npx tsc -p tsconfig.configs.json
      node scripts/tsconfig-census.mjs' --memory 4g
    in_container "$PYTHON_IMAGE" '
      # pyright is a Node program, and its Python wrapper runs the node it
      # finds on PATH.
      apt-get update -qq
      apt-get install -y -qq --no-install-recommends nodejs > /dev/null
      python -m pip install --disable-pip-version-check --no-cache-dir --root-user-action=ignore uv
      git config --global --add safe.directory /tmp/sdk
      (cd /tmp/sdk/python/sdk && uv sync --locked)
      bash /tmp/sdk/scripts/check-python-tooling.sh' --memory 4g
    ;;
  test-python)
    measure_coverage
    in_container "$PYTHON_IMAGE" '
      # pyright is a Node program, and its Python wrapper runs the node it
      # finds on PATH.
      apt-get update -qq
      apt-get install -y -qq --no-install-recommends nodejs > /dev/null
      python -m pip install --disable-pip-version-check --no-cache-dir --root-user-action=ignore uv
      cd /tmp/sdk/python/sdk
      uv sync --locked
      uv run mypy
      uv run pyright
      uv run mypy --platform win32
      uv run pyright --pythonplatform Windows
      uv run ruff check
      uv run ruff format --check
      uv run pytest --cov --cov-report=lcov:/coverage/python.lcov' --memory 4g --volume "$COVERAGE:/coverage"
    coverage_reports python lcov python/sdk
    ;;
  test-rust)
    measure_coverage
    in_container "rust:$(sh "$ROOT/rust/scripts/rust-toolchain.sh")-bookworm" '
      cd /tmp/sdk/rust
      cargo fmt --all --check
      rustfmt --edition 2024 --check sdk/src/generated/*.rs
      cargo clippy --workspace --all-targets --all-features --locked -- -D warnings
      RUSTDOCFLAGS="-D warnings" cargo doc --workspace --all-features --no-deps --locked
      # cargo-llvm-cov runs every test but the doctests, which it measures on
      # nightly alone: they run apart, unmeasured.
      rustup component add llvm-tools
      cargo install --locked cargo-llvm-cov@0.9.1
      cargo llvm-cov --workspace --all-features --locked --lcov --output-path /coverage/rust.lcov
      cargo test --doc --workspace --all-features --locked' --memory "$(sh "$ROOT/rust/scripts/container-memory.sh")" \
      --volume "$COVERAGE:/coverage"
    coverage_reports rust lcov rust
    ;;
  test-go)
    # Go's module cache (the modules the SDK and its conformance drivers
    # fetch) outlives the container. CI's tests job caches this directory,
    # once the checks pass; Go writes it readable by every user.
    go_modules="$HOME/.cache/xynolog/go-modules"
    mkdir -p "$go_modules"
    measure_coverage
    in_container "golang:$(sh "$ROOT/go/scripts/go-toolchain.sh")-bookworm" '
      cd /tmp/sdk/go
      unformatted="$(gofmt -l .)"
      if [ -n "$unformatted" ]; then echo "not as gofmt writes them:"; echo "$unformatted"; exit 1; fi
      go vet ./...
      # The conformance drivers are a module of their own, which ./... stops at.
      (cd conformance && go vet ./...)
      go test -race -coverprofile=/coverage/coverage.txt -covermode=atomic ./...' --memory 4g \
      --volume "$go_modules:/go/pkg/mod" --volume "$COVERAGE:/coverage"
    coverage_reports go go go
    ;;
  test-csharp)
    measure_coverage
    in_container "mcr.microsoft.com/dotnet/sdk:$(sh "$ROOT/csharp/scripts/dotnet-version.sh" --image-tag)" '
      cd /tmp/sdk/csharp/sdk
      test "$(dotnet --version)" = "$(sh ../scripts/dotnet-version.sh)"
      dotnet build -p:RestoreLockedMode=true
      dotnet test --no-build --settings test.runsettings --results-directory /tmp/test-results
      # The collector writes its report into a directory of its own.
      set -- /tmp/test-results/*/coverage.info
      test "$#" -eq 1
      cp "$1" /coverage/csharp.lcov
      # The generated files too, but not those a package compiles in.
      dotnet format --no-restore --verify-no-changes --include-generated --exclude "$HOME/.nuget/packages"' --memory 4g \
      --volume "$COVERAGE:/coverage"
    coverage_reports csharp lcov csharp
    ;;
  test-kotlin)
    # Gradle's home (the wrapper's distribution, and the plugins and
    # dependencies it fetches) outlives the container. CI's tests job caches
    # this directory, once the checks pass, as the runner's user, and
    # CodeQL's Kotlin scan restores it; Gradle writes some of it readable by
    # root alone.
    gradle_home="$HOME/.cache/xynolog/kotlin-gradle"
    mkdir -p "$gradle_home"
    measure_coverage
    in_container "eclipse-temurin:$(sh "$ROOT/kotlin/scripts/jdk-version.sh")-jdk" '
      cd /tmp/sdk/kotlin/sdk
      # The conformance drivers are a source set check does not compile.
      # CodeQL compiles them on the home this saves, so it holds what they
      # are compiled against too.
      ./gradlew --no-daemon --console=plain check conformanceClasses
      cp build/reports/jacoco/test/jacocoTestReport.xml /coverage/kotlin.xml
      find /gradle -mindepth 1 -exec chmod a+rX {} +' --memory 4g \
      --volume "$gradle_home:/gradle" --env GRADLE_USER_HOME=/gradle --volume "$COVERAGE:/coverage"
    coverage_reports kotlin jacoco kotlin/sdk/src/main/kotlin kotlin/sdk/src/generated/kotlin
    ;;
  test-swift)
    # SwiftPM's build directory (the dependencies' checkouts and what every
    # build compiled of them, the refusals' canary build too) outlives the
    # container, one for each checkout, which each run claims for its own
    # (claim_build_dir). CI's tests job caches it, once the checks pass, as
    # the runner's user; the container's root writes some of it readable by
    # root alone. Git refuses to fetch into checkouts the cache restored as
    # the runner's user, so a bumped dependency could not be updated without
    # trusting them.
    BUILD="$(claim_build_dir "$ROOT" swift-build)"
    measure_coverage
    in_container "swift:$(sh "$ROOT/swift/scripts/swift-version.sh")" '
      git config --global --add safe.directory "/swift-build/*"
      cd /tmp/sdk/swift/sdk
      rm -rf .build
      ln -s /swift-build .build
      Scripts/test.sh
      Scripts/coverage.sh
      mv .build/coverage.lcov /coverage/swift.lcov
      swift format lint --strict --recursive .
      Scripts/census.sh
      Scripts/refusals.sh
      find /swift-build -mindepth 1 -exec chmod a+rX {} +' --memory "$(sh "$ROOT/swift/scripts/container-memory.sh")" \
      --volume "$BUILD:/swift-build" --volume "$COVERAGE:/coverage"
    coverage_reports swift lcov swift
    ;;
  test-haskell|haskell-dependencies)
    bash "$ROOT/haskell/toolchain/toolchain-image.sh"
    # Cabal's home (its index and the store of built dependencies) outlives
    # the container, so a run builds only what changed since the last one.
    # CI's tests job caches this directory, once haskell-dependencies has
    # built every dependency into it.
    cabal_home="$HOME/.cache/xynolog/haskell-cabal"
    mkdir -p "$cabal_home"
    if [[ "$1" == haskell-dependencies ]]; then
      in_container xynolog-haskell-toolchain '
        cd /tmp/sdk/haskell/sdk
        cabal update
        bash run.sh --only-dependencies' --memory 4g --volume "$cabal_home:/cabal" --env CABAL_DIR=/cabal
    else
      # The package's build directory outlives the container too, one for
      # each checkout, which each run claims for its own (claim_build_dir),
      # always mounted at one path: Cabal records where it was. GHC decides
      # a module's recompilation by its source's hash, so a checkout's fresh
      # mtimes recompile nothing unchanged. Cabal decides a C source's by its
      # mtime against the object's, which an edit of a header it includes
      # leaves alone, so the C sources are given fresh ones. CI's tests job
      # caches it, once the checks pass, as the runner's user; GHC's coverage
      # writes some of it readable by root alone.
      BUILD="$(claim_build_dir "$ROOT" haskell-build)"
      measure_coverage
      in_container xynolog-haskell-toolchain '
        cd /tmp/sdk/haskell/sdk
        rm -rf dist-newstyle
        ln -s /haskell-build dist-newstyle
        find . -name "*.c" -exec touch {} +
        cabal update
        bash run.sh /tmp/sdk
        mv coverage.lcov /coverage/haskell.lcov
        find /haskell-build -mindepth 1 -exec chmod a+rX {} +' --memory 4g \
        --volume "$cabal_home:/cabal" --env CABAL_DIR=/cabal --volume "$BUILD:/haskell-build" \
        --volume "$COVERAGE:/coverage"
      coverage_reports haskell lcov haskell/sdk
    fi
    ;;
  test-ocaml)
    measure_coverage
    in_container xynolog-ocaml-toolchain '
      cd /tmp/sdk/ocaml/sdk
      dune build @all @opam
      dune build @fmt
      python3 test/check-installed-api.py
      python3 probes/check-interface.py
      python3 api.py
      python3 probes/check-api-controls.py
      # A test runs in a sandbox that dune deletes, so its coverage files are
      # written outside the build.
      mkdir /tmp/ocaml-coverage
      BISECT_FILE=/tmp/ocaml-coverage/bisect dune runtest --force --instrument-with bisect_ppx_ng
      dune exec -- bisect-ppx-report coveralls /coverage/ocaml.json --coverage-path /tmp/ocaml-coverage
      dune build @conformance' --memory 4g "${OCAML_DUNE_OPTIONS[@]}" --volume "$COVERAGE:/coverage"
    coverage_reports ocaml coveralls ocaml/sdk
    ;;
  test-codegen|codegen-binary)
    if [[ "$1" == test-codegen ]]; then
      # No source of the generator reads Protocol's files, and every group
      # writes the same without Protocol's checkout. The pinned Protocol's
      # model reads, and Swift's table values are its own. Every case table
      # is run by a named test of each SDK, or absent from it for a reason,
      # and every surface item an SDK lacks is one Protocol has, with a
      # reason. Every sdk path the pinned Protocol names is one this checkout
      # has, each base module a generated one imports stays below it, and
      # every SDK declares every item of every contract Protocol states, each
      # schema of which Typing gives a form, reading every keyword Protocol
      # states, and the OCaml SDK holds as raw JSON only what Typing gives no
      # type. The pinned opam overlay is what the pinned opam repositories
      # derive.
      build='
        python3 /tmp/sdk/build-tools/ocaml/opam-overlay.py check
        cd /tmp/sdk/codegen
        dune build @all @opam
        dune build @fmt
        dune runtest
        dune exec -- ./test/protocol_reads_census.exe .
        dune exec -- ./test/protocol_free_census.exe ..
        dune exec -- ./test/census.exe
        dune exec -- ./test/coverage_census.exe ..
        dune exec -- ./test/cli_groups.exe ..
        dune exec -- ./test/images_groups.exe ..
        dune exec -- xynolog-codegen read
        dune exec -- ./test/boundary_census.exe ..
        dune exec -- ./test/contracts_census.exe ..
        dune exec -- ./test/typing_census.exe
        dune exec -- ./test/ocaml_raw_census.exe
        dune exec -- ./test/protocol_paths_census.exe .. ../protocol'
    else
      build='
        cd /tmp/sdk/codegen
        dune build ./bin/main.exe'
    fi
    # Handed a directory, either writes the generator it built there, as
    # xynolog-codegen: the generator as the SDK bundle carries it, for another
    # repository to run against its own checkout, linked statically, so it
    # runs in any Linux container. test-codegen writes the one it tested, so
    # CI's codegen job bundles and hands on that one, building no other.
    if (($# == 2)); then
      mkdir -p "$2"
      in_container xynolog-ocaml-toolchain "$build
        install -m 0755 _build/default/bin/main.exe /artifacts/xynolog-codegen" \
        --volume "$(cd "$2" && pwd -P):/artifacts" --memory 4g "${OCAML_DUNE_OPTIONS[@]}"
    else
      in_container xynolog-ocaml-toolchain "$build" --memory 4g "${OCAML_DUNE_OPTIONS[@]}"
    fi
    ;;
  generate|check-generated)
    # The OCaml generator writes each of its groups' files, a TypeScript one as
    # it prints it, and the Node step lays those out with Prettier. generate
    # writes into the checkout and builds xynolog-codegen in a copy of
    # codegen/, never in the checkout; check-generated runs the same into a
    # copy of the checkout, and fails when a file the generator names differs
    # from the committed one. Handed a directory, either runs the
    # xynolog-codegen in it, as test-codegen or codegen-binary writes it,
    # building none: CI's generated job runs the one its codegen job tested.
    #
    # check-generated first empties, in the copy, every file that says it is
    # generated, so the run must write each again from Protocol alone, and a
    # hand edit or a writer that reads its own output differs. After the run,
    # the census (generated-census.py) fails on a file that says it is
    # generated, or lies in a generated directory, that the run doesn't write;
    # on one the run writes that doesn't say so; and on a build step that runs
    # another generator.
    if (($# == 2)); then
      generator="$(cd "$2" && pwd -P)"
      [[ -x "$generator/xynolog-codegen" ]] || { echo "make-target.sh: $2 holds no executable xynolog-codegen" >&2; exit 1; }
    fi
    WORK=$(mktemp -d)
    if [[ "$1" == generate ]]; then
      target=$ROOT
    else
      target=$WORK/sdk
      mkdir "$target"
      checkout_archive "$ROOT" . | tar -C "$target" -xf -
      in_container "$PYTHON_IMAGE" "git config --global --add safe.directory $COPY
python3 $COPY/scripts/generated-census.py blank /target" --volume "$target:/target"
    fi
    if (($# == 2)); then
      # Linked statically, it runs in the Node step's image.
      "$RUNTIME" run --rm --volume "$target:/sdk" --volume "$WORK:/work" --volume "$generator:/generator:ro" \
        --workdir /tmp --memory 4g node:$NODE_MAJOR-bookworm bash -euc '
          set -o pipefail
          /generator/xynolog-codegen generate sdk /sdk | tee /work/written'
    else
      checkout_archive "$target" codegen protocol |
        "$RUNTIME" run --rm --interactive --volume "$target:/sdk" --volume "$WORK:/work" --workdir /tmp --memory 4g \
          "${OCAML_DUNE_OPTIONS[@]}" xynolog-ocaml-toolchain bash -euc '
            set -o pipefail
            mkdir /tmp/sdk
            tar -C /tmp/sdk -xf -
            cd /tmp/sdk/codegen
            dune build ./bin/main.exe
            dune exec -- xynolog-codegen generate sdk /sdk | tee /work/written'
    fi
    # Prettier is installed in the container's copy of typescript/, not into
    # the checkout it lays out.
    checkout_archive "$target" typescript |
      "$RUNTIME" run --rm --interactive --volume "$target:/sdk" --volume "$WORK:/work" --workdir /sdk node:$NODE_MAJOR-bookworm bash -euc '
        mkdir /tmp/sdk
        tar -C /tmp/sdk -xf -
        (cd /tmp/sdk/typescript && npm install --no-package-lock --ignore-scripts)
        sed -n "s/^format //p" /work/written > /work/laid-out
        xargs -r -a /work/laid-out /tmp/sdk/typescript/node_modules/.bin/prettier --write --log-level warn'
    if [[ "$1" == check-generated ]]; then
      [[ -s "$WORK/written" ]]
      drifted=0
      while read -r _ path; do
        if [[ ! -f "$ROOT/$path" ]]; then
          echo "absent $path"
          drifted=$((drifted + 1))
        elif ! cmp -s "$target/$path" "$ROOT/$path"; then
          echo "DRIFT  $path"
          drifted=$((drifted + 1))
        fi
      done < "$WORK/written"
      census=0
      in_container "$PYTHON_IMAGE" "git config --global --add safe.directory $COPY
python3 $COPY/scripts/generated-census.py check /work/written" --volume "$WORK:/work" || census=$?
      if ((drifted)); then
        echo "$drifted generated files differ from what their generators write: run make generate" >&2
      fi
      if ((drifted || census)); then exit 1; fi
    fi
    ;;
  conformance-*)
    # Protocol's sdk and worker suites, run by its harness against one
    # language's drivers, in that language's driver image
    # (conformance/Containerfile): the harness, the services and broker it
    # starts, and the drivers. The image's context, and the image's tag, are
    # the run's own, so any runs go on side by side, of one language or
    # many, in one checkout or many: none builds into another's context, or
    # runs another's image.
    language="${1#conformance-}"
    # Apple's container's builder finds nothing of a context under /tmp or
    # macOS's TMPDIR, so the context lies in the checkout's own directory
    # (checkout-build-dir.sh), which a killed run's goes with.
    CONTEXT="$(mktemp -d "$(checkout_build_dir "$ROOT" "conformance-$language").XXXXXX")"
    mkdir "$CONTEXT/harness"
    cp "$ROOT/conformance/implementations.json" "$CONTEXT/"
    in_container xynolog-ocaml-toolchain '
      cd /tmp/sdk/protocol/conformance/ocaml
      dune build --root . ./bin/main.exe
      cp _build/default/bin/main.exe /out/xynolog-conformance' --memory 4g "${OCAML_DUNE_OPTIONS[@]}" \
      --volume "$CONTEXT/harness:/out"
    # Each language's drivers, as one archive, /out/drivers.tar, laid out as
    # implementations.json names them under build/<language>.
    case "$language" in
      typescript)
        in_container "node:$NODE_MAJOR-bookworm" '
          cd /tmp/sdk/typescript
          npm install --no-package-lock
          npm run build:packages
          tar -cf /out/drivers.tar .' --memory 4g --volume "$CONTEXT:/out"
        ;;
      python)
        in_container "$PYTHON_IMAGE" '
          python -m pip install --disable-pip-version-check --no-cache-dir --root-user-action=ignore uv
          cd /tmp/sdk/python/sdk
          uv sync --locked --no-editable
          tar -cf /out/drivers.tar .' --memory 4g --volume "$CONTEXT:/out"
        ;;
      rust)
        in_container "rust:$(sh "$ROOT/rust/scripts/rust-toolchain.sh")-bookworm" '
          cd /tmp/sdk/rust
          cargo build --release --locked -p xynolog-conformance-drivers
          tar -C target/release -cf /out/drivers.tar xynolog-wire-driver xynolog-live-driver xynolog-worker-driver' \
          --memory "$(sh "$ROOT/rust/scripts/container-memory.sh")" --volume "$CONTEXT:/out"
        ;;
      go)
        go_modules="$HOME/.cache/xynolog/go-modules"
        mkdir -p "$go_modules"
        in_container "golang:$(sh "$ROOT/go/scripts/go-toolchain.sh")-bookworm" '
          cd /tmp/sdk/go/conformance
          CGO_ENABLED=0 go build -buildvcs=false -o /tmp/drivers/ ./cmd/...
          tar -C /tmp/drivers -cf /out/drivers.tar .' --memory 4g \
          --volume "$go_modules:/go/pkg/mod" --volume "$CONTEXT:/out"
        ;;
      csharp)
        in_container "mcr.microsoft.com/dotnet/sdk:$(sh "$ROOT/csharp/scripts/dotnet-version.sh" --image-tag)" '
          cd /tmp/sdk/csharp/sdk
          case "$(uname -m)" in x86_64) rid=linux-x64 ;; aarch64) rid=linux-arm64 ;; esac
          dotnet publish conformance/WireDriver -c Release --self-contained -r "$rid" -o /tmp/drivers -p:RestoreLockedMode=true
          tar -C /tmp/drivers -cf /out/drivers.tar .' \
          --memory 4g --volume "$CONTEXT:/out"
        ;;
      kotlin)
        gradle_home="$HOME/.cache/xynolog/kotlin-gradle"
        mkdir -p "$gradle_home"
        in_container "eclipse-temurin:$(sh "$ROOT/kotlin/scripts/jdk-version.sh")-jdk" '
          cd /tmp/sdk/kotlin/sdk
          ./gradlew --no-daemon --console=plain installConformance
          tar -C build/conformance -cf /out/drivers.tar .
          find /gradle -mindepth 1 -exec chmod a+rX {} +' --memory 4g \
          --volume "$gradle_home:/gradle" --env GRADLE_USER_HOME=/gradle --volume "$CONTEXT:/out"
        ;;
      swift)
        BUILD="$(claim_build_dir "$ROOT" swift-build)"
        in_container "swift:$(sh "$ROOT/swift/scripts/swift-version.sh")" '
          git config --global --add safe.directory "/swift-build/*"
          cd /tmp/sdk/swift/sdk
          rm -rf .build
          ln -s /swift-build .build
          Scripts/install-driver.sh
          tar -C .build/conformance -cf /out/drivers.tar .
          find /swift-build -mindepth 1 -exec chmod a+rX {} +' --memory "$(sh "$ROOT/swift/scripts/container-memory.sh")" \
          --volume "$BUILD:/swift-build" --volume "$CONTEXT:/out"
        ;;
      haskell)
        bash "$ROOT/haskell/toolchain/toolchain-image.sh"
        cabal_home="$HOME/.cache/xynolog/haskell-cabal"
        mkdir -p "$cabal_home"
        BUILD="$(claim_build_dir "$ROOT" haskell-build)"
        # The plan run.sh builds, so the dependencies are those the tests job
        # caches.
        in_container xynolog-haskell-toolchain '
          cd /tmp/sdk/haskell/sdk
          rm -rf dist-newstyle
          ln -s /haskell-build dist-newstyle
          find . -name "*.c" -exec touch {} +
          cabal update
          cabal build --enable-tests --enable-coverage xynolog-haskell-wire-driver xynolog-haskell-live-driver
          mkdir /tmp/drivers
          for role in wire live; do
            name="xynolog-haskell-$role-driver"
            cp "$(cabal list-bin --enable-tests --enable-coverage "$name")" "/tmp/drivers/$name.native"
            cp conformance/launch.sh "/tmp/drivers/$name"
            chmod +x "/tmp/drivers/$name"
          done
          tar -C /tmp/drivers -cf /out/drivers.tar .
          find /haskell-build -mindepth 1 -exec chmod a+rX {} +' --memory 4g \
          --volume "$cabal_home:/cabal" --env CABAL_DIR=/cabal --volume "$BUILD:/haskell-build" \
          --volume "$CONTEXT:/out"
        ;;
      ocaml)
        ocaml_dune_options ocaml/sdk
        in_container xynolog-ocaml-toolchain '
          cd /tmp/sdk/ocaml/sdk
          dune build ./conformance/wire_driver.exe
          tar -C _build/default/conformance -cf /out/drivers.tar wire_driver.exe' --memory 4g "${OCAML_DUNE_OPTIONS[@]}" \
          --volume "$CONTEXT:/out"
        ;;
      *) usage ;;
    esac
    # Live runs have distinct process IDs.
    IMAGE="xynolog-conformance-$language:run-$$"
    "$RUNTIME" build --file "$ROOT/conformance/Containerfile" --tag "$IMAGE" \
      --build-arg "LANGUAGE=$language" --build-arg "NODE_MAJOR=$NODE_MAJOR" \
      --build-arg "SWIFT_VERSION=$(sh "$ROOT/swift/scripts/swift-version.sh")" \
      --build-arg "JDK_MAJOR=$(sh "$ROOT/kotlin/scripts/jdk-version.sh")" "$CONTEXT"
    # The harness reads Protocol from its working directory, the pinned
    # checkout's root.
    checkout_archive "$ROOT" protocol |
      "$RUNTIME" run --rm --interactive --memory 8g "$IMAGE" bash -euc '
        mkdir /tmp/checkout
        tar -C /tmp/checkout -xf -
        cd /tmp/checkout/protocol
        manifest=/opt/xynolog/conformance/run.implementations.json
        status=0
        xynolog-conformance sdk --implementations "$manifest" || status=1
        xynolog-conformance worker --implementations "$manifest" || status=1
        exit "$status"'
    ;;
  *)
    usage
    ;;
esac
