// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.ConversationId

/** Payload for mark:conversation-named domain event: a conversation was given a name, in place of any it had. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class ConversationNamedPayload(
    @get:JvmExposeBoxed
    public val conversationId: ConversationId,
    /** What the conversation is called. */
    public val name: String,
) {
    /** How Java makes a `ConversationNamedPayload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val conversationId: ConversationId,
        private val name: String,
    ) {
        public fun build(): ConversationNamedPayload = ConversationNamedPayload(conversationId = conversationId, name = name)
    }

    public companion object {
        /** A builder of a `ConversationNamedPayload` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(conversationId: ConversationId, name: String): Builder = Builder(conversationId, name)
    }
}
