package xynolog.conformance

import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test
import xynolog.types.wireJson

/** The drivers write the SDK's values as the SDK writes them. */
class WireTest {
    @Test
    fun theDriversWriteAsTheSdkWrites() {
        assertEquals(wireJson.configuration.toString(), wire.configuration.toString())
    }
}
