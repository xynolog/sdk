# Generated from protocol/specs/src/retry/rules.json; do not edit.
# Regenerate: make generate (codegen/lib/retry_rules/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""Each retry rule of `protocol/specs/src/retry/rules.json`."""

from collections.abc import Mapping
from types import MappingProxyType
from typing import Final

from xynolog.retry import RetryRule

__all__ = ["BOOT", "JOB", "REFRESH", "RETRY_RULES", "TRANSPORT"]

BOOT: Final = RetryRule(name="boot", statuses=(429, 503, 504), status_from=None, idempotent_methods=None, no_response=False)
"""The boot rule of retry/rules.json."""

JOB: Final = RetryRule(name="job", statuses=(408, 429), status_from=500, idempotent_methods=None, no_response=False)
"""The job rule of retry/rules.json."""

TRANSPORT: Final = RetryRule(
    name="transport",
    statuses=(408, 413, 429, 500, 502, 503, 504),
    status_from=None,
    idempotent_methods=("GET", "HEAD", "PUT", "DELETE", "OPTIONS", "TRACE"),
    no_response=False,
)
"""The transport rule of retry/rules.json."""

REFRESH: Final = RetryRule(name="refresh", statuses=(408, 429), status_from=500, idempotent_methods=None, no_response=True)
"""The refresh rule of retry/rules.json."""

RETRY_RULES: Final[Mapping[str, RetryRule]] = MappingProxyType({"boot": BOOT, "job": JOB, "transport": TRANSPORT, "refresh": REFRESH})
"""Every rule of retry/rules.json, by its name."""
