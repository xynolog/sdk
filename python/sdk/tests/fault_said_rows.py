# Generated from protocol/specs/src/client/fault-words.json; do not edit.
# Regenerate: make generate (codegen/lib/fault_words/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""Each kind of fault, its member the placeholder the table writes for one, with what the table
says of it. A test holds what is said to it.
"""

from typing import Final

from xynolog.types import Fault

__all__ = ["FAULT_SAID_ROWS"]

FAULT_SAID_ROWS: Final = (
    (Fault(member="{member}", reason="lacks"), "it has no `{member}`"),
    (Fault(member="{member}", reason="malformed"), "its `{member}` is malformed"),
    (Fault(member="", reason="malformed"), "it is malformed"),
)
