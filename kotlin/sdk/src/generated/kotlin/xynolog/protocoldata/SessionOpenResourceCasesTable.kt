// Generated from the model of specs/src/session/open-resource-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `kb` of the model of SessionOpenResourceCases. */
@Generated
@Serializable
public enum class SessionOpenResourceCasesKb(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("itself")
    Itself("itself"),

    @SerialName("unanswered")
    Unanswered("unanswered"),
}

/** `resources_value` of the model of SessionOpenResourceCases. */
@Generated
@Serializable
public enum class SessionOpenResourceCasesResourcesValue(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("ready")
    Ready("ready"),

    @SerialName("gone")
    Gone("gone"),

    @SerialName("unanswered")
    Unanswered("unanswered"),
}

/** `cases_item` of the model of SessionOpenResourceCases. */
@Generated
@Serializable
public data class SessionOpenResourceCasesCasesItem(
    public val why: String,
    public val kb: SessionOpenResourceCasesKb,
    public val open: List<String>,
    public val resources: Map<String, SessionOpenResourceCasesResourcesValue>,
    public val asked: List<String>,
    public val stillOpen: List<String>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class SessionOpenResourceCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<SessionOpenResourceCasesCasesItem>,
)
