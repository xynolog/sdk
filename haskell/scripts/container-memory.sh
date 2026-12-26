#!/bin/sh
# The memory a container building the Haskell package's tests is given. Measured
# on 2026-12-26, on 2 CPUs, as what its processes hold at most: the test suite's
# build (GHC 9.10.3, arm64) peaks at about 4.6 GB, where GHC holds 3.1 GB and
# the assembler takes 1.5 GB more for the generated reader of Protocol's printed
# tree. Within 4 GB the kernel kills one of them.
echo 8g
