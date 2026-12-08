// Generated from the model of specs/src/text/encoding-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Literal
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WrapperSerializer

/** `every_byte` of the model of TextEncodingCases. */
@Generated
@Serializable
public data class TextEncodingCasesEveryByte(
    public val encoding: String,
    public val labels: List<String>,
    public val everyByte: String,
)

/** `bytes` of the model of TextEncodingCases. */
@Generated
@Serializable
public data class TextEncodingCasesBytes(
    public val encoding: String,
    public val labels: List<String>,
    public val bytes: String,
    public val text: String,
)

/** `refused` of the model of TextEncodingCases. */
@Generated
@Serializable
public data class TextEncodingCasesRefused(
    public val encoding: String,
    public val labels: List<String>,
    public val refused: Boolean,
) {
    init {
        require(refused == true) { "TextEncodingCasesRefused states refused as true" }
    }
}

/** `cases_item` of the model of TextEncodingCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = TextEncodingCasesCasesItemSerializer::class)
public sealed interface TextEncodingCasesCasesItem {
    /** The case Every_byte: its payload, as `value`. */
    @Serializable(with = TextEncodingCasesCasesItem.EveryByte.Serializer::class)
    public data class EveryByte(public val value: TextEncodingCasesEveryByte) : TextEncodingCasesCasesItem {
        internal object Serializer : WrapperSerializer<TextEncodingCasesCasesItem.EveryByte, TextEncodingCasesEveryByte>(TextEncodingCasesCasesItem.EveryByte::class, TextEncodingCasesEveryByte.serializer(), { TextEncodingCasesCasesItem.EveryByte(it) }, TextEncodingCasesCasesItem.EveryByte::value)
    }

    /** The case Bytes: its payload, as `value`. */
    @Serializable(with = TextEncodingCasesCasesItem.Bytes.Serializer::class)
    public data class Bytes(public val value: TextEncodingCasesBytes) : TextEncodingCasesCasesItem {
        internal object Serializer : WrapperSerializer<TextEncodingCasesCasesItem.Bytes, TextEncodingCasesBytes>(TextEncodingCasesCasesItem.Bytes::class, TextEncodingCasesBytes.serializer(), { TextEncodingCasesCasesItem.Bytes(it) }, TextEncodingCasesCasesItem.Bytes::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = TextEncodingCasesCasesItem.Refused.Serializer::class)
    public data class Refused(public val value: TextEncodingCasesRefused) : TextEncodingCasesCasesItem {
        internal object Serializer : WrapperSerializer<TextEncodingCasesCasesItem.Refused, TextEncodingCasesRefused>(TextEncodingCasesCasesItem.Refused::class, TextEncodingCasesRefused.serializer(), { TextEncodingCasesCasesItem.Refused(it) }, TextEncodingCasesCasesItem.Refused::value)
    }
}

internal object TextEncodingCasesCasesItemSerializer : SignatureUnionSerializer<TextEncodingCasesCasesItem>(
    TextEncodingCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("encoding", "labels", "everyByte"),
                allowed = listOf("encoding", "labels", "everyByte"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("encoding", "labels", "bytes", "text"),
                allowed = listOf("encoding", "labels", "bytes", "text"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("encoding", "labels", "refused"),
                allowed = listOf("encoding", "labels", "refused"),
                fixed = listOf("refused" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            TextEncodingCasesCasesItem.EveryByte.serializer(),
            TextEncodingCasesCasesItem.Bytes.serializer(),
            TextEncodingCasesCasesItem.Refused.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class TextEncodingCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<TextEncodingCasesCasesItem>,
)
