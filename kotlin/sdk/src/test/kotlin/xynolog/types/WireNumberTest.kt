package xynolog.types

import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.descriptors.elementNames
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertInstanceOf
import org.junit.jupiter.api.Test
import xynolog.BOUND
import xynolog.PROTOCOL
import xynolog.jobs.ParamsRead
import xynolog.jobs.paramsRead
import xynolog.protocoldata.CorpusCase
import xynolog.protocoldata.ProtocolData
import xynolog.protocoldata.TextUnpackCasesCasesItem
import xynolog.resolved

/**
 * A `number` is written as NumberCasesTest holds one alone, wherever a
 * generated type holds it, and a corpus payload's numbers are written back as
 * they were read.
 */
class WireNumberTest {
    /** What the case of `suite` named `case` binds `name` to in a `let`, resolved as the suite resolves it. */
    private fun let(suite: List<CorpusCase>, case: String, name: String): JsonObject {
        val steps = suite.single { it.name == case }.json.jsonObject.getValue("steps").jsonArray
        val stated = steps.firstNotNullOf { (it.jsonObject["let"] as? JsonObject)?.get(name) }
        return checkNotNull(resolved(stated, BOUND)) { "$case binds $name to what only a run tells" }.jsonObject
    }

    @Test
    fun aNumberMaybeLeftOutOrInAListIsWrittenAsOneAloneIs() {
        assertEquals("""{"motivation":"highlighting","density":3}""", wireJson.encodeToString(MarkJobParams.serializer(), HighlightingJobParams(density = 3.0)))
        val line = PageAnchoredTextExtractedLinesItem(p = 1, y = 700.0, h = 12.5, words = listOf(listOf(72.0, 30.5, 0.0, 3.0)))
        assertEquals("""{"p":1,"y":700,"h":12.5,"words":[[72,30.5,0,3]]}""", wireJson.encodeToString(PageAnchoredTextExtractedLinesItem.serializer(), line))
        assertEquals("""{"p":1,"y":700,"h":12.5,"words":[[72,30.5,0,3]]}""", wireJson.encodeToJsonElement(PageAnchoredTextExtractedLinesItem.serializer(), line).toString())
    }

    @Test
    fun aClaimedJobsParamsAreWrittenBackByteForByte() {
        val job = let(ProtocolData.workerSuite(PROTOCOL), "claim-on-start", "job")
        val running = wireJson.decodeFromJsonElement(JobRunning.serializer(), job)
        val read = assertInstanceOf(ParamsRead.Mark::class.java, paramsRead(running.metadata.type, running.params))
        val dispatcherAdds = JobParams.serializer().descriptor.elementNames.toSet()
        val stated = JsonObject(job.getValue("params").jsonObject - dispatcherAdds)
        assertEquals(stated.toString(), wireJson.encodeToString(MarkJobParams.serializer(), read.description))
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
