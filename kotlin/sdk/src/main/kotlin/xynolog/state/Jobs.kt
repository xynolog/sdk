package xynolog.state

import xynolog.errors.DelegationFailure
import xynolog.errors.JobError
import xynolog.errors.JobErrorCode

/** Whether a job ended because it was cancelled: its commits stand, and its display stays to say so. */
internal fun cancelled(failure: DelegationFailure): Boolean = failure is JobError && failure.reason == JobErrorCode.Cancelled
