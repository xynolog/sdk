// Generated from the model of specs/src/text/anchored-text-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.json.JsonElement
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WrapperSerializer

/** `taken` of the model of TextAnchoredTextCases. */
@Generated
@Serializable
public data class TextAnchoredTextCasesTaken(
    public val why: String,
    public val resource: JsonElement,
    public val taken: String,
)

/** `absent_absent` of the model of TextAnchoredTextCases. */
@Generated
@Serializable
public enum class TextAnchoredTextCasesAbsentAbsent(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("not-yet")
    NotYet("not-yet"),

    @SerialName("no-map")
    NoMap("no-map"),
}

/** `absent` of the model of TextAnchoredTextCases. */
@Generated
@Serializable
public data class TextAnchoredTextCasesAbsent(
    public val why: String,
    public val resource: JsonElement,
    public val absent: TextAnchoredTextCasesAbsentAbsent,
)

/** `cases_item` of the model of TextAnchoredTextCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = TextAnchoredTextCasesCasesItemSerializer::class)
public sealed interface TextAnchoredTextCasesCasesItem {
    /** The case Taken: its payload, as `value`. */
    @Serializable(with = TextAnchoredTextCasesCasesItem.Taken.Serializer::class)
    public data class Taken(public val value: TextAnchoredTextCasesTaken) : TextAnchoredTextCasesCasesItem {
        internal object Serializer : WrapperSerializer<TextAnchoredTextCasesCasesItem.Taken, TextAnchoredTextCasesTaken>(TextAnchoredTextCasesCasesItem.Taken::class, TextAnchoredTextCasesTaken.serializer(), { TextAnchoredTextCasesCasesItem.Taken(it) }, TextAnchoredTextCasesCasesItem.Taken::value)
    }

    /** The case Absent: its payload, as `value`. */
    @Serializable(with = TextAnchoredTextCasesCasesItem.Absent.Serializer::class)
    public data class Absent(public val value: TextAnchoredTextCasesAbsent) : TextAnchoredTextCasesCasesItem {
        internal object Serializer : WrapperSerializer<TextAnchoredTextCasesCasesItem.Absent, TextAnchoredTextCasesAbsent>(TextAnchoredTextCasesCasesItem.Absent::class, TextAnchoredTextCasesAbsent.serializer(), { TextAnchoredTextCasesCasesItem.Absent(it) }, TextAnchoredTextCasesCasesItem.Absent::value)
    }
}

internal object TextAnchoredTextCasesCasesItemSerializer : SignatureUnionSerializer<TextAnchoredTextCasesCasesItem>(
    TextAnchoredTextCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "resource", "taken"),
                allowed = listOf("why", "resource", "taken"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "resource", "absent"),
                allowed = listOf("why", "resource", "absent"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            TextAnchoredTextCasesCasesItem.Taken.serializer(),
            TextAnchoredTextCasesCasesItem.Absent.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class TextAnchoredTextCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<TextAnchoredTextCasesCasesItem>,
)
