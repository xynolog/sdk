package xynolog.mediatypes

import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.protocoldata.ProtocolData

/** The rules read from the media types a knowledge base admits, as every SDK reads them (protocol/specs/src/media-types/cases.json). */
class MediaTypesTest {
    private val table = ProtocolData.mediaTypesCases(PROTOCOL)

    @TestFactory
    fun aCloneTakesTheFormatTheTableSays(): List<DynamicTest> = table.cloneFormat.map { row ->
        DynamicTest.dynamicTest(row.why) {
            assertEquals(row.format, cloneFormat(row.source).mediaType)
        }
    }

    @TestFactory
    fun contentIsStoredUnderTheNameTheTableSays(): List<DynamicTest> = table.storageFileName.map { row ->
        DynamicTest.dynamicTest(row.why) {
            val kind = checkNotNull(capabilitiesOf(row.format))
            assertEquals(row.fileName, storageFileName(row.name, kind))
            assertEquals("file://${row.fileName}", storageUri(row.name, kind))
        }
    }

    @TestFactory
    fun whereATypesTextComesFromAndWhatFollowsFromItAreWhatTheTableSays(): List<DynamicTest> = table.textSource.map { row ->
        DynamicTest.dynamicTest(row.why) {
            assertEquals(row.textSource, textSourceOf(row.format).word)
            assertEquals(row.yieldsGeometry, yieldsGeometryOf(row.format))
            assertEquals(row.derivesText, derivesTextOf(row.format))
        }
    }

    @Test
    fun theTableWasRead() {
        assertTrue(table.cloneFormat.size >= 7 && table.storageFileName.size >= 7)
        // What the cases of where a text comes from must tell apart: each of the registry's words for it, each answer
        // for a type the registry lacks, and a format from its parameters and its case.
        val sources = table.textSource.map { it.format to it.textSource }
        assertEquals(TextSource.entries.map { it.word }.toSet(), sources.map { it.second }.toSet())
        assertEquals(setOf("decode", "none"), sources.filter { capabilitiesOf(it.first) == null }.map { it.second }.toSet())
        assertTrue(sources.any { (format, _) -> format != baseMediaType(format) })
    }

    @Test
    fun eachWordForWhereATypesTextComesFromIsSomeRows() {
        // Each word is some row's, so the rows tell each from the others.
        assertEquals(TextSource.entries.toSet(), MEDIA_TYPES.map { it.textSource }.toSet())
    }

    @Test
    fun aTypeTheRegistryHasAnswersWhereItsTextComesFromAsItsRowSays() {
        assertEquals(MEDIA_TYPES.map { it.textSource }, MEDIA_TYPES.map { textSourceOf(it.mediaType) })
    }

    @Test
    fun someTypesCanBeGeneratedAndSomeCannot() {
        assertEquals(setOf(true, false), MEDIA_TYPES.map { it.generatable }.toSet())
    }

    @Test
    fun aFormatIsReadWithoutItsParametersAndInLowerCase() {
        assertEquals("text/html", baseMediaType("Text/HTML; charset=iso-8859-1"))
        assertNull(capabilitiesOf("application/x-unheard-of"))
    }
}
