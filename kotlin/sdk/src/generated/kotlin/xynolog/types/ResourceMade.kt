// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.ResourceId

/** What a job made that makes a resource. */
@Generated
@Serializable
public data class ResourceMade(
    /** The resource. */
    @get:JvmExposeBoxed
    public val resourceId: ResourceId,
    /** What it is called. */
    public val resourceName: String,
) : JobMade {
    /** How Java makes a `ResourceMade`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val resourceId: ResourceId,
        private val resourceName: String,
    ) {
        public fun build(): ResourceMade = ResourceMade(resourceId = resourceId, resourceName = resourceName)
    }

    public companion object {
        /** A builder of a `ResourceMade` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(resourceId: ResourceId, resourceName: String): Builder = Builder(resourceId, resourceName)
    }
}
