// Generated from the model of specs/src/json/binary-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `cases_item` of the model of JsonBinaryCases. */
@Generated
@Serializable
public data class JsonBinaryCasesCasesItem(
    public val why: String,
    public val text: String,
    public val bytes: String?,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class JsonBinaryCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<JsonBinaryCasesCasesItem>,
)
