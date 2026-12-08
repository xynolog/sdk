package xynolog.annotations

import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.protocoldata.ProtocolData

/** Offsets in code points, held to protocol/specs/src/text/offset-cases.json: a text is as long as its code points, and a span is where its offsets say. */
class OffsetCasesTest {
    private val cases = ProtocolData.textOffsetCases(PROTOCOL).cases

    @Test
    fun theRunnerFoundTheTablesCases() {
        assertTrue(cases.size >= 10)
        // What tells code points from UTF-16 units: a case whose text has a character outside the basic plane.
        assertTrue(cases.any { case -> case.text.length.toLong() != case.codePoints })
    }

    @TestFactory
    fun aTextIsAsLongAsItsCodePoints(): List<DynamicTest> = cases.map { case ->
        DynamicTest.dynamicTest(case.why) { assertEquals(case.codePoints, codePointsOf(case.text).size.toLong()) }
    }

    @TestFactory
    fun aSpanIsFoundAtItsOffsetsAndItsOffsetsGiveTheSpan(): List<DynamicTest> = cases.map { case ->
        DynamicTest.dynamicTest(case.why) {
            val text = codePointsOf(case.text)
            for (span in case.spans) {
                val exact = codePointsOf(span.exact)
                val found = places(text, exact)[span.occurrence.toInt() - 1]
                assertEquals(span.start to span.end, found.toLong() to (found + exact.size).toLong(), "${span.exact} found")
                assertEquals(span.exact, text.text(span.start.toInt(), span.end.toInt()), "${span.exact} read back")
            }
        }
    }
}
