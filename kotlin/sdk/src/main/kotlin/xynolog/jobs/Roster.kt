@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog.jobs

import kotlinx.coroutines.CompletableDeferred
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
import xynolog.Due
import xynolog.bus.Operations
import xynolog.errors.BusRequestErrorCode
import xynolog.namespaces.Links
import xynolog.namespaces.isAskedAgain
import xynolog.telemetry.freshTrace
import xynolog.telemetry.inNoTrace
import xynolog.telemetry.inTheJobsTrace
import xynolog.types.ClaimRefusal
import xynolog.types.ConnectionState
import xynolog.types.FailedJobSettleCommand
import xynolog.types.FailureClass
import xynolog.types.JobHeld
import xynolog.types.JobRegisterWorkersCommand
import xynolog.types.JobWorkerId
import java.util.UUID

/** The error of an attempt that an earlier run of the program left behind. */
private const val ENDED_UNSAID = "The program that was doing this job ended without saying how it went."

/** What a worker's claims are told of their client's list. */
internal sealed interface Told {
    /** The stream dropped, or opened again: the list is to be said again before the worker claims. */
    data object Dropped : Told

    /** The list was answered. */
    data object Listed : Told

    /** The list was not taken. */
    class Refused(val refusal: ClaimRefusal) : Told

    /** The client's stream has ended. */
    data object Closed : Told
}

/**
 * The workers a client was given, said to the queue (WORKER-CONTRACT, Saying
 * who works here).
 *
 * A client says one list, of every worker it was given, and its answer says
 * what the account's workers hold. The list is the client's to say, and no
 * worker says one of its own. One list is unanswered at a time, and whatever
 * asks for another meanwhile has one more said, as things are by then.
 */
internal class Roster(val links: Links) {
    private enum class Standing {
        Takes,

        /** It was told to stop, and is listed as one that takes none now. */
        Stopped,

        /** It was given to another client, which lists it. */
        Elsewhere,
    }

    /** A worker the client was given. */
    private class Member(
        val worker: Worker,
        /** Its claims here, until they end. */
        var claiming: Claiming?,
    ) {
        var standing = Standing.Takes

        /** The stop that waits for the next list's answer. */
        var stop: CompletableDeferred<List<JobHeld>?>? = null
    }

    /** A list as it is said. */
    private class Said(
        val command: JobRegisterWorkersCommand,
        /** How long it waits for its answer. */
        val withinMs: Long,
        /** Whether it lists a worker that takes jobs. */
        val takes: Boolean,
        val stops: List<CompletableDeferred<List<JobHeld>?>>,
    )

    /** The client's own id, made with it. */
    private val client = UUID.randomUUID().toString()
    private val lock = Any()
    private val members = mutableListOf<Member>()

    /** How many lists have been said. */
    private var number = 0L

    /** Whether a list is to be said. */
    private var asked = false

    /** Whether the lists are being said: while a worker's claims are here. */
    private var speaks = false
    private val changed = Channel<Unit>(Channel.CONFLATED)

    /** Have a list said, or one more when one is unanswered. */
    fun ask() {
        synchronized(lock) { asked = true }
        changed.trySend(Unit)
    }

    /** The worker of `claiming` takes jobs here. Its claims are told what becomes of each list from now on. */
    fun join(claiming: Claiming) {
        val begins = synchronized(lock) {
            members.removeAll { it.worker === claiming.worker }
            members += Member(claiming.worker, claiming)
            asked = true
            !speaks.also { speaks = true }
        }
        changed.trySend(Unit)
        if (begins) links.scope.launch(inNoTrace()) { speak() }
    }

    /**
     * The worker of `claiming` takes no more jobs: a list says so at once. What
     * the account's workers hold by its answer, or null where it got none.
     */
    fun stop(claiming: Claiming): Deferred<List<JobHeld>?> {
        val answer = CompletableDeferred<List<JobHeld>?>()
        synchronized(lock) {
            val member = memberOf(claiming)
            if (member == null) {
                answer.complete(null)
            } else {
                member.standing = Standing.Stopped
                member.stop = answer
                asked = true
            }
        }
        changed.trySend(Unit)
        return answer
    }

    /**
     * The claims `claiming` have ended, and are told nothing more. A worker
     * that is `elsewhere`, given to another client, is on this one's list no
     * more, of which nothing is said.
     */
    fun leave(claiming: Claiming, elsewhere: Boolean) {
        synchronized(lock) {
            memberOf(claiming)?.let { member ->
                if (elsewhere) member.standing = Standing.Elsewhere
                member.claiming = null
            }
        }
        changed.trySend(Unit)
    }

    private fun memberOf(claiming: Claiming): Member? = members.find { it.claiming === claiming }

    private fun tell(told: Told): Unit = synchronized(lock) { members.mapNotNull { it.claiming } }.forEach { it.tell(told) }

    /** The list to be said now, if any. One waits for the stream to be open, unless a worker is stopping: that is said at once, or not at all. */
    private fun next(open: Boolean): Said? = synchronized(lock) {
        val stops = members.mapNotNull { it.stop }
        val withinMs = members.mapNotNull { it.claiming?.waits?.jobClaimTimeoutMs }.maxOrNull()
        if (!asked || !(open || stops.isNotEmpty()) || withinMs == null) return null
        asked = false
        number += 1
        members.forEach { it.stop = null }
        val listed = members.filter { it.standing != Standing.Elsewhere }
        Said(
            command = JobRegisterWorkersCommand(client = client, number = number, workers = listed.map { it.worker.listed(it.standing == Standing.Takes) }),
            withinMs = withinMs,
            takes = listed.any { it.standing == Standing.Takes },
            stops = stops,
        )
    }

    private fun isAsked(): Boolean = synchronized(lock) { asked }

    /** Whether no worker's claims are left to say a list for. The lists are said no more then, and a worker given later begins them again. */
    private fun ends(): Boolean = synchronized(lock) { members.all { it.claiming == null }.also { speaks = !it } }

    /** Whether the client was ever given the worker `id`. */
    private fun given(id: JobWorkerId): Boolean = synchronized(lock) { members.any { it.worker.id == id } }

    /** The client's stream has ended, and with it each worker's claims. */
    private fun close() {
        val told = synchronized(lock) {
            speaks = false
            members.mapNotNull { member ->
                member.stop?.complete(null)
                member.stop = null
                member.claiming.also { member.claiming = null }
            }
        }
        told.forEach { it.tell(Told.Closed) }
    }

    /** End an attempt an earlier run of the program left behind. How it was answered is nobody's to act on: the attempt is over, or the next list shows it again. */
    private suspend fun endLeftBehind(left: JobHeld, withinMs: Long) {
        val failed = FailedJobSettleCommand(jobId = left.jobId, attempt = left.attempt, error = jobError(ENDED_UNSAID), failureClass = FailureClass.Transient)
        End(failed, inTheJobsTrace(freshTrace())).say(links.wire, withinMs, links.timing.jobAskAgainMs, stopping = Job())
    }

    /** Say the client's lists, while it has a worker's claims to say them for. */
    private suspend fun speak() = supervisorScope {
        Speaking(this).run()
        coroutineContext.job.cancelChildren()
    }

    private inner class Speaking(private val scope: CoroutineScope) {
        /** The stream's state, and each thing it becomes. */
        private val connection: ReceiveChannel<ConnectionState> = scope.produce(capacity = Channel.UNLIMITED) { links.transport.state.collect { send(it) } }
        private var state: ConnectionState? = null
        private var said: Said? = null
        private var saying: Deferred<Came<List<JobHeld>>>? = null

        /** Whether an answer is to be told: once each attempt it shows of an earlier run has been ended. */
        private var answered = false
        private val ending = mutableListOf<Job>()
        private val leftBehind = mutableSetOf<JobHeld>()

        /** When a list that failed is said again, on the client's clock. */
        private var again: Due? = null

        private val open: Boolean get() = state == ConnectionState.Open

        suspend fun run() {
            while (true) {
                ending.removeAll { it.isCompleted }
                if (answered && ending.isEmpty()) {
                    answered = false
                    leftBehind.clear()
                    // A list that comes after it is as things are by then, and is told when it is answered.
                    if (!isAsked()) tell(Told.Listed)
                }
                if (saying == null) next(open)?.let(::say)
                if (saying == null && ending.isEmpty() && ends()) return
                val goesOn = select {
                    connection.onReceiveCatching { stands(it.getOrNull()) }
                    saying?.onAwait { came ->
                        heard(came)
                        true
                    }
                    ending.forEach { it.onJoin { true } }
                    changed.onReceive { true }
                    again?.let { due ->
                        onTimeout(due.inMs()) {
                            if (due.isPast()) {
                                again = null
                                ask()
                            }
                            true
                        }
                    }
                }
                if (!goesOn) return close()
            }
        }

        private fun say(next: Said) {
            again = null
            answered = false
            said = next
            saying = scope.async { cameOf { links.wire.request(Operations.JOB_REGISTER_WORKERS, next.command, next.withinMs).response.held } }
        }

        /** What the stream is now: false once it has ended. Each `Open` after the first sight of it is an opening. */
        private fun stands(now: ConnectionState?): Boolean {
            if (now == null || now == ConnectionState.Closed) return false
            val first = state == null
            state = now
            if (!first) {
                answered = false
                tell(Told.Dropped)
                ask()
            }
            return true
        }

        private fun heard(came: Came<List<JobHeld>>) {
            val list = checkNotNull(said)
            said = null
            saying = null
            when (came) {
                is Came.Answer -> {
                    list.stops.forEach { it.complete(came.answer) }
                    for (left in came.answer) {
                        if (!given(left.worker) && leftBehind.add(left)) ending += scope.launch { endLeftBehind(left, list.withinMs) }
                    }
                    answered = open
                }
                is Came.Failure -> {
                    list.stops.forEach { it.complete(null) }
                    // The client closes, which its claims see for themselves. A list said for a stop alone is said once,
                    // and nobody is told of its failure.
                    if (list.takes && !came.failure.isCode(BusRequestErrorCode.Closed)) {
                        if (isAskedAgain(came.failure)) again = Due(links.clock, links.timing.jobAskAgainMs)
                        tell(Told.Refused(refusalOf(came.failure)))
                    }
                }
            }
        }
    }
}
