// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The engine for `yield` jobs of each thing a model yields. */
@Generated
@Serializable
public data class ArchivistEnginesJobsYield(
    public val resource: Engine? = null,
) {
    /** How Java makes a `ArchivistEnginesJobsYield`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor() {
        private var resource: Engine? = null

        public fun resource(resource: Engine?): Builder = apply { this.resource = resource }

        public fun build(): ArchivistEnginesJobsYield = ArchivistEnginesJobsYield(resource = resource)
    }

    public companion object {
        /** A builder of a `ArchivistEnginesJobsYield` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(): Builder = Builder()
    }
}
