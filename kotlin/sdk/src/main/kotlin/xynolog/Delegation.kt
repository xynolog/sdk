@file:OptIn(kotlinx.coroutines.ExperimentalForInheritanceCoroutinesApi::class)

package xynolog

import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.FlowCollector
import kotlinx.coroutines.jdk9.asPublisher
import xynolog.types.Job
import xynolog.types.JobComplete
import java.util.concurrent.CompletableFuture
import java.util.concurrent.Flow.Publisher

/**
 * A job somebody else does (`mark.delegate`, `yield.delegate`), consumed one
 * way, once: awaited, it gives the job once it is complete; collected, it gives
 * the job as it stood after each change, the complete job last, and ends. A job
 * that does not complete is a failure, thrown where the complete job would have
 * been given: a `JobError`, a `BusRequestError` or a `TransportError`, whose
 * `reason` is a `DelegationFailureCode`. Collected, a job that failed or was
 * cancelled is given first. Nothing is sent until it is first awaited or
 * collected, and its caller abandons it by cancelling what awaits or collects
 * it: the job goes on, and is followed no more.
 */
public class Delegation internal constructor(private val following: Running<Job>) : Flow<Job> {
    /** The job, once it is complete. */
    public suspend fun await(): JobComplete = completed(following.await())

    /** `await`, for Java: cancelling the future abandons the following. */
    public fun awaitFuture(): CompletableFuture<JobComplete> = following.awaitFuture(::completed)

    private fun completed(last: Job): JobComplete = checkNotNull(last as? JobComplete) { "a delegated job ended on a job that is not complete" }

    override suspend fun collect(collector: FlowCollector<Job>): Unit = following.collect(collector)

    /** The job as it stood after each change, the complete job last, for Java. */
    public fun asPublisher(): Publisher<Job> = following.asPublisher()
}
