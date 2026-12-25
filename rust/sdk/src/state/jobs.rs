//! Every job of a knowledge base, or of one of its resources, as one state.
//!
//! It is every job the queue has, whoever asked for it: the open ones, and
//! each that ended, for as long as the queue keeps it. It rests on the
//! queue's word alone (protocol/contract/JOBS.md § Following every job), and
//! starts no job and cancels none.
//!
//! It lists the jobs each time the client's stream opens, a page after
//! another, and takes each change of a job as the dispatcher announces it. Of
//! two copies of a job it holds the one of the higher revision, however each
//! reached it. An announcement it cannot read may be of any job, and so may
//! one it missed by falling behind, so it lists them all again. A listing
//! that fails is told as the state's `failure`, and the jobs stay as they
//! were last known; one that may yet succeed is begun again after the
//! client's `job_status_poll`.
//!
//! One task does all of it, so an opening, an announcement and a page are
//! each taken whole, and of those that are ready at once in that order. An
//! opening gives up the listing before it, whose answer is then not read,
//! though it has come. A listing remembers what was announced since it began,
//! so a page that was read before an announcement neither brings back a job
//! the queue has let go of nor lets go of one it was too early to give.

use super::{Held, Tasks};
use crate::bus::Typed;
use crate::channels::JobAnnounce;
use crate::client::XynologClient;
use crate::errors::XynologError;
use crate::event_bus::BusFrames;
use crate::prelude::JobNamespace;
use crate::retry::{FOLLOW, RetryFacts};
use crate::state_unit::StateUnit;
use crate::transport::BoxFuture;
use crate::types::{
    ConnectionState, Job, JobAnnouncement, JobId, JobListRequest, JobListResponse, JobMetadata,
    JobParams, JobPosition, JobsState, ResourceId,
};
use std::collections::{HashMap, HashSet};
use std::error::Error;
use std::future::pending;
use std::sync::Arc;
use tokio::sync::watch;
use tokio::time::{Instant, sleep_until};

/// How many jobs each page is asked for.
const PAGE_JOBS: u16 = 200;

struct Shared {
    state: Held<JobsState>,
    tasks: Tasks,
}

/// See the module's documentation.
pub struct JobsStateUnit {
    shared: Arc<Shared>,
}

impl JobsStateUnit {
    /// The jobs of the resource `resource_id`, or, with none, every job of
    /// the knowledge base.
    pub fn new(client: Arc<XynologClient>, resource_id: Option<&ResourceId>) -> JobsStateUnit {
        let shared = Arc::new(Shared {
            state: Held::new(JobsState::new(Vec::new(), false)),
            tasks: Tasks::new(),
        });
        // Taken now, so each job announced from here on is heard.
        let announced = client.job.announce();
        let connection = client.state();
        let jobs = Jobs {
            shared: shared.clone(),
            client,
            resource_id: resource_id.cloned(),
            held: HashMap::new(),
            is_listed: false,
            failure: None,
            listing: Listing::Idle,
        };
        shared.tasks.spawn(jobs.follow(connection, announced));
        JobsStateUnit { shared }
    }

    /// The jobs, whether they have been listed yet, and why the last listing
    /// failed.
    pub fn state(&self) -> watch::Receiver<JobsState> {
        self.shared.state.read()
    }
}

/// How far the listing of the jobs is.
enum Listing {
    /// Nothing is asked for.
    Idle,
    /// A page is on its way.
    UnderWay {
        /// Each job the listing has given, or that was announced since it
        /// began.
        heard_of: HashSet<JobId>,
        page: BoxFuture<'static, Result<JobListResponse, XynologError>>,
    },
    /// The last one failed, and the next begins then.
    Due(Instant),
}

/// What a listing comes to.
enum Came {
    Page {
        heard_of: HashSet<JobId>,
        answer: Result<JobListResponse, XynologError>,
    },
    Due,
}

impl Listing {
    /// What it comes to next; never, when nothing is asked for.
    async fn next(&mut self) -> Came {
        match self {
            Listing::Idle => pending().await,
            Listing::UnderWay { heard_of, page } => {
                let answer = page.await;
                Came::Page {
                    heard_of: std::mem::take(heard_of),
                    answer,
                }
            }
            Listing::Due(at) => {
                sleep_until(*at).await;
                Came::Due
            }
        }
    }
}

/// What every job has, whatever its status.
fn parts(job: &Job) -> (&JobMetadata, &JobParams) {
    match job {
        Job::JobPending(job) => (&job.metadata, &job.params),
        Job::JobRunning(job) => (&job.metadata, &job.params),
        Job::JobComplete(job) => (&job.metadata, &job.params),
        Job::JobFailed(job) => (&job.metadata, &job.params),
        Job::JobCancelled(job) => (&job.metadata, &job.params),
    }
}

/// The jobs as the unit's one task follows them.
struct Jobs {
    shared: Arc<Shared>,
    client: Arc<XynologClient>,
    resource_id: Option<ResourceId>,
    held: HashMap<JobId, Job>,
    is_listed: bool,
    failure: Option<Arc<dyn Error + Send + Sync>>,
    listing: Listing,
}

impl Jobs {
    async fn follow(
        mut self,
        mut connection: watch::Receiver<ConnectionState>,
        mut announced: Typed<JobAnnounce, BusFrames>,
    ) {
        let (mut connects, mut hears) = (true, true);
        if *connection.borrow_and_update() == ConnectionState::Open {
            self.list();
        }
        loop {
            tokio::select! {
                // In this order: an opening gives up the listing under way
                // and the wait for one, so neither is acted on beside it.
                biased;
                changed = connection.changed(), if connects => match changed {
                    // Each `Open` read here is an opening, though the state
                    // it opened from was missed: it has changed since.
                    Ok(()) => if *connection.borrow_and_update() == ConnectionState::Open {
                        self.list();
                    },
                    Err(_) => connects = false,
                },
                one = announced.next(), if hears => match one {
                    Some(Ok(one)) => self.heard(one.payload),
                    // Refused, or missed: of any job.
                    Some(Err(_)) => self.list(),
                    None => hears = false,
                },
                came = self.listing.next() => match came {
                    Came::Page { heard_of, answer: Ok(page) } => self.take_page(heard_of, page),
                    Came::Page { answer: Err(failure), .. } => self.failed(failure),
                    Came::Due => self.list(),
                },
            }
        }
    }

    /// Begin a listing, in place of the one under way or the wait for one:
    /// the answer to one given up is not read.
    fn list(&mut self) {
        self.ask(HashSet::new(), None);
    }

    /// Ask for the page that begins `after`, of a listing that has
    /// `heard_of` these.
    fn ask(&mut self, heard_of: HashSet<JobId>, after: Option<JobPosition>) {
        let client = self.client.clone();
        let request = JobListRequest {
            resource_id: self.resource_id.clone(),
            after,
            limit: PAGE_JOBS,
        };
        self.listing = Listing::UnderWay {
            heard_of,
            page: Box::pin(async move { client.job.list(request).await }),
        };
    }

    fn take_page(&mut self, mut heard_of: HashSet<JobId>, page: JobListResponse) {
        let mut changed = false;
        for job in page.jobs {
            let id = &parts(&job).0.id;
            // One the queue has let go of since the page was read.
            if heard_of.contains(id) && !self.held.contains_key(id) {
                continue;
            }
            heard_of.insert(id.clone());
            changed |= self.take(job);
        }
        if page.next.is_some() {
            self.ask(heard_of, page.next);
        } else {
            let held = self.held.len();
            self.held.retain(|id, _| heard_of.contains(id));
            changed |= self.held.len() < held || !self.is_listed || self.failure.is_some();
            self.is_listed = true;
            self.failure = None;
            self.listing = Listing::Idle;
        }
        if changed {
            self.show();
        }
    }

    /// Say why the listing failed, and wait to list again when it may yet
    /// succeed.
    fn failed(&mut self, failure: XynologError) {
        let facts = RetryFacts {
            code: failure.request_failure_code(),
            ..RetryFacts::default()
        };
        self.listing = if FOLLOW.retryable(&facts) {
            Listing::Due(Instant::now() + self.client.timing().job_status_poll)
        } else {
            Listing::Idle
        };
        self.failure = Some(Arc::new(failure));
        self.show();
    }

    fn heard(&mut self, announced: JobAnnouncement) {
        let JobAnnouncement { job_id, job, .. } = announced;
        if let (Some(job), Some(followed)) = (&job, &self.resource_id)
            && parts(job).1.resource_id != *followed
        {
            return;
        }
        if let Listing::UnderWay { heard_of, .. } = &mut self.listing {
            heard_of.insert(job_id.clone());
        }
        let changed = match job {
            Some(job) => self.take(job),
            None => self.held.remove(&job_id).is_some(),
        };
        if changed {
            self.show();
        }
    }

    /// Hold `job`, unless the copy held is as late. Whether it was taken.
    fn take(&mut self, job: Job) -> bool {
        let metadata = parts(&job).0;
        let is_later = self
            .held
            .get(&metadata.id)
            .is_none_or(|held| parts(held).0.revision < metadata.revision);
        if is_later {
            self.held.insert(metadata.id.clone(), job);
        }
        is_later
    }

    /// Tell the state's readers of the jobs as they are now, in the queue's
    /// own order: oldest first, and by id among equals, both as text.
    fn show(&self) {
        let mut jobs: Vec<Job> = self.held.values().cloned().collect();
        jobs.sort_by(|one, other| {
            let (one, other) = (parts(one).0, parts(other).0);
            (&one.created, &one.id).cmp(&(&other.created, &other.id))
        });
        self.shared.state.raise(JobsState {
            jobs,
            is_listed: self.is_listed,
            failure: self.failure.clone(),
        });
    }
}

impl StateUnit for JobsStateUnit {
    fn dispose(&self) {
        self.shared.tasks.stop();
        self.shared.state.end();
    }
}

impl Drop for JobsStateUnit {
    fn drop(&mut self) {
        self.dispose();
    }
}
