// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The engine each job is done with when software does it, keyed as a job description is: by `jobType`, for `mark` by motivation, and for `yield` by what is yielded. */
@Generated
@Serializable
public data class JobEngines(
    /** The engine for `mark` jobs of each motivation. */
    public val mark: JobEnginesMark? = null,
    /** The engine for `yield` jobs of each thing a model yields. */
    public val yield: JobEnginesYield? = null,
) {
    /** How Java makes a `JobEngines`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor() {
        private var mark: JobEnginesMark? = null
        private var yield: JobEnginesYield? = null

        public fun mark(mark: JobEnginesMark?): Builder = apply { this.mark = mark }
        public fun yield(yield: JobEnginesYield?): Builder = apply { this.yield = yield }

        public fun build(): JobEngines = JobEngines(mark = mark, yield = yield)
    }

    public companion object {
        /** A builder of a `JobEngines` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(): Builder = Builder()
    }
}
