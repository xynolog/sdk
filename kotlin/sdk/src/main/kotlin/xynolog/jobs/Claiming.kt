@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.jobs

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Deferred
import kotlinx.coroutines.Job
import kotlinx.coroutines.async
import kotlinx.coroutines.cancelChildren
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.channels.ReceiveChannel
import kotlinx.coroutines.channels.produce
import kotlinx.coroutines.job
import kotlinx.coroutines.launch
import kotlinx.coroutines.selects.onTimeout
import kotlinx.coroutines.selects.select
import kotlinx.coroutines.supervisorScope
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonObject
import xynolog.Due
import xynolog.Timings
import xynolog.bus.Operations
import xynolog.bus.decoded
import xynolog.bus.heard
import xynolog.bus.resultOf
import xynolog.channels.Channels
import xynolog.errors.BusRequestErrorCode
import xynolog.namespaces.isAskedAgain
import xynolog.telemetry.freshTrace
import xynolog.telemetry.inNoTrace
import xynolog.telemetry.inTheJobsTrace
import xynolog.transport.Broadcast
import xynolog.transport.Carried
import xynolog.transport.Events
import xynolog.transport.Frame
import xynolog.transport.Heard
import xynolog.transport.Refused
import xynolog.types.ClaimOptions
import xynolog.types.ClaimRefusal
import xynolog.types.HeldJobStall
import xynolog.types.JobClaimCommand
import xynolog.types.JobHeld
import xynolog.types.JobPendingStatus
import xynolog.types.JobReply
import xynolog.types.JobRunningStatus
import xynolog.types.JobStatusRequest
import xynolog.types.ReleasedJobSettleCommand
import xynolog.types.wireJson
import xynolog.types.Job as QueuesJob

/** The waits a worker keeps, each client/timing.json's unless its `ClaimOptions` state another. */
internal class ClaimWaits(options: ClaimOptions?) {
    /** How long a claim, a list of workers or the end of an attempt waits for its answer. */
    val jobClaimTimeoutMs: Long = options?.jobClaimTimeoutMs ?: Timings.JOB_CLAIM_TIMEOUT_MS

    /** How long a held job may show no activity before it is stalled. */
    val heldJobStallMs: Long = options?.heldJobStallMs ?: Timings.HELD_JOB_STALL_MS

    /** How often a held job is looked at for a stall. */
    val heldJobStallCheckMs: Long = options?.heldJobStallCheckMs ?: Timings.HELD_JOB_STALL_CHECK_MS

    /** How long each sending of a commit waits to be answered: a commit has twice this in all. */
    val markCommitTimeoutMs: Long = options?.markCommitTimeoutMs ?: Timings.MARK_COMMIT_TIMEOUT_MS

    /** How long a commit waits before it sends its batch again, after any failure but a timeout. */
    val markCommitAgainMs: Long = options?.markCommitAgainMs ?: Timings.MARK_COMMIT_AGAIN_MS
}

/** The job as the queue has it that an announcement states, as it came. */
private fun jobOf(announcement: Frame): JsonObject? = announcement.payload["job"] as? JsonObject

private fun JsonObject.text(member: String): String? = (this[member] as? JsonPrimitive)?.takeIf { it.isString }?.content

/** What a worker's client was told it holds, once it takes no more. */
private class LastList(
    /** The attempt that was in hand when the list was asked for. It may have ended before the answer came, and is let go of then. */
    val inHand: Holding?,
    /** Null where nothing answered. */
    val held: List<JobHeld>?,
)

/**
 * One worker's claiming at one client, from the first read of its claims until
 * the worker stops, or is given to another client, or the client's stream ends
 * (protocol/contract/WORKER-CONTRACT.md). What it knows is its own coroutine's
 * alone: it does one thing at a time, of what it is told, what it asked for
 * and what was announced.
 */
internal class Claiming(
    val worker: Worker,
    val roster: Roster,
    val waits: ClaimWaits,
    private val handing: Handing,
    private val refusals: Broadcast<ClaimRefusal>,
    private val stalls: Broadcast<HeldJobStall>,
) {
    val links = roster.links

    /** What the queue announces, and the replies that hand a job over, in the order they were delivered. */
    private val frames: Events<Carried> = links.own.framesAmong(listOf(Channels.JOB_ANNOUNCE.name, Operations.JOB_CLAIM.result.name))
    private val told = Channel<Told>(Channel.UNLIMITED)

    /** The attempt in hand was given its end. */
    private val ended = Channel<Unit>(Channel.CONFLATED)

    /** Complete once the worker has been given to another client. */
    private val displacement = Job()

    /** Complete once the worker is to stop. */
    private val stopping = Job()

    /** Complete once the worker stopped here, or the client closed: a commit that waits for the record ends then. */
    val stopped: Job get() = ceased
    private val ceased = Job()

    /** Complete once these claims have ended, and all they had to say has been said. */
    private val over = Job()

    /** Whether the client's list was ever answered, and whether it is now: a drop takes it back. */
    private var known = false
    private var isListed = false

    /** Whether the worker takes jobs. */
    private var takes = true

    /** Whether an idle moment has asked for a claim. While one is in flight it earns one more. */
    private var wants = false
    private var claim: Deferred<Came<HandedOver>>? = null
    private var claimAgain: Due? = null

    /** Whether the client says its list again because the queue did not know the worker, and whether the claim in flight is the first after that. */
    private var unknown = false
    private var firstSince = false

    /**
     * What was announced of each job since a reply handed it over, while a
     * claim is in flight: the claim's answer is read apart from what is
     * announced, and may be read after it.
     */
    private val arrived = mutableMapOf<String, MutableList<Carried>>()

    private var ending: Deferred<Came<JobReply>?>? = null

    /** Whether the end of the attempt in hand went unanswered, and is said here no more: it is the worker's to say at its next client. */
    private var unanswered = false

    /** Whether the job held may have changed unheard since it was last asked for. What an earlier client missed of a job in hand is not known. */
    private var missed = true
    private var asking: Deferred<Came<QueuesJob>>? = null
    private var askAgain: Due? = null

    /** Since the worker takes no more: what its client's last list shows it to hold, and the attempts of those that nobody here has. */
    private var lastList: Deferred<LastList>? = null
    private var unread: HeldJob? = null
    private val givingBack = mutableListOf<Job>()

    private var stallCheck = Due(links.clock, waits.heldJobStallCheckMs)

    fun tell(news: Told) {
        told.trySend(news)
    }

    fun toldOfAnEnd() {
        ended.trySend(Unit)
    }

    fun displace() {
        displacement.complete()
    }

    fun begin() {
        worker.attach(this)
        roster.join(this)
        links.scope.launch(inNoTrace()) {
            supervisorScope {
                val arriving = produce(capacity = Channel.UNLIMITED) { frames.collect { send(it) } }
                run(this, arriving)
                coroutineContext.job.cancelChildren()
            }
        }.invokeOnCompletion { finish() }
    }

    /** Take no more jobs, and let go of the one in hand: returns once that has been said, and answered or waited for. */
    suspend fun stop() {
        stopping.complete()
        over.join()
    }

    private suspend fun run(scope: CoroutineScope, arriving: ReceiveChannel<Carried>) {
        while (true) {
            givingBack.removeAll { it.isCompleted }
            proceed(scope)
            // An attempt that could not be ended as the worker stopped is the worker's still.
            if (!takes && lastList == null && givingBack.isEmpty() && ending == null) return
            val due = listOfNotNull(claimAgain, askAgain, stallCheck).minOf { it.inMs() }
            val goesOn = select {
                displacement.onJoin { false }
                if (takes) stopping.onJoin { and { takeNoMore(scope) } }
                told.onReceive { hear(it) }
                claim?.onAwait { and { claimed(it) } }
                ending?.onAwait { and { answered(it) } }
                asking?.onAwait { and { stands(it) } }
                lastList?.onAwait { and { lastListed(scope, it) } }
                givingBack.forEach { it.onJoin { true } }
                arriving.onReceiveCatching { said -> said.getOrNull()?.let { and { delivered(it) } } ?: false }
                ended.onReceive { true }
                onTimeout(due) { and(::timeCame) }
            }
            if (!goesOn) return
        }
    }

    /** Do `what` and go on. */
    private inline fun and(what: () -> Unit): Boolean {
        what()
        return true
    }

    /** Begin what the state asks for: the end of the attempt in hand said, the job's status asked for, or a claim made. */
    private fun proceed(scope: CoroutineScope) {
        val holding = worker.held()
        when {
            holding == null -> if (takes && isListed && wants && claim == null) {
                wants = false
                claimAgain = null
                firstSince = unknown
                unknown = false
                claim = scope.async { claim() }
            }
            holding.settled -> {
                asking?.cancel()
                asking = null
                askAgain = null
                val end = holding.end
                if (known && !unanswered && ending == null && end != null) {
                    ending = scope.async { end.say(links.wire, waits.jobClaimTimeoutMs, links.timing.jobAskAgainMs, stopping) }
                }
            }
            isListed && missed && asking == null -> {
                missed = false
                askAgain = null
                asking = scope.async { statusOf(holding) }
            }
        }
    }

    /** How the job held stands at the queue, asked in the job's trace, as every message of the job is (T1). */
    private suspend fun statusOf(holding: Holding): Came<QueuesJob> = withContext(inTheJobsTrace(holding.trace)) {
        cameOf { links.wire.request(Operations.JOB_STATUS_REQUESTED, JobStatusRequest(jobId = holding.record.jobId)).response }
    }

    /**
     * Ask once. A claim names its worker, never a job. A reply that does not
     * read as a claimed job is refused here and never run (WORKER-CONTRACT C9).
     */
    private suspend fun claim(): Came<HandedOver> = cameOf {
        val asked = wireJson.encodeToJsonElement(JobClaimCommand.serializer(), JobClaimCommand(worker = worker.id)).jsonObject
        val reply = resultOf(links.transport, Operations.JOB_CLAIM, asked, waits.jobClaimTimeoutMs, links.clock)
        handedOver(worker, decoded(Operations.JOB_CLAIM.result, reply.payload).response, reply.trace)
    }

    // ── What it is told ─────────────────────────────────────────────────

    private fun hear(told: Told): Boolean {
        when (told) {
            Told.Closed -> return false
            Told.Dropped -> {
                isListed = false
                missed = true
            }
            Told.Listed -> {
                known = true
                isListed = true
                wants = true
            }
            is Told.Refused -> refusals.deliver(told.refusal)
        }
        return true
    }

    private fun claimed(came: Came<HandedOver>) {
        claim = null
        val since = arrived.toMap()
        arrived.clear()
        val failure = when (came) {
            is Came.Answer -> {
                val holding = came.answer.holding
                // What was said of the job while the stream was down is not known.
                missed = !isListed
                worker.hold(holding, links.clock)
                since[holding.record.jobId.value]?.forEach { follow(holding, it) }
                came.answer.job?.let(handing::hand)
                return
            }
            is Came.Failure -> came.failure
        }
        when {
            failure.isCode(BusRequestErrorCode.NonePending) -> return
            failure.isCode(BusRequestErrorCode.NotRegistered) && !firstSince -> {
                unknown = true
                isListed = false
                roster.ask()
            }
            else -> {
                if (isAskedAgain(failure)) claimAgain = Due(links.clock, links.timing.jobAskAgainMs)
                refusals.deliver(refusalOf(failure))
            }
        }
    }

    /** The end of the attempt in hand was said: what it was answered with, or null where it was not. */
    private fun answered(came: Came<JobReply>?) {
        ending = null
        val holding = worker.held()
        if (came == null || holding == null) {
            unanswered = true
            return
        }
        val accepted = came is Came.Answer && came.answer.accepted
        worker.finished(completed = accepted && holding.end?.completes == true, links.clock)
        holding.answered(came)
        wants = true
    }

    /** How the job held stands, as it was asked. */
    private fun stands(came: Came<QueuesJob>) {
        asking = null
        val holding = worker.held() ?: return
        when (came) {
            is Came.Answer -> holding.stands(came.answer)
            is Came.Failure -> when {
                came.failure.isCode(BusRequestErrorCode.NotFound) -> holding.signal()
                isAskedAgain(came.failure) -> askAgain = Due(links.clock, links.timing.jobAskAgainMs)
            }
        }
    }

    private fun timeCame() {
        if (claimAgain?.isPast() == true) {
            claimAgain = null
            wants = true
        }
        if (askAgain?.isPast() == true) {
            askAgain = null
            missed = true
        }
        if (stallCheck.isPast()) {
            stallCheck = Due(links.clock, waits.heldJobStallCheckMs)
            worker.stalled(waits.heldJobStallMs)?.let(stalls::deliver)
        }
    }

    // ── What is announced ───────────────────────────────────────────────

    private fun delivered(carried: Carried): Unit = if (carried.channel == Channels.JOB_ANNOUNCE.name) announced(carried) else handsOver(carried)

    /** A reply that hands a job over. Every worker's reach a stream that names their channel. One that names no job is refused where the claim's answer is read. */
    private fun handsOver(reply: Carried) {
        if (claim == null || reply !is Frame) return
        val metadata = ((reply.payload["response"] as? JsonObject)?.get("job") as? JsonObject)?.get("metadata") as? JsonObject
        metadata?.text("id")?.let { arrived[it] = mutableListOf() }
    }

    /**
     * An announcement, read as it came, and not as this SDK types it: the
     * comparison of a job with a filter knows no field by name, so a job this
     * SDK cannot type still wakes a worker that takes it. One refused was
     * received all the same, and may have been of any job.
     */
    private fun announced(carried: Carried) {
        val job = (carried as? Frame)?.let(::jobOf)
        val status = job?.text("status")
        val waits = status == JobPendingStatus.Pending.value
        if (waits || carried is Refused) worker.heard()
        val holding = worker.held()
        if (holding != null) {
            if (isOf(carried, holding.record.jobId.value)) follow(holding, carried)
            return
        }
        for ((jobId, since) in arrived) if (isOf(carried, jobId)) since += carried
        wants = wants ||
            carried is Refused ||
            (waits && worker.takes(described(job))) ||
            // The answer to its claim was lost.
            (status == JobRunningStatus.Running.value && job.text("worker") == worker.id.value)
    }

    /** Whether an announcement may be of the job `jobId`: one that was refused may be of any. */
    private fun isOf(carried: Carried, jobId: String): Boolean = carried is Refused || (carried is Frame && carried.payload.text("jobId") == jobId)

    /** A job as a filter is compared with it, read from an announcement: its type and its parameters. */
    private fun described(job: JsonObject): JsonObject = JsonObject(
        listOfNotNull<Pair<String, JsonElement>>(
            (job["metadata"] as? JsonObject)?.get("type")?.let { "jobType" to it },
            job["params"]?.let { "params" to it },
        ).toMap(),
    )

    /** What an announcement says of the job held, or one that was refused, which may have been of it. */
    private fun follow(holding: Holding, carried: Carried) {
        if (holding.settled) return
        when (val read = heard(Channels.JOB_ANNOUNCE, carried)) {
            is Refused -> missed = true
            is Heard.Delivered -> read.frame.payload.job?.let(holding::stands) ?: holding.signal()
        }
    }

    // ── Its end ─────────────────────────────────────────────────────────

    /** The worker, told to stop. Its client says so, and what the answer shows the worker to hold is let go of. */
    private fun takeNoMore(scope: CoroutineScope) {
        takes = false
        // What the claim in flight is given, the list's answer shows.
        claim?.cancel()
        claim = null
        claimAgain = null
        arrived.clear()
        unread = handing.takeBack()
        val inHand = worker.held()
        val answer = roster.stop(this)
        lastList = scope.async { LastList(inHand, withTimeoutOrNull(waits.jobClaimTimeoutMs) { answer.await() }) }
    }

    private fun lastListed(scope: CoroutineScope, last: LastList) {
        lastList = null
        if (last.held == null) unanswered = true else known = true
        for (held in last.held.orEmpty()) {
            when {
                held.worker != worker.id -> continue
                last.inHand?.isOf(held) == true -> last.inHand.release()
                else -> givingBack += scope.launch { giveBack(held) }
            }
        }
        // Not given back, it is the worker's still, and its end is owed.
        unread?.giveBack()
        unread = null
    }

    /** Give back an attempt nobody here has the job of. It is said once. */
    private suspend fun giveBack(held: JobHeld) {
        val released = ReleasedJobSettleCommand(jobId = held.jobId, attempt = held.attempt)
        End(released, inTheJobsTrace(freshTrace())).say(links.wire, waits.jobClaimTimeoutMs, againMs = 0, stopping)
    }

    /** End the claims: the worker stopped, or was given to another client, or its client closed. */
    private fun finish() {
        frames.close()
        val elsewhere = displacement.isCompleted
        if (!elsewhere) {
            ceased.complete()
            worker.detach(this)
        }
        roster.leave(this, elsewhere)
        // Nobody has a job that was not read. It is given back, by the next client the worker is given to where this one says nothing more.
        unread?.giveBack()
        handing.end()?.giveBack()
        refusals.close()
        stalls.close()
        over.complete()
    }
}
