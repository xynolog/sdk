"""Where a span of a PDF's text is on its pages, held to the `cases` of `protocol/specs/src/annotations/pdf-locate-cases.json`.

The table's `claims` find a cited claim in a PDF a worker has generated: that
is the first-party worker's, and no SDK's.
"""

from typing import Final

import pytest
import xynolog_protocol_data
from checkout import PROTOCOL
from xynolog_protocol_data import AnnotationsPdfLocateCasesCasesItem

from xynolog._pdf_locate import fragment_of, locate
from xynolog.types import AnchoredText, PdfCoordinate, PdfTextItem

TABLE: Final = xynolog_protocol_data.annotations_pdf_locate_cases(PROTOCOL)


def test_the_runner_found_the_table_s_cases() -> None:
    assert len(TABLE.cases) >= 15


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_a_span_is_located_as_the_table_says(case: AnnotationsPdfLocateCasesCasesItem) -> None:
    overlapping, rectangles = locate(AnchoredText.model_validate(case.anchored), case.span.start, case.span.end)
    assert overlapping == [PdfTextItem.model_validate(item) for item in case.overlapping], f"{case.why}: the items the span overlaps"
    assert rectangles == [PdfCoordinate.model_validate(rect.model_dump()) for rect in case.rects], f"{case.why}: a rectangle for each line"
    assert [fragment_of(rectangle) for rectangle in rectangles] == case.fragments, f"{case.why}: each rectangle as a fragment"


def test_a_number_python_would_write_with_an_exponent_is_written_as_a_decimal() -> None:
    # Python writes a number below a ten-thousandth with an exponent (5e-05), and the rule is the shortest decimal.
    assert repr(0.00005) == "5e-05"
    hairline = PdfCoordinate(page=1, x=72, y=700.25, width=0.00005, height=12)
    assert fragment_of(hairline) == "page=1&viewrect=72,700.25,0.00005,12"
