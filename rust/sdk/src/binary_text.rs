//! The text a `Binary` is held as in JSON, as
//! protocol/specs/src/json/binary-cases.json states it: the standard base64
//! of its bytes, padded (RFC 4648 section 4). The generated `Binary` is read
//! from it and written as it.

use base64::Engine as _;
use base64::engine::general_purpose::STANDARD;

use crate::types::Binary;

impl TryFrom<String> for Binary {
    type Error = base64::DecodeError;

    /// The bytes `text` is, read as standard base64: refused for a text of
    /// another alphabet, padded short, or whose padded last four leaves bits
    /// that are not zero.
    fn try_from(text: String) -> Result<Self, Self::Error> {
        STANDARD.decode(text).map(|bytes| Binary(bytes.into()))
    }
}

impl From<Binary> for String {
    /// `binary`'s bytes as their text.
    fn from(binary: Binary) -> String {
        STANDARD.encode(binary.0)
    }
}
