package xynolog.annotations

import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.protocoldata.AnnotationsReaderCasesCasesItem
import xynolog.protocoldata.AnnotationsReaderCasesReads
import xynolog.protocoldata.ProtocolData
import xynolog.types.Annotation
import xynolog.types.AnnotationSelector
import xynolog.types.TextQuoteSelector
import xynolog.types.wireJson

private fun said(text: String?): JsonElement = text?.let(::JsonPrimitive) ?: JsonNull

private fun said(selector: AnnotationSelector?): JsonElement = selector?.let { wireJson.encodeToJsonElement(AnnotationSelector.serializer(), it) } ?: JsonNull

private fun said(quote: TextQuoteSelector?): JsonElement = quote?.let { wireJson.encodeToJsonElement(TextQuoteSelector.serializer(), it) } ?: JsonNull

/** What each reader the table names gives of an annotation, as the table writes it. */
private val READERS: Map<String, (Annotation) -> JsonElement> = mapOf(
    "bodySource" to { a -> said(bodySource(a.body)?.value) },
    "isBodyResolved" to { a -> JsonPrimitive(isBodyResolved(a.body)) },
    "targetSource" to { a -> said(targetSource(a.target).value) },
    "targetSelector" to { a -> said(targetSelector(a.target)) },
    "isHighlight" to { a -> JsonPrimitive(isHighlight(a)) },
    "isReference" to { a -> JsonPrimitive(isReference(a)) },
    "isAssessment" to { a -> JsonPrimitive(isAssessment(a)) },
    "isComment" to { a -> JsonPrimitive(isComment(a)) },
    "isTag" to { a -> JsonPrimitive(isTag(a)) },
    "commentText" to { a -> said(commentText(a)) },
    "isStubReference" to { a -> JsonPrimitive(isStubReference(a)) },
    "isResolvedReference" to { a -> JsonPrimitive(isResolvedReference(a)) },
    "exactText" to { a -> said(exactText(targetSelector(a.target))) },
    "annotationExactText" to { a -> said(annotationExactText(a)) },
    "textQuoteSelector" to { a -> said(targetSelector(a.target)?.let { textQuoteSelector(it) }) },
    "entityTypes" to { a -> JsonArray(entityTypes(a).map(::JsonPrimitive)) },
    "tagCategory" to { a -> said(tagCategory(a)) },
    "tagSchemaId" to { a -> said(tagSchemaId(a)) },
)

/** The readers of an annotation, held to protocol/specs/src/annotations/reader-cases.json. */
class AnnotationReadersTest {
    private val table = ProtocolData.annotationsReaderCases(PROTOCOL)
    private val readers = table.readers
    private val cases = table.cases

    /** What a case states each reader gives, by the reader's name, as the table writes it. */
    private fun reads(case: AnnotationsReaderCasesCasesItem) = wireJson.encodeToJsonElement(AnnotationsReaderCasesReads.serializer(), case.reads).jsonObject

    @Test
    fun thereIsAReaderHereForEachTheTableNamesAndNoOther() {
        assertEquals(readers.sorted(), READERS.keys.sorted())
        assertEquals(18, readers.size)
    }

    @Test
    fun everyCaseStatesEveryReader() {
        for (case in cases) {
            assertEquals(readers.sorted(), reads(case).keys.sorted(), case.why)
        }
        assertTrue(cases.isNotEmpty())
    }

    @TestFactory
    fun everyReaderGivesWhatTheTableSays(): List<DynamicTest> = cases.map { case ->
        DynamicTest.dynamicTest(case.why) {
            val annotation = wireJson.decodeFromJsonElement(Annotation.serializer(), case.annotation)
            for ((reader, answer) in reads(case)) {
                val given = READERS.getValue(reader)(annotation)
                assertEquals(answer, given, "$reader gave $given, not $answer")
            }
        }
    }
}
