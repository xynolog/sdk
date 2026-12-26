// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What became of a tool call, and what the model was told, as the conversation's log recorded it. */
@Generated
@Serializable
public data class ToolCallResult(
    public val outcome: ToolCallOutcome,
    /** What the model was told of it, word for word: the tool's result, its failure, or that the person declined. */
    public val told: String,
    /** Who recorded it: the event's `userId`. */
    public val by: Agent,
    /** What they recorded it with, by their own account: the application, or the program that ran the tool. Absent when they said nothing. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    /** When it was recorded. */
    public val returned: String,
) {
    /** How Java makes a `ToolCallResult`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val outcome: ToolCallOutcome,
        private val told: String,
        private val by: Agent,
        private val returned: String,
    ) {
        private var instrument: kotlin.collections.List<Instrument>? = null

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        public fun build(): ToolCallResult = ToolCallResult(outcome = outcome, told = told, by = by, instrument = instrument, returned = returned)
    }

    public companion object {
        /** A builder of a `ToolCallResult` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(outcome: ToolCallOutcome, told: String, by: Agent, returned: String): Builder = Builder(outcome, told, by, returned)
    }
}
