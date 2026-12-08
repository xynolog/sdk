package xynolog.namespaces

import kotlinx.serialization.descriptors.SerialDescriptor
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.serializer
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertInstanceOf
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.cache.Cache
import xynolog.descriptorOf
import xynolog.protocoldata.ProtocolData
import xynolog.types.ClientRefreshQueriesItem
import xynolog.types.ClientRefreshQueriesItemAsks
import xynolog.types.ClientRefreshQueriesItemAsksValue
import xynolog.types.ClientRefreshQueriesItemReads
import xynolog.types.ClientRefreshQueriesItemReadsValue
import xynolog.types.wireJson
import java.lang.reflect.ParameterizedType

private val queries = ProtocolData.clientRefresh(PROTOCOL).queries

/** A query's name, and its row's `value`: the `$ref` that says what its cache holds. */
private fun namedValue(row: ClientRefreshQueriesItem): Pair<String, JsonObject> = when (row) {
    is ClientRefreshQueriesItemAsks -> row.name to wireJson.encodeToJsonElement(ClientRefreshQueriesItemAsksValue.serializer(), row.value).jsonObject
    is ClientRefreshQueriesItemReads -> row.name to wireJson.encodeToJsonElement(ClientRefreshQueriesItemReadsValue.serializer(), row.value).jsonObject
}

/** What Live's cache of the query named `query` holds for a key, as Kotlin decodes it: the cache's value type. */
private fun heldBy(query: String): SerialDescriptor {
    val cache = assertInstanceOf(ParameterizedType::class.java, Live::class.java.getDeclaredField(query).genericType, "Live's $query")
    assertEquals(Cache::class.java, cache.rawType, "Live's $query is no cache")
    return serializer(cache.actualTypeArguments[1]).descriptor
}

/**
 * What each live query's cache holds, as protocol/specs/src/client/refresh.json's
 * `value` says: Live's cache of each query, by the query's name, holds the
 * component, or the member within one, that the query's row names. A query
 * the table gains fails here until Live has a cache of it by its name, and a
 * row that comes to name another value fails until its cache holds that one.
 * StoredTest holds the queries a session keeps to the same `value`.
 */
class QueryValuesTest {
    @TestFactory
    fun eachQuerysCacheHoldsWhatItsRowSaysItsValueIs(): List<DynamicTest> = queries.map { row ->
        val (query, value) = namedValue(row)
        DynamicTest.dynamicTest(query) {
            assertEquals(descriptorOf(value), heldBy(query), query)
        }
    }
}
