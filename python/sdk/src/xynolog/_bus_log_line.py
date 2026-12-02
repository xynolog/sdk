# Generated from protocol/specs/src/service-telemetry/log-lines.json; do not edit.
# Regenerate: make generate (codegen/lib/bus/log_lines.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""The parts of a bus log line."""

from typing import Final, Literal

__all__ = ["BUS_PARTS", "BusPart"]

type BusPart = Literal["scope", "correlationId", "traceId"]
"""What may follow a bus log line's head, in the table's order: each part's placeholder, which the part's text holds in braces after its label."""

BUS_PARTS: Final[tuple[BusPart, ...]] = ("scope", "correlationId", "traceId")
"""Every BusPart, in the table's order."""
