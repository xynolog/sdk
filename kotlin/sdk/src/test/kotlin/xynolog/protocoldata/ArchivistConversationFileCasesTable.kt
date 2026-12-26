// Generated from the model of specs/src/archivist/conversation-file-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `messages_item` of the model of ArchivistConversationFileCases. */
@Generated
@Serializable
public data class ArchivistConversationFileCasesMessagesItem(
    public val why: String,
    public val conversationId: String,
    public val turnId: String,
    public val resourceId: String,
)

/** `given_text_kind` of the model of ArchivistConversationFileCases. */
@Generated
@Serializable
public enum class ArchivistConversationFileCasesGivenTextKind(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("instructions")
    Instructions("instructions"),

    @SerialName("tool-definitions")
    ToolDefinitions("tool-definitions"),
}

/** `given_item` of the model of ArchivistConversationFileCases. */
@Generated
@Serializable
public data class ArchivistConversationFileCasesGivenItem(
    public val why: String,
    public val madeAs: ArchivistConversationFileCasesGivenTextKind,
    public val sent: String,
    public val kept: String,
    public val name: String,
    public val format: String,
    public val contentChecksum: String,
    public val resourceId: String,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ArchivistConversationFileCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val messages: List<ArchivistConversationFileCasesMessagesItem>,
    public val given: List<ArchivistConversationFileCasesGivenItem>,
)
