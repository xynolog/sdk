//! Job: a job's lifecycle as it is announced, its status, the queue's jobs, a
//! job's cancellation, and, for a worker, the claiming of jobs. Creating a
//! job is `mark.delegate` and `yield_.delegate`.

use crate::bus::Typed;
use crate::channels::{
    JobAnnounce, JobCancelRequested, JobComplete, JobConclude, JobFail, JobListRequested,
    JobQueued, JobReportProgress, JobStatusRequested,
};
use crate::claims::Claims;
use crate::client::Links;
use crate::errors::{BusRequestError, BusRequestErrorCode, XynologError};
use crate::event_bus::BusFrames;
use crate::prelude::JobNamespace;
use crate::timing::{JOB_POLL, JOB_POLL_TIMEOUT};
use crate::types::{
    self, ClaimOptions, JobCancelRequest, JobId, JobListRequest, JobListResponse, JobPollOptions,
    JobStatusRequest,
};
use std::time::Duration;
use tokio::time::Instant;

pub struct Job {
    links: Links,
}

impl Job {
    pub(crate) fn new(links: Links) -> Job {
        Job { links }
    }
}

impl JobNamespace for Job {
    /// Every `job:queued` from now on: each pending job, announced with its
    /// description less its input. Whether one is a job a claim would take is
    /// `job_filter::job_matches_filter`'s to say.
    fn queued(&self) -> Typed<JobQueued, BusFrames> {
        self.links.own.stream::<JobQueued>()
    }

    /// Every `job:report-progress` from now on, of every job.
    fn progress(&self) -> Typed<JobReportProgress, BusFrames> {
        self.links.own.stream::<JobReportProgress>()
    }

    /// Every `job:complete` from now on, of every job.
    fn complete(&self) -> Typed<JobComplete, BusFrames> {
        self.links.own.stream::<JobComplete>()
    }

    /// Every `job:fail` from now on, of every job.
    fn fail(&self) -> Typed<JobFail, BusFrames> {
        self.links.own.stream::<JobFail>()
    }

    /// Every `job:conclude` from now on, of every job: each a cancellation,
    /// or the dispatcher's conclusion of a job whose worker went silent.
    fn conclude(&self) -> Typed<JobConclude, BusFrames> {
        self.links.own.stream::<JobConclude>()
    }

    /// Every `job:announce` from now on, of every job: each a job as the
    /// queue has it after a change, or, with no `job`, the queue's letting go
    /// of one.
    fn announce(&self) -> Typed<JobAnnounce, BusFrames> {
        self.links.own.stream::<JobAnnounce>()
    }

    /// The job as the queue holds it, in the state it is in. A `yield` job's
    /// params are given without their `context`.
    async fn status(&self, job_id: &JobId) -> Result<types::Job, XynologError> {
        let answer = self
            .links
            .request::<JobStatusRequested>(&JobStatusRequest {
                job_id: job_id.clone(),
            })
            .await?;
        Ok(answer.response)
    }

    /// Ask for a job's status at once, and then every `options.every_ms`
    /// (`timing::JOB_POLL` when it is `None`), until it has ended, giving
    /// each answer to `on_status`, when given: the job as it ended. One that
    /// has not ended `options.within_ms` (`timing::JOB_POLL_TIMEOUT` when it
    /// is `None`) of the first ask, its asks and the waits between them
    /// included, fails as a timeout at that limit.
    async fn poll_until_complete(
        &self,
        job_id: &JobId,
        options: Option<JobPollOptions>,
        mut on_status: Option<&mut (dyn FnMut(&types::Job) + Send)>,
    ) -> Result<types::Job, XynologError> {
        let options = options.unwrap_or_default();
        let every = options.every_ms.map_or(JOB_POLL, Duration::from_millis);
        let within = options
            .within_ms
            .map_or(JOB_POLL_TIMEOUT, Duration::from_millis);
        let deadline = Instant::now() + within;
        let timed_out = || -> XynologError {
            BusRequestError::new(
                BusRequestErrorCode::Timeout,
                format!("Job polling timeout after {}ms", within.as_millis()),
            )
            .into()
        };
        loop {
            let Ok(asked) = tokio::time::timeout_at(deadline, self.status(job_id)).await else {
                return Err(timed_out());
            };
            let job = asked?;
            if let Some(on_status) = on_status.as_mut() {
                on_status(&job);
            }
            match job {
                types::Job::JobComplete(_)
                | types::Job::JobFailed(_)
                | types::Job::JobCancelled(_) => return Ok(job),
                types::Job::JobPending(_) | types::Job::JobRunning(_) => {}
            }
            tokio::time::sleep_until((Instant::now() + every).min(deadline)).await;
            if Instant::now() >= deadline {
                return Err(timed_out());
            }
        }
    }

    /// One page of the jobs the queue has, or of one resource's, oldest
    /// first: the open ones, and each that ended, for as long as the queue
    /// keeps it. A page begins `after` the `next` of the one before, and an
    /// answer with no `next` is the last page, however many jobs it has.
    async fn list(&self, page: JobListRequest) -> Result<JobListResponse, XynologError> {
        let answer = self.links.request::<JobListRequested>(&page).await?;
        Ok(answer.response)
    }

    /// Cancel one job: whether the queue acted on it. A pending job is
    /// cancelled outright; a running one is left to its worker, so true
    /// means accepted, not stopped. False is a job the queue does not know,
    /// or one already over.
    async fn cancel(&self, job_id: &JobId) -> Result<bool, XynologError> {
        let request = JobCancelRequest::new(job_id.clone());
        let answer = self.links.request::<JobCancelRequested>(&request).await?;
        Ok(answer.response.cancelled)
    }

    /// A worker's side: claim the jobs `options.accepts` describes, and hold
    /// one at a time. Claiming begins when the claims are first read, and each
    /// job they hand out says its own lifecycle, commits its own annotations
    /// and settles once (protocol/contract/WORKER-CONTRACT.md). The transport's
    /// stream must name `claims::JOB_CLAIM_CHANNELS`, and
    /// `claims::JOB_COMMIT_CHANNELS` for a worker that commits.
    fn claim(&self, options: ClaimOptions) -> Claims {
        Claims::new(
            self.links.transport.clone(),
            self.links.wire.clone(),
            options,
        )
    }
}
