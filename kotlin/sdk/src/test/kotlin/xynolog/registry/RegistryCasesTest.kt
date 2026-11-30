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

/** When a registry takes two endpoints for one place, the order it shows what is open in, and what activating a knowledge base does (protocol/specs/src/session/registry-cases.json). */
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
}
