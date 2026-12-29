//! A JSON `number` as every Xynolog SDK writes it, whatever text it was read
//! as: the double it holds, written as ECMA-262's Number::toString writes it,
//! as RFC 8785 writes a number (§ 3.2.2.3; Protocol's
//! `json/number-cases.json`). A whole number below 10^21 in magnitude is its
//! digits (`3`, `123456789012345680000`), a number of at least 10^-6 and
//! below 10^21 a decimal (`0.5`, `0.000001`), any other written with an
//! exponent (`1e+21`, `1e-7`), each in the fewest digits that read back as
//! its double, and `-0` as `0`. A number a payload carries without reading
//! it, as an open extension carries a member it does not name, is written so
//! too: serde_json holds one read as an integer exactly, and one past 2^53 in
//! magnitude is written as the double nearest it (`9007199254740993` as
//! `9007199254740992`). Every generated field that holds a number is
//! serialized by `write`, and every JSON text the SDK writes that holds a
//! number of its own is written by `to_string`. A NaN or an infinity has no
//! JSON text, so writing one is an error (§ 3.2.2.3), never a `null`.

use serde::ser::{
    self, SerializeMap, SerializeSeq, SerializeStruct, SerializeStructVariant, SerializeTuple,
    SerializeTupleStruct, SerializeTupleVariant,
};
use serde::{Serialize, Serializer};
use serde_json::Value;
use serde_json::ser::{Formatter, PrettyFormatter};
use std::fmt::Display;
use std::io;

/// The text ECMA-262's Number::toString writes for `number`, a finite
/// double.
fn written(number: f64) -> String {
    laid_out(number, |digits, n| {
        if -6 < n && n <= 21 {
            return with_no_exponent(digits, n);
        }
        let (first, rest) = digits.split_at(1);
        let point = if rest.is_empty() { "" } else { "." };
        let sign = if n < 1 { '-' } else { '+' };
        format!("{first}{point}{rest}e{sign}{}", (n - 1).unsigned_abs())
    })
}

/// `number`, a finite double, in the digits a payload writes it in, and never
/// with an exponent: what a fragment's `viewrect` holds, which has no form for
/// one.
pub(crate) fn decimal(number: f64) -> String {
    laid_out(number, with_no_exponent)
}

/// `number`, a finite double, as `layout` lays out its shortest round-trip
/// digits d1..dk and the n that makes it 0.d1..dk × 10^n. Zero has none, and
/// is `0`.
fn laid_out(number: f64, layout: impl FnOnce(&str, i32) -> String) -> String {
    if number == 0.0 {
        return "0".to_owned();
    }
    let (digits, exponent) = nearest_shortest(number.abs());
    let sign = if number < 0.0 { "-" } else { "" };
    format!("{sign}{}", layout(&digits, exponent + 1))
}

/// 0.d1..dk × 10^n as its digits, with zeros before them or after them as far
/// as the point.
fn with_no_exponent(digits: &str, n: i32) -> String {
    let k = digits.len() as i32;
    if k <= n {
        format!("{digits}{}", "0".repeat((n - k) as usize))
    } else if 0 < n {
        let (whole, fraction) = digits.split_at(n as usize);
        format!("{whole}.{fraction}")
    } else {
        format!("0.{}{digits}", "0".repeat(n.unsigned_abs() as usize))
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
/// and of those the nearest to it, the even one where two are as near.
fn nearest_shortest(number: f64) -> (String, i32) {
    // Rust's shortest form is as few digits as read back, and can be the other
    // of two as near (1424953923781206.25 is written 1424953923781206.3).
    // Rounded to that many digits, a number is the nearest, or the even one.
    let shortest = format!("{number:e}");
    let (digits, _) = digits_and_exponent(&shortest);
    let nearest = format!("{number:.precision$e}", precision = digits.len() - 1);
    // Below a power of two the doubles are twice as close as above it, so the
    // nearest can read back as the one below (5.960464477539062e-8, for 2^-24).
    // The shortest form, just above, is then the only one that reads back.
    digits_and_exponent(if nearest.parse() == Ok(number) {
        &nearest
    } else {
        &shortest
    })
}

/// The largest magnitude up to which every integer is a double.
const EXACT: u64 = 1 << 53;

/// The text the rule writes for an integer of `magnitude`, negative where
/// `negative`: its digits up to 2^53, and past it the double nearest it as
/// `written` writes that double.
fn written_whole(negative: bool, magnitude: u64) -> String {
    let sign = if negative { "-" } else { "" };
    if magnitude <= EXACT {
        format!("{sign}{magnitude}")
    } else {
        format!("{sign}{}", written(magnitude as f64))
    }
}

/// serde_json's compact JSON, each number in it written as `written` writes
/// its double: an integer serde_json holds exactly as `written_whole` writes
/// it.
struct Ecma262;

impl Formatter for Ecma262 {
    fn write_i64<W>(&mut self, writer: &mut W, value: i64) -> io::Result<()>
    where
        W: ?Sized + io::Write,
    {
        writer.write_all(written_whole(value < 0, value.unsigned_abs()).as_bytes())
    }

    fn write_u64<W>(&mut self, writer: &mut W, value: u64) -> io::Result<()>
    where
        W: ?Sized + io::Write,
    {
        writer.write_all(written_whole(false, value).as_bytes())
    }

    fn write_f64<W>(&mut self, writer: &mut W, value: f64) -> io::Result<()>
    where
        W: ?Sized + io::Write,
    {
        writer.write_all(written(value).as_bytes())
    }
}

/// serde_json's JSON indented by two spaces, each number in it written as
/// `Ecma262` writes it.
struct Indented(PrettyFormatter<'static>);

impl Formatter for Indented {
    fn write_i64<W>(&mut self, writer: &mut W, value: i64) -> io::Result<()>
    where
        W: ?Sized + io::Write,
    {
        Ecma262.write_i64(writer, value)
    }

    fn write_u64<W>(&mut self, writer: &mut W, value: u64) -> io::Result<()>
    where
        W: ?Sized + io::Write,
    {
        Ecma262.write_u64(writer, value)
    }

    fn write_f64<W>(&mut self, writer: &mut W, value: f64) -> io::Result<()>
    where
        W: ?Sized + io::Write,
    {
        Ecma262.write_f64(writer, value)
    }

    fn begin_array<W>(&mut self, writer: &mut W) -> io::Result<()>
    where
        W: ?Sized + io::Write,
    {
        self.0.begin_array(writer)
    }

    fn end_array<W>(&mut self, writer: &mut W) -> io::Result<()>
    where
        W: ?Sized + io::Write,
    {
        self.0.end_array(writer)
    }

    fn begin_array_value<W>(&mut self, writer: &mut W, first: bool) -> io::Result<()>
    where
        W: ?Sized + io::Write,
    {
        self.0.begin_array_value(writer, first)
    }

    fn end_array_value<W>(&mut self, writer: &mut W) -> io::Result<()>
    where
        W: ?Sized + io::Write,
    {
        self.0.end_array_value(writer)
    }

    fn begin_object<W>(&mut self, writer: &mut W) -> io::Result<()>
    where
        W: ?Sized + io::Write,
    {
        self.0.begin_object(writer)
    }

    fn end_object<W>(&mut self, writer: &mut W) -> io::Result<()>
    where
        W: ?Sized + io::Write,
    {
        self.0.end_object(writer)
    }

    fn begin_object_key<W>(&mut self, writer: &mut W, first: bool) -> io::Result<()>
    where
        W: ?Sized + io::Write,
    {
        self.0.begin_object_key(writer, first)
    }

    fn begin_object_value<W>(&mut self, writer: &mut W) -> io::Result<()>
    where
        W: ?Sized + io::Write,
    {
        self.0.begin_object_value(writer)
    }

    fn end_object_value<W>(&mut self, writer: &mut W) -> io::Result<()>
    where
        W: ?Sized + io::Write,
    {
        self.0.end_object_value(writer)
    }
}

/// `value` as JSON text laid out by `formatter`, refusing a NaN or an
/// infinity.
fn written_by<T: Serialize + ?Sized>(
    value: &T,
    formatter: impl Formatter,
) -> serde_json::Result<String> {
    let mut text = Vec::new();
    let mut writer = serde_json::Serializer::with_formatter(&mut text, formatter);
    Finite(value).serialize(&mut writer)?;
    match String::from_utf8(text) {
        Ok(text) => Ok(text),
        Err(refused) => unreachable!("serde_json writes UTF-8: {refused}"),
    }
}

/// `value` as JSON text, each number in it written as every Xynolog SDK
/// writes one: what the HTTP transport sends a payload and an upload's
/// fields as, a bus log line shows, a cache, a session's knowledge bases,
/// open resources and pending sign-in are stored as, and a conformance
/// driver says. A value that holds a NaN or an infinity is refused.
pub fn to_string<T: Serialize + ?Sized>(value: &T) -> serde_json::Result<String> {
    written_by(value, Ecma262)
}

/// `to_string`'s text indented by two spaces, each member and each item on
/// a line of its own, a member written `"key": value`: the layout every
/// Xynolog SDK writes the sign-in store in.
pub(crate) fn to_string_indented<T: Serialize + ?Sized>(value: &T) -> serde_json::Result<String> {
    written_by(value, Indented(PrettyFormatter::new()))
}

/// `value` as a JSON value: what an emit makes its payload of, and a cache
/// stores each key and value as. A value that holds a NaN or an infinity is
/// refused, where serde_json makes the number `null`.
pub(crate) fn to_value<T: Serialize + ?Sized>(value: &T) -> serde_json::Result<Value> {
    serde_json::to_value(Finite(value))
}

/// The refusal of `number`, a NaN or an infinity.
fn no_json_number<E: ser::Error>(number: impl Display) -> E {
    E::custom(format_args!(
        "{number} is no JSON number: JSON has no text for a NaN or an infinity (RFC 8785 § 3.2.2.3)"
    ))
}

/// `value` serialized by `Refusing`.
struct Finite<'a, T: ?Sized>(&'a T);

impl<T: Serialize + ?Sized> Serialize for Finite<'_, T> {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        self.0.serialize(Refusing(serializer))
    }
}

/// A serializer that refuses a NaN or an infinity, at any depth, and is the
/// serializer it holds in every other respect. serde_json's own writes one
/// as `null`.
struct Refusing<S>(S);

impl<S: Serializer> Serializer for Refusing<S> {
    type Ok = S::Ok;
    type Error = S::Error;
    type SerializeSeq = Refusing<S::SerializeSeq>;
    type SerializeTuple = Refusing<S::SerializeTuple>;
    type SerializeTupleStruct = Refusing<S::SerializeTupleStruct>;
    type SerializeTupleVariant = Refusing<S::SerializeTupleVariant>;
    type SerializeMap = Refusing<S::SerializeMap>;
    type SerializeStruct = Refusing<S::SerializeStruct>;
    type SerializeStructVariant = Refusing<S::SerializeStructVariant>;

    fn serialize_f32(self, v: f32) -> Result<S::Ok, S::Error> {
        if v.is_finite() {
            self.0.serialize_f32(v)
        } else {
            Err(no_json_number(v))
        }
    }

    fn serialize_f64(self, v: f64) -> Result<S::Ok, S::Error> {
        if v.is_finite() {
            self.0.serialize_f64(v)
        } else {
            Err(no_json_number(v))
        }
    }

    fn serialize_bool(self, v: bool) -> Result<S::Ok, S::Error> {
        self.0.serialize_bool(v)
    }

    fn serialize_i8(self, v: i8) -> Result<S::Ok, S::Error> {
        self.0.serialize_i8(v)
    }

    fn serialize_i16(self, v: i16) -> Result<S::Ok, S::Error> {
        self.0.serialize_i16(v)
    }

    fn serialize_i32(self, v: i32) -> Result<S::Ok, S::Error> {
        self.0.serialize_i32(v)
    }

    fn serialize_i64(self, v: i64) -> Result<S::Ok, S::Error> {
        self.0.serialize_i64(v)
    }

    fn serialize_i128(self, v: i128) -> Result<S::Ok, S::Error> {
        self.0.serialize_i128(v)
    }

    fn serialize_u8(self, v: u8) -> Result<S::Ok, S::Error> {
        self.0.serialize_u8(v)
    }

    fn serialize_u16(self, v: u16) -> Result<S::Ok, S::Error> {
        self.0.serialize_u16(v)
    }

    fn serialize_u32(self, v: u32) -> Result<S::Ok, S::Error> {
        self.0.serialize_u32(v)
    }

    fn serialize_u64(self, v: u64) -> Result<S::Ok, S::Error> {
        self.0.serialize_u64(v)
    }

    fn serialize_u128(self, v: u128) -> Result<S::Ok, S::Error> {
        self.0.serialize_u128(v)
    }

    fn serialize_char(self, v: char) -> Result<S::Ok, S::Error> {
        self.0.serialize_char(v)
    }

    fn serialize_str(self, v: &str) -> Result<S::Ok, S::Error> {
        self.0.serialize_str(v)
    }

    fn serialize_bytes(self, v: &[u8]) -> Result<S::Ok, S::Error> {
        self.0.serialize_bytes(v)
    }

    fn serialize_none(self) -> Result<S::Ok, S::Error> {
        self.0.serialize_none()
    }

    fn serialize_some<T: Serialize + ?Sized>(self, value: &T) -> Result<S::Ok, S::Error> {
        self.0.serialize_some(&Finite(value))
    }

    fn serialize_unit(self) -> Result<S::Ok, S::Error> {
        self.0.serialize_unit()
    }

    fn serialize_unit_struct(self, name: &'static str) -> Result<S::Ok, S::Error> {
        self.0.serialize_unit_struct(name)
    }

    fn serialize_unit_variant(
        self,
        name: &'static str,
        variant_index: u32,
        variant: &'static str,
    ) -> Result<S::Ok, S::Error> {
        self.0.serialize_unit_variant(name, variant_index, variant)
    }

    fn serialize_newtype_struct<T: Serialize + ?Sized>(
        self,
        name: &'static str,
        value: &T,
    ) -> Result<S::Ok, S::Error> {
        self.0.serialize_newtype_struct(name, &Finite(value))
    }

    fn serialize_newtype_variant<T: Serialize + ?Sized>(
        self,
        name: &'static str,
        variant_index: u32,
        variant: &'static str,
        value: &T,
    ) -> Result<S::Ok, S::Error> {
        self.0
            .serialize_newtype_variant(name, variant_index, variant, &Finite(value))
    }

    fn serialize_seq(self, len: Option<usize>) -> Result<Self::SerializeSeq, S::Error> {
        self.0.serialize_seq(len).map(Refusing)
    }

    fn serialize_tuple(self, len: usize) -> Result<Self::SerializeTuple, S::Error> {
        self.0.serialize_tuple(len).map(Refusing)
    }

    fn serialize_tuple_struct(
        self,
        name: &'static str,
        len: usize,
    ) -> Result<Self::SerializeTupleStruct, S::Error> {
        self.0.serialize_tuple_struct(name, len).map(Refusing)
    }

    fn serialize_tuple_variant(
        self,
        name: &'static str,
        variant_index: u32,
        variant: &'static str,
        len: usize,
    ) -> Result<Self::SerializeTupleVariant, S::Error> {
        self.0
            .serialize_tuple_variant(name, variant_index, variant, len)
            .map(Refusing)
    }

    fn serialize_map(self, len: Option<usize>) -> Result<Self::SerializeMap, S::Error> {
        self.0.serialize_map(len).map(Refusing)
    }

    fn serialize_struct(
        self,
        name: &'static str,
        len: usize,
    ) -> Result<Self::SerializeStruct, S::Error> {
        self.0.serialize_struct(name, len).map(Refusing)
    }

    fn serialize_struct_variant(
        self,
        name: &'static str,
        variant_index: u32,
        variant: &'static str,
        len: usize,
    ) -> Result<Self::SerializeStructVariant, S::Error> {
        self.0
            .serialize_struct_variant(name, variant_index, variant, len)
            .map(Refusing)
    }

    fn is_human_readable(&self) -> bool {
        self.0.is_human_readable()
    }
}

impl<S: SerializeSeq> SerializeSeq for Refusing<S> {
    type Ok = S::Ok;
    type Error = S::Error;

    fn serialize_element<T: Serialize + ?Sized>(&mut self, value: &T) -> Result<(), S::Error> {
        self.0.serialize_element(&Finite(value))
    }

    fn end(self) -> Result<S::Ok, S::Error> {
        self.0.end()
    }
}

impl<S: SerializeTuple> SerializeTuple for Refusing<S> {
    type Ok = S::Ok;
    type Error = S::Error;

    fn serialize_element<T: Serialize + ?Sized>(&mut self, value: &T) -> Result<(), S::Error> {
        self.0.serialize_element(&Finite(value))
    }

    fn end(self) -> Result<S::Ok, S::Error> {
        self.0.end()
    }
}

impl<S: SerializeTupleStruct> SerializeTupleStruct for Refusing<S> {
    type Ok = S::Ok;
    type Error = S::Error;

    fn serialize_field<T: Serialize + ?Sized>(&mut self, value: &T) -> Result<(), S::Error> {
        self.0.serialize_field(&Finite(value))
    }

    fn end(self) -> Result<S::Ok, S::Error> {
        self.0.end()
    }
}

impl<S: SerializeTupleVariant> SerializeTupleVariant for Refusing<S> {
    type Ok = S::Ok;
    type Error = S::Error;

    fn serialize_field<T: Serialize + ?Sized>(&mut self, value: &T) -> Result<(), S::Error> {
        self.0.serialize_field(&Finite(value))
    }

    fn end(self) -> Result<S::Ok, S::Error> {
        self.0.end()
    }
}

impl<S: SerializeMap> SerializeMap for Refusing<S> {
    type Ok = S::Ok;
    type Error = S::Error;

    fn serialize_key<T: Serialize + ?Sized>(&mut self, key: &T) -> Result<(), S::Error> {
        self.0.serialize_key(&Finite(key))
    }

    fn serialize_value<T: Serialize + ?Sized>(&mut self, value: &T) -> Result<(), S::Error> {
        self.0.serialize_value(&Finite(value))
    }

    fn end(self) -> Result<S::Ok, S::Error> {
        self.0.end()
    }
}

impl<S: SerializeStruct> SerializeStruct for Refusing<S> {
    type Ok = S::Ok;
    type Error = S::Error;

    fn serialize_field<T: Serialize + ?Sized>(
        &mut self,
        key: &'static str,
        value: &T,
    ) -> Result<(), S::Error> {
        self.0.serialize_field(key, &Finite(value))
    }

    fn skip_field(&mut self, key: &'static str) -> Result<(), S::Error> {
        self.0.skip_field(key)
    }

    fn end(self) -> Result<S::Ok, S::Error> {
        self.0.end()
    }
}

impl<S: SerializeStructVariant> SerializeStructVariant for Refusing<S> {
    type Ok = S::Ok;
    type Error = S::Error;

    fn serialize_field<T: Serialize + ?Sized>(
        &mut self,
        key: &'static str,
        value: &T,
    ) -> Result<(), S::Error> {
        self.0.serialize_field(key, &Finite(value))
    }

    fn skip_field(&mut self, key: &'static str) -> Result<(), S::Error> {
        self.0.skip_field(key)
    }

    fn end(self) -> Result<S::Ok, S::Error> {
        self.0.end()
    }
}

/// What holds numbers: one, one or none, or a list.
pub(crate) trait JsonNumber {
    fn write<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error>;
}

/// A number is serialized as the JSON number its text reads as: an integer
/// where that text is one a `u64` or an `i64` holds, so a payload written to
/// a `serde_json::Value` is the value its text reads back as, and any other
/// as the double, whose text `to_string` writes. A number no JSON number is
/// (an infinity, NaN) is handed to the serializer as the double, which
/// `to_string` and `to_value` refuse.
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
    use crate::types::{Instrument, InstrumentSettingsValue, JobProgress};
    use serde::Serialize;
    use serde_json::{Value, json};

    /// A `JobProgress` of `percentage` as the HTTP transport writes it.
    fn percentage(percentage: f64) -> String {
        let progress = JobProgress::new(percentage);
        super::to_string(&progress).expect("written")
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

    /// Where the fewest digits that read back as a double are the hardest to
    /// find: the double below each is half as far from it as the one above.
    #[test]
    fn every_power_of_two_reads_back_as_itself() {
        let subnormal = (0..52).map(|bit| 1u64 << bit);
        let normal = (1..2047).map(|exponent| exponent << 52);
        for power in subnormal.chain(normal).map(f64::from_bits) {
            let text = super::written(power);
            assert_eq!(text.parse(), Ok(power), "{text}");
        }
        assert_eq!(
            percentage(2f64.powi(-24)),
            r#"{"percentage":5.960464477539063e-8}"#
        );
    }

    /// `holding`, serialized to a value: the value its text reads as.
    #[track_caller]
    fn value_of(holding: &impl Serialize) -> Value {
        let value = serde_json::to_value(holding).expect("serialized");
        let text = super::to_string(holding).expect("written");
        let read: Value = serde_json::from_str(&text).expect("read");
        assert_eq!(value, read, "{text}");
        value
    }

    /// The number a field holds, and the one a member of a union is.
    #[test]
    fn a_number_serialized_to_a_value_is_the_value_its_text_reads_as() {
        let set = |temperature| Instrument {
            settings: Some(
                [(
                    "temperature".to_owned(),
                    InstrumentSettingsValue::Number(temperature),
                )]
                .into(),
            ),
            ..Instrument::new("a model")
        };
        let numbers = [3.0, -4.0, 0.5, 1e-6, 2f64.powi(63), 1.2345678901234568e20];
        for number in numbers {
            value_of(&JobProgress::new(number));
            value_of(&set(number));
        }
        assert_eq!(
            value_of(&JobProgress::new(40.0)),
            json!({ "percentage": 40 })
        );
        assert_eq!(
            value_of(&set(-0.0))["settings"],
            json!({ "temperature": 0 })
        );
    }

    #[test]
    fn a_carried_integer_past_2_to_the_53_is_written_as_its_nearest_double() {
        let carried: Value = serde_json::from_str(
            r#"{"at":9007199254740992,"past":9007199254740993,"below":-9007199254740993,"most":18446744073709551615}"#,
        )
        .expect("read");
        assert_eq!(
            super::to_string(&carried).expect("written"),
            r#"{"at":9007199254740992,"below":-9007199254740992,"most":18446744073709552000,"past":9007199254740992}"#
        );
        assert_eq!(
            super::to_string_indented(&carried).expect("written"),
            "{\n  \"at\": 9007199254740992,\n  \"below\": -9007199254740992,\n  \"most\": 18446744073709552000,\n  \"past\": 9007199254740992\n}"
        );
    }
}
