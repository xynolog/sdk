package xynolog.storage

import kotlinx.serialization.SerializationException
import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.builtins.MapSerializer
import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.long
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import org.junit.jupiter.api.assertThrows
import xynolog.Timings
import xynolog.cache.Cache
import xynolog.identifiers.ResourceId
import xynolog.registry.cacheKey
import xynolog.testing.SharedStorage
import xynolog.types.AccessToken
import xynolog.types.HttpStatus
import xynolog.types.JobProgress
import xynolog.types.ResourceDescriptor
import xynolog.types.wireJson

private val KEY = cacheKey("kb", "the key of jo", "resource")
private val RESOURCE = ResourceId("res-1")

private fun persister(storage: SessionStorage, version: Long = 1) =
    StoragePersister(storage, KEY, ResourceId.serializer(), ResourceDescriptor.serializer(), version)

private fun descriptor(resource: ResourceId, name: String = "A resource"): JsonObject =
    Json.parseToJsonElement("""{"@context":"https://schema.org","@id":"${resource.value}","name":"$name","representations":[]}""").jsonObject

private fun described(resource: ResourceId, name: String = "A resource"): ResourceDescriptor = wireJson.decodeFromJsonElement(ResourceDescriptor.serializer(), descriptor(resource, name))

/** Save `entries` as a cache hands them over: each value as the persister wrote it. */
private fun <K : Any, V : Any> StoragePersister<K, V>.keep(entries: Map<K, V>): Unit = save(entries.mapValues { (key, value) -> written(key, value) })

private fun SessionStorage.document(): JsonObject = Json.parseToJsonElement(checkNotNull(get(KEY))).jsonObject

private fun JsonObject.entries(): List<JsonArray> = getValue("entries").jsonArray.map { it.jsonArray }

/** Where a client keeps what must outlive it: text under a key, and one cache's values as one document there. */
class StorageTest {
    @Test
    fun storageInMemoryHoldsTextByKey() {
        val storage = MemoryStorage()
        assertNull(storage.get("a"))
        storage.set("a", "one")
        storage.set("b", "two")
        storage.set("a", "three")
        assertEquals("three" to "two", storage.get("a") to storage.get("b"))
        storage.delete("a")
        storage.delete("never there")
        assertEquals(null to "two", storage.get("a") to storage.get("b"))
    }

    @Test
    fun anUpdateIsGivenWhatIsStoredAndStoresWhatItSays() {
        val storage = MemoryStorage()
        val given = mutableListOf<String?>()
        val appended = { stored: String? ->
            given += stored
            "${stored.orEmpty()}+"
        }
        storage.update("a", appended)
        storage.update("a", appended)
        assertEquals(listOf(null, "+"), given)
        assertEquals("++", storage.get("a"))
        // Saying nothing removes the key.
        storage.update("a") { null }
        assertNull(storage.get("a"))
    }

    @Test
    fun storageInMemoryHasNoOtherContextToHear() {
        assertNull(MemoryStorage().subscribe { _, _ -> })
    }

    @Test
    fun eachContextOfASharedStorageHearsWhatTheOthersWriteAndNeverWhatItWrites() {
        val here = SharedStorage()
        val there = here.context()
        val elsewhere = here.context()
        val heardHere = mutableListOf<Pair<String, String?>>()
        val heardThere = mutableListOf<Pair<String, String?>>()
        here.subscribe { key, value -> heardHere += key to value }
        val stopThere = checkNotNull(there.subscribe { key, value -> heardThere += key to value })

        here.set("a", "one")
        there.update("a") { stored -> "$stored, two" }
        elsewhere.delete("a")

        // Every context reads the same values.
        assertEquals(listOf<String?>(null, null, null), listOf(here.get("a"), there.get("a"), elsewhere.get("a")))
        assertEquals(listOf("a" to "one, two", "a" to null), heardHere)
        assertEquals(listOf("a" to "one", "a" to null), heardThere)

        // A subscription that has ended hears nothing.
        stopThere.close()
        elsewhere.set("b", "three")
        assertEquals(listOf("a" to "one", "a" to null), heardThere)
        assertEquals("b" to "three", heardHere.last())
        assertEquals("three", there.get("b"))
    }

    @Test
    fun aCachesValuesAreKeptAsOneDocumentAsTheWireHadThemAndComeBackAsTheyWere() {
        val storage = MemoryStorage()
        assertNull(persister(storage).load())
        val before = System.currentTimeMillis()
        persister(storage).keep(mapOf(RESOURCE to described(RESOURCE)))
        val document = storage.document()
        assertEquals(setOf("version", "entries"), document.keys)
        assertEquals(1L, document.getValue("version").jsonPrimitive.long)
        val (entry) = document.entries()
        assertEquals(listOf(Json.parseToJsonElement("\"res-1\""), descriptor(RESOURCE)), entry.take(2))
        assertTrue(entry[2].jsonPrimitive.long >= before)
        assertEquals(mapOf(RESOURCE to described(RESOURCE)), persister(storage).load())
    }

    @Test
    fun anEntryKeepsTheTimeItsValueWasReceived() {
        val storage = MemoryStorage()
        val keeping = persister(storage)
        val other = ResourceId("res-2")
        fun times() = storage.document().entries().associate { it[0].jsonPrimitive.content to it[2].jsonPrimitive.long }

        keeping.keep(mapOf(RESOURCE to described(RESOURCE)))
        val first = times().getValue("res-1")
        Thread.sleep(5)
        keeping.keep(mapOf(RESOURCE to described(RESOURCE), other to described(other)))
        // A value that has not changed keeps its time; one that is new is written now.
        assertEquals(first, times().getValue("res-1"))
        assertTrue(times().getValue("res-2") > first)
        // A value that changed is written now; one that is gone is gone.
        val second = times().getValue("res-2")
        Thread.sleep(5)
        keeping.keep(mapOf(other to described(other, "Renamed")))
        assertEquals(setOf("res-2"), times().keys)
        assertTrue(times().getValue("res-2") > second)
        // The next life's persister knows when each was received from the document, not from having written it.
        val renamedAt = times().getValue("res-2")
        val later = persister(storage)
        assertEquals(mapOf(other to described(other, "Renamed")), later.load())
        Thread.sleep(5)
        later.keep(mapOf(other to described(other, "Renamed"), RESOURCE to described(RESOURCE)))
        assertEquals(renamedAt, times().getValue("res-2"))
        assertTrue(times().getValue("res-1") > renamedAt)
    }

    @TestFactory
    fun aDocumentThatIsNotOneOfThisVersionReadsAsNothingKept(): List<DynamicTest> {
        val kept = """["res-1", ${descriptor(RESOURCE)}, 5]"""
        fun beside(entry: String) = """{"version": 1, "entries": [$kept, $entry]}"""
        return listOf(
            "not json",
            "[1, 2]",
            """{"version": 2, "entries": []}""",
            """{"version": "1", "entries": []}""",
            """{"entries": []}""",
            """{"version": 1}""",
            """{"version": 1, "entries": {"res-1": {}}}""",
            // An entry that is not a key, a value and a whole number of at least 0 is no entry, and the document no document.
            beside("""["res-4", {"@context": "https://schema.org", "@id": "res-4", "name": "n", "representations": []}]"""),
            beside("""["res-5", {"@context": "https://schema.org", "@id": "res-5", "name": "n", "representations": []}, "when"]"""),
            beside("""["res-6", {"@context": "https://schema.org", "@id": "res-6", "name": "n", "representations": []}, true]"""),
            beside("""["res-7", {"@context": "https://schema.org", "@id": "res-7", "name": "n", "representations": []}, -1]"""),
            beside("""["res-8", {"@context": "https://schema.org", "@id": "res-8", "name": "n", "representations": []}, 5.5]"""),
            beside("\"res-9\""),
        ).map { stored ->
            DynamicTest.dynamicTest(stored) {
                val storage = MemoryStorage()
                storage.set(KEY, stored)
                assertNull(persister(storage).load())
                // And a persister of another version reads this one's as nothing kept.
                storage.set(KEY, """{"version": 1, "entries": []}""")
                assertEquals(emptyMap<ResourceId, ResourceDescriptor>(), persister(storage).load())
                assertNull(persister(storage, version = 2).load())
            }
        }
    }

    @Test
    fun aVersionAndAStampAreTheDoubleNearestTheirTextWhateverTheirExponent() {
        val storage = MemoryStorage()
        // Each is 0, as a number whose exponent no 64-bit integer holds is (json/number-cases.json).
        storage.set(KEY, """{"version": 0e9223372036854775808, "entries": [["res-1", ${descriptor(RESOURCE)}, 1e-9223372036854775809]]}""")
        val keeping = persister(storage, version = 0)
        assertEquals(mapOf(RESOURCE to described(RESOURCE)), keeping.load())
        assertNull(persister(storage, version = 1).load())
        // The value unchanged keeps its stamp, written by the number rule.
        keeping.keep(mapOf(RESOURCE to described(RESOURCE)))
        assertEquals("0", storage.document().entries().single()[2].toString())
    }

    @Test
    fun anEntryWhoseKeyOrValueIsNotThisCachesIsSkippedAndTheRestAreKept() {
        val storage = MemoryStorage()
        val entries = listOf(
            """["not an id", {"@context": "https://schema.org", "@id": "res-9", "name": "n", "representations": []}, 5]""",
            """["res-3", {"name": "a description with no id"}, 5]""",
            // The decoder reads the null as absent; the table allows a description only a text.
            """["res-4", {"@context": "https://schema.org", "@id": "res-4", "name": "n", "description": null, "representations": []}, 5]""",
            """["res-1", ${descriptor(RESOURCE)}, 5]""",
        )
        storage.set(KEY, """{"version": 1, "entries": [${entries.joinToString(", ")}]}""")
        assertEquals(mapOf(RESOURCE to described(RESOURCE)), persister(storage).load())
    }

    @Test
    fun aValueTheWriterRefusesIsRefusedInTheCallThatPutsItInTheCacheAndTheCacheIsLeftAsItWas() {
        val storage = MemoryStorage()
        val cache = Cache<String, JobProgress>({ key -> throw AssertionError("a cache that is only written fetched $key") }, StoragePersister(storage, KEY, String.serializer(), JobProgress.serializer(), 1))
        val refused = assertThrows<SerializationException> { cache.set("job-1", JobProgress(percentage = Double.NaN)) }
        assertEquals("NaN is no JSON number", refused.message)
        assertEquals(null to emptyList<String>(), cache.get("job-1") to cache.keys())
        cache.set("job-1", JobProgress(percentage = 50.0))
        assertThrows<SerializationException> { cache.patch("job-1") { JobProgress(percentage = Double.POSITIVE_INFINITY) } }
        assertEquals(JobProgress(percentage = 50.0), cache.get("job-1"))
        // Closing saves what is owed: what the cache holds, never what it refused.
        cache.close()
        assertEquals(listOf("""["job-1",{"percentage":50}]"""), storage.document().entries().map { JsonArray(it.take(2)).toString() })
    }

    @Test
    fun aValueThatIsNoShapeOfTheProtocolIsRefusedAsThePersisterIsMade() {
        assertThrows<IllegalArgumentException> {
            StoragePersister(MemoryStorage(), KEY, ResourceId.serializer(), MapSerializer(String.serializer(), Int.serializer()), 1)
        }
    }

    @Test
    fun aStoredValueOfASchemaThatHoldsATextOrANumberIsHeldToItsOwnSchema() {
        // A schema whose value is a text or a number is a type of its own, held to what its schema states, not only to its kind.
        val storage = MemoryStorage()
        storage.set("held-token", """{"version": 1, "entries": [["good", "token", 5], ["empty", "", 5]]}""")
        storage.set("held-status", """{"version": 1, "entries": [["good", 404, 5], ["low", 99, 5]]}""")
        assertEquals(
            mapOf("good" to AccessToken("token")),
            StoragePersister(storage, "held-token", String.serializer(), AccessToken.serializer(), 1).load(),
            "An access token is at least one character",
        )
        assertEquals(
            mapOf("good" to HttpStatus(404)),
            StoragePersister(storage, "held-status", String.serializer(), HttpStatus.serializer(), 1).load(),
            "An HTTP status is at least 100",
        )
    }

    @Test
    fun aListOfIdsIsHeldToEachIdsPattern() {
        val storage = MemoryStorage()
        val ids = ListSerializer(ResourceId.serializer())
        // An id its pattern refuses makes a value the cache never kept.
        storage.set(KEY, """{"version": 1, "entries": [["res-1", ["res 2"], 5], ["res-3", ["res-3"], 5]]}""")
        assertEquals(mapOf(ResourceId("res-3") to listOf(ResourceId("res-3"))), StoragePersister(storage, KEY, ResourceId.serializer(), ids, 1).load())
    }

    @Test
    fun aDocumentTooLargeLosesTheEntriesReceivedLongestAgoUntilItFits() {
        val ids = (1..4).map { ResourceId("res-$it") }
        // Named at such length that a document of three of them fits, and one of four does not.
        val long = "x".repeat(Timings.MAX_STORED_BYTES_COUNT.toInt() / 3 - 1_000)
        val values = ids.associateWith { described(it, long) }
        fun kept(storage: SessionStorage) = storage.document().entries().map { it[0].jsonPrimitive.content }

        val storage = MemoryStorage()
        val keeping = persister(storage)
        // Written at different times, the second-written first in the mapping.
        keeping.keep(mapOf(ids[0] to values.getValue(ids[0])))
        Thread.sleep(5)
        keeping.keep(linkedMapOf(ids[1] to values.getValue(ids[1]), ids[0] to values.getValue(ids[0])))
        Thread.sleep(5)
        keeping.keep(linkedMapOf(ids[2] to values.getValue(ids[2]), ids[1] to values.getValue(ids[1]), ids[0] to values.getValue(ids[0])))
        assertEquals(ids.take(3).map { it.value }, kept(storage).sorted())
        // A fourth does not fit: the one written longest ago goes, wherever the mapping has it.
        Thread.sleep(5)
        keeping.keep(linkedMapOf(ids[3] to values.getValue(ids[3]), ids[2] to values.getValue(ids[2]), ids[1] to values.getValue(ids[1]), ids[0] to values.getValue(ids[0])))
        assertEquals(listOf("res-2", "res-3", "res-4"), kept(storage))

        // A document no entry fits in keeps none, and is still a document.
        val alone = MemoryStorage()
        persister(alone).keep(mapOf(ids[0] to described(ids[0], "x".repeat(Timings.MAX_STORED_BYTES_COUNT.toInt()))))
        assertEquals(emptyList<String>(), kept(alone))
        assertEquals(emptyMap<ResourceId, ResourceDescriptor>(), persister(alone).load())
    }
}
