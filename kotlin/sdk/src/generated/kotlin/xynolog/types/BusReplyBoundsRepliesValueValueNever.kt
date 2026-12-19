// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A list or map of a schema the reply shares with another operation's, which this one never states. */
@Generated
@Serializable
public data class BusReplyBoundsRepliesValueValueNever(
    /** Why it never states it. */
    public val never: String,
) : BusReplyBoundsRepliesValueValue {
    /** How Java makes a `BusReplyBoundsRepliesValueValueNever`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val never: String,
    ) {
        public fun build(): BusReplyBoundsRepliesValueValueNever = BusReplyBoundsRepliesValueValueNever(never = never)
    }

    public companion object {
        /** A builder of a `BusReplyBoundsRepliesValueValueNever` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(never: String): Builder = Builder(never)
    }
}
