"""The text a `Binary` is held as in JSON, as `protocol/specs/src/json/binary-cases.json` states it.

The standard base64 of its bytes, padded (RFC 4648 § 4).
"""

import base64
import binascii
from typing import final

from pydantic import GetCoreSchemaHandler
from pydantic_core import core_schema

__all__ = ["StandardBase64", "binary_of", "binary_text"]


def binary_text(data: bytes) -> str:
    """`data` as its text: the standard base64 of the bytes, padded."""
    return base64.b64encode(data).decode("ascii")


def binary_of(text: str) -> bytes:
    """The bytes `text` is, read as standard base64; a `ValueError` for a text of another alphabet or padded short."""
    try:
        return base64.b64decode(text, validate=True)
    except binascii.Error as refused:
        raise ValueError(f"{text!r} is no standard base64: {refused}") from refused


@final
class StandardBase64:
    """What annotates `bytes` held as a `Binary`: read from its text, and written as it in JSON.

    Bytes given as they are, as a caller builds a model, are held as given.
    """

    def __get_pydantic_core_schema__(self, source: object, handler: GetCoreSchemaHandler) -> core_schema.CoreSchema:
        read = core_schema.no_info_after_validator_function(binary_of, core_schema.str_schema(strict=True))
        return core_schema.json_or_python_schema(
            json_schema=read,
            python_schema=core_schema.union_schema([core_schema.bytes_schema(strict=True), read]),
            serialization=core_schema.plain_serializer_function_ser_schema(binary_text, when_used="json"),
        )
