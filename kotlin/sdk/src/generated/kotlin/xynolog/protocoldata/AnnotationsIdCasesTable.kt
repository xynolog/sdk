// Generated from the model of specs/src/annotations/id-cases.json; do not edit.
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

/** `motivation` of the model of AnnotationsIdCases. */
@Generated
@Serializable
public enum class AnnotationsIdCasesMotivation(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("assessing")
    Assessing("assessing"),

    @SerialName("commenting")
    Commenting("commenting"),

    @SerialName("highlighting")
    Highlighting("highlighting"),

    @SerialName("linking")
    Linking("linking"),

    @SerialName("tagging")
    Tagging("tagging"),
}

/** `derived` of the model of AnnotationsIdCases. */
@Generated
@Serializable
public data class AnnotationsIdCasesDerived(
    public val why: String,
    public val resourceId: String,
    public val motivation: AnnotationsIdCasesMotivation,
    public val anchor: String,
    @Serializable(with = StatedJsonSerializer::class)
    public val body: JsonElement? = null,
    public val id: String,
)

/** `refused` of the model of AnnotationsIdCases. */
@Generated
@Serializable
public data class AnnotationsIdCasesRefused(
    public val why: String,
    public val resourceId: String,
    public val motivation: AnnotationsIdCasesMotivation,
    public val anchor: String,
    public val body: JsonElement,
    public val refused: Boolean,
) {
    init {
        require(refused == true) { "AnnotationsIdCasesRefused states refused as true" }
    }
}

/** `cases_item` of the model of AnnotationsIdCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = AnnotationsIdCasesCasesItemSerializer::class)
public sealed interface AnnotationsIdCasesCasesItem {
    /** The case Derived: its payload, as `value`. */
    @Serializable(with = AnnotationsIdCasesCasesItem.Derived.Serializer::class)
    public data class Derived(public val value: AnnotationsIdCasesDerived) : AnnotationsIdCasesCasesItem {
        internal object Serializer : WrapperSerializer<AnnotationsIdCasesCasesItem.Derived, AnnotationsIdCasesDerived>(AnnotationsIdCasesCasesItem.Derived::class, AnnotationsIdCasesDerived.serializer(), { AnnotationsIdCasesCasesItem.Derived(it) }, AnnotationsIdCasesCasesItem.Derived::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = AnnotationsIdCasesCasesItem.Refused.Serializer::class)
    public data class Refused(public val value: AnnotationsIdCasesRefused) : AnnotationsIdCasesCasesItem {
        internal object Serializer : WrapperSerializer<AnnotationsIdCasesCasesItem.Refused, AnnotationsIdCasesRefused>(AnnotationsIdCasesCasesItem.Refused::class, AnnotationsIdCasesRefused.serializer(), { AnnotationsIdCasesCasesItem.Refused(it) }, AnnotationsIdCasesCasesItem.Refused::value)
    }
}

internal object AnnotationsIdCasesCasesItemSerializer : SignatureUnionSerializer<AnnotationsIdCasesCasesItem>(
    AnnotationsIdCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "resourceId", "motivation", "anchor", "id"),
                allowed = listOf("why", "resourceId", "motivation", "anchor", "body", "id"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "resourceId", "motivation", "anchor", "body", "refused"),
                allowed = listOf("why", "resourceId", "motivation", "anchor", "body", "refused"),
                fixed = listOf("refused" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            AnnotationsIdCasesCasesItem.Derived.serializer(),
            AnnotationsIdCasesCasesItem.Refused.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class AnnotationsIdCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<AnnotationsIdCasesCasesItem>,
)
