// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** One rule: for each way to give its variables values that makes all of `where` so, `holds` must be so. Where it is not, the Steward asks for `make`. */
@Generated
@Serializable
public data class StewardRulesRulesItem(
    /** The rule's name, which each job it asks for carries as its `rule`. */
    public val name: String,
    /** Which cases it is about: all of these are so. Their order says nothing. */
    public val where: kotlin.collections.List<StewardRulesRulesItemWhereItem>,
    /** What must be so in each case. */
    public val holds: StewardRulesRulesItemHolds,
    /** The job that makes it so, of the values the variables have. */
    public val make: StewardRulesRulesItemMake,
    /** Whom the job is for. */
    public val `for`: StewardRulesRulesItemFor,
    /** When the same thing is asked for again, after a job for it failed for a passing reason. */
    public val retry: StewardRulesRulesItemRetry,
) {
    /** How Java makes a `StewardRulesRulesItem`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val where: kotlin.collections.List<StewardRulesRulesItemWhereItem>,
        private val holds: StewardRulesRulesItemHolds,
        private val make: StewardRulesRulesItemMake,
        private val `for`: StewardRulesRulesItemFor,
        private val retry: StewardRulesRulesItemRetry,
    ) {
        public fun build(): StewardRulesRulesItem = StewardRulesRulesItem(name = name, where = where, holds = holds, make = make, `for` = `for`, retry = retry)
    }

    public companion object {
        /** A builder of a `StewardRulesRulesItem` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, where: kotlin.collections.List<StewardRulesRulesItemWhereItem>, holds: StewardRulesRulesItemHolds, make: StewardRulesRulesItemMake, `for`: StewardRulesRulesItemFor, retry: StewardRulesRulesItemRetry): Builder = Builder(name, where, holds, make, `for`, retry)
    }
}
