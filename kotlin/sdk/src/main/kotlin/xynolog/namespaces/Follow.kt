@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog.namespaces

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Deferred
import kotlinx.coroutines.async
import kotlinx.coroutines.channels.Channel.Factory.CONFLATED
import kotlinx.coroutines.channels.Channel.Factory.UNLIMITED
import kotlinx.coroutines.channels.ReceiveChannel
import kotlinx.coroutines.channels.produce
import kotlinx.coroutines.flow.drop
import kotlinx.coroutines.flow.filter
import kotlinx.coroutines.launch
import kotlinx.coroutines.selects.onTimeout
import kotlinx.coroutines.selects.select
import kotlinx.coroutines.supervisorScope
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonObject
import xynolog.Delegation
import xynolog.Running
import xynolog.bus.Operations
import xynolog.bus.UNDECODED
import xynolog.bus.faultOf
import xynolog.bus.heard
import xynolog.bus.said
import xynolog.channels.Channel
import xynolog.channels.Channels
import xynolog.errors.BusRequestError
import xynolog.errors.BusRequestErrorCode
import xynolog.errors.JobError
import xynolog.errors.JobErrorCode
import xynolog.errors.RequestFailureCode
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.errors.XynologError
import xynolog.identifiers.JobId
import xynolog.retry.FOLLOW
import xynolog.retry.RetryFacts
import xynolog.state.metadata
import xynolog.telemetry.callersTrace
import xynolog.transport.Carried
import xynolog.transport.Heard
import xynolog.transport.Refused
import xynolog.types.CancelledJobConclusion
import xynolog.types.ConnectionState
import xynolog.types.FailedJobConclusion
import xynolog.types.Fault
import xynolog.types.Job
import xynolog.types.JobAnnouncement
import xynolog.types.JobCancelRequest
import xynolog.types.JobCancelled
import xynolog.types.JobComplete
import xynolog.types.JobCompleteCommand
import xynolog.types.JobCreateCommand
import xynolog.types.JobEvent
import xynolog.types.JobEventRefusedData
import xynolog.types.JobFailCommand
import xynolog.types.JobFailed
import xynolog.types.JobPending
import xynolog.types.JobReportProgressCommand
import xynolog.types.JobRunning
import xynolog.types.JobStatusRequest
import xynolog.types.JobStoredResult
import xynolog.types.JobType
import xynolog.types.MarkJobCompleteCommand
import xynolog.types.MarkJobCreateCommand
import xynolog.types.YieldJobCompleteCommand
import xynolog.types.YieldJobCreateCommand
import xynolog.types.wireJson

/**
 * The channels of a job's lifecycle, what its worker says of it, what the
 * dispatcher says where it concludes the job itself, and the job as the queue
 * has it after each change, read as one so its frames are heard in the order
 * they were published.
 */
private val LIFECYCLE: List<Channel<out Any>> =
    listOf(Channels.JOB_REPORT_PROGRESS, Channels.JOB_COMPLETE, Channels.JOB_FAIL, Channels.JOB_CONCLUDE, Channels.JOB_ANNOUNCE)

/** The verb whose job a creation asks for, as the wire spells it. */
private val JobCreateCommand.delegated: String
    get() = when (this) {
        is MarkJobCreateCommand -> jobType.value
        is YieldJobCreateCommand -> jobType.value
    }

private val JobCompleteCommand.job: JobId
    get() = when (this) {
        is MarkJobCompleteCommand -> jobId
        is YieldJobCompleteCommand -> jobId
    }

private val JobCompleteCommand.verb: String
    get() = when (this) {
        is MarkJobCompleteCommand -> jobType.value
        is YieldJobCompleteCommand -> jobType.value
    }

/** A frame of some job's lifecycle, as its channel's typed read hears it; a failed conclusion, as the `job:fail` it stands for. */
private fun heardIn(carried: Carried): Heard<Any> {
    if (carried.channel != Channels.JOB_CONCLUDE.name) return heard(LIFECYCLE.single { it.name == carried.channel }, carried)
    return when (val read = heard(Channels.JOB_CONCLUDE, carried)) {
        is Refused -> read
        is Heard.Delivered -> when (read.frame.payload) {
            is CancelledJobConclusion -> read
            // A `job:fail` that states more, which reading it as one leaves behind.
            is FailedJobConclusion -> heard(Channels.JOB_FAIL.payload, Channels.JOB_FAIL.stamps, carried)
        }
    }
}

/** The job a frame of the lifecycle is of. */
private fun jobOf(said: Any): JobId? = when (said) {
    is JobReportProgressCommand -> said.jobId
    is JobFailCommand -> said.jobId
    is JobCompleteCommand -> said.job
    is CancelledJobConclusion -> said.jobId
    is JobAnnouncement -> said.jobId
    else -> null
}

/** Whether what failed so is asked again: the follow rule names the code a request failed with, and what is no request's failure has none. */
internal fun isAskedAgain(failure: Throwable): Boolean {
    val code: RequestFailureCode = when (failure) {
        is BusRequestError -> failure.reason
        is TransportError -> failure.reason
        else -> return false
    }
    return FOLLOW.retryable(RetryFacts(keyed = false, code = code))
}

/**
 * Create a job and follow it to the completion its verb's jobs give
 * (protocol/contract/JOBS.md, Following a job). `completion` is that
 * completion's class; `stallMs` is how long the job may run and say nothing
 * before its follower gives up on it, when it gives up at all.
 */
internal fun <C : JobCompleteCommand> follow(
    links: Links,
    create: JobCreateCommand,
    completion: Class<C>,
    stallMs: Long?,
): Delegation<C> = Delegation(Running(links.scope) { report -> Follower(links, create, completion, stallMs, report).followed() })

/** How the follower's wait ended: what came, of the three it waits on, or its due time. */
private sealed interface Woke {
    class Arrived(val carried: Carried?) : Woke

    data object Reopened : Woke

    data object Answered : Woke

    data object Due : Woke
}

/**
 * The follower of one job. It listens before it creates the job, so what is
 * said of the job before the reply that names it waits for that reply, and is
 * then handled in the order it came.
 *
 * It is told how its job goes, and asks for the job's status only when it may
 * have missed something: its stream opened again after a drop, a frame was
 * refused, or the queue let go of the job. It has one ask unanswered at a
 * time, and what has it ask meanwhile has it ask once more. An ask that fails
 * is made again after the client's `jobAskAgainMs` when `FOLLOW` names its
 * code, and any other failure ends the follower with it.
 *
 * The dispatcher concludes a job itself where no worker says how it ended,
 * with a `job:conclude`. A cancellation ends the follower as `job.cancelled`.
 * The conclusion of a job whose worker went silent is read as the `job:fail`
 * it stands for.
 */
private class Follower<C : JobCompleteCommand>(
    private val links: Links,
    private val create: JobCreateCommand,
    private val completion: Class<C>,
    private val stallMs: Long?,
    private val report: (JobEvent<C>) -> Unit,
) {
    suspend fun followed(): JobEvent<C> = supervisorScope { within(this) }

    private val origin = links.clock.markNow()

    /** The client's time, in milliseconds since the follower began. */
    private fun now(): Long = origin.elapsedNow().inWholeMilliseconds

    /** The revision of the latest copy of the job taken, announced or asked for. */
    private var revision = -1L

    /** Whether something may have been missed that no ask has been made for since. */
    private var mayHaveMissed = false

    /** When an ask that failed is made again. */
    private var askAgainAt: Long? = null

    /** When the job is given up on: null while it does not run, and always when it is never given up on. */
    private var stallAt: Long? = null

    private suspend fun within(scope: CoroutineScope): JobEvent<C> {
        val frames = links.own.framesAmong(LIFECYCLE.map { it.name })
        val arriving: ReceiveChannel<Carried> = scope.produce(capacity = UNLIMITED) { frames.collect { send(it) } }
        val reopened = kotlinx.coroutines.channels.Channel<Unit>(CONFLATED)
        // Undispatched, so that the state is first read before the job is asked for: a drop from then on is seen.
        val watching = scope.launch(start = CoroutineStart.UNDISPATCHED) {
            // A reader is given `Open` again only when the stream has left it, so each one after the first follows a drop.
            links.transport.state.filter { it == ConnectionState.Open }.drop(1).collect { reopened.send(Unit) }
        }
        var asking: Deferred<Job>? = null
        try {
            val created = links.request(Operations.JOB_CREATE, create).response
            val jobId = created.jobId
            report(JobEvent.Created(created))
            while (true) {
                if (mayHaveMissed && asking == null) {
                    mayHaveMissed = false
                    askAgainAt = null
                    asking = scope.async { links.request(Operations.JOB_STATUS_REQUESTED, JobStatusRequest(jobId = jobId)).response }
                }
                val due = listOfNotNull(askAgainAt, stallAt).minOrNull()
                val woke = select {
                    arriving.onReceiveCatching { Woke.Arrived(it.getOrNull()) }
                    reopened.onReceive { Woke.Reopened }
                    asking?.onJoin { Woke.Answered }
                    if (due != null) onTimeout(maxOf(due - now(), 0)) { Woke.Due }
                }
                when (woke) {
                    is Woke.Arrived -> {
                        val carried = woke.carried ?: throw BusRequestError(BusRequestErrorCode.Closed, "The client closed while it was following a job")
                        when (val read = heardIn(carried)) {
                            is Heard.Delivered -> if (jobOf(read.frame.payload) == jobId) told(read.frame.payload)?.let { return it }
                            // A refused frame names no job: it may be this job's or another's, and it is no word of the job.
                            is Refused -> {
                                report(JobEvent.Refused(JobEventRefusedData(read.channel, read.refusal.member, read.refusal.reason)))
                                mayHaveMissed = true
                            }
                        }
                    }
                    Woke.Reopened -> mayHaveMissed = true
                    Woke.Answered -> {
                        val answered = checkNotNull(asking)
                        asking = null
                        when (val failure = answered.getCompletionExceptionOrNull()) {
                            null -> taken(answered.getCompleted())?.let { return it }
                            // The job is not cancelled: the follower is what ends.
                            else -> if (isAskedAgain(failure)) askAgainAt = now() + links.timing.jobAskAgainMs else throw failure
                        }
                    }
                    Woke.Due -> {
                        val at = now()
                        stallAt?.let { if (at >= it) throw stalled(jobId) }
                        askAgainAt?.let { if (at >= it) mayHaveMissed = true }
                    }
                }
            }
        } finally {
            asking?.cancel()
            watching.cancel()
            arriving.cancel()
            frames.close()
        }
    }

    /** What is said of the job on its channels: how it ends the follower, when it completes the job. An end that is no completion is thrown. */
    private fun told(said: Any): JobEvent<C>? {
        when (said) {
            is JobReportProgressCommand -> {
                said.progress?.let { report(JobEvent.Progress(it)) }
                // The channels have no order between them: a report may be of an attempt that is over, and starts nothing.
                if (stallAt != null) stallAt = stallDeadline()
            }
            is JobFailCommand -> {
                // Absent reads as final: a follower that ends early is seen, one that never ends is not.
                if (said.willRetry != true) throw JobError(JobErrorCode.Failed, said.error, said.jobId, said.failureClass)
                stallAt = null
                report(JobEvent.Failed(said))
            }
            is JobAnnouncement -> when (val job = said.job) {
                // The queue let go of the job, which its status says too, as the follower's end.
                null -> mayHaveMissed = true
                else -> return taken(job)
            }
            is JobCompleteCommand -> {
                // The job completed: the frame is read as the delegated verb's completion.
                if (completion.isInstance(said)) return JobEvent.Complete(completion.cast(said))
                throw TransportError(
                    TransportErrorCode.Error,
                    "The job:complete of job ${said.job.value} is a ${said.verb} job's, and the job delegated is a ${create.delegated} job",
                )
            }
            is CancelledJobConclusion -> throw cancelled(said.jobId)
        }
        return null
    }

    /**
     * A copy of the job as the queue has it, announced or asked for: how it
     * ends the follower, when it says the job completed. An end that is no
     * completion is thrown. A copy no later than the latest taken changes
     * nothing.
     */
    private fun taken(job: Job): JobEvent<C>? {
        if (job.metadata.revision <= revision) return null
        revision = job.metadata.revision
        when (job) {
            is JobPending -> stallAt = null
            is JobRunning -> stallAt = stallDeadline()
            is JobComplete -> return JobEvent.Complete(learned(job))
            is JobFailed -> throw JobError(JobErrorCode.Failed, job.error, job.metadata.id, job.failureClass)
            is JobCancelled -> throw cancelled(job.metadata.id)
        }
        return null
    }

    /** When a job that runs and says nothing from now on is given up on. */
    private fun stallDeadline(): Long? = stallMs?.let { now() + it }

    /** A stall: the job's cancellation is asked for, as a task of the client's, since the follower ends here and the request must outlive it. */
    private fun stalled(jobId: JobId): JobError {
        links.scope.launch(callersTrace()) {
            try {
                links.request(Operations.JOB_CANCEL_REQUESTED, JobCancelRequest(jobId = jobId))
            } catch (_: XynologError) {
                // A cancellation nobody awaits: its failure is nobody's to hear.
            }
        }
        return JobError(JobErrorCode.Stalled, "The job stalled: nothing was heard of it within ${stallMs}ms", jobId, null)
    }

    /** How the follower of the job `jobId` ends once it was cancelled, whether it was concluded so or the queue has it so. */
    private fun cancelled(jobId: JobId): JobError = JobError(JobErrorCode.Cancelled, "The job was cancelled", jobId, null)

    /**
     * The completion a complete job stands for, read as the delegated verb's.
     * A job states its type, and a result of any verb's: what it states is
     * given to the completions' own shape to read, and nothing here says
     * which result is which verb's.
     */
    private fun learned(job: JobComplete): C {
        val jobId = job.metadata.id
        val resourceId = job.params.resourceId
        val stated = when (job.metadata.type) {
            JobType.Mark -> wireJson.encodeToJsonElement(MarkJobCompleteCommand.serializer(), MarkJobCompleteCommand(resourceId = resourceId, jobId = jobId))
            JobType.Yield -> wireJson.encodeToJsonElement(YieldJobCompleteCommand.serializer(), YieldJobCompleteCommand(resourceId = resourceId, jobId = jobId))
        }.jsonObject
        fun notCompleted(fault: Fault) =
            TransportError(TransportErrorCode.Error, "Job ${jobId.value}, as the queue has it, is not a completed ${create.delegated} job's: ${fault.said()}")
        // A job completed without a result is stored with an empty one: an object that holds nothing.
        val payload = when (val result = job.result) {
            JobStoredResult.Empty -> stated
            else -> JsonObject(stated + ("result" to wireJson.encodeToJsonElement(JobStoredResult.serializer(), result)))
        }
        val fault = faultOf(JobCompleteCommand.serializer().descriptor, payload)
        if (fault != null) throw notCompleted(fault)
        val read = try {
            wireJson.decodeFromJsonElement(JobCompleteCommand.serializer(), payload)
        } catch (_: IllegalArgumentException) {
            throw notCompleted(UNDECODED)
        }
        if (!completion.isInstance(read)) {
            throw TransportError(TransportErrorCode.Error, "Job ${jobId.value}, as the queue has it, is a ${read.verb} job, and the job delegated is a ${create.delegated} job")
        }
        return completion.cast(read)
    }
}
