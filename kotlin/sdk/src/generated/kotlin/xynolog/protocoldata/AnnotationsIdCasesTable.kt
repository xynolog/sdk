// Generated from the model of specs/src/annotations/id-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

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

/** `cases_item` of the model of AnnotationsIdCases. */
@Generated
@Serializable
public data class AnnotationsIdCasesCasesItem(
    public val why: String,
    public val resourceId: String,
    public val motivation: AnnotationsIdCasesMotivation,
    public val anchor: String,
    @Serializable(with = StatedJsonSerializer::class)
    public val body: JsonElement? = null,
    public val id: String,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class AnnotationsIdCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<AnnotationsIdCasesCasesItem>,
)
