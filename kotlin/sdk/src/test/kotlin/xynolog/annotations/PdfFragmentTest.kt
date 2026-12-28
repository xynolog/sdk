package xynolog.annotations

import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.double
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.longOrNull
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.protocoldata.AnnotationsPdfFragmentCasesPdfCoordinate
import xynolog.protocoldata.AnnotationsPdfFragmentCasesWrittenItem.Refused
import xynolog.protocoldata.AnnotationsPdfFragmentCasesWrittenItem.Written
import xynolog.protocoldata.ProtocolData
import xynolog.types.FragmentSelector
import xynolog.types.PdfCoordinate
import xynolog.types.wireJson

/** A rectangle around a line of text. */
private val A_LINE = PdfCoordinate(page = 1, x = 72.0, y = 700.0, width = 240.0, height = 12.0)

/**
 * A rectangle on a page of a PDF as a `FragmentSelector` and back, held to
 * protocol/specs/src/annotations/pdf-fragment-cases.json: the table every SDK's
 * pair runs. No JSON text is a NaN or an infinity, so what the writer does with
 * one is held here, with a negative zero and the round trip.
 */
class PdfFragmentTest {
    private val table = ProtocolData.annotationsPdfFragmentCases(PROTOCOL)

    /** A rectangle the table states, as the SDK reads it. */
    private fun rectangleOf(stated: AnnotationsPdfFragmentCasesPdfCoordinate) =
        PdfCoordinate(page = stated.page, x = stated.x, y = stated.y, width = stated.width, height = stated.height)

    private fun selectorOf(stated: JsonElement) = wireJson.decodeFromJsonElement(FragmentSelector.serializer(), stated)

    /** The rectangle a refused case states, or null where its page is not whole: no `PdfCoordinate` has one. */
    private fun made(stated: JsonElement): PdfCoordinate? {
        fun number(name: String) = stated.jsonObject.getValue(name).jsonPrimitive
        val page = number("page").longOrNull ?: return null
        return PdfCoordinate(page = page, x = number("x").double, y = number("y").double, width = number("width").double, height = number("height").double)
    }

    @Test
    fun theRunnerFoundTheTablesCases() {
        assertEquals(listOf("pdfRectangle", "pdfFragment"), table.functions)
        assertTrue(table.read.any { it.rectangle == null } && table.read.any { it.rectangle != null })
        assertTrue(table.written.any { it is Written } && table.written.any { it is Refused && made(it.value.rectangle) != null })
    }

    @TestFactory
    fun aSelectorFindsTheRectangleTheTableSays(): List<DynamicTest> = table.read.map { case ->
        DynamicTest.dynamicTest(case.why) { assertEquals(case.rectangle?.let(::rectangleOf), pdfRectangle(selectorOf(case.selector))) }
    }

    @TestFactory
    fun aRectangleIsWrittenOrRefusedAsTheTableSays(): List<DynamicTest> = table.written.map { case ->
        when (case) {
            is Written -> DynamicTest.dynamicTest(case.value.why) { assertEquals(selectorOf(case.value.selector), pdfFragment(rectangleOf(case.value.rectangle))) }
            is Refused -> DynamicTest.dynamicTest(case.value.why) {
                made(case.value.rectangle)?.let { assertThrows(IllegalArgumentException::class.java) { pdfFragment(it) } }
            }
        }
    }

    @Test
    fun aRectangleWithANumberThatIsNotFiniteIsRefused() {
        for (none in listOf(Double.NaN, Double.POSITIVE_INFINITY, Double.NEGATIVE_INFINITY)) {
            for (rectangle in listOf(A_LINE.copy(x = none), A_LINE.copy(y = none), A_LINE.copy(width = none), A_LINE.copy(height = none))) {
                assertThrows(IllegalArgumentException::class.java) { pdfFragment(rectangle) }
            }
        }
    }

    @Test
    fun aNegativeZeroIsWrittenAs0() {
        assertEquals("page=1&viewrect=0,700,240,12", pdfFragment(A_LINE.copy(x = -0.0)).value)
    }

    @Test
    fun aSelectorFindsTheRectangleItWasWrittenOf() {
        // Every power of two there is, where the fewest digits that read back as a double are the hardest to find.
        for (exponent in -1074..1023) {
            val power = Math.scalb(1.0, exponent)
            val rectangle = PdfCoordinate(page = 1, x = power, y = -power, width = power / 3, height = power * 1.1)
            assertEquals(rectangle, pdfRectangle(pdfFragment(rectangle)))
        }
    }
}
