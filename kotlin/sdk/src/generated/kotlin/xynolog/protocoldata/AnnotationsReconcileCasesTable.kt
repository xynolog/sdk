// Generated from the model of specs/src/annotations/reconcile-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** `cases_item` of the model of AnnotationsReconcileCases. */
@Generated
@Serializable
public data class AnnotationsReconcileCasesCasesItem(
    public val why: String,
    public val text: String,
    public val quoted: JsonElement,
    public val reconciled: JsonElement,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class AnnotationsReconcileCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<AnnotationsReconcileCasesCasesItem>,
)
