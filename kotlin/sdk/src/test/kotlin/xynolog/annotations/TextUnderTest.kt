package xynolog.annotations

import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.errors.SpanRefusedError
import xynolog.protocoldata.AnnotationsTextUnderCasesCasesItem.Answered
import xynolog.protocoldata.AnnotationsTextUnderCasesCasesItem.Refused
import xynolog.protocoldata.AnnotationsTextUnderCasesPdfCoordinate
import xynolog.protocoldata.ProtocolData
import xynolog.types.AnchoredText
import xynolog.types.PdfCoordinate
import xynolog.types.wireJson

/** The text under a rectangle on a page, held to the `cases` of protocol/specs/src/annotations/text-under-cases.json. */
class TextUnderTest {
    private val cases = ProtocolData.annotationsTextUnderCases(PROTOCOL).cases

    @Test
    fun theRunnerFoundTheTablesCases() {
        assertTrue(cases.any { it is Answered } && cases.any { it is Refused })
    }

    @TestFactory
    fun theTextUnderARectangleIsWhatTheTableSays(): List<DynamicTest> = cases.map { case ->
        when (case) {
            is Answered -> DynamicTest.dynamicTest(case.value.why) {
                assertEquals(case.value.under, textUnder(wireJson.decodeFromJsonElement(AnchoredText.serializer(), case.value.anchored), rectangleOf(case.value.rect)))
            }
            is Refused -> DynamicTest.dynamicTest(case.value.why) {
                val anchored = wireJson.decodeFromJsonElement(AnchoredText.serializer(), case.value.anchored)
                assertEquals(case.value.refused, assertThrows(SpanRefusedError::class.java) { textUnder(anchored, rectangleOf(case.value.rect)) }.code)
            }
        }
    }

    /** A rectangle the table states, as the SDK reads it. */
    private fun rectangleOf(stated: AnnotationsTextUnderCasesPdfCoordinate) =
        PdfCoordinate(page = stated.page, x = stated.x, y = stated.y, width = stated.width, height = stated.height)
}
