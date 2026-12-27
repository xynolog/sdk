"""What the text under a rectangle is refused for."""

import pytest

from xynolog.anchored_text import text_under
from xynolog.errors import SpanRefusedError
from xynolog.types import AnchoredText, PdfCoordinate, PdfTextItem


def test_an_anchored_text_with_an_item_outside_it_is_refused_wherever_the_rectangle_is() -> None:
    outside = PdfTextItem(start=0, end=6, page=1, x=72, y=700, width=30, height=12)
    elsewhere = PdfCoordinate(page=2, x=0, y=0, width=10, height=10)
    with pytest.raises(SpanRefusedError) as refused:
        text_under(AnchoredText(text="Hello", items=[outside]), elsewhere)
    assert refused.value.code == "item-out-of-range"
