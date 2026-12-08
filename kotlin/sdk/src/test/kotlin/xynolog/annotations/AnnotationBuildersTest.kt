package xynolog.annotations

import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.errors.SpanRefusal
import xynolog.errors.SpanRefusedError
import xynolog.identifiers.ResourceId
import xynolog.protocoldata.AnnotationsBuilderCasesCasesItem
import xynolog.protocoldata.AnnotationsBuilderCasesCasesItem.PdfBuilt
import xynolog.protocoldata.AnnotationsBuilderCasesCasesItem.PdfRefused
import xynolog.protocoldata.AnnotationsBuilderCasesCasesItem.TextBuilt
import xynolog.protocoldata.AnnotationsBuilderCasesCasesItem.TextRefused
import xynolog.protocoldata.AnnotationsBuilderCasesGenerator
import xynolog.protocoldata.AnnotationsBuilderCasesMotivation
import xynolog.protocoldata.AnnotationsBuilderCasesSpan
import xynolog.protocoldata.ProtocolData
import xynolog.types.Agent
import xynolog.types.AnchoredText
import xynolog.types.Annotation
import xynolog.types.AnnotationBodies
import xynolog.types.Motivation
import xynolog.types.TextSpan
import xynolog.types.TextualBody
import xynolog.types.wireJson
import java.time.Duration
import java.time.Instant

private val MOMENT = Regex("""\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z""")

/** What a case states of a built annotation: all of it but `created`, which is held here to be the moment it was built. */
private fun withoutItsMoment(built: Annotation): JsonObject {
    val written = wireJson.encodeToJsonElement(Annotation.serializer(), built).jsonObject
    val created = written.getValue("created").jsonPrimitive.content
    assertTrue(MOMENT.matches(created), "$created is not an RFC 3339 date-time in UTC to the millisecond")
    assertTrue(Duration.between(Instant.parse(created), Instant.now()).abs() < Duration.ofMinutes(1), "$created is not now")
    return JsonObject(written - "created")
}

/** The annotation builders, held to protocol/specs/src/annotations/builder-cases.json: an annotation of a span (`cases`), and one of a resource as a whole (`resources`). */
class AnnotationBuildersTest {
    private val table = ProtocolData.annotationsBuilderCases(PROTOCOL)
    private val cases = table.cases
    private val resources = table.resources

    /** The SDK's motivation the table states, read from the word the wire spells it as. */
    private fun motivationOf(stated: AnnotationsBuilderCasesMotivation) = wireJson.decodeFromJsonElement(Motivation.serializer(), JsonPrimitive(stated.value))

    /** What made the annotation, as the SDK reads what the table states of it. */
    private fun agentOf(stated: AnnotationsBuilderCasesGenerator) = wireJson.decodeFromJsonElement(Agent.serializer(), wireJson.encodeToJsonElement(AnnotationsBuilderCasesGenerator.serializer(), stated))

    private fun bodyOf(stated: JsonElement?): AnnotationBodies? = stated?.let { wireJson.decodeFromJsonElement(AnnotationBodies.serializer(), it) }

    private fun anchoredOf(stated: JsonElement) = wireJson.decodeFromJsonElement(AnchoredText.serializer(), stated)

    /** A refused case's span. None where an offset is no whole number: a span here holds two, so such an offset is refused where the span would be made. */
    private fun spanOf(stated: AnnotationsBuilderCasesSpan): TextSpan? =
        if (stated.start % 1.0 == 0.0 && stated.end % 1.0 == 0.0) wireJson.decodeFromJsonElement(TextSpan.serializer(), wireJson.encodeToJsonElement(AnnotationsBuilderCasesSpan.serializer(), stated)) else null

    /** A case's annotation of `span`: of its text, or of its PDF's anchored text. */
    private fun build(case: AnnotationsBuilderCasesCasesItem, span: TextSpan): Annotation = when (case) {
        is TextBuilt -> case.value.let { annotationOfSpan(it.text, span, ResourceId(it.resourceId), motivationOf(it.motivation), agentOf(it.generator), bodyOf(it.body)) }
        is TextRefused -> case.value.let { annotationOfSpan(it.text, span, ResourceId(it.resourceId), motivationOf(it.motivation), agentOf(it.generator), bodyOf(it.body)) }
        is PdfBuilt -> case.value.let { annotationOfSpan(anchoredOf(it.anchored), span, ResourceId(it.resourceId), motivationOf(it.motivation), agentOf(it.generator), bodyOf(it.body)) }
        is PdfRefused -> case.value.let { annotationOfSpan(anchoredOf(it.anchored), span, ResourceId(it.resourceId), motivationOf(it.motivation), agentOf(it.generator), bodyOf(it.body)) }
    }

    @Test
    fun theTableHasItsCasesAndEachIsOfATextOrOfAPdfAndIsBuiltOrRefused() {
        // That each case is of a text or of a PDF, and is built or refused, is what its type states.
        assertTrue(cases.size >= 33 && resources.size >= 4)
    }

    @Test
    fun whatNoCaseCanStateIsTheMomentAnAnnotationWasBuilt() {
        assertEquals(listOf("created") to listOf("created"), table.unstated.cases to table.unstated.resources)
    }

    @Test
    fun theBuildersTheTableNamesAreThese() {
        assertEquals(listOf("reconcile", "annotationOfSpan", "annotationOfResource"), table.builders)
    }

    @TestFactory
    fun anAnnotationOfASpanIsBuiltAsTheTableSays(): List<DynamicTest> = cases.mapNotNull { case ->
        val (why, span, annotation) = when (case) {
            is TextBuilt -> Triple(case.value.why, case.value.span, case.value.annotation)
            is PdfBuilt -> Triple(case.value.why, case.value.span, case.value.annotation)
            is TextRefused, is PdfRefused -> return@mapNotNull null
        }
        DynamicTest.dynamicTest(why) {
            val built = withoutItsMoment(build(case, wireJson.decodeFromJsonElement(TextSpan.serializer(), span)))
            assertEquals(annotation, built, "built as $built")
        }
    }

    @TestFactory
    fun aSpanThatIsNotTheTextsIsRefusedByTheNameTheTableGives(): List<DynamicTest> = cases.mapNotNull { case ->
        val (why, stated, refusal) = when (case) {
            is TextRefused -> Triple(case.value.why, case.value.span, case.value.refused)
            is PdfRefused -> Triple(case.value.why, case.value.span, case.value.refused)
            is TextBuilt, is PdfBuilt -> return@mapNotNull null
        }
        DynamicTest.dynamicTest(why) {
            val span = spanOf(stated)
            if (span == null) {
                // A span here holds two whole numbers, so an offset that is none is refused where the span is made.
                assertEquals(SpanRefusal.SpanOutOfRange.code, refusal)
            } else {
                val refused = assertThrows(SpanRefusedError::class.java) { build(case, span) }
                assertEquals(refusal, refused.code)
            }
        }
    }

    @Test
    fun theRefusalsTheTableStatesAreTheVocabularyOfTheErrorCodesAndNoOther() {
        val refusals = cases.mapNotNull { case ->
            when (case) {
                is TextRefused -> case.value.refused
                is PdfRefused -> case.value.refused
                is TextBuilt, is PdfBuilt -> null
            }
        }
        assertEquals(SpanRefusal.entries.map { it.code }.sorted(), refusals.toSet().sorted())
    }

    @TestFactory
    fun anAnnotationOfAResourceIsBuiltAsTheTableSays(): List<DynamicTest> = resources.map { case ->
        DynamicTest.dynamicTest(case.why) {
            val built = withoutItsMoment(annotationOfResource(ResourceId(case.resourceId), motivationOf(case.motivation), case.generator?.let(::agentOf), bodyOf(case.body)))
            assertEquals(case.annotation, built, "built as $built")
        }
    }

    @Test
    fun anOptionGivenAsNothingIsAnOptionNotGivenInWhatIsWrittenAndInTheId() {
        fun commented(body: TextualBody): JsonObject = withoutItsMoment(
            annotationOfSpan(
                "Ada Lovelace wrote the first algorithm.",
                TextSpan(0, 12, "Ada Lovelace", null, null),
                ResourceId("res-1"),
                Motivation.Commenting,
                agentOf(cases.filterIsInstance<TextBuilt>().first().value.generator),
                body,
            ),
        )
        val withNothing = commented(TextualBody(value = "an author", purpose = null, format = null))
        assertEquals(JsonObject(mapOf("type" to JsonPrimitive("TextualBody"), "value" to JsonPrimitive("an author"))), withNothing.getValue("body"))
        assertEquals(withNothing, commented(TextualBody(value = "an author")))
    }
}
