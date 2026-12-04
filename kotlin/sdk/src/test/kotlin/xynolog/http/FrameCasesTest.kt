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
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.contentOrNull
import kotlinx.serialization.json.jsonArray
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
import xynolog.Spec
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
import xynolog.transport.Carried
import xynolog.transport.Frame
import xynolog.transport.Heard
import xynolog.transport.Refused
import xynolog.types.BeckonFocusEvent
import xynolog.types.Fault
import xynolog.types.FrameRefusalReason
import xynolog.types.jsonOf
import xynolog.types.wireJson

/** The channel every case told to its readers is on but a request's and a number's no double holds, read here by type. */
private val READ = Channels.BECKON_FOCUS

/** The replies a request's case awaits, of `browse:resource-requested`, which a case told to its readers may be on too, read here by type. */
private val REPLIES: List<Channel<*>> = listOf(Channels.BROWSE_RESOURCE_RESULT, Channels.BROWSE_RESOURCE_FAILED)

/** The channels a delivered case's payload is read on by type: `beckon:focus`, and the failures whose code the table reads. */
private val READ_BY_TYPE: List<Channel<*>> = listOf(READ, Channels.BROWSE_RESOURCE_FAILED, Channels.GATHER_FAILED)

/** The correlation id a request's case names the request awaiting its reply by. */
private const val AWAITED = "c-1"

/** What a refused case says its refusal carries: the frame's payload as the frame states it. */
private const val AS_IT_CAME = "as it came"

/** What a refused case says its refusal carries: no payload. */
private const val NONE = "none"

/** A line that names no channel: what the failure report is told after each case's line. */
private const val NAMES_NO_CHANNEL = "{"

/** The frame each case's line is followed by, read cleanly. */
private val AFTER = """{"channel": "${READ.name}", "payload": {"resourceId": "after"}}"""

private fun isAfter(heard: Heard<BeckonFocusEvent>): Boolean = heard is Heard.Delivered && heard.frame.payload.resourceId.value == "after"

private fun isTheFrameAfter(carried: Carried): Boolean = carried is Frame && carried.payload["resourceId"] == JsonPrimitive("after")

/** The members of a line a case states as `data`: none for a line that is no JSON object. */
private fun membersOf(data: String): JsonObject? =
    try {
        jsonOf(data) as? JsonObject
    } catch (_: IllegalArgumentException) {
        null
    }

private val cases: List<JsonObject> = Spec.read("bus/frame-cases.json").jsonObject.getValue("cases").jsonArray.map { it.jsonObject }

/** Each channel the table's frames and lines name, once: the channels the transport subscribes to. */
private val CHANNELS: List<String> = cases
    .mapNotNull { case -> (case["frame"] as? JsonObject ?: case["data"]?.jsonPrimitive?.content?.let(::membersOf))?.get("channel") }
    .mapNotNull { channel -> (channel as? JsonPrimitive)?.takeIf { it.isString }?.content }
    .distinct()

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
    private val refused: List<JsonObject> = cases.filter { case -> case["refused"]?.jsonPrimitive?.boolean == true }

    private val delivered: List<JsonObject> = cases.filterNot { case -> case in refused }

    private fun JsonObject.why() = getValue("why").jsonPrimitive.content

    @Test
    fun theTableHasAFrameOfEachKind() {
        assertTrue(delivered.isNotEmpty())
        assertTrue(refused.any { it.getValue("reason").jsonPrimitive.content == "lacks" })
        assertTrue(refused.any { it.getValue("reason").jsonPrimitive.content == "malformed" })
        assertEquals(setOf("readers", "failure-report"), refused.map { it.getValue("told").jsonPrimitive.content }.toSet())
        assertEquals(setOf("fails", "waits"), refused.mapNotNull { it["request"]?.jsonPrimitive?.content }.toSet())
        assertEquals(setOf(AS_IT_CAME, NONE), refused.map { it.getValue("payload").jsonPrimitive.content }.toSet())
    }

    @TestFactory
    fun aFrameBusFrameAllowsIsDeliveredAsItStatesItAndReadByTypeAsTheTableStates(): List<DynamicTest> = delivered.map { case ->
        DynamicTest.dynamicTest(case.why()) {
            assertEquals(setOf("why", "frame"), case.keys - "read")
            val stated = case.getValue("frame").jsonObject
            val channel = stated.getValue("channel").jsonPrimitive.content
            val byType = READ_BY_TYPE.singleOrNull { it.name == channel }
            val read = case["read"]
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
                    assertEquals(read ?: stated.getValue("payload"), payload, "its typed reader reads $payload")
                }
                assertEquals(listOf(told(UNDECODED)), withTimeout(5_000) { failures.firstOf(1) }.map(::said))
            }
        }
    }

    @TestFactory
    fun aFrameBusFrameDoesNotAllowIsRefusedForTheFaultTheTableStatesAndToldToWhomItStates(): List<DynamicTest> = refused.map { case ->
        DynamicTest.dynamicTest(case.why()) {
            val line = case["data"]?.jsonPrimitive?.content
            val frame = case["frame"]?.jsonObject
            assertEquals(setOf("why", if (line == null) "frame" else "data", "refused", "member", "reason", "told", "payload"), case.keys - setOf("correlationId", "request"))
            val payload = case.getValue("payload").jsonPrimitive.content
            val reason = FrameRefusalReason.entries.single { it.value == case.getValue("reason").jsonPrimitive.content }
            val fault = Fault(case.getValue("member").jsonPrimitive.content, reason)
            val members = frame ?: membersOf(checkNotNull(line))
            val reply = REPLIES.singleOrNull { members?.get("channel") == JsonPrimitive(it.name) }
            val channel = (reply ?: READ).name
            carrying { gateway, transport ->
                val awaiting = case["request"]?.let { transport.trackReply(AWAITED, REPLIES.map { it.name }) }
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
                when (val whom = case.getValue("told").jsonPrimitive.content) {
                    "readers" -> {
                        val stated = checkNotNull(members) { "a case told to its readers states no frame" }
                        assertEquals(channel, stated.getValue("channel").jsonPrimitive.content)
                        val refused = assertInstanceOf(Refused::class.java, heard.single())
                        val refusal = refused.refusal
                        assertEquals(Triple(channel, fault.member, fault.reason), Triple(refusal.channel, refusal.member, refusal.reason))
                        when (payload) {
                            AS_IT_CAME -> assertEquals(checkNotNull(stated["payload"]) { "a case whose frame carries no payload says its refusal carries it" }, refusal.payload)
                            NONE -> assertNull(refusal.payload)
                            else -> error("a refusal's payload the table does not give: $payload")
                        }
                        assertEquals(stated["scope"]?.jsonPrimitive?.contentOrNull, refusal.scope?.value)
                        assertEquals(case["correlationId"]?.jsonPrimitive?.content, refusal.correlationId)
                        // A frame's payload that is not its channel's is its typed reader's to refuse: the transport
                        // delivers its frame. A number no double holds is the stream's to refuse, wherever it is.
                        if (line == null && fault.member.startsWith("payload.")) {
                            assertEquals(stated["payload"], carried.single().frame().payload)
                        } else {
                            assertEquals(refused, carried.single())
                        }
                        assertEquals(listOf(told(UNDECODED)), withTimeout(5_000) { failures.firstOf(1) }.map(::said))
                    }
                    "failure-report" -> {
                        assertEquals(NONE, payload, "the failure report is given no payload")
                        assertEquals(emptyList<Carried>(), carried)
                        assertEquals(emptyList<Heard<BeckonFocusEvent>>(), heard)
                        assertEquals(listOf(told(fault), told(UNDECODED)), withTimeout(5_000) { failures.firstOf(2) }.map(::said))
                    }
                    else -> error("told to whom the table does not give: $whom")
                }
                if (awaiting != null) {
                    when (val request = case.getValue("request").jsonPrimitive.content) {
                        "fails" -> assertEquals(carried.single(), withTimeout(5_000) { awaiting.frame() })
                        "waits" -> assertNull(withTimeoutOrNull(100) { listOf(awaiting.frame()) }, "the request goes on awaiting its reply")
                        else -> error("a request the table does not give: $request")
                    }
                    awaiting.close()
                }
            }
        }
    }
}
