// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class BrowseProfilesResultResponse(
    /** Each a person or a program, in the order of their DIDs' bytes. */
    public val profiles: kotlin.collections.List<Agent>,
) {
    /** How Java makes a `BrowseProfilesResultResponse`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val profiles: kotlin.collections.List<Agent>,
    ) {
        public fun build(): BrowseProfilesResultResponse = BrowseProfilesResultResponse(profiles = profiles)
    }

    public companion object {
        /** A builder of a `BrowseProfilesResultResponse` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(profiles: kotlin.collections.List<Agent>): Builder = Builder(profiles)
    }
}
