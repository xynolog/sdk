package xynolog.librarian

import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.ResourceId
import xynolog.protocoldata.LibrarianDeriveViewsCasesKnowledgeGraphViews
import xynolog.protocoldata.ProtocolData
import xynolog.types.KnowledgeGraph
import xynolog.types.KnowledgeGraphViews
import xynolog.types.wireJson

/** The flat views of a knowledge graph's main resource, held to the `cases` of protocol/specs/src/librarian/derive-views-cases.json. */
class DeriveViewsTest {
    private val cases = ProtocolData.librarianDeriveViewsCases(PROTOCOL).cases

    @Test
    fun theRunnerFoundTheTablesCases() {
        assertTrue(cases.size >= 24)
        assertTrue(cases.any { it.annotation != null }, "a case reads the views for a focal annotation")
        assertTrue(cases.any { it.annotation == null }, "a case reads the views for none")
    }

    // The views are compared as JSON, so a member Protocol adds to them fails here rather than going unread.
    @TestFactory
    fun theViewsAreReadAsTheTableSays(): List<DynamicTest> = cases.map { case ->
        DynamicTest.dynamicTest(case.why) {
            val graph = wireJson.decodeFromJsonElement(KnowledgeGraph.serializer(), case.graph)
            val views = deriveViews(graph, ResourceId(case.resource), case.annotation?.let(::AnnotationId))
            assertEquals(
                wireJson.encodeToJsonElement(LibrarianDeriveViewsCasesKnowledgeGraphViews.serializer(), case.views),
                wireJson.encodeToJsonElement(KnowledgeGraphViews.serializer(), views),
                case.why,
            )
        }
    }
}
