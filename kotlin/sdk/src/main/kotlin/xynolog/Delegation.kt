@file:OptIn(kotlinx.coroutines.ExperimentalForInheritanceCoroutinesApi::class)

package xynolog

import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.FlowCollector
import kotlinx.coroutines.jdk9.asPublisher
import xynolog.types.JobCompleteCommand
import xynolog.types.JobEvent
import xynolog.types.JobEventKind
import java.util.concurrent.CompletableFuture
import java.util.concurrent.Flow.Publisher

/** Which event it is, as every SDK spells it. */
public val JobEvent<*>.kind: JobEventKind
    get() = when (this) {
        is JobEvent.Created -> JobEventKind.Created
        is JobEvent.Progress -> JobEventKind.Progress
        is JobEvent.Failed -> JobEventKind.Failed
        is JobEvent.Refused -> JobEventKind.Refused
        is JobEvent.Complete -> JobEventKind.Complete
    }

/**
 * A job another party does (`mark.delegate`, `yield.delegate`), consumed one
 * way, once: awaited, it gives the job's completion; collected, it gives every
 * event of the job, the completion's the last of them, and ends. A job that
 * does not complete is a failure, thrown where the completion would have been
 * given: a `JobError`, a `BusRequestError` or a `TransportError`, whose
 * `reason` is a `DelegationFailureCode`. Nothing is sent until it is first
 * awaited or collected, and its caller abandons it by cancelling what awaits
 * or collects it: the job goes on, and is followed no more.
 */
public class Delegation<C : JobCompleteCommand> internal constructor(private val following: Running<JobEvent<C>>) : Flow<JobEvent<C>> {
    /** The job's completion. */
    public suspend fun await(): C = completionOf(following.await())

    /** `await`, for Java: cancelling the future abandons the following. */
    public fun awaitFuture(): CompletableFuture<C> = following.awaitFuture(::completionOf)

    private fun completionOf(last: JobEvent<C>): C = when (last) {
        is JobEvent.Complete -> last.data
        else -> throw IllegalStateException("a delegated job ended on a ${last.kind.value} event, not on its completion")
    }

    override suspend fun collect(collector: FlowCollector<JobEvent<C>>): Unit = following.collect(collector)

    /** Every event of the job, the completion's last, for Java. */
    public fun asPublisher(): Publisher<JobEvent<C>> = following.asPublisher()
}
