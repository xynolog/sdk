#!/usr/bin/env bash
# The state units' cases alone, many times over, with each of the two waits.
set -uo pipefail
cd "$(dirname "$0")"
for wait in asked-in-turn at-one-moment; do
  cp "ControlledTime.$wait" test/ControlledTime.hs
  cabal build test:schema-cases --enable-tests --enable-coverage > "/tmp/$wait.log" 2>&1 || { tail -40 "/tmp/$wait.log"; exit 1; }
  program="$(cabal list-bin --enable-tests --enable-coverage test:schema-cases)"
  for options in "" "-C0 -V0.001" "-C0 -V0.0002"; do
    echo "=== $wait, runtime options: ${options:-normal}"
    for turn in 1 2; do
      HPCTIXFILE="/tmp/$turn.tix" timeout 420 "$program" /tmp/sdk 40 +RTS $options -RTS > "/tmp/$turn.txt" 2>&1 || echo "a run ended with $?" >> "/tmp/$turn.txt" &
    done
    wait
    cat /tmp/1.txt /tmp/2.txt
    rm -f /tmp/1.tix /tmp/2.tix
  done
done
