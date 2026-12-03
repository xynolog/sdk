package xynolog.types

import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.runBlocking
import kotlinx.serialization.SerializationException
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.TestFactory
import xynolog.ClientTiming
import xynolog.Spec
import xynolog.TransportTiming
import xynolog.bus.Bus
import xynolog.bus.busLine
import xynolog.channels.Channels
import xynolog.http.ANSWERED
import xynolog.http.CountingGateway
import xynolog.http.EMIT_ON_BUS
import xynolog.http.HttpTransport
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId

/**
 * A `number` member is written as every implementation writes it, whatever
 * text it was read as (protocol/specs/src/json/number-cases.json): each case's
 * `read` is read as a progress report's `percentage` and written back, as text
 * and as the JSON a driver writes, and is the case's `written`. A double JSON
 * has no text for is refused wherever one is written.
 */
class NumberCasesTest {
    @TestFactory
    fun eachNumberIsWrittenAsTheTableSays(): List<DynamicTest> = Spec.read("json/number-cases.json").jsonObject.getValue("cases").jsonArray.map { it.jsonObject }.map { case ->
        DynamicTest.dynamicTest(case.getValue("why").jsonPrimitive.content) {
            val read = wireJson.decodeFromString(JobProgress.serializer(), """{"percentage":${case.getValue("read").jsonPrimitive.content}}""")
            val written = """{"percentage":${case.getValue("written").jsonPrimitive.content}}"""
            assertEquals(written, wireJson.encodeToString(JobProgress.serializer(), read))
            assertEquals(written, wireJson.encodeToJsonElement(JobProgress.serializer(), read).toString())
        }
    }

    @TestFactory
    fun aNumberThatIsNotFiniteIsRefusedWhereverItIsWritten(): List<DynamicTest> = listOf(Double.NaN, Double.POSITIVE_INFINITY, Double.NEGATIVE_INFINITY).map { number ->
        DynamicTest.dynamicTest("$number") {
            val payload = JsonObject(mapOf("at" to JsonArray(listOf(JsonPrimitive(number)))))
            CountingGateway { ANSWERED }.use { gateway ->
                HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming()).use { transport ->
                    val progress = JobReportProgressCommand(resourceId = ResourceId("res-1"), jobId = JobId("job-1"), jobType = JobType.Mark, percentage = number)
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
}
