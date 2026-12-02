package xynolog.conformance

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.long
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import xynolog.Spec
import xynolog.TransportTiming
import xynolog.types.ClaimOptions
import xynolog.types.wireJson
import kotlin.io.path.readText

/**
 * The worker driver's split of a case's timing (`Stated.workerTiming`, which
 * `WorkerDriver` opens its transport and makes its claims by), held to
 * protocol/specs/src/client/timing.json: a worker case overrides only the rows
 * a worker reads, those whose `record` is `transport` and those whose `member`
 * is a member of `ClaimOptions`. Every timing the cases under
 * protocol/conformance/worker/cases override is split as those rows say, and
 * any other row is the suite's mistake.
 */
class WorkerTimingTest {
    private val rows: Map<String, JsonObject> =
        Spec.read("client/timing.json").jsonObject.getValue("timing").jsonArray.associate { it.jsonObject.let { row -> row.text("name")!! to row } }

    private fun JsonObject.text(name: String): String? = this[name]?.jsonPrimitive?.content

    private fun JsonObject.isTransports(): Boolean = text("record") == "transport"

    private fun JsonObject.isClaims(): Boolean = text("member")?.startsWith("ClaimOptions.") == true

    /** Every timing a value states, wherever in it. */
    private fun timings(value: JsonElement): List<JsonObject> = when (value) {
        is JsonObject -> listOfNotNull(value["timing"] as? JsonObject) + value.values.flatMap(::timings)
        is JsonArray -> value.flatMap(::timings)
        else -> emptyList()
    }

    /** Each worker case's timings, by its file's name. */
    private val overridden: List<Pair<String, JsonObject>> =
        Spec.jsonFiles(Spec.conformance.resolve("worker/cases")).flatMap { file -> timings(Json.parseToJsonElement(file.readText())).map { file.fileName.toString() to it } }

    /** What `transport` holds for the row `name`, as its getter gives it. */
    private fun held(transport: TransportTiming, name: String): Any? =
        transport.javaClass.getMethod("get" + name.replaceFirstChar(Char::uppercaseChar)).invoke(transport)

    @Test
    fun everyTimingAWorkerCaseOverridesIsSplitAsTheTimingTableSays() {
        val transports = mutableSetOf<String>()
        val claims = mutableSetOf<String>()
        for ((file, timing) in overridden) {
            for (name in timing.keys) {
                val row = checkNotNull(rows[name]) { "$file overrides $name, which client/timing.json has no row of" }
                assertTrue(row.isTransports() || row.isClaims(), "$file overrides $name, a row a worker does not read")
            }
            val split = Stated.workerTiming(timing)
            val waits = timing.filterKeys { rows.getValue(it).isClaims() }
            assertEquals(JsonObject(waits), split.claimWaits, file)
            // The claim's options hold each wait as the case states it.
            val options = wireJson.encodeToJsonElement(ClaimOptions.serializer(), Stated.claimOptions(JsonArray(emptyList()), split.claimWaits)).jsonObject
            assertEquals(JsonObject(waits), JsonObject(options - "accepts"), file)
            for (name in timing.keys - waits.keys) {
                assertEquals(timing.getValue(name).jsonPrimitive.long, (held(split.transport, name) as Number).toLong(), "$file's $name")
            }
            transports += timing.keys - waits.keys
            claims += waits.keys
        }
        assertTrue(transports.isNotEmpty(), "no worker case overrides a transport row: the split is not being run over one")
        assertTrue(claims.isNotEmpty(), "no worker case overrides a member of ClaimOptions: the split is not being run over one")
    }

    @Test
    fun everyRowAWorkerReadsIsTakenAndEveryOtherIsRefused() {
        var refusedClients = 0
        for ((name, row) in rows) {
            val stated = JsonObject(mapOf(name to row.getValue("value")))
            when {
                row.isTransports() -> {
                    val split = Stated.workerTiming(stated)
                    assertEquals(JsonObject(emptyMap()), split.claimWaits, name)
                    assertEquals(Stated.transportTiming(stated), split.transport, name)
                }
                row.isClaims() -> assertEquals(stated, Stated.workerTiming(stated).claimWaits, name)
                else -> {
                    assertThrows(Misuse::class.java, { Stated.workerTiming(stated) }, "$name is no row a worker reads, and was taken")
                    if (row.text("record") == "client") refusedClients += 1
                }
            }
        }
        assertTrue(refusedClients > 0, "client/timing.json states no row of the client's record: no client row was refused")
    }
}
