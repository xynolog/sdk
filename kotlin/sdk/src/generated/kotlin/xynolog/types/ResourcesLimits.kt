// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The most a container may use. */
@Generated
@Serializable
public data class ResourcesLimits(
    @get:JvmExposeBoxed
    public val memory: MemoryLimit,
) {
    /** How Java makes a `ResourcesLimits`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val memory: MemoryLimit,
    ) {
        public fun build(): ResourcesLimits = ResourcesLimits(memory = memory)
    }

    public companion object {
        /** A builder of a `ResourcesLimits` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(memory: MemoryLimit): Builder = Builder(memory)
    }
}
