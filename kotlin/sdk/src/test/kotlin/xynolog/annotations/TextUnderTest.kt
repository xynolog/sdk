package xynolog.annotations

import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Test
import xynolog.errors.SpanRefusal
import xynolog.errors.SpanRefusedError
import xynolog.types.AnchoredText
import xynolog.types.PdfCoordinate
import xynolog.types.PdfTextItem

class TextUnderTest {
    @Test
    fun anAnchoredTextWithAnItemOutsideItIsRefusedWhereverTheRectangleIs() {
        val outside = PdfTextItem(start = 0, end = 6, page = 1, x = 72.0, y = 700.0, width = 30.0, height = 12.0)
        val elsewhere = PdfCoordinate(page = 2, x = 0.0, y = 0.0, width = 10.0, height = 10.0)
        val refused = assertThrows(SpanRefusedError::class.java) { textUnder(AnchoredText("Hello", listOf(outside)), elsewhere) }
        assertEquals(SpanRefusal.ItemOutOfRange, refused.reason)
    }
}
