package xynolog.bus

import kotlinx.coroutines.runBlocking
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.TestFactory
import xynolog.ClientTiming
import xynolog.PROTOCOL
import xynolog.protocoldata.BusAnswerCasesBusFrame
import xynolog.protocoldata.BusAnswerCasesCasesItem
import xynolog.protocoldata.BusAnswerCasesHandled
import xynolog.protocoldata.ProtocolData
import xynolog.testing.FaultyTransport
import xynolog.transport.Frame
import xynolog.types.CommandError
import xynolog.types.wireJson

/** What was sent, as a case states it: the channel, the payload and the correlation id. */
private data class Sent(val channel: String, val payload: JsonObject, val correlationId: String?)

private fun BusAnswerCasesBusFrame.sent(): Sent = Sent(channel, payload.jsonObject, correlationId)

/**
 * Answer the request `case` carries on `operation`'s request channel, as a
 * typed read of the channel gives it, with a handler that does what the case's
 * `handled` says: what it sends, and whether the handler was handed it.
 */
private suspend fun <Q, R, F> answered(operation: Operation<Q, R, F>, case: BusAnswerCasesCasesItem): Pair<List<Sent>, Boolean> {
    val transport = FaultyTransport(emptyList())
    val carried = case.frame.let { Frame(it.channel, it.payload.jsonObject, it.correlationId) }
    var handed = false
    Bus(transport, ClientTiming()).answer(operation, heard(operation.request, carried)) {
        handed = true
        when (val handled = case.handled ?: throw AssertionError("a request the case never hands over was handed to the handler")) {
            is BusAnswerCasesHandled.Answers -> decoded(operation.result, handled.value.answers.jsonObject)
            is BusAnswerCasesHandled.Fails -> throw CommandFailure(wireJson.decodeFromJsonElement(CommandError.serializer(), handled.value.fails))
            is BusAnswerCasesHandled.Raises -> throw IllegalStateException(handled.value.raises)
        }
    }
    return transport.emitted.map { Sent(it.channel, it.payload, it.correlationId) } to handed
}

class AnswerCasesTest {
    @TestFactory
    fun everyRequestIsAnsweredAsTheTableSends(): List<DynamicTest> =
        ProtocolData.busAnswerCases(PROTOCOL).cases.map { case ->
            DynamicTest.dynamicTest(case.why) {
                val operation = OPERATIONS.getValue(case.operation.value)
                val (sent, handed) = runBlocking { answered(operation, case) }
                assertEquals(case.handled != null, handed, "whether the handler was handed the request")
                assertEquals(listOfNotNull(case.sends?.sent()), sent)
            }
        }
}
