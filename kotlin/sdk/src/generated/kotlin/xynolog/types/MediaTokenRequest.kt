// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.ResourceId

@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class MediaTokenRequest(
    /** The resource whose file the token opens. */
    @get:JvmExposeBoxed
    public val resourceId: ResourceId,
    /** The one file of it that the token opens: the `checksum` of its Representation. Whether the resource has it is not looked up. */
    public val checksum: String,
) {
    /** How Java makes a `MediaTokenRequest`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val resourceId: ResourceId,
        private val checksum: String,
    ) {
        public fun build(): MediaTokenRequest = MediaTokenRequest(resourceId = resourceId, checksum = checksum)
    }

    public companion object {
        /** A builder of a `MediaTokenRequest` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(resourceId: ResourceId, checksum: String): Builder = Builder(resourceId, checksum)
    }
}
