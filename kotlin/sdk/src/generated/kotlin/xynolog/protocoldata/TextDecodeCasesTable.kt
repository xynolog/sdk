// Generated from the model of specs/src/text/decode-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WrapperSerializer

/** `text` of the model of TextDecodeCases. */
@Generated
@Serializable
public data class TextDecodeCasesText(
    public val why: String,
    public val contentType: String,
    public val bytes: String,
    public val text: String,
)

/** `refused` of the model of TextDecodeCases. */
@Generated
@Serializable
public data class TextDecodeCasesRefused(
    public val why: String,
    public val contentType: String,
    public val bytes: String,
    public val refused: String,
)

/** `cases_item` of the model of TextDecodeCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = TextDecodeCasesCasesItemSerializer::class)
public sealed interface TextDecodeCasesCasesItem {
    /** The case Text: its payload, as `value`. */
    @Serializable(with = TextDecodeCasesCasesItem.Text.Serializer::class)
    public data class Text(public val value: TextDecodeCasesText) : TextDecodeCasesCasesItem {
        internal object Serializer : WrapperSerializer<TextDecodeCasesCasesItem.Text, TextDecodeCasesText>(TextDecodeCasesCasesItem.Text::class, TextDecodeCasesText.serializer(), { TextDecodeCasesCasesItem.Text(it) }, TextDecodeCasesCasesItem.Text::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = TextDecodeCasesCasesItem.Refused.Serializer::class)
    public data class Refused(public val value: TextDecodeCasesRefused) : TextDecodeCasesCasesItem {
        internal object Serializer : WrapperSerializer<TextDecodeCasesCasesItem.Refused, TextDecodeCasesRefused>(TextDecodeCasesCasesItem.Refused::class, TextDecodeCasesRefused.serializer(), { TextDecodeCasesCasesItem.Refused(it) }, TextDecodeCasesCasesItem.Refused::value)
    }
}

internal object TextDecodeCasesCasesItemSerializer : SignatureUnionSerializer<TextDecodeCasesCasesItem>(
    TextDecodeCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "contentType", "bytes", "text"),
                allowed = listOf("why", "contentType", "bytes", "text"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "contentType", "bytes", "refused"),
                allowed = listOf("why", "contentType", "bytes", "refused"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            TextDecodeCasesCasesItem.Text.serializer(),
            TextDecodeCasesCasesItem.Refused.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class TextDecodeCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<TextDecodeCasesCasesItem>,
)
