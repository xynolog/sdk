@file:OptIn(kotlin.ExperimentalStdlibApi::class, kotlinx.coroutines.ExperimentalForInheritanceCoroutinesApi::class)

package xynolog.bus

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.FlowCollector
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.future.await
import kotlinx.coroutines.jdk9.asPublisher
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import kotlinx.serialization.KSerializer
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonObject
import xynolog.ClientTiming
import xynolog.channels.Channel
import xynolog.channels.ScopedChannel
import xynolog.channels.USER_FIELD
import xynolog.errors.BusRequestError
import xynolog.errors.BusRequestErrorCode
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.errors.XynologError
import xynolog.identifiers.ResourceId
import xynolog.identifiers.UserId
import xynolog.telemetry.continuing
import xynolog.telemetry.futureOf
import xynolog.transport.Carried
import xynolog.transport.Events
import xynolog.transport.Frame
import xynolog.transport.Heard
import xynolog.transport.Refused
import xynolog.transport.ResourceHold
import xynolog.transport.Transport
import xynolog.transport.scope
import xynolog.types.CommandError
import xynolog.types.ConnectionState
import xynolog.types.Delivered
import xynolog.types.Fault
import xynolog.types.FrameRefusal
import xynolog.types.wireJson
import java.util.UUID
import java.util.concurrent.CompletableFuture
import java.util.concurrent.CompletionStage
import java.util.concurrent.Flow.Publisher
import java.util.function.Function
import kotlin.coroutines.CoroutineContext
import kotlin.coroutines.cancellation.CancellationException
import kotlin.time.TimeSource

/** The type of every event of the record. */
public val PERSISTED_EVENT_TYPES: List<String> = xynolog.channels.PERSISTED

/**
 * The result and failure channels of `operations`, each once: what a process
 * that awaits only those operations names as its transport's channels, so it
 * hears its replies and nothing else.
 */
public fun replyChannelsFor(vararg operations: Operation<*, *, *>): List<String> =
    operations.flatMap { listOf(it.result.name, it.failure.name) }.distinct()

/**
 * A payload as its channel types it, held to the table before it is decoded.
 * What the gateway stamps on a payload (a member whose name begins `_`) is the
 * bus's, not the payload's: one the channel's payload does not declare is left
 * out before the payload is read, and so is a member that holds a text none of
 * those its shape recognizes (a failure's code a later peer may send). Throws
 * `TransportError` (`error`) for a payload that is not that channel's, saying
 * its first fault in every SDK's words.
 */
public fun <P> decoded(channel: Channel<P>, payload: JsonObject): P = decode(channel.name, channel.payload, channel.stamps, payload)

/** `decoded`, for a channel a resource's scope carries. */
public fun <P> decoded(channel: ScopedChannel<P>, payload: JsonObject): P = decode(channel.name, channel.payload, channel.stamps, payload)

/** `payload` without what the gateway stamped on it that `stamps` does not declare. */
private fun declared(stamps: Set<String>, payload: JsonObject): JsonObject = JsonObject(payload.filterKeys { !it.startsWith("_") || it in stamps })

/**
 * `payload` read as a value of `serializer`'s type: without what the gateway
 * stamped on it that `stamps` does not declare, read by the table (a member
 * that holds a text none of those its shape recognizes left out), and decoded
 * when the table finds no fault. What `read` makes of the value, or what
 * `refused` makes of its first fault.
 */
private inline fun <P, R> reading(serializer: KSerializer<P>, stamps: Set<String>, payload: JsonObject, read: (P) -> R, refused: (Fault) -> R): R {
    val asRead = readOf(serializer.descriptor, declared(stamps, payload))
    val fault = asRead.fault ?: try {
        return read(wireJson.decodeFromJsonElement(serializer, asRead.value))
    } catch (_: IllegalArgumentException) {
        UNDECODED
    }
    return refused(fault)
}

private fun <P> decode(channel: String, serializer: KSerializer<P>, stamps: Set<String>, payload: JsonObject): P =
    reading(serializer, stamps, payload, { it }) { throw TransportError(TransportErrorCode.Error, notTheChannels(channel, it)) }

private fun <P> encoded(channel: Channel<P>, payload: P): JsonObject = wireJson.encodeToJsonElement(channel.payload, payload).jsonObject

/** What is said of a payload on `channel` that has `fault`, in every SDK's words. */
private fun notTheChannels(channel: String, fault: Fault): String = "a payload on $channel is not that channel's: ${fault.said()}"

/** What is said of a frame refused in place of one on its channel, in every SDK's words. */
private fun refusedAs(refusal: FrameRefusal): String = "a frame on ${refusal.channel} is not that channel's: ${Fault(refusal.member, refusal.reason).said()}"

/**
 * Send `payload` as the request of `operation`, and wait for its reply, all
 * within `timeoutMs` of the call, measured by `clock`: the payload of the
 * reply on the operation's result channel. The deadline covers the wait for
 * the stream to open, the emit with its retries and the waits between them,
 * and the wait for the reply; when it falls due, what is still in flight is
 * given up. For what relays requests it does not read; `Bus.request` types
 * them.
 * Throws `BusRequestError` when it is answered with a failure, when no reply
 * comes in time, when the transport is closed, and when its stream does not
 * carry the operation's replies; and `TransportError` when the emit itself is
 * refused, at once when its reply is, and when the failure it is answered
 * with is not its channel's.
 */
public suspend fun request(
    transport: Transport,
    operation: Operation<*, *, *>,
    payload: JsonObject,
    timeoutMs: Long,
    clock: TimeSource = TimeSource.Monotonic,
): JsonObject = resultOf(transport, operation, payload, timeoutMs, clock).payload

/** `request`, for Java, on `context`. */
@JvmOverloads
public fun requestFuture(
    transport: Transport,
    operation: Operation<*, *, *>,
    payload: JsonObject,
    timeoutMs: Long,
    context: CoroutineContext = Dispatchers.Default,
    clock: TimeSource = TimeSource.Monotonic,
): CompletableFuture<JsonObject> = CoroutineScope(context).futureOf { request(transport, operation, payload, timeoutMs, clock) }

/**
 * A request of the bus, as far as the frame that answers it on its
 * operation's result channel; a failure is the request's error. Its one
 * deadline is taken at the call and measured by `clock`, and covers all of
 * it: it is not sent before its reply can arrive, so it waits, inside the
 * deadline, for the stream to be open; its reply is tracked before it is
 * emitted; and the emit, its retries and the waits between them are inside
 * the deadline too, and are given up when it falls due. Cancelled, it
 * reports nothing more, and a reply that comes anyway settles nothing.
 */
internal suspend fun resultOf(transport: Transport, operation: Operation<*, *, *>, payload: JsonObject, timeoutMs: Long, clock: TimeSource): Frame {
    val asked = operation.request.name
    val result = operation.result.name
    val failure = operation.failure.name
    for (channel in listOf(result, failure)) {
        if (!transport.isSubscribed(channel)) {
            throw BusRequestError(
                BusRequestErrorCode.Unsubscribed,
                "Transport is not subscribed to reply channel $channel: a reply to $asked can never arrive. Add this operation's reply channels to the transport's channels.",
            )
        }
    }
    val began = clock.markNow()
    fun left(): Long = maxOf(0, timeoutMs - began.elapsedNow().inWholeMilliseconds)
    fun timedOut() = BusRequestError(BusRequestErrorCode.Timeout, "Bus request timed out after ${timeoutMs}ms on $result")

    val state = withTimeoutOrNull(left()) { transport.state.first { it == ConnectionState.Open || it == ConnectionState.Closed } } ?: throw timedOut()
    if (state != ConnectionState.Open) throw BusRequestError(BusRequestErrorCode.Closed, "Bus closed before emit on $asked")

    val correlationId = UUID.randomUUID().toString()
    transport.trackReply(correlationId, listOf(result, failure)).use { pending ->
        val came = withTimeoutOrNull(left()) {
            transport.emit(asked, payload, correlationId = correlationId)
            listOf(pending.frame())
        } ?: throw timedOut()
        when (val reply = came.single() ?: throw BusRequestError(BusRequestErrorCode.Closed, "Bus closed before a reply on $result")) {
            is Refused -> throw TransportError(TransportErrorCode.Error, refusedAs(reply.refusal))
            is Frame -> {
                if (reply.channel == result) return reply
                throw answered(operation.failure, reply.payload)
            }
        }
    }
}

/**
 * The failure a request was answered with on `channel`, its operation's
 * failure channel. It is read as its channel's reader reads it, and held to
 * its channel's shape, as a result is: one with a fault is refused, naming the
 * fault. One the shape passes is the request's `BusRequestError`, in its own
 * words, under the code its own code becomes, carrying the failure as read: a
 * code none of those CommandError recognizes is read as absent, and the
 * failure is the unrecognized one.
 */
private fun answered(channel: Channel<*>, failure: JsonObject): XynologError {
    val asRead = readOf(channel.payload.descriptor, declared(channel.stamps, failure))
    // Every failure channel's payload is a CommandError, or one the spec composes of it.
    val fault = asRead.fault ?: return asRead.value.jsonObject.let { read -> BusRequestError.answered(wireJson.decodeFromJsonElement(CommandError.serializer(), read).message, read) }
    return TransportError(TransportErrorCode.Error, notTheChannels(channel.name, fault))
}

/**
 * `error` as a payload of `operation`'s failure channel, beside each member
 * the failure names as `request` states it: null when `request` does not
 * state one, or states one as the failure's schema does not allow it.
 */
private fun <F> failureOf(operation: Operation<*, *, F>, request: JsonElement?, error: CommandError): F? {
    val named = operation.failureNames.associateWith { name -> (request as? JsonObject)?.get(name) ?: return null }
    val failure = JsonObject(wireJson.encodeToJsonElement(CommandError.serializer(), error).jsonObject + named)
    return reading(operation.failure.payload, operation.failure.stamps, failure, { it }) { null }
}

/**
 * What a handler of `Bus.answer` throws to fail with `error`: it is sent on
 * the operation's failure channel as it is.
 */
public class CommandFailure(
    /** The failure, as the wire carries it. */
    public val error: CommandError,
) : Exception(error.message)

private fun <P> delivered(frame: Frame, payload: P): Heard.Delivered<P> =
    Heard.Delivered(
        Delivered(
            payload = payload,
            correlationId = frame.correlationId,
            scope = frame.scope,
            userId = ((frame.payload[USER_FIELD] as? JsonPrimitive)?.takeIf { it.isString })?.content?.let { UserId.parse(it) },
            trace = frame.trace,
        ),
    )

/** The way from a frame to the member of its payload whose way from the payload is `member`. */
private fun inPayload(member: String): String = if (member.isEmpty()) "payload" else "payload.$member"

/**
 * What a typed read of `channel` gives for `carried`, one thing its transport
 * carried: a frame, its payload decoded, or the refusal of one whose payload
 * is not the channel's; and a frame the transport refused, its refusal as it
 * came. A program that reads several channels as one stream, in the order
 * they were delivered, reads each frame as its channel's with it. Throws
 * `TransportError` (`Error`) for what was carried on another channel: a typed
 * read of `channel` is never given it.
 */
public fun <P> heard(channel: Channel<P>, carried: Carried): Heard<P> {
    if (carried.channel != channel.name) {
        throw TransportError(TransportErrorCode.Error, "a frame on ${carried.channel} read as one on ${channel.name}")
    }
    return heard(channel.payload, channel.stamps, carried)
}

/** `heard`, of a payload read as `payload` whatever channel carried it: a refusal names the channel it came on. */
internal fun <P> heard(payload: KSerializer<P>, stamps: Set<String>, carried: Carried): Heard<P> {
    val frame = when (carried) {
        is Frame -> carried
        is Refused -> return carried
    }
    return reading<P, Heard<P>>(payload, stamps, frame.payload, { delivered(frame, it) }) { fault ->
        Refused(FrameRefusal(channel = frame.channel, member = inPayload(fault.member), reason = fault.reason, payload = frame.payload, scope = frame.scope, correlationId = frame.correlationId))
    }
}

/**
 * One channel's frames from now on, each with its payload decoded: read by
 * one collector, once. A frame refused, by the transport or because its
 * payload is not the channel's, is told the reader in its place, as a
 * `Refused`, and the frames after it follow. Read for a resource, it
 * gives that resource's frames and no other's, and holds that resource's
 * scope until it is closed or its reading ends. Java reads it as a
 * `java.util.concurrent.Flow.Publisher`.
 */
public class Typed<P> internal constructor(
    private val payload: KSerializer<P>,
    private val stamps: Set<String>,
    private val frames: Events<Carried>,
    private val resource: ResourceId?,
    private val hold: ResourceHold?,
) : Flow<Heard<P>>,
    AutoCloseable {
    override suspend fun collect(collector: FlowCollector<Heard<P>>) {
        try {
            frames.collect { carried ->
                // A stream carries every scope it holds on the one channel, and another reader may hold another resource's.
                if (resource != null && carried.scope != resource) return@collect
                collector.emit(heard(payload, stamps, carried))
            }
        } finally {
            close()
        }
    }

    /** The same frames, for Java. */
    public fun asPublisher(): Publisher<Heard<P>> = asFlow().asPublisher()

    private fun asFlow(): Flow<Heard<P>> = this

    /** Stop listening, and let go of the scope it held. */
    override fun close() {
        frames.close()
        hold?.close()
    }
}

/**
 * The bus over a transport, typed by channel: a channel is one of `Channels`'
 * constants, and a payload is that channel's own, so the compiler refuses a
 * wrong payload for a channel, gives a frame its payload's type, and gives a
 * request its operation's reply. A client hands it out as `wire`.
 *
 * A caller abandons a request by cancelling the coroutine that awaits it, or
 * from Java the future: what was sent stays sent, the reply stops being
 * tracked, and one that comes anyway reaches nobody. Cancelled while it waits
 * for the stream, it sends nothing. A request's deadline, unless the call
 * states its own, is `timing`'s `busRequestTimeoutMs`, and is measured by
 * `clock`; a future runs on `context`, under the job `context` has when it
 * has one.
 */
public class Bus @JvmOverloads constructor(
    private val transport: Transport,
    private val timing: ClientTiming,
    context: CoroutineContext = Dispatchers.Default,
    private val clock: TimeSource = TimeSource.Monotonic,
) {
    private val scope = CoroutineScope(context + SupervisorJob(context[Job]))

    /** Send one frame on `channel`: how many subscribers the gateway reached, or null when it kept no count. */
    public suspend fun <P> emit(channel: Channel<P>, payload: P, scope: ResourceId? = null, correlationId: String? = null): Long? =
        transport.emit(channel.name, encoded(channel, payload), scope, correlationId)

    /** `emit`, for Java. */
    @JvmExposeBoxed
    public fun <P> emitFuture(channel: Channel<P>, payload: P, scope: ResourceId?, correlationId: String?): CompletableFuture<Long?> =
        this.scope.futureOf { emit(channel, payload, scope, correlationId) }

    /** The frames delivered on `channel` from now on. Throws `BusRequestError` (`bus.unsubscribed`) for a channel this transport can never deliver. */
    public fun <P> frames(channel: Channel<P>): Typed<P> =
        Typed(channel.payload, channel.stamps, transport.frames(channel.name), null, null)

    /** The frames delivered on `channel` for `resource` from now on: the read holds that resource's scope until it is closed or its reading ends. */
    @JvmExposeBoxed
    public fun <P> frames(channel: ScopedChannel<P>, resource: ResourceId): Typed<P> {
        val frames = transport.frames(channel.name)
        return Typed(channel.payload, channel.stamps, frames, resource, transport.subscribeToResource(resource))
    }

    /**
     * Send `payload` as the request of `operation`, and wait for its result,
     * all within `timeoutMs` of the call, the bus's own deadline when the call
     * states none. Throws as the free `request` does, and `TransportError`
     * when the result that came is not the operation's.
     */
    public suspend fun <Q, R, F> request(operation: Operation<Q, R, F>, payload: Q, timeoutMs: Long = timing.busRequestTimeoutMs): R =
        decoded(operation.result, resultOf(transport, operation, encoded(operation.request, payload), timeoutMs, clock).payload)

    /** `request`, for Java. */
    @JvmOverloads
    public fun <Q, R, F> requestFuture(operation: Operation<Q, R, F>, payload: Q, timeoutMs: Long = timing.busRequestTimeoutMs): CompletableFuture<R> =
        scope.futureOf { request(operation, payload, timeoutMs) }

    /**
     * Answer one request of `operation`, as a read of its request channel
     * gives it (`frames`, or `heard` for a stream of several channels), under
     * the request's correlation id, or none when it carried none.
     *
     * A request delivered as its channel's is handed to `handle`, in the trace
     * it was delivered in. What `handle` answers with is sent on the
     * operation's result channel. A `CommandFailure` it throws is sent on the
     * failure channel as its `error` is; any other exception as a
     * `CommandError` whose `message` is that exception's, and nothing else of
     * it. Cancelled, it sends nothing. A failure states again, beside the
     * error, each member the operation's `failureNames` names, as the request
     * states it.
     *
     * A refusal in its place is never handed to `handle`. It is answered on
     * the failure channel, saying `a frame on <channel> is not that
     * channel's:` and its first fault, beside each member the failure names as
     * the refused payload states it, when it carries a correlation id and the
     * refused payload states each as the failure allows it. Otherwise nobody
     * can be told, and it is not answered. Throws what the send of the answer
     * throws, a refusal's answer included.
     */
    public suspend fun <Q, R, F> answer(operation: Operation<Q, R, F>, asked: Heard<Q>, handle: suspend (Delivered<Q>) -> R) {
        when (asked) {
            is Refused -> {
                val correlationId = asked.refusal.correlationId ?: return
                val failure = failureOf(operation, asked.refusal.payload, CommandError(message = refusedAs(asked.refusal))) ?: return
                emit(operation.failure, failure, correlationId = correlationId)
            }
            is Heard.Delivered -> withContext(continuing(asked.frame.trace)) {
                val request = asked.frame
                val answered = try {
                    handle(request)
                } catch (cancelled: CancellationException) {
                    throw cancelled
                } catch (failure: CommandFailure) {
                    return@withContext failed(operation, request, failure.error)
                } catch (raised: Exception) {
                    return@withContext failed(operation, request, CommandError(message = raised.message.orEmpty()))
                }
                emit(operation.result, answered, correlationId = request.correlationId)
            }
        }
    }

    /** Send `said` as `operation`'s failure of `request`, beside each member the failure names as the request states it. */
    private suspend fun <Q, F> failed(operation: Operation<Q, *, F>, request: Delivered<Q>, said: CommandError) {
        val failure = failureOf(operation, encoded(operation.request, request.payload), said)
            ?: error("${operation.failure.name} names what ${operation.request.name} does not state as it allows")
        emit(operation.failure, failure, correlationId = request.correlationId)
    }

    /** `answer`, for Java: `handle` answers as the stage it returns completes, or fails as it fails. */
    public fun <Q, R, F> answerFuture(operation: Operation<Q, R, F>, asked: Heard<Q>, handle: Function<Delivered<Q>, CompletionStage<R>>): CompletableFuture<Unit> =
        scope.futureOf { answer(operation, asked) { handle.apply(it).await() } }
}
