// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** The reply to `job:list-requested`. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class JobListResult(
    public val response: JobListResponse,
) {
    /** How Java makes a `JobListResult`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val response: JobListResponse,
    ) {
        public fun build(): JobListResult = JobListResult(response = response)
    }

    public companion object {
        /** A builder of a `JobListResult` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(response: JobListResponse): Builder = Builder(response)
    }
}
