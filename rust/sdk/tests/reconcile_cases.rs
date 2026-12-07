//! Where the words a model quoted are in a text is one table,
//! protocol/specs/src/annotations/reconcile-cases.json, which every SDK runs: this
//! crate's `xynolog::annotations::reconcile` answers, for each case's text
//! and quote, what TypeScript's and Python's answer.

mod protocol;

use serde_json::Value;
use xynolog::annotations::reconcile;
use xynolog::protocol_data;
use xynolog::types::{QuotedText, ReconciledSpan};

/// What a case says the model quoted.
fn quoted(quoted: &Value) -> QuotedText {
    let said = |member: &str| quoted[member].as_str().map(str::to_owned);
    QuotedText {
        exact: said("exact").expect("what a model quoted has its words"),
        prefix: said("prefix"),
        suffix: said("suffix"),
    }
}

/// An answer as the table writes one, which is the wire's: a prefix or a
/// suffix the text does not have is left out, and which looser search found
/// the span is said only where one did. Nothing found is `null`, which the
/// table reads as none.
fn written(found: &ReconciledSpan) -> Value {
    serde_json::to_value(found).expect("a reconciled span serializes")
}

#[test]
fn every_quote_of_the_table_is_found_where_the_table_says_or_not_at_all() {
    let table = protocol_data::annotations_reconcile_cases(&protocol::root())
        .expect("the table reads as its type");
    assert!(!table.cases.is_empty());
    for case in &table.cases {
        let found = reconcile(&case.text, &quoted(&case.quoted));
        assert_eq!(found.as_ref().map(written), case.reconciled, "{}", case.why);
    }
}
