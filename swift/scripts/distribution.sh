#!/bin/sh
# Assemble the Swift distribution package, the tree a release writes to
# xynolog/sdk-swift, and prove it installs; and beside it the package of the
# tests' reader of Protocol's printed tree, which only the SDK's artifact
# bundle carries.
#
#   swift/scripts/distribution.sh <version> <out dir>
#
# The tree, <out dir>/sdk-swift, holds the SDK's library targets, a manifest
# and a Swift Package Index .spi.yml that distribution-manifest.py derives
# from swift/sdk's, and the LICENSE, NOTICE, README and changelog. It is then
# installed as an application installs it (consume-distribution.sh), and the
# distribution's consumer built on it.
#
# The reader's tree, <out dir>/protocol-data, holds swift/sdk's target
# XynologProtocolData, a manifest that takes the distribution from the
# directory beside it, the LICENSE, and the README of swift/distribution. It is
# built on that distribution, in debug: the reader uses what the SDK keeps
# internal, which only a debug build shows a test. The SDK's own tests take the
# target, not this package, since a package whose tests take one that takes it
# back links the SDK twice (Swift 6.4).
#
# Run in the pinned Swift container, from a checkout with python3 and git on
# the path.
set -eu
version=$1
tree="$2/sdk-swift"
reader="$2/protocol-data"
root=$(CDPATH='' cd "$(dirname "$0")/../.." && pwd)
manifest="$root/swift/scripts/distribution-manifest.py"
work=$(mktemp -d)
for package in "$tree" "$reader"; do
  test ! -e "$package" || { echo "distribution.sh: $package already exists" >&2; exit 1; }
done

cd "$root/swift/sdk"
swift package dump-package > "$work/dump.json"
python3 "$manifest" manifest "$work/dump.json" > "$work/Package.swift"
mkdir -p "$tree/Sources"
mv "$work/Package.swift" "$tree/Package.swift"
python3 "$manifest" spi "$work/dump.json" > "$tree/.spi.yml"
python3 "$manifest" targets "$work/dump.json" > "$work/targets"
while IFS= read -r target; do cp -a "Sources/$target" "$tree/Sources/$target"; done < "$work/targets"
cp "$root/LICENSE" "$root/swift/distribution/NOTICE" "$root/swift/sdk/README.md" "$root/swift/sdk/CHANGELOG.md" "$tree/"

python3 "$manifest" reader-manifest "$work/dump.json" > "$work/Package.swift"
mkdir -p "$reader/Sources"
mv "$work/Package.swift" "$reader/Package.swift"
cp -a Tests/XynologProtocolData "$reader/Sources/XynologProtocolData"
cp "$root/LICENSE" "$root/swift/distribution/protocol-data/README.md" "$reader/"

sh "$root/swift/scripts/consume-distribution.sh" "$tree" "$version" "$root/swift/distribution/consumer"

mkdir "$work/bundle"
cp -a "$tree" "$reader" "$work/bundle/"
swift build --jobs 4 --package-path "$work/bundle/protocol-data"
