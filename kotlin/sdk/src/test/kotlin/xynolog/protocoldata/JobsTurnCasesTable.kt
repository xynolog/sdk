// Generated from the model of specs/src/jobs/turn-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `job_type` of the model of JobsTurnCases. */
@Generated
@Serializable
public enum class JobsTurnCasesJobType(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("mark")
    Mark("mark"),

    @SerialName("yield")
    Yield("yield"),
}

/** `job_yield` of the model of JobsTurnCases. */
@Generated
@Serializable
public enum class JobsTurnCasesJobYield(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("resource")
    Resource("resource"),

    @SerialName("anchored-text")
    AnchoredText("anchored-text"),
}

/** `status` of the model of JobsTurnCases. */
@Generated
@Serializable
public enum class JobsTurnCasesStatus(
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

/** `asked_of` of the model of JobsTurnCases. */
@Generated
@Serializable
public enum class JobsTurnCasesAskedOf(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("claimant")
    Claimant("claimant"),

    @SerialName("another")
    Another("another"),
}

/** `queue_item` of the model of JobsTurnCases. */
@Generated
@Serializable
public data class JobsTurnCasesQueueItem(
    public val id: String,
    public val jobType: JobsTurnCasesJobType,
    public val yields: JobsTurnCasesJobYield? = null,
    public val resourceId: String,
    public val status: JobsTurnCasesStatus,
    public val created: String,
    public val rule: Boolean? = null,
    public val askedOf: JobsTurnCasesAskedOf? = null,
    public val byHand: Boolean? = null,
    public val makes: String? = null,
    public val replaces: Boolean? = null,
    public val stopAsked: Boolean? = null,
) {
    init {
        require(rule == null || rule == true) { "JobsTurnCasesQueueItem states rule as true" }
        require(byHand == null || byHand == true) { "JobsTurnCasesQueueItem states byHand as true" }
        require(replaces == null || replaces == true) { "JobsTurnCasesQueueItem states replaces as true" }
        require(stopAsked == null || stopAsked == true) { "JobsTurnCasesQueueItem states stopAsked as true" }
    }
}

/** `cases_item` of the model of JobsTurnCases. */
@Generated
@Serializable
public data class JobsTurnCasesCasesItem(
    public val why: String,
    public val queue: List<JobsTurnCasesQueueItem>,
    public val turns: List<String>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class JobsTurnCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<JobsTurnCasesCasesItem>,
)
