// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/worker/messages.ml: the words of a Worker service's refusals to start, of the errors it fails a job with, of the refusals of the factory that makes an engine's client, and of the messages it logs that a reader relies on. */
@Generated
@Serializable
public data class WorkerMessages(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** Each refusal to start, written in definitions/tables/service_environment/boot_refusals.ml's `line`. */
    public val boot: kotlin.collections.List<WorkerMessagesBootItem>,
    /** Each line of the `{reasons}` of `invalid`. */
    public val reasons: kotlin.collections.List<WorkerMessagesReasonsItem>,
    /** How an error names the job, by its type, as `{job}`: `{motivation}` is a mark job's motivation. */
    public val job: WorkerMessagesJob,
    /** Each error a job is failed with that is the worker's own: the `error` of its `job:fail`. */
    public val errors: kotlin.collections.List<WorkerMessagesErrorsItem>,
    /** Each refusal of the factory that makes an engine's client, which a service's refusal to start carries as its `{refused}`. */
    public val factory: kotlin.collections.List<WorkerMessagesFactoryItem>,
    /** Each `{detail}` of `unreadable`. */
    public val details: kotlin.collections.List<WorkerMessagesDetailsItem>,
    /** Each `{said}` of `wait-stated`. */
    public val waits: kotlin.collections.List<WorkerMessagesWaitsItem>,
    /** Each `{said}` that is a refusal's own words: a provider's, in `anthropic-refused`, and a PDF's compile's, in `pdf-cut-off` and `pdf-uncompiled`, where the compiler had none. */
    public val said: kotlin.collections.List<WorkerMessagesSaidItem>,
    /** Each part of `withheld`'s `{why}`, in the order of its rows: a part is there where its `situation` holds, and `{why}` is empty where none does. */
    public val stopDetails: kotlin.collections.List<WorkerMessagesStopDetailsItem>,
    /** Each message a Worker service logs that a reader of its output relies on, among them what its inference drivers and its limits answers log, which a Librarian logs too. */
    public val logged: kotlin.collections.List<SmelterMessagesLoggedItem>,
) {
    /** How Java makes a `WorkerMessages`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val boot: kotlin.collections.List<WorkerMessagesBootItem>,
        private val reasons: kotlin.collections.List<WorkerMessagesReasonsItem>,
        private val job: WorkerMessagesJob,
        private val errors: kotlin.collections.List<WorkerMessagesErrorsItem>,
        private val factory: kotlin.collections.List<WorkerMessagesFactoryItem>,
        private val details: kotlin.collections.List<WorkerMessagesDetailsItem>,
        private val waits: kotlin.collections.List<WorkerMessagesWaitsItem>,
        private val said: kotlin.collections.List<WorkerMessagesSaidItem>,
        private val stopDetails: kotlin.collections.List<WorkerMessagesStopDetailsItem>,
        private val logged: kotlin.collections.List<SmelterMessagesLoggedItem>,
    ) {
        public fun build(): WorkerMessages = WorkerMessages(comment = comment, boot = boot, reasons = reasons, job = job, errors = errors, factory = factory, details = details, waits = waits, said = said, stopDetails = stopDetails, logged = logged)
    }

    public companion object {
        /** A builder of a `WorkerMessages` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, boot: kotlin.collections.List<WorkerMessagesBootItem>, reasons: kotlin.collections.List<WorkerMessagesReasonsItem>, job: WorkerMessagesJob, errors: kotlin.collections.List<WorkerMessagesErrorsItem>, factory: kotlin.collections.List<WorkerMessagesFactoryItem>, details: kotlin.collections.List<WorkerMessagesDetailsItem>, waits: kotlin.collections.List<WorkerMessagesWaitsItem>, said: kotlin.collections.List<WorkerMessagesSaidItem>, stopDetails: kotlin.collections.List<WorkerMessagesStopDetailsItem>, logged: kotlin.collections.List<SmelterMessagesLoggedItem>): Builder = Builder(comment, boot, reasons, job, errors, factory, details, waits, said, stopDetails, logged)
    }
}
