# Generated from protocol/specs/src/service-telemetry/log-lines.json; do not edit.
# Regenerate: make generate (codegen/lib/bus/log_lines.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""The words of a bus log line: its ops and its parts."""

from typing import Final, Literal

__all__ = ["BUS_PARTS", "BusOp", "BusPart"]

type BusOp = Literal["EMIT", "RECV", "SSE", "PUT", "GET", "LINGER"]
"""What a bus log line says was done: each of the table's ops."""

type BusPart = Literal["scope", "correlationId", "traceId"]
"""What may follow a bus log line's head, in the table's order: each part's placeholder, which the part's text holds in braces after its label."""

BUS_PARTS: Final[tuple[BusPart, ...]] = ("scope", "correlationId", "traceId")
"""Every BusPart, in the table's order."""
