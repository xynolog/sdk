package xynolog.bus

import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.int
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.Spec
import xynolog.channels.Channel
import xynolog.channels.Channels
import xynolog.channels.ScopedChannel
import xynolog.identifiers.ResourceId
import xynolog.sameJson
import xynolog.types.ServiceTelemetryLogLinesBusOpsItem

/**
 * The bus log's form, and what a line shows of a payload: the table every bus
 * log runs (protocol/specs/src/bus/log-cases.json), which lists the names a credential
 * is withheld under.
 */
class BusLogTest {
    private val table = Spec.read("bus/log-cases.json").jsonObject
    private val names = table.getValue("names").jsonArray.map { it.jsonPrimitive.content }
    private val cases = table.getValue("cases").jsonArray.map { it.jsonObject }

    private val traceparent = "00-8f3ca4ed5a6b7c8d9e0f112233445566-b7ad6b7169203331-01"

    private val bus = Spec.read("service-telemetry/log-lines.json").jsonObject.getValue("bus").jsonObject
    private val rows = bus.getValue("parts").jsonArray.map { it.jsonObject }

    /** The table's row that holds `part`'s placeholder. */
    private fun row(part: BusPart): JsonObject = rows.single { "{${part.text}}" in it.getValue("text").jsonPrimitive.content }

    /** How many characters of `part` the table shows, where it says. */
    private fun characters(part: BusPart): Int? = row(part)["characters"]?.jsonPrimitive?.int

    /** The table's head of a line about `op` on `channel`. */
    private fun head(op: ServiceTelemetryLogLinesBusOpsItem, channel: String): String = bus.getValue("line").jsonPrimitive.content.replace("{op}", op.value).replace("{channel}", channel)

    /** What `part` adds to a line, `shownOfIt` being what of its value the line shows. */
    private fun partOfLine(part: BusPart, shownOfIt: String): String = row(part).getValue("text").jsonPrimitive.content.replace("{${part.text}}", shownOfIt)

    @Test
    fun aLineIsTheOperationTheChannelAndThePayloadAsJsonOnOneLine() {
        val payload = JsonObject(
            mapOf(
                "resourceId" to JsonPrimitive("res-1"),
                "said" to JsonPrimitive("two\nlines"),
                "naïve" to JsonArray(listOf(JsonPrimitive(1), JsonObject(mapOf("left" to kotlinx.serialization.json.JsonNull, "right" to JsonPrimitive(true))))),
            ),
        )
        assertEquals(
            """${head(ServiceTelemetryLogLinesBusOpsItem.EMIT, "beckon:focus")} {"resourceId":"res-1","said":"two\nlines","naïve":[1,{"left":null,"right":true}]}""",
            busLine(ServiceTelemetryLogLinesBusOpsItem.EMIT, "beckon:focus", payload, null, null, null),
        )
    }

    @Test
    fun aLineSaysEachPartThereIsOneOfInTheTablesOrderWithAsManyOfItsCharactersAsTheTableShows() {
        val empty = JsonObject(emptyMap())
        val resource = ResourceId.parse("res-1")!!
        val correlation = "a89a670a-1b2c-4d3e-8f90-123456789abc"
        val trace = traceparent.split('-')[1]
        // Each value is longer than its row's characters, where the row has any: the line shows that many, and no more.
        val cid = characters(BusPart.CorrelationId)!!
        val traced = characters(BusPart.TraceId)!!
        assertTrue(correlation.length > cid && trace.length > traced)
        val shownCid = partOfLine(BusPart.CorrelationId, correlation.take(cid))
        val shownTrace = partOfLine(BusPart.TraceId, trace.take(traced))
        // A part whose row has no characters is shown whole.
        assertEquals(null, characters(BusPart.Scope))
        val shownScope = partOfLine(BusPart.Scope, resource.value)

        assertEquals("${head(ServiceTelemetryLogLinesBusOpsItem.RECV, "mark:added")}$shownScope {}", busLine(ServiceTelemetryLogLinesBusOpsItem.RECV, "mark:added", empty, resource, null, null))
        assertEquals("${head(ServiceTelemetryLogLinesBusOpsItem.EMIT, "job:claim")}$shownCid {}", busLine(ServiceTelemetryLogLinesBusOpsItem.EMIT, "job:claim", empty, null, correlation, null))
        assertEquals("${head(ServiceTelemetryLogLinesBusOpsItem.GET, "content")}$shownTrace {}", busLine(ServiceTelemetryLogLinesBusOpsItem.GET, "content", empty, null, null, traceparent))
        // All three, in the table's order.
        val ordered = BusPart.entries.sortedBy { rows.indexOf(row(it)) }
        val shownOf = mapOf(BusPart.Scope to shownScope, BusPart.CorrelationId to shownCid, BusPart.TraceId to shownTrace)
        assertEquals(
            "${head(ServiceTelemetryLogLinesBusOpsItem.RECV, "mark:added")}${ordered.joinToString("") { shownOf.getValue(it) }} {}",
            busLine(ServiceTelemetryLogLinesBusOpsItem.RECV, "mark:added", empty, resource, correlation, traceparent),
        )
    }

    @Test
    fun aPartWithNoValueOrAnEmptyOneIsLeftOut() {
        val empty = JsonObject(emptyMap())
        val bare = "${head(ServiceTelemetryLogLinesBusOpsItem.EMIT, "job:claim")} {}"
        assertEquals(bare, busLine(ServiceTelemetryLogLinesBusOpsItem.EMIT, "job:claim", empty, null, null, null))
        assertEquals(bare, busLine(ServiceTelemetryLogLinesBusOpsItem.EMIT, "job:claim", empty, null, "", null))
    }

    @Test
    fun aFrameReceivedOnARetiredConnectionIsSaidOnceMoreAsLingeringWithTheTablesNoteInPlaceOfItsParts() {
        assertEquals("${head(ServiceTelemetryLogLinesBusOpsItem.LINGER, "mark:added")} ${bus.getValue("lingerNote").jsonPrimitive.content}", lingerLine("mark:added"))
    }

    @Test
    fun theNamesWithheldUnderAreTheTables() {
        assertEquals(names.toSet(), CREDENTIAL_NAMES)
    }

    @TestFactory
    fun aLineShowsOfAPayloadWhatTheTableSays(): List<DynamicTest> = cases.map { case ->
        DynamicTest.dynamicTest(case.getValue("why").jsonPrimitive.content) {
            val shown = shown(case.getValue("payload"))
            assertTrue(sameJson(case.getValue("shown"), shown), "shown $shown")
        }
    }

    /** The names a case withholds under: each member it shows as withheld whose value was not that text already. */
    private fun withheld(payload: JsonElement, shown: JsonElement): Set<String> = when {
        payload is JsonObject && shown is JsonObject -> payload.keys.flatMap { name ->
            val was = payload.getValue(name)
            val now = shown.getValue(name)
            if (now == JsonPrimitive("[withheld]") && was != now) listOf(name) else withheld(was, now).toList()
        }.toSet()
        payload is JsonArray && shown is JsonArray -> payload.indices.flatMap { withheld(payload[it], shown[it]) }.toSet()
        else -> emptySet()
    }

    @Test
    fun theTablesCasesWithholdUnderEachOfItsNamesAndUnderNoOther() {
        val under = cases.flatMap { withheld(it.getValue("payload"), it.getValue("shown")) }.toSet()
        assertEquals(names.toSet(), under)
    }

    /** The registry's channel of `name`, as the SDK has it. */
    private fun channelNamed(name: String): Any = Channels::class.java.fields.map { it.get(null) }
        .single { (it is Channel<*> && it.name == name) || (it is ScopedChannel<*> && it.name == name) }

    @TestFactory
    fun aCaseThatNamesAChannelIsAPayloadThatChannelCarries(): List<DynamicTest> = cases.filter { "channel" in it }.map { case ->
        val name = case.getValue("channel").jsonPrimitive.content
        DynamicTest.dynamicTest(name) {
            val payload = case.getValue("payload").jsonObject
            when (val channel = channelNamed(name)) {
                is Channel<*> -> decoded(channel, payload)
                is ScopedChannel<*> -> decoded(channel, payload)
            }
        }
    }
}
