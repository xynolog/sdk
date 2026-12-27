#!/usr/bin/env bash
# cabal-download.sh ARGUMENT...: `cabal ARGUMENT...`, asked again while it
# fails: after 5, 10, 20 and 40 s. The call that fails last fails this. It is
# for calls that only download, `update` and those with --only-download, so
# that a build that fails is never built again.
#
# Hackage now and then fails for some seconds. cabal then asks the mirrors that
# Hackage's signed mirrors.json lists, which no setting of cabal's leaves out,
# and its error names the last of them alone, whatever Hackage answered.
# --verbose says what each server answered, after thousands of lines on the
# plan, so a call that fails prints its end, and one that succeeds nothing.
set -euo pipefail
said="$(mktemp)"
trap 'rm -f "$said"' EXIT
download() {
  cabal "$@" --verbose=verbose+nowrap >"$said" 2>&1 || { tail -n 100 "$said" >&2; return 1; }
}
for wait in 5 10 20 40; do
  if download "$@"; then exit; fi
  echo "cabal-download.sh: cabal $1 failed, each server's answer above; asking again in $wait s" >&2
  sleep "$wait"
done
download "$@"
