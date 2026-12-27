"""What a program does with the anchored text of a PDF.

A person annotates a PDF by drawing a rectangle on one of its pages, and the
annotation quotes the text under it: `text_under`.
`protocol/specs/src/annotations/text-under-cases.json` holds the rule, for this and for
every other SDK. An item's `start` and `end` count code points.
"""

from typing import Final

from xynolog._pdf_locate import refuse_strays
from xynolog.types import AnchoredText, PdfCoordinate, PdfTextItem
from xynolog.white_space import trimmed

__all__ = ["text_under"]

_COVERED: Final = 0.5
"""How much of an item's area a rectangle has to have for the item to be under it.

A rectangle drawn by hand runs over the edges of the lines beside the ones it
is meant for, and clips a word it is not meant for.
"""


def _is_under(rectangle: PdfCoordinate, item: PdfTextItem) -> bool:
    """Whether an item is under a rectangle. An item of no area never is."""
    width = min(item.x + item.width, rectangle.x + rectangle.width) - max(item.x, rectangle.x)
    height = min(item.y + item.height, rectangle.y + rectangle.height) - max(item.y, rectangle.y)
    return item.page == rectangle.page and width > 0 and height > 0 and width * height >= _COVERED * item.width * item.height


def text_under(anchored: AnchoredText, rectangle: PdfCoordinate) -> str:
    """The text under a rectangle, for the quote of an annotation drawn there.

    The items at least half of which it covers, in the text's order, each
    whole. Between two of them stands the text's own white space, or one space
    for words the rectangle missed. Empty where it covers none, and then the
    annotation has no quote.

    An anchored text that has an item which is no stretch of its text raises
    `SpanRefusedError` (`item-out-of-range`), as `annotation_of_span` does.
    """
    refuse_strays(anchored)
    under = sorted((item for item in anchored.items if _is_under(rectangle, item)), key=lambda item: item.start)
    quoted = ""
    for index, item in enumerate(under):
        if index > 0:
            gap = anchored.text[under[index - 1].end : item.start]
            quoted += " " if trimmed(gap) else gap
        quoted += anchored.text[item.start : item.end]
    return trimmed(quoted)
