// Generated from the model of specs/src/text/unpack-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.json.JsonElement
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Literal
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WrapperSerializer

/** `unpacked` of the model of TextUnpackCases. */
@Generated
@Serializable
public data class TextUnpackCasesUnpacked(
    public val why: String,
    public val packed: String,
    public val unpacked: JsonElement,
)

/** `refused` of the model of TextUnpackCases. */
@Generated
@Serializable
public data class TextUnpackCasesRefused(
    public val why: String,
    public val packed: String,
    public val refused: Boolean,
) {
    init {
        require(refused == true) { "TextUnpackCasesRefused states refused as true" }
    }
}

/** `cases_item` of the model of TextUnpackCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = TextUnpackCasesCasesItemSerializer::class)
public sealed interface TextUnpackCasesCasesItem {
    /** The case Unpacked: its payload, as `value`. */
    @Serializable(with = TextUnpackCasesCasesItem.Unpacked.Serializer::class)
    public data class Unpacked(public val value: TextUnpackCasesUnpacked) : TextUnpackCasesCasesItem {
        internal object Serializer : WrapperSerializer<TextUnpackCasesCasesItem.Unpacked, TextUnpackCasesUnpacked>(TextUnpackCasesCasesItem.Unpacked::class, TextUnpackCasesUnpacked.serializer(), { TextUnpackCasesCasesItem.Unpacked(it) }, TextUnpackCasesCasesItem.Unpacked::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = TextUnpackCasesCasesItem.Refused.Serializer::class)
    public data class Refused(public val value: TextUnpackCasesRefused) : TextUnpackCasesCasesItem {
        internal object Serializer : WrapperSerializer<TextUnpackCasesCasesItem.Refused, TextUnpackCasesRefused>(TextUnpackCasesCasesItem.Refused::class, TextUnpackCasesRefused.serializer(), { TextUnpackCasesCasesItem.Refused(it) }, TextUnpackCasesCasesItem.Refused::value)
    }
}

internal object TextUnpackCasesCasesItemSerializer : SignatureUnionSerializer<TextUnpackCasesCasesItem>(
    TextUnpackCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "packed", "unpacked"),
                allowed = listOf("why", "packed", "unpacked"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "packed", "refused"),
                allowed = listOf("why", "packed", "refused"),
                fixed = listOf("refused" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            TextUnpackCasesCasesItem.Unpacked.serializer(),
            TextUnpackCasesCasesItem.Refused.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class TextUnpackCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<TextUnpackCasesCasesItem>,
)
