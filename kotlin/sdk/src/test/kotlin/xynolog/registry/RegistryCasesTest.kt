package xynolog.registry

import kotlinx.coroutines.runBlocking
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
import xynolog.storage.MemoryStorage
import xynolog.testing.ScriptedSessions
import xynolog.types.KbEndpointSerializer
import xynolog.types.OpenResource
import xynolog.types.wireJson

private val table = Spec.read("session/registry-cases.json").jsonObject

/** When a registry takes two endpoints for one place, the order it shows what is open in, and what activating, signing out of and removing a knowledge base do (protocol/specs/src/session/registry-cases.json). */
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
            val kbs = registered.map { kb(it, it, "did:web:example.org:$it", endpoint("localhost", 4000)) }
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
            saveKnowledgeBases(storage, registered.map { kb(it, it, "did:web:example.org:$it", endpoint("localhost", 4000)) })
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
}
