#!/usr/bin/env bash
# checkout_archive ROOT PATH...: write to stdout a tar of each PATH of the
# checkout ROOT, as a container is handed it: without git's directories or
# what the checkout's .gitignore ignores by name, the trees the languages'
# builds and package managers write, which no target reads. A container
# handed its copy on its standard input opens nothing of the checkout on the
# host: a Virtualization VM holds a host file descriptor for every file its
# guest touches through a mount, for the VM's whole life, and a checkout's
# build trees run to tens of thousands.
#
# Each .gitignore pattern is a bare name, of any directory or file so named;
# a pattern of another shape fails here, as tar's --exclude would read it
# otherwise than git. Neither macOS's bsdtar nor GNU tar writes extended
# attributes or AppleDouble entries into it.
checkout_archive() {
  local root="$1" pattern
  shift
  local excludes=(--exclude=.git)
  while IFS= read -r pattern; do
    case "$pattern" in '' | '#'*) continue ;; esac
    pattern="${pattern#'**/'}"
    pattern="${pattern%/}"
    if [[ "$pattern" == */* || "$pattern" == *[\*\?\[\!]* ]]; then
      echo "checkout-archive.sh: .gitignore pattern '$pattern' is not a bare name" >&2
      return 1
    fi
    excludes+=("--exclude=$pattern")
  done < "$root/.gitignore"
  COPYFILE_DISABLE=1 tar -C "$root" --no-xattrs "${excludes[@]}" -cf - "$@"
}

# unpack_archive DIRECTORY: unpack the tar on standard input into DIRECTORY, on
# the host, and read it to its end. Left to itself, macOS's bsdtar stops at the
# archive's end marker, and the tar still writing the padding that follows the
# marker fails.
unpack_archive() {
  tar -C "$1" --ignore-zeros -xf -
}
