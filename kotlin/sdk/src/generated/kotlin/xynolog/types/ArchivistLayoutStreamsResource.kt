// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A resource's stream. */
@Generated
@Serializable
public data class ArchivistLayoutStreamsResource(
    /** The stream's name: what follows the knowledge base's DID and a `/` in a link to what it is of. */
    public val name: String,
    /** Its directory, from the root of the working tree. */
    public val directory: String,
) {
    /** How Java makes a `ArchivistLayoutStreamsResource`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val directory: String,
    ) {
        public fun build(): ArchivistLayoutStreamsResource = ArchivistLayoutStreamsResource(name = name, directory = directory)
    }

    public companion object {
        /** A builder of a `ArchivistLayoutStreamsResource` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, directory: String): Builder = Builder(name, directory)
    }
}
