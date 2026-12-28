package xynolog.types

import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.descriptors.elementNames
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertInstanceOf
import org.junit.jupiter.api.Test
import xynolog.PROTOCOL
import xynolog.jobs.HIGHLIGHTING_PARAMS
import xynolog.jobs.JobRequest
import xynolog.jobs.jobDescription
import xynolog.jobs.running
import xynolog.jobs.with
import xynolog.protocoldata.ProtocolData
import xynolog.protocoldata.TextUnpackCasesCasesItem

/**
 * A `number` is written as NumberCasesTest holds one alone, wherever a
 * generated type holds it, and a corpus payload's numbers are written back as
 * they were read.
 */
class WireNumberTest {
    @Test
    fun aNumberMaybeLeftOutOrInAListIsWrittenAsOneAloneIs() {
        assertEquals("""{"motivation":"highlighting","density":3}""", wireJson.encodeToString(MarkJobParams.serializer(), HighlightingJobParams(density = 3.0)))
        val line = PageAnchoredTextExtractedLinesItem(p = 1, y = 700.0, h = 12.5, words = listOf(listOf(72.0, 30.5, 0.0, 3.0)))
        assertEquals("""{"p":1,"y":700,"h":12.5,"words":[[72,30.5,0,3]]}""", wireJson.encodeToString(PageAnchoredTextExtractedLinesItem.serializer(), line))
        assertEquals("""{"p":1,"y":700,"h":12.5,"words":[[72,30.5,0,3]]}""", wireJson.encodeToJsonElement(PageAnchoredTextExtractedLinesItem.serializer(), line).toString())
    }

    @Test
    fun aClaimedJobsParamsAreWrittenBackByteForByte() {
        val job = running("job-1", params = HIGHLIGHTING_PARAMS.with("density" to 2.5))
        val held = wireJson.decodeFromJsonElement(JobRunning.serializer(), job)
        val read = assertInstanceOf(JobRequest.Mark::class.java, jobDescription(held))
        val dispatcherAdds = JobParams.serializer().descriptor.elementNames.toSet()
        val stated = JsonObject(job.getValue("params").jsonObject - dispatcherAdds)
        assertEquals(stated.toString(), wireJson.encodeToString(MarkJobParams.serializer(), read.params))
    }

    @Test
    fun anAnchoredTextsNumbersAreWrittenBackByteForByte() {
        val anchored = ProtocolData.textUnpackCases(PROTOCOL).cases.filterIsInstance<TextUnpackCasesCasesItem.Unpacked>()
            .map { it.value.unpacked.jsonObject }.first { "ocrConfidence" in it }
        val read = wireJson.decodeFromJsonElement(ExtractionOutcome.serializer(), anchored)
        // ExtractedText declares its text and items first, where the case may state them last: the whole is the same value.
        assertEquals(anchored, wireJson.encodeToJsonElement(ExtractionOutcome.serializer(), read))
        val extracted = assertInstanceOf(ExtractedText::class.java, read)
        assertEquals(anchored.getValue("ocrConfidence").toString(), wireJson.encodeToString(OcrConfidence.serializer(), checkNotNull(extracted.ocrConfidence)))
        assertEquals(anchored.getValue("items").toString(), wireJson.encodeToString(ListSerializer(PdfTextItem.serializer()), extracted.items))
    }
}
