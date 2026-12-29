@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog.namespaces

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Deferred
import kotlinx.coroutines.async
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.channels.ReceiveChannel
import kotlinx.coroutines.channels.produce
import kotlinx.coroutines.flow.drop
import kotlinx.coroutines.flow.filter
import kotlinx.coroutines.launch
import kotlinx.coroutines.selects.onTimeout
import kotlinx.coroutines.selects.select
import kotlinx.coroutines.supervisorScope
import xynolog.Delegation
import xynolog.Due
import xynolog.Running
import xynolog.bus.Operations
import xynolog.channels.Channels
import xynolog.errors.BusRequestError
import xynolog.errors.BusRequestErrorCode
import xynolog.errors.JobError
import xynolog.errors.JobErrorCode
import xynolog.errors.RequestFailureCode
import xynolog.errors.TransportError
import xynolog.identifiers.JobId
import xynolog.identifiers.UserId
import xynolog.retry.FOLLOW
import xynolog.retry.RetryFacts
import xynolog.state.metadata
import xynolog.transport.Heard
import xynolog.transport.Refused
import xynolog.types.ConnectionState
import xynolog.types.Job
import xynolog.types.JobAnnouncement
import xynolog.types.JobCancelled
import xynolog.types.JobComplete
import xynolog.types.JobCreateCommand
import xynolog.types.JobDescription
import xynolog.types.JobFailed
import xynolog.types.JobPending
import xynolog.types.JobRunning
import xynolog.types.JobStatusRequest
import java.util.UUID

/** Whether what failed so is asked again: the follow rule names the code a request failed with, and what is no request's failure has none. */
internal fun isAskedAgain(failure: Throwable): Boolean {
    val code: RequestFailureCode = when (failure) {
        is BusRequestError -> failure.reason
        is TransportError -> failure.reason
        else -> return false
    }
    return FOLLOW.retryable(RetryFacts(keyed = false, code = code))
}

/** The command that asks for `job`, of whoever takes such jobs or of `askedOf` alone, under a key made here: a command sent again asks for the same job. */
internal fun creationOf(job: JobDescription, askedOf: UserId?): JobCreateCommand = JobCreateCommand(key = UUID.randomUUID().toString(), askedOf = askedOf, job = job)

/** Ask for a job and follow it to its end (protocol/contract/JOBS.md, Following a job). */
internal fun follow(links: Links, job: JobDescription, askedOf: UserId?): Delegation =
    Delegation(Running(links.scope) { report -> Follower(links, creationOf(job, askedOf), report).followed() })

/**
 * The follower of one job. It listens before it asks for the job, so what is
 * announced of the job before the reply that names it waits for that reply, and
 * is then taken in the order it came.
 *
 * It is told of each change of its job with the job as it is then, and asks for
 * the job's status only when it may have missed one: its stream opened again
 * after a drop, an announcement was refused, or the queue let go of the job. It
 * has one ask unanswered at a time, and what has it ask meanwhile has it ask
 * once more. An ask that fails is made again after the client's
 * `jobAskAgainMs` when `FOLLOW` names its code, and any other failure ends the
 * follower with it, never the job. It waits for as long as its job does.
 */
private class Follower(private val links: Links, private val create: JobCreateCommand, private val report: (Job) -> Unit) {
    suspend fun followed(): Job = supervisorScope { within(this) }

    /** The revision of the latest copy of the job given. */
    private var revision = -1L

    /** Whether something may have been missed that no ask has been made for since. */
    private var mayHaveMissed = false

    /** When an ask that failed is made again. */
    private var askAgain: Due? = null

    private suspend fun within(scope: CoroutineScope): JobComplete {
        val announced = links.own.frames(Channels.JOB_ANNOUNCE, null)
        val arriving: ReceiveChannel<Heard<JobAnnouncement>> = scope.produce(capacity = Channel.UNLIMITED) { announced.collect { send(it) } }
        val reopened = Channel<Unit>(Channel.CONFLATED)
        // Undispatched, so that the state is first read before the job is asked for: a drop from then on is seen.
        val watching = scope.launch(start = CoroutineStart.UNDISPATCHED) {
            // A reader is given `Open` again only when the stream has left it, so each one after the first follows a drop.
            links.transport.state.filter { it == ConnectionState.Open }.drop(1).collect { reopened.send(Unit) }
        }
        var asking: Deferred<Job>? = null
        try {
            val created = links.request(Operations.JOB_CREATE, create).response
            val jobId = created.metadata.id
            taken(created)?.let { return it }
            while (true) {
                // What has come is taken before anything is asked for: one ask answers for all of it.
                val waiting = arriving.tryReceive()
                if (waiting.isSuccess || waiting.isClosed) {
                    heard(jobId, waiting.getOrNull())?.let(::taken)?.let { return it }
                    continue
                }
                if (reopened.tryReceive().isSuccess) mayHaveMissed = true
                if (mayHaveMissed && asking == null) {
                    mayHaveMissed = false
                    askAgain = null
                    asking = scope.async { links.request(Operations.JOB_STATUS_REQUESTED, JobStatusRequest(jobId = jobId)).response }
                }
                val stands: Job? = select {
                    arriving.onReceiveCatching { heard(jobId, it.getOrNull()) }
                    reopened.onReceive {
                        mayHaveMissed = true
                        null
                    }
                    asking?.let { answer ->
                        answer.onJoin {
                            asking = null
                            answered(answer)
                        }
                    }
                    askAgain?.let { due ->
                        onTimeout(due.inMs()) {
                            if (due.isPast()) mayHaveMissed = true
                            null
                        }
                    }
                }
                if (stands != null) taken(stands)?.let { return it }
            }
        } finally {
            asking?.cancel()
            watching.cancel()
            arriving.cancel()
            announced.close()
        }
    }

    /** What an announcement says of the job: how it is now, or nothing where it is of another, or says that something may have been missed. */
    private fun heard(jobId: JobId, said: Heard<JobAnnouncement>?): Job? {
        when (said) {
            null -> throw BusRequestError(BusRequestErrorCode.Closed, "The client closed while it was following a job")
            // It names no job that can be read: it may have been this one or another.
            is Refused -> mayHaveMissed = true
            is Heard.Delivered -> if (said.frame.payload.jobId == jobId) {
                // With no job, the queue has let go of it, which its status says too, as the follower's end.
                said.frame.payload.job?.let { return it }
                mayHaveMissed = true
            }
        }
        return null
    }

    /** What the queue answered an ask with. The job is not over where it failed: the follower is what ends. */
    private fun answered(answer: Deferred<Job>): Job? {
        val failure = answer.getCompletionExceptionOrNull() ?: return answer.getCompleted()
        if (!isAskedAgain(failure)) throw failure
        askAgain = Due(links.clock, links.timing.jobAskAgainMs)
        return null
    }

    /**
     * A copy of the job as the queue has it: given, unless it is no later than
     * the last. The complete job is the follower's own last item. A job that
     * failed or was cancelled is given, and then thrown.
     */
    private fun taken(job: Job): JobComplete? {
        if (job.metadata.revision <= revision) return null
        revision = job.metadata.revision
        if (job is JobComplete) return job
        report(job)
        when (job) {
            is JobPending, is JobRunning -> return null
            is JobFailed -> throw JobError(JobErrorCode.Failed, job.error.value, job.metadata.id, job.failureClass)
            is JobCancelled -> throw JobError(JobErrorCode.Cancelled, "The job was cancelled", job.metadata.id, null)
        }
    }
}
