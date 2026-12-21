# The image the Swift artifact is built in (scripts/publish-other-local.sh):
# the pinned Swift, with the Python that writes the distribution's manifest
# and the zip that archives it.
ARG BASE_IMAGE
FROM ${BASE_IMAGE}
RUN apt-get update && apt-get install --yes --no-install-recommends python3 zip \
    && rm -rf /var/lib/apt/lists/*
