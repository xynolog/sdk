package xynolog.jobs

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Deferred
import kotlinx.coroutines.Job
import kotlinx.serialization.json.JsonObject
import xynolog.errors.BusRequestError
import xynolog.errors.BusRequestErrorCode
import xynolog.state.metadata
import xynolog.telemetry.freshTrace
import xynolog.telemetry.inTheJobsTrace
import xynolog.transport.Variable
import xynolog.transport.Watched
import xynolog.types.FailedJobSettleCommand
import xynolog.types.FailureClass
import xynolog.types.GatheredContext
import xynolog.types.HeldJobRecord
import xynolog.types.JobClaimReply
import xynolog.types.JobHeld
import xynolog.types.JobReply
import xynolog.types.JobRunning
import xynolog.types.JobSettleCommand
import xynolog.types.JobType
import xynolog.types.MarkJobParams
import xynolog.types.ReleasedJobSettleCommand
import xynolog.types.TraceCarrier
import xynolog.types.YieldJobParams
import xynolog.types.wireJson
import xynolog.types.Job as QueuesJob

/**
 * The attempt a worker has in hand: what its messages name it by, how the job
 * stands as far as it knows, and its end once it has one.
 */
internal class Holding(
    val record: HeldJobRecord,
    /** The trace the reply that handed the job over arrived in, or the one begun for it when that reply arrived in none. */
    val trace: TraceCarrier,
    /** That of the last copy taken of the job. */
    private var revision: Long,
    stopAsked: Boolean,
) {
    private val signalled = Variable(stopAsked)

    /** Whether the work should stop: a stop was asked for, or the attempt is over. It ends with the attempt. */
    val cancelled: Watched<Boolean> = signalled.reading()

    /** Complete once the attempt has been given its end, by whoever is first: the job's code, or its worker's stop. A commit that waits for the record ends with it. */
    val settlement: Job get() = settling
    private val settling = Job()
    val settled: Boolean get() = settling.isCompleted

    private var ending: End? = null
    private var answer: CompletableDeferred<JobReply>? = null

    /** Its end, once it has one. */
    val end: End? get() = synchronized(this) { ending }

    /** Give it `end`: what the call that waits for the answer waits for, or null where it was ended before. */
    fun settle(end: End): Deferred<JobReply>? {
        val waits = CompletableDeferred<JobReply>()
        synchronized(this) {
            if (ending != null) return null
            ending = end
            answer = waits
        }
        settling.complete()
        signalled.end()
        return waits
    }

    /** End it where nobody waits for the answer, in its own trace: whether this did. */
    private fun settleUnasked(command: JobSettleCommand): Boolean = settle(End(command, inTheJobsTrace(trace))) != null

    /** End it as given back, with nothing more to say of it: whether this did. */
    fun release(): Boolean = settleUnasked(ReleasedJobSettleCommand(jobId = record.jobId, attempt = record.attempt))

    /** End it as failed, unless it was ended before: whether this did. */
    fun failFor(reason: String, failureClass: FailureClass?): Boolean =
        settleUnasked(FailedJobSettleCommand(jobId = record.jobId, attempt = record.attempt, error = jobError(reason), failureClass = failureClass))

    /** Its end was answered so. */
    fun answered(came: Came<JobReply>) {
        val waits = waiting() ?: return
        when (came) {
            is Came.Answer -> waits.complete(came.answer)
            is Came.Failure -> waits.completeExceptionally(came.failure)
        }
    }

    /** Nobody says its end any more: the call that waits for the answer fails as `bus.closed`. */
    fun letGo() {
        waiting()?.completeExceptionally(
            BusRequestError(BusRequestErrorCode.Closed, "The client closed before the end of job ${record.jobId.value} was answered: the next one its worker is given to says it"),
        )
    }

    private fun waiting(): CompletableDeferred<JobReply>? = synchronized(this) { answer.also { answer = null } }

    /** Tell the work, once, that it should stop. An attempt that was ended is told nothing. */
    fun signal(): Unit = signalled.set(true)

    /**
     * The job as the queue has it now. The work is told when a stop was asked
     * for, and when the job no longer runs in this attempt. A copy no later
     * than the last taken says nothing.
     */
    fun stands(job: QueuesJob) {
        synchronized(this) {
            if (job.metadata.revision <= revision) return
            revision = job.metadata.revision
        }
        if (job !is JobRunning || job.attempt != record.attempt || job.cancelRequested != null) signal()
    }

    fun isOf(held: JobHeld): Boolean = record.jobId == held.jobId && record.attempt == held.attempt
}

/** An attempt that a claim handed over, and its job for the worker's code: none where the job was not one that can be run (WORKER-CONTRACT R3). */
internal class HandedOver(val holding: Holding, val job: HeldJob?)

/**
 * The attempt a claim of `worker` was answered with, in the trace its answer
 * arrived in, or, when it arrived in none, one of its own, begun here (T1);
 * and the job, for its code. No job where the params are not its job type's:
 * the attempt is ended here, and never run (WORKER-CONTRACT R3). Parameters
 * that are wrong are wrong at every attempt.
 */
internal fun handedOver(worker: Worker, claimed: JobClaimReply, arrivedIn: TraceCarrier?): HandedOver {
    val running = claimed.job
    val metadata = running.metadata
    // What a `yield` job is to make its resource from stands beside the job, and is held with the rest of its parameters (R1).
    val params = claimed.context?.let { context ->
        running.params.copy(rest = JsonObject(running.params.rest + (CONTEXT to wireJson.encodeToJsonElement(GatheredContext.serializer(), context))))
    } ?: running.params
    val holding = Holding(
        HeldJobRecord(
            jobId = metadata.id,
            jobType = metadata.type,
            resourceId = params.resourceId,
            params = params,
            attempt = running.attempt,
            // Both appear on the job once an attempt has checkpointed. Absent, each is none.
            completedUnits = metadata.completedUnits.orEmpty(),
            unitCursors = metadata.unitCursors.orEmpty(),
            retryCount = metadata.retryCount,
            maxRetries = metadata.maxRetries,
        ),
        arrivedIn ?: freshTrace(),
        metadata.revision,
        running.cancelRequested != null,
    )
    val job = try {
        when (metadata.type) {
            JobType.Mark -> HeldMarkJob(worker, holding, paramsAs(MarkJobParams.serializer(), metadata.type, params))
            JobType.Yield -> HeldYieldJob(worker, holding, paramsAs(YieldJobParams.serializer(), metadata.type, params))
        }
    } catch (fault: NotItsJobTypes) {
        holding.failFor(fault.message, FailureClass.Deterministic)
        null
    }
    return HandedOver(holding, job)
}

/** The member of a claim's reply that says what a `yield` job makes its resource from, and of the params that job is held with. */
private const val CONTEXT = "context"
