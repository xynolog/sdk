package xynolog.http

import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.flow.transformWhile
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlinx.coroutines.withTimeoutOrNull
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.contentOrNull
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertInstanceOf
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.ClientTiming
import xynolog.PROTOCOL
import xynolog.TransportTiming
import xynolog.bus.Bus
import xynolog.bus.UNDECODED
import xynolog.bus.said
import xynolog.channels.Channel
import xynolog.channels.Channels
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.errors.XynologError
import xynolog.frame
import xynolog.protocoldata.BusFrameCasesBusFrame
import xynolog.protocoldata.BusFrameCasesCasesItem
import xynolog.protocoldata.BusFrameCasesDelivered
import xynolog.protocoldata.BusFrameCasesFrameRefusalReason
import xynolog.protocoldata.BusFrameCasesFrameRefused
import xynolog.protocoldata.BusFrameCasesLineRefused
import xynolog.protocoldata.BusFrameCasesPayload
import xynolog.protocoldata.BusFrameCasesRequest
import xynolog.protocoldata.BusFrameCasesTold
import xynolog.protocoldata.ProtocolData
import xynolog.transport.Carried
import xynolog.transport.Frame
import xynolog.transport.Heard
import xynolog.transport.Refused
import xynolog.types.BeckonFocusEvent
import xynolog.types.Fault
import xynolog.types.FrameRefusalReason
import xynolog.types.lineJsonOf
import xynolog.types.wireJson

/** The channel every case told to its readers is on but a request's and a number's no double holds, read here by type. */
private val READ = Channels.BECKON_FOCUS

/** The replies a request's case awaits, of `browse:resource-requested`, which a case told to its readers may be on too, read here by type. */
private val REPLIES: List<Channel<*>> = listOf(Channels.BROWSE_RESOURCE_RESULT, Channels.BROWSE_RESOURCE_FAILED)

/** The channels a delivered case's payload is read on by type: `beckon:focus`, and the failures whose code the table reads. */
private val READ_BY_TYPE: List<Channel<*>> = listOf(READ, Channels.BROWSE_RESOURCE_FAILED, Channels.GATHER_FAILED)

/** The correlation id a request's case names the request awaiting its reply by. */
private const val AWAITED = "c-1"

/** A line that names no channel: what the failure report is told after each case's line. */
private const val NAMES_NO_CHANNEL = "{"

/** The frame each case's line is followed by, read cleanly. */
private val AFTER = """{"channel": "${READ.name}", "payload": {"resourceId": "after"}}"""

private fun isAfter(heard: Heard<BeckonFocusEvent>): Boolean = heard is Heard.Delivered && heard.frame.payload.resourceId.value == "after"

private fun isTheFrameAfter(carried: Carried): Boolean = carried is Frame && carried.payload["resourceId"] == JsonPrimitive("after")

/** The members of a line a case states as `data`, read as the stream reads it: none for a line that is no JSON object. */
private fun membersOf(data: String): JsonObject? =
    try {
        lineJsonOf(data) as? JsonObject
    } catch (_: IllegalArgumentException) {
        null
    }

private val cases: List<BusFrameCasesCasesItem> = ProtocolData.busFrameCases(PROTOCOL).cases

/** The channel `members` names, where it names one as text. */
private fun channelOf(members: JsonObject?): String? = (members?.get("channel") as? JsonPrimitive)?.takeIf { it.isString }?.content

/** Each channel the table's frames and lines name, once: the channels the transport subscribes to. */
private val CHANNELS: List<String> = cases
    .mapNotNull { case ->
        when (case) {
            is BusFrameCasesCasesItem.Delivered -> case.value.frame.channel
            is BusFrameCasesCasesItem.FrameRefused -> channelOf(case.value.frame as? JsonObject)
            is BusFrameCasesCasesItem.LineRefused -> channelOf(membersOf(case.value.data))
        }
    }
    .distinct()

/** `reason`, as the SDK states a refusal's reason. */
private fun reasonOf(reason: BusFrameCasesFrameRefusalReason): FrameRefusalReason = wireJson.decodeFromJsonElement(FrameRefusalReason.serializer(), JsonPrimitive(reason.value))

/** What a refused line's case says its refusal carries, as a refused frame's case says it. */
private fun payloadOf(case: BusFrameCasesLineRefused): BusFrameCasesPayload = wireJson.decodeFromJsonElement(BusFrameCasesPayload.serializer(), JsonPrimitive(case.payload))

/** `frame`, as the table states it, in JSON. */
private fun json(frame: BusFrameCasesBusFrame): JsonObject = wireJson.encodeToJsonElement(BusFrameCasesBusFrame.serializer(), frame).jsonObject

/** What the failure report is told of a line with `fault`. */
private fun told(fault: Fault) = Triple(TransportErrorCode.Error, null, "the stream carried what is not a frame: ${fault.said()}")

/** What `failure` says, as `told` states it. */
private fun said(failure: XynologError) = assertInstanceOf(TransportError::class.java, failure).let { Triple(it.reason, it.status, it.message) }

/** What came, up to the first that `last` holds of, and without it. */
private suspend fun <T> Flow<T>.before(last: (T) -> Boolean): List<T> =
    withTimeout(5_000) {
        transformWhile {
            emit(it)
            !last(it)
        }.toList()
    }.dropLast(1)

/** `frame` as the wire states one. */
private fun written(frame: Frame): JsonObject = JsonObject(
    buildMap {
        put("channel", JsonPrimitive(frame.channel))
        put("payload", frame.payload)
        frame.correlationId?.let { put("correlationId", JsonPrimitive(it)) }
        frame.scope?.let { put("scope", JsonPrimitive(it.value)) }
    },
)

/** A typed read of `channel`, begun now: the payload it reads of the first frame, as the wire states one. */
private fun <P> typedRead(transport: HttpTransport, channel: Channel<P>): suspend () -> JsonElement {
    val typed = Bus(transport, ClientTiming()).frames(channel)
    return {
        when (val heard = withTimeout(5_000) { typed.first() }) {
            is Heard.Delivered -> wireJson.encodeToJsonElement(channel.payload, heard.frame.payload)
            is Refused -> throw AssertionError("its typed reader refused it: $heard")
        }
    }
}

/** A transport over a stand-in gateway, its stream open, for `read`. */
private fun carrying(read: suspend (StreamGateway, HttpTransport) -> Unit) = runBlocking {
    StreamGateway().use { gateway ->
        HttpTransport(gateway.origin, MutableStateFlow("t"), CHANNELS, TransportTiming()).use { transport ->
            withTimeout(5_000) { while (gateway.subscriptions.isEmpty()) delay(5) }
            read(gateway, transport)
        }
    }
}

/**
 * The stream's reader, held to protocol/specs/src/bus/frame-cases.json: the
 * table every SDK's stream reader runs. Each case's line is carried on a
 * stand-in gateway's stream, followed by a line that names no channel and a
 * frame of `beckon:focus` read cleanly. What the transport delivers, what a
 * typed read of the case's channel is given (of a delivered frame, the
 * payload it reads), what the failure report is
 * told before that line, and what becomes of a request awaiting the case's
 * reply are each held to the case; the frame's coming shows the stream went
 * on.
 */
class FrameCasesTest {
    private val delivered: List<BusFrameCasesDelivered> = cases.filterIsInstance<BusFrameCasesCasesItem.Delivered>().map { it.value }

    private val framesRefused: List<BusFrameCasesFrameRefused> = cases.filterIsInstance<BusFrameCasesCasesItem.FrameRefused>().map { it.value }

    private val linesRefused: List<BusFrameCasesLineRefused> = cases.filterIsInstance<BusFrameCasesCasesItem.LineRefused>().map { it.value }

    @Test
    fun theTableHasAFrameOfEachKind() {
        assertTrue(delivered.isNotEmpty())
        assertEquals(BusFrameCasesFrameRefusalReason.entries.toSet(), (framesRefused.map { it.reason } + linesRefused.map { it.reason }).toSet())
        assertEquals(BusFrameCasesTold.entries.toSet(), (framesRefused.map { it.told } + linesRefused.map { it.told }).toSet())
        assertEquals(BusFrameCasesRequest.entries.toSet(), (framesRefused.mapNotNull { it.request } + linesRefused.mapNotNull { it.request }).toSet())
        assertEquals(BusFrameCasesPayload.entries.toSet(), (framesRefused.map { it.payload } + linesRefused.map(::payloadOf)).toSet())
    }

    @TestFactory
    fun aFrameBusFrameAllowsIsDeliveredAsItStatesItAndReadByTypeAsTheTableStates(): List<DynamicTest> = delivered.map { case ->
        DynamicTest.dynamicTest(case.why) {
            val stated = json(case.frame)
            val channel = case.frame.channel
            val byType = READ_BY_TYPE.singleOrNull { it.name == channel }
            val read = case.read
            assertTrue(read == null || byType != null, "the case states what a typed reader reads of $channel, which this runner reads by no type")
            carrying { gateway, transport ->
                val frames = transport.frames(channel)
                val typed = byType?.let { typedRead(transport, it) }
                val failures = transport.failures()
                gateway.send("e-1", stated.toString())
                gateway.send("e-2", NAMES_NO_CHANNEL)
                val frame = withTimeout(5_000) { frames.firstOf(1) }.single().frame()
                assertEquals(stated, written(frame), "it is delivered as $frame")
                if (typed != null) {
                    val payload = typed()
                    assertEquals(read ?: case.frame.payload, payload, "its typed reader reads $payload")
                }
                assertEquals(listOf(told(UNDECODED)), withTimeout(5_000) { failures.firstOf(1) }.map(::said))
            }
        }
    }

    @TestFactory
    fun aFrameBusFrameDoesNotAllowIsRefusedForTheFaultTheTableStatesAndToldToWhomItStates(): List<DynamicTest> = cases.mapNotNull { case ->
        when (case) {
            is BusFrameCasesCasesItem.Delivered -> null
            is BusFrameCasesCasesItem.FrameRefused -> case.value.run { refusedCase(why, null, frame, member, reason, told, payload, correlationId, request) }
            is BusFrameCasesCasesItem.LineRefused -> case.value.run { refusedCase(why, data, null, member, reason, told, payloadOf(this), correlationId, request) }
        }
    }

    /**
     * A refused case: its `line`, or its `frame` written as one, is refused for `member`'s `reason` and told to `whom`,
     * the refusal carrying what `payload` says and its `correlationId`, and a `request` awaiting its reply fares as the
     * case says.
     */
    private fun refusedCase(
        why: String,
        line: String?,
        frame: JsonElement?,
        member: String,
        reason: BusFrameCasesFrameRefusalReason,
        whom: BusFrameCasesTold,
        payload: BusFrameCasesPayload,
        correlationId: String?,
        request: BusFrameCasesRequest?,
    ): DynamicTest = DynamicTest.dynamicTest(why) {
        val fault = Fault(member, reasonOf(reason))
        val members = frame?.jsonObject ?: membersOf(checkNotNull(line))
        val reply = REPLIES.singleOrNull { members?.get("channel") == JsonPrimitive(it.name) }
        val channel = (reply ?: READ).name
        carrying { gateway, transport ->
            val awaiting = request?.let { transport.trackReply(AWAITED, REPLIES.map { it.name }) }
            val frames = transport.frames(channel)
            val typed = Bus(transport, ClientTiming()).frames(READ)
            val typedReply = reply?.let { Bus(transport, ClientTiming()).frames(it) }
            val failures = transport.failures()
            gateway.send("e-1", line ?: checkNotNull(frame).toString())
            gateway.send("e-2", NAMES_NO_CHANNEL)
            gateway.send("e-3", AFTER)
            val read = typed.before(::isAfter)
            // A reply's channel carries nothing but the case's line, and the frame after it is on another.
            val carried = if (reply != null) listOf(withTimeout(5_000) { frames.first() }) else frames.before(::isTheFrameAfter)
            val heard = if (typedReply != null) listOf(withTimeout(5_000) { typedReply.first() }) else read
            when (whom) {
                BusFrameCasesTold.Readers -> {
                    val stated = checkNotNull(members) { "a case told to its readers states no frame" }
                    assertEquals(channel, stated.getValue("channel").jsonPrimitive.content)
                    val refused = assertInstanceOf(Refused::class.java, heard.single())
                    val refusal = refused.refusal
                    assertEquals(Triple(channel, fault.member, fault.reason), Triple(refusal.channel, refusal.member, refusal.reason))
                    when (payload) {
                        BusFrameCasesPayload.AsItCame -> assertEquals(checkNotNull(stated["payload"]) { "a case whose frame carries no payload says its refusal carries it" }, refusal.payload)
                        BusFrameCasesPayload.None -> assertNull(refusal.payload)
                    }
                    assertEquals(stated["scope"]?.jsonPrimitive?.contentOrNull, refusal.scope?.value)
                    assertEquals(correlationId, refusal.correlationId)
                    // A frame's payload that is not its channel's is its typed reader's to refuse: the transport
                    // delivers its frame. A number no double holds is the stream's to refuse, wherever it is.
                    if (line == null && fault.member.startsWith("payload.")) {
                        assertEquals(stated["payload"], carried.single().frame().payload)
                    } else {
                        assertEquals(refused, carried.single())
                    }
                    assertEquals(listOf(told(UNDECODED)), withTimeout(5_000) { failures.firstOf(1) }.map(::said))
                }
                BusFrameCasesTold.FailureReport -> {
                    assertEquals(BusFrameCasesPayload.None, payload, "the failure report is given no payload")
                    assertEquals(emptyList<Carried>(), carried)
                    assertEquals(emptyList<Heard<BeckonFocusEvent>>(), heard)
                    assertEquals(listOf(told(fault), told(UNDECODED)), withTimeout(5_000) { failures.firstOf(2) }.map(::said))
                }
            }
            if (awaiting != null) {
                when (request) {
                    BusFrameCasesRequest.Fails -> assertEquals(carried.single(), withTimeout(5_000) { awaiting.frame() })
                    BusFrameCasesRequest.Waits -> assertNull(withTimeoutOrNull(100) { listOf(awaiting.frame()) }, "the request goes on awaiting its reply")
                }
                awaiting.close()
            }
        }
    }
}
