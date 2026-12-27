//! A worker's side of the job queue: `job.claim`.
//!
//! A worker is any party that takes jobs and says how each one went. What it
//! promises the dispatcher, and everyone who follows a job, is
//! protocol/contract/WORKER-CONTRACT.md; this module is that contract for Rust,
//! and the worker conformance suite (protocol/conformance/worker) holds it on
//! the wire.
//!
//! THE MODEL. A program makes a `Worker` for each of its loops, and gives it
//! to `job.claim` of the client it has. The client says which workers it was
//! given, and each then asks the queue for a job at every moment it becomes
//! idle, and never otherwise. The dispatcher answers with a job the worker
//! takes, which it holds from then on, or declines. Queue state is the truth,
//! and no message carries correctness. The idle moments:
//!
//!   - its client's list of workers is answered, and the worker holds
//!     nothing. The client says the list as its claims are first read, and
//!     again when its stream opens again;
//!   - the end of its attempt is answered;
//!   - an announcement wakes it: of a job that waits and that it takes, or of
//!     one that it is said to hold and does not.
//!
//! An announcement (`job:announce`) is a WAKE-UP with no memory. While the
//! worker holds nothing it causes a claim; while a claim is in flight it earns
//! exactly one more, so a wake-up cannot be lost in that window; while a job
//! is held it causes none, because the end of the attempt does. The check of a
//! wake-up is a PRE-FILTER: the worker asks its own filters' question of the
//! job, `job_matches_filter`, the comparison the dispatcher makes, and does
//! not spend a round trip to be declined. An announcement the transport
//! refused cannot be compared, so it counts as one that matches.
//!
//! AN ATTEMPT ENDS ONCE. `complete`, `fail` and `release` each take the held
//! job by value, so ending it twice does not compile. An end is said until it
//! is answered, and the worker holds the job until then: work that is done is
//! not lost because nobody could write that it is. The call returns the
//! queue's answer. A job dropped without an end is failed.
//!
//! THE JOB IN HAND IS THE WORKER'S, not its client's. An end that was not
//! answered before the client closed fails its call as `bus.closed`, and the
//! next client the worker is given to says it, before the worker claims.
//!
//! A HELD JOB IS FOLLOWED. The dispatcher stops no job: somebody asks for a
//! stop, the job says so, and the worker stops. The claims read each
//! announcement of the job held, and ask for its status when they may have
//! missed one. The work is told of a stop, and of an attempt that is over at
//! the queue, by `cancelled`.
//!
//! A HELD JOB COMMITS FOR ITSELF. `commit` sends a batch of annotations to
//! the record, citing the job and the attempt, and returns once the record
//! has answered. A batch nobody answered for is sent again, which records
//! nothing twice, and nothing else is asked. So a worker says neither which
//! job a batch is for nor how its commits went.
//!
//! A HELD JOB SAYS WHAT EACH CALL WAS GIVEN, AND KEEPS NONE OF IT
//! (WORKER-CONTRACT L8). `commit`, `complete`, `fail` and `release` each take
//! an `instrument`, what the worker did its work with, and send it in their
//! own message: one given `None` sends none, whatever the call before it was
//! given. An end the SDK says on its own carries none. Who did the work a
//! worker never says: the knowledge base takes it from the account the worker
//! acts as.
//!
//! The claiming runs on a task of its own, begun when the claims are first
//! read. So a stop reaches the held job, a stall is looked for, and every
//! announcement is read, while whoever holds the job is busy with the work
//! and reads nothing.
//!
//! EACH JOB HAS A TRACE OF ITS OWN (WORKER-CONTRACT T1). A claim is made on
//! the claiming's own task, where no span of the worker's is current: so it
//! is in no trace, whatever span the job before it was ended in. A held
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
//! sends for it on its own, is sent in the job's trace.

mod ending;
mod held;
mod roster;
mod worker;

pub use held::{Held, HeldJob, HeldMarkJob, HeldYieldJob};
pub(crate) use roster::Roster;
pub use worker::Worker;

use crate::bus::decoded;
use crate::channels::{Channel, JobAnnounce, JobClaim, JobStatusRequested};
use crate::errors::{BusRequestErrorCode, RequestFailure};
use crate::job_filter::job_matches_filter;
use crate::kept_for_first_reader::KeptForFirstReader;
use crate::locked;
use crate::timing::{
    ERRORS_KEPT_FOR_FIRST_READER_COUNT, HELD_JOB_STALL, HELD_JOB_STALL_CHECK, JOB_CLAIM_TIMEOUT,
    MARK_COMMIT_AGAIN, MARK_COMMIT_TIMEOUT,
};
use crate::trace::continuing;
use crate::transport::{BoxFuture, Events, Frames};
use crate::types::{
    ClaimOptions, ClaimRefusal, HeldJobStall, Job, JobClaimCommand, JobHeld, JobReply,
    JobStatusRequest, WorkerEngineHealth, WorkerVitals,
};
use ending::{Waits, follows, is};
use held::Holding;
use roster::Told;
use serde_json::{Map, Value, json};
use std::collections::VecDeque;
use std::future::Future;
use std::mem::{replace, take};
use std::sync::{Arc, Mutex};
use std::time::Duration;
use tokio::sync::{Notify, mpsc, watch};
use tokio::task::JoinSet;
use tokio::time::{Instant, Interval, MissedTickBehavior, timeout};
use worker::{At, Own};

include!("generated/worker_channels.rs");

/// The waits a worker keeps, each the value of protocol/specs/src/client/timing.json
/// unless its `ClaimOptions` state another.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
struct ClaimTiming {
    /// How long a claim, a list of workers or the end of an attempt waits for
    /// its answer.
    pub job_claim: Duration,
    /// How long a held job may show no activity before it is stalled.
    pub held_job_stall: Duration,
    /// How often a held job is looked at for a stall.
    pub held_job_stall_check: Duration,
    /// How long one sending of a commit waits for the record's answer. The
    /// commit has twice this, from its call.
    pub mark_commit: Duration,
    /// How long after a sending failed the commit is sent again, where it did
    /// not fail by waiting.
    pub mark_commit_again: Duration,
}

impl ClaimTiming {
    fn of(options: &ClaimOptions) -> ClaimTiming {
        let stated = |ms: Option<u64>, table: Duration| ms.map_or(table, Duration::from_millis);
        ClaimTiming {
            job_claim: stated(options.job_claim_timeout_ms, JOB_CLAIM_TIMEOUT),
            held_job_stall: stated(options.held_job_stall_ms, HELD_JOB_STALL),
            held_job_stall_check: stated(options.held_job_stall_check_ms, HELD_JOB_STALL_CHECK),
            mark_commit: stated(options.mark_commit_timeout_ms, MARK_COMMIT_TIMEOUT),
            mark_commit_again: stated(options.mark_commit_again_ms, MARK_COMMIT_AGAIN),
        }
    }
}

fn whole_millis(span: Duration) -> u64 {
    u64::try_from(span.as_millis()).unwrap_or(u64::MAX)
}

/// What a worker's code is told of a request that failed. A failure that no
/// peer stated, of a reply that cannot be read among them, has no code.
fn refusal_of(failure: RequestFailure) -> ClaimRefusal {
    match failure {
        RequestFailure::Bus(refused) => ClaimRefusal {
            code: Some(refused.code),
            message: refused.message,
        },
        RequestFailure::Transport(failed) => ClaimRefusal {
            code: None,
            message: failed.to_string(),
        },
    }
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

// ── What is handed to the worker's code ─────────────────────────────────

type Handed = Result<HeldJob, ClaimRefusal>;

/// What the claims hand to whoever reads them, in order: at most one job, and
/// the latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT` refusals not yet read. A
/// reader busy with its job reads nothing, and refusals may come meanwhile.
#[derive(Default)]
struct Handing {
    waiting: Mutex<Waiting>,
    changed: Notify,
}

#[derive(Default)]
struct Waiting {
    handed: VecDeque<Handed>,
    ended: bool,
}

impl Handing {
    fn hand(&self, handed: Handed) {
        {
            let mut waiting = locked(&self.waiting);
            waiting.handed.push_back(handed);
            let refusals = waiting
                .handed
                .iter()
                .filter(|handed| handed.is_err())
                .count();
            if refusals > ERRORS_KEPT_FOR_FIRST_READER_COUNT
                && let Some(oldest) = waiting.handed.iter().position(Result::is_err)
            {
                waiting.handed.remove(oldest);
            }
        }
        self.changed.notify_one();
    }

    /// Hand out no more jobs: the one nobody has read, if any.
    fn unread(&self) -> Option<HeldJob> {
        let mut waiting = locked(&self.waiting);
        let at = waiting.handed.iter().position(Result::is_ok)?;
        waiting.handed.remove(at)?.ok()
    }

    /// Nothing more is handed out. What was, and was not read, still is.
    fn end(&self) {
        locked(&self.waiting).ended = true;
        self.changed.notify_one();
    }

    /// The next one, once there is one; `None` after the end.
    async fn next(&self) -> Option<Handed> {
        loop {
            {
                let mut waiting = locked(&self.waiting);
                match waiting.handed.pop_front() {
                    Some(Ok(job)) => {
                        // One its worker gave back meanwhile is nobody's.
                        if let Some(job) = job.hand() {
                            return Some(Ok(job));
                        }
                        continue;
                    }
                    Some(Err(refusal)) => return Some(Err(refusal)),
                    None if waiting.ended => return None,
                    None => {}
                }
            }
            self.changed.notified().await;
        }
    }
}

// ── The claiming ────────────────────────────────────────────────────────

/// What a worker's code wants of its claims.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Wanted {
    Jobs,
    /// No more jobs, and the one its code has is left to it.
    NoMore,
    Stop,
}

enum Claimed {
    /// An attempt to hold, and the job for its code: none where the job was
    /// not one that can be run (WORKER-CONTRACT R3).
    Job(Arc<Holding>, Option<Box<HeldJob>>),
    Failed(RequestFailure),
    /// A reply that does not read as a claimed job (C9).
    Unread(ClaimRefusal),
}

/// Ask once. A claim names its worker, never a job. A reply that does not
/// read as a claimed job is refused here and never run (WORKER-CONTRACT C9).
async fn claim(own: Arc<Own>, at: Arc<At>) -> Claimed {
    let claim = JobClaimCommand::new(own.id.clone());
    match at
        .wire
        .result::<JobClaim>(&claim, at.timing.job_claim)
        .await
    {
        Ok(answer) => match held::held(&own, answer.payload.response, answer.trace) {
            Ok((holding, job)) => Claimed::Job(holding, job.map(Box::new)),
            Err(fault) => Claimed::Unread(ClaimRefusal {
                code: None,
                message: fault.to_string(),
            }),
        },
        Err(failure) => Claimed::Failed(failure),
    }
}

/// A job as a filter is compared with it, read from an announcement: its
/// type and its parameters.
fn described(job: &Value) -> Value {
    json!({ "jobType": job["metadata"]["type"], "params": job["params"] })
}

/// One worker's claiming at one client, from the first read of its claims
/// until it stops, or its client's stream has ended.
struct Claiming {
    own: Arc<Own>,
    at: Arc<At>,
    roster: Arc<Roster>,
    out: Arc<Handing>,
    stalls: Arc<KeptForFirstReader<HeldJobStall>>,
    wanted: watch::Receiver<Wanted>,
    /// Whether an end is said once more and no longer.
    stopping: watch::Sender<bool>,
    told: mpsc::UnboundedReceiver<Told>,
    announced: Frames,
    stall: Interval,

    /// Whether the client's list was ever answered, and whether it is now: a
    /// drop takes it back.
    known: bool,
    listed: bool,
    /// Whether the worker takes jobs.
    takes: bool,
    /// Whether an idle moment has asked for a claim. While one is in flight
    /// it earns one more.
    want: bool,
    claim: Option<BoxFuture<'static, Claimed>>,
    claim_again_at: Option<Instant>,
    /// Whether the client says its list again because the queue did not know
    /// the worker, and whether the claim in flight is the first after that.
    unknown: bool,
    first_since: bool,

    ending: Option<BoxFuture<'static, Option<Ended>>>,
    /// Whether the end of the attempt in hand went unanswered, and is said
    /// here no more: it is the worker's to say at its next client.
    unanswered: bool,

    /// Whether the job held may have changed unheard since it was last asked
    /// for.
    missed: bool,
    asking: Option<BoxFuture<'static, Result<Job, RequestFailure>>>,
    ask_again_at: Option<Instant>,

    /// Since the worker takes no more: what its client's last list shows it
    /// to hold, and the attempts of those that nobody here has.
    last_list: Option<BoxFuture<'static, LastList>>,
    unread: Option<HeldJob>,
    giving_back: JoinSet<()>,
}

type Ended = Result<JobReply, RequestFailure>;

/// What a worker's client was told it holds, once it takes no more.
struct LastList {
    /// The attempt that was in hand when the list was asked for. It may have
    /// ended before the answer came, and is let go of then.
    in_hand: Option<Arc<Holding>>,
    /// None where nothing answered.
    held: Option<Vec<JobHeld>>,
}

/// What ended a worker's claims.
enum Over {
    /// It stopped, or its client closed.
    Ended,
    /// It was given to another client.
    Displaced,
}

impl Claiming {
    /// Begin what the state asks for: the end of the attempt in hand said,
    /// the job's status asked for, or a claim made.
    fn begin(&mut self) {
        match self.own.held() {
            Some(holding) if holding.settled() => {
                self.asking = None;
                self.ask_again_at = None;
                if self.known
                    && !self.unanswered
                    && self.ending.is_none()
                    && holding.end().is_some()
                {
                    self.ending = Some(self.say_end(holding));
                }
            }
            Some(holding) => {
                if self.listed && self.missed && self.asking.is_none() {
                    self.missed = false;
                    self.ask_again_at = None;
                    self.asking = Some(self.ask(&holding));
                }
            }
            None => {
                if self.takes && self.listed && self.want && self.claim.is_none() {
                    self.want = false;
                    self.claim_again_at = None;
                    self.first_since = take(&mut self.unknown);
                    self.claim = Some(Box::pin(claim(self.own.clone(), self.at.clone())));
                }
            }
        }
    }

    fn say_end(&self, holding: Arc<Holding>) -> BoxFuture<'static, Option<Ended>> {
        let (at, stopping) = (self.at.clone(), self.stopping.subscribe());
        let waits = Waits {
            answer: at.timing.job_claim,
            again: self.roster.ask_again(),
        };
        Box::pin(async move { holding.end()?.say(&at.wire, waits, stopping).await })
    }

    fn ask(&self, holding: &Arc<Holding>) -> BoxFuture<'static, Result<Job, RequestFailure>> {
        let (at, holding) = (self.at.clone(), holding.clone());
        Box::pin(async move {
            let request = JobStatusRequest {
                job_id: holding.record.job_id.clone(),
            };
            let asked = at.wire.request::<JobStatusRequested>(&request, None);
            // In the job's trace, as every message of the job is (T1).
            Ok(continuing(Some(&holding.trace), asked).await?.response)
        })
    }

    async fn run(mut self) {
        let mut displaced = self.at.displaced.subscribe();
        let over = loop {
            self.begin();
            if self.finished() {
                break Over::Ended;
            }
            tokio::select! {
                biased;
                _ = displaced.wait_for(|displaced| *displaced) => break Over::Displaced,
                Ok(()) = self.wanted.changed() => self.no_more(),
                told = self.told.recv() => match told {
                    Some(Told::Closed) | None => break Over::Ended,
                    Some(Told::Dropped) => {
                        self.listed = false;
                        self.missed = true;
                    }
                    Some(Told::Listed) => {
                        self.known = true;
                        self.listed = true;
                        self.want = true;
                    }
                    Some(Told::Refused(refusal)) => self.out.hand(Err(refusal)),
                },
                claimed = when(&mut self.claim) => self.claimed(claimed),
                ended = when(&mut self.ending) => self.ended(ended),
                status = when(&mut self.asking) => self.status(status),
                last = when(&mut self.last_list) => self.last_listed(last),
                _ = self.giving_back.join_next(), if !self.giving_back.is_empty() => {}
                announced = self.announced.next() => match announced {
                    Some(Ok(Ok(frame))) => self.announced(frame.bus_frame.payload),
                    // An announcement refused was received all the same, and
                    // may have been of any job.
                    Some(Ok(Err(_))) => {
                        self.own.heard();
                        self.missed();
                    }
                    // The stream fell behind, and what it missed may have
                    // been of any job.
                    Some(Err(_)) => self.missed(),
                    None => break Over::Ended,
                },
                () = self.own.given.notified() => {}
                () = at(self.claim_again_at) => {
                    self.claim_again_at = None;
                    self.want = true;
                }
                () = at(self.ask_again_at) => {
                    self.ask_again_at = None;
                    self.missed = true;
                }
                _ = self.stall.tick() => {
                    if let Some(stall) = self.own.stalled(&self.at) {
                        self.stalls.say(stall);
                    }
                }
            }
        };
        if let Over::Ended = over {
            self.own.detach(&self.at);
        }
        self.roster.leave(&self.at);
        self.stalls.end();
        self.out.end();
    }

    /// Whether the worker takes no more, and has nothing left to say here.
    fn finished(&self) -> bool {
        if self.takes || self.last_list.is_some() || !self.giving_back.is_empty() {
            return false;
        }
        // An attempt that could not be ended as it stopped is the worker's still.
        self.own.held().is_none() || (*self.stopping.borrow() && self.ending.is_none())
    }

    fn claimed(&mut self, claimed: Claimed) {
        self.claim = None;
        let failure = match claimed {
            Claimed::Job(holding, job) => {
                // What was said of the job while the stream was down is not known.
                self.missed = !self.listed;
                self.own.hold(&holding);
                if let Some(job) = job {
                    self.out.hand(Ok(*job));
                }
                return;
            }
            Claimed::Unread(refusal) => return self.out.hand(Err(refusal)),
            Claimed::Failed(failure) => failure,
        };
        if is(&failure, BusRequestErrorCode::NonePending) {
            return;
        }
        if is(&failure, BusRequestErrorCode::NotRegistered) && !self.first_since {
            self.unknown = true;
            self.listed = false;
            self.roster.ask();
            return;
        }
        if follows(&failure) {
            self.claim_again_at = Some(Instant::now() + self.roster.ask_again());
        }
        self.out.hand(Err(refusal_of(failure)));
    }

    fn ended(&mut self, ended: Option<Ended>) {
        self.ending = None;
        let (Some(ended), Some(holding)) = (ended, self.own.held()) else {
            self.unanswered = true;
            return;
        };
        let accepted = ended.as_ref().is_ok_and(|answer| answer.accepted);
        self.own.finished(holding.completes() && accepted);
        holding.answered(ended);
        self.want = true;
    }

    fn status(&mut self, status: Result<Job, RequestFailure>) {
        self.asking = None;
        let Some(holding) = self.own.held() else {
            return;
        };
        match status {
            Ok(job) => holding.stands(&job),
            Err(failure) if is(&failure, BusRequestErrorCode::NotFound) => holding.signal(),
            Err(failure) if follows(&failure) => {
                self.ask_again_at = Some(Instant::now() + self.roster.ask_again());
            }
            Err(_) => {}
        }
    }

    /// Something was said that could not be read. Of a job held it is asked
    /// how that job stands, and otherwise the queue is asked for one.
    fn missed(&mut self) {
        match self.own.held() {
            Some(_) => self.missed = true,
            None => self.want = true,
        }
    }

    /// An announcement, read as it came, and not as this SDK types it: the
    /// comparison of a job with a filter knows no field by name, so a job
    /// this SDK cannot type still wakes a worker that takes it.
    fn announced(&mut self, payload: Map<String, Value>) {
        let job = payload.get("job");
        let waits = job.is_some_and(|job| job["status"] == "pending");
        if waits {
            self.own.heard();
        }
        let Some(holding) = self.own.held() else {
            self.want |= job.is_some_and(|job| {
                if waits {
                    let job = described(job);
                    self.own
                        .accepts
                        .iter()
                        .any(|filter| job_matches_filter(filter, &job))
                } else {
                    // The answer to its claim was lost.
                    job["status"] == "running" && job["worker"] == self.own.id.0.as_str()
                }
            });
            return;
        };
        if holding.settled()
            || payload.get("jobId").and_then(Value::as_str) != Some(holding.record.job_id.as_str())
        {
            return;
        }
        match decoded::<JobAnnounce>(payload) {
            Ok(announced) => match announced.job {
                Some(job) => holding.stands(&job),
                None => holding.signal(),
            },
            Err(_) => self.missed = true,
        }
    }

    /// The worker's code wants no more jobs. Its client says so, and what the
    /// answer shows the worker to hold is let go of, but for a job that its
    /// code goes on with.
    fn no_more(&mut self) {
        let wanted = *self.wanted.borrow_and_update();
        if wanted == Wanted::Jobs {
            return;
        }
        self.stopping.send_replace(wanted == Wanted::Stop);
        if !replace(&mut self.takes, false) {
            // Its client has said so before. What the answer shows is let go of as that comes, and what it left to its
            // code is let go of now.
            if self.last_list.is_none()
                && let Some(holding) = self.own.held()
            {
                holding.release();
            }
            return;
        }
        // What the claim in flight is given, the list's answer shows.
        self.claim = None;
        self.claim_again_at = None;
        self.unread = self.out.unread();
        let (within, answer) = (self.at.timing.job_claim, self.roster.stop(&self.at));
        let in_hand = self.own.held();
        self.last_list = Some(Box::pin(async move {
            let answered = timeout(within, answer).await.ok();
            LastList {
                in_hand,
                held: answered.and_then(Result::ok),
            }
        }));
    }

    fn last_listed(&mut self, LastList { in_hand, held }: LastList) {
        self.last_list = None;
        match held {
            Some(_) => self.known = true,
            None => self.unanswered |= *self.stopping.borrow(),
        }
        for job in held.into_iter().flatten() {
            if job.worker != self.own.id {
                continue;
            }
            match &in_hand {
                Some(holding) if holding.is_of(&job.job_id, job.attempt) => {
                    if *self.stopping.borrow() || self.unread.is_some() {
                        holding.release();
                    }
                }
                _ => {
                    self.giving_back.spawn(held::give_back(
                        self.at.wire.clone(),
                        self.at.timing.job_claim,
                        job.job_id,
                        job.attempt,
                    ));
                }
            }
        }
        // Not given back, it is the worker's still, and its end is owed.
        drop(self.unread.take());
    }
}

/// A worker's claims, from `job.claim`: each job the worker comes to hold,
/// one at a time, and each claim that was refused. The next job is claimed
/// when the end of the one held is answered.
///
/// Claiming begins when the claims are first read (`next`). It ends when
/// `stop` is called, when the claims are dropped, when the worker is given to
/// another client, or when the transport's stream ends. After `take_no_more`
/// it ends with the job in hand.
///
/// Every method takes `&self`, so one task can read the claims while another
/// reads the worker's vitals, watches for a stall, or stops it. Two readers
/// take turns: a job is handed to one of them.
pub struct Claims {
    worker: Worker,
    roster: Arc<Roster>,
    timing: ClaimTiming,
    out: Arc<Handing>,
    /// One reader at a time.
    turn: tokio::sync::Mutex<()>,
    stalls: Arc<KeptForFirstReader<HeldJobStall>>,
    wanted: watch::Sender<Wanted>,
    /// Whether the claiming has begun, and whether it is over.
    begun: Mutex<bool>,
    over: watch::Sender<bool>,
}

impl Claims {
    pub(crate) fn new(roster: Arc<Roster>, worker: Worker, options: &ClaimOptions) -> Claims {
        Claims {
            worker,
            roster,
            timing: ClaimTiming::of(options),
            out: Arc::new(Handing::default()),
            turn: tokio::sync::Mutex::new(()),
            stalls: Arc::new(KeptForFirstReader::new()),
            wanted: watch::channel(Wanted::Jobs).0,
            begun: Mutex::new(false),
            over: watch::channel(false).0,
        }
    }

    /// Begin the claiming, once.
    fn begin(&self) {
        if replace(&mut *locked(&self.begun), true) {
            return;
        }
        let transport = self.roster.transport();
        // A worker on a stream that does not name these would never be
        // answered, woken or told of a stop, with nothing to show for it.
        let unnamed: Vec<&str> = JOB_CLAIM_CHANNELS
            .iter()
            .copied()
            .filter(|channel| !transport.is_subscribed(channel))
            .collect();
        let announced = match transport.frames(JobAnnounce::NAME) {
            Ok(announced) if unnamed.is_empty() => announced,
            _ => {
                self.out.hand(Err(ClaimRefusal {
                    code: Some(BusRequestErrorCode::Unsubscribed),
                    message: format!(
                        "This transport's stream does not name {}: a worker on it would never be answered, woken or told of a stop. Give the transport JOB_CLAIM_CHANNELS.",
                        unnamed.join(", ")
                    ),
                }));
                self.stalls.end();
                self.out.end();
                self.over.send_replace(true);
                return;
            }
        };
        let own = self.worker.own();
        let (tell, told) = mpsc::unbounded_channel();
        let at = Arc::new(At {
            wire: self.roster.wire().clone(),
            timing: self.timing,
            roster: Arc::downgrade(&self.roster),
            tell,
            displaced: watch::channel(false).0,
            over: watch::channel(false).0,
        });
        own.attach(&at);
        self.roster.join(&self.worker, &at);
        let check = self.timing.held_job_stall_check;
        let mut stall = tokio::time::interval_at(Instant::now() + check, check);
        stall.set_missed_tick_behavior(MissedTickBehavior::Delay);
        let claiming = Claiming {
            own: own.clone(),
            at,
            roster: self.roster.clone(),
            out: self.out.clone(),
            stalls: self.stalls.clone(),
            wanted: self.wanted.subscribe(),
            stopping: watch::channel(false).0,
            told,
            announced,
            stall,
            known: false,
            listed: false,
            takes: true,
            want: false,
            claim: None,
            claim_again_at: None,
            unknown: false,
            first_since: false,
            ending: None,
            unanswered: false,
            // What an earlier client missed of a job in hand is not known.
            missed: true,
            asking: None,
            ask_again_at: None,
            last_list: None,
            unread: None,
            giving_back: JoinSet::new(),
        };
        let over = self.over.clone();
        tokio::spawn(async move {
            claiming.run().await;
            over.send_replace(true);
        });
    }

    /// The next job this worker holds, or the next claim, or list of its
    /// client's workers, that was refused. `None` once the claiming has ended.
    /// A refusal does not end it: the worker waits for its next idle moment,
    /// and what the refusal means is its host's to judge.
    pub async fn next(&self) -> Option<Handed> {
        self.begin();
        let _turn = self.turn.lock().await;
        self.out.next().await
    }

    /// What this worker can say of itself now.
    pub fn vitals(&self) -> WorkerVitals {
        self.worker.own().vitals()
    }

    /// What a host's health answer says of the engine that claims through
    /// this: which engine it is, the jobs it claims, and its vitals.
    /// `WorkerVitals` is `WorkerEngineHealth` but for those two, so a member
    /// either gains or loses fails to compile here.
    pub fn health(&self) -> WorkerEngineHealth {
        let WorkerVitals {
            last_queued_event_at,
            last_claim_at,
            last_finished_at,
            last_activity_at,
            active_job,
            jobs_completed,
        } = self.vitals();
        WorkerEngineHealth {
            engine: self.worker.engine().cloned(),
            jobs: self.worker.accepts().to_vec(),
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
        self.stalls.read()
    }

    /// Take no more jobs, and leave the one in hand to its code. The client
    /// says so at once. The claiming ends once the end of that job is answered.
    ///
    /// Dropping the claims does this too. A worker that is to stop, and whose
    /// job is as good as done, calls it, ends the job, and then calls `stop`.
    pub fn take_no_more(&self) {
        self.wanted.send_if_modified(|wanted| {
            *wanted == Wanted::Jobs && {
                *wanted = Wanted::NoMore;
                true
            }
        });
    }

    /// Take no more jobs, and let go of the one in hand. The client says so,
    /// and gives back what the answer shows the worker to hold. An end that is
    /// being said is waited for instead. This returns once each has been
    /// answered, or has waited as long as a claim does.
    pub async fn stop(&self) {
        // Claiming that never began never will.
        if !replace(&mut *locked(&self.begun), true) {
            self.stalls.end();
            self.out.end();
            self.over.send_replace(true);
        }
        self.wanted.send_replace(Wanted::Stop);
        let _ = self.over.subscribe().wait_for(|over| *over).await;
    }
}

impl Drop for Claims {
    fn drop(&mut self) {
        self.take_no_more();
    }
}
