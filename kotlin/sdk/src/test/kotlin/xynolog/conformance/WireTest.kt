package xynolog.conformance

import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Test
import xynolog.types.AddedRepresentationRole
import xynolog.types.RepresentationFields
import xynolog.types.jsonOf
import xynolog.types.wireJson

/** The drivers write the SDK's values as the SDK writes them. */
class WireTest {
    @Test
    fun theDriversWriteAsTheSdkWrites() {
        assertEquals(wireJson.configuration.toString(), wire.configuration.toString())
    }

    @Test
    fun aFurtherFileOfAnUploadIsReadAsACaseStatesItAndOneMalformedIsTheSuitesMistake() {
        val stated = jsonOf("""{"bytes":"c3Ryb2tlcw==","format":"application/vnd.apple.drawing","rel":"source","storageUri":"file://sketch.drawing"}""").jsonObject
        assertEquals(RepresentationFields("application/vnd.apple.drawing", AddedRepresentationRole.Source, "file://sketch.drawing"), Stated.representation(stated))
        // A file added to a resource is never its display.
        assertThrows(Misuse::class.java) { Stated.representation(JsonObject(stated + ("rel" to JsonPrimitive("display")))) }
        assertThrows(Misuse::class.java) { Stated.representation(JsonObject(stated - "storageUri")) }
    }
}
