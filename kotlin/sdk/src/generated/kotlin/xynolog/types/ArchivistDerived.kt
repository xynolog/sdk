// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/archivist/derived.ml: each kind of file the Archivist makes of the record, in its state directory, and can make again. */
@Generated
@Serializable
public data class ArchivistDerived(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** Each kind of derived file, by its name. */
    public val files: ArchivistDerivedFiles,
    /** What fills each part of a path that is in braces. */
    public val holes: kotlin.collections.List<PathHole>,
) {
    /** How Java makes a `ArchivistDerived`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val files: ArchivistDerivedFiles,
        private val holes: kotlin.collections.List<PathHole>,
    ) {
        public fun build(): ArchivistDerived = ArchivistDerived(comment = comment, files = files, holes = holes)
    }

    public companion object {
        /** A builder of a `ArchivistDerived` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, files: ArchivistDerivedFiles, holes: kotlin.collections.List<PathHole>): Builder = Builder(comment, files, holes)
    }
}
