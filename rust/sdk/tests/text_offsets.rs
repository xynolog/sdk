//! A text's offsets and its string's indices, each given the other, through
//! the crate's own path to them (`xynolog::text_offsets`): every case of
//! protocol/specs/src/text/offset-cases.json, both ways, and what is no offset
//! of a text.

mod protocol;

use xynolog::protocol_data::text_offset_cases;
use xynolog::text_offsets::Offsets;

/// A count the table states, as the count it is.
fn count(stated: i64) -> usize {
    usize::try_from(stated).unwrap_or_else(|_| panic!("{stated} is no count"))
}

#[test]
fn every_span_of_the_table_is_found_at_its_offsets_and_read_back_from_them() {
    let table = text_offset_cases(&protocol::root()).expect("the table reads as its type");
    assert!(!table.cases.is_empty());
    for case in &table.cases {
        let why = &case.why;
        let text = case.text.as_str();
        let offsets = Offsets::of(text);
        assert_eq!(offsets.len(), count(case.code_points), "{why}");
        for span in &case.spans {
            let exact = span.exact.as_str();
            let (start, end) = (count(span.start), count(span.end));
            // Found by the string's own search, which answers in bytes, and
            // converted to offsets.
            let (index, _) = text
                .match_indices(exact)
                .nth(count(span.occurrence) - 1)
                .unwrap_or_else(|| panic!("{why}: the text has no such {exact}"));
            let after = index + exact.len();
            assert_eq!(
                (offsets.offset_at(index), offsets.offset_at(after)),
                (Some(start), Some(end)),
                "{why}: where {exact} was found"
            );
            // Given as offsets, and converted to the string's indices.
            assert_eq!(
                (offsets.index_at(start), offsets.index_at(end)),
                (Some(index), Some(after)),
                "{why}: where {exact} is"
            );
            assert_eq!(offsets.between(start, end), Some(exact), "{why}");
        }
    }
}

#[test]
fn what_is_no_offset_of_the_text_converts_to_nothing() {
    let offsets = Offsets::of("a😀b");
    assert_eq!(offsets.len(), 3);
    // An index inside a character has no offset, and neither has one past the
    // end.
    assert_eq!(offsets.offset_at(2), None);
    assert_eq!(offsets.offset_at(7), None);
    // An offset may equal the text's length and may not exceed it.
    assert_eq!(offsets.index_at(3), Some(6));
    assert_eq!(offsets.index_at(4), None);
    assert_eq!(offsets.between(2, 1), None);
    assert_eq!(offsets.between(2, 4), None);
}

#[test]
fn an_empty_text_is_empty_and_has_the_one_offset_0() {
    let offsets = Offsets::of("");
    assert!(offsets.is_empty());
    assert_eq!(offsets.len(), 0);
    assert_eq!(offsets.index_at(0), Some(0));
    assert_eq!(offsets.between(0, 0), Some(""));
    assert!(!Offsets::of("a😀b").is_empty());
}
