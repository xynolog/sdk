#!/usr/bin/env bash
# Install the source archive in /bundle as opam-repository's CI installs it: a
# repository of this one package, whose opam file is the archive's own. Then
# build the program beside this script on it. clean-room.sh runs it.
set -euo pipefail
sudo apt-get update -qq && sudo apt-get install -y -qq --no-install-recommends libgmp-dev pkg-config >/dev/null
archive="/bundle/xynolog.$VERSION.tar.gz"
mkdir -p "repo/packages/xynolog/xynolog.$VERSION" && printf 'opam-version: "2.0"\n' > repo/repo
tar -xzOf "$archive" ./xynolog.opam > "repo/packages/xynolog/xynolog.$VERSION/opam"
printf 'url {\n  src: "file://%s"\n  checksum: "sha256=%s"\n}\n' "$archive" "$(sha256sum "$archive" | cut -d' ' -f1)" >> "repo/packages/xynolog/xynolog.$VERSION/opam"
opam update --quiet default >/dev/null
opam repository add --quiet --this-switch bundle "file://$PWD/repo"
opam install --yes "xynolog.$VERSION"
mkdir app && cd app && cp /consumer/dune-project /consumer/dune /consumer/consume.ml .
opam exec -- dune build ./consume.exe
