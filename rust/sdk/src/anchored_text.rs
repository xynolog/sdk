//! What a program does with the anchored text of a PDF.
//!
//! A person annotates a PDF by drawing a rectangle on one of its pages, and
//! the annotation quotes the text under it: [`text_under`].
//! protocol/specs/src/annotations/text-under-cases.json holds the rule, for
//! this and for every other SDK. An item's `start` and `end` count Unicode
//! code points.

use crate::errors::SpanRefusal;
use crate::text_offsets::Offsets;
use crate::types::{AnchoredText, PdfCoordinate, PdfTextItem};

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
