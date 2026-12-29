package xynolog.jobs

import kotlinx.coroutines.Job
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import xynolog.bus.Bus
import xynolog.bus.Operations
import xynolog.bus.longestOf
import xynolog.errors.BusRequestError
import xynolog.errors.BusRequestErrorCode
import xynolog.errors.XynologError
import xynolog.namespaces.isAskedAgain
import xynolog.types.ClaimRefusal
import xynolog.types.CompletedJobSettleCommand
import xynolog.types.FailedJobSettleCommand
import xynolog.types.JobError
import xynolog.types.JobReply
import xynolog.types.JobSettleCommand
import xynolog.types.ReleasedJobSettleCommand
import kotlin.coroutines.CoroutineContext

/** What a request came to. */
internal sealed interface Came<out T> {
    class Answer<T>(val answer: T) : Came<T>

    class Failure(val failure: XynologError) : Came<Nothing>
}

/** What `request` comes to: its answer, or the failure it throws. */
internal suspend fun <T> cameOf(request: suspend () -> T): Came<T> = try {
    Came.Answer(request())
} catch (failure: XynologError) {
    Came.Failure(failure)
}

/** Whether a request failed with `code`. */
internal fun XynologError.isCode(code: BusRequestErrorCode): Boolean = this is BusRequestError && reason == code

/** What a worker's code is told of a request that failed. A failure that no peer stated, of a reply that cannot be read among them, has no code. */
internal fun refusalOf(failure: XynologError): ClaimRefusal = ClaimRefusal((failure as? BusRequestError)?.reason, failure.message)

/** `text` as a job's error, cut to the longest its schema allows, in code points. */
internal fun jobError(text: String): JobError {
    val longest = longestOf(JobError.serializer().descriptor)
    return JobError(if (text.codePointCount(0, text.length) <= longest) text else text.substring(0, text.offsetByCodePoints(0, longest)))
}

/**
 * How an attempt ended, in the trace it is said in, a coroutine's context: said
 * until it is answered (WORKER-CONTRACT L5, L6).
 */
internal class End(command: JobSettleCommand, private val trace: CoroutineContext) {
    /** Whether the attempt was ended as done. */
    val completes: Boolean = command is CompletedJobSettleCommand

    /** What is said now. It is kept, so that it can be said on from there. */
    @Volatile
    private var command = command

    /** Why what was said first is not said any more: the queue refused it. */
    @Volatile
    private var refusal: XynologError? = null

    /**
     * Say it over `wire` until it is answered, each saying waiting `answerMs`
     * and each after one that failed coming `againMs` later: what the queue
     * answered, or why it refused what was said first. Null when it was not
     * answered and is said here no more: the client closed, or the worker was
     * told to stop, `stopping` being complete then, which has it said once
     * more, at once.
     *
     * An attempt of a job the queue does not have is over, and so is one whose
     * end was refused twice.
     */
    suspend fun say(wire: Bus, answerMs: Long, againMs: Long, stopping: Job): Came<JobReply>? {
        while (true) {
            val came = withContext(trace) { cameOf { wire.request(Operations.JOB_SETTLE, command, answerMs).response } }
            val refused = refusal?.let { Came.Failure(it) }
            val failure = when (came) {
                is Came.Answer -> return refused ?: came
                is Came.Failure -> came.failure
            }
            when {
                failure.isCode(BusRequestErrorCode.Closed) -> return null
                isAskedAgain(failure) -> {
                    if (stopping.isCompleted) return null
                    withTimeoutOrNull(againMs) { stopping.join() }
                }
                refused != null -> return refused
                failure.isCode(BusRequestErrorCode.NotFound) -> return came
                else -> {
                    refusal = failure
                    command = withAnErrorAlone(command, failure)
                }
            }
        }
    }
}

/**
 * The attempt of `refused` said once more, as a failure with an error alone:
 * its own where it had one, and otherwise the refusal's words.
 */
private fun withAnErrorAlone(refused: JobSettleCommand, refusal: XynologError): JobSettleCommand {
    val inWords = jobError(refusal.message)
    return when (refused) {
        is CompletedJobSettleCommand -> FailedJobSettleCommand(jobId = refused.jobId, attempt = refused.attempt, error = inWords)
        is FailedJobSettleCommand -> FailedJobSettleCommand(jobId = refused.jobId, attempt = refused.attempt, error = if (refused.error.value.isEmpty()) inWords else refused.error)
        is ReleasedJobSettleCommand -> FailedJobSettleCommand(jobId = refused.jobId, attempt = refused.attempt, error = inWords)
    }
}
