package xynolog.bus

import kotlinx.coroutines.runBlocking
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.TestFactory
import xynolog.ClientTiming
import xynolog.Spec
import xynolog.testing.FaultyTransport
import xynolog.transport.Frame
import xynolog.types.CommandError
import xynolog.types.wireJson

/** What was sent, as a case states it: the channel, the payload and the correlation id. */
private data class Sent(val channel: String, val payload: JsonObject, val correlationId: String?)

private fun JsonObject.sent(): Sent = Sent(getValue("channel").jsonPrimitive.content, getValue("payload").jsonObject, get("correlationId")?.jsonPrimitive?.content)

/**
 * Answer the request `case` carries on `operation`'s request channel, as a
 * typed read of the channel gives it, with a handler that does what the case's
 * `handled` says: what it sends, and whether the handler was handed it.
 */
private suspend fun <Q, R, F> answered(operation: Operation<Q, R, F>, case: JsonObject): Pair<List<Sent>, Boolean> {
    val transport = FaultyTransport(emptyList())
    val carried = case.getValue("frame").jsonObject.let { Frame(it.getValue("channel").jsonPrimitive.content, it.getValue("payload").jsonObject, it["correlationId"]?.jsonPrimitive?.content) }
    var handed = false
    Bus(transport, ClientTiming()).answer(operation, heard(operation.request, carried)) {
        handed = true
        val handled = case["handled"]?.jsonObject ?: throw AssertionError("a request the case never hands over was handed to the handler")
        handled["answers"]?.let { return@answer decoded(operation.result, it.jsonObject) }
        handled["fails"]?.let { throw CommandFailure(wireJson.decodeFromJsonElement(CommandError.serializer(), it)) }
        throw IllegalStateException(handled.getValue("raises").jsonPrimitive.content)
    }
    return transport.emitted.map { Sent(it.channel, it.payload, it.correlationId) } to handed
}

class AnswerCasesTest {
    @TestFactory
    fun everyRequestIsAnsweredAsTheTableSends(): List<DynamicTest> =
        Spec.read("bus/answer-cases.json").jsonObject.getValue("cases").jsonArray.map { it.jsonObject }.map { case ->
            DynamicTest.dynamicTest(case.getValue("why").jsonPrimitive.content) {
                val operation = OPERATIONS.getValue(case.getValue("operation").jsonPrimitive.content)
                val (sent, handed) = runBlocking { answered(operation, case) }
                assertEquals("handled" in case, handed, "whether the handler was handed the request")
                assertEquals(listOfNotNull((case.getValue("sends") as? JsonObject)?.sent()), sent)
            }
        }
}
