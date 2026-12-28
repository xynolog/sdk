//! What a job was asked to do, by its type.
//!
//! A job's `params` are what everybody is given of it: its resource, and what
//! was asked, whose schema the job's type says. This reads them as that
//! schema's, whoever asked for the job and however it stands. It reads the
//! job alone, so of a job that makes a resource it gives what was asked for
//! without the `context` it is made from, which only its holder is given.

use crate::required::read_as;
use crate::types::{Job, JobMetadata, JobParams, JobType, MarkJobParams, YieldJobRequest};
use serde_json::Value;

/// What a job was asked to do.
#[derive(Debug, Clone, PartialEq)]
pub enum JobRequest {
    Mark(MarkJobParams),
    Yield(YieldJobRequest),
}

/// What `job` was asked to do.
///
/// # Errors
///
/// The first fault of its parameters as its type's, for a job whose
/// parameters are another's. The queue takes no such job.
pub fn job_description(job: &Job) -> Result<JobRequest, String> {
    let (metadata, params) = parts(job);
    let asked = Value::Object(params.rest.clone());
    match metadata.r#type {
        JobType::Mark => read_as(asked).map(JobRequest::Mark),
        JobType::Yield => read_as(asked).map(JobRequest::Yield),
    }
}

/// What every job has, whatever its status.
pub(crate) fn parts(job: &Job) -> (&JobMetadata, &JobParams) {
    match job {
        Job::JobPending(job) => (&job.metadata, &job.params),
        Job::JobRunning(job) => (&job.metadata, &job.params),
        Job::JobComplete(job) => (&job.metadata, &job.params),
        Job::JobFailed(job) => (&job.metadata, &job.params),
        Job::JobCancelled(job) => (&job.metadata, &job.params),
    }
}
