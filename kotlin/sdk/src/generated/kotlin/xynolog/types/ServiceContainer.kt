// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The container a service runs in, as the launcher recorded it when it started it: not as the stack's documents describe it now, which may have changed since. These four members are all that is said of it. The launcher passes secrets in a container's environment, so no answer holds its environment, its mounts or its arguments. */
@Generated
@Serializable
public data class ServiceContainer(
    /** The container's name, as its runtime lists it. */
    public val name: String,
    /** The image it was started from, with its digest when the launcher was given one or verified one. */
    @get:JvmExposeBoxed
    public val image: Image,
    /** The most memory it may use. */
    @get:JvmExposeBoxed
    public val memory: MemoryLimit,
    /** When the launcher recorded its start. */
    public val startedAt: String,
) {
    /** How Java makes a `ServiceContainer`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val image: Image,
        private val memory: MemoryLimit,
        private val startedAt: String,
    ) {
        public fun build(): ServiceContainer = ServiceContainer(name = name, image = image, memory = memory, startedAt = startedAt)
    }

    public companion object {
        /** A builder of a `ServiceContainer` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(name: String, image: Image, memory: MemoryLimit, startedAt: String): Builder = Builder(name, image, memory, startedAt)
    }
}
