// Generated from the model of specs/src/steward/pause-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `status` of the model of StewardPauseCases. */
@Generated
@Serializable
public enum class StewardPauseCasesStatus(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("pending")
    Pending("pending"),

    @SerialName("running")
    Running("running"),

    @SerialName("complete")
    Complete("complete"),

    @SerialName("failed")
    Failed("failed"),

    @SerialName("cancelled")
    Cancelled("cancelled"),
}

/** `failure_class` of the model of StewardPauseCases. */
@Generated
@Serializable
public enum class StewardPauseCasesFailureClass(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("transient")
    Transient("transient"),

    @SerialName("deterministic")
    Deterministic("deterministic"),

    @SerialName("withheld")
    Withheld("withheld"),
}

/** `queue_item` of the model of StewardPauseCases. */
@Generated
@Serializable
public data class StewardPauseCasesQueueItem(
    public val rule: String? = null,
    public val status: StewardPauseCasesStatus,
    public val stopAsked: Boolean? = null,
    public val completedAt: String? = null,
    public val failureClass: StewardPauseCasesFailureClass? = null,
) {
    init {
        require(stopAsked == null || stopAsked == true) { "StewardPauseCasesQueueItem states stopAsked as true" }
    }
}

/** `asks_for` of the model of StewardPauseCases. */
@Generated
@Serializable
public enum class StewardPauseCasesAsksFor(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("everything")
    Everything("everything"),

    @SerialName("one")
    One("one"),

    @SerialName("nothing")
    Nothing("nothing"),
}

/** `rules_item` of the model of StewardPauseCases. */
@Generated
@Serializable
public data class StewardPauseCasesRulesItem(
    public val rule: String,
    public val asksFor: StewardPauseCasesAsksFor,
)

/** `cases_item` of the model of StewardPauseCases. */
@Generated
@Serializable
public data class StewardPauseCasesCasesItem(
    public val why: String,
    public val queue: List<StewardPauseCasesQueueItem>,
    public val rules: List<StewardPauseCasesRulesItem>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class StewardPauseCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<StewardPauseCasesCasesItem>,
)
