//! Where an offset into a text meets a Rust string.
//!
//! A text offset, on the wire, in the record and in every store, counts
//! Unicode code points from the start of the text: the W3C Web Annotation
//! rule, and the same count in every language. A `&str` is indexed in bytes
//! of UTF-8, where a character is one to four. The two counts agree until
//! the first character outside ASCII.
//!
//! So arithmetic is done on offsets, and a length is a difference of two of
//! them: every count a rule states is of code points. A string's own index is
//! only ever what a search of the string gave or what a slice of it takes,
//! and is converted here. protocol/specs/src/text/offset-cases.json holds the count,
//! for this and for every other implementation.

/// A text's offsets and its string's indices, each given the other.
pub struct Offsets<'t> {
    text: &'t str,
    /// The index each code point of the text starts at, in the text's order,
    /// and after them the text's length in bytes: the index of an offset.
    starts: Vec<usize>,
}

impl<'t> Offsets<'t> {
    /// The conversions for one text, made once and asked as often as the
    /// text has offsets.
    pub fn of(text: &'t str) -> Offsets<'t> {
        let mut starts: Vec<usize> = text.char_indices().map(|(index, _)| index).collect();
        starts.push(text.len());
        Offsets { text, starts }
    }

    pub(crate) fn text(&self) -> &'t str {
        self.text
    }

    /// How many code points the text is. An offset may equal it and may not
    /// exceed it.
    pub fn len(&self) -> usize {
        self.starts.len() - 1
    }

    /// Whether the text has no code point, and so no offset but 0.
    pub fn is_empty(&self) -> bool {
        self.len() == 0
    }

    /// The index in the string of an offset. `None` for a number that is no
    /// offset of the text.
    pub fn index_at(&self, offset: usize) -> Option<usize> {
        self.starts.get(offset).copied()
    }

    /// The offset of an index in the string: how many code points are before
    /// it. `None` for an index inside a character, which has no offset, and
    /// for one past the end.
    pub fn offset_at(&self, index: usize) -> Option<usize> {
        self.starts.binary_search(&index).ok()
    }

    /// The text from one offset up to another. `None` unless they are two
    /// offsets of the text, the first no greater than the second.
    pub fn between(&self, start: usize, end: usize) -> Option<&'t str> {
        self.text.get(self.index_at(start)?..self.index_at(end)?)
    }

    /// The character at an offset. `None` at the end of the text and past it.
    pub(crate) fn char_at(&self, offset: usize) -> Option<char> {
        self.between(offset, offset.checked_add(1)?)?.chars().next()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_character_is_read_at_its_offset_and_nothing_at_the_end_or_past_it() {
        let offsets = Offsets::of("a😀b");
        assert_eq!(offsets.char_at(1), Some('😀'));
        assert_eq!(offsets.char_at(3), None);
        assert_eq!(offsets.char_at(usize::MAX), None);
    }
}
