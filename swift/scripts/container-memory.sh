#!/bin/sh
# The memory a container building the Swift package is given. Measured on
# 2026-11-30 as the container's peak use, on 4 CPUs as CI's runners have: a
# cold build of the package and its tests (Swift 6.4.2, Swift Build) peaks at
# about 5.2 GB, and the clean room's application building the distribution
# (Swift 6.2) at about 4.4 GB. Within 4 GB the kernel kills a compiler or
# Swift Build's service, and the build fails on a missing dependencies file.
echo 8g
