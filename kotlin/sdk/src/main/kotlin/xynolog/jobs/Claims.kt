package xynolog.jobs

import kotlinx.coroutines.async
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import xynolog.Timings
import xynolog.errors.BusRequestError
import xynolog.errors.BusRequestErrorCode
import xynolog.telemetry.callersTrace
import xynolog.transport.Broadcast
import xynolog.transport.Events
import xynolog.types.ClaimOptions
import xynolog.types.ClaimRefusal
import xynolog.types.HeldJobStall
import xynolog.types.WorkerVitals
import java.util.concurrent.CompletableFuture

/** What the claims hand to whoever reads them: one job at a time, to one reader. */
internal class Handing {
    private var unread: HeldJob? = null
    private var ended = false
    private val changed = Channel<Unit>(Channel.CONFLATED)

    /** One reader at a time. */
    private val turn = Mutex()

    /** Hand `job` to the next reader. After the end there is none, and it is given back. */
    fun hand(job: HeldJob) {
        val over = synchronized(this) { ended.also { if (!it) unread = job } }
        if (over) job.giveBack() else changed.trySend(Unit)
    }

    /** The job nobody has read, if any, which is handed to nobody from here on. */
    fun takeBack(): HeldJob? = synchronized(this) { unread.also { unread = null } }

    /** Nothing more is handed out: the job nobody has read, if any. */
    fun end(): HeldJob? {
        synchronized(this) { ended = true }
        changed.trySend(Unit)
        return takeBack()
    }

    /** The next job, once there is one; null after the end. */
    suspend fun next(): HeldJob? {
        turn.withLock {
            while (true) {
                // One its worker gave back meanwhile is nobody's.
                takeBack()?.let { if (!it.settled) return it }
                if (synchronized(this) { ended }) return null
                changed.receive()
            }
        }
    }
}

/**
 * A worker's claims, from `job.claim`: each job the worker comes to hold, one
 * at a time (`next`), and each claim, or list of its client's workers, that was
 * refused (`refused`) (protocol/contract/WORKER-CONTRACT.md).
 *
 * The worker's client says to the queue who works here, and the worker claims
 * once that is answered, with its id alone. From then on it claims when the end
 * of the job it holds is answered, when a job it takes is announced while it
 * holds none, and when the list is answered again after the stream dropped. One
 * claim is in flight at a time, and what would have it claim meanwhile earns
 * exactly one more. A refusal does not end the claims: the worker waits for its
 * next idle moment, and what the refusal means is its host's to judge.
 *
 * Claiming begins when the claims are first read (`next`). It ends when `stop`
 * is called, when the worker is given to another client, when the client's
 * stream ends, or at its start on a stream that does not name what claiming
 * reads. A claim is made in no trace, and a job it hands over states the trace
 * its reply arrived in, or a fresh one of its own when it arrived in none.
 */
public class Claims internal constructor(private val roster: Roster, private val worker: Worker, options: ClaimOptions?) {
    private val waits = ClaimWaits(options)
    private val handing = Handing()
    private val refusals = Broadcast<ClaimRefusal>(keptForFirst = Timings.ERRORS_KEPT_FOR_FIRST_READER_COUNT)
    private val stalls = Broadcast<HeldJobStall>(keptForFirst = Timings.ERRORS_KEPT_FOR_FIRST_READER_COUNT)
    private val lock = Any()
    private var begun = false

    /** Null until the claiming has begun, and where it never can. */
    private var claiming: Claiming? = null

    /**
     * The next job the worker comes to hold, once the end of the one before it
     * is answered: none once the claims have ended. The first call begins
     * claiming. Two readers take turns: a job is handed to one of them. Throws
     * `BusRequestError` (`bus.unsubscribed`) for a transport whose stream does
     * not name what claiming reads, and the claims end.
     */
    public suspend fun next(): HeldJob? {
        begin()
        return handing.next()
    }

    /** `next`, for Java: cancelling the future leaves the job to the next reader. */
    public fun nextFuture(): CompletableFuture<HeldJob?> {
        val future = CompletableFuture<HeldJob?>()
        val reading = roster.links.scope.async(callersTrace()) {
            val job = next()
            if (!future.complete(job)) job?.let(handing::hand)
        }
        reading.invokeOnCompletion { failure -> if (failure != null) future.completeExceptionally(failure) }
        future.whenComplete { _, _ -> reading.cancel() }
        return future
    }

    /**
     * Each claim, or list of the client's workers, refused from now on; the
     * first reader is also given the latest `errorsKeptForFirstReaderCount` of
     * those refused before it read, in the order refused.
     */
    public fun refused(): Events<ClaimRefusal> = refusals.listen()

    /**
     * Each stall found from now on: a held job that has shown no activity for
     * the stall threshold, said once. The first reader is also given the
     * latest `errorsKeptForFirstReaderCount` of those found before it read, in
     * the order found.
     */
    public fun stalled(): Events<HeldJobStall> = stalls.listen()

    /** What this worker can say of itself now. */
    public fun vitals(): WorkerVitals = worker.vitals()

    /**
     * Take no more jobs, and let go of the one in hand. The client says so, and
     * gives back what the answer shows the worker to hold. An end that is being
     * said is waited for instead. This returns once each has been answered, or
     * has waited as long as a claim does. A commit of that job which still
     * waits for the record is not waited for: it fails as `bus.closed`.
     */
    public suspend fun stop() {
        val claiming = synchronized(lock) {
            // Claiming that never began never will.
            begun = true
            claiming
        }
        if (claiming == null) end() else claiming.stop()
    }

    /** `stop`, for Java. */
    public fun stopFuture(): CompletableFuture<Unit> = roster.links.future { stop() }

    private fun begin() {
        val unnamed = JOB_CLAIM_CHANNELS.filterNot(roster.links.transport::isSubscribed)
        val begins = synchronized(lock) {
            if (begun) return
            begun = true
            if (unnamed.isEmpty()) Claiming(worker, roster, waits, handing, refusals, stalls).also { claiming = it } else null
        }
        if (begins != null) return begins.begin()
        end()
        throw BusRequestError(
            BusRequestErrorCode.Unsubscribed,
            "This transport's stream does not name ${unnamed.joinToString(", ")}: a worker on it would never be answered, woken or told of a stop. " +
                "Name JOB_CLAIM_CHANNELS among its channels.",
        )
    }

    /** Nothing is handed out or told: the claiming never began. */
    private fun end() {
        handing.end()
        refusals.close()
        stalls.close()
    }
}
