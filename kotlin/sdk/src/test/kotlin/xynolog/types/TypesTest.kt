package xynolog.types

import kotlinx.serialization.SerializationException
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.ResourceId

/** The protocol's shapes, as generated: made by their Kotlin names, and written by the wire's names. */
class TypesTest {
    @Test
    fun aUnionMemberNamedAsItsTypeHoldsThatType() {
        // A target that is a resource's id is the union's ResourceId member, which holds the id itself.
        val target = wireJson.decodeFromString(AnnotationTargetValue.serializer(), "\"res-1\"")
        assertEquals(ResourceId("res-1"), (target as AnnotationTargetValue.ResourceId).value)
        assertEquals("\"res-1\"", wireJson.encodeToString(AnnotationTargetValue.serializer(), target))
    }

    @Test
    fun aModelIsMadeByItsKotlinNamesAndWrittenByTheWires() {
        val command = MarkDeleteCommand(annotationId = AnnotationId("a-1"), resourceId = ResourceId("res-1"))
        assertEquals("""{"annotationId":"a-1","resourceId":"res-1"}""", wireJson.encodeToString(MarkDeleteCommand.serializer(), command))
        assertEquals(command, wireJson.decodeFromString(MarkDeleteCommand.serializer(), """{"annotationId":"a-1","resourceId":"res-1"}"""))
    }

    @Test
    fun whatAModelReadsItWritesBackAsItCame() {
        // Text the spec gives a format (a time, a URI) stays the text it was,
        // and what an open object does not name is kept and written back.
        val described = kotlinx.serialization.json.Json.parseToJsonElement(
            """{"@context":"https://schema.org/","@id":"res-1","name":"Described",""" +
                """"representations":[{"mediaType":"text/plain","checksum":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08","created":"2026-10-06T05:04:06.111Z","modified":"2026-10-06T05:04:06.123456789+02:00","x-checksum":"abc"}],""" +
                """"license":"https://example.org","isPartOf":["HTTPS://Example.org/a b"],"dateCreated":"2026-10-06T05:04:06+00:00","sameAs":["https://example.org/r"]}""",
        )
        val written = wireJson.encodeToJsonElement(ResourceDescriptor.serializer(), wireJson.decodeFromJsonElement(ResourceDescriptor.serializer(), described))
        assertEquals(described, written, "$described was written back as $written")
    }

    @Test
    fun aDiscriminatedUnionNamesWhatIsWrongWithTheMemberItsTagNames() {
        val refused = assertThrows(SerializationException::class.java) {
            wireJson.decodeFromJsonElement(JobProgressMessage.serializer(), JsonObject(mapOf("code" to JsonPrimitive("no-such-code"))))
        }
        assertTrue(refused.message.orEmpty().contains("a JobProgressMessage states a `code` that is one of"), refused.message)
    }
}
