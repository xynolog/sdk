// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The address a resource came from, and how that address was learned. A whole page and a passage of it have the same one: nothing here says which the resource is. It is the word of whoever yielded the resource: the knowledge base records it and does not check it. */
@Generated
@Serializable
public data class ResourceOrigin(
    /** Where the content was: any absolute URI, a web page's (`https:`) or a mail message's (`message:`) among them. A reader makes a link of it only when it knows the scheme to be safe to open. */
    public val address: String,
    public val learned: OriginLearned,
) {
    /** How Java makes a `ResourceOrigin`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val address: String,
        private val learned: OriginLearned,
    ) {
        public fun build(): ResourceOrigin = ResourceOrigin(address = address, learned = learned)
    }

    public companion object {
        /** A builder of a `ResourceOrigin` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(address: String, learned: OriginLearned): Builder = Builder(address, learned)
    }
}
