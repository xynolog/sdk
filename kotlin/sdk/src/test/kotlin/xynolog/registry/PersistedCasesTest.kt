package xynolog.registry

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.async
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.test.TestCoroutineScheduler
import kotlinx.coroutines.test.UnconfinedTestDispatcher
import kotlinx.coroutines.withTimeout
import kotlinx.coroutines.withTimeoutOrNull
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.put
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertFalse
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.ClientTiming
import xynolog.PROTOCOL
import xynolog.TransportTiming
import xynolog.XynologClient
import xynolog.cache.PERSISTED_QUERIES
import xynolog.http.HttpSessionFactory
import xynolog.http.Realm
import xynolog.http.Said
import xynolog.http.firstOf
import xynolog.http.issued
import xynolog.http.sessionFromKept
import xynolog.http.tokenFor
import xynolog.identifiers.KbDid
import xynolog.identifiers.ResourceId
import xynolog.live.recorded
import xynolog.protocoldata.ProtocolData
import xynolog.protocoldata.SessionPersistedCasesBy
import xynolog.protocoldata.SessionPersistedCasesCrossTabItem
import xynolog.protocoldata.SessionPersistedCasesForgetItem
import xynolog.protocoldata.SessionPersistedCasesGateway
import xynolog.protocoldata.SessionPersistedCasesInProcessItem
import xynolog.protocoldata.SessionPersistedCasesRemoves
import xynolog.protocoldata.SessionPersistedCasesResumeFromItem
import xynolog.protocoldata.SessionPersistedCasesSignedIn
import xynolog.protocoldata.SessionPersistedCasesStartupItem
import xynolog.protocoldata.SessionPersistedCasesStored
import xynolog.session.OpenedSession
import xynolog.session.SessionSignals
import xynolog.signin.MemorySignIn
import xynolog.signin.SCRIPT_CLIENT_ID
import xynolog.storage.MemoryStorage
import xynolog.storage.SessionStorage
import xynolog.testing.ScriptedSessions
import xynolog.testing.SharedStorage
import xynolog.types.AccessToken
import xynolog.types.CacheState
import xynolog.types.HttpEndpoint
import xynolog.types.HttpEndpointProtocol
import xynolog.types.KbTarget
import xynolog.types.KnowledgeBase
import xynolog.types.ResourceDescriptor
import xynolog.types.StoredSession
import xynolog.types.UserResponse
import xynolog.types.wireJson
import java.net.URI
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean

private val cases = ProtocolData.sessionPersistedCases(PROTOCOL)

private fun JsonObject.text(name: String): String = getValue(name).jsonPrimitive.content

private fun JsonObject.textOrNull(name: String): String? = get(name)?.takeUnless { it is JsonNull }?.jsonPrimitive?.content

private val JO = cases.people.getValue("jo").personKey

/** The row of `keys` that states jo's keys on kb-a. */
private val joOnARow = cases.keys.single { it.kbId == KB_A && it.personKey == JO }

/** Every key of jo's on kb-a: the stream's places and each persisted query's. */
private val JO_ON_A: Set<String> = setOf(joOnARow.lastEventIdKey) + joOnARow.cacheKeys.values
private val JO_RESOURCE_ON_A: String = joOnARow.cacheKeys.getValue("resource")

/** What storage holds before each row of `forget`. */
private val FORGET_STORAGE: Map<String, String> = cases.forgetStorage

private val whoAmI: JsonObject = cases.whoAmI.jsonObject

private val prefixes: List<String> = ProtocolData.sessionStored(PROTOCOL).let { stored -> listOf(stored.lastEventIdKeyPrefix.prefix, stored.cacheKeyPrefix.prefix) }

private const val WHO = "/api/users/me"

/** What a gateway that cannot be reached answers: a refusal to answer, which a request is not refused again for. */
private val UNAVAILABLE = Said(503, buildJsonObject { put("error", "the gateway is unavailable") })

/** What the client of jo's, standing in for one closing with a save owed, writes as it closes. */
private const val WRITTEN_CLOSING = """{"version":1,"entries":[]}"""

/** The gateway's refusal of a token. */
private val REFUSED = Said(401, buildJsonObject { put("error", "invalid_token") })

/** The issuer's refusal to renew a token. */
private val NOT_RENEWED = Said(400, buildJsonObject { put("error", "invalid_grant") })

/** kb-a, at the realm's gateway. */
private fun Realm.kbA(): KnowledgeBase =
    KnowledgeBase(KB_A, "KB A", HttpEndpoint(host = "127.0.0.1", port = URI(origin).port.toLong(), protocol = HttpEndpointProtocol.Http), KbDid("did:web:kb.example.org"))

/** A sign-in kept for the browser client, renewed and revoked at the realm's issuer, naming `personKey`, or nobody for null. */
private fun Realm.signIn(personKey: String?, access: String = tokenFor("access"), refresh: String = "r1"): StoredSession =
    StoredSession(AccessToken(access), refresh, "xynolog-browser", "$origin/token", "$origin/revoke", personKey)

/** kb-a as a script's session reaches it, at the realm's gateway. */
private fun Realm.targetA(): KbTarget = kbA().let { KbTarget(it.id, it.label, it.endpoint) }

/** A script's sign-in, renewed at the realm's issuer, naming `personKey`, or nobody for null. */
private fun Realm.held(personKey: String?, access: String = tokenFor("access"), refresh: String = "r1"): StoredSession =
    StoredSession(AccessToken(access), refresh, SCRIPT_CLIENT_ID, "$origin/token", null, personKey)

/** kb-a's stored sign-in as the row's `signedIn` says, made by `signIn` for the person it names (null for nobody); null when nothing is stored. */
private fun signInOf(row: SessionPersistedCasesForgetItem, signIn: (String?) -> StoredSession): StoredSession? = when (row.signedIn) {
    SessionPersistedCasesSignedIn.Named -> signIn(JO)
    SessionPersistedCasesSignedIn.Unnamed -> signIn(null)
    SessionPersistedCasesSignedIn.None -> null
}

/** The knowledge base behind the realm's gateway: a read of any resource is answered with that resource named `fresh`, and it cannot say what it is. */
internal fun Realm.answersFresh() {
    onEmit = { emit ->
        val correlation = emit["correlationId"]?.jsonPrimitive?.content
        val payload = emit["payload"]?.jsonObject
        if (correlation != null && payload != null) {
            when (emit["channel"]?.jsonPrimitive?.content) {
                "browse:resource-requested" -> {
                    val resource = payload.getValue("resourceId").jsonPrimitive.content
                    reply(
                        correlation,
                        "browse:resource-result",
                        buildJsonObject {
                            put("resourceId", resource)
                            put(
                                "response",
                                buildJsonObject {
                                    put(
                                        "resource",
                                        buildJsonObject {
                                            put("@context", "https://schema.org/")
                                            put("@id", resource)
                                            put("name", "fresh")
                                            put("representations", JsonArray(emptyList()))
                                        },
                                    )
                                    put("lastSequence", 1)
                                },
                            )
                        },
                    )
                }
                "browse:kb-requested" -> reply(correlation, "browse:kb-failed", buildJsonObject { put("message", "this knowledge base cannot say what it is") })
            }
        }
    }
}

private fun Realm.reply(correlation: String, channel: String, payload: JsonObject) = send(
    buildJsonObject {
        put("channel", channel)
        put("payload", payload)
        put("correlationId", correlation)
    },
)

/** What the first stream to name `scope` said of it; null while none has. */
private fun Realm.scoped(scope: String): JsonObject? =
    subscriptions.flatMap { (it["scoped"] as? JsonArray).orEmpty() }.map { it.jsonObject }.firstOrNull { it["scope"]?.jsonPrimitive?.content == scope }

/** A storage in memory that says which keys it holds. No other context writes it. */
private class ListedStorage : SessionStorage {
    private val stored = ConcurrentHashMap<String, String>()

    fun keys(): Set<String> = stored.keys.toSet()

    override fun get(key: String): String? = stored[key]

    override fun set(key: String, value: String) {
        stored[key] = value
    }

    override fun delete(key: String) {
        stored.remove(key)
    }

    override fun update(key: String, change: (String?) -> String?) {
        stored.compute(key) { _, before -> change(before) }
    }

    override fun subscribe(onChange: (key: String, value: String?) -> Unit): AutoCloseable? = null
}

/**
 * A storage in memory whose first write under `held` waits, once it has begun,
 * until the test lets it go: whatever decided on the write, and whatever it was
 * checked against, came before. Every other write, and every delete, is made
 * at once. No other context writes it.
 */
private class HeldWrite(private val held: String) : SessionStorage {
    private val stored = ConcurrentHashMap<String, String>()
    private val waiting = AtomicBoolean(true)
    private val letGo = CountDownLatch(1)

    /** Complete once the write under `held` has begun, and waits. */
    val entered = CompletableDeferred<Unit>()

    /** Complete once that write has landed. */
    val landed = CompletableDeferred<Unit>()

    /** Let the write that waits land. */
    fun release(): Unit = letGo.countDown()

    private fun write(key: String, writing: () -> Unit) {
        if (key != held || !waiting.compareAndSet(true, false)) return writing()
        entered.complete(Unit)
        check(letGo.await(10, TimeUnit.SECONDS)) { "the write under $key was never let go" }
        writing()
        landed.complete(Unit)
    }

    override fun get(key: String): String? = stored[key]

    override fun set(key: String, value: String) = write(key) { stored[key] = value }

    override fun delete(key: String) {
        stored.remove(key)
    }

    override fun update(key: String, change: (String?) -> String?) = write(key) { stored.compute(key) { _, before -> change(before) } }

    override fun subscribe(onChange: (key: String, value: String?) -> Unit): AutoCloseable? = null
}

/** Whether jo's `resource` key on kb-a holds the value of res-1 the gateway gave. */
private fun savedIn(storage: SessionStorage): Boolean {
    val document = storage.get(JO_RESOURCE_ON_A)?.let { wireJson.parseToJsonElement(it).jsonObject }
    return document?.getValue("entries")?.jsonArray.orEmpty().map { it.jsonArray }.any { entry ->
        entry[0].jsonPrimitive.content == "res-1" && entry[1].jsonObject.text("name") == "fresh"
    }
}

/**
 * Scripted sessions, each of kb-a's over a stored sign-in that names jo
 * writing under jo's `resource` key on kb-a as it closes, as a client of jo's
 * closing with a save owed could. One over another sign-in is no client of
 * jo's, and writes nothing as it closes.
 */
private class ClosingWrites(private val scripted: ScriptedSessions, private val storage: SessionStorage) : SessionFactory by scripted {
    override suspend fun session(options: SessionFactoryOptions): OpenedSession {
        val josClient = options.kb.id == KB_A && storedSession(storage, KB_A)?.personKey == JO
        val opened = scripted.session(options)
        if (!josClient) return opened
        val writesAsItCloses = AutoCloseable {
            opened.close()
            storage.set(JO_RESOURCE_ON_A, WRITTEN_CLOSING)
        }
        return OpenedSession(opened.session, writesAsItCloses) { opened.stopKeeping() }
    }
}

/** Runs a client's work as it comes, on a clock that nothing moves: a save, which waits for a pause, is made only as the client closes. */
@OptIn(ExperimentalCoroutinesApi::class)
internal fun onAStoppedClock(): CoroutineDispatcher = UnconfinedTestDispatcher(TestCoroutineScheduler())

/** A collector of a resource's query, which holds the resource's scope until it is closed. */
private class Watching(client: XynologClient, id: String, scope: CoroutineScope) : AutoCloseable {
    private val states = Channel<CacheState<ResourceDescriptor>>(Channel.UNLIMITED)

    /** Complete once the first state has been given. */
    val begun = CompletableDeferred<Unit>()
    private val collecting = scope.launch {
        client.browse.resource(ResourceId(id)).collect {
            states.send(it)
            begun.complete(Unit)
        }
    }

    /** `kept` when the first state given is what was kept, `fresh` when the first value given is the gateway's answer; otherwise, what was given. */
    suspend fun given(): String = withTimeout(10_000) {
        val shown = mutableListOf<CacheState<ResourceDescriptor>>()
        while (shown.lastOrNull() !is CacheState.Ready) shown += states.receive()
        val name = (shown.last() as CacheState.Ready).value.name
        when {
            name == "kept" && shown.size == 1 -> "kept"
            name == "fresh" -> "fresh"
            else -> "$shown"
        }
    }

    override fun close(): Unit = collecting.cancel()
}

/**
 * What a client keeps of one person, and when it is read, written and deleted
 * (protocol/specs/src/session/persisted-cases.json): the keys of each person,
 * what forgetting a saved sign-in deletes, whichever way it is forgotten, what
 * a registry's session over HTTP reads and records as it starts, what it
 * writes once another context has written its knowledge base's sign-in,
 * what a script's session writes once its sign-in has been changed through
 * what holds it, and which event ids become the place a scope resumes from.
 */
class PersistedCasesTest {
    @Test
    fun everyPartOfTheTableTheRunnerRunsStatesRows() {
        val parts = listOf(cases.people.keys, cases.keys, cases.forgetStorage.keys, cases.forget, cases.startupStorage.keys, cases.startup, cases.crossTab, cases.inProcess, cases.resumeFrom)
        assertTrue(parts.all { it.isNotEmpty() }, "a part of the table states no rows")
    }

    @TestFactory
    fun eachPersonsKeysAreTheTables(): List<DynamicTest> = cases.people.map { (name, person) ->
        DynamicTest.dynamicTest("the key of $name") { assertEquals(person.personKey, personKey(person.did)) }
    } + cases.keys.map { row ->
        DynamicTest.dynamicTest(row.why) {
            val kbId = row.kbId
            val person = personKey(row.did)
            assertEquals(row.personKey, person)
            assertEquals(row.lastEventIdKey, lastEventIdKey(kbId, person))
            val stated = row.cacheKeys
            // The queries kept are exactly the row's, in its order.
            assertEquals(stated.keys.toList(), PERSISTED_QUERIES.map { it.query.wire })
            for (query in PERSISTED_QUERIES.map { it.query.wire }) assertEquals(stated.getValue(query), cacheKey(kbId, person, query), query)
        }
    }

    @TestFactory
    fun forgettingASignInDeletesWhatTheTableSays(): List<DynamicTest> = cases.forget.map { row ->
        DynamicTest.dynamicTest(row.why) { forget(row) }
    }

    @TestFactory
    fun aRegistrysSessionStartsAsTheTableSays(): List<DynamicTest> = cases.startup.map { row ->
        DynamicTest.dynamicTest(row.why) { startup(row) }
    }

    @TestFactory
    fun aSignInAnotherContextWritesIsHeededAsTheTableSays(): List<DynamicTest> = cases.crossTab.map { row ->
        DynamicTest.dynamicTest(row.why) { crossTab(row) }
    }

    @TestFactory
    fun aSignInChangedThroughWhatHoldsItIsHeededAsTheTableSays(): List<DynamicTest> = cases.inProcess.map { row ->
        DynamicTest.dynamicTest(row.why) { inProcess(row) }
    }

    @TestFactory
    fun aScopeResumesFromThePlaceTheTableSays(): List<DynamicTest> = cases.resumeFrom.map { row ->
        DynamicTest.dynamicTest(row.why) { resumeFrom(row) }
    }

    private fun forget(row: SessionPersistedCasesForgetItem) {
        when (row.by) {
            SessionPersistedCasesBy.SignOut, SessionPersistedCasesBy.Removal, SessionPersistedCasesBy.SignIn -> forgetByTheRegistry(row, row.by)
            SessionPersistedCasesBy.Expiry, SessionPersistedCasesBy.Refusal -> forgetAsTheSessionEnds(row, row.by)
        }
    }

    /**
     * The registry signs out of kb-a, removes it, or signs in to it again with
     * a new sign-in. kb-a and kb-b are registered, and kb-b is active unless
     * the row has kb-a open: then kb-a's session, standing in for jo's client,
     * writes as it closes. After a new sign-in, kb-a's stored sign-in is it.
     */
    private fun forgetByTheRegistry(row: SessionPersistedCasesForgetItem, by: SessionPersistedCasesBy): Unit = runBlocking {
        assertNull(row.stored, "a ${by.value} row states no token")
        val storage = MemoryStorage()
        for ((key, value) in FORGET_STORAGE) storage.set(key, value)
        saveKnowledgeBases(storage, listOf(kbOfA(), kbOfB()))
        val open = row.open
        storage.set(ACTIVE_KEY, if (open) KB_A else KB_B)
        signInOf(row) { person -> tokens("r").copy(personKey = person) }?.let { storeSession(storage, KB_A, it) }
        val scripted = ScriptedSessions(ClientTiming(), TransportTiming()).also { it.saysWho(wireJson.decodeFromJsonElement(UserResponse.serializer(), whoAmI)) }
        XynologBrowser(XynologBrowserConfig(storage, ClosingWrites(scripted, storage))).use { browser ->
            if (open) assertEquals(KB_A, live(browser).kb.id)
            when (by) {
                SessionPersistedCasesBy.SignOut -> browser.signOut(KB_A)
                SessionPersistedCasesBy.Removal -> browser.removeKb(KB_A)
                SessionPersistedCasesBy.SignIn -> {
                    val replacing = tokens("r-new", tokenFor("new"))
                    browser.signIn(KB_A, replacing)
                    assertEquals(replacing, storedSession(storage, KB_A), "kb-a's stored sign-in is the new one")
                }
                SessionPersistedCasesBy.Expiry, SessionPersistedCasesBy.Refusal -> throw AssertionError("by ${by.value} is the session's own ending, not the registry's")
            }
        }
        forgotten(row, storage)
    }

    /**
     * kb-a's session, the registry's own over HTTP, finds the token the row
     * says, and its gateway and issuer answer so that it ends: the issuer
     * refusing to renew the token (`expiry`), or the gateway refusing the token
     * the issuer renewed (`refusal`). It ends as it starts, so the registry
     * shows it once its sign-in is forgotten.
     */
    private fun forgetAsTheSessionEnds(row: SessionPersistedCasesForgetItem, by: SessionPersistedCasesBy): Unit = runBlocking {
        assertTrue(row.open, "a session that ends is kb-a's active one")
        Realm().use { realm ->
            val access = when (row.stored) {
                // Renewed before the gateway is asked.
                SessionPersistedCasesStored.Expired -> tokenFor("access", -10)
                // Renewed once the gateway refuses it.
                SessionPersistedCasesStored.Unexpired -> tokenFor("access").also { realm.script(WHO, REFUSED) }
                null -> throw AssertionError("a ${by.value} row states no token kb-a's session finds")
            }
            when (by) {
                SessionPersistedCasesBy.Expiry -> realm.script("/token", NOT_RENEWED)
                SessionPersistedCasesBy.Refusal -> {
                    realm.script("/token", issued(tokenFor("renewed"), "r2"))
                    realm.script(WHO, REFUSED)
                }
                SessionPersistedCasesBy.SignOut, SessionPersistedCasesBy.Removal, SessionPersistedCasesBy.SignIn -> throw AssertionError("by ${by.value} is the registry's, not the session's own ending")
            }
            val storage = MemoryStorage()
            for ((key, value) in FORGET_STORAGE) storage.set(key, value)
            saveKnowledgeBases(storage, listOf(realm.kbA()))
            storage.set(ACTIVE_KEY, KB_A)
            val signIn = checkNotNull(signInOf(row) { person -> realm.signIn(person, access) }) { "a session over nothing stored has no sign-in to forget" }
            storeSession(storage, KB_A, signIn)
            XynologBrowser(XynologBrowserConfig(storage, HttpSessionFactory(ClientTiming(), TransportTiming()))).use { browser ->
                live(browser)
                assertNull(storedSession(storage, KB_A), "kb-a's session ended without forgetting its sign-in")
            }
            forgotten(row, storage)
        }
    }

    /** Once kb-a's client has closed: what the row removes holds nothing, and every other key of `forgetStorage` holds what it held. */
    private fun forgotten(row: SessionPersistedCasesForgetItem, storage: SessionStorage) {
        val removed = when (row.removes) {
            SessionPersistedCasesRemoves.Person -> JO_ON_A
            SessionPersistedCasesRemoves.Nothing -> emptySet()
        }
        for (key in removed) assertNull(storage.get(key), key)
        for ((key, value) in FORGET_STORAGE) if (key !in removed) assertEquals(value, storage.get(key), key)
    }

    /**
     * The session the registry's factory over HTTP builds, held as the factory
     * gives it: a registry shows a session only once it is ready, and `first`
     * is asked before. A collector that falls behind is given the latest state,
     * not each one it missed, so the gateway answers a read of a resource only
     * once the collector has been given the state shown before the answer.
     */
    private fun startup(row: SessionPersistedCasesStartupItem): Unit = runBlocking {
        Realm().use { realm ->
            realm.answersFresh()
            val answer = realm.onEmit
            val reads = Channel<JsonObject>(Channel.UNLIMITED)
            realm.onEmit = { emit -> if (emit.text("channel") == "browse:resource-requested") reads.trySend(emit).getOrThrow() else answer(emit) }
            suspend fun shown(watching: Watching): String {
                withTimeout(10_000) {
                    watching.begun.await()
                    answer(reads.receive())
                }
                return watching.given()
            }
            realm.hold(WHO)
            val kept = cases.startupStorage
            val storage = ListedStorage()
            for ((key, value) in kept) storage.set(key, value)
            val signedIn = when (row.signedIn) {
                SessionPersistedCasesSignedIn.Named -> JO
                SessionPersistedCasesSignedIn.Unnamed -> null
                SessionPersistedCasesSignedIn.None -> throw AssertionError("signedIn ${row.signedIn.value} is none the runner knows")
            }
            storeSession(storage, KB_A, realm.signIn(signedIn))
            SessionSignals().use { signals ->
                HttpSessionFactory(ClientTiming(), TransportTiming()).session(SessionFactoryOptions(realm.kbA(), storage, signals)).use { opened ->
                    eventually("the gateway is asked who the token is") { realm.of(WHO).isNotEmpty() }
                    assertEquals(row.first.value, Watching(opened.client, "res-2", this).use { shown(it) }, "first")
                    when (row.gateway) {
                        SessionPersistedCasesGateway.Names -> realm.release(WHO, Said(200, whoAmI))
                        SessionPersistedCasesGateway.Unreachable -> {
                            // A request the gateway could not answer is made once more, and is not answered either.
                            realm.script(WHO, UNAVAILABLE)
                            realm.release(WHO, UNAVAILABLE)
                        }
                    }
                    withTimeout(10_000) { opened.session.ready() }
                    assertEquals(row.recorded, storedSession(storage, KB_A)?.personKey, "recorded")
                    Watching(opened.client, "res-1", this).use { watching ->
                        assertEquals(row.then.value, shown(watching), "then")
                        eventually("a stream names res-1") { realm.scoped("res-1") != null }
                        assertEquals(row.place, realm.scoped("res-1")?.textOrNull("lastEventId"), "place")
                    }
                }
            }
            if (row.untouched == true) {
                for ((key, value) in kept) assertEquals(value, storage.get(key), key)
                assertEquals(kept.keys, storage.keys().filter { key -> prefixes.any { key.startsWith(it) } }.toSet())
            }
        }
    }

    /** kb-a is the registry's active knowledge base; the other context writes its sign-in through a context of its own over the same storage. */
    private fun crossTab(row: SessionPersistedCasesCrossTabItem): Unit = runBlocking {
        Realm().use { realm ->
            realm.answersFresh()
            repeat(10) { realm.script(WHO, Said(200, whoAmI)) }
            val storage = SharedStorage()
            saveKnowledgeBases(storage, listOf(realm.kbA()))
            storeSession(storage, KB_A, realm.signIn(JO))
            XynologBrowser(XynologBrowserConfig(storage, HttpSessionFactory(ClientTiming(), TransportTiming(), context = onAStoppedClock()))).use { browser ->
                val client = live(browser).client
                assertEquals("fresh", Watching(client, "res-1", this).use { it.given() })
                // The table's state holds only while the client has not yet written what it holds of res-1.
                assertNull(storage.get(JO_RESOURCE_ON_A), "the client wrote res-1 before the other context wrote its sign-in")
                val elsewhere = storage.context()
                when (val stored = row.stored) {
                    null -> clearStoredSession(elsewhere, KB_A)
                    else -> when (val person = stored.personKey) {
                        // The same person's: the sign-in renewed there, with other tokens.
                        JO -> keptIn(elsewhere, KB_A).let { kept -> kept.renewed(checkNotNull(kept.held()), tokenFor("another"), "r-another") }
                        else -> storeSession(elsewhere, KB_A, realm.signIn(person, tokenFor("another"), "r-another"))
                    }
                }
            }
            assertEquals(row.saved, savedIn(storage), "saved")
        }
    }

    /**
     * kb-a's session as a script makes it, over a memory sign-in naming jo, its
     * caches kept in a storage of their own; the sign-in is changed through the
     * memory sign-in, in this process: forgotten, a new sign-in kept in its
     * place, or renewed.
     */
    private fun inProcess(row: SessionPersistedCasesInProcessItem): Unit = runBlocking {
        Realm().use { realm ->
            realm.answersFresh()
            repeat(10) { realm.script(WHO, Said(200, whoAmI)) }
            val storage = MemoryStorage()
            val kept = MemorySignIn(realm.held(JO))
            sessionFromKept(realm.targetA(), kept, ClientTiming(), TransportTiming(), storage = storage, context = onAStoppedClock()).use { opened ->
                assertEquals("fresh", Watching(opened.client, "res-1", this).use { it.given() })
                // The table's state holds only while the client has not yet written what it holds of res-1.
                assertNull(storage.get(JO_RESOURCE_ON_A), "the client wrote res-1 before its sign-in was changed")
                when (val stored = row.stored) {
                    null -> kept.forget()
                    else -> when (val person = stored.personKey) {
                        JO -> kept.renewed(checkNotNull(kept.held()), tokenFor("another"), "r-another")
                        else -> kept.keep(realm.held(person, tokenFor("another"), "r-another"))
                    }
                }
            }
            assertEquals(row.saved, savedIn(storage), "saved")
        }
    }

    /**
     * kb-a's session, the registry's own over HTTP, keeps for jo from the
     * start, and holds res-1 and its scope. The stream delivers the row's
     * frames on res-1's scope, each a recorded event of res-1 under the id
     * stated, which asks again for nothing the client holds. A place rides a
     * write of what the client keeps, so the client then reads res-2, and the
     * runner waits for that write. The next session over the same storage
     * resumes res-1's scope from the place it finds there.
     */
    private fun resumeFrom(row: SessionPersistedCasesResumeFromItem): Unit = runBlocking {
        Realm().use { realm ->
            realm.answersFresh()
            repeat(10) { realm.script(WHO, Said(200, whoAmI)) }
            val storage = MemoryStorage()
            storeSession(storage, KB_A, realm.signIn(JO))
            val frames = row.frames
            SessionSignals().use { signals ->
                HttpSessionFactory(ClientTiming(), TransportTiming()).session(SessionFactoryOptions(realm.kbA(), storage, signals)).use { opened ->
                    withTimeout(10_000) { opened.session.ready() }
                    val client = opened.client
                    Watching(client, "res-1", this).use { watching ->
                        assertEquals("fresh", watching.given())
                        eventually("a stream names res-1") { realm.scoped("res-1") != null }
                        val heard = client.transport.frames("mark:added")
                        for (id in frames) {
                            realm.send(
                                buildJsonObject {
                                    put("channel", "mark:added")
                                    put("payload", recorded("mark:added", ResourceId("res-1")))
                                    put("scope", "res-1")
                                },
                                id,
                            )
                        }
                        withTimeout(10_000) { heard.firstOf(frames.size) }
                        assertEquals("fresh", Watching(client, "res-2", this).use { it.given() })
                        eventually("the client wrote res-2") { storage.get(JO_RESOURCE_ON_A)?.contains("\"res-2\"") == true }
                        // The places are written in the same step, just after the document.
                        withTimeout(10_000) { client.flushed() }
                    }
                }
                val before = realm.subscriptions.size
                HttpSessionFactory(ClientTiming(), TransportTiming()).session(SessionFactoryOptions(realm.kbA(), storage, signals)).use { opened ->
                    withTimeout(10_000) { opened.session.ready() }
                    Watching(opened.client, "res-1", this).use {
                        fun resumed(): JsonObject? = realm.subscriptions.drop(before).flatMap { (it["scoped"] as? JsonArray).orEmpty() }
                            .map { it.jsonObject }.firstOrNull { it["scope"]?.jsonPrimitive?.content == "res-1" }
                        eventually("the next stream names res-1") { resumed() != null }
                        assertEquals(row.resumes, checkNotNull(resumed()).textOrNull("lastEventId"), "resumes")
                    }
                }
            }
        }
    }

    /**
     * No save lands after the delete: kb-a's session, the registry's own over
     * HTTP, keeps for jo, and its client's write of what it holds of res-1 has
     * begun, past whatever it is checked against, and waits. Meanwhile the
     * issuer refuses the session's renewal, so the session forgets its sign-in,
     * and with it what was kept for jo. Once the write is let go and both are
     * done, and once the client has closed, nothing is kept for jo on kb-a.
     */
    @Test
    fun aWriteUnderWayAsTheSessionForgetsItsSignInDoesNotLandAfterTheDelete(): Unit = runBlocking {
        Realm().use { realm ->
            realm.answersFresh()
            repeat(10) { realm.script(WHO, Said(200, whoAmI)) }
            val storage = HeldWrite(JO_RESOURCE_ON_A)
            storeSession(storage, KB_A, realm.signIn(JO))
            SessionSignals().use { signals ->
                HttpSessionFactory(ClientTiming(), TransportTiming()).session(SessionFactoryOptions(realm.kbA(), storage, signals)).use { opened ->
                    val session = opened.session
                    withTimeout(10_000) { session.ready() }
                    assertEquals("fresh", Watching(opened.client, "res-1", this).use { it.given() })
                    withTimeout(10_000) { storage.entered.await() }
                    realm.script("/token", NOT_RENEWED)
                    // Off this thread: a forget that waits for the write must not keep the test from letting it go.
                    val holding = session.token.value
                    val forgetting = CoroutineScope(Dispatchers.IO).async { session.refresh(holding) }
                    eventually("the issuer refused the session's renewal") { realm.of("/token").isNotEmpty() && session.token.value == null }
                    // The forget follows at once: it is done, or it waits for the write.
                    withTimeoutOrNull(200) { forgetting.await() }
                    assertFalse(storage.landed.isCompleted, "the write landed before the session forgot its sign-in")
                    storage.release()
                    assertNull(withTimeout(10_000) { forgetting.await() }, "the session holds a token its issuer refused to renew")
                    withTimeout(10_000) { storage.landed.await() }
                    assertNull(storedSession(storage, KB_A), "the session ended without forgetting its sign-in")
                    for (key in JO_ON_A) assertNull(storage.get(key), key)
                }
            }
            for (key in JO_ON_A) assertNull(storage.get(key), key)
        }
    }
}
