package xynolog.librarian

import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.Spec
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.ResourceId
import xynolog.types.KnowledgeGraph
import xynolog.types.KnowledgeGraphViews
import xynolog.types.wireJson

/** The flat views of a knowledge graph's main resource, held to the `cases` of protocol/specs/src/librarian/derive-views-cases.json. */
class DeriveViewsTest {
    private val cases: List<JsonObject> = Spec.read("librarian/derive-views-cases.json").jsonObject.getValue("cases").jsonArray.map { it.jsonObject }

    @Test
    fun theRunnerFoundTheTablesCases() {
        assertTrue(cases.size >= 24)
        assertTrue(cases.any { "annotation" in it }, "a case reads the views for a focal annotation")
        assertTrue(cases.any { "annotation" !in it }, "a case reads the views for none")
    }

    // The views are compared as JSON, so a member Protocol adds to them fails here rather than going unread.
    @TestFactory
    fun theViewsAreReadAsTheTableSays(): List<DynamicTest> = cases.map { case ->
        val why = case.getValue("why").jsonPrimitive.content
        DynamicTest.dynamicTest(why) {
            val graph = wireJson.decodeFromJsonElement(KnowledgeGraph.serializer(), case.getValue("graph"))
            val resource = ResourceId(case.getValue("resource").jsonPrimitive.content)
            val annotation = case["annotation"]?.let { AnnotationId(it.jsonPrimitive.content) }
            val views = deriveViews(graph, resource, annotation)
            assertEquals(case.getValue("views"), wireJson.encodeToJsonElement(KnowledgeGraphViews.serializer(), views), why)
        }
    }
}
