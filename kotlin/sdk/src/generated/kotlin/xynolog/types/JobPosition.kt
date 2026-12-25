// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.JobId

/** A place in the order jobs are listed in, just after one job: oldest `metadata.created` first, and by id among equals. It stays where it is whatever becomes of that job. */
@Generated
@Serializable
public data class JobPosition(
    /** The job's `metadata.created`. */
    public val created: String,
    /** The job's `metadata.id`. */
    @get:JvmExposeBoxed
    public val id: JobId,
) {
    /** How Java makes a `JobPosition`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val created: String,
        private val id: JobId,
    ) {
        public fun build(): JobPosition = JobPosition(created = created, id = id)
    }

    public companion object {
        /** A builder of a `JobPosition` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(created: String, id: JobId): Builder = Builder(created, id)
    }
}
