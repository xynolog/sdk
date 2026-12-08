// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** Success reply after updating a yielded resource, matched to the originating command by correlationId. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class YieldUpdateOk(
    /** The updated resource's identity. */
    public val response: YieldedResource,
) {
    /** How Java makes a `YieldUpdateOk`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val response: YieldedResource,
    ) {
        public fun build(): YieldUpdateOk = YieldUpdateOk(response = response)
    }

    public companion object {
        /** A builder of a `YieldUpdateOk` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(response: YieldedResource): Builder = Builder(response)
    }
}
