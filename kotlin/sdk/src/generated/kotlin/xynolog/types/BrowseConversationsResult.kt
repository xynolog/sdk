// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** Result of browsing conversations */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class BrowseConversationsResult(
    public val response: ListConversationsResponse,
) {
    /** How Java makes a `BrowseConversationsResult`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val response: ListConversationsResponse,
    ) {
        public fun build(): BrowseConversationsResult = BrowseConversationsResult(response = response)
    }

    public companion object {
        /** A builder of a `BrowseConversationsResult` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(response: ListConversationsResponse): Builder = Builder(response)
    }
}
