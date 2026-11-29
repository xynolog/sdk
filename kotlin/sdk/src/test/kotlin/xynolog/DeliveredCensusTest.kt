package xynolog

import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test
import xynolog.transport.Delivered
import java.lang.reflect.Modifier

/**
 * Delivered is generic, so it is written by hand; this census holds its
 * members to its schema in protocol/specs/src/client/types, so a member either
 * side gains or loses fails.
 */
class DeliveredCensusTest {
    @Test
    fun deliveredHasTheSchemasMembers() {
        val schema = Spec.read("client/types/Delivered.json").jsonObject.getValue("properties").jsonObject.keys
        val held = Delivered::class.java.declaredFields.filterNot { Modifier.isStatic(it.modifiers) }.map { it.name }.toSet()
        assertEquals(schema, held)
    }
}
