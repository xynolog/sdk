// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A worker. */
@Generated
@Serializable
public data class WorkerPoolSpecWorkersItem(
    /** What it is called. `local` is each knowledge base's own. */
    @get:JvmExposeBoxed
    public val name: WorkerName,
    /** Each provider an engine names, and how it is reached. */
    public val providers: kotlin.collections.Map<InferenceProvider, Provider>,
    public val jobs: JobEngines,
) {
    /** How Java makes a `WorkerPoolSpecWorkersItem`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: WorkerName,
        private val providers: kotlin.collections.Map<InferenceProvider, Provider>,
        private val jobs: JobEngines,
    ) {
        public fun build(): WorkerPoolSpecWorkersItem = WorkerPoolSpecWorkersItem(name = name, providers = providers, jobs = jobs)
    }

    public companion object {
        /** A builder of a `WorkerPoolSpecWorkersItem` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(name: WorkerName, providers: kotlin.collections.Map<InferenceProvider, Provider>, jobs: JobEngines): Builder = Builder(name, providers, jobs)
    }
}
