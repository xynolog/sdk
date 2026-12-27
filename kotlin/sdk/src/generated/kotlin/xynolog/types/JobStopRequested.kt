// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.UserId

/** That somebody asked for a job to be stopped. Of a job that is held it is a request: its holder ends it. The first that asked is kept. */
@Generated
@Serializable
public data class JobStopRequested(
    /** The DID of whoever asked. */
    @get:JvmExposeBoxed
    public val by: UserId,
    /** When, as an ISO 8601 timestamp. */
    public val at: String,
) {
    /** How Java makes a `JobStopRequested`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val by: UserId,
        private val at: String,
    ) {
        public fun build(): JobStopRequested = JobStopRequested(by = by, at = at)
    }

    public companion object {
        /** A builder of a `JobStopRequested` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(by: UserId, at: String): Builder = Builder(by, at)
    }
}
