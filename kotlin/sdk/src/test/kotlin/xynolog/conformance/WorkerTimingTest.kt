package xynolog.conformance

import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.long
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import xynolog.PROTOCOL
import xynolog.TransportTiming
import xynolog.protocoldata.ClientTimingItemValue
import xynolog.protocoldata.ClientTimingRecord
import xynolog.protocoldata.ClientTimingTimingItem
import xynolog.protocoldata.ProtocolData
import xynolog.types.ClaimOptions
import xynolog.types.wireJson

/**
 * The worker driver's split of a case's timing (`Stated.workerTiming`, by which
 * `WorkerDriver` opens its transport and its client and makes its claims), held
 * to protocol/specs/src/client/timing.json: a worker case overrides only the
 * rows a worker reads, those whose `record` is `transport` or `client` and those
 * whose `member` is a member of `ClaimOptions`. Every timing the cases under
 * protocol/conformance/worker/cases override is split as those rows say, and
 * any other row is the suite's mistake.
 */
class WorkerTimingTest {
    private val rows: Map<String, ClientTimingTimingItem> = ProtocolData.clientTiming(PROTOCOL).timing.associateBy { it.name }

    /** Who of a worker's three holds `row`: null for a row a worker does not read. */
    private fun holderOf(row: ClientTimingTimingItem): String? = when {
        row.record == ClientTimingRecord.Transport -> "transport"
        row.record == ClientTimingRecord.Client -> "client"
        row.member?.startsWith("ClaimOptions.") == true -> "claims"
        else -> null
    }

    /** Every timing a value states, wherever in it. */
    private fun timings(value: JsonElement): List<JsonObject> = when (value) {
        is JsonObject -> listOfNotNull(value["timing"] as? JsonObject) + value.values.flatMap(::timings)
        is JsonArray -> value.flatMap(::timings)
        else -> emptyList()
    }

    /** What `holder` holds for the row `name`, as its getter gives it. */
    private fun held(split: WorkerTiming, holder: String, name: String): Any? {
        val timing: Any = when (holder) {
            "transport" -> split.transport
            "client" -> split.client
            else -> split.claimWaits
        }
        return timing.javaClass.getMethod("get" + name.replaceFirstChar(Char::uppercaseChar)).invoke(timing)
    }

    @Test
    fun everyTimingAWorkerCaseOverridesIsSplitAsTheTimingTableSays() {
        val overridden = mutableSetOf<String>()
        for (case in ProtocolData.workerSuite(PROTOCOL)) {
            for (timing in timings(case.json)) {
                val split = Stated.workerTiming(timing)
                val waits = mutableSetOf<String>()
                for ((name, stated) in timing) {
                    val row = checkNotNull(rows[name]) { "${case.name} overrides $name, which the timing table has no row of" }
                    val holder = checkNotNull(holderOf(row)) { "${case.name} overrides $name, a row a worker does not read" }
                    assertEquals(stated.jsonPrimitive.long, (held(split, holder, name) as Number).toLong(), "${case.name}'s $name")
                    if (holder == "claims") waits += name
                    overridden += holder
                }
                assertEquals(JsonObject(timing.filterKeys { it in waits }), wireJson.encodeToJsonElement(ClaimOptions.serializer(), split.claimWaits), "${case.name}: a claim is told no other wait")
            }
        }
        assertEquals(setOf("transport", "client", "claims"), overridden, "the split is run over a row of each")
    }

    @Test
    fun everyRowAWorkerReadsIsTakenAndEveryOtherIsRefused() {
        var refused = 0
        for ((name, row) in rows) {
            val stated = JsonObject(mapOf(name to wireJson.encodeToJsonElement(ClientTimingItemValue.serializer(), row.value)))
            val holder = holderOf(row)
            if (holder == null) {
                assertThrows(Misuse::class.java, { Stated.workerTiming(stated) }, "$name is no row a worker reads, and was taken")
                refused += 1
                continue
            }
            val split = Stated.workerTiming(stated)
            val isClaims = holder == "claims"
            assertEquals(if (isClaims) stated else JsonObject(emptyMap()), wireJson.encodeToJsonElement(ClaimOptions.serializer(), split.claimWaits), name)
            assertEquals(Stated.timings(if (isClaims) JsonObject(emptyMap()) else stated), ClientAndTransportTiming(split.client, split.transport), name)
        }
        assertTrue(refused > 0, "the timing table states no row a worker does not read: none was refused")
    }
}
