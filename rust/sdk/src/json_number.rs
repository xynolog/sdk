//! A JSON `number` as every Xynolog SDK writes it, whatever text it was read
//! as: the double it holds, written as ECMA-262's Number::toString writes it,
//! as RFC 8785 writes a number (§ 3.2.2.3; Protocol's
//! `json/number-cases.json`). A whole number below 10^21 in magnitude is its
//! digits (`3`, `123456789012345680000`), a number of at least 10^-6 and
//! below 10^21 a decimal (`0.5`, `0.000001`), any other written with an
//! exponent (`1e+21`, `1e-7`), each in the fewest digits that read back as
//! its double, and `-0` as `0`. Every generated field that holds a number is
//! serialized by `write`, and every payload the HTTP transport emits is
//! written by `to_vec`.

use serde::{Serialize, Serializer};
use std::io;

/// The text ECMA-262's Number::toString writes for `number`, a finite
/// double: its shortest round-trip digits d1..dk, and the n that makes it
/// 0.d1..dk × 10^n, laid out as the module says by n.
fn written(number: f64) -> String {
    if number == 0.0 {
        return "0".to_owned();
    }
    let (digits, exponent) = nearest_shortest(number.abs());
    let n = exponent + 1;
    let k = digits.len() as i32;
    let laid_out = if k <= n && n <= 21 {
        format!("{digits}{}", "0".repeat((n - k) as usize))
    } else if 0 < n && n <= 21 {
        let (whole, fraction) = digits.split_at(n as usize);
        format!("{whole}.{fraction}")
    } else if -6 < n && n <= 0 {
        format!("0.{}{digits}", "0".repeat(n.unsigned_abs() as usize))
    } else {
        let (first, rest) = digits.split_at(1);
        let point = if rest.is_empty() { "" } else { "." };
        let sign = if exponent < 0 { '-' } else { '+' };
        format!("{first}{point}{rest}e{sign}{}", exponent.unsigned_abs())
    };
    if number < 0.0 {
        format!("-{laid_out}")
    } else {
        laid_out
    }
}

/// `text`, a number Rust writes with an exponent, as its digits and the
/// power of ten of its first.
fn digits_and_exponent(text: &str) -> (String, i32) {
    let (mantissa, exponent) = text
        .split_once('e')
        .unwrap_or_else(|| panic!("{text} is written with an exponent"));
    let exponent = exponent
        .parse()
        .unwrap_or_else(|error| panic!("the exponent of {text}: {error}"));
    (mantissa.replace('.', ""), exponent)
}

/// The digits of `number`, a positive finite double, as ECMA-262 chooses
/// them, and the power of ten of the first: as few as read back as `number`,
/// which Rust's shortest form counts, and of those the nearest to it, the
/// even one where two are as near. Rust's shortest form can be the other of
/// two as near (1424953923781206.25 is written 1424953923781206.3), so the
/// digits are `number`'s exact value rounded at the shortest form's last
/// digit.
fn nearest_shortest(number: f64) -> (String, i32) {
    let (shortest, exponent) = digits_and_exponent(&format!("{number:e}"));
    let last = exponent - (shortest.len() as i32 - 1);
    // Enough of the exact value past the last digit to round it; a tail that
    // reads as half exactly is read to the end of the exact value.
    let exact = |past: usize| {
        let (digits, first) = digits_and_exponent(&format!(
            "{number:.precision$e}",
            precision = shortest.len() - 1 + past
        ));
        let kept = (first - last + 1) as usize;
        let (head, tail) = digits.split_at(kept);
        (head.to_owned(), tail.to_owned(), first)
    };
    let (mut head, mut tail, mut first) = exact(40);
    let half = |tail: &str| tail.starts_with('5') && tail[1..].bytes().all(|d| d == b'0');
    if half(&tail) {
        (head, tail, first) = exact(1100);
    }
    let up = match tail.as_bytes().first() {
        Some(b'5') if half(&tail) => head.as_bytes().last().is_some_and(|d| (d - b'0') % 2 == 1),
        Some(d) => *d >= b'5',
        None => false,
    };
    // No digit is kept where the exact value is below the shortest form's
    // first power of ten (1e23's double is 99999999999999991611392).
    let mut value: u64 = if head.is_empty() {
        0
    } else {
        head.parse()
            .unwrap_or_else(|error| panic!("the digits {head}: {error}"))
    };
    if up {
        value += 1;
    }
    let rounded = value.to_string();
    first += rounded.len() as i32 - head.len() as i32;
    (rounded.trim_end_matches('0').to_owned(), first)
}

/// serde_json's compact JSON, each float in it written as `written` writes
/// it.
struct Ecma262;

impl serde_json::ser::Formatter for Ecma262 {
    fn write_f64<W>(&mut self, writer: &mut W, value: f64) -> io::Result<()>
    where
        W: ?Sized + io::Write,
    {
        writer.write_all(written(value).as_bytes())
    }
}

/// `value` as JSON text, each number in it written as every Xynolog SDK
/// writes one: what the HTTP transport sends a payload as.
pub fn to_vec<T: Serialize + ?Sized>(value: &T) -> serde_json::Result<Vec<u8>> {
    let mut text = Vec::new();
    let mut writer = serde_json::Serializer::with_formatter(&mut text, Ecma262);
    value.serialize(&mut writer)?;
    Ok(text)
}

/// What holds numbers: one, one or none, or a list.
pub(crate) trait JsonNumber {
    fn write<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error>;
}

/// A number is serialized as the JSON number its text reads as: an integer
/// where that text is one a `u64` or an `i64` holds, so a payload written to
/// a `serde_json::Value` is the value its text reads back as, and any other
/// as the double, whose text `to_vec` writes. A number no JSON number is (an
/// infinity, NaN) is serialized as the double, as serde_json serializes one.
impl JsonNumber for f64 {
    fn write<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        if !self.is_finite() {
            return serializer.serialize_f64(*self);
        }
        let text = written(*self);
        if let Ok(whole) = text.parse::<u64>() {
            serializer.serialize_u64(whole)
        } else if let Ok(whole) = text.parse::<i64>() {
            serializer.serialize_i64(whole)
        } else {
            serializer.serialize_f64(*self)
        }
    }
}

impl<T: JsonNumber> JsonNumber for Option<T> {
    fn write<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        match self {
            Some(held) => serializer.serialize_some(&Held(held)),
            None => serializer.serialize_none(),
        }
    }
}

impl<T: JsonNumber> JsonNumber for Vec<T> {
    fn write<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        serializer.collect_seq(self.iter().map(Held))
    }
}

/// A value held inside another, serialized by its `JsonNumber`.
struct Held<'a, T>(&'a T);

impl<T: JsonNumber> Serialize for Held<'_, T> {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        self.0.write(serializer)
    }
}

/// `value` serialized as every Xynolog SDK serializes the numbers it holds:
/// the `serialize_with` of every generated field that holds one.
pub(crate) fn write<T: JsonNumber, S: Serializer>(
    value: &T,
    serializer: S,
) -> Result<S::Ok, S::Error> {
    value.write(serializer)
}

#[cfg(test)]
mod tests {
    use crate::types::JobProgress;
    use serde_json::{Value, json};

    /// A `JobProgress` of `percentage` as the HTTP transport writes it.
    fn percentage(percentage: f64) -> String {
        let progress = JobProgress::new(percentage);
        let text = super::to_vec(&progress).expect("written");
        String::from_utf8(text).expect("JSON is UTF-8")
    }

    #[test]
    fn a_number_is_written_as_ecma_262_writes_its_double() {
        assert_eq!(percentage(3.0), r#"{"percentage":3}"#);
        assert_eq!(percentage(-0.0), r#"{"percentage":0}"#);
        assert_eq!(percentage(0.5), r#"{"percentage":0.5}"#);
        assert_eq!(percentage(1e-6), r#"{"percentage":0.000001}"#);
        assert_eq!(percentage(1e-7), r#"{"percentage":1e-7}"#);
        assert_eq!(percentage(1e21), r#"{"percentage":1e+21}"#);
        assert_eq!(
            percentage(1.2345678901234568e20),
            r#"{"percentage":123456789012345680000}"#
        );
        assert_eq!(
            percentage(2f64.powi(63)),
            r#"{"percentage":9223372036854776000}"#
        );
    }

    #[test]
    fn a_number_serialized_to_a_value_is_the_value_its_text_reads_as() {
        let numbers = [3.0, -4.0, 0.5, 1e-6, 2f64.powi(63), 1.2345678901234568e20];
        for number in numbers {
            let progress = JobProgress::new(number);
            let value = serde_json::to_value(&progress).expect("serialized");
            let text = super::to_vec(&progress).expect("written");
            let read: Value = serde_json::from_slice(&text).expect("read");
            assert_eq!(value, read, "{number}");
        }
        let progress = serde_json::to_value(JobProgress::new(40.0)).expect("serialized");
        assert_eq!(progress, json!({ "percentage": 40 }));
    }
}
