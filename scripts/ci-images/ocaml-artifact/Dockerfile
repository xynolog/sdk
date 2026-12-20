# The image the OCaml artifact is built in (scripts/publish-other-local.sh):
# the pinned OCaml, and the packages xynolog.opam depends on in its switch.
ARG BASE_IMAGE
FROM ${BASE_IMAGE}
RUN sudo apt-get update && sudo apt-get install --yes --no-install-recommends libgmp-dev pkg-config \
    && sudo rm -rf /var/lib/apt/lists/*
COPY --chown=opam:opam ocaml/sdk/xynolog.opam /tmp/xynolog/
RUN opam install /tmp/xynolog --deps-only --yes --jobs "$(nproc)" && rm -rf /tmp/xynolog
