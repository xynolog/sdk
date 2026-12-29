// Generated from the model of specs/src/jobs/retry-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `failure_class` of the model of JobsRetryCases. */
@Generated
@Serializable
public enum class JobsRetryCasesFailureClass(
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

/** `cases_item` of the model of JobsRetryCases. */
@Generated
@Serializable
public data class JobsRetryCasesCasesItem(
    public val why: String,
    public val retryCount: Long,
    public val maxRetries: Long,
    public val failureClass: JobsRetryCasesFailureClass? = null,
    public val stopAsked: Boolean? = null,
    public val resourceMade: Boolean? = null,
    public val retries: Boolean,
) {
    init {
        require(stopAsked == null || stopAsked == true) { "JobsRetryCasesCasesItem states stopAsked as true" }
        require(resourceMade == null || resourceMade == true) { "JobsRetryCasesCasesItem states resourceMade as true" }
    }
}

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class JobsRetryCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<JobsRetryCasesCasesItem>,
)
