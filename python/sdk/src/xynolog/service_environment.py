# Generated from protocol/specs/src/service-environment/variables.json; do not edit.
# Regenerate: make generate (codegen/lib/service_environment/service_environment.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""Every environment variable a Xynolog service reads, beside its configuration document, each by
its name.
"""

from typing import Final

__all__ = [
    "JWT_SECRET",
    "XYNOLOG_OIDC_CLIENT_ID",
    "XYNOLOG_OIDC_CLIENT_SECRET",
    "XYNOLOG_OIDC_CLIENT_KEY",
    "OTEL_EXPORTER_OTLP_ENDPOINT",
    "OTEL_SERVICE_NAME",
    "OTEL_SDK_DISABLED",
    "OTEL_CONSOLE_EXPORTER",
    "OTEL_METRICS_EXPORTER",
    "OTEL_METRIC_EXPORT_INTERVAL",
    "OTEL_BSP_SCHEDULE_DELAY",
    "XYNOLOG_BUS_LOG",
    "SUPERVISE_EVENTS",
    "SUPERVISE_NAME",
    "PATH",
]

# The gateway's signing key ring: comma-separated keys of at least 32 characters, whitespace
# around each ignored. Media tokens are signed with the first key, and a media token signed with
# any key is accepted. Unset, or with a key shorter than 32 characters, the gateway refuses to
# start.
JWT_SECRET: Final = "JWT_SECRET"

# The client id of the service's own account at the issuer, whose token the service signs in
# with: the gateway's reaches the Archivist, and every other service's is its bearer at the bus.
# Unset, the service refuses to start.
XYNOLOG_OIDC_CLIENT_ID: Final = "XYNOLOG_OIDC_CLIENT_ID"

# That account's secret. Unset, the service refuses to start, and its output never carries the
# value.
XYNOLOG_OIDC_CLIENT_SECRET: Final = "XYNOLOG_OIDC_CLIENT_SECRET"

# The worker's key: an RSA private key, PEM and unencrypted, whose public half each knowledge
# base's issuer holds on the client the worker's document names there. Each sign-in carries an
# assertion signed with it (private_key_jwt), and no secret. Unset or empty, a key it cannot
# read, or one that is not RSA, the worker refuses to start (WORKER-SERVICE.md B3).
XYNOLOG_OIDC_CLIENT_KEY: Final = "XYNOLOG_OIDC_CLIENT_KEY"

# The OTLP/HTTP collector spans and metrics are exported to. Unset, with OTEL_CONSOLE_EXPORTER
# not `true`, nothing is exported.
OTEL_EXPORTER_OTLP_ENDPOINT: Final = "OTEL_EXPORTER_OTLP_ENDPOINT"

# The `service.name` exported spans and metrics carry; `xynolog-` and the service's name, such
# as `xynolog-gateway`, when unset.
OTEL_SERVICE_NAME: Final = "OTEL_SERVICE_NAME"

# `true` exports nothing, whatever else is set.
OTEL_SDK_DISABLED: Final = "OTEL_SDK_DISABLED"

# `true`, with no OTEL_EXPORTER_OTLP_ENDPOINT, writes spans and metrics to the service's output
# instead of exporting them.
OTEL_CONSOLE_EXPORTER: Final = "OTEL_CONSOLE_EXPORTER"

# `console` writes metrics to the service's output, while spans still go to
# OTEL_EXPORTER_OTLP_ENDPOINT.
OTEL_METRICS_EXPORTER: Final = "OTEL_METRICS_EXPORTER"

# Milliseconds between metric exports; 30000 when unset or not a positive integer.
OTEL_METRIC_EXPORT_INTERVAL: Final = "OTEL_METRIC_EXPORT_INTERVAL"

# Milliseconds a finished span waits to be exported in a batch; 5000 when unset.
OTEL_BSP_SCHEDULE_DELAY: Final = "OTEL_BSP_SCHEDULE_DELAY"

# Any non-empty value writes one `[bus <op>] <channel> …` line to the process's stderr for each
# frame it sends, accepts, receives or delivers, and each content read: a service's, and any
# other process an SDK runs in, a client's or a script's (contract/EVENT-BUS.md § Wire format:
# the bus log).
XYNOLOG_BUS_LOG: Final = "XYNOLOG_BUS_LOG"

# The supervisor's events log, one `starting <SUPERVISE_NAME>` line per life of the process.
# With SUPERVISE_NAME, the service reports `xynolog.process.restarts` from it: its lives, less
# one. Without either, the metric does not exist.
SUPERVISE_EVENTS: Final = "SUPERVISE_EVENTS"

# The name the supervisor records each life under, in SUPERVISE_EVENTS.
SUPERVISE_NAME: Final = "SUPERVISE_NAME"

# Where a worker whose document has an entry that reads files finds `tesseract`, the first of
# that name (contract/WORKER-SERVICE.md W5). Without one there it refuses to start. It finds no
# other program by it, and hands it to none.
PATH: Final = "PATH"
