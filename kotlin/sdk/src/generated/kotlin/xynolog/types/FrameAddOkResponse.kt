// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** What the command did to the KB's vocabulary. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class FrameAddOkResponse(
    /** Whether the vocabulary changed. False when it had the entity type, or an equal tag schema under the same id: nothing was recorded, and no event follows. */
    public val changed: Boolean,
) {
    /** How Java makes a `FrameAddOkResponse`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val changed: Boolean,
    ) {
        public fun build(): FrameAddOkResponse = FrameAddOkResponse(changed = changed)
    }

    public companion object {
        /** A builder of a `FrameAddOkResponse` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(changed: Boolean): Builder = Builder(changed)
    }
}
