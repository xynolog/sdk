// Generated from the model of specs/src/worker/citation-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** `format` of the model of WorkerCitationCases. */
@Generated
@Serializable
public enum class WorkerCitationCasesFormat(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("text/plain")
    TextPlain("text/plain"),

    @SerialName("text/markdown")
    TextMarkdown("text/markdown"),

    @SerialName("application/pdf")
    ApplicationPdf("application/pdf"),
}

/** `citations_item` of the model of WorkerCitationCases. */
@Generated
@Serializable
public data class WorkerCitationCasesCitationsItem(
    public val resourceId: String,
    public val annotationId: String? = null,
    public val start: Long,
    public val end: Long,
    public val exact: String,
)

/** `resolved` of the model of WorkerCitationCases. */
@Generated
@Serializable
public data class WorkerCitationCasesResolved(
    public val text: String,
    public val citations: List<WorkerCitationCasesCitationsItem>,
)

/** `cases_item` of the model of WorkerCitationCases. */
@Generated
@Serializable
public data class WorkerCitationCasesCasesItem(
    public val why: String,
    public val text: String,
    public val format: WorkerCitationCasesFormat,
    public val contextResourceIds: List<String>,
    public val contextAnnotationIds: List<String>,
    public val contextNames: Map<String, String>,
    public val resolved: WorkerCitationCasesResolved,
    public val dropped: List<String>,
)

/** `contexts_item` of the model of WorkerCitationCases. */
@Generated
@Serializable
public data class WorkerCitationCasesContextsItem(
    public val why: String,
    public val context: JsonElement,
    public val resourceIds: List<String>,
    public val annotationIds: List<String>,
    public val names: Map<String, String>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class WorkerCitationCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<WorkerCitationCasesCasesItem>,
    public val contexts: List<WorkerCitationCasesContextsItem>,
)
