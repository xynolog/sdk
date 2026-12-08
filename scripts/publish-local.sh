#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
source "$ROOT/build-tools/container-runtime.sh"
source "$ROOT/scripts/run-container-quietly.sh"
source "$ROOT/scripts/checkout-archive.sh"
source "$ROOT/scripts/local-state.sh"
RUNTIME="$(detect_container_runtime)"
prune_checkout_dirs "$ROOT"

mkdir -p "$LOCAL_PACKAGES/npm/packages" "$LOCAL_PACKAGES/python/packages" \
  "$LOCAL_PACKAGES/rust/packages" "$LOCAL_CACHES/uv-cache" \
  "$LOCAL_CACHES/rust/cargo-home" "$LOCAL_CACHES/rust/target"
chmod 0777 "$LOCAL_PACKAGES/npm/packages" "$LOCAL_PACKAGES/python/packages" \
  "$LOCAL_PACKAGES/rust/packages" "$LOCAL_CACHES/rust/cargo-home" "$LOCAL_CACHES/rust/target"

LANGUAGE="${1:-all}"
if [[ "$LANGUAGE" == all ]]; then
  LANGUAGES=(typescript python rust go csharp haskell kotlin ocaml swift)
else
  IFS=, read -r -a LANGUAGES <<< "$LANGUAGE"
fi
for language in "${LANGUAGES[@]}"; do
  case "$language" in
    typescript|python|rust|go|csharp|haskell|kotlin|ocaml|swift|codegen) ;;
    *) echo "Unknown SDK language: $language" >&2; exit 2 ;;
  esac
done
if [[ " ${LANGUAGES[*]} " == *" all "* ]]; then
  echo 'Use all by itself or list SDK languages separated by commas.' >&2
  exit 2
fi
for ((index = 0; index < ${#LANGUAGES[@]}; index++)); do
  for ((previous = 0; previous < index; previous++)); do
    if [[ "${LANGUAGES[$index]}" == "${LANGUAGES[$previous]}" ]]; then
      echo 'Do not repeat SDK languages.' >&2
      exit 2
    fi
  done
done
has_language() {
  [[ " ${LANGUAGES[*]} " == *" $1 "* ]]
}
ALL_LANGUAGES=false
[[ "$LANGUAGE" == all ]] && ALL_LANGUAGES=true

# Every language's build reads Protocol's tree, as the printer writes it of the
# pinned model, laid over the protocol checkout, and every bundle carries it
# (print-protocol.sh, create-artifact-bundle.py).
bash "$ROOT/scripts/print-protocol.sh"

# Each container is handed what it reads of the checkout on its standard input
# (checkout-archive.sh). The Python one unpacks it where its helper, which
# publish.yml runs on mounts, reads the checkout and Protocol.
UNPACK_SOURCE='mkdir /source
tar -C /source -xf -
mv /source/protocol /protocol
'

if has_language typescript; then
  echo 'Building TypeScript packages and packing npm artifacts in a Node container…'
  typescript_version="$(python3 "$ROOT/scripts/sdk_version.py" typescript)"
  checkout_archive "$ROOT" version.json LICENSE typescript protocol |
    run_container_quietly "$RUNTIME" run --rm --interactive \
    --volume "$LOCAL_PACKAGES/npm/packages:/artifacts" \
    --env "XYNOLOG_SDK_VERSION=$typescript_version" \
    --workdir /tmp \
    node:26-bookworm bash -euc '
      mkdir /tmp/sdk
      tar -C /tmp/sdk -xf -
      cd /tmp/sdk/typescript
      npm install --no-package-lock
      node --test scripts/test-local-publish.mjs
      npm run build:packages
      node scripts/stage-local-publish.mjs verify
      node scripts/stage-local-publish.mjs stage /tmp/local-publish
      cd /tmp/local-publish
      bash typescript/scripts/publish.sh --pack-dir /artifacts --version "$XYNOLOG_SDK_VERSION"
      bash /tmp/sdk/typescript/scripts/verify-nodenext-resolution.sh /artifacts "$XYNOLOG_SDK_VERSION"
    '
fi

if has_language python; then
  echo 'Building Python source and wheel archives in a Python container…'
  python_version="$(python3 "$ROOT/scripts/sdk_version.py" python)"
  checkout_archive "$ROOT" . |
    run_container_quietly "$RUNTIME" run --rm --interactive \
    --volume "$LOCAL_CACHES/uv-cache:/root/.cache/uv" \
    --volume "$LOCAL_PACKAGES/python/packages:/artifacts" \
    --env "XYNOLOG_SDK_VERSION=$python_version" \
    --workdir /tmp \
    python:3.12-bookworm bash -euc "$UNPACK_SOURCE"'
      python -m pip install --disable-pip-version-check --no-cache-dir --root-user-action=ignore uv
      bash /source/scripts/publish-python-local.sh "$XYNOLOG_SDK_VERSION"
    '
fi

if has_language rust; then
  rust_toolchain="$(sh "$ROOT/rust/scripts/rust-toolchain.sh")"
  rust_version="$(python3 "$ROOT/scripts/sdk_version.py" rust)"
  echo 'Building and packaging Rust crates in a Rust container…'
  checkout_archive "$ROOT" LICENSE rust scripts/rust-crates.sh |
    run_container_quietly "$RUNTIME" run --rm --interactive --memory 4g \
    --volume "$LOCAL_PACKAGES/rust/packages:/artifacts" \
    --volume "$LOCAL_CACHES/rust/cargo-home:/cargo-home" \
    --volume "$LOCAL_CACHES/rust/target:/cargo-target" \
    --env CARGO_HOME=/cargo-home \
    --env CARGO_TARGET_DIR=/cargo-target \
    --workdir /tmp \
    "rust:$rust_toolchain-bookworm" bash -euc '
      mkdir /source
      tar -C /source -xf -
      bash /source/scripts/rust-crates.sh package "$0"' "$rust_version"
fi

for language in go csharp haskell kotlin ocaml swift; do
  if has_language "$language"; then
    bash "$ROOT/scripts/publish-other-local.sh" "$language"
  fi
done

if has_language codegen; then
  echo 'Building the generator in the OCaml toolchain container…'
  bash "$ROOT/scripts/make-target.sh" codegen-binary "$LOCAL_PACKAGES/codegen"
fi

python3 "$ROOT/scripts/create-artifact-bundle.py" "${LANGUAGES[@]}"

if [[ "$ALL_LANGUAGES" == true ]]; then
  cat <<EOF

SDK artifacts are ready under:
  TypeScript (npm archives): $LOCAL_PACKAGES/npm/packages
  Python (wheel and sdist):  $LOCAL_PACKAGES/python/packages
  Rust (.crate archives):    $LOCAL_PACKAGES/rust/packages
  Go (module proxy):         $LOCAL_PACKAGES/go-proxy
  C# (NuGet packages):       $LOCAL_PACKAGES/nuget
  Haskell (sdist):           $LOCAL_PACKAGES/haskell
  Kotlin (Maven repository): $LOCAL_PACKAGES/kotlin-maven
  OCaml (opam repository):   $LOCAL_PACKAGES/opam-repo/repo
  Swift (source archive):    $LOCAL_PACKAGES/swift

EOF
else
  printf 'Native SDK artifacts staged for: %s\n' "${LANGUAGES[*]}"
  case "$LANGUAGE" in
    typescript) echo "TypeScript npm archives are ready under: $LOCAL_PACKAGES/npm/packages" ;;
    python) echo "Python archives are ready under: $LOCAL_PACKAGES/python/packages" ;;
    rust) echo "Rust crate archives are ready under: $LOCAL_PACKAGES/rust/packages" ;;
    go) echo "Go module proxy artifacts are ready under: $LOCAL_PACKAGES/go-proxy" ;;
    csharp) echo "NuGet package artifacts are ready under: $LOCAL_PACKAGES/nuget" ;;
    haskell) echo "Haskell source distribution is ready under: $LOCAL_PACKAGES/haskell" ;;
    kotlin) echo "Kotlin Maven artifacts are ready under: $LOCAL_PACKAGES/kotlin-maven" ;;
    ocaml) echo "OCaml package repository is ready under: $LOCAL_PACKAGES/opam-repo/repo" ;;
    swift) echo "Swift package archive is ready under: $LOCAL_PACKAGES/swift" ;;
    codegen) echo "The generator is ready under: $LOCAL_PACKAGES/codegen" ;;
  esac
fi
