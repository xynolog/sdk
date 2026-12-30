package xynolog.types

import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlinx.serialization.SerializationException
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertInstanceOf
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.TestFactory
import xynolog.ClientTiming
import xynolog.PROTOCOL
import xynolog.TransportTiming
import xynolog.bus.Bus
import xynolog.bus.busLine
import xynolog.channels.Channels
import xynolog.http.ANSWERED
import xynolog.http.CountingGateway
import xynolog.http.EMIT_ON_BUS
import xynolog.http.HttpTransport
import xynolog.http.Line
import xynolog.http.lineOf
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.JobId
import xynolog.protocoldata.ProtocolData
import xynolog.testing.TestClient
import xynolog.transport.Frame

/** Each double JSON has no text for. */
private val NOT_FINITE = listOf(Double.NaN, Double.POSITIVE_INFINITY, Double.NEGATIVE_INFINITY)

/** Where an annotation is on the screen, `x` across. */
private fun rect(x: Double): AnchorRect = AnchorRect(x = x, y = 0.0, width = 1.0, height = 1.0, top = 0.0, right = 1.0, bottom = 1.0, left = 0.0)

/** Each case of protocol/specs/src/json/number-cases.json. */
private val CASES = ProtocolData.jsonNumberCases(PROTOCOL).cases

/**
 * A number is written as every implementation writes it, whatever text it was
 * read as and whether or not it is read (protocol/specs/src/json/number-cases.json).
 * Each case's `read` is read as a progress report's `percentage` and written
 * back, as text and as the JSON a driver writes, and is the case's `written`.
 * It is read again as a member no type names: of a frame's payload, at its top
 * and within a list, the frame read as the stream reads one and its payload
 * written as an emit sends it, and of an open object's other members. Each is
 * written as the case's `written`. A double JSON has no text for is refused
 * wherever one is written.
 */
class NumberCasesTest {
    @TestFactory
    fun eachNumberIsWrittenAsTheTableSays(): List<DynamicTest> = CASES.map { case ->
        DynamicTest.dynamicTest(case.why) {
            val read = wireJson.decodeFromJsonElement(JobProgress.serializer(), jsonOf("""{"percentage":${case.read}}"""))
            val written = """{"percentage":${case.written}}"""
            assertEquals(written, wireText(JobProgress.serializer(), read))
            assertEquals(written, wireJson.encodeToJsonElement(JobProgress.serializer(), read).toString())
        }
    }

    @TestFactory
    fun eachNumberAPayloadCarriesIsWrittenAsTheTableSays(): List<DynamicTest> = CASES.map { case ->
        DynamicTest.dynamicTest(case.why) {
            val read = case.read
            val written = case.written
            val line = lineOf("""{"channel":"browse:click","payload":{"carried":$read,"within":[$read]}}""")
            val frame = assertInstanceOf(Line.Allowed::class.java, line).frame
            assertEquals(
                """{"channel":"browse:click","payload":{"carried":$written,"within":[$written]}}""",
                wireText(BusEmitRequest.serializer(), BusEmitRequest(channel = frame.channel, payload = frame.payload)),
            )
            val open = wireJson.decodeFromJsonElement(Representation.serializer(), jsonOf("""{"mediaType":"text/plain","checksum":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08","carried":$read}"""))
            assertEquals("""{"mediaType":"text/plain","checksum":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08","carried":$written}""", wireText(Representation.serializer(), open))
        }
    }

    @TestFactory
    fun aNumberThatIsNotFiniteIsRefusedWhereverItIsWritten(): List<DynamicTest> = NOT_FINITE.map { number ->
        DynamicTest.dynamicTest("$number") {
            val payload = JsonObject(mapOf("at" to JsonArray(listOf(JsonPrimitive(number)))))
            CountingGateway { ANSWERED }.use { gateway ->
                HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming()).use { transport ->
                    val progress = JobReportProgressCommand(jobId = JobId("job-1"), attempt = JobAttempt(1), progress = JobProgress(percentage = number))
                    val member = assertThrows(SerializationException::class.java) { runBlocking { Bus(transport, ClientTiming()).emit(Channels.JOB_REPORT_PROGRESS, progress) } }
                    assertEquals("$number is no JSON number", member.message)
                    assertThrows(SerializationException::class.java) { runBlocking { transport.emit(Channels.BECKON_FOCUS.name, payload, null, null) } }
                    assertEquals(0, gateway.asked(EMIT_ON_BUS.path), "an emit the writer refused is never sent")
                }
            }
            val line = assertThrows(SerializationException::class.java) { busLine(ServiceTelemetryLogLinesBusOpsItem.EMIT, Channels.BECKON_FOCUS.name, payload, null, null, null) }
            assertEquals("$number is no JSON number", line.message)
        }
    }

    @TestFactory
    fun aSignalHoldingANumberThatIsNotFiniteIsRefusedInTheCallersCallAndPublishesNothing(): List<DynamicTest> = NOT_FINITE.map { number ->
        DynamicTest.dynamicTest("$number") {
            val made = TestClient(ClientTiming())
            made.transport.use {
                made.client.use { client ->
                    val heard = client.bus.framesOn(Channels.BROWSE_CLICK.name, null)
                    val refused = assertThrows(SerializationException::class.java) { client.browse.click(AnnotationId("ann-1"), rect(number)) }
                    assertEquals("$number is no JSON number", refused.message)
                    client.browse.click(AnnotationId("ann-1"), rect(1.0))
                    val first = runBlocking { withTimeout(5_000) { heard.first() } }
                    assertEquals(rect(1.0), wireJson.decodeFromJsonElement(BrowseClickEvent.serializer(), (first as Frame).payload).anchorRect, "the first click heard is the finite one")
                }
            }
        }
    }
}
