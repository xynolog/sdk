#!/bin/sh
set -eu
helper=Tests/XynologTests/TestDeadline.swift
cp "$helper" /tmp/after.swift
# tried WHAT HELPER TEST: TEST, built on HELPER, and ended from outside after 90 seconds.
tried() {
  cp "$2" "$helper"
  swift build --jobs 4 --force-resolved-versions --build-tests --enable-code-coverage > /tmp/built.txt 2>&1 || { tail -60 /tmp/built.txt; exit 1; }
  began=$(date +%s); status=0
  timeout -k 5 90 swift test --force-resolved-versions --skip-build --filter "$3" > /tmp/ran.txt 2>&1 || status=$?
  echo "=== $1: exit $status after $(( $(date +%s) - began )) s"
  tail -12 /tmp/ran.txt
}
tried "a planted hang, the helper before" Scripts/TestDeadline.before aPlantedWait
tried "a planted hang, the helper after" /tmp/after.swift aPlantedWait
tried "the new test, the old way of waiting" Scripts/TestDeadline.new-test-on-the-old-way aWaitForATask
tried "the new test, the new way of waiting" /tmp/after.swift aWaitForATask
