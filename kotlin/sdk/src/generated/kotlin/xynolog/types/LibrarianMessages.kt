// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/librarian/messages.ml: the words of a Librarian's refusals to start on its document or its environment, of the failures it answers that are the Librarian's own, and of the messages it logs that a reader relies on. */
@Generated
@Serializable
public data class LibrarianMessages(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** Each refusal to start on its document or its environment, written in definitions/tables/service_environment/boot_refusals.ml's `line`. */
    public val boot: kotlin.collections.List<WorkerMessagesBootItem>,
    /** Each failure of a request that is the Librarian's own, on the request's failure channel. */
    public val failures: kotlin.collections.List<ArchivistMessagesUnsentItem>,
    /** Each message the Librarian logs that a reader of its output relies on. */
    public val logged: kotlin.collections.List<SmelterMessagesLoggedItem>,
) {
    /** How Java makes a `LibrarianMessages`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val boot: kotlin.collections.List<WorkerMessagesBootItem>,
        private val failures: kotlin.collections.List<ArchivistMessagesUnsentItem>,
        private val logged: kotlin.collections.List<SmelterMessagesLoggedItem>,
    ) {
        public fun build(): LibrarianMessages = LibrarianMessages(comment = comment, boot = boot, failures = failures, logged = logged)
    }

    public companion object {
        /** A builder of a `LibrarianMessages` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, boot: kotlin.collections.List<WorkerMessagesBootItem>, failures: kotlin.collections.List<ArchivistMessagesUnsentItem>, logged: kotlin.collections.List<SmelterMessagesLoggedItem>): Builder = Builder(comment, boot, failures, logged)
    }
}
