//! A worker's side of the job queue: `job.claim`.
//!
//! A worker is any party that takes jobs and says how each one went. What it
//! promises the dispatcher, and everyone who follows a job, is
//! protocol/contract/WORKER-CONTRACT.md; this module is that contract for Rust,
//! and the worker conformance suite (protocol/conformance/worker) holds it on
//! the wire.
//!
//! THE MODEL. A worker asks the queue at every moment it becomes idle, and
//! never otherwise. `job:claim` carries the jobs it takes; the dispatcher
//! answers with the next pending job that matches one of them, or declines.
//! Queue state is the truth, and no message carries correctness. The idle
//! moments:
//!
//!   - its claims are first read, once the stream is open;
//!   - it settles the job it holds, immediately, with no timer;
//!   - a matching `job:queued` arrives while it holds nothing;
//!   - the stream opens again: every edge into `Open` after the first.
//!
//! `job:queued` is a WAKE-UP with no memory. While the worker holds nothing
//! it causes a claim; while a claim is in flight it sets a bit that earns
//! exactly one more claim, so a wake-up cannot be lost in that window; while
//! a job is held it is ignored, because the settle claims. The check of a
//! wake-up is a PRE-FILTER: an announcement carries the job description less
//! its input, so the worker asks its own claim's question of it,
//! `job_matches_filter`, the comparison the dispatcher makes, and does not
//! spend a round trip to be declined. An announcement the transport refused
//! cannot be compared, so it counts as one that matches.
//!
//! A HELD JOB owns its lifecycle. It says its own start, progress and
//! checkpoints, and it settles once: `complete`, `fail` and `cancel` each
//! take the job by value, say the outcome and release it in one call, so
//! settling twice does not compile. One dropped without being settled is
//! failed.
//!
//! A HELD JOB COMMITS FOR ITSELF. `commit` sends a batch of annotations to
//! the record, citing the job, and returns once the batch is established: the
//! record acknowledged it, or, when no acknowledgement came, answered that
//! the batch's last annotation is on the resource. The job remembers the
//! weakest of what its commits observed and states it when it settles, so a
//! worker says neither which job a batch is for nor how its commits went.
//!
//! A HELD JOB SAYS WHAT EACH CALL WAS GIVEN, AND KEEPS NONE OF IT
//! (WORKER-CONTRACT L9). `start`, `commit`, `complete` and `fail` each take
//! an `instrument`, what the worker did its work with, and send it in their
//! own message: one given `None` sends none, whatever the call before it was
//! given. A failure the SDK sends on its own carries none. Who did the work
//! a worker never says: the knowledge base takes it from the account the
//! worker acts as.
//!
//! The claiming runs on a task of its own, begun when the claims are first
//! read. So a cancellation reaches the held job, a stall is looked for, and
//! every announcement is stamped, while whoever holds the job is busy with
//! the work and reads nothing.
//!
//! EACH JOB HAS A TRACE OF ITS OWN (WORKER-CONTRACT T1). A claim is made on
//! the claiming's own task, where no span of the worker's is current: so it
//! is in no trace, whatever span the job before it was settled in. A held
//! job states the trace its reply arrived in (`trace`), which is the claim's
//! own once the dispatcher has answered in it: a worker opens its span for
//! the job in that trace, so the span, and every message the job sends from
//! inside it, continue the trace that began with the claim. A job whose
//! reply arrived in no trace has one of its own all the same, begun where
//! its reply is read: the trace of no claim and of no other job. Over a
//! transport that records the reply's `bus.recv:job:claimed` span, which a
//! reply in no trace begins with no parent, the reply arrives in that span's
//! trace, sampled as the installed sampler says; one received in no span that
//! recorded it is given a fresh trace, unsampled. A job never
//! sends under no trace: what it sends from code in none, and what the SDK
//! sends for it on its own, a failure for params that are not its job type's
//! or for a stop, is sent in the job's trace.

use crate::bus::{self, Bus, Operation, payload_of};
use crate::channels::{
    BrowseAnnotationRequested, Channel, JobCancel, JobCancelRequested, JobCheckpoint, JobClaim,
    JobComplete, JobFail, JobQueued, JobReportProgress, JobStart, MarkCommit, Request,
};
use crate::errors::{
    BusRequestErrorCode, RequestFailure, TransportError, TransportErrorCode, XynologError,
};
use crate::job_filter::job_matches_filter;
use crate::kept_for_first_reader::KeptForFirstReader;
use crate::locked;
use crate::required::read_as;
use crate::rfc3339::to_the_millisecond;
use crate::timing::{HELD_JOB_STALL, HELD_JOB_STALL_CHECK, JOB_CLAIM_TIMEOUT, MARK_COMMIT_TIMEOUT};
use crate::trace::{active_in, begun, continuing};
use crate::transport::{Events, Transport};
use crate::types::{
    Annotation, AnnotationId, BrowseAnnotationRequest, ClaimOptions, ClaimRefusal,
    DurabilityEvidence, Engine, FailureClass, GatheredContextFocus, GenerationJobParams,
    HeldJobRecord, HeldJobStall, Instrument, JobCancelCommand, JobCancelRequest,
    JobCheckpointCommand, JobClaimCommand, JobCompleteCommand, JobFailCommand, JobFailure,
    JobFilter, JobId, JobMetadata, JobParams, JobProgress, JobReached, JobReportProgressCommand,
    JobRunning, JobStartCommand, JobType, MarkCommitCommand, MarkJobCompleteCommand, MarkJobParams,
    MarkJobResult, ResourceId, Schema, TraceCarrier, UnitCursor, WorkerActiveJob,
    WorkerEngineHealth, WorkerVitals, YieldJobCompleteCommand, YieldJobResult,
};
use crate::types::{ConnectionState, Envelope};
use serde::{Deserialize, Serialize};
use serde_json::Value;
use std::future::Future;
use std::pin::Pin;
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, Mutex};
use std::time::{Duration, SystemTime};
use tokio::sync::{Notify, mpsc, watch};
use tokio::time::{Instant, MissedTickBehavior};

include!("generated/worker_channels.rs");
include!("generated/held_job.rs");

/// How weak an observation of a commit is, as evidence that the batch is on
/// the record. The two a commit is not established by are equally weak: one
/// says the record's answer was not the annotation, the other that nobody
/// answered, and neither says more than the other.
const fn weakness(evidence: DurabilityEvidence) -> u8 {
    match evidence {
        DurabilityEvidence::Acknowledged => 0,
        DurabilityEvidence::ProbeConfirmed => 1,
        DurabilityEvidence::ProbeRefused | DurabilityEvidence::ProbeUnreachable => 2,
    }
}

/// Whether a failed attempt is retried: exactly when its class is one the
/// queue retries and the job has retries left, on the record before the
/// failure is applied. A failure known to be deterministic is not retried:
/// the same request cannot succeed on a second attempt. Neither is an answer
/// the provider withheld: it withholds its answer to the same request again.
/// A failure of no stated class is retried as a transient one is. Every class
/// the spec names is answered here, and one it comes to name does not compile
/// until it is.
///
/// Two places need the answer and they must never disagree: the dispatcher's
/// queue acts on it, and a worker reports it on `job:fail` as `willRetry`, so
/// a follower of the job knows whether the failure it just saw is the end.
/// This is the one implementation in Rust, which the Dispatcher uses too, and
/// protocol/specs/src/jobs/retry-cases.json is the table every language answers alike.
pub fn will_retry_after(metadata: &JobMetadata, failure_class: Option<FailureClass>) -> bool {
    let retried = match failure_class {
        None | Some(FailureClass::Transient) => true,
        Some(FailureClass::Deterministic | FailureClass::Withheld) => false,
    };
    retried && metadata.retry_count < metadata.max_retries
}

/// The waits a worker keeps, each the value of protocol/specs/src/client/timing.json
/// unless its `ClaimOptions` state another.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
struct ClaimTiming {
    /// How long a claim waits for its answer.
    pub job_claim: Duration,
    /// How long a held job may show no activity before it is stalled.
    pub held_job_stall: Duration,
    /// How often a held job is looked at for a stall.
    pub held_job_stall_check: Duration,
    /// How long a commit waits for the record to acknowledge it, and then,
    /// when no acknowledgement came, for the answer to its question.
    pub mark_commit: Duration,
}

impl ClaimTiming {
    fn of(options: &ClaimOptions) -> ClaimTiming {
        let stated = |ms: Option<u64>, table: Duration| ms.map_or(table, Duration::from_millis);
        ClaimTiming {
            job_claim: stated(options.job_claim_timeout_ms, JOB_CLAIM_TIMEOUT),
            held_job_stall: stated(options.held_job_stall_ms, HELD_JOB_STALL),
            held_job_stall_check: stated(options.held_job_stall_check_ms, HELD_JOB_STALL_CHECK),
            mark_commit: stated(options.mark_commit_timeout_ms, MARK_COMMIT_TIMEOUT),
        }
    }
}

/// The error of a job failed because its worker stopped, and not because the
/// work failed.
const STOPPED_WHILE_HELD: &str = "The worker stopped while it held the job";
/// The error of a job whose handle was dropped before it was settled.
const DROPPED_UNSETTLED: &str = "The worker let go of the job without settling it";

fn whole_millis(span: Duration) -> u64 {
    u64::try_from(span.as_millis()).unwrap_or(u64::MAX)
}

/// A failure this side made: nothing was sent, or what was sent got no
/// further.
fn here(message: String) -> XynologError {
    TransportError::without_response(message, TransportErrorCode::Error).into()
}

// ── What the loop and a held job share ──────────────────────────────────

/// A held job as its loop knows it: what its messages name it by, its
/// budget, and whether it has been settled.
struct Holding {
    record: HeldJobRecord,
    /// Which attempt this is, 1-based.
    attempt: u64,
    annotation_id: Option<AnnotationId>,
    budget: JobMetadata,
    /// The trace the reply that handed the job over arrived in, or the one
    /// begun for it when that reply arrived in none.
    trace: TraceCarrier,
    /// Settled once, by whoever is first: the handle, the worker's stop, or
    /// the handle's drop.
    settled: AtomicBool,
    cancelled: watch::Sender<bool>,
    /// The weakest of what this job's commits observed, across every batch
    /// and every resource it committed on: the strongest thing still true of
    /// the job as a whole. None until a batch is committed, and never a
    /// default: a job that commits nothing states nothing.
    durability: Mutex<Option<DurabilityEvidence>>,
}

impl Holding {
    /// Remember `evidence` if it is weaker than what is remembered. Of two
    /// equally weak, the first seen is kept.
    fn observe(&self, evidence: DurabilityEvidence) {
        let mut remembered = locked(&self.durability);
        if remembered.is_none_or(|kept| weakness(evidence) > weakness(kept)) {
            *remembered = Some(evidence);
        }
    }

    /// What this job's commits observed, as its completion states it.
    fn observed(&self) -> Option<DurabilityEvidence> {
        *locked(&self.durability)
    }

    fn fail(
        &self,
        error: &str,
        failure: JobFailure,
        instrument: Option<Vec<Instrument>>,
    ) -> JobFailCommand {
        let will_retry = will_retry_after(&self.budget, failure.failure_class);
        JobFailCommand {
            instrument,
            attempt: Some(self.attempt),
            annotation_id: self.annotation_id.clone(),
            completed_units: failure.completed_units,
            unit_cursors: failure.unit_cursors,
            failure_class: failure.failure_class,
            will_retry: Some(will_retry),
            // Stated only when a commit was not established: what is weaker
            // than any observation that establishes one. Otherwise the
            // failure says nothing of the job's commits.
            durability: self.observed().filter(|observed| {
                weakness(*observed) > weakness(DurabilityEvidence::ProbeConfirmed)
            }),
            ..JobFailCommand::new(
                self.record.resource_id.clone(),
                self.record.job_id.clone(),
                self.record.job_type,
                error,
            )
        }
    }
}

#[derive(Default)]
struct State {
    held: Option<Arc<Holding>>,
    /// Whether a stall has been reported for the job held: one is reported once.
    stall_reported: bool,
    last_queued_event_at: Option<SystemTime>,
    last_claim_at: Option<SystemTime>,
    last_finished_at: Option<SystemTime>,
    /// When the work was last active, by the clock a silence is measured on
    /// and by the one it is told in.
    last_activity: Option<(Instant, SystemTime)>,
    held_since: Option<SystemTime>,
    jobs_completed: u64,
}

struct Inner {
    transport: Arc<dyn Transport>,
    wire: Bus,
    accepts: Vec<JobFilter>,
    timing: ClaimTiming,
    state: Mutex<State>,
    /// An idle moment the loop cannot see for itself: a settle.
    settled: Notify,
    stalls: KeptForFirstReader<HeldJobStall>,
}

impl Inner {
    fn holding(&self) -> bool {
        locked(&self.state).held.is_some()
    }

    /// The work showed it is alive.
    fn active(&self) {
        locked(&self.state).last_activity = Some((Instant::now(), SystemTime::now()));
    }

    /// One of a commit's requests, waited on for `mark_commit`. It fails as a
    /// bus request fails. What answers it is not read: that an answer came
    /// on its result channel is all a commit asks, so the answer is not held
    /// to its type here.
    async fn ask<R: Request>(&self, payload: &R::Payload) -> Result<(), XynologError> {
        bus::request(
            &*self.transport,
            &Operation::of::<R>(),
            payload_of(payload)?,
            self.timing.mark_commit,
        )
        .await?;
        Ok(())
    }

    /// Is the annotation on the resource? Asked of the LAST annotation of a
    /// batch nobody acknowledged, and that is enough: the record appends a
    /// batch in order and stops at the first annotation it cannot append
    /// (WORKER-CONTRACT A5), so the last being there says every one before
    /// it is. One question, where asking of each would be a round trip for
    /// each annotation.
    ///
    /// Every answer but the annotation fails the commit, and the asymmetry is
    /// deliberate. The record appends only the annotations it does not hold,
    /// so a job retried over a batch that had landed costs one more run of
    /// the batch's unit; a wrong "it is there" loses the batch silently,
    /// which is what the acknowledgement exists to prevent. A question nobody
    /// answered is neither yes nor no. It is said as its own observation, and
    /// it does not establish the commit.
    async fn ask_whether_recorded(
        &self,
        resource_id: &ResourceId,
        annotation_id: AnnotationId,
    ) -> DurabilityEvidence {
        let question = BrowseAnnotationRequest {
            resource_id: resource_id.clone(),
            annotation_id,
        };
        match self.ask::<BrowseAnnotationRequested>(&question).await {
            Ok(()) => DurabilityEvidence::ProbeConfirmed,
            // A failure reply is an answer, and not the annotation, so it
            // does not establish the commit: the job says what was observed,
            // and its reader judges. Only `PeerUnavailable` is no answer: it
            // is the gateway's word that no service is connected to give one.
            Err(XynologError::Bus(answered))
                if answered.failure.is_some()
                    && answered.code != BusRequestErrorCode::PeerUnavailable =>
            {
                DurabilityEvidence::ProbeRefused
            }
            Err(_) => DurabilityEvidence::ProbeUnreachable,
        }
    }

    /// `holding` is the job this worker holds, from now.
    fn hold(&self, holding: &Arc<Holding>) {
        let now = SystemTime::now();
        let mut state = locked(&self.state);
        state.held = Some(holding.clone());
        state.stall_reported = false;
        state.last_claim_at = Some(now);
        state.last_activity = Some((Instant::now(), now));
        state.held_since = Some(now);
    }

    /// `holding` is settled, and no longer held.
    fn released(&self, holding: &Arc<Holding>, completed: bool) {
        {
            let mut state = locked(&self.state);
            if !state
                .held
                .as_ref()
                .is_some_and(|held| Arc::ptr_eq(held, holding))
            {
                return;
            }
            let now = SystemTime::now();
            state.held = None;
            state.held_since = None;
            state.last_finished_at = Some(now);
            state.last_activity = Some((Instant::now(), now));
            if completed {
                state.jobs_completed += 1;
            }
        }
        self.settled.notify_one();
    }

    /// Fail `holding` for a reason that is not the work's, unless it is
    /// settled already. The failure states no class, so the record's retry
    /// budget decides what becomes of the job.
    async fn fail_held(&self, holding: &Arc<Holding>, error: &str) {
        if holding.settled.swap(true, Ordering::SeqCst) {
            return;
        }
        let failed = holding.fail(error, JobFailure::default(), None);
        // In the job's trace, whoever stopped or dropped it (T1).
        let sending = self.wire.emit::<JobFail>(&failed, Envelope::default());
        let _ = continuing(Some(&holding.trace), sending).await;
        self.released(holding, false);
    }

    /// A cancellation is the held job's only when it names it, and one that
    /// arrives after the settle signals nothing.
    fn signal_cancellation(&self, job_id: &JobId) {
        let held = locked(&self.state).held.clone();
        if let Some(holding) = held
            && holding.record.job_id == *job_id
            && !holding.settled.load(Ordering::SeqCst)
        {
            holding.cancelled.send_replace(true);
        }
    }

    fn look_for_stall(&self) {
        let stall = {
            let mut state = locked(&self.state);
            let (Some(holding), Some((active, told)), Some(since)) =
                (state.held.clone(), state.last_activity, state.held_since)
            else {
                return;
            };
            let silent_for = active.elapsed();
            if state.stall_reported || silent_for <= self.timing.held_job_stall {
                return;
            }
            state.stall_reported = true;
            HeldJobStall {
                job_id: holding.record.job_id.clone(),
                job_type: holding.record.job_type,
                held_since: to_the_millisecond(since),
                last_activity_at: to_the_millisecond(told),
                silent_for_ms: whole_millis(silent_for),
                threshold_ms: whole_millis(self.timing.held_job_stall),
            }
        };
        self.stalls.say(stall);
    }

    fn vitals(&self) -> WorkerVitals {
        let state = locked(&self.state);
        WorkerVitals {
            last_queued_event_at: state.last_queued_event_at.map(to_the_millisecond),
            last_claim_at: state.last_claim_at.map(to_the_millisecond),
            last_finished_at: state.last_finished_at.map(to_the_millisecond),
            last_activity_at: state
                .last_activity
                .map(|(_, told)| to_the_millisecond(told)),
            active_job: match (&state.held, state.held_since) {
                (Some(holding), Some(since)) => Some(WorkerActiveJob {
                    job_id: holding.record.job_id.clone(),
                    r#type: holding.record.job_type,
                    since: to_the_millisecond(since),
                }),
                _ => None,
            },
            jobs_completed: state.jobs_completed,
        }
    }
}

// ── The held job ────────────────────────────────────────────────────────

/// What a held job is made of, whatever its verb. Dropped without having
/// been settled, it fails its job: the queue retries it at once if its budget
/// allows, where a job nobody answered for would stay `running` until the
/// dispatcher's sweep.
struct Core {
    inner: Arc<Inner>,
    holding: Arc<Holding>,
    /// Whether the job has said anything: `job:start` is its first message.
    begun: AtomicBool,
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

    fn unsettled(&self, saying: &str) -> Result<(), XynologError> {
        if self.holding.settled.load(Ordering::SeqCst) {
            return Err(here(format!(
                "Job {} is already settled: it cannot say {saying}",
                self.holding.record.job_id
            )));
        }
        Ok(())
    }

    /// Say the outcome and release the job, together. The job is released
    /// whether or not the gateway took the message, because a worker that
    /// could not say its outcome must still go on claiming: the dispatcher's
    /// sweep concludes a job whose outcome never arrived.
    async fn settle<C: Channel>(
        self,
        payload: C::Payload,
        completed: bool,
    ) -> Result<(), XynologError> {
        if self.holding.settled.swap(true, Ordering::SeqCst) {
            // Its worker stopped, and failed it, while the work went on.
            return Err(here(format!(
                "Job {} is already settled: it cannot say {}",
                self.holding.record.job_id,
                C::NAME
            )));
        }
        let sent = self
            .in_trace(self.inner.wire.emit::<C>(&payload, Envelope::default()))
            .await;
        self.inner.released(&self.holding, completed);
        sent.map(|_| ()).map_err(XynologError::from)
    }
}

impl Drop for Core {
    fn drop(&mut self) {
        if self.holding.settled.load(Ordering::SeqCst) {
            return;
        }
        let (inner, holding) = (self.inner.clone(), self.holding.clone());
        match tokio::runtime::Handle::try_current() {
            Ok(runtime) => {
                runtime.spawn(async move {
                    inner.fail_held(&holding, DROPPED_UNSETTLED).await;
                });
            }
            // Nothing is left to say it with. The job is released, and the
            // dispatcher's sweep concludes it.
            Err(_) => {
                if !holding.settled.swap(true, Ordering::SeqCst) {
                    inner.released(&holding, false);
                }
            }
        }
    }
}

/// A job this worker holds, from its claim until it settles it, typed by
/// its verb's description `V`: `MarkJobParams` for a `mark` job,
/// `GenerationJobParams` for a `yield` job. `complete`, `fail` and `cancel`
/// take it by value: each says the outcome and releases the job together,
/// and there is no settling it twice. A settle the gateway did not take
/// still releases the job, and is the error returned.
pub struct Held<V> {
    core: Core,
    // Boxed: a `yield` job's description is many times a `mark` job's, and
    // the two are the variants of one `HeldJob`.
    description: Box<V>,
}

/// A `mark` job this worker holds.
pub type HeldMarkJob = Held<MarkJobParams>;
/// A `yield` job this worker holds.
pub type HeldYieldJob = Held<GenerationJobParams>;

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

    /// Whether a filter the job was claimed with accepts it. The dispatcher
    /// hands out only what one does, so a job none accepts is one the two
    /// disagree about.
    pub fn accepted(&self) -> bool {
        let job = Described {
            job_type: self.job_type(),
            params: self.params(),
        };
        self.core
            .inner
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

    /// Which attempt this is, 1-based. Every lifecycle message states it.
    pub fn attempt(&self) -> u64 {
        self.core.holding.attempt
    }

    /// The annotation the job is anchored to: the one a `yield` job's
    /// context is focused on.
    pub fn annotation_id(&self) -> Option<&AnnotationId> {
        self.core.holding.annotation_id.as_ref()
    }

    /// The trace the job is run in: the one its reply arrived in, or, for a
    /// reply that arrived in none, the one begun for the job as it was read.
    pub fn trace(&self) -> &TraceCarrier {
        &self.core.holding.trace
    }

    /// Whether a cancellation has named this job: the current answer, and
    /// the change to it. The work stops where it can, and the worker says
    /// `cancel`.
    pub fn cancelled(&self) -> watch::Receiver<bool> {
        self.core.holding.cancelled.subscribe()
    }

    /// `job:start`: the job's first message, said once.
    pub async fn start(&self, instrument: Option<Vec<Instrument>>) -> Result<(), XynologError> {
        self.core.unsettled(JobStart::NAME)?;
        if self.core.begun.swap(true, Ordering::SeqCst) {
            return Err(here(format!(
                "job:start is a held job's first message, said once: job {} has already said more",
                self.job_id()
            )));
        }
        let holding = &self.core.holding;
        let started = JobStartCommand {
            instrument,
            annotation_id: holding.annotation_id.clone(),
            attempt: Some(holding.attempt),
            ..JobStartCommand::new(
                holding.record.resource_id.clone(),
                holding.record.job_id.clone(),
                holding.record.job_type,
            )
        };
        self.core
            .in_trace(
                self.core
                    .inner
                    .wire
                    .emit::<JobStart>(&started, Envelope::default()),
            )
            .await?;
        Ok(())
    }

    /// `job:report-progress`. Counts as activity.
    pub async fn progress(&self, progress: JobProgress) -> Result<(), XynologError> {
        self.core.unsettled(JobReportProgress::NAME)?;
        self.core.begun.store(true, Ordering::SeqCst);
        self.core.inner.active();
        let holding = &self.core.holding;
        let percentage = progress.percentage;
        let reported = JobReportProgressCommand {
            attempt: Some(holding.attempt),
            annotation_id: holding.annotation_id.clone(),
            progress: Some(JobProgress {
                annotation_id: holding
                    .annotation_id
                    .clone()
                    .or(progress.annotation_id.clone()),
                ..progress
            }),
            ..JobReportProgressCommand::new(
                holding.record.resource_id.clone(),
                holding.record.job_id.clone(),
                holding.record.job_type,
                percentage,
            )
        };
        self.core
            .in_trace(
                self.core
                    .inner
                    .wire
                    .emit::<JobReportProgress>(&reported, Envelope::default()),
            )
            .await?;
        Ok(())
    }

    /// `job:checkpoint`: what a later attempt resumes from. The units
    /// finished, and the furthest each unit begun got, a finished unit's
    /// cursor where it ended. Counts as activity.
    pub async fn checkpoint(
        &self,
        checkpoint: crate::types::JobCheckpoint,
    ) -> Result<(), XynologError> {
        self.core.unsettled(JobCheckpoint::NAME)?;
        self.core.begun.store(true, Ordering::SeqCst);
        self.core.inner.active();
        let crate::types::JobCheckpoint {
            completed_units,
            unit_cursors,
        } = checkpoint;
        let reached = JobCheckpointCommand {
            unit_cursors,
            ..JobCheckpointCommand::new(self.job_id().clone(), completed_units)
        };
        self.core
            .in_trace(
                self.core
                    .inner
                    .wire
                    .emit::<JobCheckpoint>(&reached, Envelope::default()),
            )
            .await?;
        Ok(())
    }

    /// `mark:commit` for this job: a batch of annotations on `resource_id`,
    /// each recorded with `instrument`. It returns `Ok` once the batch is
    /// established.
    ///
    /// It sends the batch to the record and WAITS for the record to say it
    /// has it. The gateway taking the message says nothing of the record: a
    /// record that is down discards a batch the gateway accepted, and a job
    /// that counted the batch as done would report work that never landed.
    ///
    /// A commit the record does not acknowledge in time is not thereby lost.
    /// If the gateway goes down after the record appended the batch, the
    /// acknowledgement cannot be routed, and a job failed on that would be
    /// failed over annotations that are on the record. So the outcome follows
    /// what the record holds, and not the arrival of a message: the record
    /// is asked. A batch is never sent a second time to find out. That would
    /// double the work, and where the acknowledgement was lost because the
    /// gateway is down, the second commit would only time out as the first
    /// did.
    ///
    /// A commit that was not established fails as its unanswered request
    /// did, with that request's own failure. What was observed leaves by the
    /// job's settle, the one place it can still be told.
    pub async fn commit(
        &self,
        resource_id: &ResourceId,
        annotations: Vec<Annotation>,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<(), XynologError> {
        self.core.unsettled(MarkCommit::NAME)?;
        // A batch of no annotations is no commit: there is nothing to establish.
        let Some(last) = annotations.last().map(|last| last.id.clone()) else {
            return Ok(());
        };
        let (inner, holding) = (&self.core.inner, &self.core.holding);
        let batch = MarkCommitCommand {
            instrument,
            job_id: Some(holding.record.job_id.clone()),
            ..MarkCommitCommand::new(resource_id.clone(), annotations)
        };
        let unanswered = match self.core.in_trace(inner.ask::<MarkCommit>(&batch)).await {
            Ok(()) => {
                holding.observe(DurabilityEvidence::Acknowledged);
                return Ok(());
            }
            // The record's refusal, and every other failure of the request,
            // is the commit's failure as it is. Only an acknowledgement that
            // did not arrive leaves what the record holds unknown.
            Err(XynologError::Bus(unanswered))
                if unanswered.code == BusRequestErrorCode::Timeout =>
            {
                unanswered
            }
            Err(failed) => return Err(failed),
        };
        let observed = self
            .core
            .in_trace(inner.ask_whether_recorded(resource_id, last))
            .await;
        holding.observe(observed);
        if observed == DurabilityEvidence::ProbeConfirmed {
            Ok(())
        } else {
            Err(unanswered.into())
        }
    }

    /// Settle: `job:fail`. It says whether the queue will retry, from the
    /// record's budget and the failure's class, and what a commit that was
    /// not established observed.
    pub async fn fail(
        self,
        error: impl Into<String>,
        failure: JobFailure,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<(), XynologError> {
        let failed = self.core.holding.fail(&error.into(), failure, instrument);
        self.core.settle::<JobFail>(failed, false).await
    }

    /// Settle: `job:cancel`, once the work has stopped for a cancellation,
    /// with what it reached: the units it finished, and the furthest each
    /// unit begun got, a finished unit's cursor where it ended.
    pub async fn cancel(self, reached: Option<JobReached>) -> Result<(), XynologError> {
        let holding = &self.core.holding;
        let JobReached {
            completed_units,
            unit_cursors,
        } = reached.unwrap_or_default();
        let cancelled = JobCancelCommand {
            annotation_id: holding.annotation_id.clone(),
            completed_units,
            unit_cursors,
            ..JobCancelCommand::new(
                holding.record.resource_id.clone(),
                holding.record.job_id.clone(),
                holding.record.job_type,
            )
        };
        self.core.settle::<JobCancel>(cancelled, false).await
    }
}

impl Held<MarkJobParams> {
    /// Settle: `job:complete`, with what a `mark` job reports, and how its
    /// commits were established.
    pub async fn complete(
        self,
        result: MarkJobResult,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<(), XynologError> {
        let holding = &self.core.holding;
        let completed = MarkJobCompleteCommand {
            instrument,
            attempt: Some(holding.attempt),
            result: Some(result),
            durability: holding.observed(),
            ..MarkJobCompleteCommand::new(
                holding.record.resource_id.clone(),
                holding.record.job_id.clone(),
            )
        };
        self.core
            .settle::<JobComplete>(JobCompleteCommand::MarkJobCompleteCommand(completed), true)
            .await
    }
}

impl Held<GenerationJobParams> {
    /// Settle: `job:complete`, with what a `yield` job reports, and how its
    /// commits were established.
    pub async fn complete(
        self,
        result: YieldJobResult,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<(), XynologError> {
        let holding = &self.core.holding;
        let completed = YieldJobCompleteCommand {
            instrument,
            attempt: Some(holding.attempt),
            annotation_id: holding.annotation_id.clone(),
            result: Some(result),
            durability: holding.observed(),
            ..YieldJobCompleteCommand::new(
                holding.record.resource_id.clone(),
                holding.record.job_id.clone(),
            )
        };
        self.core
            .settle::<JobComplete>(JobCompleteCommand::YieldJobCompleteCommand(completed), true)
            .await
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
    /// Whether the job is settled already: its worker stopped, and failed
    /// it, before it was handed out.
    fn settled(&self) -> bool {
        either!(self, job => job.core.holding.settled.load(Ordering::SeqCst))
    }

    /// The job as its claim handed it.
    pub fn record(&self) -> &HeldJobRecord {
        either!(self, job => job.record())
    }

    /// Whether a filter the job was claimed with accepts it.
    pub fn accepted(&self) -> bool {
        either!(self, job => job.accepted())
    }

    pub fn attempt(&self) -> u64 {
        either!(self, job => job.attempt())
    }

    pub fn annotation_id(&self) -> Option<&AnnotationId> {
        either!(self, job => job.annotation_id())
    }

    pub fn trace(&self) -> &TraceCarrier {
        either!(self, job => job.trace())
    }

    pub fn cancelled(&self) -> watch::Receiver<bool> {
        either!(self, job => job.cancelled())
    }

    pub async fn start(&self, instrument: Option<Vec<Instrument>>) -> Result<(), XynologError> {
        either!(self, job => job.start(instrument).await)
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
    ) -> Result<(), XynologError> {
        either!(self, job => job.fail(error, failure, instrument).await)
    }

    pub async fn cancel(self, reached: Option<JobReached>) -> Result<(), XynologError> {
        either!(self, job => job.cancel(reached).await)
    }
}

/// A claimed job's params as its job type's schema reads them, with what
/// the dispatcher adds left out.
enum Description {
    Mark(Box<MarkJobParams>),
    Yield(Box<GenerationJobParams>),
}

impl Description {
    /// The annotation the job is anchored to: the one a `yield` job's
    /// context is focused on. A `yield` job focused on a resource is
    /// anchored to none, and so is a `mark` job.
    fn anchor(&self) -> Option<AnnotationId> {
        match self {
            Description::Mark(_) => None,
            Description::Yield(generation) => match &generation.context.focus {
                GatheredContextFocus::Annotation(focus) => Some(focus.annotation.id.clone()),
                GatheredContextFocus::Resource(_) => None,
            },
        }
    }
}

/// A claimed job's params read as its job type's schema (WORKER-CONTRACT
/// R3), or what its `job:fail` says of the first fault.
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
        JobType::Yield => read_as::<GenerationJobParams>(sent)
            .map(|description| Description::Yield(Box::new(description)))
            .map_err(|fault| not_its(GenerationJobParams::NAME, fault)),
    }
}

/// Which attempt a claimed job's is, 1-based.
fn attempt_of(metadata: &JobMetadata) -> u64 {
    metadata.retry_count.saturating_add(1)
}

/// Hold the job a claim was answered with, as its verb's, described as its
/// params were read, in `trace`, its own.
fn held(
    inner: &Arc<Inner>,
    metadata: JobMetadata,
    params: JobParams,
    description: Description,
    trace: TraceCarrier,
) -> (Arc<Holding>, HeldJob) {
    let holding = Arc::new(Holding {
        attempt: attempt_of(&metadata),
        annotation_id: description.anchor(),
        trace,
        settled: AtomicBool::new(false),
        cancelled: watch::channel(false).0,
        durability: Mutex::new(None),
        record: HeldJobRecord {
            job_id: metadata.id.clone(),
            job_type: metadata.r#type,
            resource_id: params.resource_id.clone(),
            params,
            // Both appear on the metadata once an attempt has checkpointed.
            // Absent, each is none.
            completed_units: metadata.completed_units.clone().unwrap_or_default(),
            unit_cursors: metadata.unit_cursors.clone().unwrap_or_default(),
            retry_count: metadata.retry_count,
            max_retries: metadata.max_retries,
        },
        budget: metadata,
    });
    let core = Core {
        inner: inner.clone(),
        holding: holding.clone(),
        begun: AtomicBool::new(false),
    };
    let job = match description {
        Description::Mark(description) => HeldJob::Mark(Held { core, description }),
        Description::Yield(description) => HeldJob::Yield(Held { core, description }),
    };
    (holding, job)
}

// ── The loop ────────────────────────────────────────────────────────────

enum ClaimOutcome {
    Job(Arc<Holding>, Box<HeldJob>),
    /// A job whose params are not its job type's, failed at once and never
    /// run (WORKER-CONTRACT R3).
    Failed,
    Declined,
    Refused(ClaimRefusal),
}

/// Ask once. A claim names fields of the job description, never a job id. A
/// reply that does not read as a claimed job is refused here and never run
/// (WORKER-CONTRACT C9): it names no job id, no job type or no parameters.
/// One whose params are not its job type's is failed here and never run
/// (R3): parameters that are wrong are wrong at every attempt.
async fn claim_next(inner: Arc<Inner>) -> ClaimOutcome {
    let claim = JobClaimCommand::new(inner.accepts.clone());
    match inner
        .wire
        .result::<JobClaim>(&claim, inner.timing.job_claim)
        .await
    {
        Ok(claimed) => {
            // The job's trace: the one its reply arrived in, or, when it
            // arrived in none, one of its own, begun here (T1).
            let trace = claimed.trace.unwrap_or_else(begun);
            let JobRunning {
                metadata, params, ..
            } = claimed.payload.response;
            match description_of(metadata.r#type, &params) {
                Ok(description) => {
                    let (holding, job) = held(&inner, metadata, params, description, trace);
                    ClaimOutcome::Job(holding, Box::new(job))
                }
                Err(error) => {
                    let class = FailureClass::Deterministic;
                    let failed = JobFailCommand {
                        attempt: Some(attempt_of(&metadata)),
                        failure_class: Some(class),
                        will_retry: Some(will_retry_after(&metadata, Some(class))),
                        ..JobFailCommand::new(
                            params.resource_id,
                            metadata.id,
                            metadata.r#type,
                            error,
                        )
                    };
                    // In the job's trace, as every message the job sends is (T1).
                    let sending = inner.wire.emit::<JobFail>(&failed, Envelope::default());
                    let _ = continuing(Some(&trace), sending).await;
                    ClaimOutcome::Failed
                }
            }
        }
        Err(RequestFailure::Bus(refused)) if refused.code == BusRequestErrorCode::NonePending => {
            ClaimOutcome::Declined
        }
        Err(RequestFailure::Bus(refused)) => ClaimOutcome::Refused(ClaimRefusal {
            code: Some(refused.code),
            message: refused.message,
        }),
        Err(RequestFailure::Transport(failure)) => ClaimOutcome::Refused(ClaimRefusal {
            code: None,
            message: failure.to_string(),
        }),
    }
}

type Claiming = Pin<Box<dyn Future<Output = ClaimOutcome> + Send>>;

/// The claim in flight, answered; or never, when none is.
async fn answered(claim: &mut Option<Claiming>) -> ClaimOutcome {
    match claim {
        Some(claim) => claim.as_mut().await,
        None => std::future::pending().await,
    }
}

type Handed = Result<HeldJob, ClaimRefusal>;

/// One worker's claiming, from the first read of its claims until it stops,
/// its reader is gone, or its stream has ended.
async fn run(inner: Arc<Inner>, out: mpsc::Sender<Handed>, mut stop: watch::Receiver<bool>) {
    let transport = inner.transport.clone();
    // A worker on a stream that does not name these would never be answered,
    // woken or told of a cancellation, with nothing to show for it.
    let unnamed: Vec<&str> = JOB_CLAIM_CHANNELS
        .iter()
        .copied()
        .filter(|channel| !transport.is_subscribed(channel))
        .collect();
    // Both broadcasts are read as they come, and not as this SDK types them:
    // the comparison of an announcement with a filter knows no field by
    // name, so a job this SDK cannot type still wakes a worker whose claim it
    // matches.
    let streams = (
        transport.frames(JobQueued::NAME),
        transport.frames(JobCancelRequested::NAME),
    );
    let (mut queued, mut cancels) = match streams {
        (Ok(queued), Ok(cancels)) if unnamed.is_empty() => (queued, cancels),
        _ => {
            let _ = out
                .send(Err(ClaimRefusal {
                    code: Some(BusRequestErrorCode::Unsubscribed),
                    message: format!(
                        "This transport's stream does not name {}: a worker on it would never be answered, woken or told of a cancellation. Give the transport JOB_CLAIM_CHANNELS.",
                        if unnamed.is_empty() { JOB_CLAIM_CHANNELS.join(", ") } else { unnamed.join(", ") }
                    ),
                }))
                .await;
            inner.stalls.end();
            return;
        }
    };

    // The stream opening again is an edge into `Open` after the first
    // observation. The first observation decides whether the first claim is
    // made now or waits for the stream to open: a claim on a closed stream
    // would only be refused here.
    let mut state = transport.state();
    let mut was_open = *state.borrow_and_update() == ConnectionState::Open;
    // An idle moment asks for a claim. One claim is in flight at a time, and
    // a wake-up that arrives during it is honoured with exactly one more.
    let mut want = was_open;
    let mut wake_pending = false;
    let mut claim: Option<Claiming> = None;
    let check = inner.timing.held_job_stall_check;
    let mut stall = tokio::time::interval_at(Instant::now() + check, check);
    stall.set_missed_tick_behavior(MissedTickBehavior::Delay);

    loop {
        if want {
            want = false;
            if inner.holding() {
                // Holding a job: the settle claims. Nothing to remember.
            } else if claim.is_some() {
                wake_pending = true;
            } else {
                wake_pending = false;
                claim = Some(Box::pin(claim_next(inner.clone())));
            }
        }
        tokio::select! {
            biased;
            _ = stop.changed() => break,
            _ = out.closed() => break,
            outcome = answered(&mut claim) => {
                claim = None;
                let again = match outcome {
                    ClaimOutcome::Job(holding, job) => {
                        inner.hold(&holding);
                        // With no reader left the job is dropped, which fails it.
                        if out.send(Ok(*job)).await.is_err() {
                            break;
                        }
                        // A wake-up that arrived during the claim is moot: the settle claims.
                        false
                    }
                    // Failed at once, the job is settled: the worker goes on claiming.
                    ClaimOutcome::Failed => true,
                    ClaimOutcome::Declined => wake_pending,
                    ClaimOutcome::Refused(refusal) => {
                        if out.send(Err(refusal)).await.is_err() {
                            break;
                        }
                        wake_pending
                    }
                };
                wake_pending = false;
                want = again;
            }
            announced = queued.next() => match announced {
                Some(Ok(Ok(announced))) => {
                    // Every announcement received is stamped, before any filtering.
                    locked(&inner.state).last_queued_event_at = Some(SystemTime::now());
                    let announced = Value::Object(announced.bus_frame.payload);
                    want = inner
                        .accepts
                        .iter()
                        .any(|filter| job_matches_filter(filter, &announced));
                }
                // An announcement refused was received all the same, and no
                // filter can be compared with what cannot be read: it wakes
                // the worker as one that matches would.
                Some(Ok(Err(_))) => {
                    locked(&inner.state).last_queued_event_at = Some(SystemTime::now());
                    want = true;
                }
                // The stream fell behind, and what it missed may have been a
                // wake-up: the queue is asked.
                Some(Err(_)) => want = true,
                None => break,
            },
            request = cancels.next() => match request {
                Some(Ok(Ok(request))) => {
                    if let Ok(named) = JobCancelRequest::deserialize(&Value::Object(request.bus_frame.payload)) {
                        inner.signal_cancellation(&named.job_id);
                    }
                }
                // A cancellation missed is not known, and one refused names no
                // job to trust.
                Some(Ok(Err(_)) | Err(_)) => {}
                None => break,
            },
            changed = state.changed() => {
                if changed.is_err() {
                    break;
                }
                let open = *state.borrow_and_update() == ConnectionState::Open;
                want = open && !was_open;
                was_open = open;
            }
            _ = inner.settled.notified() => want = true,
            _ = stall.tick() => inner.look_for_stall(),
        }
    }

    // A claim still in flight may yet be answered with a job, which is this
    // worker's at the dispatcher from that moment, with nobody here left to
    // run it: it is failed, and not left held by nobody.
    if let Some(claim) = claim
        && let ClaimOutcome::Job(holding, job) = claim.await
    {
        inner.fail_held(&holding, STOPPED_WHILE_HELD).await;
        drop(job);
    }
    inner.stalls.end();
}

/// A worker's claims, from `job.claim`: each job the worker comes to hold,
/// one at a time, and each claim that was refused. The next job is claimed
/// when the one held is settled.
///
/// Claiming begins when the claims are first read (`next`). It ends when
/// `stop` is called, when the claims are dropped, or when the transport's
/// stream ends.
///
/// Every method takes `&self`, so one task can read the claims while another
/// reads the worker's vitals, watches for a stall, or stops it. Two readers
/// take turns: a job is handed to one of them.
pub struct Claims {
    inner: Arc<Inner>,
    /// What the claiming hands out through, until the claiming has begun.
    out: Mutex<Option<mpsc::Sender<Handed>>>,
    handed: tokio::sync::Mutex<mpsc::Receiver<Handed>>,
    stop: watch::Sender<bool>,
}

impl Claims {
    pub(crate) fn new(transport: Arc<dyn Transport>, wire: Bus, options: ClaimOptions) -> Claims {
        let (out, handed) = mpsc::channel(1);
        Claims {
            inner: Arc::new(Inner {
                wire,
                transport,
                timing: ClaimTiming::of(&options),
                accepts: options.accepts,
                state: Mutex::new(State::default()),
                settled: Notify::new(),
                stalls: KeptForFirstReader::new(),
            }),
            out: Mutex::new(Some(out)),
            handed: tokio::sync::Mutex::new(handed),
            stop: watch::channel(false).0,
        }
    }

    /// The next job this worker holds, or the next claim it was refused.
    /// `None` once the claiming has ended. A refusal does not end it: the
    /// worker waits for its next idle moment, and what the refusal means is
    /// its host's to judge.
    pub async fn next(&self) -> Option<Handed> {
        let out = locked(&self.out).take();
        if let Some(out) = out {
            tokio::spawn(run(self.inner.clone(), out, self.stop.subscribe()));
        }
        let mut handed = self.handed.lock().await;
        loop {
            match handed.recv().await {
                // Claimed, and failed by the worker's stop before anybody read it.
                Some(Ok(job)) if job.settled() => {}
                next => return next,
            }
        }
    }

    /// What this worker can say of itself now.
    pub fn vitals(&self) -> WorkerVitals {
        self.inner.vitals()
    }

    /// What a host's health answer says of the engine that claims through
    /// this: which engine it is, the jobs it claims, and its vitals.
    /// `WorkerVitals` is `WorkerEngineHealth` but for those two, so a member
    /// either gains or loses fails to compile here.
    pub fn health(&self, engine: Engine) -> WorkerEngineHealth {
        let WorkerVitals {
            last_queued_event_at,
            last_claim_at,
            last_finished_at,
            last_activity_at,
            active_job,
            jobs_completed,
        } = self.vitals();
        WorkerEngineHealth {
            engine,
            jobs: self.inner.accepts.clone(),
            last_queued_event_at,
            last_claim_at,
            last_finished_at,
            last_activity_at,
            active_job,
            jobs_completed,
        }
    }

    /// Each held job that has shown no activity for `held_job_stall`,
    /// reported once. The first reader is given the latest
    /// `ERRORS_KEPT_FOR_FIRST_READER_COUNT` reported before it came, in
    /// order, the oldest dropped beyond that; each later one, those reported
    /// from then on. It ends when the claiming does, and what is still kept
    /// then is dropped: a reader who comes after that is given nothing.
    pub fn stalled(&self) -> Events<HeldJobStall> {
        self.inner.stalls.read()
    }

    /// Stop claiming. A job still held is failed first, and this returns
    /// once that has been said, or could not be.
    pub async fn stop(&self) {
        // Claiming that never began never will, and what was begun ends:
        // either way nothing more is handed out.
        drop(locked(&self.out).take());
        self.stop.send_replace(true);
        let held = locked(&self.inner.state).held.clone();
        if let Some(holding) = held {
            self.inner.fail_held(&holding, STOPPED_WHILE_HELD).await;
        }
        self.inner.stalls.end();
    }
}
