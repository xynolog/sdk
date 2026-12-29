@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog.http

import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.selects.onTimeout
import kotlinx.coroutines.selects.select
import kotlinx.coroutines.withTimeoutOrNull
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonPrimitive
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import xynolog.Timings
import xynolog.TransportTiming
import xynolog.bus.BusLog
import xynolog.bus.UNDECODED
import xynolog.bus.faultOf
import xynolog.bus.readOf
import xynolog.bus.said
import xynolog.channels.RESOURCE_SCOPED_CHANNELS
import xynolog.channels.TRACE_FIELD
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.errors.XynologError
import xynolog.identifiers.ResourceId
import xynolog.registry.isPlace
import xynolog.retry.equalJitter
import xynolog.retry.retryAfterMs
import xynolog.telemetry.Telemetry
import xynolog.transport.Broadcast
import xynolog.transport.Carried
import xynolog.transport.Events
import xynolog.transport.Frame
import xynolog.transport.FrameSink
import xynolog.transport.Place
import xynolog.transport.Refused
import xynolog.transport.ReplyRouter
import xynolog.transport.Variable
import xynolog.transport.Watched
import xynolog.transport.mayBecome
import xynolog.transport.scope
import xynolog.types.BusEventMessageEvent
import xynolog.types.BusFrame
import xynolog.types.BusSubscribeRequest
import xynolog.types.BusSubscribeRequestScopedItem
import xynolog.types.ConnectionState
import xynolog.types.Fault
import xynolog.types.FrameRefusal
import xynolog.types.FrameRefusalReason
import xynolog.types.PersistedEventId
import xynolog.types.ServiceTelemetryLogLinesBusOpsItem
import xynolog.types.TraceCarrier
import xynolog.types.isPastDouble
import xynolog.types.lineJsonOf
import xynolog.types.wireJson
import xynolog.types.wireText
import java.io.IOException
import kotlin.random.Random
import kotlin.time.TimeSource

/**
 * The frames, and frames' refusals, of every channel anybody listens to, a
 * broadcast per channel, the buses each is bridged into, and the requests that
 * await a reply, which `router` holds. What a transport delivers goes through
 * one.
 *
 * A reply is given to the buses and the listeners first, and then to the
 * request that awaits it. So what a request's caller says on its client's bus,
 * once it is answered, is heard after the reply it was answered with.
 */
internal class FrameHub(private val router: ReplyRouter) {
    private val channels = mutableMapOf<String, Broadcast<Carried>>()
    private val bridged = mutableListOf<FrameSink>()
    private var closed = false

    @Synchronized
    fun bridge(bus: FrameSink) {
        if (!closed) bridged += bus
    }

    @Synchronized
    fun frames(channel: String): Events<Carried> {
        val broadcast = channels.getOrPut(channel) { Broadcast() }
        if (closed) broadcast.close()
        return broadcast.listen()
    }

    /** Deliver `carried`: into every bridged bus on no scope, with `place`, where the stream was in its scope once it is delivered, when it is a recorded event's frame; to its channel's listeners as it came; and then to the request that awaits it. */
    fun deliver(carried: Carried, place: Place?) {
        val (buses, broadcast) = synchronized(this) { bridged.toList() to channels[carried.channel] }
        // A client's bus keeps its scopes for what the client's own parts say to each other.
        for (bus in buses) bus.deliver(unscoped(carried, place))
        broadcast?.deliver(carried)
        router.route(carried)
    }

    /** End every listener's events, and every later one's. A listener told of its end may listen again at once. */
    fun close() {
        val ending = synchronized(this) {
            closed = true
            bridged.clear()
            channels.values.toList()
        }
        ending.forEach { it.close() }
    }
}

/** `carried`, on no scope: a frame with `place`, where the stream was in the scope it came on. */
private fun unscoped(carried: Carried, place: Place?): Carried = if (carried.scope == null) {
    carried
} else {
    when (carried) {
        is Frame -> carried.unscoped(place)
        is Refused -> Refused(carried.refusal.copy(scope = null))
    }
}

/** The ids of the frames delivered last. */
internal class SeenIds(private val capacity: Int) {
    private val ids = LinkedHashSet<String>()

    /** Remember `id`. False when it was already remembered: its frame has been delivered. */
    fun remember(id: String): Boolean {
        if (!ids.add(id)) return false
        if (ids.size > capacity) ids.remove(ids.first())
        return true
    }
}

/** The longest wait before the next connect, after `failures` in a row: `reconnectMs` doubled per failure, up to the ceiling. */
internal fun backoffCapMs(reconnectMs: Long, failures: Int): Long {
    if (reconnectMs >= Timings.MAX_RECONNECT_MS) return Timings.MAX_RECONNECT_MS
    val doublings = minOf(failures, 63 - java.lang.Long.numberOfLeadingZeros(Timings.MAX_RECONNECT_MS) + 1)
    return minOf(reconnectMs shl doublings, Timings.MAX_RECONNECT_MS)
}

/**
 * The stream (protocol/contract/TRANSPORT-HTTP.md, The client). One coroutine owns
 * the subscription, the connections that carry it, and the state they add up
 * to. A drop (the stream ended, or a connect failed with none live) leaves
 * `open` and opens the stream again on a backoff, naming each scope's last
 * position and the replies still awaited. A handoff (the subscription
 * changed) opens a second connection beside the live one, which takes over
 * once it is open; the old one is read for `lingerMs` more and closed then,
 * and the state stays `open`. While both are read a frame is delivered once:
 * the ids of the last frames delivered are remembered. Connections only read;
 * what they read comes back to this coroutine, in order, so the state has one
 * writer. Its waits are `scope`'s, every interval is measured by `clock`, and
 * each backoff's jitter is drawn from `random`.
 */
internal class Stream(
    private val baseUrl: String,
    private val http: OkHttpClient,
    private val token: StateFlow<String?>,
    private val refresher: TokenRefresher?,
    private val clientId: String,
    private val global: List<String>,
    private val timing: TransportTiming,
    private val hub: FrameHub,
    private val router: ReplyRouter,
    private val failures: Broadcast<TransportError>,
    private val scope: CoroutineScope,
    bookmarks: Bookmarks?,
    clock: TimeSource,
    private val random: Random,
) {
    private sealed interface Report

    private class Opened(val conn: Int) : Report

    private class Framed(val conn: Int, val id: String?, val data: String) : Report

    private class Refused(val conn: Int, val error: TransportError) : Report

    private class Ended(val conn: Int) : Report

    private class ScopeTaken(val resource: ResourceId) : Report

    private class ScopeLetGo(val resource: ResourceId) : Report

    private object TokenChanged : Report

    private class PlacesKept(val bookmarks: Bookmarks) : Report

    private class Renewed(val keepPrevious: Boolean) : Report

    private object Stop : Report

    private class Connection(val job: Job, val token: String, val keepPrevious: Boolean, val previous: List<Int>)

    private val streamState = Variable(ConnectionState.Initial)
    val state: Watched<ConnectionState> = streamState.reading()
    private val reports = Channel<Report>(Channel.UNLIMITED)
    private var running = false

    private val scoped = sortedMapOf<String, Pair<ResourceId, List<String>>>()

    /** Each scope's position: where the client's last life left it, when it kept that, and what has been delivered since. */
    private val watermarks = bookmarks?.load()?.value.orEmpty().mapKeys { it.key.value }.toMutableMap()
    private val seen = SeenIds(timing.seenEventIdsCount)

    private var nextConn = 0
    private val connections = mutableMapOf<Int, Connection>()
    private var live: Int? = null
    private var connecting: Int? = null
    private var reconnectOwed = false
    private val superseded = mutableSetOf<Int>()
    private val lingering = mutableListOf<Pair<Long, List<Int>>>()

    private var failedConnects = 0
    private var refusedToken: String? = null
    private var awaitingCredential = false
    private var refresherAsked = false

    private var retryAt: Pair<Long, Boolean>? = null
    private var debounceAt: Long? = null
    private var lazyAt: Long? = null
    private var degradedAt: Long? = null

    private val origin = clock.markNow()

    private fun now(): Long = origin.elapsedNow().inWholeMilliseconds

    fun takeScope(resource: ResourceId) {
        reports.trySend(ScopeTaken(resource))
    }

    fun letGoOfScope(resource: ResourceId) {
        reports.trySend(ScopeLetGo(resource))
    }

    /** Take up the places kept in `bookmarks`, each for a scope that has none yet. */
    fun keepPlaces(bookmarks: Bookmarks) {
        reports.trySend(PlacesKept(bookmarks))
    }

    /** Close: the state is `closed` from now, and the stream's coroutine ends what it started. */
    fun stop() {
        closed()
        reports.trySend(Stop)
    }

    private fun closed() {
        running = false
        streamState.set(ConnectionState.Closed)
        streamState.end()
        hub.close()
        router.close()
    }

    /** Hold the client's stream until `stop`. */
    fun start(): Job = scope.launch {
        val watching = launch { token.collect { reports.send(TokenChanged) } }
        try {
            while (true) {
                val deadline = nextDeadline()
                val report: Report? = select {
                    reports.onReceive { it }
                    if (deadline != null) onTimeout(maxOf(0, deadline - now())) { null }
                }
                if (report == null) {
                    timers(now())
                    continue
                }
                if (report === Stop) break
                reported(report, now())
            }
        } finally {
            watching.cancel()
            connections.values.forEach { it.job.cancel() }
            connections.clear()
            closed()
        }
    }

    // ── what is reported ─────────────────────────────────────────────────

    private fun reported(report: Report, now: Long) {
        when (report) {
            is Opened -> opened(report.conn, now)
            is Framed -> framed(report.conn, report.id, report.data)
            is Refused -> refused(report.conn, report.error, now)
            is Ended -> ended(report.conn, now)
            is ScopeTaken -> {
                scoped[report.resource.value] = report.resource to RESOURCE_SCOPED_CHANNELS
                // A new scope needs to be live now: additions are gathered for the debounce, and carry any removal waiting with them.
                lazyAt = null
                debounceAt = now + Timings.RECONNECT_DEBOUNCE_MS
            }
            is ScopeLetGo -> {
                // A removal only narrows what is delivered, so it waits: a client that brushes past scopes would otherwise reopen its stream at each.
                if (scoped.remove(report.resource.value) != null && debounceAt == null && lazyAt == null) lazyAt = now + timing.lazyRemoveMs
            }
            TokenChanged -> tokenChanged(now)
            is PlacesKept -> for ((resource, id) in report.bookmarks.load().value) watermarks.putIfAbsent(resource.value, id)
            is Renewed -> scheduleRetry(0, report.keepPrevious, now)
            Stop -> Unit
        }
    }

    private fun currentToken(): String? = token.value?.takeIf { it.isNotEmpty() }

    private fun transition(to: ConnectionState, now: Long) {
        val current = streamState.value
        if (to == current || !current.mayBecome(to)) return
        // A stream that stays down is degraded once it has been reconnecting for the threshold.
        degradedAt = if (to == ConnectionState.Reconnecting) now + Timings.DEGRADED_THRESHOLD_MS else null
        streamState.set(to)
    }

    private fun scheduleRetry(afterMs: Long, keepPrevious: Boolean, now: Long) {
        if (running) retryAt = (now + afterMs) to keepPrevious
    }

    /** Equal-jitter exponential backoff: a wait in [cap/2, cap]. */
    private fun backoffMs(): Long {
        val cap = backoffCapMs(timing.reconnectMs, failedConnects)
        failedConnects += 1
        return equalJitter(cap, random)
    }

    private fun abort(conn: Int) {
        connections.remove(conn)?.job?.cancel()
        superseded.remove(conn)
    }

    // ── connecting ───────────────────────────────────────────────────────

    private fun connect(keepPrevious: Boolean, now: Long) {
        // A transport that carries nothing opens no stream: one held only for the gateway's own operations, or to ask
        // who a token is, makes no request of the bus. Taking a resource's scope gives it something to carry.
        if (global.isEmpty() && scoped.isEmpty()) return
        // A connect with no token cannot succeed, and neither can one that sends again the token the gateway just
        // refused. Neither is attempted: the client waits, with no request, for a different one.
        val token = currentToken()
        if (token == null || token == refusedToken) {
            if (running) {
                // With a stream still live the state stays `open`: only the change of subscription waits for a credential.
                if (live == null) transition(ConnectionState.Unauthenticated, now)
                awaitingCredential = true
                scheduleRetry(timing.reconnectMs, keepPrevious, now)
            }
            return
        }
        refusedToken = null
        awaitingCredential = false

        val previous = connections.keys.toList()
        if (!keepPrevious) {
            // An initial connect, or the recovery of a drop: nothing live is worth keeping.
            previous.forEach(::abort)
            live = null
            lingering.clear()
        }
        // Opening beside a live stream is a handoff, and the state stays `open`. With none, this is `connecting`.
        if (live == null) transition(ConnectionState.Connecting, now)

        val body = BusSubscribeRequest(
            clientId = clientId,
            global = global,
            scoped = scoped.values.map { (resource, channels) -> BusSubscribeRequestScopedItem(scope = resource, channels = channels, lastEventId = watermarks[resource.value]?.value) },
            pendingReplies = router.awaited().ifEmpty { null },
        )
        val conn = nextConn++
        val job = scope.launch { connection(conn, token, wireText(BusSubscribeRequest.serializer(), body)) }
        connections[conn] = Connection(job, token, keepPrevious, if (keepPrevious) previous else emptyList())
        connecting = conn
    }

    /** A changed subscription: hand it to a new stream. The live one is not touched, and the state does not move. */
    private fun reconnect(now: Long) {
        if (!running) return
        if (connecting != null) {
            reconnectOwed = true
            return
        }
        retryAt = null
        connect(true, now)
    }

    /** The connect `conn` made is answered. Opened, it serves the changes asked for meanwhile with one follow-up. */
    private fun settleConnect(conn: Int, opened: Boolean, now: Long) {
        if (connecting != conn) return
        connecting = null
        val owed = reconnectOwed
        reconnectOwed = false
        if (opened && owed && running) reconnect(now)
    }

    private fun opened(conn: Int, now: Long) {
        val connection = connections[conn] ?: return
        if (connection.keepPrevious) {
            // The new stream is established, so the ones it replaces are retired by drain: read for `lingerMs`
            // more, then closed. Closing them now would discard what they have received and not yet delivered.
            val retired = connection.previous.filter { it in connections }
            superseded += retired
            lingering += (now + timing.lingerMs) to retired
        }
        live = conn
        transition(ConnectionState.Open, now)
        failedConnects = 0
        refresherAsked = false
        settleConnect(conn, true, now)
    }

    private fun framed(conn: Int, id: String?, data: String) {
        if (conn !in connections) return
        if (id != null && !seen.remember(id)) return
        val read = when (val line = lineOf(data)) {
            is Line.Allowed -> line.frame
            is Line.Refused -> {
                hub.deliver(Refused(line.refusal), null)
                return
            }
            is Line.Unaddressed -> {
                failures.deliver(TransportError(TransportErrorCode.Error, "the stream carried what is not a frame: ${line.fault.said()}"))
                return
            }
        }
        val channel = read.channel
        var payload = read.payload
        val correlationId = read.correlationId
        val scope = read.scope
        var sentUnder: TraceCarrier? = null
        if (TRACE_FIELD in payload) {
            sentUnder = sentUnder(payload.getValue(TRACE_FIELD))
            payload = JsonObject(payload - TRACE_FIELD)
        }
        val frame = Frame(channel, payload, correlationId, scope, Telemetry.received(channel, scope, sentUnder))
        // Written in the trace the frame is delivered in.
        BusLog.line(ServiceTelemetryLogLinesBusOpsItem.RECV, channel, payload, scope, correlationId, frame.trace)
        // What closing a retired connection at once would have lost.
        if (conn in superseded) BusLog.linger(channel)
        // A scope's position is the last recorded event delivered on it: only an id `lastEventIds` holds in that scope is one.
        // It is kept across the client's lives only once the client's refresher has taken the event, which the place
        // delivered with the frame lets it note.
        val place = if (id != null && scope != null && isPlace(scope, id)) Place(scope, id) else null
        place?.let { watermarks[it.scope.value] = PersistedEventId(it.eventId) }
        hub.deliver(frame, place)
    }

    private fun refused(conn: Int, error: TransportError, now: Long) {
        val connection = connections.remove(conn) ?: return
        settleConnect(conn, false, now)
        // A refused connect is a request the gateway refused, reported as one. A connect that got no answer is a state.
        failures.deliver(error)
        val wasSuperseded = superseded.remove(conn)
        if (error.reason == TransportErrorCode.Unauthorized && running && !wasSuperseded) {
            // Its credential was refused. This token is not sent again: the client waits for a different one, and
            // asks its refresher for one once per outage.
            refusedToken = connection.token
            failedConnects = 0
            if (live == null) transition(ConnectionState.Unauthenticated, now)
            val ask = refresher
            if (ask != null && !refresherAsked) {
                refresherAsked = true
                scope.launch {
                    try {
                        ask.refresh(connection.token)
                    } catch (_: XynologError) {
                        // It fed the token what it could.
                    }
                    reports.send(Renewed(connection.keepPrevious))
                }
            } else {
                awaitingCredential = true
                scheduleRetry(timing.reconnectMs, connection.keepPrevious, now)
            }
            return
        }
        droppedOrFailed(conn, wasSuperseded, error.retryAfterMs ?: 0, now)
    }

    private fun ended(conn: Int, now: Long) {
        connections.remove(conn) ?: return
        settleConnect(conn, false, now)
        droppedOrFailed(conn, superseded.remove(conn), 0, now)
    }

    /** A stream ended, or a connect failed. A superseded connection ending is expected and restarts nothing. */
    private fun droppedOrFailed(conn: Int, wasSuperseded: Boolean, statedWaitMs: Long, now: Long) {
        if (!running || wasSuperseded) return
        if (live != null && live != conn) {
            // A handoff that could not open. The stream it was to replace is still live: tried again on the backoff.
            scheduleRetry(maxOf(backoffMs(), statedWaitMs), true, now)
            return
        }
        // A drop.
        live = null
        transition(ConnectionState.Reconnecting, now)
        if (connecting != null) {
            // A handoff's connect is in flight: it is the recovery now, and comes back here if it fails.
            transition(ConnectionState.Connecting, now)
            return
        }
        scheduleRetry(maxOf(backoffMs(), statedWaitMs), false, now)
    }

    private fun tokenChanged(now: Long) {
        if (!running) {
            // The stream starts when there is a token to open it with.
            if (streamState.value == ConnectionState.Initial && currentToken() != null) {
                running = true
                connect(false, now)
            }
            return
        }
        // A client waiting for a credential tries at once.
        val waiting = retryAt
        if (awaitingCredential && waiting != null) retryAt = now to waiting.second
    }

    // ── time ─────────────────────────────────────────────────────────────

    private fun nextDeadline(): Long? = listOfNotNull(retryAt?.first, debounceAt, lazyAt, degradedAt, lingering.minOfOrNull { it.first }).minOrNull()

    private fun timers(now: Long) {
        degradedAt?.let { at ->
            if (at <= now) {
                degradedAt = null
                if (streamState.value == ConnectionState.Reconnecting) streamState.set(ConnectionState.Degraded)
            }
        }
        val over = lingering.filter { it.first <= now }
        lingering.removeAll(over)
        over.forEach { (_, conns) -> conns.forEach(::abort) }
        val debounced = debounceAt?.let { it <= now } == true
        val lazy = lazyAt?.let { it <= now } == true
        if (debounced || lazy) {
            debounceAt = null
            lazyAt = null
            reconnect(now)
        }
        retryAt?.let { (at, keepPrevious) ->
            if (at <= now) {
                retryAt = null
                if (running) connect(keepPrevious, now)
            }
        }
    }

    // ── one connection ───────────────────────────────────────────────────

    /** One connection: the subscribe request, and every event its stream carries, reported in order. */
    private suspend fun connection(conn: Int, token: String, body: String) {
        try {
            val request = Request.Builder().url("$baseUrl${SUBSCRIBE_TO_BUS.path}")
                .method(SUBSCRIBE_TO_BUS.method, body.toByteArray().toRequestBody())
                .header("Authorization", "Bearer $token")
                .header("Content-Type", SUBSCRIBE_TO_BUS_SENDS)
                .header("Accept", SUBSCRIBE_TO_BUS_ANSWERS)
                .build()
            val response = withTimeoutOrNull(timing.streamOpenTimeoutMs) { http.arriving(request, streamed = true) }
            if (response == null) {
                // No answer by the deadline: the stream's end, as no answer at all is.
                reports.send(Ended(conn))
                return
            }
            val status = response.status
            if (status !in 200..299) {
                // A refusal's body is read within the request deadline, as any other answer is: one not read by then says nothing.
                val read = try {
                    withTimeoutOrNull(timing.httpRequestTimeoutMs) { response.bytes() }
                } catch (_: IOException) {
                    null
                }
                val stated = retryAfterMs(response.header(RESPONSE_HEADER_RETRY_AFTER))
                val message = when (val words = said(read)) {
                    null -> "SSE connect failed: $status"
                    else -> "SSE connect failed: $status: $words"
                }
                reports.send(Refused(conn, refusal(message, status, read, stated)))
                return
            }
            response.use { stream ->
                reports.send(Opened(conn))
                val parser = SseParser()
                while (true) {
                    val piece = stream.piece() ?: break
                    for (event in parser.feed(piece)) {
                        if (event.event == BusEventMessageEvent.BusEvent.value && event.data.isNotEmpty()) reports.send(Framed(conn, event.id, event.data))
                    }
                }
            }
        } catch (cancelled: CancellationException) {
            throw cancelled
        } catch (_: IOException) {
            // No answer, or a stream that broke: a state, reported as the stream's end.
        }
        reports.send(Ended(conn))
    }
}

/** What a `bus-event` line carried, read as a frame. */
internal sealed interface Line {
    /** A frame BusFrame allows. */
    data class Allowed(val frame: BusFrame) : Line

    /** A frame BusFrame does not allow that names its readers, whose refusal is told to them in its place. */
    data class Refused(val refusal: FrameRefusal) : Line

    /** What names no reader, told to the failure report by its first fault. */
    data class Unaddressed(val fault: Fault) : Line
}

/**
 * `data` read as a frame, held to BusFrame by the table: a frame carries what
 * BusFrame names, and nothing more. A frame BusFrame allows whose payload holds
 * a number no double holds is refused for that number, `malformed`. A frame
 * BusFrame does not allow names its readers when its `channel` is a text of at
 * least one character and it carries no `scope` or one that is a resource's
 * id, whatever its first fault. A refusal carries the payload as it came, or
 * none of a payload holding a number no double holds, which nobody can be
 * given as it came. A line that is no JSON as [lineJsonOf] reads it, one
 * holding a bare word anywhere or a raw control character in a string among
 * them, names no reader, and is itself `malformed`.
 */
internal fun lineOf(data: String): Line {
    val element = try {
        lineJsonOf(data)
    } catch (_: IllegalArgumentException) {
        return Line.Unaddressed(UNDECODED)
    }
    val stated = element as? JsonObject
    val payload = stated?.get(BUS_FRAME_PAYLOAD)
    val pastDouble = payload?.let { pastDouble(it, BUS_FRAME_PAYLOAD) }
    val fault = faultOf(BusFrame.serializer().descriptor, element)
        ?: pastDouble?.let { Fault(it, FrameRefusalReason.Malformed) }
        ?: try {
            return Line.Allowed(wireJson.decodeFromJsonElement(BusFrame.serializer(), element))
        } catch (_: IllegalArgumentException) {
            UNDECODED
        }
    if (stated == null) return Line.Unaddressed(fault)
    val channel = (stated[BUS_FRAME_CHANNEL] as? JsonPrimitive)?.takeIf { it.isString && it.content.isNotEmpty() }?.content ?: return Line.Unaddressed(fault)
    val scope = when (val held = stated[BUS_FRAME_SCOPE]) {
        null -> null
        else -> (held as? JsonPrimitive)?.takeIf { it.isString }?.let { ResourceId.parse(it.content) } ?: return Line.Unaddressed(fault)
    }
    return Line.Refused(FrameRefusal(channel = channel, member = fault.member, reason = fault.reason, payload = payload.takeIf { pastDouble == null }, scope = scope, correlationId = correlationIdOf(channel, stated[BUS_FRAME_CORRELATION_ID])))
}

/**
 * The way from the frame to the first number `value` holds, in the order the
 * line holds them, whose text rounds past the greatest finite double to an
 * infinity, which no SDK can hold (I-JSON, RFC 7493 § 2.2): `way` and the
 * names of the members it is within, joined by dots, an array adding no step.
 * None when `value` holds no such number.
 */
private fun pastDouble(value: JsonElement, way: String): String? = when (value) {
    is JsonObject -> value.entries.firstNotNullOfOrNull { (name, member) -> pastDouble(member, "$way.$name") }
    is JsonArray -> value.firstNotNullOfOrNull { pastDouble(it, way) }
    is JsonPrimitive -> way.takeIf { isPastDouble(value) }
}

/** The correlation id a frame on `channel` carries as `held`, when BusFrame allows it, whatever the frame's other faults. */
private fun correlationIdOf(channel: String, held: JsonElement?): String? {
    if (held == null) return null
    val alone = JsonObject(mapOf(BUS_FRAME_CHANNEL to JsonPrimitive(channel), BUS_FRAME_PAYLOAD to JsonObject(emptyMap()), BUS_FRAME_CORRELATION_ID to held))
    if (faultOf(BusFrame.serializer().descriptor, alone) != null) return null
    return held.jsonPrimitive.content
}

/** The trace a frame's payload says it was sent under: none, where the table refuses what it carries as one. */
private fun sentUnder(carried: JsonElement): TraceCarrier? {
    val asRead = readOf(TraceCarrier.serializer().descriptor, carried)
    if (asRead.fault != null) return null
    return try {
        wireJson.decodeFromJsonElement(TraceCarrier.serializer(), asRead.value)
    } catch (_: IllegalArgumentException) {
        null
    }
}
