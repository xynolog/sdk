//! What a program does with a resource's anchored text: the text of a PDF, or
//! of another file whose text is not its bytes, with the place of each word.
//!
//! It is one of the resource's files, which the knowledge base gives a reader
//! that asks for it: `browse.resource_anchored_text`. [`unpack_anchored_text`]
//! reads that file's bytes, by protocol/specs/src/text/unpack-cases.json.
//! [`anchored_text_checksum`] tells it by the resource's description, for a
//! program that has to know which it is without reading it, by
//! protocol/specs/src/text/anchored-text-cases.json.
//!
//! A person annotates a PDF by drawing a rectangle on one of its pages, and
//! the annotation quotes the text under it: [`text_under`].
//! protocol/specs/src/annotations/text-under-cases.json holds that rule. Every
//! SDK keeps to both. An item's `start` and `end` count Unicode code points.

use crate::errors::{SpanRefusal, TransportError};
use crate::media_types::derives_text_of;
use crate::read_as;
use crate::resources::{primary_representation, refusal, representations};
use crate::text_offsets::Offsets;
use crate::types::{
    AnchoredText, AnchoredTextAbsentKind, ExtractedText, ExtractionDeclined, ExtractionOutcome,
    PageAnchoredText, PageAnchoredTextExtracted, PageAnchoredTextExtractedLinesItem, PdfCoordinate,
    PdfTextItem, RepresentationRel, ResourceDescriptor,
};

/// The checksum of the anchored text a reader of `resource` takes: the one
/// that says it was read from the display's bytes, wherever it is among the
/// representations. One read from other bytes would put its words where they
/// are not, and is passed over.
///
/// # Errors
///
/// Why there is none to take: `no-map` where the display is of a media type
/// that has no anchored text, and `not-yet` where none was read from its
/// bytes.
pub fn anchored_text_checksum(
    resource: &ResourceDescriptor,
) -> Result<&str, AnchoredTextAbsentKind> {
    let display = primary_representation(resource)
        .filter(|display| derives_text_of(&display.media_type))
        .ok_or(AnchoredTextAbsentKind::NoMap)?;
    let read_from = display
        .checksum
        .as_deref()
        .ok_or(AnchoredTextAbsentKind::NotYet)?;
    representations(resource)
        .iter()
        .filter(|held| {
            held.rel == Some(RepresentationRel::AnchoredText)
                && held.content_checksum.as_deref() == Some(read_from)
        })
        .find_map(|held| held.checksum.as_deref())
        .ok_or(AnchoredTextAbsentKind::NotYet)
}

/// The bytes of an anchored text unpacked: the text with an item for each
/// word, in the file's order, and what the file says of how it was read; or
/// the decline that says why there is none.
///
/// # Errors
///
/// A `TransportError` whose code is `error`, for a file that is no JSON, is
/// not of the shape `PageAnchoredText`, or has a word that is no stretch of
/// its text. A file is taken whole or refused whole.
pub fn unpack_anchored_text(bytes: &[u8]) -> Result<ExtractionOutcome, TransportError> {
    unpacked(bytes).map_err(|why| refusal(format!("The file is not an anchored text: {why}")))
}

fn unpacked(bytes: &[u8]) -> Result<ExtractionOutcome, String> {
    let packed = serde_json::from_slice(bytes).map_err(|_| "it is no JSON".to_owned())?;
    let PageAnchoredTextExtracted {
        text,
        lines,
        method,
        pdf_class,
        ocr_confidence,
        unread_pages,
    } = match read_as::<PageAnchoredText>(packed)? {
        PageAnchoredText::PageAnchoredTextExtracted(extracted) => extracted,
        PageAnchoredText::PageAnchoredTextDeclined(declined) => {
            return Ok(ExtractionOutcome::ExtractionDeclined(
                ExtractionDeclined::new(declined.declined),
            ));
        }
    };
    let length = text.chars().count();
    let mut items = Vec::with_capacity(lines.iter().map(|line| line.words.len()).sum());
    for (at, line) in lines.iter().enumerate() {
        for (place, word) in line.words.iter().enumerate() {
            items.push(item(line, word, length).ok_or_else(|| {
                format!("its `lines[{at}].words[{place}]` is no stretch of its text")
            })?);
        }
    }
    Ok(ExtractionOutcome::ExtractedText(ExtractedText {
        pdf_class,
        ocr_confidence,
        unread_pages,
        ..ExtractedText::new(text, items, method)
    }))
}

/// A word of a line, `[x, width, start, end]`, as an item: `None` where it is
/// no stretch of a text of `length` code points.
fn item(
    line: &PageAnchoredTextExtractedLinesItem,
    word: &[f64],
    length: usize,
) -> Option<PdfTextItem> {
    let &[x, width, start, end] = word else {
        return None;
    };
    // Whole, and from 0 to the text's length: what the conversions below
    // take as it is.
    let offset = |number: f64| {
        (number.fract() == 0.0 && (0.0..=length as f64).contains(&number)).then_some(number as u64)
    };
    let (start, end) = (offset(start)?, offset(end)?);
    (start < end).then_some(PdfTextItem {
        start,
        end,
        page: line.p,
        x,
        y: line.y,
        width,
        height: line.h,
    })
}

/// Refuses a PDF's anchored text that has an item which is no stretch of it.
/// The items are what say where the text is on a page, by their own offsets,
/// so one such item leaves none of them to be believed.
pub(crate) fn refuse_strays(
    anchored: &AnchoredText,
    offsets: &Offsets<'_>,
) -> Result<(), SpanRefusal> {
    let is_a_stretch = |item: &PdfTextItem| {
        item.start <= item.end && usize::try_from(item.end).is_ok_and(|end| end <= offsets.len())
    };
    if anchored.items.iter().all(is_a_stretch) {
        Ok(())
    } else {
        Err(SpanRefusal::ItemOutOfRange)
    }
}

/// How much of an item's area a rectangle has to have for the item to be
/// under it. A rectangle drawn by hand runs over the edges of the lines
/// beside the ones it is meant for, and clips a word it is not meant for.
const COVERED: f64 = 0.5;

/// Whether `item` is under `rectangle`. An item of no area never is.
fn is_under(rectangle: &PdfCoordinate, item: &PdfTextItem) -> bool {
    let width = (item.x + item.width).min(rectangle.x + rectangle.width) - item.x.max(rectangle.x);
    let height =
        (item.y + item.height).min(rectangle.y + rectangle.height) - item.y.max(rectangle.y);
    item.page == rectangle.page
        && width > 0.0
        && height > 0.0
        && width * height >= COVERED * item.width * item.height
}

/// The text under `rectangle`, for the quote of an annotation drawn there:
/// the items at least half of which it covers, in the text's order, each
/// whole. Between two of them stands the text's own white space, or one space
/// for words the rectangle missed. Empty where it covers none, and then the
/// annotation has no quote.
///
/// # Errors
///
/// [`SpanRefusal::ItemOutOfRange`] when an item is no stretch of the text, as
/// [`annotation_of_span`](crate::annotations::annotation_of_span) refuses one.
pub fn text_under(
    anchored: &AnchoredText,
    rectangle: &PdfCoordinate,
) -> Result<String, SpanRefusal> {
    let offsets = Offsets::of(&anchored.text);
    refuse_strays(anchored, &offsets)?;
    let between = |start: u64, end: u64| {
        let stretch = usize::try_from(start).ok().zip(usize::try_from(end).ok());
        stretch
            .and_then(|(start, end)| offsets.between(start, end))
            .ok_or(SpanRefusal::ItemOutOfRange)
    };

    let mut under: Vec<&PdfTextItem> = anchored
        .items
        .iter()
        .filter(|item| is_under(rectangle, item))
        .collect();
    under.sort_by_key(|item| item.start);

    let mut quoted = String::new();
    let mut quoted_to = None;
    for item in under {
        if let Some(end) = quoted_to {
            let gap = between(item.start.min(end), item.start)?;
            quoted.push_str(if gap.chars().all(char::is_whitespace) {
                gap
            } else {
                " "
            });
        }
        quoted.push_str(between(item.start, item.end)?);
        quoted_to = Some(item.end);
    }
    Ok(quoted.trim().to_owned())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_text_with_an_item_outside_it_is_refused_wherever_the_rectangle_is() {
        let anchored = AnchoredText {
            text: "Hello".to_owned(),
            items: vec![PdfTextItem {
                start: 0,
                end: 6,
                page: 1,
                x: 72.0,
                y: 700.0,
                width: 30.0,
                height: 12.0,
            }],
        };
        let elsewhere = PdfCoordinate {
            page: 2,
            x: 0.0,
            y: 0.0,
            width: 10.0,
            height: 10.0,
        };
        assert_eq!(
            text_under(&anchored, &elsewhere),
            Err(SpanRefusal::ItemOutOfRange)
        );
    }
}
