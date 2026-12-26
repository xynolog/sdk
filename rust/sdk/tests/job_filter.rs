//! Whether a job matches a filter is one table,
//! protocol/specs/src/jobs/filter-cases.json, which every implementation runs: the
//! dispatcher's claims and each SDK's reading of an announcement answer
//! through this crate's `job_matches_filter`.

mod protocol;

use xynolog::job_filter::job_matches_filter;
use xynolog::types::JobFilter;
use xynolog_protocol_data::{JobsFilterCasesCasesItem, JobsFilterCasesJob};

fn cases() -> Vec<JobsFilterCasesCasesItem> {
    xynolog_protocol_data::jobs_filter_cases(&protocol::root())
        .expect("the table reads as its type")
        .cases
}

#[test]
fn the_table_asks_both_ways() {
    let mut answers: Vec<bool> = cases().iter().map(|case| case.matches).collect();
    answers.sort();
    answers.dedup();
    assert_eq!(answers, [false, true], "the table has cases of one answer");
}

/// A held job is compared as its `jobType` and its `params` (`HeldJob::accepted`),
/// and the table's descriptions state those and nothing else: its type admits
/// no other member, and a member it gains does not compile here.
#[test]
fn a_job_description_is_its_type_and_its_parameters() {
    let cases = cases();
    assert!(!cases.is_empty(), "the table has no case");
    for case in &cases {
        let JobsFilterCasesJob {
            job_type: _,
            params: _,
        } = &case.job;
    }
}

#[test]
fn filter_cases() {
    for case in cases() {
        let filter: JobFilter =
            serde_json::from_value(case.filter).expect("a case's filter is a JobFilter");
        assert_eq!(
            job_matches_filter(&filter, &case.job),
            case.matches,
            "{}",
            case.why
        );
    }
}
