// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A person's stream, or an agent's. */
@Generated
@Serializable
public data class ArchivistLayoutStreamsPrincipal(
    /** The stream's name, as a resource's is. */
    public val name: String,
    /** Its directory, from the root of the working tree. */
    public val directory: String,
) {
    /** How Java makes a `ArchivistLayoutStreamsPrincipal`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val directory: String,
    ) {
        public fun build(): ArchivistLayoutStreamsPrincipal = ArchivistLayoutStreamsPrincipal(name = name, directory = directory)
    }

    public companion object {
        /** A builder of a `ArchivistLayoutStreamsPrincipal` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, directory: String): Builder = Builder(name, directory)
    }
}
