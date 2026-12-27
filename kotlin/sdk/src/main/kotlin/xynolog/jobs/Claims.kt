package xynolog.jobs

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.serializer
import xynolog.Timings
import xynolog.bus.Bus
import xynolog.bus.Operations
import xynolog.bus.decoded
import xynolog.bus.heard
import xynolog.bus.resultOf
import xynolog.channels.Channels
import xynolog.errors.BusRequestError
import xynolog.errors.BusRequestErrorCode
import xynolog.errors.TransportError
import xynolog.errors.XynologError
import xynolog.stamped
import xynolog.telemetry.freshTrace
import xynolog.telemetry.futureOf
import xynolog.transport.Broadcast
import xynolog.transport.Carried
import xynolog.transport.Events
import xynolog.transport.Frame
import xynolog.transport.Heard
import xynolog.transport.Refused
import xynolog.transport.Transport
import xynolog.transport.Variable
import xynolog.types.ClaimOptions
import xynolog.types.ClaimRefusal
import xynolog.types.ConnectionState
import xynolog.types.Engine
import xynolog.types.HeldJobStall
import xynolog.types.JobClaimCommand
import xynolog.types.JobFilter
import xynolog.types.WorkerActiveJob
import xynolog.types.WorkerEngineHealth
import xynolog.types.WorkerVitals
import xynolog.types.wireJson
import java.time.Instant
import java.util.concurrent.CompletableFuture
import kotlin.time.TimeMark
import kotlin.time.TimeSource

/** What one claim came to: a job held, one failed at once, a refusal, or nothing pending. */
private sealed interface Answer {
    class Held(val job: HeldJob) : Answer

    data object Failed : Answer

    class Refused(val refusal: ClaimRefusal) : Answer

    data object NonePending : Answer
}

/** What a held job asks of the claiming that handed it out. */
internal class Holder(
    val wire: Bus,
    /** The client's clock, which a commit's time is measured on. */
    val clock: TimeSource,
    /** The client's work, where a held job's Java calls and the failure of one let go of run: neither ends with the claiming. */
    val scope: CoroutineScope,
    /** How long each sending of a commit waits to be answered: a commit has twice this in all. */
    val markCommitTimeoutMs: Long,
    /** How long a commit waits before it sends its batch again, after any failure but a timeout. */
    val markCommitAgainMs: Long,
    /** The work showed it is alive. */
    val active: () -> Unit,
    /** The job is settled, and no longer held: whether it was completed. */
    val released: (HeldJob, Boolean) -> Unit,
)

/**
 * A worker's claims, from `job.claim`: each job the worker comes to hold, one
 * at a time (`next`), and each claim it was refused (`refused`)
 * (protocol/contract/WORKER-CONTRACT.md).
 *
 * The worker claims at every moment it becomes idle, and never otherwise:
 * once the stream is open after its claims are first read, when it settles
 * the job it holds, when a `job:queued` its filters take arrives while it
 * holds nothing, and when the stream opens again. One claim is in flight at a
 * time, and a wake-up during it earns exactly one more. A refusal does not
 * end the claims: the worker waits for its next idle moment, and what the
 * refusal means is its host's to judge. Claiming ends when `stop` is called,
 * which fails a job still held first, when the stream ends, or at its start
 * on a stream that does not name what claiming reads. A claim is made
 * in no trace, and a job it hands over states the trace its reply arrived in,
 * or a fresh one of its own when it arrived in none.
 */
public class Claims internal constructor(
    private val transport: Transport,
    wire: Bus,
    options: ClaimOptions,
    parent: CoroutineScope,
    private val clock: TimeSource,
) {
    private val accepts: List<JobFilter> = options.accepts
    private val jobClaimTimeoutMs: Long = options.jobClaimTimeoutMs ?: Timings.JOB_CLAIM_TIMEOUT_MS
    private val heldJobStallMs: Long = options.heldJobStallMs ?: Timings.HELD_JOB_STALL_MS
    private val heldJobStallCheckMs: Long = options.heldJobStallCheckMs ?: Timings.HELD_JOB_STALL_CHECK_MS
    private val scope = CoroutineScope(parent.coroutineContext + SupervisorJob(parent.coroutineContext[Job]))

    /** Each filter as the wire carries it: what an announcement is compared with. */
    private val filters: List<JsonObject> = accepts.map { wireJson.encodeToJsonElement(serializer<JobFilter>(), it).jsonObject }
    private val client = parent
    private val holder = Holder(
        wire,
        clock,
        parent,
        options.markCommitTimeoutMs ?: Timings.MARK_COMMIT_TIMEOUT_MS,
        options.markCommitAgainMs ?: Timings.MARK_COMMIT_AGAIN_MS,
        ::active,
        ::releasedJob,
    )
    private val handed = Channel<HeldJob>(Channel.UNLIMITED)
    private val refusals = Broadcast<ClaimRefusal>(keptForFirst = Timings.ERRORS_KEPT_FOR_FIRST_READER_COUNT)
    private val stalls = Broadcast<HeldJobStall>(keptForFirst = Timings.ERRORS_KEPT_FOR_FIRST_READER_COUNT)
    private val listening = mutableListOf<Events<Carried>>()

    /** What watches for idle moments, cancellations and stalls: stopped when the claiming ends. */
    private val watching = mutableListOf<Job>()
    private val lock = Any()

    private var begun = false
    private var stopped = false
    private var held: HeldJob? = null
    private var cancelling: Variable<Boolean>? = null
    private var stallReported = false
    private var claimInFlight: Job? = null

    // One claim in flight at a time, and a wake-up that arrived during it, honoured with exactly one more claim.
    private var claiming = false
    private var wakePending = false

    private var lastQueuedEventAt: Instant? = null
    private var lastClaimAt: Instant? = null
    private var lastFinishedAt: Instant? = null
    private var lastActivityAt: Instant? = null

    /** When the work was last active, by the client's clock, which a silence is measured on. */
    private var activeMark: TimeMark? = null
    private var heldSince: Instant? = null
    private var jobsCompleted = 0L

    /**
     * The next job the worker comes to hold, once the one before it is
     * settled: none once the claims have ended. The first call begins
     * claiming. Throws `BusRequestError` (`bus.unsubscribed`) for a transport
     * whose stream does not name what claiming reads, and the claims end.
     */
    public suspend fun next(): HeldJob? {
        begin()
        while (true) {
            val job = handed.receiveCatching().getOrNull() ?: return null
            // Claimed, and failed by the worker's stop before anybody read it.
            if (!job.settled) return job
        }
    }

    /** `next`, for Java. */
    public fun nextFuture(): CompletableFuture<HeldJob?> = client.futureOf { next() }

    /** Each claim refused from now on; the first reader is also given the latest `errorsKeptForFirstReaderCount` of those refused before it read, in the order refused. */
    public fun refused(): Events<ClaimRefusal> = refusals.listen()

    /**
     * Each stall found from now on: a held job that has shown no activity for
     * the stall threshold, said once. The first reader is also given the
     * latest `errorsKeptForFirstReaderCount` of those found before it read, in
     * the order found.
     */
    public fun stalled(): Events<HeldJobStall> = stalls.listen()

    /** What this worker can say of itself now. */
    public fun vitals(): WorkerVitals = synchronized(lock) {
        val holding = held
        val since = heldSince
        WorkerVitals(
            lastQueuedEventAt = lastQueuedEventAt?.let(::stamped),
            lastClaimAt = lastClaimAt?.let(::stamped),
            lastFinishedAt = lastFinishedAt?.let(::stamped),
            lastActivityAt = lastActivityAt?.let(::stamped),
            activeJob = if (holding == null || since == null) null else WorkerActiveJob(jobId = holding.jobId, type = holding.jobType, since = stamped(since)),
            jobsCompleted = jobsCompleted,
        )
    }

    /**
     * This worker's health as `engine`'s, which its host reports among its
     * knowledge base's engines: its vitals, and the jobs these claims take. A
     * worker that reads files for their text has no engine, and gives null.
     * Made by the wire, so every member of the vitals is the health's with no
     * list of them here.
     */
    public fun health(engine: Engine?): WorkerEngineHealth {
        val now = wireJson.encodeToJsonElement(WorkerVitals.serializer(), vitals()).jsonObject
        val run = engine?.let { mapOf("engine" to wireJson.encodeToJsonElement(Engine.serializer(), it)) }.orEmpty()
        return wireJson.decodeFromJsonElement(WorkerEngineHealth.serializer(), JsonObject(now + run + ("jobs" to JsonArray(filters))))
    }

    /**
     * Stop claiming. A job still held is failed first, and this returns once
     * that has been said, or could not be. A commit of that job which still
     * waits for the record is not waited for: it fails as `bus.closed`. A
     * claim in flight is waited for, up to its timeout: a job it is answered
     * with is failed too.
     */
    public suspend fun stop() {
        val (holding, inFlight) = synchronized(lock) { held to claimInFlight }
        end()
        holding?.failFor(STOPPED_WHILE_HELD)
        inFlight?.join()
        synchronized(lock) { listening.toList().also { listening.clear() } }.forEach { it.close() }
        scope.cancel()
    }

    /** `stop`, for Java. */
    public fun stopFuture(): CompletableFuture<Unit> = client.futureOf { stop() }

    private fun begin() {
        synchronized(lock) {
            if (begun) return
            begun = true
        }
        val unnamed = JOB_CLAIM_CHANNELS.filterNot(transport::isSubscribed)
        if (unnamed.isNotEmpty()) {
            end()
            throw BusRequestError(
                BusRequestErrorCode.Unsubscribed,
                "This transport's stream does not name ${unnamed.joinToString(", ")}: a worker on it would never be answered, woken or told of a cancellation. " +
                    "Name JOB_CLAIM_CHANNELS among its channels.",
            )
        }
        // Both broadcasts are read as they come, not as this SDK types them: the comparison of an announcement with a
        // filter knows no field by name, so a job this SDK cannot type still wakes a worker whose claim it matches.
        val announced = transport.frames(Channels.JOB_QUEUED.name)
        val cancellations = transport.frames(Channels.JOB_CANCEL_REQUESTED.name)
        val watchers = listOf(
            scope.launch {
                announced.collect { carried ->
                    synchronized(lock) { lastQueuedEventAt = Instant.now() }
                    val wakes = when (carried) {
                        is Frame -> filters.any { jobMatchesFilter(it, carried.payload) }
                        // No filter can be compared with what cannot be read: a refused announcement counts as one that matches.
                        is Refused -> true
                    }
                    if (wakes) pull()
                }
                // The stream has ended: nothing more can be claimed.
                end()
            },
            scope.launch {
                cancellations.collect { carried ->
                    val cancellation = when (val read = heard(Channels.JOB_CANCEL_REQUESTED, carried)) {
                        is Heard.Delivered -> read.frame.payload
                        // A refused frame names no job to cancel.
                        is Refused -> return@collect
                    }
                    // A cancellation is the held job's only when it names it, and one that arrives after the settle signals nothing.
                    val (holding, signal) = synchronized(lock) { held to cancelling }
                    if (holding != null && signal != null && !holding.settled && cancellation.jobId == holding.jobId) signal.set(true)
                }
            },
            scope.launch { watchTheStream() },
            scope.launch { lookForStalls() },
        )
        synchronized(lock) {
            listening += listOf(announced, cancellations)
            watching += watchers
        }
    }

    /** The stream opening again is a change to open after the first sight of it, which decides whether the first claim is made now or waits. */
    private suspend fun watchTheStream() {
        var wasOpen = false
        transport.state.collect { now ->
            val isOpen = now == ConnectionState.Open
            if (isOpen && !wasOpen) pull()
            wasOpen = isOpen
        }
    }

    private suspend fun lookForStalls() {
        while (true) {
            delay(heldJobStallCheckMs)
            val found = synchronized(lock) {
                val holding = held ?: return@synchronized null
                val mark = activeMark ?: return@synchronized null
                val since = heldSince ?: return@synchronized null
                val last = lastActivityAt ?: return@synchronized null
                if (stallReported) return@synchronized null
                val silentForMs = mark.elapsedNow().inWholeMilliseconds
                if (silentForMs <= heldJobStallMs) return@synchronized null
                stallReported = true
                HeldJobStall(jobId = holding.jobId, jobType = holding.jobType, heldSince = stamped(since), lastActivityAt = stamped(last), silentForMs = silentForMs, thresholdMs = heldJobStallMs)
            }
            if (found != null) stalls.deliver(found)
        }
    }

    /** The work showed it is alive. */
    private fun active(): Unit = synchronized(lock) {
        lastActivityAt = Instant.now()
        activeMark = clock.markNow()
    }

    /** `job` is settled, and no longer held. */
    private fun releasedJob(job: HeldJob, completed: Boolean) {
        val ending = synchronized(lock) {
            if (held !== job) return
            lastActivityAt = Instant.now()
            activeMark = clock.markNow()
            lastFinishedAt = lastActivityAt
            held = null
            heldSince = null
            if (completed) jobsCompleted++
            cancelling.also { cancelling = null }
        }
        // Settled: no cancellation is signalled to it now, and whoever watches for one is told so.
        ending?.end()
        pull()
    }

    /** One idle moment: ask once, or remember that it was asked to. */
    private fun pull() {
        synchronized(lock) {
            if (stopped || held != null) return
            if (claiming) {
                wakePending = true
                return
            }
            claiming = true
            wakePending = false
            // The claims' own work, which carries no trace of whoever was idle: the claim begins a trace of its own.
            claimInFlight = scope.launch { claim() }
        }
    }

    private suspend fun claim() {
        val answered = claimNext()
        val again = synchronized(lock) {
            claiming = false
            if (stopped) {
                null
            } else if (answered is Answer.Held) {
                lastActivityAt = Instant.now()
                activeMark = clock.markNow()
                lastClaimAt = lastActivityAt
                heldSince = lastActivityAt
                stallReported = false
                // A wake-up that arrived during the claim is moot: the settle claims.
                wakePending = false
                held = answered.job
                false
            } else if (answered is Answer.Failed) {
                // Failed at once, the job is settled: the worker goes on claiming.
                wakePending = false
                true
            } else {
                wakePending.also { wakePending = false }
            }
        }
        when {
            // Answered after the worker stopped: the job is this worker's at the dispatcher, and nobody here will run it.
            again == null -> if (answered is Answer.Held) answered.job.failFor(STOPPED_WHILE_HELD)
            answered is Answer.Held -> handed.trySend(answered.job)
            else -> {
                if (answered is Answer.Refused) refusals.deliver(answered.refusal)
                if (again) pull()
            }
        }
    }

    /**
     * Ask once: the job claimed, the refusal, or nothing when nothing is
     * pending. A reply that does not read as a claimed job is refused here
     * and never run (WORKER-CONTRACT C9). One whose params are not its job
     * type's is failed here and never run (R3).
     */
    private suspend fun claimNext(): Answer {
        val asked = wireJson.encodeToJsonElement(JobClaimCommand.serializer(), JobClaimCommand(accepts = accepts)).jsonObject
        val reply = try {
            resultOf(transport, Operations.JOB_CLAIM, asked, jobClaimTimeoutMs, clock)
        } catch (refused: BusRequestError) {
            if (refused.reason == BusRequestErrorCode.NonePending) return Answer.NonePending
            return Answer.Refused(ClaimRefusal(refused.reason, refused.message))
        } catch (failed: XynologError) {
            return Answer.Refused(ClaimRefusal(null, failed.message))
        }
        val claimed = try {
            decoded(Operations.JOB_CLAIM.result, reply.payload).response
        } catch (unread: TransportError) {
            return Answer.Refused(ClaimRefusal(null, unread.message))
        }
        // A reply that arrived in no trace, and whose arrival no tracer recorded, begins one of the job's own (T1).
        val trace = reply.trace ?: freshTrace()
        val heldAs: (Variable<Boolean>) -> HeldJob = when (val read = paramsRead(claimed.metadata.type, claimed.params)) {
            is ParamsRead.Mark -> { cancelledBy -> HeldMarkJob(holder, claimed, cancelledBy, trace, read.description) }
            is ParamsRead.Yield -> { cancelledBy -> HeldYieldJob(holder, claimed, cancelledBy, trace, read.description) }
            is ParamsRead.NotItsJobTypes -> {
                failUnrun(holder, claimed, trace, read.error)
                return Answer.Failed
            }
        }
        val signal = Variable(false)
        synchronized(lock) { cancelling = signal }
        return Answer.Held(heldAs(signal))
    }

    /** Nothing more is claimed or handed out, and what watched for an idle moment stops watching. A claim in flight is left to be answered. */
    private fun end() {
        val watchers = synchronized(lock) {
            if (stopped) return
            stopped = true
            watching.toList()
        }
        handed.close()
        refusals.close()
        stalls.close()
        watchers.forEach { it.cancel() }
    }
}
