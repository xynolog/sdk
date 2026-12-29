//! A job a worker holds, from its claim until its attempt is over.

use super::ending::{End, job_error};
use super::worker::{At, Own};
use crate::bus::Bus;
use crate::channels::{Channel, JobCheckpoint, JobReportProgress, JobSettle, MarkCommit};
use crate::errors::{
    BusRequestError, BusRequestErrorCode, RequestFailure, TransportError, TransportErrorCode,
    XynologError,
};
use crate::job_description::parts;
use crate::job_filter::job_matches_filter;
use crate::locked;
use crate::required::read_as;
use crate::trace::{active_in, begun, continued, continuing};
use crate::types::{
    Annotation, CompletedJobSettleCommand, Envelope, FailedJobSettleCommand, FailureClass,
    HeldJobRecord, Instrument, Job, JobAttempt, JobCheckpointCommand, JobClaimReply, JobFailure,
    JobId, JobParams, JobProgress, JobReached, JobReply, JobReportProgressCommand, JobResult,
    JobRunning, JobSettleCommand, JobType, MarkCommitCommand, MarkJobParams, MarkJobResult,
    ReleasedJobSettleCommand, ResourceId, Schema, TraceCarrier, UnitCursor, YieldJobParams,
    YieldJobResult,
};
use opentelemetry::Context;
use serde::Serialize;
use serde_json::Value;
use std::future::Future;
use std::mem::replace;
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::{Arc, Mutex, OnceLock};
use std::time::Duration;
use tokio::sync::{oneshot, watch};
use tokio::time::{Instant, sleep_until};

include!("../generated/held_job.rs");

/// The error of an attempt whose job was dropped before it was ended.
const DROPPED_UNSETTLED: &str = "The worker let go of the job without settling it";

/// A failure this side made: nothing was sent, or what was sent got no
/// further.
fn here(message: String) -> XynologError {
    TransportError::without_response(message, TransportErrorCode::Error).into()
}

fn closed(message: String) -> RequestFailure {
    BusRequestError::new(BusRequestErrorCode::Closed, message).into()
}

// ── The attempt, as its worker's claims know it ─────────────────────────

type Ended = Result<JobReply, RequestFailure>;

/// The attempt a worker has in hand: what its messages name it by, how the
/// job stands as far as it knows, and its end once it has one.
pub(super) struct Holding {
    pub record: HeldJobRecord,
    /// The trace the reply that handed the job over arrived in, or the one
    /// begun for it when that reply arrived in none.
    pub trace: TraceCarrier,
    /// Of the last copy taken of the job.
    revision: AtomicU64,
    /// Whether the work has been signalled: a stop was asked for, or the
    /// attempt is over.
    cancelled: watch::Sender<bool>,
    /// Ended here once, by whoever is first: the job's code, or its worker's
    /// stop. A commit that waits for the record ends with it.
    settled: watch::Sender<bool>,
    end: OnceLock<End>,
    /// Whether it was ended as done.
    completes: AtomicBool,
    /// The call that waits for the answer to the end.
    waits: Mutex<Option<oneshot::Sender<Ended>>>,
    /// Whether its code was handed it.
    handed: AtomicBool,
    /// Whether its stall was reported.
    stall_reported: AtomicBool,
}

impl Holding {
    /// Whether its end has been given.
    pub fn settled(&self) -> bool {
        *self.settled.borrow()
    }

    /// Its end, once it has one.
    pub fn end(&self) -> Option<&End> {
        self.end.get()
    }

    pub fn completes(&self) -> bool {
        self.completes.load(Ordering::SeqCst)
    }

    /// Report its stall. Whether that was done before.
    pub fn reported(&self) -> bool {
        self.stall_reported.swap(true, Ordering::SeqCst)
    }

    /// Give it its end, which is said in `context`. The call that waits for
    /// the answer, or none where it was ended before.
    pub fn settle(
        &self,
        command: JobSettleCommand,
        context: Context,
    ) -> Option<oneshot::Receiver<Ended>> {
        if self.settled.send_replace(true) {
            return None;
        }
        let (answers, answer) = oneshot::channel();
        *locked(&self.waits) = Some(answers);
        let completes = matches!(command, JobSettleCommand::CompletedJobSettleCommand(_));
        self.completes.store(completes, Ordering::SeqCst);
        let _ = self.end.set(End::new(command, context));
        Some(answer)
    }

    /// End it as given back, with nothing more to say of it. False where it
    /// was ended before.
    pub fn release(&self) -> bool {
        let released =
            ReleasedJobSettleCommand::new(self.record.job_id.clone(), self.record.attempt);
        self.settle(
            JobSettleCommand::ReleasedJobSettleCommand(released),
            in_trace_of(&self.trace),
        )
        .is_some()
    }

    /// Its end was answered so.
    pub fn answered(&self, ended: Ended) {
        if let Some(waits) = locked(&self.waits).take() {
            let _ = waits.send(ended);
        }
    }

    /// Nobody says its end any more: the call that waits for the answer
    /// fails as `bus.closed`.
    pub fn let_go(&self) {
        drop(locked(&self.waits).take());
    }

    /// Tell the work, once, that it should stop. An attempt that was ended
    /// is told nothing.
    pub fn signal(&self) {
        if self.settled() {
            return;
        }
        self.cancelled
            .send_if_modified(|cancelled| !replace(cancelled, true));
    }

    /// The job as the queue has it now. The work is told when a stop was
    /// asked for, and when the job no longer runs in this attempt. A copy no
    /// later than the last taken says nothing.
    pub fn stands(&self, job: &Job) {
        let revision = parts(job).0.revision;
        if self.revision.fetch_max(revision, Ordering::SeqCst) >= revision {
            return;
        }
        match job {
            Job::JobRunning(running)
                if running.attempt == self.record.attempt && running.cancel_requested.is_none() => {
            }
            _ => self.signal(),
        }
    }

    pub fn is_of(&self, job_id: &JobId, attempt: JobAttempt) -> bool {
        self.record.job_id == *job_id && self.record.attempt == attempt
    }
}

/// The context of what is said of a job by nobody's code: its own trace.
pub(super) fn in_trace_of(trace: &TraceCarrier) -> Context {
    continued(Some(&trace.traceparent), trace.tracestate.as_deref())
}

// ── The job, as its code holds it ───────────────────────────────────────

/// What a held job is made of, whatever its verb. Dropped without an end, it
/// ends its attempt as `failed`, of no class: code that lets go of its job
/// has not done it, and the job's budget says whether it is tried again. One
/// dropped before its code was handed it is given back.
struct Core {
    own: Arc<Own>,
    holding: Arc<Holding>,
}

impl Core {
    /// What the job sends, sent in the job's trace whatever trace its sender
    /// is in, or none (WORKER-CONTRACT T1). A sender inside a span of the
    /// job's trace, the worker's span for the job, keeps it as the parent of
    /// what it sends; any other sends it continuing the trace the job states.
    async fn in_trace<T>(&self, sending: impl Future<Output = T>) -> T {
        if active_in(&self.holding.trace) {
            sending.await
        } else {
            continuing(Some(&self.holding.trace), sending).await
        }
    }

    /// The claims its messages go by: the client its worker is given to now.
    fn at(&self, saying: &str) -> Result<Arc<At>, XynologError> {
        if self.holding.settled() {
            return Err(self.already_settled(saying));
        }
        self.own.at().ok_or_else(|| {
            closed(format!(
                "Job {} is held by a worker that no client has: it cannot say {saying}",
                self.holding.record.job_id
            ))
            .into()
        })
    }

    fn already_settled(&self, saying: &str) -> XynologError {
        here(format!(
            "Job {} is already settled: it cannot say {saying}",
            self.holding.record.job_id
        ))
    }

    async fn emit<C: Channel>(&self, payload: &C::Payload) -> Result<(), XynologError> {
        let at = self.at(C::NAME)?;
        self.own.active();
        self.in_trace(at.wire.emit::<C>(payload, Envelope::default()))
            .await?;
        Ok(())
    }

    /// End the attempt. The worker's claims say it until it is answered, so
    /// that a caller that waits no longer takes nothing back. It is said in
    /// the trace it was called in, where that is the job's.
    async fn settle(self, command: JobSettleCommand) -> Result<JobReply, XynologError> {
        let context = if active_in(&self.holding.trace) {
            Context::current()
        } else {
            in_trace_of(&self.holding.trace)
        };
        let Some(answer) = self.holding.settle(command, context) else {
            // Its worker stopped, and gave it back, while the work went on.
            return Err(self.already_settled(JobSettle::NAME));
        };
        if self.own.at().is_none() {
            self.holding.let_go();
        }
        self.own.given.notify_one();
        let job_id = self.holding.record.job_id.clone();
        match answer.await {
            Ok(ended) => Ok(ended?),
            Err(_) => Err(closed(format!(
                "The client closed before the end of job {job_id} was answered: the next one its worker is given to says it"
            ))
            .into()),
        }
    }
}

impl Drop for Core {
    fn drop(&mut self) {
        let ended = if self.holding.handed.load(Ordering::SeqCst) {
            let record = &self.holding.record;
            let failed = FailedJobSettleCommand::new(
                record.job_id.clone(),
                record.attempt,
                job_error(DROPPED_UNSETTLED),
            );
            self.holding
                .settle(
                    JobSettleCommand::FailedJobSettleCommand(failed),
                    in_trace_of(&self.holding.trace),
                )
                .is_some()
        } else {
            self.holding.release()
        };
        if ended {
            self.own.given.notify_one();
        }
    }
}

/// A job this worker holds, from its claim until its attempt is over, typed
/// by its verb's description `V`: `MarkJobParams` for a `mark` job,
/// `YieldJobParams` for a `yield` job, which say what it yields. `complete`,
/// `fail` and `release` take it by value: each ends the attempt, and there is
/// no ending it twice. Each returns what the queue answered.
pub struct Held<V> {
    core: Core,
    // Boxed: a `yield` job's description is many times a `mark` job's, and
    // the two are the variants of one `HeldJob`.
    description: Box<V>,
}

/// A `mark` job this worker holds.
pub type HeldMarkJob = Held<MarkJobParams>;
/// A `yield` job this worker holds.
pub type HeldYieldJob = Held<YieldJobParams>;

/// A job as a filter is compared with it: its type and its parameters
/// (jobs/filter-cases.json's `job`).
#[derive(Serialize)]
struct Described<'a> {
    #[serde(rename = "jobType")]
    job_type: JobType,
    params: &'a JobParams,
}

impl<V> Held<V> {
    /// The job as its claim handed it.
    pub fn record(&self) -> &HeldJobRecord {
        &self.core.holding.record
    }

    /// Whether a filter of its worker's accepts it. The dispatcher hands out
    /// only what one does, so a job none accepts is one the two disagree
    /// about.
    pub fn accepted(&self) -> bool {
        let job = Described {
            job_type: self.job_type(),
            params: self.params(),
        };
        self.core
            .own
            .accepts
            .iter()
            .any(|filter| job_matches_filter(filter, &job))
    }

    /// The job's params as its verb's schema reads them, with what the
    /// dispatcher adds left out: read once, as the job was claimed
    /// (WORKER-CONTRACT R3), and never decoded again.
    pub fn description(&self) -> &V {
        &self.description
    }

    /// The trace the job is run in: the one its reply arrived in, or, for a
    /// reply that arrived in none, the one begun for the job as it was read.
    pub fn trace(&self) -> &TraceCarrier {
        &self.core.holding.trace
    }

    /// Whether the work should stop: the current answer, and the change to
    /// it. Somebody asked for a stop, or the attempt is over at the queue.
    /// The work stops where it can, and the worker says `release`.
    pub fn cancelled(&self) -> watch::Receiver<bool> {
        self.core.holding.cancelled.subscribe()
    }

    /// `job:report-progress`. Counts as activity.
    pub async fn progress(&self, progress: JobProgress) -> Result<(), XynologError> {
        let reported =
            JobReportProgressCommand::new(self.job_id().clone(), self.attempt(), progress);
        self.core.emit::<JobReportProgress>(&reported).await
    }

    /// `job:checkpoint`: what a later attempt resumes from. The units
    /// finished, and the furthest each unit begun got, a finished unit's
    /// cursor where it ended. Counts as activity.
    pub async fn checkpoint(
        &self,
        checkpoint: crate::types::JobCheckpoint,
    ) -> Result<(), XynologError> {
        let crate::types::JobCheckpoint {
            completed_units,
            unit_cursors,
        } = checkpoint;
        let reached = JobCheckpointCommand {
            unit_cursors,
            ..JobCheckpointCommand::new(self.job_id().clone(), self.attempt(), completed_units)
        };
        self.core.emit::<JobCheckpoint>(&reached).await
    }

    /// `mark:commit` for this job: a batch of annotations on `resource_id`,
    /// each recorded with `instrument`. It returns `Ok` once the record has
    /// answered that it holds the batch. Counts as activity.
    ///
    /// The gateway taking the message says nothing of the record: a record
    /// that is down discards a batch the gateway accepted, and a job that
    /// counted the batch as done would report work that never landed. So the
    /// commit waits for the record's own answer.
    ///
    /// Where none comes, or one that cannot be read, the batch is sent again,
    /// for up to twice `mark_commit_timeout_ms`. It may be on the record
    /// already, and is then recorded once all the same: an annotation is
    /// recorded once, by its `id`. The record's refusal fails the commit at
    /// once, with its reason. Any other failure is the last sending's own, and
    /// the record may hold the batch in spite of it.
    ///
    /// A commit still waiting when the attempt is ended, or its worker stops,
    /// ends then, as `bus.closed`. To abandon one, drop its future: it is not
    /// sent again.
    pub async fn commit(
        &self,
        resource_id: &ResourceId,
        annotations: Vec<Annotation>,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<(), XynologError> {
        let at = self.core.at(MarkCommit::NAME)?;
        // A batch of no annotations is no commit: there is nothing to establish.
        if annotations.is_empty() {
            return Ok(());
        }
        self.core.own.active();
        let holding = &self.core.holding;
        let batch = MarkCommitCommand {
            instrument,
            job_id: Some(self.job_id().clone()),
            attempt: Some(self.attempt()),
            ..MarkCommitCommand::new(resource_id.clone(), annotations)
        };
        let (mut settled, mut over) = (holding.settled.subscribe(), at.over.subscribe());
        let ended = |what: &str| {
            closed(format!(
                "{what} while {} of job {} waited for the record",
                MarkCommit::NAME,
                holding.record.job_id
            ))
            .into()
        };
        tokio::select! {
            biased;
            _ = settled.wait_for(|settled| *settled) => Err(ended("The attempt was ended")),
            _ = over.wait_for(|over| *over) => Err(ended("The worker stopped")),
            established = self.core.in_trace(establish(&at, &batch)) => Ok(established?),
        }
    }

    /// End the attempt: it could not be done, for `error`, and for the class
    /// of `failure` where that is known. The queue decides whether it is
    /// tried again, and the answer shows it.
    pub async fn fail(
        self,
        error: impl Into<String>,
        failure: JobFailure,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<JobReply, XynologError> {
        let JobFailure {
            completed_units,
            unit_cursors,
            failure_class,
        } = failure;
        let failed = FailedJobSettleCommand {
            instrument,
            failure_class,
            completed_units,
            unit_cursors,
            ..FailedJobSettleCommand::new(
                self.job_id().clone(),
                self.attempt(),
                job_error(&error.into()),
            )
        };
        self.core
            .settle(JobSettleCommand::FailedJobSettleCommand(failed))
            .await
    }

    /// End the attempt: let go of the job, once the work has stopped, with
    /// what it reached: the units it finished, and the furthest each unit
    /// begun got, a finished unit's cursor where it ended. The job is
    /// cancelled when a stop was asked for, and otherwise waits for somebody
    /// again, with no retry spent.
    pub async fn release(
        self,
        reached: Option<JobReached>,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<JobReply, XynologError> {
        let JobReached {
            completed_units,
            unit_cursors,
        } = reached.unwrap_or_default();
        let released = ReleasedJobSettleCommand {
            instrument,
            completed_units,
            unit_cursors,
            ..ReleasedJobSettleCommand::new(self.job_id().clone(), self.attempt())
        };
        self.core
            .settle(JobSettleCommand::ReleasedJobSettleCommand(released))
            .await
    }

    async fn completed(
        self,
        result: JobResult,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<JobReply, XynologError> {
        let completed = CompletedJobSettleCommand {
            instrument,
            result: Some(result),
            ..CompletedJobSettleCommand::new(self.job_id().clone(), self.attempt())
        };
        self.core
            .settle(JobSettleCommand::CompletedJobSettleCommand(completed))
            .await
    }
}

impl Held<MarkJobParams> {
    /// End the attempt: the job is done, with what a `mark` job reports.
    pub async fn complete(
        self,
        result: MarkJobResult,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<JobReply, XynologError> {
        let result = match result {
            MarkJobResult::MarkJobDone(done) => JobResult::MarkJobDone(done),
            MarkJobResult::JobDeclined(declined) => JobResult::JobDeclined(declined),
        };
        self.completed(result, instrument).await
    }
}

impl Held<YieldJobParams> {
    /// End the attempt: the job is done, with what a `yield` job reports: how
    /// its resource was written, what became of the anchored text it was to
    /// add, or a decline.
    pub async fn complete(
        self,
        result: YieldJobResult,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<JobReply, XynologError> {
        let result = match result {
            YieldJobResult::YieldJobDone(done) => JobResult::YieldJobDone(done),
            YieldJobResult::AnchoredTextJobDone(done) => JobResult::AnchoredTextJobDone(done),
            YieldJobResult::JobDeclined(declined) => JobResult::JobDeclined(declined),
        };
        self.completed(result, instrument).await
    }
}

/// Send `batch` until the record answers for it, or until twice
/// `mark_commit` from the call is spent (WORKER-CONTRACT A5). A commit that is
/// over fails as its last sending did.
async fn establish(at: &At, batch: &MarkCommitCommand) -> Result<(), RequestFailure> {
    let each = at.timing.mark_commit;
    let ends = Instant::now() + 2 * each;
    let (mut timed_out, mut unread) = (false, false);
    loop {
        let within = each.min(ends.saturating_duration_since(Instant::now()));
        let failed = match at.wire.request::<MarkCommit>(batch, Some(within)).await {
            Ok(_) => return Ok(()),
            Err(failed) => failed,
        };
        let again = if super::ending::is(&failed, BusRequestErrorCode::Timeout) {
            if replace(&mut timed_out, true) || within < each {
                return Err(failed);
            }
            Duration::ZERO
        } else if super::ending::follows(&failed)
            || (failed.code() == TransportErrorCode::Error.into() && !replace(&mut unread, true))
        {
            at.timing.mark_commit_again
        } else {
            return Err(failed);
        };
        let next = Instant::now() + again;
        if next >= ends {
            return Err(failed);
        }
        sleep_until(next).await;
        // A wait can end late: on a machine that slept, or a busy one.
        if Instant::now() >= ends {
            return Err(failed);
        }
    }
}

/// A job this worker holds, as its verb's: a completion is its verb's, so
/// the verb is matched before `complete` is called. What every held job has,
/// whatever its verb, is also here.
pub enum HeldJob {
    Mark(HeldMarkJob),
    Yield(HeldYieldJob),
}

/// The same call on a held job of either verb.
macro_rules! either {
    ($held:expr, $job:ident => $call:expr) => {
        match $held {
            HeldJob::Mark($job) => $call,
            HeldJob::Yield($job) => $call,
        }
    };
}

impl HeldJob {
    /// Hand it to its code, unless its worker stopped, and gave it back,
    /// before that.
    pub(super) fn hand(self) -> Option<HeldJob> {
        let holding = either!(&self, job => &job.core.holding);
        if holding.settled() {
            return None;
        }
        holding.handed.store(true, Ordering::SeqCst);
        Some(self)
    }

    /// The job as its claim handed it.
    pub fn record(&self) -> &HeldJobRecord {
        either!(self, job => job.record())
    }

    /// Whether a filter of its worker's accepts it.
    pub fn accepted(&self) -> bool {
        either!(self, job => job.accepted())
    }

    pub fn trace(&self) -> &TraceCarrier {
        either!(self, job => job.trace())
    }

    pub fn cancelled(&self) -> watch::Receiver<bool> {
        either!(self, job => job.cancelled())
    }

    pub async fn progress(&self, progress: JobProgress) -> Result<(), XynologError> {
        either!(self, job => job.progress(progress).await)
    }

    pub async fn checkpoint(
        &self,
        checkpoint: crate::types::JobCheckpoint,
    ) -> Result<(), XynologError> {
        either!(self, job => job.checkpoint(checkpoint).await)
    }

    pub async fn commit(
        &self,
        resource_id: &ResourceId,
        annotations: Vec<Annotation>,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<(), XynologError> {
        either!(self, job => job.commit(resource_id, annotations, instrument).await)
    }

    pub async fn fail(
        self,
        error: impl Into<String>,
        failure: JobFailure,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<JobReply, XynologError> {
        either!(self, job => job.fail(error, failure, instrument).await)
    }

    pub async fn release(
        self,
        reached: Option<JobReached>,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<JobReply, XynologError> {
        either!(self, job => job.release(reached, instrument).await)
    }
}

// ── A claim's answer, read ──────────────────────────────────────────────

/// A claimed job's params as its job type's schema reads them, with what
/// the dispatcher adds left out.
enum Description {
    Mark(Box<MarkJobParams>),
    Yield(Box<YieldJobParams>),
}

/// A claimed job's params read as its job type's schema (WORKER-CONTRACT
/// R3), or what its end says of the first fault.
fn description_of(job_type: JobType, params: &JobParams) -> Result<Description, String> {
    let sent = Value::Object(params.rest.clone());
    let not_its = |schema: &str, fault: String| {
        format!(
            "the params of a `{}` job are not `{schema}`'s: {fault}",
            job_type.as_str()
        )
    };
    match job_type {
        JobType::Mark => read_as::<MarkJobParams>(sent)
            .map(|description| Description::Mark(Box::new(description)))
            .map_err(|fault| not_its(MarkJobParams::NAME, fault)),
        JobType::Yield => read_as::<YieldJobParams>(sent)
            .map(|description| Description::Yield(Box::new(description)))
            .map_err(|fault| not_its(YieldJobParams::NAME, fault)),
    }
}

/// The attempt the claim of `own` was answered with, in the trace its answer
/// arrived in, or, when it arrived in none, one of its own, begun here (T1);
/// and the job, for its code. No job where the params are not its job type's:
/// the attempt is ended here, and never run (WORKER-CONTRACT R3). Parameters
/// that are wrong are wrong at every attempt.
pub(super) fn held(
    own: &Arc<Own>,
    claimed: JobClaimReply,
    trace: Option<TraceCarrier>,
) -> Result<(Arc<Holding>, Option<HeldJob>), serde_json::Error> {
    let JobClaimReply { job, context } = claimed;
    let JobRunning {
        metadata,
        mut params,
        attempt,
        cancel_requested,
        ..
    } = job;
    // What a `yield` job is to make its resource from stands beside the job,
    // and is held with the rest of its parameters (R1).
    if let Some(context) = context {
        let context = serde_json::to_value(context)?;
        params.rest.insert("context".to_owned(), context);
    }
    let description = description_of(metadata.r#type, &params);
    let holding = Arc::new(Holding {
        trace: trace.unwrap_or_else(begun),
        revision: AtomicU64::new(metadata.revision),
        cancelled: watch::channel(cancel_requested.is_some()).0,
        settled: watch::channel(false).0,
        end: OnceLock::new(),
        completes: AtomicBool::new(false),
        waits: Mutex::new(None),
        handed: AtomicBool::new(false),
        stall_reported: AtomicBool::new(false),
        record: HeldJobRecord {
            job_id: metadata.id,
            job_type: metadata.r#type,
            resource_id: params.resource_id.clone(),
            params,
            attempt,
            // Both appear on the metadata once an attempt has checkpointed.
            // Absent, each is none.
            completed_units: metadata.completed_units.unwrap_or_default(),
            unit_cursors: metadata.unit_cursors.unwrap_or_default(),
            retry_count: metadata.retry_count,
            max_retries: metadata.max_retries,
        },
    });
    let core = || Core {
        own: own.clone(),
        holding: holding.clone(),
    };
    let job = match description {
        Ok(Description::Mark(description)) => Some(HeldJob::Mark(Held {
            core: core(),
            description,
        })),
        Ok(Description::Yield(description)) => Some(HeldJob::Yield(Held {
            core: core(),
            description,
        })),
        Err(error) => {
            let failed = FailedJobSettleCommand {
                failure_class: Some(FailureClass::Deterministic),
                ..FailedJobSettleCommand::new(
                    holding.record.job_id.clone(),
                    attempt,
                    job_error(&error),
                )
            };
            holding.settle(
                JobSettleCommand::FailedJobSettleCommand(failed),
                in_trace_of(&holding.trace),
            );
            None
        }
    };
    Ok((holding, job))
}

/// Give back an attempt nobody here has the job of. It is said once.
pub(super) async fn give_back(wire: Bus, answer: Duration, job_id: JobId, attempt: JobAttempt) {
    let released = ReleasedJobSettleCommand::new(job_id, attempt);
    let command = JobSettleCommand::ReleasedJobSettleCommand(released);
    let waits = super::ending::Waits {
        answer,
        again: Duration::ZERO,
    };
    End::new(command, in_trace_of(&begun()))
        .say(&wire, waits, watch::channel(true).1)
        .await;
}
