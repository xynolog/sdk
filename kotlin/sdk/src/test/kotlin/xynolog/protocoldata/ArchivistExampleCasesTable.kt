// Generated from the model of specs/src/archivist/example-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** `content_item` of the model of ArchivistExampleCases. */
@Generated
@Serializable
public data class ArchivistExampleCasesContentItem(
    public val path: String,
    public val text: String,
)

/** `files_item` of the model of ArchivistExampleCases. */
@Generated
@Serializable
public data class ArchivistExampleCasesFilesItem(
    public val path: String,
    public val text: String,
    @Serializable(with = StatedJsonSerializer::class)
    public val value: JsonElement? = null,
)

/** `derived_item` of the model of ArchivistExampleCases. */
@Generated
@Serializable
public data class ArchivistExampleCasesDerivedItem(
    public val path: String,
    public val value: JsonElement,
)

/** `conversations_item` of the model of ArchivistExampleCases. */
@Generated
@Serializable
public data class ArchivistExampleCasesConversationsItem(
    public val conversation: JsonElement,
    public val runs: List<JsonElement>,
)

/** `cases_item` of the model of ArchivistExampleCases. */
@Generated
@Serializable
public data class ArchivistExampleCasesCasesItem(
    public val why: String,
    public val content: List<ArchivistExampleCasesContentItem>,
    public val files: List<ArchivistExampleCasesFilesItem>,
    public val derived: List<ArchivistExampleCasesDerivedItem>,
    public val conversations: List<ArchivistExampleCasesConversationsItem>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ArchivistExampleCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<ArchivistExampleCasesCasesItem>,
)
