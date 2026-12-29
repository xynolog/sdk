//! A rectangle on a page of a PDF is written as a `FragmentSelector` and read
//! from one as protocol/specs/src/annotations/pdf-fragment-cases.json says,
//! which every SDK's pair runs. No JSON text is a NaN or an infinity, so what
//! the writer does with one is held here, with a negative zero and the round
//! trip.

mod protocol;

use serde_json::Value;
use xynolog::annotations::{pdf_fragment, pdf_rectangle};
use xynolog::errors::InvalidRectangle;
use xynolog::types::{FragmentSelector, PdfCoordinate};
use xynolog_protocol_data::{
    AnnotationsPdfFragmentCases, AnnotationsPdfFragmentCasesPdfCoordinate,
    AnnotationsPdfFragmentCasesWrittenItem,
};

fn table() -> AnnotationsPdfFragmentCases {
    xynolog_protocol_data::annotations_pdf_fragment_cases(&protocol::root())
        .expect("the table reads as its type")
}

/// A rectangle as the table states one.
fn rectangle(stated: &AnnotationsPdfFragmentCasesPdfCoordinate) -> PdfCoordinate {
    PdfCoordinate {
        page: u64::try_from(stated.page).expect("a whole page"),
        x: stated.x,
        y: stated.y,
        width: stated.width,
        height: stated.height,
    }
}

/// A selector as the table states one.
fn selector(stated: &Value) -> FragmentSelector {
    serde_json::from_value(stated.clone()).expect("a selector")
}

/// A rectangle around a line of text.
fn a_line() -> PdfCoordinate {
    PdfCoordinate {
        page: 1,
        x: 72.0,
        y: 700.0,
        width: 240.0,
        height: 12.0,
    }
}

#[test]
fn a_selector_finds_the_rectangle_the_table_says() {
    let table = table();
    assert!(table.read.iter().any(|case| case.rectangle.is_some()));
    assert!(table.read.iter().any(|case| case.rectangle.is_none()));
    for case in &table.read {
        let stated = case.rectangle.as_ref().map(rectangle);
        assert_eq!(
            pdf_rectangle(&selector(&case.selector)),
            stated,
            "{}",
            case.why
        );
    }
}

#[test]
fn a_rectangle_is_written_or_refused_as_the_table_says() {
    let (mut written, mut refused) = (0, 0);
    for case in &table().written {
        match case {
            AnnotationsPdfFragmentCasesWrittenItem::Written(case) => {
                written += 1;
                assert_eq!(
                    pdf_fragment(&rectangle(&case.rectangle)),
                    Ok(selector(&case.selector)),
                    "{}",
                    case.why
                );
            }
            AnnotationsPdfFragmentCasesWrittenItem::Refused(case) => {
                // A page that is not whole, or is below 0, is refused where
                // the rectangle is read, by its type, and the others by the
                // writer.
                let Ok(rectangle) = serde_json::from_value::<PdfCoordinate>(case.rectangle.clone())
                else {
                    continue;
                };
                refused += 1;
                assert_eq!(
                    pdf_fragment(&rectangle),
                    Err(InvalidRectangle {
                        rectangle: rectangle.clone()
                    }),
                    "{}",
                    case.why
                );
            }
        }
    }
    assert!(written > 0 && refused > 0);
}

#[test]
fn a_rectangle_with_a_number_that_is_not_finite_is_refused() {
    for none in [f64::NAN, f64::INFINITY, f64::NEG_INFINITY] {
        for rectangle in [
            PdfCoordinate {
                x: none,
                ..a_line()
            },
            PdfCoordinate {
                y: none,
                ..a_line()
            },
            PdfCoordinate {
                width: none,
                ..a_line()
            },
            PdfCoordinate {
                height: none,
                ..a_line()
            },
        ] {
            assert!(pdf_fragment(&rectangle).is_err(), "{rectangle:?}");
        }
    }
}

#[test]
fn a_negative_zero_is_written_as_0() {
    let written = pdf_fragment(&PdfCoordinate {
        x: -0.0,
        ..a_line()
    });
    assert_eq!(
        written.expect("written").value,
        "page=1&viewrect=0,700,240,12"
    );
}

/// Every power of two there is, where the fewest digits that read back as a
/// double are the hardest to find: the subnormal ones, and the others.
fn powers_of_two() -> impl Iterator<Item = f64> {
    (0..52)
        .map(|bit| 1u64 << bit)
        .chain((1..2047).map(|exponent| exponent << 52))
        .map(f64::from_bits)
}

#[test]
fn a_selector_finds_the_rectangle_it_was_written_of() {
    assert_eq!(powers_of_two().next(), Some(5e-324));
    assert_eq!(powers_of_two().last(), Some(8.98846567431158e307));
    for power in powers_of_two() {
        let rectangle = PdfCoordinate {
            page: 1,
            x: power,
            y: -power,
            width: power / 3.0,
            height: power * 1.1,
        };
        let written = pdf_fragment(&rectangle).expect("written");
        assert_eq!(
            pdf_rectangle(&written),
            Some(rectangle),
            "{}",
            written.value
        );
    }
}
