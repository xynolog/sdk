// Generated from the model of specs/src/weaver/fold-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** `turns_item` of the model of WeaverFoldCases. */
@Generated
@Serializable
public data class WeaverFoldCasesTurnsItem(
    public val turnId: String,
    public val priorTurnId: String? = null,
    public val resourceId: String,
)

/** `conversations_item` of the model of WeaverFoldCases. */
@Generated
@Serializable
public data class WeaverFoldCasesConversationsItem(
    public val conversationId: String,
    public val created: String,
    public val turns: List<WeaverFoldCasesTurnsItem>,
    public val given: List<String>,
)

/** `graph` of the model of WeaverFoldCases. */
@Generated
@Serializable
public data class WeaverFoldCasesGraph(
    public val resources: List<JsonElement>,
    public val annotations: List<JsonElement>,
    public val conversations: List<WeaverFoldCasesConversationsItem>,
)

/** `cases_item` of the model of WeaverFoldCases. */
@Generated
@Serializable
public data class WeaverFoldCasesCasesItem(
    public val why: String,
    public val history: List<JsonElement>,
    public val graph: WeaverFoldCasesGraph,
    public val applied: Map<String, Long>,
    public val refused: Long? = null,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class WeaverFoldCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<WeaverFoldCasesCasesItem>,
)
