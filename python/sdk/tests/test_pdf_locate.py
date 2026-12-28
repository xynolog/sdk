"""Where a span of a PDF's text is on its pages, held to the `cases` of `protocol/specs/src/annotations/pdf-locate-cases.json`.

The table's `claims` find a cited claim in a PDF a worker has generated: that
is the first-party worker's, and no SDK's.
"""

from typing import Final

import pytest
import xynolog_protocol_data
from checkout import PROTOCOL
from xynolog_protocol_data import AnnotationsPdfLocateCasesCasesItem

from xynolog._pdf_locate import locate
from xynolog.annotations import pdf_fragment
from xynolog.types import AnchoredText, PdfCoordinate, PdfTextItem

TABLE: Final = xynolog_protocol_data.annotations_pdf_locate_cases(PROTOCOL)


def test_the_runner_found_the_table_s_cases() -> None:
    assert len(TABLE.cases) >= 15


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_a_span_is_located_as_the_table_says(case: AnnotationsPdfLocateCasesCasesItem) -> None:
    overlapping, rectangles = locate(AnchoredText.model_validate(case.anchored), case.span.start, case.span.end)
    assert overlapping == [PdfTextItem.model_validate(item) for item in case.overlapping], f"{case.why}: the items the span overlaps"
    assert rectangles == [PdfCoordinate.model_validate(rect.model_dump()) for rect in case.rects], f"{case.why}: a rectangle for each line"
    assert [pdf_fragment(rectangle).value for rectangle in rectangles] == case.fragments, f"{case.why}: each rectangle as a fragment"
