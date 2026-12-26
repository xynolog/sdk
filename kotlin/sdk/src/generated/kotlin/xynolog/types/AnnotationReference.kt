// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.AnnotationId

/** An annotation elsewhere that refers to a resource. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class AnnotationReference(
    @EncodeDefault
    public val kind: AnnotationReferenceKind = AnnotationReferenceKind.Annotation,
    /** Reference annotation ID */
    @get:JvmExposeBoxed
    public val id: AnnotationId,
    /** Name of the resource containing the reference. Absent where no description of that resource is held, and where its name is empty. */
    public val resourceName: String? = null,
    public val target: AnnotationReferenceTarget,
) : IncomingReference {
    /** How Java makes a `AnnotationReference`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val id: AnnotationId,
        private val target: AnnotationReferenceTarget,
    ) {
        private var resourceName: String? = null

        public fun resourceName(resourceName: String?): Builder = apply { this.resourceName = resourceName }

        public fun build(): AnnotationReference = AnnotationReference(id = id, resourceName = resourceName, target = target)
    }

    public companion object {
        /** A builder of a `AnnotationReference` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(id: AnnotationId, target: AnnotationReferenceTarget): Builder = Builder(id, target)
    }
}
