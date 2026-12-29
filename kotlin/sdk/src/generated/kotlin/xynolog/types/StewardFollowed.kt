// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/steward/followed.ml: the events of the record that have the Steward look at a resource. */
@Generated
@Serializable
public data class StewardFollowed(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    public val events: kotlin.collections.List<String>,
) {
    /** How Java makes a `StewardFollowed`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val events: kotlin.collections.List<String>,
    ) {
        public fun build(): StewardFollowed = StewardFollowed(comment = comment, events = events)
    }

    public companion object {
        /** A builder of a `StewardFollowed` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, events: kotlin.collections.List<String>): Builder = Builder(comment, events)
    }
}
