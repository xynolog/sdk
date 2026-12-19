package xynolog.bus

import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test

/** What is said of a fault, held to each row of Protocol's table ([FAULT_SAID_ROWS]). */
class FaultSaidTest {
    @Test
    fun eachFaultIsSaidInTheWordsOfProtocolsTable() {
        for ((fault, said) in FAULT_SAID_ROWS) {
            assertEquals(said, fault.said())
        }
    }
}
