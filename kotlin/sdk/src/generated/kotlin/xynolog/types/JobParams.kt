// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.KeepGeneratedSerializer
import kotlinx.serialization.Serializable
import kotlinx.serialization.Transient
import kotlinx.serialization.json.JsonObject
import xynolog.Generated
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.ResourceId

/** A job's parameters, as everybody is told them: those of its JobDescription, but for the `context` a job makes a resource from, which its holder alone is given; and what the dispatcher adds. It adds `resourceId`, the resource the job is about: the one the description names, or, for a job that yields a resource, the one its context focuses on. For a `yield` job whose context focuses on an annotation it adds `annotationId`, that annotation's id. For a tagging job it adds `schema`, the tag schema its `schemaId` names, so that whoever holds the job needs no registry. Nothing else the asker sent is changed or removed. */
@Generated
@Serializable(with = JobParams.Serializer::class)
@KeepGeneratedSerializer
public data class JobParams(
    @get:JvmExposeBoxed
    public val resourceId: ResourceId,
    /** The annotation a `yield` job's context focuses on: the reference the resource is generated for. Absent when the context focuses on a resource, and from every job that has no context. */
    @get:JvmExposeBoxed
    public val annotationId: AnnotationId? = null,
    /** The tag schema a tagging job's `schemaId` names, as the knowledge base registered it when the job was created. On a tagging job, and on no other. */
    public val schema: TagSchema? = null,
    /** Every property the schema does not name, as it came. */
    @Transient
    public val rest: JsonObject = JsonObject(emptyMap()),
) {
    /** How Java makes a `JobParams`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val resourceId: ResourceId,
    ) {
        private var annotationId: AnnotationId? = null
        private var schema: TagSchema? = null
        private var rest: JsonObject = JsonObject(emptyMap())

        @JvmExposeBoxed
        public fun annotationId(annotationId: AnnotationId?): Builder = apply { this.annotationId = annotationId }

        public fun schema(schema: TagSchema?): Builder = apply { this.schema = schema }
        public fun rest(rest: JsonObject): Builder = apply { this.rest = rest }

        public fun build(): JobParams = JobParams(resourceId = resourceId, annotationId = annotationId, schema = schema, rest = rest)
    }

    public companion object {
        /** A builder of a `JobParams` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(resourceId: ResourceId): Builder = Builder(resourceId)
    }

    internal object Serializer : OpenObjectSerializer<JobParams>(
        JobParams.generatedSerializer(),
        JobParams::rest,
        { named, rest -> named.copy(rest = rest) },
    )
}
