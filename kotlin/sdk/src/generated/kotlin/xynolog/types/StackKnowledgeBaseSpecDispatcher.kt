// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The Dispatcher: it hands queued jobs to workers. */
@Generated
@Serializable
public data class StackKnowledgeBaseSpecDispatcher(
    @get:JvmExposeBoxed
    public val image: Image,
    public val resources: Resources,
) {
    /** How Java makes a `StackKnowledgeBaseSpecDispatcher`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val image: Image,
        private val resources: Resources,
    ) {
        public fun build(): StackKnowledgeBaseSpecDispatcher = StackKnowledgeBaseSpecDispatcher(image = image, resources = resources)
    }

    public companion object {
        /** A builder of a `StackKnowledgeBaseSpecDispatcher` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(image: Image, resources: Resources): Builder = Builder(image, resources)
    }
}
