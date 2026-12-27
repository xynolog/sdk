// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.ResourceId

/** What a `yield` job that yields a resource reports when it has made it. The worker creates the resource first (the create round trip returns its id), then emits job:complete carrying it, so resourceId is always present on the wire. */
@Generated
@Serializable
public data class YieldJobDone(
    /** ID of the generated resource, obtained by the worker from the create round-trip before job:complete is emitted */
    @get:JvmExposeBoxed
    public val resourceId: ResourceId,
    /** Name of the generated resource */
    public val resourceName: String,
    /** True when the work stopped at its length limit: the resource is cut off, not complete. Required, because whoever made it always knows: software that a model wrote it for, by the provider's stopReason ('max_tokens' → true). */
    public val truncated: Boolean,
    /** The citations made: the annotations committed on the generated resource, each linking a claim to what it cites. 0 when the job did not ask for `cite`. */
    public val citations: Long,
    /** The citations written in the document uploaded that were not made, whatever the reason: a source the context did not show, a claim that could not be placed in the document, or a source the claim had named already. 0 when the job did not ask for `cite`. */
    public val citationsDropped: Long,
) : JobResult,
    YieldJobResult {
    /** How Java makes a `YieldJobDone`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val resourceId: ResourceId,
        private val resourceName: String,
        private val truncated: Boolean,
        private val citations: Long,
        private val citationsDropped: Long,
    ) {
        public fun build(): YieldJobDone = YieldJobDone(resourceId = resourceId, resourceName = resourceName, truncated = truncated, citations = citations, citationsDropped = citationsDropped)
    }

    public companion object {
        /** A builder of a `YieldJobDone` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(resourceId: ResourceId, resourceName: String, truncated: Boolean, citations: Long, citationsDropped: Long): Builder = Builder(resourceId, resourceName, truncated, citations, citationsDropped)
    }
}
