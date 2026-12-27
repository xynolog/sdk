//! The end of an attempt, said until it is answered (WORKER-CONTRACT L5, L6).

use crate::bus::Bus;
use crate::channels::JobSettle;
use crate::errors::{BusRequestErrorCode, RequestFailure};
use crate::locked;
use crate::required::bounds_of;
use crate::retry::{FOLLOW, RetryFacts};
use crate::types::{
    FailedJobSettleCommand, JobAttempt, JobError, JobId, JobReply, JobSettleCommand,
};
use opentelemetry::Context;
use opentelemetry::context::FutureExt;
use std::sync::Mutex;
use std::time::Duration;
use tokio::sync::watch;
use tokio::time::sleep;

/// `text` as a job's error, cut to the longest its schema allows.
pub(super) fn job_error(text: &str) -> JobError {
    let longest = bounds_of::<FailedJobSettleCommand>("error").and_then(|bounds| bounds.max_length);
    JobError(match longest {
        Some(longest) => text.chars().take(longest).collect(),
        None => text.to_owned(),
    })
}

/// How an attempt ended, in the trace it is said in.
pub(super) struct End {
    saying: Mutex<Saying>,
    context: Context,
}

/// What is said now, and why what was said first is not: the queue refused it.
struct Saying {
    command: JobSettleCommand,
    refused: Option<RequestFailure>,
}

/// How long one saying of an end waits for its answer, and how long after one
/// that failed the end is said again.
#[derive(Clone, Copy)]
pub(super) struct Waits {
    pub answer: Duration,
    pub again: Duration,
}

/// Whether a request that failed with `failure`'s code is made again.
pub(super) fn follows(failure: &RequestFailure) -> bool {
    FOLLOW.retryable(&RetryFacts {
        code: Some(failure.code()),
        ..RetryFacts::default()
    })
}

pub(super) fn is(failure: &RequestFailure, code: BusRequestErrorCode) -> bool {
    failure.code() == code.into()
}

/// The words of a refusal, without what names the kind of failure it was.
fn words(failure: &RequestFailure) -> String {
    match failure {
        RequestFailure::Bus(refused) => refused.message.clone(),
        RequestFailure::Transport(failed) => failed.to_string(),
    }
}

/// The attempt of `refused` said once more, as a failure with an error alone:
/// its own where it had one, and otherwise the refusal's words.
fn with_an_error_alone(refused: &JobSettleCommand, refusal: &RequestFailure) -> JobSettleCommand {
    let (job_id, attempt, error): (&JobId, JobAttempt, Option<&JobError>) = match refused {
        JobSettleCommand::CompletedJobSettleCommand(end) => (&end.job_id, end.attempt, None),
        JobSettleCommand::FailedJobSettleCommand(end) => {
            (&end.job_id, end.attempt, Some(&end.error))
        }
        JobSettleCommand::ReleasedJobSettleCommand(end) => (&end.job_id, end.attempt, None),
    };
    let error = error
        .filter(|error| !error.0.is_empty())
        .cloned()
        .unwrap_or_else(|| job_error(&words(refusal)));
    JobSettleCommand::FailedJobSettleCommand(FailedJobSettleCommand::new(
        job_id.clone(),
        attempt,
        error,
    ))
}

impl End {
    pub fn new(command: JobSettleCommand, context: Context) -> End {
        End {
            saying: Mutex::new(Saying {
                command,
                refused: None,
            }),
            context,
        }
    }

    /// Say it over `wire` until it is answered: what the queue answered, or
    /// why it refused what was said first. `None` when it was not answered
    /// and is no longer said here: the client closed, or its worker is
    /// `stopping`, which says each thing once. What is said now is kept, so
    /// that it can be said on from there.
    ///
    /// An attempt of a job the queue does not have is over, and so is one
    /// whose end was refused twice.
    pub async fn say(
        &self,
        wire: &Bus,
        waits: Waits,
        mut stopping: watch::Receiver<bool>,
    ) -> Option<Result<JobReply, RequestFailure>> {
        loop {
            let command = locked(&self.saying).command.clone();
            let asked = wire
                .request::<JobSettle>(&command, Some(waits.answer))
                .with_context(self.context.clone())
                .await;
            let failure = match asked {
                Ok(answer) => {
                    return Some(match locked(&self.saying).refused.take() {
                        None => Ok(answer.response),
                        Some(refusal) => Err(refusal),
                    });
                }
                Err(failure) => failure,
            };
            if is(&failure, BusRequestErrorCode::Closed) {
                return None;
            }
            if follows(&failure) {
                if *stopping.borrow() {
                    return None;
                }
                tokio::select! {
                    () = sleep(waits.again) => {}
                    // One who asks for a stop has it said once more, at once.
                    _ = stopping.wait_for(|stopping| *stopping) => {}
                }
                continue;
            }
            let mut saying = locked(&self.saying);
            if let Some(refusal) = saying.refused.take() {
                return Some(Err(refusal));
            }
            if is(&failure, BusRequestErrorCode::NotFound) {
                return Some(Err(failure));
            }
            saying.command = with_an_error_alone(&saying.command, &failure);
            saying.refused = Some(failure);
        }
    }
}
