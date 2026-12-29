"""A rectangle on a page of a PDF as a `FragmentSelector` and back, held to `protocol/specs/src/annotations/pdf-fragment-cases.json`.

Every SDK's pair runs that table. No JSON text is a NaN or an infinity, so what
the writer does with one is held here, with a negative zero and the round trip.
"""

import math
from typing import Final

import pytest
import xynolog_protocol_data
from checkout import PROTOCOL
from xynolog_protocol_data import (
    AnnotationsPdfFragmentCasesReadItem,
    AnnotationsPdfFragmentCasesRefused,
    AnnotationsPdfFragmentCasesWritten,
)

from xynolog.annotations import pdf_fragment, pdf_rectangle
from xynolog.model import written
from xynolog.types import FragmentSelector, PdfCoordinate

TABLE: Final = xynolog_protocol_data.annotations_pdf_fragment_cases(PROTOCOL)
WRITTEN: Final = [case for case in TABLE.written if isinstance(case, AnnotationsPdfFragmentCasesWritten)]
REFUSED: Final = [case for case in TABLE.written if isinstance(case, AnnotationsPdfFragmentCasesRefused)]
A_LINE: Final = PdfCoordinate(page=1, x=72, y=700, width=240, height=12)


def test_the_runner_found_the_table_s_cases() -> None:
    assert len(TABLE.read) >= 50
    assert len(WRITTEN) >= 13
    assert len(REFUSED) >= 4


@pytest.mark.parametrize("case", TABLE.read, ids=lambda case: case.why)
def test_a_selector_finds_the_rectangle_the_table_says(case: AnnotationsPdfFragmentCasesReadItem) -> None:
    rectangle = None if case.rectangle is None else PdfCoordinate.model_validate(case.rectangle.model_dump())
    assert pdf_rectangle(FragmentSelector.model_validate(case.selector)) == rectangle, case.why


@pytest.mark.parametrize("case", WRITTEN, ids=lambda case: case.why)
def test_a_rectangle_is_written_as_the_table_says(case: AnnotationsPdfFragmentCasesWritten) -> None:
    rectangle = PdfCoordinate.model_validate(case.rectangle.model_dump())
    assert written(pdf_fragment(rectangle)) == case.selector, case.why


@pytest.mark.parametrize("case", REFUSED, ids=lambda case: case.why)
def test_a_rectangle_on_no_page_is_refused(case: AnnotationsPdfFragmentCasesRefused) -> None:
    # A page that is not whole is refused by the type, before the writer has it.
    with pytest.raises(ValueError, match=r"is no page of a PDF|type=int_from_float"):
        pdf_fragment(PdfCoordinate.model_validate(case.rectangle))


@pytest.mark.parametrize("member", ["x", "y", "width", "height"])
@pytest.mark.parametrize("none", [math.nan, math.inf, -math.inf])
def test_a_rectangle_with_a_number_that_is_not_finite_is_refused(member: str, none: float) -> None:
    with pytest.raises(ValueError, match="not all finite"):
        pdf_fragment(A_LINE.model_copy(update={member: none}))


def test_a_negative_zero_is_written_as_0() -> None:
    assert pdf_fragment(A_LINE.model_copy(update={"x": -0.0})).value == "page=1&viewrect=0,700,240,12"


def test_a_selector_finds_the_rectangle_it_was_written_of() -> None:
    # Every power of two there is, where the fewest digits that read back as a double are the hardest to find.
    for exponent in range(-1074, 1024):
        power = math.ldexp(1, exponent)
        rectangle = PdfCoordinate(page=1, x=power, y=-power, width=power / 3, height=power * 1.1)
        assert pdf_rectangle(pdf_fragment(rectangle)) == rectangle


def test_a_page_of_more_digits_than_int_reads_is_read_all_the_same() -> None:
    # `int` refuses a text of more than 4,300 digits, and the rule has no such limit.
    def on_page(digits: str) -> PdfCoordinate | None:
        return pdf_rectangle(FragmentSelector(type="FragmentSelector", value=f"page={digits}&viewrect=72,700,240,12"))

    assert on_page("0" * 5000 + "1") == A_LINE
    assert on_page("9" * 5000) is None
