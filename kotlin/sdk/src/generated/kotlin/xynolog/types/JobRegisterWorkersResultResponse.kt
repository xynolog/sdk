// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class JobRegisterWorkersResultResponse(
    public val held: kotlin.collections.List<JobHeld>,
) {
    /** How Java makes a `JobRegisterWorkersResultResponse`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val held: kotlin.collections.List<JobHeld>,
    ) {
        public fun build(): JobRegisterWorkersResultResponse = JobRegisterWorkersResultResponse(held = held)
    }

    public companion object {
        /** A builder of a `JobRegisterWorkersResultResponse` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(held: kotlin.collections.List<JobHeld>): Builder = Builder(held)
    }
}
