//! Following a job from its creation to its end (protocol/contract/JOBS.md
//! § Following a job).
//!
//! A follower gives the job, each time it learns of a change of it. The first
//! is what the queue answered its `job:create` with. It is told how its job
//! goes, and never asks because time has passed: it reads the job as the
//! queue has it after each change (`job:announce`), and gives each copy later
//! than the last it gave, by its revision. What there is to say of a job is
//! all in it: who holds it, how far they are, that an attempt is over and why,
//! that a stop was asked for, and how it ended.
//!
//! An announcement is a passing frame: a stream that is down when one is
//! published does not carry it later. So the follower asks for the job's
//! status when it may have missed something: its stream opened again after a
//! drop, an announcement was refused, its reader fell behind, or the queue let
//! go of the job. It has one ask unanswered at a time, and whatever comes up
//! meanwhile, or before the job has its id, is one more.
//!
//! An ask that fails is made again after `job_ask_again` when the retry
//! table's `follow` rule names its code (`crate::retry::FOLLOW`). Any other
//! failure ends the follower with it, a bus or transport error whose code is a
//! `DelegationFailureCode`, and the job is not cancelled: the follower is what
//! ends.
//!
//! The follower listens before it creates the job: an announcement of the job
//! can be read from the stream beside the reply that names it. Those that
//! arrive before the job's id is known are held, and the job's are given after
//! the reply.
//!
//! It ends with its job. One that is complete is given, and the follower is
//! done. One that failed, or was cancelled, is given, and then the follower
//! fails, as `job.failed` with the job's error or as `job.cancelled`. An
//! attempt that failed and is to be tried again is no end: the job waits
//! again. A follower gives up on no job by itself, however long nothing is
//! said of it: whoever has it may be a person, who may need days for it.

use crate::bus::StreamError;
use crate::channels::{JobAnnounce, JobCreate, JobStatusRequested};
use crate::client::Links;
use crate::errors::{
    BusRequestError, BusRequestErrorCode, DelegationFailure, JobError, JobErrorCode, RequestFailure,
};
use crate::job_description::parts;
use crate::retry::{FOLLOW, RetryFacts};
use crate::running::{Reporter, Running};
use crate::transport::BoxFuture;
use crate::types::{
    self, ConnectionState, Job, JobAnnouncement, JobCreateCommand, JobCreatedResult,
    JobDescription, JobId, JobStatusRequest, JobStatusResult, UserId,
};
use std::future::Future;
use tokio::sync::watch::error::RecvError;
use tokio::time::Instant;

/// A job another party does. Read as a stream it gives the job at each
/// change, as it ended last; awaited it gives the job once it is complete. A
/// job that does not complete fails with a `DelegationFailure`.
pub type Delegation = Running<Job, DelegationFailure, types::JobComplete>;

/// The asking for `job`, of `asked_of` where somebody is asked by name. Its
/// key is made here, a new one for each: asked twice, two jobs are.
pub(crate) fn asking(job: JobDescription, asked_of: Option<&UserId>) -> JobCreateCommand {
    JobCreateCommand {
        asked_of: asked_of.cloned(),
        ..JobCreateCommand::new(uuid::Uuid::new_v4().to_string(), job)
    }
}

/// Ask for `job`, and follow it.
pub(crate) fn follow(
    links: Links,
    job: impl Into<JobDescription>,
    asked_of: Option<&UserId>,
) -> Delegation {
    let create = asking(job.into(), asked_of);
    Running::new(move |reporter| followed(links, create, reporter))
}

/// `future`'s output when there is one to wait for; otherwise never.
async fn when<F: Future + Unpin>(future: &mut Option<F>) -> F::Output {
    match future {
        Some(future) => future.await,
        None => std::future::pending().await,
    }
}

async fn at(moment: Option<Instant>) {
    match moment {
        Some(moment) => tokio::time::sleep_until(moment).await,
        None => std::future::pending().await,
    }
}

/// The job followed, by the last copy given of it.
struct Followed {
    job_id: JobId,
    revision: u64,
    reporter: Reporter<Job>,
}

impl Followed {
    /// Give `job`, unless it is no later than the last given: how its
    /// follower ends, when the job has. The completion is given as its end.
    fn give(&mut self, job: Job) -> Option<Result<types::JobComplete, DelegationFailure>> {
        let revision = parts(&job).0.revision;
        if revision <= self.revision {
            return None;
        }
        self.revision = revision;
        let failure = match &job {
            Job::JobPending(_) | Job::JobRunning(_) => {
                self.reporter.report(job);
                return None;
            }
            Job::JobComplete(_) => None,
            Job::JobFailed(failed) => Some(JobError {
                code: JobErrorCode::Failed,
                job_id: self.job_id.clone(),
                message: failed.error.0.clone(),
                failure_class: failed.failure_class,
            }),
            Job::JobCancelled(_) => Some(JobError {
                code: JobErrorCode::Cancelled,
                job_id: self.job_id.clone(),
                message: "The job was cancelled".to_owned(),
                failure_class: None,
            }),
        };
        match (job, failure) {
            (Job::JobComplete(done), _) => Some(Ok(done)),
            (job, Some(failure)) => {
                self.reporter.report(job);
                Some(Err(failure.into()))
            }
            _ => None,
        }
    }
}

enum Step {
    Created(Result<JobCreatedResult, RequestFailure>),
    /// The connection's state changed, or never will again.
    Connection(Result<(), RecvError>),
    Announced(Box<JobAnnouncement>),
    /// An announcement was refused, or the reader fell behind: it may have
    /// been of the job.
    Missed,
    /// The client's bus ended.
    Ended,
    /// An ask that failed is to be made again.
    AskAgain,
    Status(Result<JobStatusResult, RequestFailure>),
}

async fn followed(
    links: Links,
    create: JobCreateCommand,
    reporter: Reporter<Job>,
) -> Result<types::JobComplete, DelegationFailure> {
    let mut announced = links.own.stream::<JobAnnounce>();
    let mut connection = links.transport.state();
    let mut connects = true;
    // Whether the stream has been open since the follower began.
    let mut has_opened = *connection.borrow_and_update() == ConnectionState::Open;
    let mut creating: Option<BoxFuture<'_, Result<JobCreatedResult, RequestFailure>>> =
        Some(Box::pin(links.wire.request::<JobCreate>(&create, None)));
    let mut followed: Option<Followed> = None;
    let mut reporter = Some(reporter);
    let mut held: Vec<JobAnnouncement> = Vec::new();
    // Whether something has come up that no ask has been made for since.
    let mut may_have_missed = false;
    let mut asking: Option<BoxFuture<'static, Result<JobStatusResult, RequestFailure>>> = None;
    let mut ask_again_at: Option<Instant> = None;

    loop {
        if let (true, None, Some(followed)) = (may_have_missed, &asking, &followed) {
            may_have_missed = false;
            ask_again_at = None;
            let wire = links.wire.clone();
            let request = JobStatusRequest {
                job_id: followed.job_id.clone(),
            };
            asking = Some(Box::pin(async move {
                wire.request::<JobStatusRequested>(&request, None).await
            }));
        }

        let step = tokio::select! {
            biased;
            // Before the connection, so that the opening `job:create` waited
            // for is read in the turn that sends it, and no later one is
            // taken for it.
            created = when(&mut creating) => Step::Created(created),
            changed = connection.changed(), if connects => Step::Connection(changed),
            said = announced.next() => match said {
                Some(Ok(said)) => Step::Announced(Box::new(said.payload)),
                Some(Err(StreamError::Lagged(_) | StreamError::Refused(_))) => Step::Missed,
                None => Step::Ended,
            },
            status = when(&mut asking) => Step::Status(status),
            () = at(ask_again_at) => Step::AskAgain,
        };

        let mut copies: Vec<Job> = Vec::new();
        match step {
            Step::Created(created) => {
                creating = None;
                let job = created?.response;
                let job_id = parts(&job).0.id.clone();
                copies.push(job);
                // After the reply, which is the first copy its follower gives.
                for said in std::mem::take(&mut held) {
                    if said.job_id == job_id {
                        may_have_missed |= said.job.is_none();
                        copies.extend(said.job);
                    }
                }
                if let Some(reporter) = reporter.take() {
                    followed = Some(Followed {
                        job_id,
                        revision: 0,
                        reporter,
                    });
                }
            }
            // Each `Open` read here is an opening, though the state it opened
            // from was missed: it has changed since. The first follows no drop.
            Step::Connection(Ok(())) => {
                if *connection.borrow_and_update() == ConnectionState::Open {
                    may_have_missed |= has_opened;
                    has_opened = true;
                }
            }
            Step::Connection(Err(_)) => connects = false,
            Step::Announced(said) => match &followed {
                None => held.push(*said),
                Some(followed) if said.job_id == followed.job_id => {
                    // The queue let go of the job: an ask for its status
                    // fails, which ends the follower.
                    may_have_missed |= said.job.is_none();
                    copies.extend(said.job);
                }
                Some(_) => {}
            },
            Step::Ended => {
                return Err(BusRequestError::new(
                    BusRequestErrorCode::Closed,
                    "The client closed while it was following a job",
                )
                .into());
            }
            Step::Missed | Step::AskAgain => may_have_missed = true,
            Step::Status(Err(failure)) => {
                asking = None;
                let facts = RetryFacts {
                    code: Some(failure.code()),
                    ..RetryFacts::default()
                };
                if !FOLLOW.retryable(&facts) {
                    return Err(failure.into());
                }
                ask_again_at = Some(Instant::now() + links.timing.job_ask_again);
            }
            Step::Status(Ok(status)) => {
                asking = None;
                copies.push(status.response);
            }
        }

        if let Some(followed) = &mut followed {
            for job in copies {
                if let Some(ended) = followed.give(job) {
                    return ended;
                }
            }
        }
    }
}
