//! Generation, as state: whether a resource is being generated, the job, and
//! why it ended without a result.
//!
//! A generation is under way from when it is asked for to when its job ends,
//! a wait to be tried again among it. The job is held as the queue has it,
//! from its creation, and stays once it has ended, until it is dismissed or
//! the next is asked for: what it made is in the job that is complete, and how
//! far it came in the one that is not. Why it ended without a result is held
//! with it.

use super::Tasks;
use super::delegated::Delegated;
use crate::client::XynologClient;
use crate::errors::DelegationFailure;
use crate::prelude::YieldNamespace;
use crate::state_unit::StateUnit;
use crate::types::{GenerationJobParams, Job, UserId};
use std::sync::Arc;
use tokio::sync::watch;

/// See the module's documentation.
pub struct YieldStateUnit {
    client: Arc<XynologClient>,
    locale: String,
    delegated: Arc<Delegated<bool>>,
    tasks: Tasks,
}

impl YieldStateUnit {
    /// `locale` is the language a generation is written in when its request
    /// states none. BCP 47.
    pub fn new(client: Arc<XynologClient>, locale: &str) -> YieldStateUnit {
        YieldStateUnit {
            client,
            locale: locale.to_owned(),
            delegated: Delegated::new(false),
            tasks: Tasks::new(),
        }
    }

    /// Whether a generation is under way.
    pub fn is_generating(&self) -> watch::Receiver<bool> {
        self.delegated.under_way()
    }

    /// The job asked for last, as the queue has it and then as it ended. None
    /// before the queue has it, and once dismissed.
    pub fn job(&self) -> watch::Receiver<Option<Job>> {
        self.delegated.job()
    }

    /// Why the last job ended without a result: it failed or was cancelled,
    /// or it could be followed no further. None while one is under way, after
    /// one that completed, and once dismissed.
    pub fn failure(&self) -> watch::Receiver<Option<DelegationFailure>> {
        self.delegated.failure()
    }

    /// Generate a resource from a gathered context, as
    /// `client.yield_.delegate` does, in this unit's locale when the
    /// request states no language.
    pub fn generate(&self, mut params: GenerationJobParams, asked_of: Option<&UserId>) {
        if params.language.as_deref().is_none_or(str::is_empty) {
            params.language = Some(self.locale.clone());
        }
        let delegation = self.client.yield_.delegate(params, asked_of);
        self.delegated.show(&self.tasks, true, delegation);
    }

    /// Show the last job no more, nor why it ended.
    pub fn dismiss_job(&self) {
        self.delegated.dismiss();
    }
}

impl StateUnit for YieldStateUnit {
    fn dispose(&self) {
        self.tasks.stop();
        self.delegated.end();
    }
}

impl Drop for YieldStateUnit {
    fn drop(&mut self) {
        self.dispose();
    }
}
