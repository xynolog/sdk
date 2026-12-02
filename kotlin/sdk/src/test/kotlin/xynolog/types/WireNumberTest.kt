package xynolog.types

import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.descriptors.elementNames
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertInstanceOf
import org.junit.jupiter.api.Test
import xynolog.Spec
import xynolog.jobs.ParamsRead
import xynolog.jobs.paramsRead
import xynolog.resolved
import kotlin.io.path.readText
import kotlin.math.pow

/**
 * A `number` is written as every Xynolog SDK writes it: a whole one below
 * 2^53 in magnitude as the integer it is, and any other as a Double is.
 */
class WireNumberTest {
    /** What a case's `let` binds `name` to, resolved as the suite resolves it. */
    private fun let(case: String, name: String): JsonObject {
        val steps = Json.parseToJsonElement(Spec.conformance.resolve(case).readText()).jsonObject.getValue("steps").jsonArray
        val stated = steps.firstNotNullOf { (it.jsonObject["let"] as? JsonObject)?.get(name) }
        return checkNotNull(resolved(stated, Spec.bound)) { "$case binds $name to what only a run tells" }.jsonObject
    }

    private fun written(percentage: Double): String = wireJson.encodeToString(JobProgress.serializer(), JobProgress(percentage = percentage))

    @Test
    fun aWholeNumberBelowTwoToThe53IsWrittenAsAnIntegerAndAnyOtherAsADouble() {
        assertEquals("""{"percentage":3}""", written(3.0))
        assertEquals("""{"percentage":0}""", written(0.0))
        assertEquals("""{"percentage":0}""", written(-0.0))
        assertEquals("""{"percentage":-4}""", written(-4.0))
        assertEquals("""{"percentage":0.5}""", written(0.5))
        assertEquals("""{"percentage":9007199254740991}""", written(2.0.pow(53) - 1))
        assertEquals("""{"percentage":${2.0.pow(53)}}""", written(2.0.pow(53)))
        assertEquals("""{"percentage":${-(2.0.pow(53))}}""", written(-(2.0.pow(53))))
    }

    @Test
    fun aNumberMaybeLeftOutOrInAListIsWrittenAsOneAloneIs() {
        assertEquals("""{"motivation":"highlighting","density":3}""", wireJson.encodeToString(MarkJobParams.serializer(), HighlightingJobParams(density = 3.0)))
        val line = AnchoredTextExtractedEntryLinesItem(p = 1, y = 700.0, h = 12.5, words = listOf(listOf(72.0, 30.5, 0.0, 3.0)))
        assertEquals("""{"p":1,"y":700,"h":12.5,"words":[[72,30.5,0,3]]}""", wireJson.encodeToString(AnchoredTextExtractedEntryLinesItem.serializer(), line))
        assertEquals("""{"p":1,"y":700,"h":12.5,"words":[[72,30.5,0,3]]}""", wireJson.encodeToJsonElement(AnchoredTextExtractedEntryLinesItem.serializer(), line).toString())
    }

    @Test
    fun aClaimedJobsParamsAreWrittenBackByteForByte() {
        val job = let("worker/cases/claim-on-start.json", "job")
        val running = wireJson.decodeFromJsonElement(JobRunning.serializer(), job)
        val read = assertInstanceOf(ParamsRead.Mark::class.java, paramsRead(running.metadata.type, running.params))
        val dispatcherAdds = JobParams.serializer().descriptor.elementNames.toSet()
        val stated = JsonObject(job.getValue("params").jsonObject - dispatcherAdds)
        assertEquals(stated.toString(), wireJson.encodeToString(MarkJobParams.serializer(), read.description))
    }

    @Test
    fun anAnchoredTextsNumbersAreWrittenBackByteForByte() {
        val anchored = let("sdk/wire/content-read.json", "anchored")
        val read = wireJson.decodeFromJsonElement(AnchoredTextAnswer.serializer(), anchored)
        // ExtractedText declares its text and items first, where the case states them last: the whole is the same value.
        assertEquals(anchored, wireJson.encodeToJsonElement(AnchoredTextAnswer.serializer(), read))
        val extracted = assertInstanceOf(ExtractedText::class.java, read)
        assertEquals(anchored.getValue("ocrConfidence").toString(), wireJson.encodeToString(OcrConfidence.serializer(), checkNotNull(extracted.ocrConfidence)))
        assertEquals(anchored.getValue("items").toString(), wireJson.encodeToString(ListSerializer(PdfTextItem.serializer()), extracted.items))
    }
}
