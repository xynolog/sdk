// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/weaver/messages.ml: the words of the Weaver's refusals to start, and of the messages it logs that a reader relies on. */
@Generated
@Serializable
public data class WeaverMessages(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** Each refusal to start whose words are stated, written in definitions/tables/service_environment/boot_refusals.ml's `line`. */
    public val boot: kotlin.collections.List<WorkerMessagesBootItem>,
    /** Each message the Weaver logs that a reader of its output relies on. */
    public val logged: kotlin.collections.List<SmelterMessagesLoggedItem>,
) {
    /** How Java makes a `WeaverMessages`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val boot: kotlin.collections.List<WorkerMessagesBootItem>,
        private val logged: kotlin.collections.List<SmelterMessagesLoggedItem>,
    ) {
        public fun build(): WeaverMessages = WeaverMessages(comment = comment, boot = boot, logged = logged)
    }

    public companion object {
        /** A builder of a `WeaverMessages` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, boot: kotlin.collections.List<WorkerMessagesBootItem>, logged: kotlin.collections.List<SmelterMessagesLoggedItem>): Builder = Builder(comment, boot, logged)
    }
}
