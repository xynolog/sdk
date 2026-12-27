// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** An engine a worker runs that reads files for their text, with the programs its image carries. It has no model, and so no provider, address or key (`contract/WORKER-SERVICE.md` § Giving a resource its text). */
@Generated
@Serializable
public data class WorkerReaderEngineConfig(
    /** The types of file it reads. The worker claims, for each, the jobs that yield the anchored text of a file of that type, and with this engine no other job. */
    public val reads: kotlin.collections.List<DerivedTextMediaType>,
) : WorkerEngineConfig {
    /** How Java makes a `WorkerReaderEngineConfig`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val reads: kotlin.collections.List<DerivedTextMediaType>,
    ) {
        public fun build(): WorkerReaderEngineConfig = WorkerReaderEngineConfig(reads = reads)
    }

    public companion object {
        /** A builder of a `WorkerReaderEngineConfig` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(reads: kotlin.collections.List<DerivedTextMediaType>): Builder = Builder(reads)
    }
}
