#!/bin/sh
# The memory a container building the Swift package is given. A cold build
# of the Xynolog module holds about 2 GB in each of its two compiler
# processes, beside Swift Build's own service, which holds up to 5 GB itself;
# within 4 GB the kernel kills one of them, and the build fails on a missing
# dependencies file.
echo 8g
