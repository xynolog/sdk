"""How a file of Protocol's printed tree is read, by its path from the tree's root, which the caller names.

`xynolog.protocol_data`, which is generated, names each file of the tree and
the type it is read as, and reads it here. A program that runs reads no
Protocol: only a test reads the tree, where its suite lays it.
"""

from collections.abc import Mapping
from pathlib import Path
from types import MappingProxyType

from pydantic import JsonValue

from xynolog.model import WireModel, json_value

__all__ = ["read_cases", "read_json", "read_model"]


def read_model[M: WireModel](root: Path, file: str, model: type[M]) -> M:
    """The file `file` of the tree at `root`, read as `model`."""
    return model.model_validate_json(root.joinpath(file).read_bytes())


def read_json(root: Path, file: str) -> JsonValue:
    """The file `file` of the tree at `root`, as the JSON it is."""
    return json_value(root.joinpath(file).read_bytes())


def read_cases(root: Path, files: Mapping[str, str]) -> Mapping[str, JsonValue]:
    """Each file of `files` of the tree at `root`, by the name `files` gives it, as the JSON it is."""
    return MappingProxyType({name: read_json(root, file) for name, file in files.items()})
