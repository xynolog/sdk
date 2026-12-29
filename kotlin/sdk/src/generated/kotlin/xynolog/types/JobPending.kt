// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated

/** A job that waits for somebody to take it. */
@Generated
@Serializable
public data class JobPending(
    @EncodeDefault
    public val status: JobPendingStatus = JobPendingStatus.Pending,
    public val metadata: JobMetadata,
    public val params: JobParams,
    /** Absent while nobody has taken the job before. */
    public val lastAttempt: JobLastAttempt? = null,
) : Job {
    /** How Java makes a `JobPending`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val metadata: JobMetadata,
        private val params: JobParams,
    ) {
        private var lastAttempt: JobLastAttempt? = null

        public fun lastAttempt(lastAttempt: JobLastAttempt?): Builder = apply { this.lastAttempt = lastAttempt }

        public fun build(): JobPending = JobPending(metadata = metadata, params = params, lastAttempt = lastAttempt)
    }

    public companion object {
        /** A builder of a `JobPending` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(metadata: JobMetadata, params: JobParams): Builder = Builder(metadata, params)
    }
}
