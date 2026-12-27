#!/usr/bin/env bash
# artifact-image.sh LANGUAGE: print the reference of the image a language's
# artifact is built in, which the engine then has, and which the bundle's
# manifest records too (create-artifact-bundle.py).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
source "$ROOT/scripts/ci-image.sh"
case "$*" in
  typescript) ci_image pulled node ;;
  python|rust|go|haskell) ci_image pulled "$1" ;;
  csharp) ci_image pulled dotnet ;;
  kotlin) ci_image pulled jdk ;;
  ocaml|swift) ci_image built "$1-artifact" ;;
  *) echo 'Usage: artifact-image.sh LANGUAGE' >&2; exit 2 ;;
esac
