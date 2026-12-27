// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/smelter/messages.ml: the words of the messages the Smelter logs that a reader relies on. */
@Generated
@Serializable
public data class SmelterMessages(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** Each message the Smelter logs that a reader of its output relies on. */
    public val logged: kotlin.collections.List<SmelterMessagesLoggedItem>,
) {
    /** How Java makes a `SmelterMessages`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val logged: kotlin.collections.List<SmelterMessagesLoggedItem>,
    ) {
        public fun build(): SmelterMessages = SmelterMessages(comment = comment, logged = logged)
    }

    public companion object {
        /** A builder of a `SmelterMessages` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, logged: kotlin.collections.List<SmelterMessagesLoggedItem>): Builder = Builder(comment, logged)
    }
}
