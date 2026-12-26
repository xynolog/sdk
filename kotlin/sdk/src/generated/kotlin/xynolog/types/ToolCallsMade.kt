// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The tools a model called at once in a run, and what it said beside them. */
@Generated
@Serializable
public data class ToolCallsMade(
    /** What the model said beside its calls, in its own words. Absent when it said nothing. */
    public val said: String? = null,
    /** Each call, in the order the model made them. */
    public val calls: kotlin.collections.List<ToolCallMade>,
    /** Who recorded the calls: the event's `userId`. */
    public val by: Agent,
    /** What the calls were made with, by their own account. Absent when they said nothing. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    /** When the calls were recorded, before any was run. */
    public val called: String,
) {
    /** How Java makes a `ToolCallsMade`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val calls: kotlin.collections.List<ToolCallMade>,
        private val by: Agent,
        private val called: String,
    ) {
        private var said: String? = null
        private var instrument: kotlin.collections.List<Instrument>? = null

        public fun said(said: String?): Builder = apply { this.said = said }
        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        public fun build(): ToolCallsMade = ToolCallsMade(said = said, calls = calls, by = by, instrument = instrument, called = called)
    }

    public companion object {
        /** A builder of a `ToolCallsMade` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(calls: kotlin.collections.List<ToolCallMade>, by: Agent, called: String): Builder = Builder(calls, by, called)
    }
}
