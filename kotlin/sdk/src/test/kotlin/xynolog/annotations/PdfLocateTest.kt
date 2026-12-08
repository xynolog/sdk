package xynolog.annotations

import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.protocoldata.AnnotationsPdfLocateCasesPdfCoordinate
import xynolog.protocoldata.ProtocolData
import xynolog.types.AnchoredText
import xynolog.types.PdfCoordinate
import xynolog.types.PdfTextItem
import xynolog.types.wireJson

/** A rectangle the table states, as the SDK reads it. */
private fun rectangleOf(stated: AnnotationsPdfLocateCasesPdfCoordinate): PdfCoordinate =
    wireJson.decodeFromJsonElement(PdfCoordinate.serializer(), wireJson.encodeToJsonElement(AnnotationsPdfLocateCasesPdfCoordinate.serializer(), stated))

/** Where a span of a PDF's text is on its pages, held to the `cases` of protocol/specs/src/annotations/pdf-locate-cases.json. */
class PdfLocateTest {
    private val cases = ProtocolData.annotationsPdfLocateCases(PROTOCOL).cases

    @Test
    fun theRunnerFoundTheTablesCases() {
        assertTrue(cases.size >= 15)
    }

    @TestFactory
    fun aSpanIsLocatedAsTheTableSays(): List<DynamicTest> = cases.map { case ->
        DynamicTest.dynamicTest(case.why) {
            val anchored = wireJson.decodeFromJsonElement(AnchoredText.serializer(), case.anchored)
            val (overlapping, rectangles) = locate(anchored, case.span.start, case.span.end)
            assertEquals(case.overlapping.map { wireJson.decodeFromJsonElement(PdfTextItem.serializer(), it) }, overlapping, "the items the span overlaps")
            assertEquals(case.rects.map(::rectangleOf), rectangles, "a rectangle for each line")
            assertEquals(case.fragments, rectangles.map(::fragmentOf), "each rectangle as a fragment")
        }
    }

    @Test
    fun aNumberTheJvmWouldWriteWithAnExponentIsWrittenAsADecimal() {
        // The JVM writes a number below a thousandth with an exponent (5.0E-5), and the rule is the shortest decimal.
        assertEquals("5.0E-5", 0.00005.toString())
        assertEquals("page=1&viewrect=72,700.25,0.00005,12", fragmentOf(PdfCoordinate(1, 72.0, 700.25, 0.00005, 12.0)))
    }
}
