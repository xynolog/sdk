// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.JobId

/** Payload for yield:representation-added domain event */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class RepresentationAddedPayload(
    public val representation: Representation,
    /** The job an anchored text was added for, as its upload cited it. Absent where it cited none, and for any other file. */
    @get:JvmExposeBoxed
    public val jobId: JobId? = null,
) {
    /** How Java makes a `RepresentationAddedPayload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val representation: Representation,
    ) {
        private var jobId: JobId? = null

        @JvmExposeBoxed
        public fun jobId(jobId: JobId?): Builder = apply { this.jobId = jobId }

        public fun build(): RepresentationAddedPayload = RepresentationAddedPayload(representation = representation, jobId = jobId)
    }

    public companion object {
        /** A builder of a `RepresentationAddedPayload` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(representation: Representation): Builder = Builder(representation)
    }
}
