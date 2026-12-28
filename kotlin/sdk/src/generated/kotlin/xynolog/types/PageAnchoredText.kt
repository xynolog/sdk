// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What the bytes of an anchored text are, as JSON, where its words have places on pages: the text with each word's place, the words packed in lines, or a decline naming why there is no text. definitions/tables/text/unpack_cases.ml states the ExtractionOutcome each unpacks to, and what is refused that no schema can state. */
@Generated
@Serializable(with = PageAnchoredTextSerializer::class)
public sealed interface PageAnchoredText

@Generated
internal object PageAnchoredTextSerializer : SignatureUnionSerializer<PageAnchoredText>(
    PageAnchoredText::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("text", "lines", "method"),
                allowed = listOf("text", "lines", "method", "pdfClass", "ocrConfidence", "unreadPages"),
                fixed = listOf("method" to listOf(Literal.Text("pdf-text-layer"), Literal.Text("table"), Literal.Text("form"), Literal.Text("ocr"), Literal.Text("transcribed")), "pdfClass" to listOf(Literal.Text("A"), Literal.Text("B"), Literal.Text("C"), Literal.Text("D"), Literal.Text("E"), Literal.Text("F"), Literal.Text("G"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("declined"),
                allowed = listOf("declined"),
                fixed = listOf("declined" to listOf(Literal.Text("no-text-layer"), Literal.Text("encrypted"), Literal.Text("corrupt"), Literal.Text("too-large"), Literal.Text("language-not-taken"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            PageAnchoredTextExtracted.serializer(),
            PageAnchoredTextDeclined.serializer(),
        )
    },
)
