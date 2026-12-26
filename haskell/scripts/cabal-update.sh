#!/usr/bin/env bash
# cabal-update.sh: `cabal update`, asked again while it fails: after 5, 10, 20
# and 40 s. The update that fails last fails this.
#
# Hackage now and then fails for some seconds. cabal then asks the mirrors that
# Hackage's signed mirrors.json lists, which no setting of cabal's leaves out,
# and its error names the last of them alone, whatever Hackage answered.
# --verbose says what each server answered.
set -euo pipefail
for wait in 5 10 20 40; do
  if cabal update --verbose=verbose+nowrap; then exit; fi
  echo "cabal-update.sh: cabal update failed, each server's answer above; asking again in $wait s" >&2
  sleep "$wait"
done
cabal update --verbose=verbose+nowrap
