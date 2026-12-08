// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/weaver/folded.ml: the events of the record a Weaver's fold applies. */
@Generated
@Serializable
public data class WeaverFolded(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** Each event the Weaver's fold applies. */
    public val events: kotlin.collections.List<String>,
) {
    /** How Java makes a `WeaverFolded`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val events: kotlin.collections.List<String>,
    ) {
        public fun build(): WeaverFolded = WeaverFolded(comment = comment, events = events)
    }

    public companion object {
        /** A builder of a `WeaverFolded` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, events: kotlin.collections.List<String>): Builder = Builder(comment, events)
    }
}
