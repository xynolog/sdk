package xynolog.types

import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.serializer
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test
import xynolog.cache.status
import xynolog.schemaNamed

/**
 * The generic client type, which no channel carries and so no corpus walk
 * reads: it has a branch for every word its discriminator's schema states, so
 * a branch Protocol adds fails here until it is read.
 */
class ClientTypesRoundTripTest {
    /** The words a client type's discriminator states: its schema's enum. */
    private fun words(schema: String): Set<String> =
        schemaNamed(schema).jsonObject.getValue("enum").jsonArray.map { it.jsonPrimitive.content }.toSet()

    @Test
    fun aCacheStateOfEveryStatusSaysItsStatus() {
        // CacheState is never JSON: a failed one holds the SDK's own error. Its branches are read by `status`.
        val states: List<CacheState<Int>> = listOf(CacheState.Pending, CacheState.Ready(7), CacheState.Failed(IllegalStateException("the fetch failed")))
        assertEquals(words("CacheStatus"), states.map { wireJson.encodeToJsonElement(serializer<CacheStatus>(), it.status).jsonPrimitive.content }.toSet())
        assertEquals(states.size, states.map { it.status }.toSet().size, "each branch says a status of its own")
    }
}
