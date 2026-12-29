"""A rectangle on a page of a PDF, written as a `FragmentSelector` and read from one.

A rectangle is in PDF points from the bottom-left corner of its page, `y`
growing upward. A selector's value has the parameters of RFC 3778, `page` and
`viewrect`, and not its rectangle, which the RFC measures from the page's top
left corner. How a value is written and read is Protocol's own rule:
`protocol/specs/src/annotations/pdf-fragment-cases.json` holds it, for this and
for every other SDK.
"""

import math
import re
from decimal import Decimal
from typing import Final

from xynolog.types import FragmentSelector, PdfCoordinate

_PDF_FRAGMENTS: Final = "http://tools.ietf.org/rfc/rfc3778"
"""What the selector of a rectangle on a page of a PDF conforms to."""
_LAST_PAGE: Final = 2**53 - 1
"""The greatest page a `PdfCoordinate` has. The first is 1."""
_PAGE: Final = re.compile(r"0*([0-9]{1,16})")
"""A page's digits, those before it left out: `int` refuses a text of thousands, and the last page has sixteen."""
_NUMBER: Final = re.compile(r"-?[0-9]+(?:\.[0-9]+)?")


def _decimal(number: float) -> str:
    """A finite number in the digits a payload writes it in, and never with an exponent, which a `viewrect` has no form for."""
    return "0" if number == 0 else format(Decimal(repr(number)), "f").removesuffix(".0")


def pdf_fragment(rectangle: PdfCoordinate) -> FragmentSelector:
    """The selector of a rectangle on a page of a PDF, for an annotation drawn there. `pdf_rectangle` reads it back as the same rectangle.

    A rectangle that no reader would find is refused with a `ValueError`: one
    on a page below 1 or above 9007199254740991, or with a number that is not
    finite.
    """
    if not 1 <= rectangle.page <= _LAST_PAGE:
        raise ValueError(f"{rectangle.page} is no page of a PDF: the first is 1, and the last {_LAST_PAGE}")
    viewrect = (rectangle.x, rectangle.y, rectangle.width, rectangle.height)
    if not all(map(math.isfinite, viewrect)):
        raise ValueError(f"{viewrect} is no rectangle on a page of a PDF: its numbers are not all finite")
    value = f"page={rectangle.page}&viewrect={','.join(map(_decimal, viewrect))}"
    return FragmentSelector(type="FragmentSelector", conforms_to=_PDF_FRAGMENTS, value=value)


def pdf_rectangle(selector: FragmentSelector) -> PdfCoordinate | None:
    """The rectangle on a page of a PDF that a selector finds.

    `None` where it finds none: a recording's selector, or one whose value
    lacks a `page` or a `viewrect` or has one that is none. What the selector
    conforms to is not read.
    """
    parameters: dict[str, str] = {}
    for piece in selector.value.split("&"):
        name, equals, value = piece.partition("=")
        if equals:
            parameters.setdefault(name, value)
    if "page" not in parameters or "viewrect" not in parameters:
        return None
    digits = _PAGE.fullmatch(parameters["page"])
    numbers = parameters["viewrect"].split(",")
    if digits is None or len(numbers) != 4 or not all(map(_NUMBER.fullmatch, numbers)):
        return None
    page = int(digits[1])
    x, y, width, height = map(float, numbers)
    if not 1 <= page <= _LAST_PAGE or not all(map(math.isfinite, (x, y, width, height))):
        return None
    return PdfCoordinate(page=page, x=x, y=y, width=width, height=height)
