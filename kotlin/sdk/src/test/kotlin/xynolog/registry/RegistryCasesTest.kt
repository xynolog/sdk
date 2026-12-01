package xynolog.registry

import kotlinx.coroutines.ExecutorCoroutineDispatcher
import kotlinx.coroutines.asCoroutineDispatcher
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withContext
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.contentOrNull
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.TestFactory
import xynolog.ClientTiming
import xynolog.Spec
import xynolog.TransportTiming
import xynolog.errors.UnknownKbError
import xynolog.identifiers.ResourceId
import xynolog.storage.MemoryStorage
import xynolog.storage.SessionStorage
import xynolog.testing.ScriptedSessions
import xynolog.testing.SharedStorage
import xynolog.types.KbEndpointSerializer
import xynolog.types.OpenResource
import xynolog.types.wireJson
import java.util.concurrent.Executors

private val table = Spec.read("session/registry-cases.json").jsonObject

/** A knowledge base as a row registers it. */
private fun registeredKb(kbId: String) = kb(kbId, kbId, "did:web:example.org:$kbId", endpoint("localhost", 4000))

/**
 * A registry over one context of a storage another context writes too, its
 * work run on one thread of its own, so what it heard is handled in the order
 * heard. `settled` waits until what it heard before is handled, and the
 * activations that started are over.
 */
private class Heard(storage: SessionStorage, sessions: SessionFactory) : AutoCloseable {
    private val thread: ExecutorCoroutineDispatcher = Executors.newSingleThreadExecutor().asCoroutineDispatcher()
    val browser = XynologBrowser(XynologBrowserConfig(storage, sessions, thread))

    suspend fun settled() {
        // Behind every handling the registry's thread was handed before.
        withContext(thread) {}
        eventually("the activations started are over") { !browser.sessionActivating.value }
    }

    override fun close() {
        try {
            browser.close()
        } finally {
            thread.close()
        }
    }
}

/**
 * kb-a registered, signed in to and active, and `key` holding `kept` for it,
 * in a storage another context writes too; and a registry over it, once its
 * session is up and what is open in it has been checked: those checks write
 * what is open, and must not land after the other context.
 */
private suspend fun signedInTo(storage: SharedStorage, key: String, kept: JsonElement): Heard {
    saveKnowledgeBases(storage, listOf(registeredKb(KB_A)))
    storeSession(storage, KB_A, tokens("r-a"))
    storage.set(ACTIVE_KEY, KB_A)
    storage.set(key, JsonObject(mapOf(KB_A to kept)).toString())
    return Heard(storage, Factory().sessions).also { heard ->
        eventually("the session came up") { heard.browser.activeSession.value != null }
        eventually("what is open was checked") { heard.browser.openResources.value.all { it.name == "name-${it.id.value}" } }
        heard.settled()
    }
}

/** Another context writing `written` under `key`, or deleting it for none. */
private fun writeElsewhere(there: SessionStorage, key: String, written: String?) {
    if (written == null) there.delete(key) else there.set(key, written)
}

/** When a registry takes two endpoints for one place, the order it shows what is open in, what activating, signing out of and removing a knowledge base do, and what it does when another context writes what it keeps (protocol/specs/src/session/registry-cases.json). */
class RegistryCasesTest {
    @TestFactory
    fun onePlaceIsTheTables(): List<DynamicTest> = table.getValue("cases").jsonArray.map { it.jsonObject }.map { case ->
        DynamicTest.dynamicTest(case.getValue("why").jsonPrimitive.content) {
            val one = wireJson.decodeFromJsonElement(KbEndpointSerializer, case.getValue("one"))
            val other = wireJson.decodeFromJsonElement(KbEndpointSerializer, case.getValue("other"))
            val same = case.getValue("samePlace").jsonPrimitive.boolean
            assertEquals(same, samePlace(one, other))
            assertEquals(same, samePlace(other, one), "the other way round")
        }
    }

    @TestFactory
    fun whatIsOpenIsShownInTheTablesOrder(): List<DynamicTest> = table.getValue("openResourceOrder").jsonArray.map { it.jsonObject }.map { case ->
        DynamicTest.dynamicTest(case.getValue("why").jsonPrimitive.content) {
            val open = case.getValue("open").jsonArray.map { wireJson.decodeFromJsonElement(OpenResource.serializer(), it) }
            val shown = case.getValue("shown").jsonArray.map { it.jsonPrimitive.content }
            assertEquals(shown, sortOpenResources(open).map { it.id.value })
        }
    }

    @TestFactory
    fun anActivationIsTheTables(): List<DynamicTest> = table.getValue("activations").jsonArray.map { it.jsonObject }.map { case ->
        DynamicTest.dynamicTest(case.getValue("why").jsonPrimitive.content) {
            val registered = case.getValue("registered").jsonArray.map { it.jsonPrimitive.content }
            val active = case.getValue("active").jsonPrimitive.contentOrNull
            val activates = case.getValue("activates").jsonPrimitive.content
            val storage = MemoryStorage()
            val kbs = registered.map(::registeredKb)
            saveKnowledgeBases(storage, kbs)
            registered.forEach { storeSession(storage, it, tokens("r")) }
            runBlocking {
                XynologBrowser(XynologBrowserConfig(storage, ScriptedSessions(ClientTiming(), TransportTiming()))).use { browser ->
                    // Made, it activates the first it holds: that is over before the case's own activation is asked for.
                    if (registered.isNotEmpty()) live(browser)
                    browser.setActiveKb(active)
                    if (case.getValue("refused").jsonPrimitive.boolean) {
                        val refused = assertThrows(UnknownKbError::class.java) { runBlocking { browser.setActiveKb(activates) } }
                        assertEquals(activates, refused.kbId)
                    } else {
                        browser.setActiveKb(activates)
                    }
                    val after = case.getValue("activeAfter").jsonPrimitive.contentOrNull
                    assertEquals(after, browser.activeKbId.value)
                    assertEquals(after, storage.get(ACTIVE_KEY), "what it keeps under activeKey")
                    assertEquals(kbs, browser.kbs.value)
                    assertEquals(kbs, loadKnowledgeBases(storage))
                }
            }
        }
    }

    @TestFactory
    fun forgettingIsTheTables(): List<DynamicTest> = table.getValue("forgets").jsonArray.map { it.jsonObject }.map { case ->
        DynamicTest.dynamicTest(case.getValue("why").jsonPrimitive.content) {
            fun ids(name: String) = case.getValue(name).jsonArray.map { it.jsonPrimitive.content }
            val registered = ids("registered")
            val stored = ids("stored")
            val by = case.getValue("by").jsonPrimitive.content
            val forgets = case.getValue("forgets").jsonPrimitive.content
            val storage = MemoryStorage()
            saveKnowledgeBases(storage, registered.map(::registeredKb))
            stored.forEach { storeSession(storage, it, tokens("r-$it")) }
            case.getValue("active").jsonPrimitive.contentOrNull?.let { storage.set(ACTIVE_KEY, it) }
            val sessions = ScriptedSessions(ClientTiming(), TransportTiming())
            runBlocking {
                XynologBrowser(XynologBrowserConfig(storage, sessions)).use { browser ->
                    if (registered.isNotEmpty()) live(browser)
                    suspend fun forget() = when (by) {
                        "signOut" -> browser.signOut(forgets)
                        "removal" -> browser.removeKb(forgets)
                        else -> throw AssertionError("a forgets row's by is $by")
                    }
                    if (case.getValue("refused").jsonPrimitive.boolean) {
                        val refused = assertThrows(UnknownKbError::class.java) { runBlocking { forget() } }
                        assertEquals(forgets, refused.kbId)
                    } else {
                        forget()
                    }
                    val known = (registered + stored + forgets).distinct()
                    assertEquals(ids("registeredAfter"), browser.kbs.value.map { it.id })
                    assertEquals(ids("registeredAfter"), loadKnowledgeBases(storage).map { it.id }, "what it keeps under knowledgeBasesKey")
                    assertEquals(ids("storedAfter").toSet(), known.filter { storage.get(sessionKey(it)) != null }.toSet(), "the sign-ins stored")
                    val after = case.getValue("activeAfter").jsonPrimitive.contentOrNull
                    assertEquals(after, browser.activeKbId.value)
                    assertEquals(after, storage.get(ACTIVE_KEY), "what it keeps under activeKey")
                    // A sign-out tells the issuer of the sign-in it forgot, an entry's or not.
                    if (by == "signOut" && forgets in stored) {
                        eventually("the issuer was told") { sessions.revoked.isNotEmpty() }
                        assertEquals(listOf("r-$forgets"), sessions.revoked.map { it.refresh })
                    } else {
                        settle()
                        assertEquals(emptyList<Any>(), sessions.revoked)
                    }
                }
            }
        }
    }

    @TestFactory
    fun whatIsWrittenElsewhereIsFollowedAsTheTableSays(): List<DynamicTest> = table.getValue("writtenElsewhere").jsonArray.map { it.jsonObject }.map { case ->
        DynamicTest.dynamicTest(case.getValue("why").jsonPrimitive.content) {
            fun ids(name: String) = case.getValue(name).jsonArray.map { it.jsonPrimitive.content }
            fun idOrNull(name: String) = case.getValue(name).jsonPrimitive.contentOrNull
            val registered = ids("registered")
            val stored = ids("stored")
            val active = idOrNull("active")
            val registeredThen = ids("registeredThen")
            val storedThen = ids("storedThen")
            val activeThen = idOrNull("activeThen")
            val activeAfter = idOrNull("activeAfter")
            val here = SharedStorage()
            val there = here.context()
            saveKnowledgeBases(here, registered.map(::registeredKb))
            stored.forEach { storeSession(here, it, tokens("r-$it")) }
            active?.let { here.set(ACTIVE_KEY, it) }
            val sessions = ScriptedSessions(ClientTiming(), TransportTiming())
            runBlocking {
                Heard(here, sessions).use { heard ->
                    val browser = heard.browser
                    if (active != null) eventually("the session it begins with came up") { browser.activeSession.value != null }
                    heard.settled()
                    // Its session of `active` is open when a sign-in is stored for it: a registry brings one up as it
                    // begins whether or not, and its own sign-out leaves it active with none.
                    if (active != null && active !in stored) browser.signOut(active)
                    assertEquals(active, browser.activeKbId.value)
                    assertEquals(active != null && active in stored, browser.activeSession.value != null, "a session held at the start")

                    stored.filter { it !in storedThen }.forEach { clearStoredSession(there, it) }
                    storedThen.filter { it !in stored }.forEach { storeSession(there, it, tokens("r-$it")) }
                    if (registeredThen != registered) saveKnowledgeBases(there, registeredThen.map(::registeredKb))
                    if (activeThen != active) writeElsewhere(there, ACTIVE_KEY, activeThen)
                    ids("rewritten").forEach { storeSession(there, it, tokens("r-$it-anew")) }
                    heard.settled()

                    assertEquals(ids("registeredAfter"), browser.kbs.value.map { it.id })
                    assertEquals(activeAfter, browser.activeKbId.value)
                    assertEquals(case.getValue("sessionAfter").jsonPrimitive.boolean, browser.activeSession.value != null, "a session held")
                    // It keeps under activeKey only an activation of its own: another context's write of it stays.
                    assertEquals(if (activeAfter != active) activeAfter else activeThen, here.get(ACTIVE_KEY), "what is kept under activeKey")
                    // What the other context left is what it left: the registry wrote none of it back, and revoked nothing.
                    assertEquals(registeredThen, loadKnowledgeBases(here).map { it.id }, "what is kept under knowledgeBasesKey")
                    assertEquals(storedThen.toSet(), (registered + registeredThen).filter { here.get(sessionKey(it)) != null }.toSet(), "the sign-ins stored")
                    assertEquals(emptyList<Any>(), sessions.revoked)
                }
            }
        }
    }

    @TestFactory
    fun whatIsOpenIsShownAsAnotherContextWritesIt(): List<DynamicTest> = table.getValue("openWrittenElsewhere").jsonArray.map { it.jsonObject }.map { case ->
        DynamicTest.dynamicTest(case.getValue("why").jsonPrimitive.content) {
            val open = case.getValue("open")
            val here = SharedStorage()
            runBlocking {
                signedInTo(here, OPEN_RESOURCES_BY_KB_KEY, open).use { heard ->
                    assertEquals(open.jsonArray.map { it.jsonObject.getValue("id").jsonPrimitive.content }, shown(heard.browser))
                    writeElsewhere(here.context(), OPEN_RESOURCES_BY_KB_KEY, case.getValue("written").jsonPrimitive.contentOrNull)
                    heard.settled()
                    assertEquals(case.getValue("shown").jsonArray.map { it.jsonPrimitive.content }, shown(heard.browser))
                }
            }
        }
    }

    @TestFactory
    fun whatWasLastViewedIsHeldAsAnotherContextWritesIt(): List<DynamicTest> = table.getValue("viewedWrittenElsewhere").jsonArray.map { it.jsonObject }.map { case ->
        DynamicTest.dynamicTest(case.getValue("why").jsonPrimitive.content) {
            val viewed = case.getValue("viewed").jsonPrimitive
            val here = SharedStorage()
            runBlocking {
                signedInTo(here, LAST_VIEWED_RESOURCE_BY_KB_KEY, viewed).use { heard ->
                    assertEquals(ResourceId(viewed.content), heard.browser.lastViewedResource.value)
                    writeElsewhere(here.context(), LAST_VIEWED_RESOURCE_BY_KB_KEY, case.getValue("written").jsonPrimitive.contentOrNull)
                    heard.settled()
                    assertEquals(case.getValue("viewedAfter").jsonPrimitive.contentOrNull?.let(::ResourceId), heard.browser.lastViewedResource.value)
                }
            }
        }
    }
}
