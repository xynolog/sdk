"""How a file of Protocol's printed tree is read, by its path from the tree's root, which the caller names.

`xynolog.protocol_data`, which is generated, names each file of the tree and
the type it is read as, and reads it here. A program that runs reads no
Protocol: only a test reads the tree, where its suite lays it.
"""

import json
from collections.abc import Mapping
from decimal import Decimal
from pathlib import Path
from types import MappingProxyType

from pydantic import JsonValue

from xynolog._annotation_id import GREATEST_WHOLE
from xynolog.model import WireModel, json_value

__all__ = ["read_cases", "read_json", "read_model"]


def read_model[M: WireModel](root: Path, file: str, model: type[M]) -> M:
    """The file `file` of the tree at `root`, read as `model`, each number spelled with a point or an exponent as `_stated` reads it."""
    return model.model_validate_json(json.dumps(json.loads(root.joinpath(file).read_bytes(), parse_float=_stated)))


def _stated(text: str) -> float | int:
    """The number a JSON number spelled with a point or an exponent states.

    A case's body holds each whole number at the value its text states, never
    as the double nearest it (`protocol/contract/TRANSPORT-CONTRACT.md`, the
    number rule): `9007199254740993.0` and `9.007199254740993e15` are the
    `int` 9007199254740993, where the double nearest them is 2^53, which the
    id of an annotation takes and does not refuse. A whole number whose double
    is past 2^53 stays that double, which the id refuses as it would the
    number: so the greatest double is read as it was.
    """
    nearest = float(text)
    stated = Decimal(text)
    if abs(nearest) <= GREATEST_WHOLE and stated == stated.to_integral_value() and Decimal(nearest) != stated:
        return int(stated)
    return nearest


def read_json(root: Path, file: str) -> JsonValue:
    """The file `file` of the tree at `root`, as the JSON it is."""
    return json_value(root.joinpath(file).read_bytes())


def read_cases(root: Path, files: Mapping[str, str]) -> Mapping[str, JsonValue]:
    """Each file of `files` of the tree at `root`, by the name `files` gives it, as the JSON it is."""
    return MappingProxyType({name: read_json(root, file) for name, file in files.items()})
