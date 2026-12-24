// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** The reply to `job:status-requested`: the job as the queue holds it, but that a `yield` job's params are given without their `context`, as an announcement gives them. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class JobStatusResult(
    public val response: Job,
) {
    /** How Java makes a `JobStatusResult`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val response: Job,
    ) {
        public fun build(): JobStatusResult = JobStatusResult(response = response)
    }

    public companion object {
        /** A builder of a `JobStatusResult` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(response: Job): Builder = Builder(response)
    }
}
