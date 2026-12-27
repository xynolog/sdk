// Generated from the model of specs/src/jobs/filter-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** `job_type` of the model of JobsFilterCases. */
@Generated
@Serializable
public enum class JobsFilterCasesJobType(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("mark")
    Mark("mark"),

    @SerialName("yield")
    Yield("yield"),
}

/** `motivation` of the model of JobsFilterCases. */
@Generated
@Serializable
public enum class JobsFilterCasesMotivation(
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

/** `job_yield` of the model of JobsFilterCases. */
@Generated
@Serializable
public enum class JobsFilterCasesJobYield(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("resource")
    Resource("resource"),

    @SerialName("anchored-text")
    AnchoredText("anchored-text"),
}

/** `params` of the model of JobsFilterCases. */
@Generated
@Serializable
public data class JobsFilterCasesParams(
    public val motivation: JobsFilterCasesMotivation? = null,
    public val yields: JobsFilterCasesJobYield? = null,
    public val mediaType: String? = null,
    public val schemaId: String? = null,
    public val categories: List<String>? = null,
    public val title: String? = null,
    public val storageUri: String? = null,
    public val outputMediaType: String? = null,
    public val tone: String? = null,
    public val language: String? = null,
    public val entityTypes: List<String>? = null,
    public val resourceId: String? = null,
) {
    init {
        require(mediaType == null || mediaType == "application/pdf") { "JobsFilterCasesParams states mediaType as \"application/pdf\"" }
    }
}

/** `job` of the model of JobsFilterCases. */
@Generated
@Serializable
public data class JobsFilterCasesJob(
    public val jobType: JobsFilterCasesJobType,
    public val params: JobsFilterCasesParams,
)

/** `cases_item` of the model of JobsFilterCases. */
@Generated
@Serializable
public data class JobsFilterCasesCasesItem(
    public val why: String,
    public val filter: JsonElement,
    public val job: JobsFilterCasesJob,
    public val matches: Boolean,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class JobsFilterCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<JobsFilterCasesCasesItem>,
)
