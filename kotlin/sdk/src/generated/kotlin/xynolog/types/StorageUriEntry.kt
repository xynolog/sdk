// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.ResourceId

/** One entry of the storage-uri index: the file `projections/storage-uri/<ab>/<cd>/<h>.json` under the state directory, where `<h>` is the SHA-256 of `uri`, its UTF-8 bytes, in lowercase hex. It answers which resource holds the file at a place in the working tree, as its display or as another of its representations. Written as JSON indented by two spaces, `uri` first. */
@Generated
@Serializable
public data class StorageUriEntry(
    /** The one URI of a path in the working tree: `file://` and the path from the knowledge base's root, with no `/` before it and no empty or `.` part, however the record spells it. */
    public val uri: String,
    @get:JvmExposeBoxed
    public val resourceId: ResourceId,
) {
    /** How Java makes a `StorageUriEntry`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val uri: String,
        private val resourceId: ResourceId,
    ) {
        public fun build(): StorageUriEntry = StorageUriEntry(uri = uri, resourceId = resourceId)
    }

    public companion object {
        /** A builder of a `StorageUriEntry` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(uri: String, resourceId: ResourceId): Builder = Builder(uri, resourceId)
    }
}
