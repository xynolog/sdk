// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** How a job stands by the log of its resource, with the command's event appended if it was. Whoever asked works out from this whether it was, and what they did not know. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class JobAppendOkResponse(
    /** How many of the job's events the log has now, the making of the job's resource counted as one. */
    public val count: Long,
    /** The events of the job's last attempt, in the order of the log: its `job:assigned`, and what came after it. Of a job that nobody has taken, the one that says it was cancelled, if it was. */
    public val events: kotlin.collections.List<StoredEventResponse>,
    /** What was made for the job so far. Absent when nothing was made of a job that makes a resource or a text. */
    public val made: JobMade? = null,
) {
    /** How Java makes a `JobAppendOkResponse`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val count: Long,
        private val events: kotlin.collections.List<StoredEventResponse>,
    ) {
        private var made: JobMade? = null

        public fun made(made: JobMade?): Builder = apply { this.made = made }

        public fun build(): JobAppendOkResponse = JobAppendOkResponse(count = count, events = events, made = made)
    }

    public companion object {
        /** A builder of a `JobAppendOkResponse` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(count: Long, events: kotlin.collections.List<StoredEventResponse>): Builder = Builder(count, events)
    }
}
