// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.ResourceId

/** Asks for one page of the jobs the queue has, oldest first: the open ones, and each that ended, for as long as the queue keeps it. */
@Generated
@Serializable
public data class JobListRequest(
    /** Only the jobs asked for of this resource, their `params.resourceId`. Absent: the whole knowledge base's. */
    @get:JvmExposeBoxed
    public val resourceId: ResourceId? = null,
    /** Where the page begins: with the first job after this place, the `next` of the page before. Absent: with the oldest job. */
    public val after: JobPosition? = null,
    /** The most jobs the page has. */
    public val limit: Long,
) {
    /** How Java makes a `JobListRequest`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val limit: Long,
    ) {
        private var resourceId: ResourceId? = null
        private var after: JobPosition? = null

        @JvmExposeBoxed
        public fun resourceId(resourceId: ResourceId?): Builder = apply { this.resourceId = resourceId }

        public fun after(after: JobPosition?): Builder = apply { this.after = after }

        public fun build(): JobListRequest = JobListRequest(resourceId = resourceId, after = after, limit = limit)
    }

    public companion object {
        /** A builder of a `JobListRequest` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(limit: Long): Builder = Builder(limit)
    }
}
