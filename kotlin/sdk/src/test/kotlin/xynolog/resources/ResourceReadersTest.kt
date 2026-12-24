package xynolog.resources

import kotlinx.serialization.SerializationException
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.put
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.bus.Operations
import xynolog.bus.decoded
import xynolog.bus.faultOf
import xynolog.bus.said
import xynolog.errors.TransportError
import xynolog.protocoldata.ProtocolData
import xynolog.protocoldata.ResourcesReaderCasesCasesItem
import xynolog.protocoldata.ResourcesReaderCasesRead
import xynolog.protocoldata.ResourcesReaderCasesReason
import xynolog.protocoldata.ResourcesReaderCasesRefused
import xynolog.types.Fault
import xynolog.types.FrameRefusalReason
import xynolog.types.Representation
import xynolog.types.RepresentationRel
import xynolog.types.ResourceDescriptor
import xynolog.types.ResourceDescriptorRepresentations
import xynolog.types.wireJson

/** The readers of a resource, held to protocol/specs/src/resources/reader-cases.json: the table every SDK's readers run. */
class ResourceReadersTest {
    private val cases = ProtocolData.resourcesReaderCases(PROTOCOL).cases

    private val refused: List<ResourcesReaderCasesRefused> = cases.filterIsInstance<ResourcesReaderCasesCasesItem.Refused>().map { it.value }
    private val read: List<ResourcesReaderCasesRead> = cases.filterIsInstance<ResourcesReaderCasesCasesItem.Read>().map { it.value }

    private fun resource(stated: JsonElement): ResourceDescriptor = wireJson.decodeFromJsonElement(ResourceDescriptor.serializer(), stated)

    /** The SDK's reason the table states, read from the word the wire spells it as. */
    private fun reasonOf(stated: ResourcesReaderCasesReason) = wireJson.decodeFromJsonElement(FrameRefusalReason.serializer(), JsonPrimitive(stated.value))

    @Test
    fun theTableHasAResourceOfEachShape() {
        // What the cases must tell apart: a display from what is none, as the one representation and in a list, where
        // it is not the first; a resource with none; and a resource that states entity types from one that states none.
        val stated = read.map { resource(it.resource).representations }
        val single = stated.filterIsInstance<Representation>().map { it.rel == RepresentationRel.Display }
        assertEquals(setOf(true, false), single.toSet())
        val lists = stated.filterIsInstance<ResourceDescriptorRepresentations.List>().map { list -> list.value.map { it.rel } }
        assertTrue(lists.any { it.indexOf(RepresentationRel.Display) > 0 })
        assertTrue(lists.any { it.isNotEmpty() && RepresentationRel.Display !in it })
        assertTrue(lists.any { it.isEmpty() })
        assertTrue(read.any { it.entityTypes.isNotEmpty() })
        assertTrue(read.any { it.entityTypes.isEmpty() })
        assertTrue(refused.any { it.reason == ResourcesReaderCasesReason.Lacks })
        assertTrue(refused.any { it.reason == ResourcesReaderCasesReason.Malformed })
    }

    @TestFactory
    fun everyReaderGivesWhatTheTableSays(): List<DynamicTest> = read.map { case ->
        DynamicTest.dynamicTest(case.why) {
            val resource = resource(case.resource)
            val found = primaryRepresentation(resource)?.let { wireJson.encodeToJsonElement(Representation.serializer(), it) }
            assertEquals(case.primaryRepresentation, found, "the primary representation is $found")
            assertEquals(case.primaryMediaType, primaryMediaType(resource))
            assertEquals(case.entityTypes, resourceEntityTypes(resource))
            assertEquals(null, faultOf(ResourceDescriptor.serializer().descriptor, case.resource))
        }
    }

    @TestFactory
    fun aResourceTheSchemaDoesNotAllowIsRefusedForTheFaultTheTableStates(): List<DynamicTest> = refused.map { case ->
        DynamicTest.dynamicTest(case.why) {
            // Its first fault, named as every SDK names it; and the client's read of a resource, which holds the
            // reply to the table before it decodes it, refuses the resource for that fault.
            val reason = reasonOf(case.reason)
            assertEquals(Fault(case.member, reason), faultOf(ResourceDescriptor.serializer().descriptor, case.resource))
            val result = Operations.BROWSE_RESOURCE_REQUESTED.result
            val reply = buildJsonObject {
                put(
                    "response",
                    buildJsonObject {
                        put("resource", case.resource)
                        put("lastSequence", 1)
                    },
                )
            }
            val refusal = assertThrows(TransportError::class.java) { decoded(result, reply) }
            val within = listOf("response.resource", case.member).filter { it.isNotEmpty() }.joinToString(".")
            assertEquals("a payload on ${result.name} is not that channel's: ${Fault(within, reason).said()}", refusal.message)
            // A member it lacks is one its type cannot be made without, so the decoder alone refuses that too. A size
            // or a form is the table's to refuse, and the decoder does not hold it.
            if (reason == FrameRefusalReason.Lacks) assertThrows(SerializationException::class.java) { resource(case.resource) }
        }
    }
}
