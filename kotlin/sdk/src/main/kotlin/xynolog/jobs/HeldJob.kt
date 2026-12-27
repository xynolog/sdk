@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.jobs

import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Deferred
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.delay
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.future.asCompletableFuture
import kotlinx.coroutines.job
import kotlinx.coroutines.withContext
import xynolog.bus.Operations
import xynolog.channels.Channel
import xynolog.channels.Channels
import xynolog.errors.BusRequestError
import xynolog.errors.BusRequestErrorCode
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.identifiers.ResourceId
import xynolog.namespaces.isAskedAgain
import xynolog.telemetry.futureOf
import xynolog.telemetry.inTheJobsTrace
import xynolog.transport.Watched
import xynolog.types.AnchoredTextJobDone
import xynolog.types.Annotation
import xynolog.types.CompletedJobSettleCommand
import xynolog.types.FailedJobSettleCommand
import xynolog.types.Instrument
import xynolog.types.JobCheckpoint
import xynolog.types.JobCheckpointCommand
import xynolog.types.JobDeclined
import xynolog.types.JobFailure
import xynolog.types.JobProgress
import xynolog.types.JobReached
import xynolog.types.JobReply
import xynolog.types.JobReportProgressCommand
import xynolog.types.JobResult
import xynolog.types.JobSettleCommand
import xynolog.types.MarkCommitCommand
import xynolog.types.MarkJobDone
import xynolog.types.MarkJobParams
import xynolog.types.MarkJobResult
import xynolog.types.ReleasedJobSettleCommand
import xynolog.types.TraceCarrier
import xynolog.types.YieldJobDone
import xynolog.types.YieldJobParams
import xynolog.types.YieldJobResult
import java.util.concurrent.CompletableFuture

/** The error of an attempt whose job its code let go of before it was ended. */
private const val LET_GO_UNSETTLED = "The worker let go of the job without settling it"

/**
 * A job a worker holds, from its claim until its attempt is over: a `mark` job
 * (`HeldMarkJob`) or a `yield` one (`HeldYieldJob`), whose completion is its
 * verb's. It says how far it is (`progress`), what a later attempt resumes
 * from (`checkpoint`), and it commits for itself, each naming the job and the
 * attempt.
 *
 * `complete`, `fail` and `release` each end the attempt, once, and give what
 * the queue answered: whether it was accepted, and the job as it is then. The
 * worker's claims say the end until it is answered, so a caller that waits no
 * longer takes nothing back, and the worker holds the job until then. Closing
 * the job ends its attempt as failed where nothing has ended it, and does
 * nothing once it is ended: so `use` lets go of a job that nobody ended.
 *
 * `commit`, `complete`, `fail` and `release` each send the `instrument` they
 * are given, what the worker did it with, as it is given (WORKER-CONTRACT L9).
 * The job keeps none from one call for the next, and an end that is not the
 * worker's code's to say carries none.
 *
 * Its values are the claimed record's (WORKER-CONTRACT R1, R2). Everything it
 * sends goes in its trace, whatever span the sender is in: in the span current
 * when it is of that trace, and otherwise continuing `trace` (T1). A call on a
 * job whose attempt was ended throws `IllegalStateException`, and one on a job
 * whose worker no client has, `BusRequestError` (`bus.closed`).
 */
public sealed class HeldJob(private val worker: Worker, private val holding: Holding) :
    HeldJobRecordMembers(holding.record),
    AutoCloseable {
    /** The trace the job is run in: the one its reply arrived in, or a fresh one when it arrived in none. */
    public val trace: TraceCarrier get() = holding.trace

    /**
     * Whether the work should stop: somebody asked for a stop, or the attempt
     * is over at the queue. The work stops where it can, and the worker says
     * `release`. It ends once the attempt is ended here.
     */
    public val cancelled: Watched<Boolean> get() = holding.cancelled

    /** Whether the attempt has been ended here: completed, failed or released. */
    public val settled: Boolean get() = holding.settled

    private fun alreadySettled(saying: String) = IllegalStateException("Job ${jobId.value} is already settled: it cannot say $saying")

    /** The claims its messages go by: those its worker is given to now. */
    private fun claims(saying: String): Claiming {
        if (settled) throw alreadySettled(saying)
        return worker.claims() ?: throw BusRequestError(BusRequestErrorCode.Closed, "Job ${jobId.value} is held by a worker that no client has: it cannot say $saying")
    }

    /** `work`, for Java, as a task of the client whose claims say it; failed where none can. */
    private fun <T> future(saying: String, work: suspend () -> T): CompletableFuture<T> =
        runCatching { claims(saying) }.fold({ it.links.future(work) }, { CompletableFuture.failedFuture(it) })

    private suspend fun <P> emit(channel: Channel<P>, payload: P) {
        val at = claims(channel.name)
        worker.active(at.links.clock)
        withContext(inTheJobsTrace(trace)) { at.links.wire.emit(channel, payload) }
    }

    /** `job:report-progress`. Counts as activity. */
    public suspend fun progress(progress: JobProgress): Unit =
        emit(Channels.JOB_REPORT_PROGRESS, JobReportProgressCommand(jobId = jobId, attempt = attempt, progress = progress))

    /** `progress`, for Java. */
    public fun progressFuture(progress: JobProgress): CompletableFuture<Unit> = future(Channels.JOB_REPORT_PROGRESS.name) { progress(progress) }

    /** `job:checkpoint`: what a later attempt resumes from. The units finished, and the furthest each unit begun got, a finished unit's cursor where it ended. Counts as activity. */
    public suspend fun checkpoint(checkpoint: JobCheckpoint): Unit = emit(
        Channels.JOB_CHECKPOINT,
        JobCheckpointCommand(jobId = jobId, attempt = attempt, completedUnits = checkpoint.completedUnits, unitCursors = checkpoint.unitCursors),
    )

    /** `checkpoint`, for Java. */
    public fun checkpointFuture(checkpoint: JobCheckpoint): CompletableFuture<Unit> = future(Channels.JOB_CHECKPOINT.name) { checkpoint(checkpoint) }

    /**
     * `mark:commit` for this job: a batch of annotations on `resourceId`,
     * returning once the record has answered that it holds the batch
     * (WORKER-CONTRACT A4). A batch of no annotations is no commit, and
     * nothing is sent. Counts as activity.
     *
     * While the record has not answered, the batch is sent again, as it was at
     * the call, for up to twice the claims' `markCommitTimeoutMs`, and after an
     * answer that cannot be read it is sent again once (A5). It may be on the
     * record already, and is then recorded once all the same: an annotation is
     * recorded once, by its `id`. The record's refusal fails the commit at
     * once, with its reason. Any other failure is the last sending's own, a
     * `BusRequestError` or a `TransportError`, and the record may hold the
     * batch in spite of it.
     *
     * A commit still waiting when the attempt is ended, or its worker stops,
     * ends then, as `bus.closed`; a stop asked of the job ends none. To
     * abandon one, cancel the coroutine that awaits it, or from Java the
     * future: nothing more is sent.
     */
    public suspend fun commit(resourceId: ResourceId, annotations: List<Annotation>, instrument: List<Instrument>? = null): Unit =
        committed(batchOf(resourceId, annotations, instrument))

    /** `commit`, for Java. */
    @JvmExposeBoxed
    public fun commitFuture(resourceId: ResourceId, annotations: List<Annotation>, instrument: List<Instrument>? = null): CompletableFuture<Unit> {
        // Taken before the future begins, which may be after its caller has changed its lists.
        val batch = batchOf(resourceId, annotations, instrument)
        return future(Operations.MARK_COMMIT.request.name) { committed(batch) }
    }

    /** The batch as it is now, whatever its caller does with its lists from here on. */
    private fun batchOf(resourceId: ResourceId, annotations: List<Annotation>, instrument: List<Instrument>?): MarkCommitCommand =
        MarkCommitCommand(jobId = jobId, attempt = attempt, resourceId = resourceId, annotations = annotations.toList(), instrument = instrument?.toList())

    private suspend fun committed(batch: MarkCommitCommand) {
        val at = claims(Operations.MARK_COMMIT.request.name)
        if (batch.annotations.isEmpty()) return
        worker.active(at.links.clock)
        whileHeldAt(at) { withContext(inTheJobsTrace(trace)) { establish(at, batch) } }
    }

    /**
     * Do a commit's `work` until the attempt is ended, or its worker stops: the
     * work is then given up at once, whoever ends it does not wait for it, and
     * the commit fails as `bus.closed`.
     */
    private suspend fun whileHeldAt(at: Claiming, work: suspend () -> Unit) {
        try {
            coroutineScope {
                val waiting = coroutineContext.job
                val watching = listOf(holding.settlement, at.stopped).map { over -> over.invokeOnCompletion { waiting.cancel() } }
                try {
                    work()
                } finally {
                    watching.forEach { it.dispose() }
                }
            }
        } catch (ended: CancellationException) {
            // A caller that has abandoned its commit is told that and nothing else, whatever became of the job.
            currentCoroutineContext().ensureActive()
            val over = when {
                settled -> "The attempt was ended"
                at.stopped.isCompleted -> "The worker stopped"
                else -> throw ended
            }
            throw BusRequestError(BusRequestErrorCode.Closed, "$over while ${Operations.MARK_COMMIT.request.name} of job ${jobId.value} waited for the record")
        }
    }

    /**
     * Send `batch` until the record answers for it, or until twice
     * `markCommitTimeoutMs` from here is spent (WORKER-CONTRACT A5). A commit
     * that is over fails as its last sending did.
     */
    private suspend fun establish(at: Claiming, batch: MarkCommitCommand) {
        val eachMs = at.waits.markCommitTimeoutMs
        val began = at.links.clock.markNow()
        fun left(): Long = 2 * eachMs - began.elapsedNow().inWholeMilliseconds
        var timedOut = false
        var unread = false
        while (true) {
            val withinMs = minOf(eachMs, left())
            val failed = when (val came = cameOf { at.links.wire.request(Operations.MARK_COMMIT, batch, withinMs) }) {
                is Came.Answer -> return
                is Came.Failure -> came.failure
            }
            val againMs = when {
                failed.isCode(BusRequestErrorCode.Timeout) -> {
                    if (timedOut || withinMs < eachMs) throw failed
                    timedOut = true
                    0L
                }
                isAskedAgain(failed) -> at.waits.markCommitAgainMs
                failed is TransportError && failed.reason == TransportErrorCode.Error && !unread -> {
                    unread = true
                    at.waits.markCommitAgainMs
                }
                else -> throw failed
            }
            if (againMs >= left()) throw failed
            delay(againMs)
            // A wait can run past its end, and then past the commit's.
            if (left() <= 0) throw failed
        }
    }

    /**
     * End the attempt as `command` says, from the moment this is called: what
     * the queue answers it with. It is said in the span it was called in where
     * that is of the job's trace.
     */
    private fun settle(command: JobSettleCommand): Deferred<JobReply> {
        // Its worker may have stopped, and given it back, while the work went on.
        val answer = holding.settle(End(command, inTheJobsTrace(trace)))
            ?: return CompletableDeferred<JobReply>().apply { completeExceptionally(alreadySettled(Operations.JOB_SETTLE.request.name)) }
        worker.toldOfAnEnd(holding)
        return answer
    }

    private fun failed(error: String, failure: JobFailure?, instrument: List<Instrument>?): JobSettleCommand = FailedJobSettleCommand(
        jobId = jobId,
        attempt = attempt,
        error = jobError(error),
        failureClass = failure?.failureClass,
        completedUnits = failure?.completedUnits,
        unitCursors = failure?.unitCursors,
        instrument = instrument,
    )

    /**
     * End the attempt: it could not be done, for `error`, which is cut to the
     * longest its schema allows. `failure` is what the worker knows beside it:
     * the failure's class, and what the attempt had reached. The queue decides
     * whether the job is tried again, and the answer shows it.
     */
    public suspend fun fail(error: String, failure: JobFailure? = null, instrument: List<Instrument>? = null): JobReply = settle(failed(error, failure, instrument)).await()

    /** `fail`, for Java. */
    public fun failFuture(error: String, failure: JobFailure?, instrument: List<Instrument>? = null): CompletableFuture<JobReply> =
        settle(failed(error, failure, instrument)).asCompletableFuture()

    private fun released(reached: JobReached?, instrument: List<Instrument>?): JobSettleCommand = ReleasedJobSettleCommand(
        jobId = jobId,
        attempt = attempt,
        completedUnits = reached?.completedUnits,
        unitCursors = reached?.unitCursors,
        instrument = instrument,
    )

    /**
     * End the attempt: let go of the job, once the work has stopped, with what
     * it reached: the units it finished, and the furthest each unit begun got,
     * a finished unit's cursor where it ended. The job is cancelled when a stop
     * was asked for, and otherwise waits for somebody again, with no retry
     * spent.
     */
    public suspend fun release(reached: JobReached? = null, instrument: List<Instrument>? = null): JobReply = settle(released(reached, instrument)).await()

    /** `release`, for Java. */
    public fun releaseFuture(reached: JobReached?, instrument: List<Instrument>? = null): CompletableFuture<JobReply> = settle(released(reached, instrument)).asCompletableFuture()

    /** End the attempt: the job is done, with what its verb's jobs report. */
    internal fun completed(result: JobResult, instrument: List<Instrument>?): Deferred<JobReply> =
        settle(CompletedJobSettleCommand(jobId = jobId, attempt = attempt, result = result, instrument = instrument))

    /** Give back a job its code was never handed. */
    internal fun giveBack() {
        if (holding.release()) worker.toldOfAnEnd(holding)
    }

    /**
     * Let go of the job. An attempt nothing has ended is ended as failed, of no
     * class: code that lets go of its job has not done it, and the job's budget
     * says whether it is tried again. The worker's claims say it, since closing
     * cannot wait.
     */
    override fun close() {
        if (holding.failFor(LET_GO_UNSETTLED, null)) worker.toldOfAnEnd(holding)
    }
}

/** A `mark` job this worker holds, from its claim until its attempt is over. */
public class HeldMarkJob internal constructor(
    worker: Worker,
    holding: Holding,
    /** The job's params as the worker read them, a `mark` job's: what to mark, and how. */
    public val description: MarkJobParams,
) : HeldJob(worker, holding) {
    private fun done(result: MarkJobResult, instrument: List<Instrument>?): Deferred<JobReply> = completed(
        when (result) {
            is MarkJobDone -> result
            is JobDeclined -> result
        },
        instrument,
    )

    /** End the attempt: the job is done, with what a `mark` job reports. */
    public suspend fun complete(result: MarkJobResult, instrument: List<Instrument>? = null): JobReply = done(result, instrument).await()

    /** `complete`, for Java. */
    public fun completeFuture(result: MarkJobResult, instrument: List<Instrument>? = null): CompletableFuture<JobReply> = done(result, instrument).asCompletableFuture()
}

/** A `yield` job this worker holds, from its claim until its attempt is over. */
public class HeldYieldJob internal constructor(
    worker: Worker,
    holding: Holding,
    /** The job's params as the worker read them, a `yield` job's: a `GenerationJobParams`, what to generate and from what context, or an `AnchoredTextJobParams`, which file's text to read. */
    public val description: YieldJobParams,
) : HeldJob(worker, holding) {
    private fun done(result: YieldJobResult, instrument: List<Instrument>?): Deferred<JobReply> = completed(
        when (result) {
            is YieldJobDone -> result
            is AnchoredTextJobDone -> result
            is JobDeclined -> result
        },
        instrument,
    )

    /** End the attempt: the job is done, with what a `yield` job reports: how its resource was written, what became of the anchored text it was to add, or a decline. */
    public suspend fun complete(result: YieldJobResult, instrument: List<Instrument>? = null): JobReply = done(result, instrument).await()

    /** `complete`, for Java. */
    public fun completeFuture(result: YieldJobResult, instrument: List<Instrument>? = null): CompletableFuture<JobReply> = done(result, instrument).asCompletableFuture()
}
