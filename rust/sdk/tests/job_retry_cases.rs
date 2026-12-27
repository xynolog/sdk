//! Whether a failed job is retried is one table,
//! protocol/specs/src/jobs/retry-cases.json, which every implementation runs: the
//! dispatcher's queue acts on the answer, and a worker reports it on
//! `job:fail` as `willRetry`, so the two must never disagree. In Rust both
//! answer through this crate's `will_retry_after`.

mod protocol;

use xynolog::claims::will_retry_after;
use xynolog::testing::as_id;
use xynolog::types::{FailureClass, JobMetadata, JobType};
use xynolog_protocol_data::JobsRetryCasesFailureClass;

/// A failure class as the table names it.
fn failure_class(named: JobsRetryCasesFailureClass) -> FailureClass {
    match named {
        JobsRetryCasesFailureClass::Transient => FailureClass::Transient,
        JobsRetryCasesFailureClass::Deterministic => FailureClass::Deterministic,
        JobsRetryCasesFailureClass::Withheld => FailureClass::Withheld,
    }
}

#[test]
fn retry_cases() {
    let table = xynolog_protocol_data::jobs_retry_cases(&protocol::root())
        .expect("the table reads as its type");
    assert!(!table.cases.is_empty(), "the table has no cases");
    for case in &table.cases {
        let metadata = JobMetadata {
            id: as_id("job-0"),
            r#type: JobType::Mark,
            user_id: as_id("did:web:example.org:users:alice"),
            created: "2026-09-30T00:00:00.000Z".to_owned(),
            revision: 2,
            retry_count: u64::try_from(case.retry_count).expect("retryCount"),
            max_retries: u64::try_from(case.max_retries).expect("maxRetries"),
            completed_units: None,
            unit_cursors: None,
            rule: None,
        };
        assert_eq!(
            will_retry_after(&metadata, case.failure_class.map(failure_class)),
            case.retries,
            "{}",
            case.why
        );
    }
}
