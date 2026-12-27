@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.jobs

import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonObject
import xynolog.stamped
import xynolog.types.Engine
import xynolog.types.HeldJobStall
import xynolog.types.InferenceLimits
import xynolog.types.JobFilter
import xynolog.types.JobWorker
import xynolog.types.JobWorkerId
import xynolog.types.WorkerActiveJob
import xynolog.types.WorkerVitals
import xynolog.types.wireJson
import java.time.Instant
import java.util.UUID
import kotlin.time.TimeMark
import kotlin.time.TimeSource

/**
 * One of the things a program runs that take jobs: what it takes, and the
 * engine it does them with. A program makes one for each of its loops when it
 * starts, and gives it to `job.claim` of whatever client it has. So a client
 * made after a new sign-in finds that the job in hand is its worker's, and says
 * the end that is still to be said before it claims.
 *
 * It is given to one client at a time: given to another, it is taken from the
 * first, whose claims end.
 */
public class Worker @JvmOverloads constructor(
    accepts: List<JobFilter>,
    /** What it does the jobs with. One that reads files for their text has none. */
    public val engine: Engine? = null,
    limits: InferenceLimits? = null,
) {
    /** Its id, made with it, which is never another's. */
    @get:JvmExposeBoxed
    public val id: JobWorkerId = JobWorkerId(UUID.randomUUID().toString())

    /** The jobs it takes. */
    public val accepts: List<JobFilter> = accepts.toList()

    /** Each filter as the wire carries it: what a job announced is compared with. */
    private val filters: List<JsonObject> = this.accepts.map { wireJson.encodeToJsonElement(JobFilter.serializer(), it).jsonObject }

    /** When the work was last active: by the clock a silence is measured on, and by the one it is told in. */
    private class Activity(val mark: TimeMark, val at: Instant)

    private val lock = Any()
    private var known: InferenceLimits? = limits
    private var claiming: Claiming? = null
    private var inHand: Holding? = null
    private var stallReported = false
    private var lastQueuedEventAt: Instant? = null
    private var lastClaimAt: Instant? = null
    private var lastFinishedAt: Instant? = null
    private var lastActivity: Activity? = null
    private var heldSince: Instant? = null
    private var jobsCompleted = 0L

    /** Its engine's limits, where they are known. */
    public val limits: InferenceLimits? get() = synchronized(lock) { known }

    /** Its engine's limits are `limits` from now on. The client it is given to says so to the queue. */
    public fun setLimits(limits: InferenceLimits) {
        val listedBy = synchronized(lock) {
            if (known == limits) return
            known = limits
            claiming
        }
        listedBy?.roster?.ask()
    }

    /** Whether it takes `job`, stated as a filter is compared with one: its `jobType` and its `params`. */
    internal fun takes(job: JsonObject): Boolean = filters.any { jobMatchesFilter(it, job) }

    /** The worker as its client lists it: with its id while it takes jobs, and without once it takes none. */
    internal fun listed(takes: Boolean): JobWorker = JobWorker(id = if (takes) id else null, accepts = accepts, engine = engine, limits = limits)

    /** Give it to the client `to` claims at, and take it from where it was. */
    internal fun attach(to: Claiming) {
        synchronized(lock) { claiming.also { claiming = to } }?.displace()
    }

    /**
     * The claims `from` have ended, and no client has the worker. A call that
     * waits for the answer to an end fails as `bus.closed`, and the end stays
     * the worker's to say.
     */
    internal fun detach(from: Claiming) {
        val holding = synchronized(lock) {
            if (claiming !== from) return
            claiming = null
            inHand
        }
        holding?.letGo()
    }

    /** The claims it is given to now. */
    internal fun claims(): Claiming? = synchronized(lock) { claiming }

    /** The attempt in hand: one its code works on, or one whose end is still to be said. */
    internal fun held(): Holding? = synchronized(lock) { inHand }

    /** `holding` is the attempt in hand, from now on `clock`. */
    internal fun hold(holding: Holding, clock: TimeSource): Unit = synchronized(lock) {
        val now = Instant.now()
        inHand = holding
        stallReported = false
        lastClaimAt = now
        heldSince = now
        lastActivity = Activity(clock.markNow(), now)
    }

    /** The end of the attempt in hand was answered: `completed` when that is how it ended. */
    internal fun finished(completed: Boolean, clock: TimeSource): Unit = synchronized(lock) {
        val now = Instant.now()
        inHand = null
        heldSince = null
        lastFinishedAt = now
        lastActivity = Activity(clock.markNow(), now)
        if (completed) jobsCompleted++
    }

    /** The work showed it is alive. */
    internal fun active(clock: TimeSource): Unit = synchronized(lock) { lastActivity = Activity(clock.markNow(), Instant.now()) }

    /** A job that waits was heard of. */
    internal fun heard(): Unit = synchronized(lock) { lastQueuedEventAt = Instant.now() }

    /**
     * An attempt was given its end: its claims say it. With none, the next
     * client the worker is given to does, and the call that waits for the
     * answer waits no longer.
     */
    internal fun toldOfAnEnd(holding: Holding) {
        val claiming = claims()
        if (claiming == null) holding.letGo() else claiming.toldOfAnEnd()
    }

    /**
     * The attempt in hand, when it has shown no activity for longer than
     * `thresholdMs`. One is reported once, and one whose end waits for its
     * answer is never stalled.
     */
    internal fun stalled(thresholdMs: Long): HeldJobStall? = synchronized(lock) {
        val holding = inHand ?: return null
        val active = lastActivity ?: return null
        val since = heldSince ?: return null
        val silentForMs = active.mark.elapsedNow().inWholeMilliseconds
        if (holding.settled || silentForMs <= thresholdMs || stallReported) return null
        stallReported = true
        HeldJobStall(
            jobId = holding.record.jobId,
            jobType = holding.record.jobType,
            heldSince = stamped(since),
            lastActivityAt = stamped(active.at),
            silentForMs = silentForMs,
            thresholdMs = thresholdMs,
        )
    }

    internal fun vitals(): WorkerVitals = synchronized(lock) {
        val holding = inHand
        val since = heldSince
        WorkerVitals(
            lastQueuedEventAt = lastQueuedEventAt?.let(::stamped),
            lastClaimAt = lastClaimAt?.let(::stamped),
            lastFinishedAt = lastFinishedAt?.let(::stamped),
            lastActivityAt = lastActivity?.let { stamped(it.at) },
            activeJob = if (holding == null || since == null) null else WorkerActiveJob(jobId = holding.record.jobId, type = holding.record.jobType, since = stamped(since)),
            jobsCompleted = jobsCompleted,
        )
    }
}
