package xynolog.http

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.joinAll
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Test
import xynolog.TransportTiming
import xynolog.channels.TRACE_FIELD
import xynolog.errors.TransportErrorCode
import xynolog.frame
import java.util.concurrent.CopyOnWriteArrayList

private val QUICK = TransportTiming(reconnectMs = 10, lazyRemoveMs = 10, lingerMs = 10)

/** The stream against a stand-in gateway: what it does with a line that is not a frame, and who is given a reply first. */
class StreamTest {
    @Test
    fun aLineThatNamesNoChannelIsToldToTheFailureReportAndTheStreamGoesOn() = runBlocking {
        StreamGateway().use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow("t"), listOf("beckon:focus"), QUICK).use { transport ->
                val heard = transport.frames("beckon:focus")
                val told = transport.failures()
                withTimeout(5_000) { while (gateway.subscriptions.isEmpty()) delay(5) }

                gateway.send("e-1", """{"channel": "beckon:focus", "payload": {""")
                gateway.send("e-2", """{"payload": {"resourceId": "res-1"}}""")
                gateway.send("e-3", """{"channel": 7, "payload": {"resourceId": "res-1"}}""")
                gateway.send("e-4", """{"channel": "beckon:focus", "payload": {"annotationId": "after"}}""")

                val read = withTimeout(5_000) { heard.firstOf(1) }
                assertEquals(listOf(JsonPrimitive("after")), read.map { it.frame().payload.getValue("annotationId") })
                val failures = withTimeout(5_000) { told.firstOf(3) }
                assertEquals(
                    listOf("it is malformed", "it has no `channel`", "its `channel` is malformed").map {
                        Triple(TransportErrorCode.Error, null, "the stream carried what is not a frame: $it")
                    },
                    failures.map { Triple(it.reason, it.status, it.message) },
                )
                assertEquals(1, gateway.subscriptions.size, "the stream goes on")
            }
        }
    }

    @Test
    fun aFrameWhoseTraceTheTableRefusesArrivesWithNoTraceAndWithoutIt() = runBlocking {
        StreamGateway().use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow("t"), listOf("beckon:focus"), QUICK).use { transport ->
                val heard = transport.frames("beckon:focus")
                withTimeout(5_000) { while (gateway.subscriptions.isEmpty()) delay(5) }

                // TraceCarrier's `tracestate` is a text of at least one character.
                val refused = """{"traceparent": "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01", "tracestate": ""}"""
                gateway.send("e-1", """{"channel": "beckon:focus", "payload": {"annotationId": "a-1", "$TRACE_FIELD": $refused}}""")

                val frame = withTimeout(5_000) { heard.firstOf(1) }.single().frame()
                assertEquals(JsonObject(mapOf("annotationId" to JsonPrimitive("a-1"))), frame.payload)
                assertNull(frame.trace)
            }
        }
    }

    /** A waiter no dispatcher carries runs on within the call that answers it, so it says what it has to before that call does anything more. */
    @Test
    fun theClientsBusIsGivenAReplyOrItsRefusalBeforeTheRequestThatAwaitsIt() = runBlocking {
        val channel = "match:search-failed"
        StreamGateway().use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow("t"), listOf(channel), QUICK).use { transport ->
                val order = CopyOnWriteArrayList<String>()
                transport.bridgeInto { order += "the bus, ${it.correlationId}" }
                val requests = listOf("replied", "refused").map { id ->
                    launch(Dispatchers.Unconfined) {
                        transport.trackReply(id, listOf(channel)).use { it.frame() }
                        order += "the request, $id"
                    }
                }
                withTimeout(5_000) { while (gateway.subscriptions.isEmpty()) delay(5) }

                gateway.send("e-1", """{"channel": "$channel", "correlationId": "replied", "payload": {}}""")
                gateway.send("e-2", """{"channel": "$channel", "correlationId": "refused", "payload": 7}""")

                withTimeout(5_000) { requests.joinAll() }
                assertEquals(listOf("the bus, replied", "the request, replied", "the bus, refused", "the request, refused"), order)
            }
        }
    }
}
