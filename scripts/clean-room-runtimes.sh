#!/usr/bin/env bash
# clean-room-runtimes.sh LANGUAGE: print, a line each, the runtimes the clean
# room installs a language's packages on (clean-room.sh), as their images'
# tags spell them. Each is read from what the packages declare: the lowest a
# manifest admits, or each one a package targets. ci-images.json makes the
# images' names of them.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"

fail() { echo "clean-room-runtimes.sh: $1" >&2; exit 1; }

# The value a manifest gives one field, which must be there: the pattern's
# group <n> (the first by default) on the one line it matches.
field() {
  local file=$1 pattern=$2 group=${3:-1} value
  value="$(sed -nE "s/$pattern/\\$group/p" "$ROOT/$file")"
  [[ -n "$value" && "$value" != *$'\n'* ]] || fail "$file gives no single value for $pattern"
  printf '%s\n' "$value"
}

case "$*" in
  typescript)
    # Each package's engines floor; they agree.
    floors="$(for manifest in "$ROOT"/typescript/*/package.json; do
      python3 -c 'import json, sys; m = json.load(open(sys.argv[1])); print(m["engines"]["node"]) if not m.get("private") else None' "$manifest"
    done | sort -u)"
    [[ "$floors" =~ ^\>=([0-9]+\.[0-9]+\.[0-9]+)$ ]] || fail "the packages' engines.node differ or are not one floor: $floors"
    printf '%s\n' "${BASH_REMATCH[1]}"
    ;;
  # The lowest Python the package admits. Its build, its checks and its
  # conformance drivers run on it too (ci-images.json).
  python) field python/sdk/pyproject.toml '^requires-python = ">=([0-9]+\.[0-9]+)"$' ;;
  # The lowest Rust the crates declare.
  rust) field rust/Cargo.toml '^rust-version = "([0-9]+\.[0-9]+)"$' ;;
  # The lowest Go the module's go line admits.
  go) field go/go.mod '^go ([0-9]+\.[0-9]+\.[0-9]+)$' ;;
  csharp)
    # The .NET SDK of each framework the package targets, the oldest first:
    # the newest one's is the repository's own.
    older="$(field csharp/sdk/src/Xynolog/Xynolog.csproj '^ *<TargetFrameworks>(.*);\$\(XynologTargetFramework\)<\/TargetFrameworks>$')"
    tr ';' '\n' <<< "$older" | sed 's/^net//' | sort -V
    sh "$ROOT/csharp/scripts/dotnet-version.sh" --image-tag
    ;;
  haskell)
    # The newest GHC tested-with names. The repository's tests build with the
    # lowest, cabal.project's with-compiler, which tested-with must name.
    tested="$(field haskell/sdk/xynolog.cabal '^tested-with: (GHC == .*)$')"
    compiler="$(bash "$ROOT/haskell/toolchain/toolchain.sh" --ghc)"
    versions="$(grep -oE '[0-9]+\.[0-9]+\.[0-9]+' <<< "$tested" | sort -V)"
    grep -qx "$compiler" <<< "$versions" || fail "tested-with ($tested) does not name cabal.project's GHC $compiler"
    tail -n 1 <<< "$versions"
    ;;
  # The lowest compiler the package's opam file admits.
  ocaml) field ocaml/sdk/xynolog.opam '^  "ocaml" \{(= |>= )"([0-9]+\.[0-9]+)(\.[0-9]+)?"\}$' 2 ;;
  # The lowest Swift the manifest's tools version admits.
  swift) field swift/sdk/Package.swift '^\/\/ swift-tools-version: ([0-9]+\.[0-9]+)$' ;;
  *) echo 'Usage: clean-room-runtimes.sh typescript|python|rust|go|csharp|haskell|ocaml|swift' >&2; exit 2 ;;
esac
