// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** Result of browse:kb-requested */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class BrowseKbResult(
    public val response: KbDescription,
) {
    /** How Java makes a `BrowseKbResult`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val response: KbDescription,
    ) {
        public fun build(): BrowseKbResult = BrowseKbResult(response = response)
    }

    public companion object {
        /** A builder of a `BrowseKbResult` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(response: KbDescription): Builder = Builder(response)
    }
}
