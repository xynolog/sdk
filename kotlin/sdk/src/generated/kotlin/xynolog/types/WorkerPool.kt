// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated

/** The workers that do knowledge bases' jobs on one machine: how each runs, and those the machine itself provides. They are shared, not any knowledge base's, so their document is kept in the launcher's state home, in `stack/workers.yaml`, not in a knowledge base's repository. A knowledge base's Inference documents define the others: `local`, which does its jobs with the one its stack starts on, and one for each other document that gives a job an engine and whose name a worker can have, called by that name. Each worker is a process and an account of its own, and serves the knowledge bases it is switched on for. A worker needs only the Gateway, and an account of its own at each knowledge base's issuer. */
@Generated
@Serializable
public data class WorkerPool(
    public val apiVersion: StackApiVersion,
    @EncodeDefault
    public val kind: WorkerPoolKind = WorkerPoolKind.WorkerPool,
    public val metadata: Metadata,
    /** How each worker runs, and the workers this machine provides. */
    public val spec: WorkerPoolSpec,
) {
    /** How Java makes a `WorkerPool`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val apiVersion: StackApiVersion,
        private val metadata: Metadata,
        private val spec: WorkerPoolSpec,
    ) {
        public fun build(): WorkerPool = WorkerPool(apiVersion = apiVersion, metadata = metadata, spec = spec)
    }

    public companion object {
        /** A builder of a `WorkerPool` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(apiVersion: StackApiVersion, metadata: Metadata, spec: WorkerPoolSpec): Builder = Builder(apiVersion, metadata, spec)
    }
}
