//! Retrying: which failures are worth another attempt, and how long to keep
//! trying.
//!
//! The two are separate questions. A `RetryRule` answers the first for one
//! context, and the five contexts answer differently on purpose: a `500` in
//! the middle of a job is worth another attempt, where the same `500` in a
//! boot pass replays whatever broke it. A `RetryBudget` answers the second: a
//! budget of attempts and the backoff between them. Every implementation
//! answers the first as protocol/specs/src/retry/cases.json states, which this crate's
//! tests run; the budgets a client keeps are protocol/specs/src/client/timing.json's
//! (`crate::timing`).
//!
//! Every jitter is drawn here, from the random source its caller gives, or
//! the system's when it gives none. A maker of something that backs off
//! takes one, `Option<Arc<Mutex<dyn Rng + Send>>>`, and what it makes keeps
//! it; a function that draws only while it runs takes it borrowed. A caller
//! whose source gives its lowest draw sees each wait end when
//! protocol/specs/src/client/clock-cases.json says.

use crate::locked;
use crate::types::{self, HttpStatus, RequestFailureCode, RetryBudget};
use getrandom::SysRng;
use rand_core::{Rng, UnwrapErr};
use serde_json::Error;
use std::future::Future;
use std::sync::Mutex;
use std::time::Duration;

/// What is known of a failure when someone asks whether to try again. A
/// status, a method or a code that is not stated is `None`, and an unstated
/// method reads as one that is not safe to repeat.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub struct RetryFacts<'a> {
    pub status: Option<u16>,
    pub method: Option<&'a str>,
    /// Whether the request carries an `Idempotency-Key`.
    pub keyed: bool,
    /// The code the request failed with, which only `FOLLOW` is asked about.
    pub code: Option<RequestFailureCode>,
}

/// Which failures one context tries again.
pub struct RetryRule {
    pub name: &'static str,
    retryable: fn(&RetryFacts<'_>) -> bool,
}

impl RetryRule {
    pub fn retryable(&self, facts: &RetryFacts<'_>) -> bool {
        (self.retryable)(facts)
    }
}

include!("generated/retry_rules.rs");

/// protocol/specs/src/retry/rules.json, which every rule asks when it is
/// asked, as the services' tables are read. Its text is the crate's own, so a
/// table that does not read is a defect of the build.
fn rules() -> types::RetryRules {
    retry_rules()
        .unwrap_or_else(|error| panic!("retry/rules.json does not read as RetryRules: {error}"))
}

/// A boot pass or a bus request, where the peer is usually seconds from being
/// ready: the statuses that say "up, but not now". A `500` is not among them:
/// replaying it in a boot pass re-runs whatever broke it.
pub const BOOT: RetryRule = RetryRule {
    name: "boot",
    retryable: |facts| {
        facts
            .status
            .is_some_and(|status| rules().boot.statuses.contains(&HttpStatus(status)))
    },
};

/// A job's retry budget, where not retrying discards a long attempt already
/// paid for: any server fault, a limit, a conflict, and an explicit timeout.
pub const JOB: RetryRule = RetryRule {
    name: "job",
    retryable: |facts| {
        let rule = rules().job;
        facts.status.is_some_and(|status| {
            rule.statuses.contains(&HttpStatus(status)) || status >= rule.status_from.0
        })
    },
};

/// An HTTP client's request. A retryable status applies only when a repeat
/// cannot cause a second effect: its method cannot, or it carries an
/// `Idempotency-Key`, whose repeat the server answers as it answered the
/// first. An unkeyed POST answered `502` may already have been processed. A
/// `401` is not retried: a refused credential is renewed before any
/// rule is asked, and the same token gets the same answer.
pub const TRANSPORT: RetryRule = RetryRule {
    name: "transport",
    retryable: |facts| {
        let Some(status) = facts.status else {
            return false;
        };
        let rule = rules().transport;
        let repeatable = facts.keyed
            || facts.method.is_some_and(|method| {
                rule.idempotent_methods
                    .iter()
                    .any(|m| m.eq_ignore_ascii_case(method))
            });
        repeatable && rule.statuses.contains(&HttpStatus(status))
    },
};

/// Exchanging a refresh token at its issuer. The issuer's answer is the
/// verdict and its absence never is: no response at all, or one saying "not
/// now", is transient; a refused grant, and any fault this rule does not
/// name, is terminal, because retrying only delays a sign-in the user must
/// perform anyway.
pub const REFRESH: RetryRule = RetryRule {
    name: "refresh",
    retryable: |facts| {
        let rule = rules().refresh;
        match facts.status {
            None => rule.no_response,
            Some(status) => {
                rule.statuses.contains(&HttpStatus(status)) || status >= rule.status_from.0
            }
        }
    },
};

/// A job's follower's ask for the job's status (`job:status-requested`),
/// asked about the code the ask failed with. The follower may have missed how
/// its job ended, so a failure that may pass, one of the table's
/// `follow.codes`, is asked again after `job_ask_again`: a reply that did not
/// come in time, an answering service not yet connected, a limit, a gateway
/// that could not be reached. Any other ends the follower with its code, never
/// the job: asking again cannot mend it, and a follower that asked forever
/// would never say so (protocol/contract/JOBS.md § Following a job). And a
/// listing of every job
/// (`crate::state::JobsStateUnit`), asked the same: one that failed with such
/// a code is begun again after the same wait, and after any other the jobs
/// are listed at the stream's next opening, or the next announcement that
/// cannot be read (§ Following every job). And a held job's commit
/// (`crate::claims`), asked the same of each sending of its batch: one that
/// failed with such a code is followed by another
/// (protocol/contract/WORKER-CONTRACT.md A5).
pub const FOLLOW: RetryRule = RetryRule {
    name: "follow",
    retryable: |facts| {
        facts
            .code
            .is_some_and(|code| rules().follow.codes.contains(&code))
    },
};

/// Every rule: a rule that is not here cannot be reached.
pub const RETRY_RULES: [&RetryRule; 5] = [&BOOT, &FOLLOW, &JOB, &REFRESH, &TRANSPORT];

/// The wait a `Retry-After` header states, when it gives whole seconds, the
/// form the gateway sends; none otherwise.
pub fn retry_after(header: Option<&str>) -> Option<Duration> {
    let stated = header?.trim();
    if stated.is_empty() || !stated.bytes().all(|b| b.is_ascii_digit()) {
        return None;
    }
    stated.parse::<u64>().ok().map(Duration::from_secs)
}

/// Equal jitter: half of `cap`, and a random share of the other half. Callers
/// that back off by one schedule against one gateway re-converge on the same
/// instant and deliver again the burst that failed; the random half keeps them
/// apart, and the wait never exceeds `cap`. The share is drawn from `random`,
/// or the system's source when it is `None`; a lowest draw waits half of
/// `cap`.
pub fn equal_jitter(cap: Duration, random: Option<&Mutex<dyn Rng + Send>>) -> Duration {
    let drawn = match random {
        Some(random) => locked(random).next_u64(),
        None => UnwrapErr(SysRng).next_u64(),
    };
    // 53 random bits: every one a double holds exactly.
    let share = (drawn >> 11) as f64 / (1u64 << 53) as f64;
    cap.div_f64(2.0) + cap.div_f64(2.0).mul_f64(share)
}

/// Run `attempt` until it succeeds, `budget`'s attempts are spent, or it
/// fails in a way `retryable` does not accept. The wait before each further
/// attempt is the budget's jittered backoff, drawn from `random`
/// (`equal_jitter`), and never less than the wait the failure itself stated
/// (`stated_wait`: a refusal's `Retry-After`). Once `give_up` is ready no
/// further attempt is made, and a wait in progress ends at once; the attempt
/// in flight then finishes, and what it ends with is returned. The last
/// failure is returned as it was.
///
/// `give_up` is whatever is ready once the caller gives up: a
/// `CancellationToken`'s `cancelled()`, a `Notify`'s `notified()`, a
/// deadline's `sleep`. A caller with nothing to give up on but dropping the
/// retry, which ends the attempt in flight with it, passes
/// `std::future::pending()`.
pub async fn retry_with_backoff<T, E, F>(
    budget: &RetryBudget,
    random: Option<&Mutex<dyn Rng + Send>>,
    mut attempt: impl FnMut() -> F,
    retryable: impl Fn(&E) -> bool,
    stated_wait: impl Fn(&E) -> Option<Duration>,
    give_up: impl Future<Output = ()>,
) -> Result<T, E>
where
    F: Future<Output = Result<T, E>>,
{
    let mut give_up = std::pin::pin!(give_up);
    let mut cap = Duration::from_millis(budget.initial_delay_ms);
    let mut made = 1;
    loop {
        let error = match attempt().await {
            Ok(value) => return Ok(value),
            Err(error) => error,
        };
        if made >= budget.attempts || !retryable(&error) {
            return Err(error);
        }
        let wait = equal_jitter(cap, random).max(stated_wait(&error).unwrap_or_default());
        tokio::select! {
            // A caller that had given up before the wait is not made to wait.
            biased;
            () = &mut give_up => return Err(error),
            () = tokio::time::sleep(wait) => {}
        }
        cap = (cap * 2).min(Duration::from_millis(budget.max_delay_ms));
        made += 1;
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::convert::Infallible;

    /// A source whose every draw is its lowest.
    struct Lowest;

    impl rand_core::TryRng for Lowest {
        type Error = Infallible;

        fn try_next_u32(&mut self) -> Result<u32, Infallible> {
            Ok(0)
        }

        fn try_next_u64(&mut self) -> Result<u64, Infallible> {
            Ok(0)
        }

        fn try_fill_bytes(&mut self, dst: &mut [u8]) -> Result<(), Infallible> {
            dst.fill(0);
            Ok(())
        }
    }

    #[test]
    fn jitter_stays_between_half_the_cap_and_the_cap() {
        let cap = Duration::from_millis(1000);
        for _ in 0..1000 {
            let wait = equal_jitter(cap, None);
            assert!(wait >= cap / 2 && wait <= cap, "{wait:?}");
        }
    }

    #[test]
    fn a_jitter_drawn_lowest_from_the_callers_source_is_half_the_cap() {
        let lowest = Mutex::new(Lowest);
        let cap = Duration::from_millis(1000);
        assert_eq!(equal_jitter(cap, Some(&lowest)), cap / 2);
    }

    #[tokio::test(start_paused = true)]
    async fn each_wait_of_a_budget_is_drawn_from_the_callers_source() {
        let lowest = Mutex::new(Lowest);
        let budget = RetryBudget {
            attempts: 3,
            initial_delay_ms: 10,
            max_delay_ms: 20,
        };
        let started = tokio::time::Instant::now();
        let outcome: Result<(), ()> = retry_with_backoff(
            &budget,
            Some(&lowest),
            || async { Err(()) },
            |_| true,
            |_| None,
            std::future::pending(),
        )
        .await;
        assert_eq!(outcome, Err(()));
        assert_eq!(started.elapsed(), Duration::from_millis(5 + 10));
    }

    #[tokio::test(start_paused = true)]
    async fn a_budget_is_spent_and_the_last_failure_returned() {
        let budget = RetryBudget {
            attempts: 3,
            initial_delay_ms: 10,
            max_delay_ms: 20,
        };
        let mut made = 0;
        let outcome: Result<(), u32> = retry_with_backoff(
            &budget,
            None,
            || {
                made += 1;
                let n = made;
                async move { Err(n) }
            },
            |_| true,
            |_| None,
            std::future::pending(),
        )
        .await;
        assert_eq!(outcome, Err(3));
    }

    #[tokio::test(start_paused = true)]
    async fn a_failure_not_worth_retrying_ends_at_once() {
        let budget = RetryBudget {
            attempts: 4,
            initial_delay_ms: 10,
            max_delay_ms: 20,
        };
        let mut made = 0;
        let outcome: Result<(), u32> = retry_with_backoff(
            &budget,
            None,
            || {
                made += 1;
                async { Err(400) }
            },
            |status| *status == 429,
            |_| None,
            std::future::pending(),
        )
        .await;
        assert_eq!(outcome, Err(400));
        assert_eq!(made, 1);
    }

    #[tokio::test(start_paused = true)]
    async fn a_stated_wait_is_a_floor_under_the_backoff() {
        let budget = RetryBudget {
            attempts: 2,
            initial_delay_ms: 10,
            max_delay_ms: 10,
        };
        let started = tokio::time::Instant::now();
        let mut made = 0;
        let outcome: Result<u32, u32> = retry_with_backoff(
            &budget,
            None,
            || {
                made += 1;
                let n = made;
                async move { if n == 1 { Err(429) } else { Ok(n) } }
            },
            |_| true,
            |_| Some(Duration::from_secs(5)),
            std::future::pending(),
        )
        .await;
        assert_eq!(outcome, Ok(2));
        assert!(started.elapsed() >= Duration::from_secs(5));
    }

    /// A budget that would make five attempts, ten seconds apart at least.
    const FIVE_SLOW: RetryBudget = RetryBudget {
        attempts: 5,
        initial_delay_ms: 20_000,
        max_delay_ms: 20_000,
    };

    #[tokio::test(start_paused = true)]
    async fn a_wait_ends_at_once_when_the_caller_gives_up_and_the_failure_that_began_it_is_returned()
     {
        let started = tokio::time::Instant::now();
        let mut made = 0;
        let outcome: Result<(), u32> = retry_with_backoff(
            &FIVE_SLOW,
            None,
            || {
                made += 1;
                let n = made;
                async move { Err(n) }
            },
            |_| true,
            |_| None,
            tokio::time::sleep(Duration::from_secs(1)),
        )
        .await;
        assert_eq!(outcome, Err(1));
        assert_eq!(made, 1);
        assert_eq!(started.elapsed(), Duration::from_secs(1));
    }

    #[tokio::test(start_paused = true)]
    async fn a_caller_that_has_given_up_has_its_first_attempt_made_and_no_other() {
        let started = tokio::time::Instant::now();
        let mut made = 0;
        let outcome: Result<(), u32> = retry_with_backoff(
            &FIVE_SLOW,
            None,
            || {
                made += 1;
                let n = made;
                async move { Err(n) }
            },
            |_| true,
            |_| None,
            std::future::ready(()),
        )
        .await;
        assert_eq!(outcome, Err(1));
        assert_eq!(made, 1);
        assert_eq!(started.elapsed(), Duration::ZERO);
    }

    #[tokio::test(start_paused = true)]
    async fn the_attempt_in_flight_when_the_caller_gives_up_finishes_and_is_what_is_returned() {
        let mut made = 0;
        let outcome: Result<u32, u32> = retry_with_backoff(
            &FIVE_SLOW,
            None,
            || {
                made += 1;
                let n = made;
                async move {
                    tokio::time::sleep(Duration::from_secs(3)).await;
                    Ok(n)
                }
            },
            |_| true,
            |_| None,
            tokio::time::sleep(Duration::from_secs(1)),
        )
        .await;
        assert_eq!(outcome, Ok(1));
    }
}
