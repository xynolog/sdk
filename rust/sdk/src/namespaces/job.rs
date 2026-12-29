//! Job: a job asked for, taken, ended and stopped; each as it is announced,
//! its status, and the queue's jobs; who works on them, and, for a worker,
//! the claiming of jobs. `mark.delegate` and `yield_.delegate` ask for a job
//! and follow it.
//!
//! A job has somebody who asked for it, and, while it runs, somebody who
//! holds it. The queue alone says who that is and how the job ended. So a call
//! that comes too late is answered and does not fail: `accepted` says whether
//! the queue did it, and `job` is the job as the queue has it now.

use super::follow::asking;
use crate::bus::Typed;
use crate::channels::{
    JobAnnounce, JobCancelRequested, JobCreate, JobListRequested, JobSettle, JobStatusRequested,
    JobTake, JobWorkersRequested,
};
use crate::claims::{Claims, Roster, Worker};
use crate::client::Links;
use crate::errors::XynologError;
use crate::event_bus::BusFrames;
use crate::job_description::parts;
use crate::prelude::JobNamespace;
use crate::types::{
    self, ClaimOptions, CompletedJobSettleCommand, Instrument, JobCancelRequest, JobDescription,
    JobId, JobListRequest, JobListResponse, JobReached, JobReply, JobResult, JobRunning,
    JobSettleCommand, JobStatusRequest, JobTakeCommand, JobTakeReply, JobWorkersOfAccount,
    JobWorkersRequest, ReleasedJobSettleCommand, UserId,
};
use std::sync::Arc;

pub struct Job {
    links: Links,
    /// The client's workers, whose list the queue is told.
    roster: Arc<Roster>,
}

impl Job {
    pub(crate) fn new(links: Links, roster: Arc<Roster>) -> Job {
        Job { links, roster }
    }

    async fn settle(&self, end: impl Into<JobSettleCommand>) -> Result<JobReply, XynologError> {
        let answer = self.links.request::<JobSettle>(&end.into()).await?;
        Ok(answer.response)
    }
}

/// The attempt of `job` that is over last: 0 when none is. Whoever takes a job
/// says which they saw, so that one taken since is not taken twice. A job that
/// has ended says none, and is nobody's to take.
fn last_attempt(job: &types::Job) -> u64 {
    let last = match job {
        types::Job::JobPending(job) => job.last_attempt.as_ref(),
        types::Job::JobRunning(job) => job.last_attempt.as_ref(),
        types::Job::JobComplete(_) | types::Job::JobFailed(_) | types::Job::JobCancelled(_) => None,
    };
    last.map_or(0, |last| last.attempt.0)
}

impl JobNamespace for Job {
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

    /// One page of the jobs the queue has, or of one resource's, oldest
    /// first: the open ones, and each that ended, for as long as the queue
    /// keeps it. A page begins `after` the `next` of the one before, and an
    /// answer with no `next` is the last page, however many jobs it has.
    async fn list(&self, page: JobListRequest) -> Result<JobListResponse, XynologError> {
        let answer = self.links.request::<JobListRequested>(&page).await?;
        Ok(answer.response)
    }

    /// Ask for `job`, of `asked_of` alone where somebody is named, and follow
    /// it no further: the job as the queue has it. Asked twice, two jobs are.
    async fn create(
        &self,
        job: JobDescription,
        asked_of: Option<&UserId>,
    ) -> Result<types::Job, XynologError> {
        let answer = self
            .links
            .request::<JobCreate>(&asking(job, asked_of))
            .await?;
        Ok(answer.response)
    }

    /// Take `job`, as the caller saw it: they hold it from then on, when the
    /// answer is that it was accepted, with the context a resource is made
    /// from and what an earlier attempt made. Whoever holds a job already
    /// takes it again, and is answered the same.
    async fn take(
        &self,
        job: types::Job,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<JobTakeReply, XynologError> {
        let answer = self
            .links
            .request::<JobTake>(&JobTakeCommand {
                instrument,
                ..JobTakeCommand::new(parts(&job).0.id.clone(), last_attempt(&job))
            })
            .await?;
        Ok(answer.response)
    }

    /// Say that `job`, which the caller holds, is done, with its result where
    /// there is one to give.
    async fn complete(
        &self,
        job: JobRunning,
        result: Option<JobResult>,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<JobReply, XynologError> {
        self.settle(CompletedJobSettleCommand {
            instrument,
            result,
            ..CompletedJobSettleCommand::new(job.metadata.id, job.attempt)
        })
        .await
    }

    /// Give back `job`, which the caller holds, for somebody else to take, and
    /// say how far they came. It counts as no failure.
    async fn release(
        &self,
        job: JobRunning,
        reached: Option<JobReached>,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<JobReply, XynologError> {
        let JobReached {
            completed_units,
            unit_cursors,
        } = reached.unwrap_or_default();
        self.settle(ReleasedJobSettleCommand {
            instrument,
            completed_units,
            unit_cursors,
            ..ReleasedJobSettleCommand::new(job.metadata.id, job.attempt)
        })
        .await
    }

    /// Ask for a job to be stopped. One nobody holds is cancelled at once; of
    /// one that runs its holder is told, who ends it.
    async fn cancel(
        &self,
        job_id: &JobId,
        instrument: Option<Vec<Instrument>>,
    ) -> Result<JobReply, XynologError> {
        let answer = self
            .links
            .request::<JobCancelRequested>(&JobCancelRequest {
                instrument,
                ..JobCancelRequest::new(job_id.clone())
            })
            .await?;
        Ok(answer.response)
    }

    /// Who takes jobs here, by account: the workers each said last that it
    /// runs, what each takes and with which engine, and when that was said.
    /// It does not say that they are there now.
    async fn workers(&self) -> Result<Vec<JobWorkersOfAccount>, XynologError> {
        let answer = self
            .links
            .request::<JobWorkersRequested>(&JobWorkersRequest {})
            .await?;
        Ok(answer.response.accounts)
    }

    /// A worker's side: claim the jobs `worker` accepts, and hold one at a
    /// time. Claiming begins when the claims are first read, and each job they
    /// hand out says how it goes, commits its own annotations and ends once
    /// (protocol/contract/WORKER-CONTRACT.md). The transport's
    /// stream must name `claims::JOB_CLAIM_CHANNELS`, and
    /// `claims::JOB_COMMIT_CHANNELS` for a worker that commits. The worker is
    /// the caller's: given to another client's claims later, it brings the job
    /// it holds.
    fn claim(&self, worker: &Worker, options: Option<ClaimOptions>) -> Claims {
        Claims::new(
            self.roster.clone(),
            worker.clone(),
            &options.unwrap_or_default(),
        )
    }
}
