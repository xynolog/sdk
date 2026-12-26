// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.ConversationId

/** A conversation that refers to a resource: the resource is the message of one of its turns, or a text a model was given in it. It is one entry, however many of its turns and runs refer to the resource. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class ConversationReference(
    @EncodeDefault
    public val kind: ConversationReferenceKind = ConversationReferenceKind.Conversation,
    @get:JvmExposeBoxed
    public val conversationId: ConversationId,
    /** What to call the conversation, as Conversation's `title` is. Absent where the Archivist did not say. */
    public val title: String? = null,
) : IncomingReference {
    /** How Java makes a `ConversationReference`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val conversationId: ConversationId,
    ) {
        private var title: String? = null

        public fun title(title: String?): Builder = apply { this.title = title }

        public fun build(): ConversationReference = ConversationReference(conversationId = conversationId, title = title)
    }

    public companion object {
        /** A builder of a `ConversationReference` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(conversationId: ConversationId): Builder = Builder(conversationId)
    }
}
