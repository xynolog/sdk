//! Which workers a client's program runs, said to the queue
//! (WORKER-CONTRACT § Saying who works here).
//!
//! A client says one list, of every worker it was given, and its answer says
//! what the account's workers hold. The list is the client's to say, and no
//! worker says one of its own. One list is unanswered at a time, and whatever
//! asks for another meanwhile has one more said, as things are by then.

use super::ending::{End, Waits, follows, is, job_error};
use super::held::in_trace_of;
use super::worker::{At, Own, Worker};
use super::{at, refusal_of, when};
use crate::bus::Bus;
use crate::channels::JobRegisterWorkers;
use crate::errors::{BusRequestErrorCode, RequestFailure};
use crate::locked;
use crate::trace::begun;
use crate::transport::{BoxFuture, Transport};
use crate::types::{
    ClaimRefusal, ConnectionState, FailedJobSettleCommand, FailureClass, JobHeld,
    JobRegisterWorkersCommand, JobSettleCommand, JobWorkerId,
};
use std::sync::{Arc, Mutex};
use std::time::Duration;
use tokio::sync::{Notify, oneshot, watch};
use tokio::task::JoinSet;
use tokio::time::Instant;

/// The error of an attempt that an earlier run of the program left behind.
const ENDED_UNSAID: &str = "The program that was doing this job ended without saying how it went.";

/// What a worker's claims are told of their client's list.
pub(super) enum Told {
    /// The stream dropped: the list is to be said again before the worker
    /// claims.
    Dropped,
    /// The list was answered.
    Listed,
    /// The list was not taken.
    Refused(ClaimRefusal),
    /// The client's stream has ended.
    Closed,
}

/// The workers a client was given.
pub(crate) struct Roster {
    transport: Arc<dyn Transport>,
    wire: Bus,
    ask_again: Duration,
    /// The client's own id, made with it.
    client: String,
    list: Mutex<List>,
    changed: Notify,
}

#[derive(Default)]
struct List {
    /// How many lists have been said.
    number: u64,
    members: Vec<Member>,
    /// Whether a list is to be said.
    asked: bool,
    /// Whether its task runs: while a worker's claims do.
    speaks: bool,
}

/// A worker the client was given.
struct Member {
    own: Arc<Own>,
    standing: Standing,
    /// Its claims, until they end.
    at: Option<Arc<At>>,
    /// The stop that waits for the next list's answer.
    stop: Option<oneshot::Sender<Vec<JobHeld>>>,
}

#[derive(PartialEq, Eq)]
enum Standing {
    Takes,
    /// It was told to stop, and is listed as one that takes none now.
    Stopped,
    /// It was given to another client, which lists it.
    Elsewhere,
}

/// A list as it was said.
struct Said {
    command: JobRegisterWorkersCommand,
    /// How long it waits for its answer.
    within: Duration,
    /// Whether it lists a worker that takes jobs.
    takes: bool,
    stops: Vec<oneshot::Sender<Vec<JobHeld>>>,
}

type Answer = Result<Vec<JobHeld>, RequestFailure>;

impl Roster {
    pub fn new(transport: Arc<dyn Transport>, wire: Bus, ask_again: Duration) -> Roster {
        Roster {
            transport,
            wire,
            ask_again,
            client: uuid::Uuid::new_v4().to_string(),
            list: Mutex::new(List::default()),
            changed: Notify::new(),
        }
    }

    pub(super) fn transport(&self) -> &Arc<dyn Transport> {
        &self.transport
    }

    pub(super) fn wire(&self) -> &Bus {
        &self.wire
    }

    pub(super) fn ask_again(&self) -> Duration {
        self.ask_again
    }

    /// Have a list said, or one more when one is unanswered.
    pub(super) fn ask(&self) {
        locked(&self.list).asked = true;
        self.changed.notify_one();
    }

    /// `worker` takes jobs here, by the claims `at`, which are told what
    /// becomes of each list from now on.
    pub(super) fn join(self: &Arc<Self>, worker: &Worker, at: &Arc<At>) {
        let own = worker.own();
        let begins = {
            let mut list = locked(&self.list);
            list.members.retain(|member| !Arc::ptr_eq(&member.own, own));
            list.members.push(Member {
                own: own.clone(),
                standing: Standing::Takes,
                at: Some(at.clone()),
                stop: None,
            });
            list.asked = true;
            !std::mem::replace(&mut list.speaks, true)
        };
        self.changed.notify_one();
        if begins {
            tokio::spawn(speak(self.clone()));
        }
    }

    /// The worker of the claims `at` takes no more jobs: a list says so at
    /// once. What the account's workers hold by its answer, or nothing where
    /// it got none.
    pub(super) fn stop(&self, at: &Arc<At>) -> oneshot::Receiver<Vec<JobHeld>> {
        let (tell, told) = oneshot::channel();
        {
            let mut list = locked(&self.list);
            if let Some(member) = list.member(at) {
                member.standing = Standing::Stopped;
                member.stop = Some(tell);
                list.asked = true;
            }
        }
        self.changed.notify_one();
        told
    }

    /// The claims `at` have ended: they are told nothing more. A worker that
    /// went to another client is on this one's list no more, of which
    /// nothing is said.
    pub(super) fn leave(&self, at: &Arc<At>) {
        {
            let mut list = locked(&self.list);
            if let Some(member) = list.member(at) {
                if *at.displaced.borrow() {
                    member.standing = Standing::Elsewhere;
                }
                member.at = None;
            }
        }
        self.changed.notify_one();
    }

    /// Tell each worker's claims.
    fn tell(&self, told: impl Fn() -> Told) {
        for member in &locked(&self.list).members {
            if let Some(at) = &member.at {
                let _ = at.tell.send(told());
            }
        }
    }

    /// The list to be said now, if any. One waits for the stream to be open,
    /// unless a worker is stopping: that is said at once, or not at all.
    fn next(&self, open: bool) -> Option<Said> {
        let mut list = locked(&self.list);
        let stopping = list.members.iter().any(|member| member.stop.is_some());
        if !list.asked || !(open || stopping) {
            return None;
        }
        list.asked = false;
        list.number += 1;
        let listed = list
            .members
            .iter()
            .filter(|member| member.standing != Standing::Elsewhere)
            .map(|member| member.own.listed(member.standing == Standing::Takes))
            .collect::<Vec<_>>();
        Some(Said {
            takes: listed.iter().any(|worker| worker.id.is_some()),
            within: list
                .members
                .iter()
                .filter_map(|member| member.at.as_ref())
                .map(|at| at.timing.job_claim)
                .max()?,
            command: JobRegisterWorkersCommand::new(self.client.clone(), list.number, listed),
            stops: list
                .members
                .iter_mut()
                .filter_map(|member| member.stop.take())
                .collect(),
        })
    }

    /// Whether a list is to be said.
    fn asked(&self) -> bool {
        locked(&self.list).asked
    }

    /// Whether no worker's claims are left to say a list for. Its task ends
    /// then, and a worker given later begins it again.
    fn ends(&self) -> bool {
        let mut list = locked(&self.list);
        let ends = list.members.iter().all(|member| member.at.is_none());
        list.speaks = !ends;
        ends
    }

    /// Whether the client was ever given the worker `id`.
    fn given(&self, id: &JobWorkerId) -> bool {
        locked(&self.list)
            .members
            .iter()
            .any(|member| member.own.id == *id)
    }

    /// The client's stream has ended, and with it each worker's claims.
    fn close(&self) {
        let mut list = locked(&self.list);
        list.speaks = false;
        for member in &mut list.members {
            member.stop = None;
            if let Some(at) = member.at.take() {
                let _ = at.tell.send(Told::Closed);
            }
        }
    }
}

impl List {
    fn member(&mut self, at: &Arc<At>) -> Option<&mut Member> {
        self.members.iter_mut().find(|member| {
            member
                .at
                .as_ref()
                .is_some_and(|theirs| Arc::ptr_eq(theirs, at))
        })
    }
}

/// End an attempt an earlier run of the program left behind.
async fn end_left_behind(roster: Arc<Roster>, within: Duration, left: JobHeld) {
    let failed = FailedJobSettleCommand {
        failure_class: Some(FailureClass::Transient),
        ..FailedJobSettleCommand::new(left.job_id, left.attempt, job_error(ENDED_UNSAID))
    };
    let waits = Waits {
        answer: within,
        again: roster.ask_again,
    };
    let command = JobSettleCommand::FailedJobSettleCommand(failed);
    // How it was answered is nobody's to act on: the attempt is over, or the
    // next list shows it again.
    let _ = End::new(command, in_trace_of(&begun()))
        .say(&roster.wire, waits, watch::channel(false).1)
        .await;
}

/// Say the client's lists, while it has a worker's claims to say them for.
async fn speak(roster: Arc<Roster>) {
    let mut connection = roster.transport.state();
    let mut open = *connection.borrow_and_update() == ConnectionState::Open;
    let mut saying: Option<BoxFuture<'static, Answer>> = None;
    let mut said: Option<Said> = None;
    let mut again_at: Option<Instant> = None;
    // The attempts of an earlier run that are being ended, and whether the
    // list they were on is still to be told.
    let mut ending = JoinSet::new();
    let mut left_behind: Vec<JobHeld> = Vec::new();
    let mut answered = false;

    loop {
        if *connection.borrow() == ConnectionState::Closed {
            roster.close();
            return;
        }
        if answered && ending.is_empty() {
            answered = false;
            left_behind.clear();
            // One that comes after it is as things are by then, and is told
            // when it is answered.
            if !roster.asked() {
                roster.tell(|| Told::Listed);
            }
        }
        if saying.is_none()
            && let Some(next) = roster.next(open)
        {
            again_at = None;
            answered = false;
            let (wire, command, within) = (roster.wire.clone(), next.command.clone(), next.within);
            saying = Some(Box::pin(async move {
                let answer = wire
                    .request::<JobRegisterWorkers>(&command, Some(within))
                    .await?;
                Ok(answer.response.held)
            }));
            said = Some(next);
        }
        if saying.is_none() && ending.is_empty() && roster.ends() {
            return;
        }
        tokio::select! {
            biased;
            changed = connection.changed() => {
                if changed.is_err() {
                    roster.close();
                    return;
                }
                // Each `Open` read here is an opening, though the state it
                // opened from was missed: it has changed since.
                open = *connection.borrow_and_update() == ConnectionState::Open;
                answered = false;
                roster.tell(|| Told::Dropped);
                roster.ask();
            }
            answer = when(&mut saying) => {
                saying = None;
                let Some(Said { takes, within, stops, .. }) = said.take() else { continue };
                match answer {
                    Ok(held) => {
                        for stop in stops {
                            let _ = stop.send(held.clone());
                        }
                        for left in held {
                            if !roster.given(&left.worker) && !left_behind.contains(&left) {
                                left_behind.push(left.clone());
                                ending.spawn(end_left_behind(roster.clone(), within, left));
                            }
                        }
                        answered = open;
                    }
                    Err(failure) => {
                        drop(stops);
                        // The client closes, which its claims see for themselves.
                        // A list said for a stop alone is said once, and nobody
                        // is told of its failure.
                        if takes && !is(&failure, BusRequestErrorCode::Closed) {
                            if follows(&failure) {
                                again_at = Some(Instant::now() + roster.ask_again);
                            }
                            let refusal = refusal_of(failure);
                            roster.tell(|| Told::Refused(refusal.clone()));
                        }
                    }
                }
            }
            _ = ending.join_next(), if !ending.is_empty() => {}
            () = roster.changed.notified() => {}
            () = at(again_at) => {
                again_at = None;
                roster.ask();
            }
        }
    }
}
