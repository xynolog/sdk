package xynolog.types

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.serializer
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import xynolog.Spec
import xynolog.cache.status
import xynolog.sameJson

/**
 * The generic client types, which no channel carries and so no corpus walk
 * reads: each branch is written back as it was read, and each type has a
 * branch for every word its discriminator's schema states, so a branch
 * Protocol adds fails here until it is read.
 */
class ClientTypesRoundTripTest {
    /** The words a client type's discriminator states: its schema's enum. */
    private fun words(schema: String): Set<String> =
        Spec.read("client/types/$schema.json").jsonObject.getValue("enum").jsonArray.map { it.jsonPrimitive.content }.toSet()

    /** A job event of each kind, completed by a branch of JobCompleteCommand. */
    private val events: List<JsonElement> = listOf(
        """{"kind":"created","data":{"jobId":"job-1"}}""",
        """{"kind":"progress","data":{"percentage":40}}""",
        """{"kind":"failed","data":{"resourceId":"res-1","jobId":"job-1","jobType":"mark","attempt":1,"error":"the model timed out","failureClass":"transient","willRetry":true}}""",
        """{"kind":"refused","data":{"channel":"job:report-progress","member":"percentage","reason":"malformed"}}""",
        """{"kind":"complete","data":{"resourceId":"res-1","jobId":"job-1","jobType":"mark","attempt":1,"result":{"found":9,"persisted":7}}}""",
    ).map(Json::parseToJsonElement)

    @Test
    fun aJobEventOfEveryKindIsWrittenBackAsItWasRead() {
        val type = serializer<JobEvent<JobCompleteCommand>>()
        for (event in events) {
            val back = wireJson.encodeToJsonElement(type, wireJson.decodeFromJsonElement(type, event))
            assertTrue(sameJson(event, back), "$event was written back as $back")
        }
        assertEquals(words("JobEventKind"), events.map { it.jsonObject.getValue("kind").jsonPrimitive.content }.toSet())
    }

    @Test
    fun aCacheStateOfEveryStatusSaysItsStatus() {
        // CacheState is never JSON: a failed one holds the SDK's own error. Its branches are read by `status`.
        val states: List<CacheState<Int>> = listOf(CacheState.Pending, CacheState.Ready(7), CacheState.Failed(IllegalStateException("the fetch failed")))
        assertEquals(words("CacheStatus"), states.map { wireJson.encodeToJsonElement(serializer<CacheStatus>(), it.status).jsonPrimitive.content }.toSet())
        assertEquals(states.size, states.map { it.status }.toSet().size, "each branch says a status of its own")
    }
}
