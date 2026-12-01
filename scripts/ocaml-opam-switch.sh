# The OCaml artifact's opam switch (scripts/publish-other-local.sh) lives in
# a named volume, seeded from the pinned base image's switch, so the SDK's
# dependencies are installed into it once and only checked after. CI caches
# it as an archive of the volume, which tar writes and reads in a container
# of that image, so the switch stays its opam user's across the runner's
# cache.
OCAML_OPAM_SWITCH=xynolog-sdk-opam-5-5

ocaml_opam_switch_image() {
  python3 "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/build-tools/ocaml/check-toolchain.py" --base-image
}

# ocaml_opam_switch_export RUNTIME DIRECTORY: archive the switch's volume as
# DIRECTORY/switch.tar.
ocaml_opam_switch_export() {
  mkdir -p "$2"
  "$1" run --rm --user 0:0 --volume "$OCAML_OPAM_SWITCH:/switch:ro" --volume "$(cd "$2" && pwd -P):/archive" \
    "$(ocaml_opam_switch_image)" tar -cf /archive/switch.tar -C /switch .
}

# ocaml_opam_switch_import RUNTIME DIRECTORY: create the switch's volume
# from DIRECTORY/switch.tar, and delete the archive.
ocaml_opam_switch_import() {
  "$1" volume create "$OCAML_OPAM_SWITCH" >/dev/null
  "$1" run --rm --user 0:0 --volume "$OCAML_OPAM_SWITCH:/switch" --volume "$(cd "$2" && pwd -P):/archive" \
    "$(ocaml_opam_switch_image)" tar -xf /archive/switch.tar -C /switch
  rm "$2/switch.tar"
}
