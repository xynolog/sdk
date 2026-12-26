// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.ResourceId

/** A resource, and the content it had when it was pointed to: the checksum of its display, as the Archivist read it from its record. */
@Generated
@Serializable
public data class ResourceAtChecksum(
    @get:JvmExposeBoxed
    public val resourceId: ResourceId,
    /** SHA-256 of the content */
    public val contentChecksum: String,
) {
    /** How Java makes a `ResourceAtChecksum`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val resourceId: ResourceId,
        private val contentChecksum: String,
    ) {
        public fun build(): ResourceAtChecksum = ResourceAtChecksum(resourceId = resourceId, contentChecksum = contentChecksum)
    }

    public companion object {
        /** A builder of a `ResourceAtChecksum` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(resourceId: ResourceId, contentChecksum: String): Builder = Builder(resourceId, contentChecksum)
    }
}
