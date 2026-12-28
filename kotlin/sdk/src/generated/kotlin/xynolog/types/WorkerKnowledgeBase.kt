// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.KbDid

/** What one worker of this machine is to one knowledge base: whether it is switched on there, and the models it does the jobs with. */
@Generated
@Serializable
public data class WorkerKnowledgeBase(
    @get:JvmExposeBoxed
    public val did: KbDid,
    /** Its clone on this machine. Absent for a knowledge base somebody else runs, which xynolog worker kb add put on the worker's list. */
    public val root: String? = null,
    /** Whether the worker is switched on there. Where it is not, its account there is locked, so it signs in to nothing and reads nothing; at an issuer somebody else runs, that is theirs to do. For a knowledge base that has never started, it is what its first start will do: local, and each worker this machine provides whose every provider the knowledge base's own document names, are on. */
    public val on: Boolean,
    /** The model it does each job with there, of the jobs a model does. It claims none of those that is absent here. */
    public val jobs: JobEngines,
) {
    /** How Java makes a `WorkerKnowledgeBase`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val did: KbDid,
        private val on: Boolean,
        private val jobs: JobEngines,
    ) {
        private var root: String? = null

        public fun root(root: String?): Builder = apply { this.root = root }

        public fun build(): WorkerKnowledgeBase = WorkerKnowledgeBase(did = did, root = root, on = on, jobs = jobs)
    }

    public companion object {
        /** A builder of a `WorkerKnowledgeBase` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(did: KbDid, on: Boolean, jobs: JobEngines): Builder = Builder(did, on, jobs)
    }
}
