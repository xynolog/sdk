package xynolog.storage

import kotlinx.coroutines.CoroutineExceptionHandler
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.withTimeoutOrNull
import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.serializer
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.cache.Cache
import xynolog.cache.PERSISTED_QUERIES
import xynolog.protocoldata.ProtocolData
import xynolog.protocoldata.SessionCacheCasesCasesItem
import xynolog.protocoldata.SessionCacheCasesRefusedWritesItem
import xynolog.protocoldata.SessionCacheCasesWritesItem
import xynolog.registry.KeptQuery
import xynolog.registry.lastEventIdKey
import xynolog.types.PersistedEventId
import xynolog.types.wireJson
import java.io.IOException
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean

private val table = ProtocolData.sessionCacheCases(PROTOCOL)
private val stored = ProtocolData.sessionStored(PROTOCOL)

/** The knowledge base, and the key of the person, the runner's persistence keeps its queries and its places for. */
private const val KB = "kb-a"
private const val PERSON = "the key of jo"

/** Where stored.json says the document of the query named `query` is kept. */
private fun documentKey(query: String): String = "${stored.cacheKeyPrefix.prefix}$KB.$PERSON.$query"

/** What Kotlin keeps the query named `query` as: the one of the queries the refresh table marks persisted. */
private fun keptAs(query: String): KeptQuery<*, *> = PERSISTED_QUERIES.single { it.query.wire == query }

/** What a case keeps under its key: `json`, its `stored`, as its JSON text, or `text`, its `storedText`, as it is. A case states one of them. */
private fun textOf(json: JsonElement?, text: String?): String = when {
    json != null && text == null -> json.toString()
    json == null && text != null -> text
    else -> throw AssertionError("a case states one of stored and storedText")
}

/** A value the table states as a list of text, as the wire has it. */
private fun texts(value: List<String>): JsonElement = wireJson.encodeToJsonElement(ListSerializer(String.serializer()), value)

/** The members of `written`, the document a row says a save writes, as its type writes it. */
private inline fun <reified W> membersOf(written: W): Set<String> = wireJson.encodeToJsonElement(serializer<W>(), written).jsonObject.keys

/**
 * A row of `cases`, whichever query's it is: its name and its query, what is
 * kept under the query's key before the load (its `stored` or its
 * `storedText`), and the entries the load keeps, each key and value as the
 * wire has it.
 */
private class Load(val name: String, val query: String, val stored: JsonElement?, val storedText: String?, val kept: Map<JsonElement, JsonElement>)

/**
 * A row of `writes` or of `refusedWrites`, whichever query's it is: its name
 * and its query, the entries the cache holds once its answers came, and the
 * document its save writes: its members, its version, and its entries. Each
 * key and value is as the wire has it.
 */
private class Save(val name: String, val query: String, val held: Map<JsonElement, JsonElement>, val members: Set<String>, val version: Long, val entries: Map<JsonElement, JsonElement>)

private val loads: List<Load> = table.cases.map { case ->
    when (case) {
        is SessionCacheCasesCasesItem.Resource -> case.value.run { Load(name, query, stored, storedText, kept.associate { JsonPrimitive(it.key) to it.value }) }
        is SessionCacheCasesCasesItem.Annotations -> case.value.run { Load(name, query, stored, storedText, kept.associate { JsonPrimitive(it.key) to it.value }) }
        is SessionCacheCasesCasesItem.Annotation -> case.value.run { Load(name, query, stored, storedText, kept.associate { JsonPrimitive(it.key) to it.value }) }
        is SessionCacheCasesCasesItem.EntityTypes -> case.value.run { Load(name, query, stored, storedText, kept.associate { JsonPrimitive(it.key) to texts(it.value) }) }
        is SessionCacheCasesCasesItem.TagSchemas -> case.value.run { Load(name, query, stored, storedText, kept.associate { JsonPrimitive(it.key) to JsonArray(it.value) }) }
    }
}

private val saves: List<Save> = table.writes.map { case ->
    when (case) {
        is SessionCacheCasesWritesItem.Resource -> case.value.run {
            Save(name, query, held.associate { JsonPrimitive(it.key) to it.value }, membersOf(written), written.version, written.entries.associate { JsonPrimitive(it.key) to it.value })
        }
        is SessionCacheCasesWritesItem.Annotations -> case.value.run {
            Save(name, query, held.associate { JsonPrimitive(it.key) to it.value }, membersOf(written), written.version, written.entries.associate { JsonPrimitive(it.key) to it.value })
        }
        is SessionCacheCasesWritesItem.Annotation -> case.value.run {
            Save(name, query, held.associate { JsonPrimitive(it.key) to it.value }, membersOf(written), written.version, written.entries.associate { JsonPrimitive(it.key) to it.value })
        }
        is SessionCacheCasesWritesItem.EntityTypes -> case.value.run {
            Save(name, query, held.associate { JsonPrimitive(it.key) to texts(it.value) }, membersOf(written), written.version, written.entries.associate { JsonPrimitive(it.key) to texts(it.value) })
        }
        is SessionCacheCasesWritesItem.TagSchemas -> case.value.run {
            Save(name, query, held.associate { JsonPrimitive(it.key) to JsonArray(it.value) }, membersOf(written), written.version, written.entries.associate { JsonPrimitive(it.key) to JsonArray(it.value) })
        }
    }
}

private val refusedSaves: List<Save> = table.refusedWrites.map { case ->
    when (case) {
        is SessionCacheCasesRefusedWritesItem.Resource -> case.value.run {
            Save(name, query, held.associate { JsonPrimitive(it.key) to it.value }, membersOf(written), written.version, written.entries.associate { JsonPrimitive(it.key) to it.value })
        }
        is SessionCacheCasesRefusedWritesItem.Annotations -> case.value.run {
            Save(name, query, held.associate { JsonPrimitive(it.key) to it.value }, membersOf(written), written.version, written.entries.associate { JsonPrimitive(it.key) to it.value })
        }
        is SessionCacheCasesRefusedWritesItem.Annotation -> case.value.run {
            Save(name, query, held.associate { JsonPrimitive(it.key) to it.value }, membersOf(written), written.version, written.entries.associate { JsonPrimitive(it.key) to it.value })
        }
        is SessionCacheCasesRefusedWritesItem.EntityTypes -> case.value.run {
            Save(name, query, held.associate { JsonPrimitive(it.key) to texts(it.value) }, membersOf(written), written.version, written.entries.associate { JsonPrimitive(it.key) to texts(it.value) })
        }
        is SessionCacheCasesRefusedWritesItem.TagSchemas -> case.value.run {
            Save(name, query, held.associate { JsonPrimitive(it.key) to JsonArray(it.value) }, membersOf(written), written.version, written.entries.associate { JsonPrimitive(it.key) to JsonArray(it.value) })
        }
    }
}

private fun assertSameEntries(expected: Map<JsonElement, JsonElement>, actual: Map<JsonElement, JsonElement>) {
    assertEquals(expected.keys, actual.keys)
    for ((key, value) in expected) assertEquals(value, actual.getValue(key), "$key: $value is not ${actual.getValue(key)}")
}

/** That `document` is the document a case says is `written`: its members and its version the case's, its entries compared as a map, and each entry's stamp a whole number of at least 0. */
private fun assertWrittenAsTheTableSays(expected: Save, document: JsonObject) {
    assertEquals(expected.members, document.keys)
    assertEquals(JsonPrimitive(expected.version), document.getValue("version"))
    val entries = document.getValue("entries").jsonArray.map { it.jsonArray }
    for (entry in entries) {
        assertEquals(3, entry.size, "$entry")
        val stamp = entry[2].jsonPrimitive
        val at = stamp.content.toBigDecimalOrNull()?.stripTrailingZeros()
        assertTrue(!stamp.isString && at != null && at.scale() <= 0 && at.signum() >= 0, "$stamp is no whole number of at least 0")
    }
    assertSameEntries(expected.entries, entries.associate { it[0] to it[1] })
}

/** What `kept`'s persister keeps of the document in `storage`, each key and value as the wire has it. Nothing kept is none. */
private fun <K : Any, V : Any> loaded(kept: KeptQuery<K, V>, storage: SessionStorage): Map<JsonElement, JsonElement> =
    kept.persister(CachePersistence(storage, KB, PERSON)).load().orEmpty().entries.associate { (key, value) ->
        wireJson.encodeToJsonElement(kept.key, key) to wireJson.encodeToJsonElement(kept.value, value)
    }

/** What a case's cache is answered for each key it holds: `held`, read as `kept`'s keys and values. */
private fun <K : Any, V : Any> answersOf(kept: KeptQuery<K, V>, held: Map<JsonElement, JsonElement>): Map<K, V> =
    held.entries.associate { (key, value) ->
        wireJson.decodeFromJsonElement(kept.key, key) to wireJson.decodeFromJsonElement(kept.value, value)
    }

/** The document `kept`'s cache writes when it has fetched `held` and is closed. */
private fun <K : Any, V : Any> written(kept: KeptQuery<K, V>, held: Map<JsonElement, JsonElement>): JsonObject {
    val storage = MemoryStorage()
    val answers = answersOf(kept, held)
    // The save is the one closing makes: nothing runs this dispatcher, so the cache's debounced save never falls due.
    val cache = Cache<K, V>({ key -> answers.getValue(key) }, kept.persister(CachePersistence(storage, KB, PERSON)), StandardTestDispatcher())
    runBlocking { answers.keys.forEach { cache.fetch(it) } }
    cache.close()
    return Json.parseToJsonElement(checkNotNull(storage.get(documentKey(kept.query.wire)))).jsonObject
}

/** A storage that refuses its first write of `refused`, keeping nothing of it, and takes every other write as `beneath` does. */
private class RefusingTheFirstWrite(private val beneath: SessionStorage, private val refused: String) : SessionStorage by beneath {
    private val asked = AtomicBoolean(false)

    /** Counted down once the write has been refused. */
    val refusal = CountDownLatch(1)

    private fun refuses(key: String): Boolean {
        if (key != refused || !asked.compareAndSet(false, true)) return false
        refusal.countDown()
        return true
    }

    override fun set(key: String, value: String) {
        if (refuses(key)) throw IOException("the storage refuses the write of $key")
        beneath.set(key, value)
    }

    override fun update(key: String, change: (String?) -> String?) {
        if (refuses(key)) throw IOException("the storage refuses the write of $key")
        beneath.update(key, change)
    }
}

/**
 * What a cache did with a write the storage refused: whether it still owed
 * its save once the write was refused; the document its closing wrote then,
 * over the storage that took it, or none; and what it threw into the context
 * it runs on, whose handler a cache a host makes hands the refusal its saving
 * met.
 */
private class AfterARefusal(val owed: Boolean, val written: JsonObject?, val thrown: List<Throwable>)

/** What `kept`'s cache, having fetched `held` over a storage that refuses the first write of its document, does with that refusal. */
private fun <K : Any, V : Any> writtenAfterARefusal(kept: KeptQuery<K, V>, held: Map<JsonElement, JsonElement>): AfterARefusal {
    val beneath = MemoryStorage()
    val storage = RefusingTheFirstWrite(beneath, documentKey(kept.query.wire))
    val answers = answersOf(kept, held)
    val thrown = CopyOnWriteArrayList<Throwable>()
    val context = Dispatchers.Default + CoroutineExceptionHandler { _, failure -> thrown += failure }
    // The first save is the one the answers owe, once they have stopped changing.
    val cache = Cache<K, V>({ key -> answers.getValue(key) }, kept.persister(CachePersistence(storage, KB, PERSON)), context)
    runBlocking { answers.keys.forEach { cache.fetch(it) } }
    assertTrue(storage.refusal.await(5, TimeUnit.SECONDS), "the cache never wrote its document")
    val owed = runBlocking {
        withTimeoutOrNull(1_000) {
            while (!cache.persistencePending) delay(5)
        } != null
    }
    cache.close()
    runBlocking {
        withTimeoutOrNull(1_000) {
            while (thrown.isEmpty()) delay(5)
        }
    }
    return AfterARefusal(owed, beneath.get(documentKey(kept.query.wire))?.let { Json.parseToJsonElement(it).jsonObject }, thrown.toList())
}

/**
 * What a client keeps of its queries and of its stream, and what it keeps of
 * what another client wrote, case by case (protocol/specs/src/session/cache-cases.json):
 * each case through the persister Kotlin keeps the case's query with, under
 * the key session/stored.json gives, over a storage in memory.
 */
class CacheCasesTest {
    @TestFactory
    fun aLoadKeepsWhatTheTableSays(): List<DynamicTest> = loads.map { case ->
        DynamicTest.dynamicTest(case.name) {
            val storage = MemoryStorage()
            storage.set(documentKey(case.query), textOf(case.stored, case.storedText))
            assertSameEntries(case.kept, loaded(keptAs(case.query), storage))
        }
    }

    @TestFactory
    fun aSaveWritesWhatTheTableSays(): List<DynamicTest> = saves.map { case ->
        DynamicTest.dynamicTest(case.name) {
            val document = written(keptAs(case.query), case.held)
            assertWrittenAsTheTableSays(case, document)
        }
    }

    @TestFactory
    fun aWriteTheStorageRefusesLeavesTheSaveOwedAndClosingWritesWhatTheTableSays(): List<DynamicTest> =
        refusedSaves.map { case ->
            DynamicTest.dynamicTest(case.name) {
                val query = case.query
                val after = writtenAfterARefusal(keptAs(query), case.held)
                assertTrue(after.owed, "the cache owes no save once the storage refused its write")
                assertWrittenAsTheTableSays(case, checkNotNull(after.written) { "closing wrote no document" })
                // The refusal its saving met, and nothing else, is what the cache threw into its context.
                assertEquals(listOf("the storage refuses the write of ${documentKey(query)}"), after.thrown.map { it.message }, "what the cache threw into its context")
            }
        }

    @TestFactory
    fun aLoadOfWhereTheStreamWasKeepsWhatTheTableSays(): List<DynamicTest> = table.places.map { case ->
        DynamicTest.dynamicTest(case.name) {
            val storage = MemoryStorage()
            storage.set("${stored.lastEventIdKeyPrefix.prefix}$KB.$PERSON", textOf(case.stored, case.storedText))
            val kept = CoupledBookmarks(storage, lastEventIdKey(KB, PERSON)).load()
            assertEquals(case.kept.mapValues { PersistedEventId(it.value) }, kept.value.mapKeys { it.key.value })
        }
    }
}
