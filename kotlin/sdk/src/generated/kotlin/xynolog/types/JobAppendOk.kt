// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** The Archivist's answer to `job:append`, matched to it by correlationId. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class JobAppendOk(
    public val response: JobAppendOkResponse,
) {
    /** How Java makes a `JobAppendOk`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val response: JobAppendOkResponse,
    ) {
        public fun build(): JobAppendOk = JobAppendOk(response = response)
    }

    public companion object {
        /** A builder of a `JobAppendOk` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(response: JobAppendOkResponse): Builder = Builder(response)
    }
}
