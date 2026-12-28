// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The workers this machine can run: those its WorkerPool document states, and those the knowledge bases registered here define. */
@Generated
@Serializable
public data class WorkersListResult(
    /** Each worker once: local first, then the others by name. */
    public val workers: kotlin.collections.List<MachineWorker>,
) {
    /** How Java makes a `WorkersListResult`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val workers: kotlin.collections.List<MachineWorker>,
    ) {
        public fun build(): WorkersListResult = WorkersListResult(workers = workers)
    }

    public companion object {
        /** A builder of a `WorkersListResult` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(workers: kotlin.collections.List<MachineWorker>): Builder = Builder(workers)
    }
}
