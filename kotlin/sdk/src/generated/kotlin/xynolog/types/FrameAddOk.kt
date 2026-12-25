// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** Success reply to a command that adds to the KB's vocabulary, matched to the originating command by correlationId. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class FrameAddOk(
    public val response: FrameAddOkResponse,
) {
    /** How Java makes a `FrameAddOk`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val response: FrameAddOkResponse,
    ) {
        public fun build(): FrameAddOk = FrameAddOk(response = response)
    }

    public companion object {
        /** A builder of a `FrameAddOk` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(response: FrameAddOkResponse): Builder = Builder(response)
    }
}
