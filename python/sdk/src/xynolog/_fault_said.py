# Generated from protocol/specs/src/client/fault-words.json; do not edit.
# Regenerate: make generate (codegen/lib/fault_words/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""What every SDK says of a fault."""

from xynolog.types import Fault

__all__ = ["said"]


def said(fault: Fault) -> str:
    """What every SDK says of the fault, in the words of
    protocol/specs/src/client/fault-words.json.
    """
    match fault.reason:
        case "lacks":
            return "it has no `" + fault.member + "`"
        case "malformed":
            if fault.member:
                return "its `" + fault.member + "` is malformed"
            return "it is malformed"
