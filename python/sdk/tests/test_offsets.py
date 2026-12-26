"""What a text offset counts, held to `protocol/specs/src/text/offset-cases.json`: Unicode code points from the start of the text.

A Python `str` is indexed by code point, so an offset is a string's own index
and this package converts nothing. The table is run to show it: each span is
found by the search the builders use, and read back by a plain slice.
"""

from typing import Final

import pytest
import xynolog_protocol_data
from checkout import PROTOCOL
from xynolog_protocol_data import TextOffsetCasesCasesItem

from xynolog._spans import places

TABLE: Final = xynolog_protocol_data.text_offset_cases(PROTOCOL)


def test_the_runner_found_the_table_s_cases() -> None:
    assert len(TABLE.cases) >= 10


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_a_text_is_as_long_as_its_code_points(case: TextOffsetCasesCasesItem) -> None:
    assert len(case.text) == case.code_points


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_a_span_is_found_at_its_offsets_and_its_offsets_give_the_span(case: TextOffsetCasesCasesItem) -> None:
    for span in case.spans:
        found = places(case.text, span.exact)[span.occurrence - 1]
        assert (found, found + len(span.exact)) == (span.start, span.end), f"{case.why}: {span.exact!r} found"
        assert case.text[span.start : span.end] == span.exact, f"{case.why}: {span.exact!r} read back"
