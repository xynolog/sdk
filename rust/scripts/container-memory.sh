#!/bin/sh
# The memory a container building the Rust workspace is given. cargo-llvm-cov
# builds the xynolog crate's tests instrumented for coverage, and within 4 GB
# the kernel kills that rustc process.
echo 8g
