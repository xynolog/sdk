//! A JSON `number` as every Xynolog SDK writes it: a whole one whose
//! magnitude is below 2^53 as its digits with no point (`3`, `0`, `-4`; `-0.0`
//! is `0`), any other as serde_json writes an `f64` (`0.5`, `91.5`). Every
//! generated field that holds a number is written by `write`.

use serde::{Serialize, Serializer};

/// The least magnitude an `f64` is not written as an integer at: 2^53, past
/// which not every whole number is an `f64`.
const INEXACT: f64 = 9_007_199_254_740_992.0;

/// What holds numbers: one, one or none, or a list.
pub(crate) trait JsonNumber {
    fn write<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error>;
}

impl JsonNumber for f64 {
    fn write<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        if self.fract() == 0.0 && self.abs() < INEXACT {
            serializer.serialize_i64(*self as i64)
        } else {
            serializer.serialize_f64(*self)
        }
    }
}

impl<T: JsonNumber> JsonNumber for Option<T> {
    fn write<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        match self {
            Some(held) => serializer.serialize_some(&Written(held)),
            None => serializer.serialize_none(),
        }
    }
}

impl<T: JsonNumber> JsonNumber for Vec<T> {
    fn write<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        serializer.collect_seq(self.iter().map(Written))
    }
}

/// A value held inside another, written by its `JsonNumber`.
struct Written<'a, T>(&'a T);

impl<T: JsonNumber> Serialize for Written<'_, T> {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        self.0.write(serializer)
    }
}

/// `value` written as every Xynolog SDK writes the numbers it holds: the
/// `serialize_with` of every generated field that holds one.
pub(crate) fn write<T: JsonNumber, S: Serializer>(
    value: &T,
    serializer: S,
) -> Result<S::Ok, S::Error> {
    value.write(serializer)
}

#[cfg(test)]
mod tests {
    use crate::types::JobProgress;

    /// A `JobProgress` of `percentage` as it is written.
    fn percentage(percentage: f64) -> String {
        let progress = JobProgress::new(percentage);
        serde_json::to_string(&progress).expect("written")
    }

    #[test]
    fn a_whole_number_below_2_to_the_53_is_written_as_an_integer_and_any_other_as_an_f64() {
        assert_eq!(percentage(3.0), r#"{"percentage":3}"#);
        assert_eq!(percentage(0.0), r#"{"percentage":0}"#);
        assert_eq!(percentage(-0.0), r#"{"percentage":0}"#);
        assert_eq!(percentage(-4.0), r#"{"percentage":-4}"#);
        assert_eq!(percentage(0.5), r#"{"percentage":0.5}"#);
        assert_eq!(
            percentage(9_007_199_254_740_991.0),
            r#"{"percentage":9007199254740991}"#
        );
        let inexact = 9_007_199_254_740_992_f64;
        let as_f64 = serde_json::to_string(&inexact).expect("written");
        let expected = format!(r#"{{"percentage":{as_f64}}}"#);
        assert_eq!(percentage(inexact), expected);
    }
}
