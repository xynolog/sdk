// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** One page of the knowledge base's conversations. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class ListConversationsResponse(
    /** The conversation with the latest turn first, and by id where two were added to at one moment. */
    public val conversations: kotlin.collections.List<ConversationSummary>,
    /** How many conversations the request asks for in all, and not only on this page. */
    public val total: Long,
    /** How many were passed over before this page, as the request stated. */
    public val offset: Long,
    /** The limit the page was made with. */
    public val limit: Long,
) {
    /** How Java makes a `ListConversationsResponse`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val conversations: kotlin.collections.List<ConversationSummary>,
        private val total: Long,
        private val offset: Long,
        private val limit: Long,
    ) {
        public fun build(): ListConversationsResponse = ListConversationsResponse(conversations = conversations, total = total, offset = offset, limit = limit)
    }

    public companion object {
        /** A builder of a `ListConversationsResponse` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(conversations: kotlin.collections.List<ConversationSummary>, total: Long, offset: Long, limit: Long): Builder = Builder(conversations, total, offset, limit)
    }
}
