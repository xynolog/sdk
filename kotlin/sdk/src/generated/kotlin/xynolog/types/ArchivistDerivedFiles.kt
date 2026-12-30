// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** Each kind of derived file, by its name. */
@Generated
@Serializable
public data class ArchivistDerivedFiles(
    public val view: DerivedFile,
    public val entityTypes: DerivedFile,
    public val tagSchemas: DerivedFile,
    public val profiles: DerivedFile,
    public val storageUri: DerivedFile,
) {
    /** How Java makes a `ArchivistDerivedFiles`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val view: DerivedFile,
        private val entityTypes: DerivedFile,
        private val tagSchemas: DerivedFile,
        private val profiles: DerivedFile,
        private val storageUri: DerivedFile,
    ) {
        public fun build(): ArchivistDerivedFiles = ArchivistDerivedFiles(view = view, entityTypes = entityTypes, tagSchemas = tagSchemas, profiles = profiles, storageUri = storageUri)
    }

    public companion object {
        /** A builder of a `ArchivistDerivedFiles` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(view: DerivedFile, entityTypes: DerivedFile, tagSchemas: DerivedFile, profiles: DerivedFile, storageUri: DerivedFile): Builder = Builder(view, entityTypes, tagSchemas, profiles, storageUri)
    }
}
