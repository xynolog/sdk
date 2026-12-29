//! A worker, which is its program's and outlives a client: what it takes, the
//! engine it does it with, and the job it has in hand.
//!
//! The job in hand is the worker's, and not its client's. A client can close
//! while the worker's code is busy with the job, or before the end of its
//! attempt is answered. The next client the worker is given to says that end,
//! before the worker claims again.

use super::held::Holding;
use super::roster::{Roster, Told};
use super::{ClaimTiming, whole_millis};
use crate::bus::Bus;
use crate::locked;
use crate::rfc3339::to_the_millisecond;
use crate::types::{
    Engine, HeldJobStall, InferenceLimits, JobFilter, JobWorker, JobWorkerId, WorkerActiveJob,
    WorkerVitals,
};
use std::sync::{Arc, Mutex, Weak};
use std::time::SystemTime;
use tokio::sync::{Notify, mpsc, watch};
use tokio::time::Instant;

/// One of the things a program runs that take jobs: what it takes, and the
/// engine it does them with. A program makes one for each of its loops when
/// it starts, and gives it to `job.claim` of whatever client it has. So a
/// client made after a new sign-in finds that the job in hand is its
/// worker's, and says the end that is still to be said before it claims.
///
/// A clone is the same worker. It is given to one client at a time: given to
/// another, it is taken from the first, whose claims end.
#[derive(Clone)]
pub struct Worker {
    own: Arc<Own>,
}

impl Worker {
    /// A worker that takes the jobs `accepts` describes, with an id made
    /// here, which is never another's. `engine` is what it does them with,
    /// and `limits` that engine's, where they are known.
    pub fn new(
        accepts: Vec<JobFilter>,
        engine: Option<Engine>,
        limits: Option<InferenceLimits>,
    ) -> Worker {
        Worker {
            own: Arc::new(Own {
                id: JobWorkerId(uuid::Uuid::new_v4().to_string()),
                accepts,
                engine,
                state: Mutex::new(State {
                    limits,
                    ..State::default()
                }),
                given: Notify::new(),
            }),
        }
    }

    pub fn id(&self) -> &JobWorkerId {
        &self.own.id
    }

    /// The jobs it takes.
    pub fn accepts(&self) -> &[JobFilter] {
        &self.own.accepts
    }

    /// What it does them with. One that reads files for their text has none.
    pub fn engine(&self) -> Option<&Engine> {
        self.own.engine.as_ref()
    }

    /// Its engine's limits, where they are known.
    pub fn limits(&self) -> Option<InferenceLimits> {
        locked(&self.own.state).limits.clone()
    }

    /// Its engine's limits are `limits` from now on. The client it is given
    /// to says so to the queue.
    pub fn set_limits(&self, limits: InferenceLimits) {
        let roster = {
            let mut state = locked(&self.own.state);
            if state.limits.as_ref() == Some(&limits) {
                return;
            }
            state.limits = Some(limits);
            state.at.as_ref().and_then(|at| at.roster.upgrade())
        };
        if let Some(roster) = roster {
            roster.ask();
        }
    }

    pub(super) fn own(&self) -> &Arc<Own> {
        &self.own
    }
}

/// The run of claims a worker is given to: one client's.
pub(super) struct At {
    pub wire: Bus,
    pub timing: ClaimTiming,
    pub roster: Weak<Roster>,
    /// What the client's list of workers came to.
    pub tell: mpsc::UnboundedSender<Told>,
    /// Whether the worker has been given to another since.
    pub displaced: watch::Sender<bool>,
    /// Whether these claims have ended.
    pub over: watch::Sender<bool>,
}

/// What every clone of a worker is, and what its claims and its held job
/// share.
pub(super) struct Own {
    pub id: JobWorkerId,
    pub accepts: Vec<JobFilter>,
    pub engine: Option<Engine>,
    state: Mutex<State>,
    /// The attempt in hand was given its end.
    pub given: Notify,
}

#[derive(Default)]
struct State {
    limits: Option<InferenceLimits>,
    at: Option<Arc<At>>,
    held: Option<Arc<Holding>>,
    last_queued_event_at: Option<SystemTime>,
    last_claim_at: Option<SystemTime>,
    last_finished_at: Option<SystemTime>,
    /// When the work was last active, by the clock a silence is measured on
    /// and by the one it is told in.
    last_activity: Option<(Instant, SystemTime)>,
    held_since: Option<SystemTime>,
    jobs_completed: u64,
}

impl Own {
    /// Give the worker to `at`, and take it from where it was.
    pub fn attach(&self, at: &Arc<At>) {
        let before = locked(&self.state).at.replace(at.clone());
        if let Some(before) = before {
            before.displaced.send_replace(true);
        }
    }

    /// The claims `at` have ended. A call that waits for the answer to an end
    /// fails as `bus.closed`, and the end stays the worker's to say. A commit
    /// that waits for the record fails so too.
    pub fn detach(&self, at: &Arc<At>) {
        at.over.send_replace(true);
        let held = {
            let mut state = locked(&self.state);
            if !state.at.as_ref().is_some_and(|now| Arc::ptr_eq(now, at)) {
                return;
            }
            state.at = None;
            state.held.clone()
        };
        if let Some(holding) = held {
            holding.let_go();
        }
    }

    /// The client the worker is given to now.
    pub fn at(&self) -> Option<Arc<At>> {
        locked(&self.state).at.clone()
    }

    /// The attempt in hand: one its code works on, or one whose end is still
    /// to be said.
    pub fn held(&self) -> Option<Arc<Holding>> {
        locked(&self.state).held.clone()
    }

    /// `holding` is the attempt in hand, from now.
    pub fn hold(&self, holding: &Arc<Holding>) {
        let now = SystemTime::now();
        let mut state = locked(&self.state);
        state.held = Some(holding.clone());
        state.last_claim_at = Some(now);
        state.last_activity = Some((Instant::now(), now));
        state.held_since = Some(now);
    }

    /// The end of the attempt in hand was answered. `completed` when that is
    /// how it ended.
    pub fn finished(&self, completed: bool) {
        let now = SystemTime::now();
        let mut state = locked(&self.state);
        state.held = None;
        state.held_since = None;
        state.last_finished_at = Some(now);
        state.last_activity = Some((Instant::now(), now));
        if completed {
            state.jobs_completed += 1;
        }
    }

    /// The work showed it is alive.
    pub fn active(&self) {
        locked(&self.state).last_activity = Some((Instant::now(), SystemTime::now()));
    }

    /// A job that waits was heard of.
    pub fn heard(&self) {
        locked(&self.state).last_queued_event_at = Some(SystemTime::now());
    }

    /// The attempt in hand, when it has shown no activity for longer than
    /// `at` allows. One is reported once. One whose end waits for its answer
    /// is never stalled.
    pub fn stalled(&self, at: &At) -> Option<HeldJobStall> {
        let state = locked(&self.state);
        let (Some(holding), Some((active, told)), Some(since)) =
            (&state.held, state.last_activity, state.held_since)
        else {
            return None;
        };
        let silent_for = active.elapsed();
        if holding.settled() || silent_for <= at.timing.held_job_stall || holding.reported() {
            return None;
        }
        Some(HeldJobStall {
            job_id: holding.record.job_id.clone(),
            job_type: holding.record.job_type,
            held_since: to_the_millisecond(since),
            last_activity_at: to_the_millisecond(told),
            silent_for_ms: whole_millis(silent_for),
            threshold_ms: whole_millis(at.timing.held_job_stall),
        })
    }

    pub fn vitals(&self) -> WorkerVitals {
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

    /// The worker as its client lists it: with its id when it takes jobs, and
    /// without when it takes none.
    pub fn listed(&self, takes: bool) -> JobWorker {
        JobWorker {
            id: takes.then(|| self.id.clone()),
            accepts: self.accepts.clone(),
            engine: self.engine.clone(),
            limits: locked(&self.state).limits.clone(),
        }
    }
}
