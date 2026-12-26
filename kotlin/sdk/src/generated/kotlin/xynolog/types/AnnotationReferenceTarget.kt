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
public data class AnnotationReferenceTarget(
    /** ID of resource containing the reference */
    @get:JvmExposeBoxed
    public val source: ResourceId,
    public val selector: AnnotationReferenceTargetSelector,
) {
    /** How Java makes a `AnnotationReferenceTarget`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val source: ResourceId,
        private val selector: AnnotationReferenceTargetSelector,
    ) {
        public fun build(): AnnotationReferenceTarget = AnnotationReferenceTarget(source = source, selector = selector)
    }

    public companion object {
        /** A builder of a `AnnotationReferenceTarget` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(source: ResourceId, selector: AnnotationReferenceTargetSelector): Builder = Builder(source, selector)
    }
}
