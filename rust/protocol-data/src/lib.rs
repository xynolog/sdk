//! Protocol's printed tree, read into `xynolog`'s types (generated/protocol_data.rs,
//! which codegen/lib/loaders/rust.ml writes): each table as its type, each
//! schema by its `$id` and each OpenAPI document as JSON, and each suite of
//! the conformance corpus as its cases, each by name, as JSON.
//!
//! Each loader takes the tree's root, a Protocol checkout the printed tree is
//! laid over, and reads its file there when it is called: a test reads
//! Protocol so, and building against the crate reads none of it. A table's
//! type is the one `xynolog::types` declares where it declares one; else it is
//! generated here from the table's model, beside its loader. Every table is
//! listed by its loader (`TABLES`), every schema by its `$id`
//! (`schema_ids`), and every case of a suite is in what its loader reads.

#![allow(clippy::enum_variant_names, clippy::large_enum_variant)]

use serde_json::Value;
use std::collections::BTreeMap;
use std::path::{Path, PathBuf};
use xynolog::types;
use xynolog::types::{Kind, Literal, Signature};
use xynolog::{constant, union};

/// Why an item of the printed tree was not read.
#[derive(Debug)]
pub enum Error {
    /// Its file could not be read: the tree is not laid at the root, or
    /// lacks it.
    Read {
        file: PathBuf,
        error: std::io::Error,
    },
    /// Its file is not what its type admits.
    Decode {
        file: PathBuf,
        error: serde_json::Error,
    },
    /// The tree has no schema of this `$id`.
    NoSchema(String),
}

impl std::fmt::Display for Error {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            Error::Read { file, error } => {
                write!(f, "{} could not be read: {error}", file.display())
            }
            Error::Decode { file, error } => {
                write!(f, "{} is not read as its type: {error}", file.display())
            }
            Error::NoSchema(id) => write!(f, "the printed tree has no schema {id}"),
        }
    }
}

impl std::error::Error for Error {
    fn source(&self) -> Option<&(dyn std::error::Error + 'static)> {
        match self {
            Error::Read { error, .. } => Some(error),
            Error::Decode { error, .. } => Some(error),
            Error::NoSchema(_) => None,
        }
    }
}

/// A case of a suite of the conformance corpus: its name, and its JSON.
#[derive(Debug, Clone, PartialEq)]
pub struct Case {
    pub name: &'static str,
    pub json: Value,
}

/// The file `file` of the tree laid at `root`, read as a `T`, each whole
/// number at the value its text states where a 64-bit integer holds it
/// (`whole_as_stated`).
fn read<T: serde::de::DeserializeOwned>(root: &Path, file: &str) -> Result<T, Error> {
    let file = root.join(file);
    let text = std::fs::read_to_string(&file).map_err(|error| Error::Read {
        file: file.clone(),
        error,
    })?;
    serde_json::from_str(&whole_as_stated(&text)).map_err(|error| Error::Decode { file, error })
}

/// `text`, JSON, with each number written with a fraction or an exponent
/// whose value is a whole number a 64-bit integer holds, and the double
/// nearest it is not, written as its digits instead: serde_json reads digits
/// as the integer they state, and a fraction or an exponent as the double
/// nearest it (`9.007199254740993e15` as 2^53). An annotation's id takes a
/// whole number of its body at its exact value, so the bodies of
/// `annotations_id_cases` are read so. Every other number, a string and the
/// text between tokens are as written.
fn whole_as_stated(text: &str) -> String {
    let bytes = text.as_bytes();
    let mut stated = String::with_capacity(text.len());
    let (mut copied, mut at) = (0, 0);
    let (mut in_string, mut escaped) = (false, false);
    while at < bytes.len() {
        let byte = bytes[at];
        if in_string {
            match byte {
                _ if escaped => escaped = false,
                b'\\' => escaped = true,
                b'"' => in_string = false,
                _ => {}
            }
        } else if byte == b'"' {
            in_string = true;
        } else if byte == b'-' || byte.is_ascii_digit() {
            let start = at;
            while bytes
                .get(at)
                .is_some_and(|byte| matches!(byte, b'0'..=b'9' | b'-' | b'+' | b'.' | b'e' | b'E'))
            {
                at += 1;
            }
            if let Some(digits) = whole_digits(&text[start..at]) {
                stated.push_str(&text[copied..start]);
                stated.push_str(&digits);
                copied = at;
            }
            continue;
        }
        at += 1;
    }
    stated.push_str(&text[copied..]);
    stated
}

/// The digits of the whole number `literal`, a JSON number written with a
/// fraction or an exponent, states, where a 64-bit integer holds that number
/// and the double nearest it is another.
fn whole_digits(literal: &str) -> Option<String> {
    if !literal.contains(['.', 'e', 'E']) {
        return None;
    }
    let (negative, unsigned) = match literal.strip_prefix('-') {
        Some(unsigned) => (true, unsigned),
        None => (false, literal),
    };
    let (mantissa, exponent) = match unsigned.split_once(['e', 'E']) {
        Some((mantissa, exponent)) => (mantissa, exponent.parse::<i64>().ok()?),
        None => (unsigned, 0),
    };
    let (whole, fraction) = mantissa.split_once('.').unwrap_or((mantissa, ""));
    // The number is `significant` × 10^`shift`.
    let all = format!("{whole}{fraction}");
    let significant = all.trim_start_matches('0');
    let shift = exponent.saturating_sub(i64::try_from(fraction.len()).ok()?);
    let digits = match usize::try_from(shift) {
        Ok(zeros) => {
            if significant.len().saturating_add(zeros) > 20 {
                return None;
            }
            format!("{significant}{}", "0".repeat(zeros))
        }
        Err(_) => {
            let dropped = usize::try_from(shift.unsigned_abs()).ok()?;
            let kept = significant.len().checked_sub(dropped)?;
            let (kept, dropped) = significant.split_at(kept);
            if !dropped.bytes().all(|digit| digit == b'0') {
                return None;
            }
            kept.to_owned()
        }
    };
    if digits.is_empty() {
        return None;
    }
    let magnitude: u64 = digits.parse().ok()?;
    if negative && magnitude > i64::MIN.unsigned_abs() {
        return None;
    }
    let double: f64 = literal.parse().ok()?;
    if double.abs() as u128 == u128::from(magnitude) {
        return None;
    }
    Some(if negative {
        format!("-{digits}")
    } else {
        digits
    })
}

/// Each of `cases`, a suite's, by name, as JSON.
fn suite(root: &Path, cases: &[(&'static str, &'static str)]) -> Result<Vec<Case>, Error> {
    cases
        .iter()
        .map(|(name, file)| {
            Ok(Case {
                name,
                json: read(root, file)?,
            })
        })
        .collect()
}

/// A member that may be left out, read as stated where it is stated: `null`
/// is `Some` where its type admits `null`, and refused where it does not.
fn stated<'de, D, T>(deserializer: D) -> Result<Option<T>, D::Error>
where
    D: serde::Deserializer<'de>,
    T: serde::Deserialize<'de>,
{
    T::deserialize(deserializer).map(Some)
}

/// A member that may be null and may not be left out, read as stated: `null`
/// is `None`, and the member left out is refused.
fn nullable<'de, D, T>(deserializer: D) -> Result<Option<T>, D::Error>
where
    D: serde::Deserializer<'de>,
    T: serde::Deserialize<'de>,
{
    <Option<T> as serde::Deserialize>::deserialize(deserializer)
}

/// The schema whose `$id` is `id`, as JSON.
pub fn schema(root: &Path, id: &str) -> Result<Value, Error> {
    let (_, file) = SCHEMAS
        .iter()
        .find(|(stated, _)| *stated == id)
        .ok_or_else(|| Error::NoSchema(id.to_owned()))?;
    read(root, file)
}

/// Every schema's `$id`.
pub fn schema_ids() -> impl Iterator<Item = &'static str> {
    SCHEMAS.iter().map(|(id, _)| *id)
}

#[cfg(test)]
mod tests {
    use super::whole_as_stated;

    #[test]
    fn a_whole_number_no_double_holds_is_read_as_its_text_states() {
        for (text, stated) in [
            ("9007199254740993.0", "9007199254740993"),
            ("9.007199254740993e15", "9007199254740993"),
            ("-9.007199254740993E+15", "-9007199254740993"),
            ("900719925474099300e-2", "9007199254740993"),
            ("18446744073709551615.0", "18446744073709551615"),
            ("-9223372036854775807.0", "-9223372036854775807"),
            (
                r#"{"n":[9007199254740995.0,"9.007199254740993e15 \" 9.007199254740993e15"]}"#,
                r#"{"n":[9007199254740995,"9.007199254740993e15 \" 9.007199254740993e15"]}"#,
            ),
            (r#"["\\",9007199254740993.0]"#, r#"["\\",9007199254740993]"#),
        ] {
            assert_eq!(whole_as_stated(text), stated, "{text}");
        }
        for text in [
            "9007199254740993",
            "-9007199254740993",
            "9007199254740992.0",
            "9007199254740994.0",
            "1e21",
            "1.7976931348623157e+308",
            "18446744073709551616.0",
            "-9223372036854775809.0",
            "9007199254740992.5",
            "1.5",
            "-0.0",
            "0e400",
            "1e-400",
            "1e99999999999999999999",
            r#"{"n":"9007199254740993.0"}"#,
        ] {
            assert_eq!(whole_as_stated(text), text, "{text}");
        }
    }
}

include!("generated/protocol_data.rs");
