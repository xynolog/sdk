// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.JobId

/** What writing an annotation is handed: the annotation, and the job it is for, where it is for one. MarkCreateRequest is the message that is sent of it, with the job beside the annotation and not in it. */
@Generated
@Serializable
public data class MarkAnnotationRequest(
    public val motivation: Motivation,
    public val target: AnnotationTarget,
    /** Optional body. Omit for annotations whose motivation alone is meaningful (highlighting) or whose user-supplied content is empty. Shape matches Annotation.body. */
    public val body: AnnotationBodies? = null,
    /** The job this annotation is written for. Absent when it is written on its writer's own account. */
    @get:JvmExposeBoxed
    public val jobId: JobId? = null,
    /** The attempt of that job in which this is written, which its sender holds. With `jobId`, and never without. */
    @get:JvmExposeBoxed
    public val attempt: JobAttempt? = null,
) {
    /** How Java makes a `MarkAnnotationRequest`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val motivation: Motivation,
        private val target: AnnotationTarget,
    ) {
        private var body: AnnotationBodies? = null
        private var jobId: JobId? = null
        private var attempt: JobAttempt? = null

        public fun body(body: AnnotationBodies?): Builder = apply { this.body = body }

        @JvmExposeBoxed
        public fun jobId(jobId: JobId?): Builder = apply { this.jobId = jobId }

        @JvmExposeBoxed
        public fun attempt(attempt: JobAttempt?): Builder = apply { this.attempt = attempt }

        public fun build(): MarkAnnotationRequest = MarkAnnotationRequest(motivation = motivation, target = target, body = body, jobId = jobId, attempt = attempt)
    }

    public companion object {
        /** A builder of a `MarkAnnotationRequest` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(motivation: Motivation, target: AnnotationTarget): Builder = Builder(motivation, target)
    }
}
