// Generated from the model of specs/src/archivist/shard-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `cases_item` of the model of ArchivistShardCases. */
@Generated
@Serializable
public data class ArchivistShardCasesCasesItem(
    public val why: String,
    public val key: String,
    public val shard: String,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ArchivistShardCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<ArchivistShardCasesCasesItem>,
)
