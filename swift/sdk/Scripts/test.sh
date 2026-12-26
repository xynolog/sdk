#!/bin/sh
set -eu
# SwiftPM's automatic JSON export includes dependency coverage and exceeds its output limit.
# Build instrumented tests, then run them without asking SwiftPM to export that JSON.
swift build --jobs 4 --force-resolved-versions --build-tests --enable-code-coverage
mkdir -p .build/unit-profiles
find .build/unit-profiles -name '*.profraw' -type f -delete
# Each wait in a test has testDeadlineMs of real time, which passes while other tests hold the
# processor, so six tests run at once, not all of them. `swift test --help-hidden` lists the option;
# --num-workers holds XCTest's tests alone.
LLVM_PROFILE_FILE="$PWD/.build/unit-profiles/%m-%p.profraw" swift test --force-resolved-versions --skip-build \
  --experimental-maximum-parallelization-width 6
