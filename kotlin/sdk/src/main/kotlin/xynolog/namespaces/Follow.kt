@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog.namespaces

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Deferred
import kotlinx.coroutines.async
import kotlinx.coroutines.channels.Channel.Factory.UNLIMITED
import kotlinx.coroutines.channels.ReceiveChannel
import kotlinx.coroutines.channels.produce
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
import xynolog.telemetry.callersTrace
import xynolog.transport.Carried
import xynolog.transport.Heard
import xynolog.transport.Refused
import xynolog.types.CancelledJobConclusion
import xynolog.types.FailedJobConclusion
import xynolog.types.Fault
import xynolog.types.Job
import xynolog.types.JobCancelRequest
import xynolog.types.JobCancelled
import xynolog.types.JobComplete
import xynolog.types.JobCompleteCommand
import xynolog.types.JobCreateCommand
import xynolog.types.JobCreatedResult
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
 * The channels of a job's lifecycle, what its worker says of it and what the
 * dispatcher says where it concludes the job itself, read as one so its frames
 * are heard in the order they were published.
 */
private val LIFECYCLE: List<Channel<out Any>> = listOf(Channels.JOB_REPORT_PROGRESS, Channels.JOB_COMPLETE, Channels.JOB_FAIL, Channels.JOB_CONCLUDE)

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
    else -> null
}

/**
 * Create a job and follow it to the completion its verb's jobs give
 * (protocol/contract/JOBS.md, Following a job). `completion` is that
 * completion's class; `stallMs` is how long the job may say nothing before its
 * follower gives up on it, when it gives up at all.
 */
internal fun <C : JobCompleteCommand> follow(
    links: Links,
    create: JobCreateCommand,
    completion: Class<C>,
    stallMs: Long?,
): Delegation<C> = Delegation(Running(links.scope) { report -> Follower(links, create, completion, stallMs, report).followed() })

/** How the follower's wait ended: what came, of the three it waits on, or its due time. */
private sealed interface Woke {
    class Created(val result: JobCreatedResult) : Woke

    class Arrived(val carried: Carried?) : Woke

    data object Answered : Woke

    data object Due : Woke
}

/**
 * The follower of one job. It listens before it creates the job, so a frame
 * of the job read beside the reply that names it is held, and the job's are
 * then handled in the order they came. Having heard nothing of its job for
 * the client's `jobSilenceMs`, it asks for the job's status, and again every
 * `jobStatusPollMs`, until the job says something or its status is an end.
 * An ask that fails is asked again at the next poll when `FOLLOW` names its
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

    private suspend fun within(scope: CoroutineScope): JobEvent<C> {
        val silence = links.timing.jobSilenceMs
        val poll = links.timing.jobStatusPollMs
        val frames = links.own.framesAmong(LIFECYCLE.map { it.name })
        val arriving: ReceiveChannel<Carried> = scope.produce(capacity = UNLIMITED) { frames.collect { send(it) } }
        var creating: Deferred<JobCreatedResult>? = scope.async { links.request(Operations.JOB_CREATE, create) }
        var asking: Deferred<Job>? = null
        var jobId: JobId? = null
        var held = mutableListOf<Any>()
        var askAt: Long? = null
        var stallAt: Long? = stallMs?.let { now() + it }
        try {
            while (true) {
                var at = now()
                if (stallMs != null && stallAt != null && at >= stallAt) throw stalled(jobId)
                val due = listOfNotNull(askAt, stallAt).minOrNull()
                val woke = select {
                    creating?.onAwait { Woke.Created(it) }
                    arriving.onReceiveCatching { Woke.Arrived(it.getOrNull()) }
                    asking?.onJoin { Woke.Answered }
                    if (due != null) onTimeout(maxOf(due - at, 0)) { Woke.Due }
                }
                at = now()
                val heard = mutableListOf<Any>()
                when (woke) {
                    is Woke.Created -> {
                        creating = null
                        jobId = woke.result.response.jobId
                        // Ahead of the frames held for it: the job's id is the first thing its follower gives.
                        report(JobEvent.Created(woke.result.response))
                        askAt = at + silence
                        heard.addAll(held)
                        held = mutableListOf()
                    }
                    is Woke.Arrived -> {
                        val carried = woke.carried ?: throw BusRequestError(BusRequestErrorCode.Closed, "The client closed while it was following a job")
                        val said: Any = when (val read = heardIn(carried)) {
                            is Heard.Delivered -> read.frame.payload
                            is Refused -> read
                        }
                        if (jobId == null) held += said else heard += said
                    }
                    Woke.Answered -> {
                        val answered = checkNotNull(asking)
                        asking = null
                        when (val failure = answered.getCompletionExceptionOrNull()) {
                            null -> ended(answered.getCompleted())?.let { return it }
                            // A status that could not be had is asked for again at the next poll when the follow rule
                            // names its code. Any other failure ends the follower with its code, and the job is not
                            // cancelled: the follower is what ends.
                            is BusRequestError -> askedAgain(failure, failure.reason)
                            is TransportError -> askedAgain(failure, failure.reason)
                            else -> throw failure
                        }
                    }
                    Woke.Due -> Unit
                }
                val askBy = askAt
                val id = jobId
                if (askBy != null && at >= askBy) {
                    askAt = at + poll
                    if (asking == null && id != null) {
                        asking = scope.async { links.request(Operations.JOB_STATUS_REQUESTED, JobStatusRequest(jobId = id)).response }
                    }
                }
                for (said in heard) {
                    // A refused frame names no job: it may be this job's or another's, and it is no word of the job.
                    if (said is Refused) {
                        report(JobEvent.Refused(JobEventRefusedData(said.channel, said.refusal.member, said.refusal.reason)))
                        continue
                    }
                    if (jobOf(said) != id) continue
                    when (said) {
                        is JobReportProgressCommand -> {
                            said.progress?.let { report(JobEvent.Progress(it)) }
                            askAt = at + silence
                            stallAt = stallMs?.let { at + it }
                        }
                        is JobFailCommand -> {
                            // Absent reads as final: a follower that ends early is seen, one that never ends is not.
                            if (said.willRetry != true) throw JobError(JobErrorCode.Failed, said.error, said.jobId, said.failureClass)
                            // The queue tries the job again, and the next attempt's first frame starts the silence
                            // again. The setback was heard, so the stall deadline starts again: one left running would
                            // cancel the attempt that is coming.
                            askAt = null
                            stallAt = stallMs?.let { at + it }
                            report(JobEvent.Failed(said))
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
                }
            }
        } finally {
            creating?.cancel()
            asking?.cancel()
            arriving.cancel()
            frames.close()
        }
    }

    /** Go on to the next poll after an ask for the status that failed with `code`, when the follow rule says to; else end with `failure`. */
    private fun askedAgain(failure: XynologError, code: RequestFailureCode) {
        if (!FOLLOW.retryable(RetryFacts(keyed = false, code = code))) throw failure
    }

    /**
     * A stall: the job's cancellation is asked for, as a task of the client's,
     * since the follower ends here and the request must outlive it. A job whose
     * creation was never answered has no id, and there is nothing to cancel.
     */
    private fun stalled(jobId: JobId?): JobError {
        if (jobId != null) {
            links.scope.launch(callersTrace()) {
                try {
                    links.request(Operations.JOB_CANCEL_REQUESTED, JobCancelRequest(jobId = jobId))
                } catch (_: XynologError) {
                    // A cancellation nobody awaits: its failure is nobody's to hear.
                }
            }
        }
        return JobError(JobErrorCode.Stalled, "The job stalled: nothing was heard of it within ${stallMs}ms", jobId, null)
    }

    /** How the follower of the job `jobId` ends once it was cancelled, whether it heard so or learned it from the job's status. */
    private fun cancelled(jobId: JobId): JobError = JobError(JobErrorCode.Cancelled, "The job was cancelled", jobId, null)

    /** How the job a status answered with ends the follower: with the completion it stands for, or with the job's failure. A job not yet ended goes on. */
    private fun ended(job: Job): JobEvent<C>? = when (job) {
        is JobComplete -> JobEvent.Complete(learned(job))
        is JobFailed -> throw JobError(JobErrorCode.Failed, job.error, job.metadata.id, job.failureClass)
        is JobCancelled -> throw cancelled(job.metadata.id)
        is JobPending, is JobRunning -> null
    }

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
            TransportError(TransportErrorCode.Error, "The status of job ${jobId.value} is not a completed ${create.delegated} job's: ${fault.said()}")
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
            throw TransportError(TransportErrorCode.Error, "The status of job ${jobId.value} is a ${read.verb} job's, and the job delegated is a ${create.delegated} job")
        }
        return completion.cast(read)
    }
}
