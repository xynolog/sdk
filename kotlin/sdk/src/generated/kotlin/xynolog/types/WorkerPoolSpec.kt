// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** How each worker runs, and the workers this machine provides. */
@Generated
@Serializable
public data class WorkerPoolSpec(
    public val logLevel: LogLevel,
    /** What each worker of this machine runs, whoever defines it. */
    public val worker: WorkerPoolSpecWorker,
    /** The workers this machine provides, each with models of its own, the same at every knowledge base. Absent: there are only those the knowledge bases define. The launcher refuses a name stated twice here or defined by a knowledge base on this machine, an engine whose provider the worker states none of, and a worker with no engine. */
    public val workers: kotlin.collections.List<WorkerPoolSpecWorkersItem>? = null,
) {
    /** How Java makes a `WorkerPoolSpec`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val logLevel: LogLevel,
        private val worker: WorkerPoolSpecWorker,
    ) {
        private var workers: kotlin.collections.List<WorkerPoolSpecWorkersItem>? = null

        public fun workers(workers: kotlin.collections.List<WorkerPoolSpecWorkersItem>?): Builder = apply { this.workers = workers }

        public fun build(): WorkerPoolSpec = WorkerPoolSpec(logLevel = logLevel, worker = worker, workers = workers)
    }

    public companion object {
        /** A builder of a `WorkerPoolSpec` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(logLevel: LogLevel, worker: WorkerPoolSpecWorker): Builder = Builder(logLevel, worker)
    }
}
