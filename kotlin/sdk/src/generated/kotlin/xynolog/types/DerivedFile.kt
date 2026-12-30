// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** One kind of file the Archivist makes of the record and can make again, as definitions/tables/archivist/derived.ml lists them. Each is JSON indented by two spaces. */
@Generated
@Serializable
public data class DerivedFile(
    /** What a file of the kind is, in prose. */
    public val what: String,
    /** Its whole path from the state directory, `/`-separated. What fills each part in braces is in the table's `holes`. */
    public val path: String,
    /** The key whose shard is in the path: a resource's id, or a storage-uri entry's `uri`. Absent where the path has no shard. */
    public val shardedBy: DerivedFileShardedBy? = null,
    /** The schema its value is. */
    public val schema: JsonElement,
) {
    /** How Java makes a `DerivedFile`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val what: String,
        private val path: String,
        private val schema: JsonElement,
    ) {
        private var shardedBy: DerivedFileShardedBy? = null

        public fun shardedBy(shardedBy: DerivedFileShardedBy?): Builder = apply { this.shardedBy = shardedBy }

        public fun build(): DerivedFile = DerivedFile(what = what, path = path, shardedBy = shardedBy, schema = schema)
    }

    public companion object {
        /** A builder of a `DerivedFile` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(what: String, path: String, schema: JsonElement): Builder = Builder(what, path, schema)
    }
}
