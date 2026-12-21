# The image the Python SDK's checks and the tooling's run in: Python's, and
# Node beside it. pyright is a Node program, and its Python wrapper runs the
# node it finds on PATH.
ARG PYTHON_IMAGE
ARG NODE_IMAGE
FROM ${NODE_IMAGE} AS node
FROM ${PYTHON_IMAGE}
COPY --from=node /usr/local/bin/node /usr/local/bin/
