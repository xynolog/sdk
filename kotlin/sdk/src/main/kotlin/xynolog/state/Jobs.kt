package xynolog.state

import xynolog.errors.DelegationFailure
import xynolog.errors.JobError
import xynolog.errors.JobErrorCode
import xynolog.types.Job
import xynolog.types.JobCancelled
import xynolog.types.JobComplete
import xynolog.types.JobFailed
import xynolog.types.JobMetadata
import xynolog.types.JobParams
import xynolog.types.JobPending
import xynolog.types.JobRunning

/** Whether a job ended because it was cancelled: its commits stand, and its display stays to say so. */
internal fun cancelled(failure: DelegationFailure): Boolean = failure is JobError && failure.reason == JobErrorCode.Cancelled

/** What the queue keeps of a job, whatever its status. */
internal val Job.metadata: JobMetadata
    get() = when (this) {
        is JobPending -> metadata
        is JobRunning -> metadata
        is JobComplete -> metadata
        is JobFailed -> metadata
        is JobCancelled -> metadata
    }

/** What a job was asked for, whatever its status. */
internal val Job.params: JobParams
    get() = when (this) {
        is JobPending -> params
        is JobRunning -> params
        is JobComplete -> params
        is JobFailed -> params
        is JobCancelled -> params
    }
