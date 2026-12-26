// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.ConversationId

/** Request for a page of the knowledge base's conversations, the one with the latest turn first. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class BrowseConversationsRequest(
    /** Which conversations to list. Absent for all of them. One the knowledge base does not hold is left out. */
    public val conversationIds: kotlin.collections.List<ConversationId>? = null,
    /** How many of the conversations are passed over before the page begins. */
    public val offset: Long? = null,
    /** The most conversations a page has. */
    public val limit: Long? = null,
) {
    /** How Java makes a `BrowseConversationsRequest`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor() {
        private var conversationIds: kotlin.collections.List<ConversationId>? = null
        private var offset: Long? = null
        private var limit: Long? = null

        public fun conversationIds(conversationIds: kotlin.collections.List<ConversationId>?): Builder = apply { this.conversationIds = conversationIds }
        public fun offset(offset: Long?): Builder = apply { this.offset = offset }
        public fun limit(limit: Long?): Builder = apply { this.limit = limit }

        public fun build(): BrowseConversationsRequest = BrowseConversationsRequest(conversationIds = conversationIds, offset = offset, limit = limit)
    }

    public companion object {
        /** A builder of a `BrowseConversationsRequest` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(): Builder = Builder()
    }
}
