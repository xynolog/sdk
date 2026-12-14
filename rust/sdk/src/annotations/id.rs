//! The id of an annotation a worker makes.
//!
//! The id is not minted: it is worked out from what the annotation is, so a
//! worker that makes the same annotation again (a job retried, a unit
//! resumed, another worker taking the job over) gives it the same id, and
//! writing it a second time changes nothing. Nothing else goes into it: not
//! when the annotation was made, not what made it, not the job it was made
//! for. protocol/specs/src/annotations/id-cases.json holds the rule, for this and for
//! every other implementation.

use crate::types::{AnnotationBodies, AnnotationId, Motivation, ResourceId};
use base64::Engine as _;
use base64::engine::general_purpose::URL_SAFE_NO_PAD;
use ring::digest::{SHA256, digest};
use serde_json::{Number, Value, json};

/// How many base64url digits of the digest an id is.
const DIGITS: usize = 21;

/// The greatest magnitude of a whole number a body may hold: 2^53.
const GREATEST_WHOLE: u64 = 1 << 53;

/// A number an annotation's body may not hold: the annotation is not built,
/// and has no id.
#[derive(Debug)]
enum Unwritable {
    /// A whole number past 2^53 in magnitude.
    PastTwoToThe53(Number),
    /// A number that is not whole, which the rule states no way to write.
    NotWhole(Number),
}

impl std::fmt::Display for Unwritable {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            Unwritable::PastTwoToThe53(number) => write!(
                f,
                "the body holds {number}, a whole number past 2^53 in magnitude, and an annotation whose body holds one has no id"
            ),
            Unwritable::NotWhole(number) => write!(
                f,
                "the body holds {number}, a number that is not whole, and the rule of an annotation's id states how no other is written"
            ),
        }
    }
}

/// A string as canonical JSON writes it: between double quotes, a double
/// quote and a backslash each after a backslash, the five characters with a
/// short escape as it, every other character below U+0020 as `\u` and four
/// hexadecimal digits in lower case, and every other character as itself.
fn write_string(string: &str, into: &mut String) {
    into.push('"');
    for character in string.chars() {
        match character {
            '"' => into.push_str("\\\""),
            '\\' => into.push_str("\\\\"),
            '\u{8}' => into.push_str("\\b"),
            '\t' => into.push_str("\\t"),
            '\n' => into.push_str("\\n"),
            '\u{c}' => into.push_str("\\f"),
            '\r' => into.push_str("\\r"),
            below if below < '\u{20}' => into.push_str(&format!("\\u{:04x}", u32::from(below))),
            itself => into.push(itself),
        }
    }
    into.push('"');
}

/// A number as canonical JSON writes it. A whole number is taken at the
/// value it holds, never as the double nearest it, and is its decimal digits
/// (`9007199254740992.0` is `9007199254740992`); one past 2^53 in magnitude
/// is refused, whether it is held as an integer or as a double. A number
/// that is not whole is refused: the rule states how no other is written.
fn write_number(number: &Number, into: &mut String) -> Result<(), Unwritable> {
    let past = || Unwritable::PastTwoToThe53(number.clone());
    if let Some(whole) = number.as_u64() {
        if whole > GREATEST_WHOLE {
            return Err(past());
        }
        into.push_str(&whole.to_string());
    } else if let Some(whole) = number.as_i64() {
        if whole.unsigned_abs() > GREATEST_WHOLE {
            return Err(past());
        }
        into.push_str(&whole.to_string());
    } else {
        match number.as_f64() {
            Some(double) if double.fract() == 0.0 => {
                if double.abs() > GREATEST_WHOLE as f64 {
                    return Err(past());
                }
                // Within 2^53 a whole double is an i64 exactly.
                into.push_str(&(double as i64).to_string());
            }
            _ => return Err(Unwritable::NotWhole(number.clone())),
        }
    }
    Ok(())
}

/// A value as canonical JSON writes it: no white space between tokens, an
/// object's members in the order of their names by code point at every
/// depth, an array's items in the order they have.
fn write(value: &Value, into: &mut String) -> Result<(), Unwritable> {
    match value {
        Value::Null => into.push_str("null"),
        Value::Bool(true) => into.push_str("true"),
        Value::Bool(false) => into.push_str("false"),
        Value::Number(number) => write_number(number, into)?,
        Value::String(string) => write_string(string, into),
        Value::Array(items) => {
            into.push('[');
            for (nth, item) in items.iter().enumerate() {
                if nth > 0 {
                    into.push(',');
                }
                write(item, into)?;
            }
            into.push(']');
        }
        Value::Object(members) => {
            // A `str` is ordered by its UTF-8 bytes, which is the order of
            // its code points.
            let mut members: Vec<(&String, &Value)> = members.iter().collect();
            members.sort_unstable_by_key(|(name, _)| *name);
            into.push('{');
            for (nth, (name, member)) in members.into_iter().enumerate() {
                if nth > 0 {
                    into.push(',');
                }
                write_string(name, into);
                into.push(':');
                write(member, into)?;
            }
            into.push('}');
        }
    }
    Ok(())
}

/// The id of what an annotation is, each part as the wire writes it: the
/// first 21 base64url digits of the SHA-256 of its canonical JSON, the
/// `body` left out when the annotation has none. A body that holds a whole
/// number past 2^53 in magnitude, or a number that is not whole, is refused.
fn derived_id(
    resource_id: &str,
    motivation: &str,
    anchor: &str,
    body: Option<&Value>,
) -> Result<String, Unwritable> {
    let mut what = json!({ "resourceId": resource_id, "motivation": motivation, "anchor": anchor });
    if let Some(body) = body {
        what["body"] = body.clone();
    }
    let mut canonical = String::new();
    write(&what, &mut canonical)?;
    let mut digits = URL_SAFE_NO_PAD.encode(digest(&SHA256, canonical.as_bytes()));
    digits.truncate(DIGITS);
    Ok(digits)
}

/// The id of the annotation of `motivation` at `anchor` on a resource,
/// saying `body`. The anchor is a string that says where on the resource the
/// annotation is, and is empty for an annotation of the resource as a whole.
pub(crate) fn annotation_id(
    resource_id: &ResourceId,
    motivation: Motivation,
    anchor: &str,
    body: Option<&AnnotationBodies>,
) -> AnnotationId {
    let body = body.map(|body| match serde_json::to_value(body) {
        Ok(written) => written,
        Err(refused) => unreachable!("a body is written as JSON: {refused}"),
    });
    let digits = match derived_id(resource_id, motivation.as_str(), anchor, body.as_ref()) {
        Ok(digits) => digits,
        Err(refused) => unreachable!("a body of this crate's types holds no number: {refused}"),
    };
    match AnnotationId::new(digits) {
        Ok(id) => id,
        Err(refused) => unreachable!("21 base64url digits are an annotation's id: {refused}"),
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::protocol_data::AnnotationsIdCasesCasesItem;

    #[test]
    fn every_annotation_of_the_table_has_the_id_the_table_says_or_is_refused() {
        let table = crate::protocol_data::annotations_id_cases(&crate::protocol::root())
            .expect("the table reads as its type");
        // How many cases were refused, and how many were also given as this
        // crate's types: with a body, and with none.
        let (mut refused, mut with_a_body, mut with_none) = (0, 0, 0);
        for case in &table.cases {
            let case = match case {
                AnnotationsIdCasesCasesItem::Derived(case) => case,
                AnnotationsIdCasesCasesItem::Refused(case) => {
                    let why = &case.why;
                    assert!(
                        derived_id(
                            &case.resource_id,
                            case.motivation.as_str(),
                            &case.anchor,
                            Some(&case.body)
                        )
                        .is_err(),
                        "{why}: refused"
                    );
                    refused += 1;
                    continue;
                }
            };
            let why = &case.why;
            assert_eq!(
                derived_id(
                    &case.resource_id,
                    case.motivation.as_str(),
                    &case.anchor,
                    case.body.as_ref()
                )
                .unwrap_or_else(|refused| panic!("{why}: {refused}")),
                case.id,
                "{why}"
            );

            // A body is any JSON, and a builder is given one as this crate's
            // types. Where those state a case's body whole, the id made
            // from them is the case's too.
            let typed: Option<AnnotationBodies> = match &case.body {
                None => None,
                Some(body) => match serde_json::from_value(body.clone()) {
                    Ok(typed) if serde_json::to_value(&typed).ok().as_ref() == Some(body) => {
                        Some(typed)
                    }
                    _ => continue,
                },
            };
            let resource: ResourceId = case.resource_id.parse().expect("a resource's id");
            let motivation: Motivation =
                serde_json::from_value(Value::from(case.motivation.as_str()))
                    .expect("a motivation");
            assert_eq!(
                annotation_id(&resource, motivation, &case.anchor, typed.as_ref()),
                case.id.as_str(),
                "{why}: given as this crate's types"
            );
            match typed {
                Some(_) => with_a_body += 1,
                None => with_none += 1,
            }
        }
        assert!(refused > 0 && with_a_body > 0 && with_none > 0);
    }

    /// The id of a body that holds `n` among its members, or its refusal.
    fn id_holding(n: Value) -> Result<String, Unwritable> {
        let body = json!({ "type": "TextualBody", "value": "seven", "n": [{ "n": n }] });
        derived_id("res-1", "commenting", "0:12:Ada Lovelace", Some(&body))
    }

    #[test]
    fn a_whole_number_a_caller_gives_is_taken_at_the_value_it_holds() {
        for past in [
            json!(GREATEST_WHOLE + 1),
            json!(-((GREATEST_WHOLE + 1) as i64)),
            json!(u64::MAX),
            json!(i64::MIN),
            json!(9007199254740994.0),
            json!(-9007199254740994.0),
            json!(1e21),
        ] {
            assert!(
                matches!(id_holding(past.clone()), Err(Unwritable::PastTwoToThe53(_))),
                "{past} is refused"
            );
        }
        for (double, integer) in [
            (json!(9007199254740992.0), json!(GREATEST_WHOLE)),
            (json!(-9007199254740992.0), json!(-(GREATEST_WHOLE as i64))),
            (json!(-0.0), json!(0)),
            (json!(7.0), json!(7)),
        ] {
            assert_eq!(
                id_holding(double.clone()).expect("within 2^53"),
                id_holding(integer.clone()).expect("within 2^53"),
                "{double} is {integer}"
            );
        }
    }

    #[test]
    fn a_number_that_is_not_whole_is_refused() {
        for not_whole in [json!(1.5), json!(-0.5), json!(f64::MIN_POSITIVE)] {
            assert!(
                matches!(id_holding(not_whole.clone()), Err(Unwritable::NotWhole(_))),
                "{not_whole} is refused"
            );
        }
    }
}
