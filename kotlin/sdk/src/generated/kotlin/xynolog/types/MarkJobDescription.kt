// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.ResourceId

/** A `mark` job: annotate one resource for one motivation. */
@Generated
@Serializable
public data class MarkJobDescription(
    @EncodeDefault
    public val jobType: MarkJobDescriptionJobType = MarkJobDescriptionJobType.Mark,
    /** The resource to annotate. */
    @get:JvmExposeBoxed
    public val resourceId: ResourceId,
    public val params: MarkJobParams,
) : JobDescription {
    /** How Java makes a `MarkJobDescription`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val resourceId: ResourceId,
        private val params: MarkJobParams,
    ) {
        public fun build(): MarkJobDescription = MarkJobDescription(resourceId = resourceId, params = params)
    }

    public companion object {
        /** A builder of a `MarkJobDescription` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(resourceId: ResourceId, params: MarkJobParams): Builder = Builder(resourceId, params)
    }
}
