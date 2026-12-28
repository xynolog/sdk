// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** One worker this machine can run, and the knowledge bases here it can serve. Whether it runs is its service's, in status.snapshot. */
@Generated
@Serializable
public data class MachineWorker(
    @get:JvmExposeBoxed
    public val name: WorkerName,
    /** Whose file states its models. machine: this machine's WorkerPool document, which gives it the same models everywhere. knowledge-base: each knowledge base's own Inference document. The worker local does a knowledge base's jobs with the document its stack starts on, and any other with the document of its own name, where the stack starts on another. */
    public val definedBy: MachineWorkerDefinedBy,
    /** Each knowledge base it serves or can be switched on for. Empty: there is none. */
    public val knowledgeBases: kotlin.collections.List<WorkerKnowledgeBase>,
) {
    /** How Java makes a `MachineWorker`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: WorkerName,
        private val definedBy: MachineWorkerDefinedBy,
        private val knowledgeBases: kotlin.collections.List<WorkerKnowledgeBase>,
    ) {
        public fun build(): MachineWorker = MachineWorker(name = name, definedBy = definedBy, knowledgeBases = knowledgeBases)
    }

    public companion object {
        /** A builder of a `MachineWorker` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(name: WorkerName, definedBy: MachineWorkerDefinedBy, knowledgeBases: kotlin.collections.List<WorkerKnowledgeBase>): Builder = Builder(name, definedBy, knowledgeBases)
    }
}
