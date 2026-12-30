// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** The key whose shard is in the path: the id of the resource or of the conversation it is filed by, or a principal's DID. Absent where the path has no shard. */
@Generated
@Serializable
public enum class KnowledgeBaseFileShardedBy(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("resourceId")
    ResourceId("resourceId"),

    @SerialName("conversationId")
    ConversationId("conversationId"),

    @SerialName("principalDid")
    PrincipalDid("principalDid"),
}
