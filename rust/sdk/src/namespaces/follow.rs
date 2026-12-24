//! Following a job from its creation to its end (protocol/contract/JOBS.md
//! § Following a job).
//!
//! A job's progress and its end reach the client that created it as passing
//! frames: a stream that is down when one is published does not carry it
//! later. So a follower that has heard nothing of
//! its job for `job_silence` asks for the job's status, and asks again every
//! `job_status_poll` until the job says something or its status is an end.
//! A reader that fell behind missed an unknown set of frames, which is the
//! same loss, and it asks at once.
//!
//! An ask for the job's status that fails is asked again at the next
//! `job_status_poll` when the retry table's `follow` rule names its code
//! (`crate::retry::FOLLOW`). Any other failure ends the follower with it, a
//! bus or transport error whose code is a `DelegationFailureCode`, and the
//! job is not cancelled: the follower is what ends.
//!
//! The follower listens before it creates the job: a frame of the job can be
//! read from the stream beside the reply that names it. Frames that arrive
//! before the job's id is known are held, and the job's are then handled in
//! the order they came. The reply itself is the follower's first event: it
//! names the job, to `job.cancel` and to `job.status`.
//!
//! A frame of the lifecycle that the follower's reading refuses names no
//! job, so it may be this job's. It is reported once the job's id is known,
//! in the order it came, and it is no word of the job: neither the silence
//! nor a stall deadline starts again for it.
//!
//! A failure the queue will retry is reported and followed past: the job is
//! not over. A failure it will not retry ends the follower with `job.failed`.
//! The dispatcher concludes a job itself where no worker says how it ended,
//! with a `job:conclude`: a cancellation ends the follower with
//! `job.cancelled`, and the conclusion of a job whose worker went silent is
//! read as the `job:fail` it stands for. A follower given a stall deadline
//! that hears nothing for that long asks for the cancellation and ends with
//! `job.stalled`.
//!
//! A job's completion is its verb's (`Completion`): a `mark` job's carries
//! what a `mark` job reports, a `yield` job's what a `yield` job reports. A
//! follower learns of one from a `job:complete` frame, or from the job's
//! status when the stream did not carry the frame, and reads either as its
//! own verb's. One that is another verb's is not the protocol's answer for
//! this job: the follower ends with a transport error, and the job is not
//! said to have failed.

use crate::bus::{delivered, heard, not_the_channels};
use crate::channels::{
    Channel, JobCancelRequested, JobComplete, JobConclude, JobCreate, JobFail, JobReportProgress,
    JobStatusRequested,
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
    self, FailureClass, FrameRefusal, Job, JobCancelRequest, JobCompleteCommand, JobConclusion,
    JobCreateCommand, JobCreatedResult, JobEvent, JobEventRefusedData, JobFailCommand, JobId,
    JobReportProgressCommand, JobStatusRequest, JobStoredResult, MarkJobCompleteCommand,
    YieldJobCompleteCommand,
};
use opentelemetry::context::FutureExt;
use serde::de::DeserializeOwned;
use std::future::Future;
use std::time::Duration;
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
    /// How long the job may say nothing before its follower gives up on it.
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

/// What is said of a job, by channel: by its worker, and by the dispatcher
/// where it concludes the job itself.
const LIFECYCLE: [&str; 4] = [
    JobReportProgress::NAME,
    JobComplete::NAME,
    JobFail::NAME,
    JobConclude::NAME,
];

/// A frame of some job's lifecycle, or the refusal of one.
enum Heard {
    Progress(JobReportProgressCommand),
    Complete(JobCompleteCommand),
    /// A `job:fail`, or a failed conclusion read as the one it stands for.
    Fail(JobFailCommand),
    /// The conclusion of a job that was cancelled, by the job's id.
    Cancelled(JobId),
    Refused(Box<FrameRefusal>),
}

impl Heard {
    /// The job it is of; none for a refusal, which names no job.
    fn job_id(&self) -> Option<&JobId> {
        match self {
            Heard::Progress(frame) => Some(&frame.job_id),
            Heard::Complete(frame) => Some(completed_job(frame)),
            Heard::Fail(frame) => Some(&frame.job_id),
            Heard::Cancelled(job_id) => Some(job_id),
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
    Heard(Box<Heard>),
    /// The reader fell behind: some frames were missed.
    Missed,
    /// The client's bus ended.
    Ended,
    AskDue,
    Status(Result<Box<Job>, RequestFailure>),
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
        job_id: Some(job_id.clone()),
        message,
        failure_class,
    }
    .into()
}

/// How the follower of a cancelled job ends, whether it heard of the
/// cancellation or learned of it from the job's status.
fn cancelled(job_id: &JobId) -> DelegationFailure {
    JobError {
        code: JobErrorCode::Cancelled,
        job_id: Some(job_id.clone()),
        message: "The job was cancelled".to_owned(),
        failure_class: None,
    }
    .into()
}

/// The knowledge base said the job completed, and what it said is not a
/// completion of the verb that was delegated. Nothing says the job failed.
fn not_the_verbs(job_id: &JobId, said_in: &str) -> DelegationFailure {
    TransportError::without_response(
        format!("{said_in} of job {job_id} is not a completion of the verb that was delegated"),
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

    let mut creating: Option<BoxFuture<'_, Result<JobCreatedResult, RequestFailure>>> =
        Some(Box::pin(links.wire.request::<JobCreate>(&create, None)));
    let mut job_id: Option<JobId> = None;
    let mut held: Vec<Heard> = Vec::new();
    let mut ask_at: Option<Instant> = None;
    let mut asking: Option<BoxFuture<'static, Result<Job, RequestFailure>>> = None;
    let mut stall_at = stall.map(|within| Instant::now() + within);

    loop {
        // Frames come first, so one of this job's that is already here is
        // heard before the silence it ends is acted on. Checked here as well,
        // so other jobs' frames, however many, cannot put the deadline off.
        let stalled = stall_at.is_some_and(|deadline| Instant::now() >= deadline);
        let step = tokio::select! {
            biased;
            () = std::future::ready(()), if stalled => Step::Stalled,
            created = when(&mut creating) => Step::Created(created),
            carried = lifecycle.next() => match carried {
                Some(Ok(carried)) => Step::Heard(Box::new(hear(carried)?)),
                Some(Err(Lagged(_))) => Step::Missed,
                None => Step::Ended,
            },
            status = when(&mut asking) => Step::Status(status.map(Box::new)),
            () = at(ask_at) => Step::AskDue,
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
                ask_at = Some(Instant::now() + links.timing.job_silence);
                frames = std::mem::take(&mut held);
            }
            Step::Heard(frame) if job_id.is_none() => held.push(*frame),
            Step::Heard(frame) => frames.push(*frame),
            Step::Ended => {
                return Err(BusRequestError::new(
                    BusRequestErrorCode::Closed,
                    "The client closed while it was following a job",
                )
                .into());
            }
            // What was missed is asked for now rather than after a silence.
            Step::Missed => ask_at = job_id.as_ref().map(|_| Instant::now()),
            Step::AskDue => {
                ask_at = Some(Instant::now() + links.timing.job_status_poll);
                if let (None, Some(job_id)) = (&asking, &job_id) {
                    let links = links.clone();
                    let request = JobStatusRequest {
                        job_id: job_id.clone(),
                    };
                    asking = Some(Box::pin(async move {
                        Ok(links
                            .wire
                            .request::<JobStatusRequested>(&request, None)
                            .await?
                            .response)
                    }));
                }
            }
            Step::Status(Err(failure)) => {
                asking = None;
                let facts = RetryFacts {
                    code: Some(failure.code()),
                    ..RetryFacts::default()
                };
                if !FOLLOW.retryable(&facts) {
                    return Err(failure.into());
                }
            }
            Step::Status(Ok(job)) => {
                asking = None;
                match *job {
                    Job::JobComplete(done) => {
                        let job_id = done.metadata.id.clone();
                        return C::of_job(done).ok_or_else(|| not_the_verbs(&job_id, "The status"));
                    }
                    Job::JobFailed(job) => {
                        return Err(failed(&job.metadata.id, job.error, job.failure_class));
                    }
                    Job::JobCancelled(job) => return Err(cancelled(&job.metadata.id)),
                    Job::JobPending(_) | Job::JobRunning(_) => {}
                }
            }
            Step::Stalled => {
                let Some(within) = stall else { continue };
                // A job whose creation was never answered has no id, and
                // there is nothing to cancel. Asked for on its own task, in
                // the follower's trace: the follower ends here, and the
                // request must outlive it.
                if let Some(stalled) = job_id.clone() {
                    let links = links.clone();
                    let cancelling = async move {
                        let _ = links
                            .request::<JobCancelRequested>(&JobCancelRequest::new(stalled))
                            .await;
                    };
                    tokio::spawn(cancelling.with_current_context());
                }
                return Err(JobError {
                    code: JobErrorCode::Stalled,
                    job_id,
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
                }
                Heard::Progress(frame) => {
                    if let Some(progress) = frame.progress {
                        reporter.report(JobEvent::Progress { data: progress });
                    }
                    ask_at = Some(Instant::now() + links.timing.job_silence);
                    stall_at = stall.map(|within| Instant::now() + within);
                }
                Heard::Complete(frame) => {
                    return C::of_frame(frame)
                        .ok_or_else(|| not_the_verbs(following_id, "A job:complete"));
                }
                // The queue re-queues the job and another attempt continues
                // it. The dead attempt's status is not asked for: the next
                // attempt's first frame starts the silence again. The
                // setback was heard, so the stall deadline starts again:
                // one left running would cancel the attempt that is coming.
                Heard::Fail(frame) if frame.will_retry == Some(true) => {
                    ask_at = None;
                    stall_at = stall.map(|within| Instant::now() + within);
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
