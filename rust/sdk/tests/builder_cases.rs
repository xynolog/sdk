//! The annotation a worker commits is one table,
//! protocol/specs/src/annotations/builder-cases.json, which every SDK runs: this
//! crate's `xynolog::annotations` builds, from each case, the annotation
//! TypeScript's and Python's builders build, or refuses the span as they do.

mod protocol;

use serde::de::DeserializeOwned;
use serde_json::Value;
use std::ops::RangeInclusive;
use std::time::{SystemTime, UNIX_EPOCH};
use xynolog::annotations::{Spanned, annotation_of_resource, annotation_of_span};
use xynolog::errors::SpanRefusal;
use xynolog::protocol_data::{
    self, AnnotationsBuilderCases, AnnotationsBuilderCasesCasesItem,
    AnnotationsBuilderCasesGenerator, AnnotationsBuilderCasesMotivation,
    AnnotationsBuilderCasesSpan,
};
use xynolog::types::{
    Agent, AnchoredText, Annotation, AnnotationBodies, Motivation, ResourceId, TextSpan,
};

fn table() -> AnnotationsBuilderCases {
    protocol_data::annotations_builder_cases(&protocol::root())
        .expect("the table reads as its type")
}

/// A member of a case that the table states as JSON, as the type a builder
/// takes it as.
fn given<T: DeserializeOwned>(why: &str, member: &str, stated: &Value) -> T {
    serde_json::from_value(stated.clone())
        .unwrap_or_else(|refused| panic!("{why}: its {member} does not decode: {refused}"))
}

/// A case's generator, as the agent a builder takes.
fn agent(generator: &AnnotationsBuilderCasesGenerator) -> Agent {
    serde_json::from_value(serde_json::to_value(generator).expect("the table's generator is JSON"))
        .expect("the table's generator is an agent")
}

/// A case's motivation, as the one a builder takes.
fn motivation(motivation: AnnotationsBuilderCasesMotivation) -> Motivation {
    serde_json::from_value(Value::from(motivation.as_str())).expect("a motivation")
}

/// A case's body, as the one a builder takes. One a case does not state is
/// none.
fn body(why: &str, stated: Option<&Value>) -> Option<AnnotationBodies> {
    stated.and_then(|body| given(why, "body", body))
}

/// A refused case's span. `None` where one of its offsets is no offset at
/// all: a span here holds whole numbers that are not below zero, so a
/// fraction and a number below zero are refused where the span would be made.
fn span(stated: &AnnotationsBuilderCasesSpan) -> Option<TextSpan> {
    let offset = |offset: f64| (offset >= 0.0 && offset.fract() == 0.0).then_some(offset as u64);
    Some(TextSpan {
        start: offset(stated.start)?,
        end: offset(stated.end)?,
        exact: stated.exact.clone(),
        prefix: stated.prefix.clone(),
        suffix: stated.suffix.clone(),
    })
}

/// What a span is built over: a text, or a PDF's anchored text as JSON.
enum Over<'a> {
    Text(&'a str),
    Anchored(&'a Value),
}

/// What a case asks of the builder, and the annotation it says is built, as
/// the wire writes it, or the name of the refusal it says is given.
struct Asked<'a> {
    why: &'a str,
    over: Over<'a>,
    resource_id: &'a str,
    generator: &'a AnnotationsBuilderCasesGenerator,
    motivation: AnnotationsBuilderCasesMotivation,
    span: Option<TextSpan>,
    body: Option<&'a Value>,
    built: Result<&'a Value, &'a str>,
}

fn asked(case: &AnnotationsBuilderCasesCasesItem) -> Asked<'_> {
    match case {
        AnnotationsBuilderCasesCasesItem::TextBuilt(case) => Asked {
            why: &case.why,
            over: Over::Text(&case.text),
            resource_id: &case.resource_id,
            generator: &case.generator,
            motivation: case.motivation,
            span: Some(given(&case.why, "span", &case.span)),
            body: case.body.as_ref(),
            built: Ok(&case.annotation),
        },
        AnnotationsBuilderCasesCasesItem::TextRefused(case) => Asked {
            why: &case.why,
            over: Over::Text(&case.text),
            resource_id: &case.resource_id,
            generator: &case.generator,
            motivation: case.motivation,
            span: span(&case.span),
            body: case.body.as_ref(),
            built: Err(&case.refused),
        },
        AnnotationsBuilderCasesCasesItem::PdfBuilt(case) => Asked {
            why: &case.why,
            over: Over::Anchored(&case.anchored),
            resource_id: &case.resource_id,
            generator: &case.generator,
            motivation: case.motivation,
            span: Some(given(&case.why, "span", &case.span)),
            body: case.body.as_ref(),
            built: Ok(&case.annotation),
        },
        AnnotationsBuilderCasesCasesItem::PdfRefused(case) => Asked {
            why: &case.why,
            over: Over::Anchored(&case.anchored),
            resource_id: &case.resource_id,
            generator: &case.generator,
            motivation: case.motivation,
            span: span(&case.span),
            body: case.body.as_ref(),
            built: Err(&case.refused),
        },
    }
}

/// A case's resource, as the id a builder takes.
fn resource(why: &str, resource_id: &str) -> ResourceId {
    resource_id
        .parse()
        .unwrap_or_else(|refused| panic!("{why}: its resourceId does not decode: {refused}"))
}

fn milliseconds(at: SystemTime) -> u64 {
    let since = at.duration_since(UNIX_EPOCH).expect("after 1970");
    u64::try_from(since.as_millis()).expect("a time of this age")
}

/// The milliseconds since 1970 that `written` says, where it is an RFC 3339
/// date-time in UTC to the millisecond, and `None` where it is not.
fn instant(written: &str) -> Option<u64> {
    let shaped = "dddd-dd-ddTdd:dd:dd.dddZ";
    let fits = written.len() == shaped.len()
        && shaped.bytes().zip(written.bytes()).all(|(shape, byte)| {
            if shape == b'd' {
                byte.is_ascii_digit()
            } else {
                shape == byte
            }
        });
    if !fits {
        return None;
    }
    let number = |from: usize, to: usize| written[from..to].parse::<u64>().ok();
    let (year, month, day) = (number(0, 4)?, number(5, 7)?, number(8, 10)?);
    let (hour, minute, second) = (number(11, 13)?, number(14, 16)?, number(17, 19)?);
    if !(1..=12).contains(&month) || !(1..=31).contains(&day) {
        return None;
    }
    if hour > 23 || minute > 59 || second > 59 {
        return None;
    }
    // The days from 1970-01-01 to a date of the proleptic Gregorian
    // calendar, by years that begin on a March 1st.
    let year = year.checked_sub(u64::from(month <= 2))?;
    let (era, year_of_era) = (year / 400, year % 400);
    let day_of_year = (153 * ((month + 9) % 12) + 2) / 5 + day - 1;
    let day_of_era = year_of_era * 365 + year_of_era / 4 - year_of_era / 100 + day_of_year;
    let days = (era * 146_097 + day_of_era).checked_sub(719_468)?;
    Some((days * 86_400 + hour * 3_600 + minute * 60 + second) * 1_000 + number(20, 23)?)
}

/// What `build` gives, and when it ran: not before the first of two
/// milliseconds, and not after the second.
fn timed<T>(build: impl FnOnce() -> T) -> (T, RangeInclusive<u64>) {
    let before = milliseconds(SystemTime::now());
    let built = build();
    (built, before..=milliseconds(SystemTime::now()))
}

/// An annotation as the wire writes it, less what the table says no case
/// can state: `created`, which is checked here to be the moment the
/// annotation was built, as an RFC 3339 date-time in UTC to the millisecond.
fn written(
    unstated: &[String],
    why: &str,
    annotation: &Annotation,
    built: &RangeInclusive<u64>,
) -> Value {
    let mut written = serde_json::to_value(annotation).expect("an annotation serializes");
    let members = written.as_object_mut().expect("an annotation is an object");
    for name in unstated {
        assert_eq!(name, "created", "the one member no case states");
        let created = members
            .remove(name)
            .unwrap_or_else(|| panic!("{why}: no {name}"));
        let at = created
            .as_str()
            .and_then(instant)
            .unwrap_or_else(|| panic!("{why}: {created} is no instant"));
        assert!(
            built.contains(&at),
            "{why}: created at {created}, which is not when it was built"
        );
    }
    written
}

/// A case of `cases`, built: the annotation as the wire writes it, or the
/// name of the refusal.
fn span_built(unstated: &[String], case: &Asked) -> Result<Value, String> {
    let why = case.why;
    let anchored: AnchoredText;
    let spanned = match case.over {
        Over::Text(text) => Spanned::Text(text),
        Over::Anchored(stated) => {
            anchored = given(why, "anchored", stated);
            Spanned::Pdf(&anchored)
        }
    };
    let resource = resource(why, case.resource_id);
    let generator = agent(case.generator);
    let Some(span) = &case.span else {
        // The refusal is the span type's, given before any builder is
        // called: it is the table's refusal of a span that is out of range.
        return Err(SpanRefusal::SpanOutOfRange.to_string());
    };
    let (annotation, built) = timed(|| {
        annotation_of_span(
            spanned,
            span,
            &resource,
            motivation(case.motivation),
            &generator,
            body(why, case.body),
        )
    });
    match annotation {
        Ok(annotation) => Ok(written(unstated, why, &annotation, &built)),
        Err(refusal) => Err(refusal.to_string()),
    }
}

#[test]
fn every_span_of_the_table_is_built_as_the_table_says_or_refused_as_it_says() {
    let table = table();
    assert!(!table.cases.is_empty());
    for case in &table.cases {
        let asked = asked(case);
        let built = span_built(&table.unstated.cases, &asked);
        assert_eq!(
            built.as_ref().map_err(String::as_str),
            asked.built,
            "{}",
            asked.why
        );
    }
}

#[test]
fn every_resource_of_the_table_is_annotated_as_the_table_says() {
    let table = table();
    let cases = &table.resources;
    assert!(!cases.is_empty());
    for case in cases {
        let why = case.why.as_str();
        let resource = resource(why, &case.resource_id);
        let generator: Option<Agent> = case.generator.as_ref().map(agent);
        let (annotation, built) = timed(|| {
            annotation_of_resource(
                &resource,
                motivation(case.motivation),
                generator.as_ref(),
                body(why, case.body.as_ref()),
            )
        });
        assert_eq!(
            written(&table.unstated.resources, why, &annotation, &built),
            case.annotation,
            "{why}"
        );
    }
}

#[test]
fn the_refusals_the_table_has_a_case_of_are_the_codes_of_the_specs_vocabulary_and_all_of_them() {
    let codes =
        protocol_data::errors_codes(&protocol::root()).expect("the table reads as its type");
    let mut vocabulary: Vec<&str> = codes
        .span_refusal
        .codes
        .iter()
        .map(|entry| entry.code.as_str())
        .collect();
    vocabulary.sort_unstable();
    let table = table();
    let mut refusals: Vec<&str> = table
        .cases
        .iter()
        .filter_map(|case| match case {
            AnnotationsBuilderCasesCasesItem::TextRefused(case) => Some(case.refused.as_str()),
            AnnotationsBuilderCasesCasesItem::PdfRefused(case) => Some(case.refused.as_str()),
            AnnotationsBuilderCasesCasesItem::TextBuilt(_)
            | AnnotationsBuilderCasesCasesItem::PdfBuilt(_) => None,
        })
        .collect();
    refusals.sort_unstable();
    refusals.dedup();
    // Each case's refusal is what `annotation_of_span` gave for it, in the
    // test above, so the builder gives every code and no other.
    assert_eq!(refusals, vocabulary);
}

/// A name of the tables as Rust spells it: `annotationOfSpan` is
/// `annotation_of_span`.
fn spelled(name: &str) -> String {
    let mut spelled = String::new();
    for letter in name.chars() {
        if letter.is_ascii_uppercase() {
            spelled.push('_');
        }
        spelled.push(letter.to_ascii_lowercase());
    }
    spelled
}

fn names(list: &[String]) -> Vec<String> {
    let mut names: Vec<String> = list.iter().map(|name| spelled(name)).collect();
    names.sort_unstable();
    names
}

#[test]
fn the_module_builds_with_what_the_table_names_and_with_nothing_else() {
    let source = include_str!("../src/annotations.rs");
    // Everything public of the module is declared in its own file, so its
    // public functions are the file's.
    assert!(
        !source
            .lines()
            .any(|line| line.starts_with("pub use ") || line.starts_with("pub mod "))
    );
    let readers = protocol_data::annotations_reader_cases(&protocol::root())
        .expect("the table reads as its type");
    let readers = names(&readers.readers);
    // A public function of the module that is no reader is a builder.
    let mut builders: Vec<&str> = source
        .lines()
        .filter_map(|line| line.strip_prefix("pub fn "))
        .map(|rest| rest.split(['(', '<']).next().expect("a name"))
        .filter(|name| !readers.iter().any(|reader| reader == name))
        .collect();
    builders.sort_unstable();
    assert_eq!(builders, names(&table().builders));
}
