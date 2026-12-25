// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/smelter/applied.ml: the events of the record a Smelter applies. */
@Generated
@Serializable
public data class SmelterApplied(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** The streams of the record a Smelter follows, by what they are of: every stream of each kind named. */
    public val follows: kotlin.collections.List<SmelterAppliedFollowsItem>,
    /** Each event the Smelter applies. */
    public val events: kotlin.collections.List<String>,
) {
    /** How Java makes a `SmelterApplied`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val follows: kotlin.collections.List<SmelterAppliedFollowsItem>,
        private val events: kotlin.collections.List<String>,
    ) {
        public fun build(): SmelterApplied = SmelterApplied(comment = comment, follows = follows, events = events)
    }

    public companion object {
        /** A builder of a `SmelterApplied` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, follows: kotlin.collections.List<SmelterAppliedFollowsItem>, events: kotlin.collections.List<String>): Builder = Builder(comment, follows, events)
    }
}
