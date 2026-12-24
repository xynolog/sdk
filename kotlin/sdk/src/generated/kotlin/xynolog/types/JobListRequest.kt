// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.ResourceId

/** Asks for one page of the knowledge base's open jobs, those `pending` or `running`, oldest first. */
@Generated
@Serializable
public data class JobListRequest(
    /** Only the jobs asked for of this resource, their `params.resourceId`. Absent: the whole knowledge base's. */
    @get:JvmExposeBoxed
    public val resourceId: ResourceId? = null,
    /** How many of the open jobs are passed over before the page begins. */
    public val offset: Long,
    /** The most jobs the page has. */
    public val limit: Long,
) {
    /** How Java makes a `JobListRequest`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val offset: Long,
        private val limit: Long,
    ) {
        private var resourceId: ResourceId? = null

        @JvmExposeBoxed
        public fun resourceId(resourceId: ResourceId?): Builder = apply { this.resourceId = resourceId }

        public fun build(): JobListRequest = JobListRequest(resourceId = resourceId, offset = offset, limit = limit)
    }

    public companion object {
        /** A builder of a `JobListRequest` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(offset: Long, limit: Long): Builder = Builder(offset, limit)
    }
}
