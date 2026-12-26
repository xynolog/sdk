//! Whether a failed request is worth another attempt is one table,
//! protocol/specs/src/retry/cases.json, which every implementation runs: here through
//! this crate's rules and its reading of `Retry-After`.

mod protocol;

use xynolog::retry::{
    BOOT, FOLLOW, JOB, REFRESH, RETRY_RULES, RetryFacts, RetryRule, TRANSPORT, retry_after,
};
use xynolog::types::RequestFailureCode;
use xynolog_protocol_data::{RetryCases, RetryCasesRulesItem};

fn table() -> RetryCases {
    xynolog_protocol_data::retry_cases(&protocol::root()).expect("the table reads as its type")
}

/// What a row asks: the rule it asks, about which facts, the answer it
/// states, and why.
struct Asked<'a> {
    rule: &'static RetryRule,
    facts: RetryFacts<'a>,
    retries: bool,
    why: &'a str,
}

fn asked(row: &RetryCasesRulesItem) -> Asked<'_> {
    let status = |status: i64| Some(u16::try_from(status).expect("a status"));
    match row {
        RetryCasesRulesItem::Boot(row) => Asked {
            rule: &BOOT,
            facts: RetryFacts {
                status: status(row.status),
                ..RetryFacts::default()
            },
            retries: row.retries,
            why: &row.why,
        },
        RetryCasesRulesItem::Job(row) => Asked {
            rule: &JOB,
            facts: RetryFacts {
                status: status(row.status),
                ..RetryFacts::default()
            },
            retries: row.retries,
            why: &row.why,
        },
        RetryCasesRulesItem::Transport(row) => Asked {
            rule: &TRANSPORT,
            facts: RetryFacts {
                status: row.status.and_then(status),
                method: row.method.as_deref(),
                // A row that omits `keyed` states a request with no key.
                keyed: row.keyed == Some(true),
                code: None,
            },
            retries: row.retries,
            why: &row.why,
        },
        RetryCasesRulesItem::Refresh(row) => Asked {
            rule: &REFRESH,
            facts: RetryFacts {
                status: row.status.and_then(status),
                ..RetryFacts::default()
            },
            retries: row.retries,
            why: &row.why,
        },
        RetryCasesRulesItem::Follow(row) => Asked {
            rule: &FOLLOW,
            facts: RetryFacts {
                code: Some(
                    serde_json::from_value::<RequestFailureCode>(row.code.clone().into())
                        .unwrap_or_else(|error| {
                            panic!(
                                "{}: {} is no RequestFailureCode: {error}",
                                row.why, row.code
                            )
                        }),
                ),
                ..RetryFacts::default()
            },
            retries: row.retries,
            why: &row.why,
        },
    }
}

#[test]
fn every_rule_is_asked_both_ways() {
    let table = table();
    for rule in RETRY_RULES {
        let mut answers: Vec<bool> = table
            .rules
            .iter()
            .map(asked)
            .filter(|asked| asked.rule.name == rule.name)
            .map(|asked| asked.retries)
            .collect();
        answers.sort();
        answers.dedup();
        assert_eq!(
            answers,
            [false, true],
            "rule {} has no row, or rows of one answer",
            rule.name
        );
    }
}

#[test]
fn rules() {
    for row in &table().rules {
        let asked = asked(row);
        assert_eq!(
            asked.rule.retryable(&asked.facts),
            asked.retries,
            "{}: {}",
            asked.rule.name,
            asked.why
        );
    }
}

#[test]
fn retry_after_header() {
    let table = table();
    assert!(
        !table.retry_after.is_empty(),
        "the table has no Retry-After rows"
    );
    for row in &table.retry_after {
        let stated = retry_after(row.header.as_deref()).map(|wait| wait.as_millis() as u64);
        assert_eq!(
            stated,
            row.ms.map(|ms| u64::try_from(ms).expect("a wait")),
            "{}",
            row.why
        );
    }
}
