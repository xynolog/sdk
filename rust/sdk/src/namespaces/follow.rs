//! Following a job from its creation to its end (protocol/contract/JOBS.md
//! § Following a job).
//!
//! A follower is told how its job goes, and never asks because time has
//! passed. It hears what happens to the job, its progress and its end, and the
//! job as the queue has it after each change (`job:announce`), which it reads
//! as it reads a status: an end is the job's end though the frame that said it
//! was lost, and a job that waits or runs is not reported. Of two copies of
//! the job, announced or asked for, the later has the higher revision, and one
//! no later than the last taken changes nothing.
//!
//! All of it comes as passing frames: a stream that is down when one is
//! published does not carry it later. So the follower asks for the job's
//! status when it may have missed something: its stream opened again after a
//! drop, a frame was refused, its reader fell behind, or the queue let go of
//! the job. It has one ask unanswered at a time, and whatever comes up
//! meanwhile, or before the job has its id, is one more.
//!
//! An ask that fails is made again after `job_ask_again` when the retry
//! table's `follow` rule names its code (`crate::retry::FOLLOW`). Any other
//! failure ends the follower with it, a bus or transport error whose code is a
//! `DelegationFailureCode`, and the job is not cancelled: the follower is what
//! ends.
//!
//! The follower listens before it creates the job: a frame of the job can be
//! read from the stream beside the reply that names it. Frames that arrive
//! before the job's id is known are held, and the job's are then handled in
//! the order they came. The reply itself is the follower's first event: it
//! names the job, to `job.cancel` and to `job.status`.
//!
//! A frame of the lifecycle that the follower's reading refuses names no
//! job, so it may be this job's. It is reported once the job's id is known,
//! in the order it came, and it is no word of the job: a stall deadline does
//! not start again for it.
//!
//! A failure the queue will retry is reported and followed past: the job is
//! not over. A failure it will not retry ends the follower with `job.failed`.
//! The dispatcher concludes a job itself where no worker says how it ended,
//! with a `job:conclude`: a cancellation ends the follower with
//! `job.cancelled`, and the conclusion of a job whose worker went silent is
//! read as the `job:fail` it stands for.
//!
//! A follower given a stall deadline asks for the cancellation of a job that
//! runs and says nothing for that long, and ends with `job.stalled`. The
//! deadline runs only while the job does: a copy of the job that says it runs
//! starts it, and each later one and each report of progress starts it again;
//! a setback, and a copy that says the job waits, stop it. A report starts no
//! deadline that is stopped: channels have no order between them, so it may be
//! of an attempt that is over.
//!
//! A job's completion is its verb's (`Completion`): a `mark` job's carries
//! what a `mark` job reports, a `yield` job's what a `yield` job reports. A
//! follower learns of one from a `job:complete` frame, or from the job as the
//! queue has it when the stream did not carry the frame, and reads either as
//! its own verb's. One that is another verb's is not the protocol's answer for
//! this job: the follower ends with a transport error, and the job is not
//! said to have failed.

use crate::bus::{delivered, heard, not_the_channels};
use crate::channels::{
    Channel, JobAnnounce, JobCancelRequested, JobComplete, JobConclude, JobCreate, JobFail,
    JobReportProgress, JobStatusRequested,
};
use crate::client::Links;
use crate::errors::{
    BusRequestError, BusRequestErrorCode, DelegationFailure, JobError, JobErrorCode,
    RequestFailure, TransportError, TransportErrorCode,
};
use crate::required::{Held, read_as};
use crate::retry::{FOLLOW, RetryFacts};
use crate::running::{Reporter, Running};
use crate::transport::{BoxFuture, Frame, Lagged};
use crate::types::{
    self, ConnectionState, FailureClass, FrameRefusal, Job, JobCancelRequest, JobCompleteCommand,
    JobConclusion, JobCreateCommand, JobCreatedResult, JobEvent, JobEventRefusedData,
    JobFailCommand, JobId, JobReportProgressCommand, JobStatusRequest, JobStoredResult,
    MarkJobCompleteCommand, YieldJobCompleteCommand,
};
use opentelemetry::context::FutureExt;
use serde::de::DeserializeOwned;
use std::future::Future;
use std::time::Duration;
use tokio::sync::watch::error::RecvError;
use tokio::time::Instant;

impl<C> From<C> for JobEvent<C> {
    fn from(completion: C) -> JobEvent<C> {
        JobEvent::Complete { data: completion }
    }
}

/// A job another party does. Read as a stream it gives the job's events, the
/// completion last; awaited it gives the completion. `C` is the completion of
/// the job's verb: `MarkJobCompleteCommand` from `mark.delegate`,
/// `YieldJobCompleteCommand` from `yield_.delegate`. A job that does not
/// complete fails with a `DelegationFailure` where its completion would be.
pub type Delegation<C> = Running<JobEvent<C>, DelegationFailure, C>;

/// A verb's completion, read from the two places a follower learns of one.
/// Each reading is through the generated type, so what is not this verb's
/// does not read as it.
pub(crate) trait Completion: Sized + Send + 'static {
    /// A `job:complete` frame as this verb's; none when it is another's.
    fn of_frame(frame: JobCompleteCommand) -> Option<Self>;

    /// A complete job, as this verb's completion of it; none when the job's
    /// type, or its result, is not this verb's.
    fn of_job(job: types::JobComplete) -> Option<Self>;
}

/// A stored result read as `R`, a verb's own: nothing for a job that
/// completed with none, which is stored as the empty object. `None` when the
/// result is not an `R`, held to the table (`read_as`).
fn stored_as<R: Held + DeserializeOwned>(stored: JobStoredResult) -> Option<Option<R>> {
    match stored {
        JobStoredResult::JobResult(result) => {
            let said = serde_json::to_value(result).ok()?;
            read_as(said).ok().map(Some)
        }
        JobStoredResult::Empty(_) => Some(None),
    }
}

/// A member of `JobCompleteCommand` is its verb's completion. The one made
/// from a complete job states the type its own member does, and only when
/// that is the job's.
macro_rules! completion {
    ($member:ident) => {
        impl Completion for $member {
            fn of_frame(frame: JobCompleteCommand) -> Option<Self> {
                match frame {
                    JobCompleteCommand::$member(done) => Some(done),
                    _ => None,
                }
            }

            fn of_job(job: types::JobComplete) -> Option<Self> {
                let done = $member::new(job.params.resource_id, job.metadata.id);
                if done.job_type.as_str() != job.metadata.r#type.as_str() {
                    return None;
                }
                Some($member {
                    result: stored_as(job.result)?,
                    ..done
                })
            }
        }
    };
}

completion!(MarkJobCompleteCommand);
completion!(YieldJobCompleteCommand);

/// A job to create and follow.
pub(crate) struct Following {
    pub create: JobCreateCommand,
    /// How long the job may run and say nothing before its follower gives up
    /// on it.
    pub stall: Option<Duration>,
}

pub(crate) fn follow<C: Completion>(links: Links, following: Following) -> Delegation<C> {
    Running::new(move |reporter| followed(links, following, reporter))
}

/// The job a completion is of, whichever verb's it is.
fn completed_job(frame: &JobCompleteCommand) -> &JobId {
    match frame {
        JobCompleteCommand::MarkJobCompleteCommand(done) => &done.job_id,
        JobCompleteCommand::YieldJobCompleteCommand(done) => &done.job_id,
    }
}

/// What is said of a job, by channel: by its worker, by the dispatcher where
/// it concludes the job itself, and by the dispatcher of the job as the queue
/// has it.
const LIFECYCLE: [&str; 5] = [
    JobReportProgress::NAME,
    JobComplete::NAME,
    JobFail::NAME,
    JobConclude::NAME,
    JobAnnounce::NAME,
];

/// A frame of some job's lifecycle, or the refusal of one.
enum Heard {
    Progress(JobReportProgressCommand),
    Complete(JobCompleteCommand),
    /// A `job:fail`, or a failed conclusion read as the one it stands for.
    Fail(JobFailCommand),
    /// The conclusion of a job that was cancelled, by the job's id.
    Cancelled(JobId),
    /// The job as the queue has it, announced or asked for; none when the
    /// queue let go of it.
    AsQueued {
        job_id: JobId,
        job: Option<Box<Job>>,
    },
    Refused(Box<FrameRefusal>),
}

impl Heard {
    /// The job it is of; none for a refusal, which names no job.
    fn job_id(&self) -> Option<&JobId> {
        match self {
            Heard::Progress(frame) => Some(&frame.job_id),
            Heard::Complete(frame) => Some(completed_job(frame)),
            Heard::Fail(frame) => Some(&frame.job_id),
            Heard::Cancelled(job_id) | Heard::AsQueued { job_id, .. } => Some(job_id),
            Heard::Refused(_) => None,
        }
    }
}

/// What was carried on a channel of `LIFECYCLE`, read as that channel's; on
/// any other, the error `heard` gives.
fn hear(carried: Result<Frame, FrameRefusal>) -> Result<Heard, TransportError> {
    let channel = match &carried {
        Ok(frame) => frame.bus_frame.channel.clone(),
        Err(refusal) => refusal.channel.clone(),
    };
    let said = match channel.as_str() {
        JobReportProgress::NAME => {
            heard::<JobReportProgress>(carried)?.map(|said| Heard::Progress(said.payload))
        }
        JobComplete::NAME => {
            heard::<JobComplete>(carried)?.map(|said| Heard::Complete(said.payload))
        }
        JobFail::NAME => heard::<JobFail>(carried)?.map(|said| Heard::Fail(said.payload)),
        JobAnnounce::NAME => heard::<JobAnnounce>(carried)?.map(|said| Heard::AsQueued {
            job_id: said.payload.job_id,
            job: said.payload.job.map(Box::new),
        }),
        _ => match heard::<JobConclude>(carried.clone())?.map(|said| said.payload) {
            Ok(JobConclusion::CancelledJobConclusion(cancelled)) => {
                Ok(Heard::Cancelled(cancelled.job_id))
            }
            // A failed conclusion is a `job:fail` that states more, which
            // reading it as one leaves behind.
            Ok(JobConclusion::FailedJobConclusion(_)) => match carried {
                Ok(frame) => delivered::<JobFail, _>(frame, not_the_channels)
                    .map(|said| Heard::Fail(said.payload)),
                Err(refusal) => Err(refusal),
            },
            Err(refusal) => Err(refusal),
        },
    };
    Ok(said.unwrap_or_else(|refusal| Heard::Refused(Box::new(refusal))))
}

enum Step {
    Created(Result<JobCreatedResult, RequestFailure>),
    /// The connection's state changed, or never will again.
    Connection(Result<(), RecvError>),
    Heard(Box<Heard>),
    /// The reader fell behind: some frames were missed.
    Missed,
    /// The client's bus ended.
    Ended,
    /// An ask that failed is to be made again.
    AskAgain,
    /// The job's status, read as an announcement of the job is.
    Status(Result<Box<Heard>, RequestFailure>),
    Stalled,
}

/// `future`'s output when there is one to wait for; otherwise never.
async fn when<F: Future + Unpin>(future: &mut Option<F>) -> F::Output {
    match future {
        Some(future) => future.await,
        None => std::future::pending().await,
    }
}

async fn at(deadline: Option<Instant>) {
    match deadline {
        Some(deadline) => tokio::time::sleep_until(deadline).await,
        None => std::future::pending().await,
    }
}

fn failed(
    job_id: &JobId,
    message: String,
    failure_class: Option<FailureClass>,
) -> DelegationFailure {
    JobError {
        code: JobErrorCode::Failed,
        job_id: job_id.clone(),
        message,
        failure_class,
    }
    .into()
}

/// How the follower of a cancelled job ends, whether it heard of the
/// cancellation or learned of it from the job as the queue has it.
fn cancelled(job_id: &JobId) -> DelegationFailure {
    JobError {
        code: JobErrorCode::Cancelled,
        job_id: job_id.clone(),
        message: "The job was cancelled".to_owned(),
        failure_class: None,
    }
    .into()
}

/// The knowledge base said the job completed, and what it said is not a
/// completion of the verb that was delegated. Nothing says the job failed.
fn not_the_verbs(said: &str) -> DelegationFailure {
    TransportError::without_response(
        format!("{said} is not a completion of the verb that was delegated"),
        TransportErrorCode::Error,
    )
    .into()
}

async fn followed<C: Completion>(
    links: Links,
    following: Following,
    reporter: Reporter<JobEvent<C>>,
) -> Result<C, DelegationFailure> {
    let Following { create, stall } = following;
    // One view of the job's channels, so that what is said of the job is
    // heard in the order it was said.
    let mut lifecycle = links.own.frames_among(&LIFECYCLE);

    let mut connection = links.transport.state();
    let mut connects = true;
    // Whether the stream has been open since the follower began.
    let mut has_opened = *connection.borrow_and_update() == ConnectionState::Open;
    let mut creating: Option<BoxFuture<'_, Result<JobCreatedResult, RequestFailure>>> =
        Some(Box::pin(links.wire.request::<JobCreate>(&create, None)));
    let mut job_id: Option<JobId> = None;
    let mut held: Vec<Heard> = Vec::new();
    // Whether something has come up that no ask has been made for since.
    let mut may_have_missed = false;
    let mut asking: Option<BoxFuture<'static, Result<Heard, RequestFailure>>> = None;
    let mut ask_again_at: Option<Instant> = None;
    // Of the last copy taken of the job.
    let mut revision = 0;
    let mut stall_at: Option<Instant> = None;

    loop {
        if let (true, None, Some(job_id)) = (may_have_missed, &asking, &job_id) {
            may_have_missed = false;
            ask_again_at = None;
            let links = links.clone();
            let request = JobStatusRequest {
                job_id: job_id.clone(),
            };
            asking = Some(Box::pin(async move {
                let answer = links
                    .wire
                    .request::<JobStatusRequested>(&request, None)
                    .await?;
                Ok(Heard::AsQueued {
                    job_id: request.job_id,
                    job: Some(Box::new(answer.response)),
                })
            }));
        }

        // Frames come before the deadlines, so one of this job's that is
        // already here is heard before the stall it puts off is acted on.
        // Checked here as well, so other jobs' frames, however many, cannot
        // put the deadline off.
        let stalled = stall_at.is_some_and(|deadline| Instant::now() >= deadline);
        let step = tokio::select! {
            biased;
            () = std::future::ready(()), if stalled => Step::Stalled,
            // Before the connection, so that the opening `job:create` waited
            // for is read in the turn that sends it, and no later one is
            // taken for it.
            created = when(&mut creating) => Step::Created(created),
            changed = connection.changed(), if connects => Step::Connection(changed),
            carried = lifecycle.next() => match carried {
                Some(Ok(carried)) => Step::Heard(Box::new(hear(carried)?)),
                Some(Err(Lagged(_))) => Step::Missed,
                None => Step::Ended,
            },
            status = when(&mut asking) => Step::Status(status.map(Box::new)),
            () = at(ask_again_at) => Step::AskAgain,
            () = at(stall_at) => Step::Stalled,
        };

        let mut frames = Vec::new();
        match step {
            Step::Created(created) => {
                creating = None;
                let created = created?.response;
                job_id = Some(created.job_id.clone());
                // Ahead of the frames held for it: the job's id is the first
                // thing its follower gives.
                reporter.report(JobEvent::Created { data: created });
                frames = std::mem::take(&mut held);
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
            Step::Heard(frame) if job_id.is_none() => held.push(*frame),
            Step::Heard(frame) => frames.push(*frame),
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
                frames.push(*status);
            }
            Step::Stalled => {
                let (Some(within), Some(stalled)) = (stall, job_id.clone()) else {
                    continue;
                };
                // Asked for on its own task, in the follower's trace: the
                // follower ends here, and the request must outlive it.
                let links = links.clone();
                let cancel = JobCancelRequest::new(stalled.clone());
                let cancelling = async move {
                    let _ = links.request::<JobCancelRequested>(&cancel).await;
                };
                tokio::spawn(cancelling.with_current_context());
                return Err(JobError {
                    code: JobErrorCode::Stalled,
                    job_id: stalled,
                    message: format!(
                        "The job stalled: nothing was heard of it within {}ms",
                        within.as_millis()
                    ),
                    failure_class: None,
                }
                .into());
            }
        }

        let Some(following_id) = job_id.as_ref() else {
            continue;
        };
        for frame in frames {
            if frame.job_id().is_some_and(|job_id| job_id != following_id) {
                continue;
            }
            match frame {
                Heard::Refused(refusal) => {
                    let FrameRefusal {
                        channel,
                        member,
                        reason,
                        ..
                    } = *refusal;
                    reporter.report(JobEvent::Refused {
                        data: JobEventRefusedData {
                            channel,
                            member,
                            reason,
                        },
                    });
                    // It names no job, and may have been of this one.
                    may_have_missed = true;
                }
                // The queue let go of the job: an ask for its status fails,
                // which ends the follower.
                Heard::AsQueued { job: None, .. } => may_have_missed = true,
                Heard::AsQueued { job: Some(job), .. } => {
                    let (Job::JobPending(types::JobPending { metadata, .. })
                    | Job::JobRunning(types::JobRunning { metadata, .. })
                    | Job::JobComplete(types::JobComplete { metadata, .. })
                    | Job::JobFailed(types::JobFailed { metadata, .. })
                    | Job::JobCancelled(types::JobCancelled { metadata, .. })) = &*job;
                    if metadata.revision <= revision {
                        continue;
                    }
                    revision = metadata.revision;
                    match *job {
                        Job::JobPending(_) => stall_at = None,
                        Job::JobRunning(_) => {
                            stall_at = stall.map(|within| Instant::now() + within);
                        }
                        Job::JobComplete(done) => {
                            return C::of_job(done).ok_or_else(|| {
                                not_the_verbs(&format!("Job {following_id}, as the queue has it,"))
                            });
                        }
                        Job::JobFailed(job) => {
                            return Err(failed(following_id, job.error, job.failure_class));
                        }
                        Job::JobCancelled(_) => return Err(cancelled(following_id)),
                    }
                }
                Heard::Progress(frame) => {
                    if let Some(progress) = frame.progress {
                        reporter.report(JobEvent::Progress { data: progress });
                    }
                    if stall_at.is_some() {
                        stall_at = stall.map(|within| Instant::now() + within);
                    }
                }
                Heard::Complete(frame) => {
                    return C::of_frame(frame).ok_or_else(|| {
                        not_the_verbs(&format!("A job:complete of job {following_id}"))
                    });
                }
                // The queue re-queues the job and another attempt continues
                // it: until that one runs, the job waits.
                Heard::Fail(frame) if frame.will_retry == Some(true) => {
                    stall_at = None;
                    reporter.report(JobEvent::Failed { data: frame });
                }
                // Absent reads as final: a follower that ends early is seen,
                // one that never ends is not.
                Heard::Fail(frame) => {
                    return Err(failed(&frame.job_id, frame.error, frame.failure_class));
                }
                Heard::Cancelled(job_id) => return Err(cancelled(&job_id)),
            }
        }
    }
}
