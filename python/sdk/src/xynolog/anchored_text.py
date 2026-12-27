"""What a program does with a resource's anchored text: the text of a PDF, or of another file whose text is not its bytes.

It says where each word is, and it is one of the resource's files.
`anchored_text_checksum` says which, by
`protocol/specs/src/text/anchored-text-cases.json`, and `unpack_anchored_text`
reads that file's bytes, by `protocol/specs/src/text/unpack-cases.json`.
`client.browse.resource_anchored_text` finds the file, reads it and unpacks it.

A person annotates a PDF by drawing a rectangle on one of its pages, and the
annotation quotes the text under it: `text_under`, by
`protocol/specs/src/annotations/text-under-cases.json`. Every SDK keeps to the
three tables. An item's `start` and `end` count code points.
"""

from typing import Final

from pydantic import TypeAdapter

from xynolog._pdf_locate import refuse_strays
from xynolog._representations import representations_of
from xynolog.errors import TransportError
from xynolog.media_types import derives_text_of
from xynolog.model import json_value
from xynolog.required import decoded_as, said
from xynolog.resources import primary_representation
from xynolog.types import (
    AnchoredText,
    AnchoredTextAbsent,
    ExtractedText,
    ExtractionDeclined,
    ExtractionOutcome,
    Fault,
    PageAnchoredText,
    PageAnchoredTextDeclined,
    PageAnchoredTextExtractedLinesItem,
    PdfCoordinate,
    PdfTextItem,
    ResourceDescriptor,
)
from xynolog.white_space import trimmed

__all__ = ["anchored_text_checksum", "text_under", "unpack_anchored_text"]

_PACKED: Final = TypeAdapter[PageAnchoredText](PageAnchoredText)

_COVERED: Final = 0.5
"""How much of an item's area a rectangle has to have for the item to be under it.

A rectangle drawn by hand runs over the edges of the lines beside the ones it
is meant for, and clips a word it is not meant for.
"""


def anchored_text_checksum(resource: ResourceDescriptor) -> str | AnchoredTextAbsent:
    """The checksum of the anchored text a reader of `resource` takes, or why there is none to take.

    It is the one that says it was read from the display's bytes, wherever it
    is among the representations. One read from other bytes would put its
    words where they are not, and is passed over. There is none to take of a
    display whose media type has no anchored text (`no-map`), nor where none
    was read from its bytes (`not-yet`).
    """
    display = primary_representation(resource)
    if display is None or not derives_text_of(display.media_type):
        return AnchoredTextAbsent(kind="no-map")
    if display.checksum is not None:
        for held in representations_of(resource):
            if held.rel == "anchored-text" and held.content_checksum == display.checksum and held.checksum is not None:
                return held.checksum
    return AnchoredTextAbsent(kind="not-yet")


def unpack_anchored_text(data: bytes) -> ExtractionOutcome:
    """The bytes of an anchored text unpacked.

    That is the text with an item for each word, in the file's order, and what
    the file says of how it was read; or the decline that says why there is
    none.

    A file is taken whole or refused whole. One that is no JSON, is not of the
    shape `PageAnchoredText`, or has a word that is no stretch of its text
    raises a `TransportError` whose code is `error`.
    """
    try:
        value = json_value(data)
    except ValueError:
        raise _no_anchored_text("it is no JSON") from None
    packed = decoded_as(PageAnchoredText, value, _PACKED.validate_python)
    if isinstance(packed, Fault):
        raise _no_anchored_text(said(packed))
    if isinstance(packed, PageAnchoredTextDeclined):
        return ExtractionDeclined(kind="declined", declined=packed.declined)
    length = len(packed.text)
    items: list[PdfTextItem] = []
    for at, line in enumerate(packed.lines):
        for place, word in enumerate(line.words):
            item = _item(line, word, length)
            if item is None:
                raise _no_anchored_text(f"its `lines[{at}].words[{place}]` is no stretch of its text")
            items.append(item)
    return ExtractedText(
        kind="extracted",
        text=packed.text,
        items=items,
        method=packed.method,
        pdf_class=packed.pdf_class,
        ocr_confidence=packed.ocr_confidence,
        unread_pages=packed.unread_pages,
    )


def _no_anchored_text(why: str) -> TransportError:
    return TransportError("error", f"The file is not an anchored text: {why}")


def _item(line: PageAnchoredTextExtractedLinesItem, word: list[float], length: int) -> PdfTextItem | None:
    """A word of a line, `[x, width, start, end]`, as an item, or None where it is no stretch of a text of `length` code points."""
    if len(word) != 4:
        return None
    x, width, start, end = word
    if not (start.is_integer() and end.is_integer() and 0 <= start < end <= length):
        return None
    return PdfTextItem(start=int(start), end=int(end), page=line.p, x=x, y=line.y, width=width, height=line.h)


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
