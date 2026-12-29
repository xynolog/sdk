//! The job a unit delegated last, as state: whether it is under way, the job
//! as it stands and then as it ended, and why it ended without completing.
//!
//! The job is held from the queue's answer to its creation, and stays once it
//! has ended, until it is dismissed or the next is asked for. A job asked for
//! before the last goes on, and is shown no more.

use super::{Held, Tasks};
use crate::errors::DelegationFailure;
use crate::locked;
use crate::namespaces::Delegation;
use crate::types::Job;
use std::sync::{Arc, Mutex};
use tokio::sync::watch;

/// `T` is what the unit says of the job that is under way.
pub(super) struct Delegated<T> {
    idle: T,
    under_way: Held<T>,
    job: Held<Option<Job>>,
    failure: Held<Option<DelegationFailure>>,
    /// How many were asked for: the last is the one shown. Held while what is
    /// shown changes, so that no other changes it.
    asked: Mutex<u64>,
}

impl<T: Clone + PartialEq + Send + Sync + 'static> Delegated<T> {
    pub fn new(idle: T) -> Arc<Delegated<T>> {
        Arc::new(Delegated {
            under_way: Held::new(idle.clone()),
            idle,
            job: Held::new(None),
            failure: Held::new(None),
            asked: Mutex::new(0),
        })
    }

    pub fn under_way(&self) -> watch::Receiver<T> {
        self.under_way.read()
    }

    pub fn job(&self) -> watch::Receiver<Option<Job>> {
        self.job.read()
    }

    pub fn failure(&self) -> watch::Receiver<Option<DelegationFailure>> {
        self.failure.read()
    }

    /// Show the job `delegation` asks for from now on, as `under_way` until
    /// it ends, followed among `tasks`.
    pub fn show(self: &Arc<Self>, tasks: &Tasks, under_way: T, mut delegation: Delegation) {
        let turn = {
            let mut asked = locked(&self.asked);
            *asked += 1;
            self.job.set(None);
            self.failure.set(None);
            self.under_way.set(under_way);
            *asked
        };
        let shown = self.clone();
        tasks.spawn(async move {
            while let Some(said) = delegation.next().await {
                shown.while_last(turn, || match said {
                    Ok(job) => shown.job.set(Some(job)),
                    Err(failure) => shown.failure.set(Some(failure)),
                });
            }
            shown.while_last(turn, || shown.under_way.set(shown.idle.clone()));
        });
    }

    fn while_last(&self, turn: u64, change: impl FnOnce()) {
        let asked = locked(&self.asked);
        if *asked == turn {
            change();
        }
    }

    /// Show the job no more, nor why it ended.
    pub fn dismiss(&self) {
        let _asked = locked(&self.asked);
        self.job.set(None);
        self.failure.set(None);
    }

    /// Nothing is under way here any more. The job is left as it was seen last.
    pub fn end(&self) {
        self.under_way.set(self.idle.clone());
        self.under_way.end();
        self.job.end();
        self.failure.end();
    }
}
