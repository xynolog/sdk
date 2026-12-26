"""What text a resource's bytes are, held to the two tables every reader of a resource's text runs.

`protocol/specs/src/text/decode-cases.json` is written by hand: what is said of a
content type, of a media type whose text is not its bytes, of a label, of a
byte-order mark and of malformed UTF-8 and UTF-16.
`protocol/specs/src/text/encoding-cases.json` is generated: every label of the
Encoding Standard, and every byte of each of its single-byte encodings.

A worker reads a resource's text with `browse.resource_content` and counts its
offsets in what that gives. So each case is read through a client, from bytes
its content transport serves with the case's content type. What the client
reads with is `xynolog.resources.decode_representation`.
"""

from typing import Final

import pytest
import xynolog_protocol_data
from aio import run
from checkout import PROTOCOL
from xynolog_protocol_data import (
    TextDecodeCasesCasesItem,
    TextDecodeCasesRefused,
    TextDecodeCasesText,
    TextEncodingCasesBytes,
    TextEncodingCasesCasesItem,
    TextEncodingCasesEveryByte,
    TextEncodingCasesRefused,
)

from xynolog.errors import TransportError
from xynolog.identifiers import ResourceId
from xynolog.media_types import text_source_of
from xynolog.testing import create_test_client
from xynolog.timing import ClientTiming
from xynolog.types import ResourceRepresentation

RESOURCE: Final = ResourceId("res-1")
EVERY_BYTE: Final = bytes(range(256))

TABLE: Final = xynolog_protocol_data.text_decode_cases(PROTOCOL)
ENCODINGS: Final = xynolog_protocol_data.text_encoding_cases(PROTOCOL)
LABELS: Final = [(stated, label) for stated in ENCODINGS.cases for label in stated.labels]


def read(content_type: str, data: bytes) -> str:
    """What a client reads of some bytes, served with a content type."""

    async def scenario() -> str:
        made = create_test_client(timing=ClientTiming())
        made.content.seed(RESOURCE, ResourceRepresentation(data=data, content_type=content_type))
        try:
            return await made.client.browse.resource_content(RESOURCE)
        finally:
            await made.client.close()

    return run(scenario())


def refused(content_type: str, data: bytes, named: str) -> None:
    """The reading is refused as a transport's failure, and the refusal names what it refuses: a label, or a media type."""
    with pytest.raises(TransportError) as refusal:
        read(content_type, data)
    assert refusal.value.code == "error"
    assert named in str(refusal.value)


def test_the_runner_found_the_tables_cases() -> None:
    assert len(TABLE.cases) >= 90
    assert any(isinstance(case, TextDecodeCasesText) for case in TABLE.cases)
    assert any(isinstance(case, TextDecodeCasesRefused) for case in TABLE.cases)
    # A refusal is of a charset, where the type is one that is decoded, or of the type itself: the table has one
    # whose text is derived from its bytes, and one with no text.
    refused_of = {text_source_of(case.content_type) for case in TABLE.cases if isinstance(case, TextDecodeCasesRefused)}
    assert refused_of == {"decode", "pdf-text-layer", "none"}
    assert sum(isinstance(case, TextEncodingCasesEveryByte) for case in ENCODINGS.cases) >= 29
    assert any(isinstance(case, TextEncodingCasesBytes) for case in ENCODINGS.cases)
    assert any(isinstance(case, TextEncodingCasesRefused) for case in ENCODINGS.cases)
    assert len(LABELS) >= 180


@pytest.mark.parametrize("stated", TABLE.cases, ids=lambda stated: stated.why)
def test_a_resource_s_bytes_are_the_text_the_table_says(stated: TextDecodeCasesCasesItem) -> None:
    data = bytes.fromhex(stated.bytes)
    match stated:
        case TextDecodeCasesText():
            assert read(stated.content_type, data) == stated.text
        case TextDecodeCasesRefused():
            refused(stated.content_type, data, stated.refused)


@pytest.mark.parametrize(("stated", "label"), LABELS, ids=[f"{stated.encoding}: {label}" for stated, label in LABELS])
def test_every_label_of_the_standard_names_its_encoding_and_every_byte_is_its_character(
    stated: TextEncodingCasesCasesItem, label: str
) -> None:
    content_type = f"text/plain; charset={label}"
    match stated:
        case TextEncodingCasesEveryByte():
            assert read(content_type, EVERY_BYTE) == stated.every_byte
        case TextEncodingCasesBytes():
            assert read(content_type, bytes.fromhex(stated.bytes)) == stated.text
        case TextEncodingCasesRefused():
            refused(content_type, EVERY_BYTE, label)
