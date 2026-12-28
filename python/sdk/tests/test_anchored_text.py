"""A resource's anchored text, unpacked and quoted from.

The two tables every SDK keeps to: `protocol/specs/src/text/unpack-cases.json`
and `protocol/specs/src/annotations/text-under-cases.json`.
"""

from typing import Final

import pytest
import xynolog_protocol_data
from checkout import PROTOCOL
from xynolog_protocol_data import (
    AnnotationsTextUnderCasesAnswered,
    AnnotationsTextUnderCasesCasesItem,
    TextUnpackCasesCasesItem,
    TextUnpackCasesUnpacked,
)

from xynolog.anchored_text import text_under, unpack_anchored_text
from xynolog.errors import SpanRefusedError, TransportError
from xynolog.model import written
from xynolog.types import AnchoredText, PdfCoordinate

UNPACK: Final = xynolog_protocol_data.text_unpack_cases(PROTOCOL)
UNDER: Final = xynolog_protocol_data.annotations_text_under_cases(PROTOCOL)


def test_the_runner_found_each_table_s_cases_of_both_answers() -> None:
    assert {type(case) for case in UNPACK.cases} == {TextUnpackCasesUnpacked, xynolog_protocol_data.TextUnpackCasesRefused}
    assert {type(case) for case in UNDER.cases} == {
        AnnotationsTextUnderCasesAnswered,
        xynolog_protocol_data.AnnotationsTextUnderCasesRefused,
    }


# ── The bytes, unpacked ─────────────────────────────────────────────────


@pytest.mark.parametrize("case", UNPACK.cases, ids=lambda case: case.why)
def test_a_file_is_unpacked_whole_or_refused_whole_as_the_table_says(case: TextUnpackCasesCasesItem) -> None:
    if isinstance(case, TextUnpackCasesUnpacked):
        # What the file does not say is absent from what is written.
        assert written(unpack_anchored_text(case.packed.encode())) == case.unpacked
        return
    with pytest.raises(TransportError, match=r"^The file is not an anchored text: ") as refused:
        unpack_anchored_text(case.packed.encode())
    assert (refused.value.code, refused.value.status) == ("error", None)


def test_a_refusal_says_what_the_file_is_and_shows_nothing_of_what_it_holds() -> None:
    told: list[str] = []
    for packed in (
        b"no text at all",
        b'{"text": "Hello", "lines": []}',
        b'{"text":"Hello","method":"ocr","lines":[{"p":1,"y":7,"h":2,"words":[[1,2,0,5]]},{"p":1,"y":5,"h":2,"words":[[1,2,0,5],[1,2,3,9]]}]}',
    ):
        with pytest.raises(TransportError) as refused:
            unpack_anchored_text(packed)
        told.append(refused.value.message)
    assert told == [
        "The file is not an anchored text: it is no JSON",
        "The file is not an anchored text: it has no `method`",
        "The file is not an anchored text: its `lines[1].words[1]` is no stretch of its text",
    ]


# ── The text under a rectangle ──────────────────────────────────────────


@pytest.mark.parametrize("case", UNDER.cases, ids=lambda case: case.why)
def test_the_text_under_a_rectangle_is_what_the_table_says(case: AnnotationsTextUnderCasesCasesItem) -> None:
    anchored = AnchoredText.model_validate(case.anchored)
    rectangle = PdfCoordinate.model_validate(case.rect.model_dump())
    if isinstance(case, AnnotationsTextUnderCasesAnswered):
        assert text_under(anchored, rectangle) == case.under
        return
    with pytest.raises(SpanRefusedError) as refused:
        text_under(anchored, rectangle)
    assert refused.value.code == case.refused
