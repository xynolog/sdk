// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The workers other people run that the selected knowledge base lets in. This machine's own are workers.list's. */
@Generated
@Serializable
public data class IdentityWorkersListResult(
    /** Their accounts, sorted by name. */
    public val workers: kotlin.collections.List<IdentityWorker>,
) {
    /** How Java makes a `IdentityWorkersListResult`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val workers: kotlin.collections.List<IdentityWorker>,
    ) {
        public fun build(): IdentityWorkersListResult = IdentityWorkersListResult(workers = workers)
    }

    public companion object {
        /** A builder of a `IdentityWorkersListResult` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(workers: kotlin.collections.List<IdentityWorker>): Builder = Builder(workers)
    }
}
