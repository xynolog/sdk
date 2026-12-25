package xynolog.namespaces

import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.runTest
import kotlinx.serialization.json.JsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.assertThrows
import xynolog.ClientTiming
import xynolog.bus.Operations
import xynolog.errors.BusRequestError
import xynolog.obj
import xynolog.testing.TestClient
import xynolog.types.TagSchema

private val ADD_TYPE = Operations.FRAME_ADD_ENTITY_TYPE.request.name
private val ADD_SCHEMA = Operations.FRAME_ADD_TAG_SCHEMA.request.name

/** Adding to the vocabulary, against a gateway that says what each request changed. What each method sends is held by SurfaceTest. */
class FrameTest {
    /** Runs `act` with a client whose gateway says, of as many requests of `operation`, whether each changed the vocabulary. */
    private fun saying(operation: String, vararg changed: Boolean, act: suspend (TestClient) -> Unit) = runTest {
        val made = TestClient(ClientTiming(), StandardTestDispatcher(testScheduler), testScheduler.timeSource)
        made.transport.queueReply(operation, changed.map { obj("changed" to JsonPrimitive(it)) })
        try {
            act(made)
        } finally {
            made.client.close()
            made.transport.close()
        }
    }

    /** The entity types asked for, in order. */
    private fun asked(made: TestClient) = made.transport.requestLog.map { it.payload["tag"] }

    @Test
    fun addingAnEntityTypeGivesWhetherTheVocabularyChanged() = saying(ADD_TYPE, true, false) { made ->
        assertEquals(listOf(true, false), List(2) { made.client.frame.addEntityType("Person") })
    }

    @Test
    fun addingATagSchemaGivesWhetherTheVocabularyChanged() = saying(ADD_SCHEMA, true, false) { made ->
        val schema = TagSchema("toulmin", "Toulmin", "The parts of an argument", "general", emptyList())
        assertEquals(listOf(true, false), List(2) { made.client.frame.addTagSchema(schema) })
    }

    @Test
    fun addingSeveralGivesThoseThatWereNewInTheOrderGiven() = saying(ADD_TYPE, true, false, true, false) { made ->
        val types = listOf("Place", "Person", "Event", "Place")
        assertEquals(listOf("Place", "Event"), made.client.frame.addEntityTypes(types))
        assertEquals(types.map(::JsonPrimitive), asked(made))
    }

    @Test
    fun addingSeveralEndsAtTheFirstThatFails() = saying(ADD_TYPE, true, true) { made ->
        made.transport.refuseWhen { _, payload -> obj("message" to JsonPrimitive("the vocabulary is closed")).takeIf { payload["tag"] == JsonPrimitive("Person") } }
        val refused = assertThrows<BusRequestError> { made.client.frame.addEntityTypes(listOf("Place", "Person", "Event")) }
        assertEquals("the vocabulary is closed", refused.message)
        assertEquals(listOf("Place", "Person").map(::JsonPrimitive), asked(made))
    }
}
