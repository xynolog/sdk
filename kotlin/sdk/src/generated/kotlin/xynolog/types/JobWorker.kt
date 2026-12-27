// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** One of the things an account runs that take jobs: what it takes, and what it does them with. */
@Generated
@Serializable
public data class JobWorker(
    /** By which it claims. Absent: it takes no job now, as when its program has stopped, and what stands here is what it takes when it does. */
    @get:JvmExposeBoxed
    public val id: JobWorkerId? = null,
    /** The jobs it takes: each that matches any one of these. */
    public val accepts: kotlin.collections.List<JobFilter>,
    /** The provider and the model it does them with. Absent for one that uses no model. */
    public val engine: Engine? = null,
    /** What that model takes and writes at most. Absent while its provider has not said. */
    public val limits: InferenceLimits? = null,
) {
    /** How Java makes a `JobWorker`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val accepts: kotlin.collections.List<JobFilter>,
    ) {
        private var id: JobWorkerId? = null
        private var engine: Engine? = null
        private var limits: InferenceLimits? = null

        @JvmExposeBoxed
        public fun id(id: JobWorkerId?): Builder = apply { this.id = id }

        public fun engine(engine: Engine?): Builder = apply { this.engine = engine }
        public fun limits(limits: InferenceLimits?): Builder = apply { this.limits = limits }

        public fun build(): JobWorker = JobWorker(id = id, accepts = accepts, engine = engine, limits = limits)
    }

    public companion object {
        /** A builder of a `JobWorker` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(accepts: kotlin.collections.List<JobFilter>): Builder = Builder(accepts)
    }
}
