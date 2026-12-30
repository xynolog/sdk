// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. */
@Generated
@Serializable
public data class KnowledgeBaseFile(
    /** What a file of the kind is, in prose. */
    public val what: String,
    /** Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`. */
    public val path: String,
    /** The key whose shard is in the path: the id of the resource or of the conversation it is filed by, or a principal's DID. Absent where the path has no shard. */
    public val shardedBy: KnowledgeBaseFileShardedBy? = null,
    /** How its bytes are read. `yaml` and `json`: one value. `jsonLines`: one value to a line, compact JSON, each line ended by a single newline. `text`: UTF-8. `bytes`: as the event that records the file says, by its media type. */
    public val encoding: KnowledgeBaseFileEncoding,
    /** The schema its value is, or each line's. Absent where it holds no value: where it is `text` or `bytes`. */
    public val schema: JsonElement? = null,
    /** `archivist`: the Archivist, and nobody else. `person`: a person, by hand or with a tool of theirs. */
    public val writtenBy: KnowledgeBaseFileWrittenBy,
    /** Whether a file that is there may change. `appended`: it grows, and what is in it stays. `writtenOver`: a later one takes its place. `never`: what is recorded of it is so for good, and other bytes in its place are a crash's or a hand's. */
    public val change: KnowledgeBaseFileChange,
    /** Whether a folder without one is no knowledge base's. */
    public val required: Boolean,
) {
    /** How Java makes a `KnowledgeBaseFile`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val what: String,
        private val path: String,
        private val encoding: KnowledgeBaseFileEncoding,
        private val writtenBy: KnowledgeBaseFileWrittenBy,
        private val change: KnowledgeBaseFileChange,
        private val required: Boolean,
    ) {
        private var shardedBy: KnowledgeBaseFileShardedBy? = null
        private var schema: JsonElement? = null

        public fun shardedBy(shardedBy: KnowledgeBaseFileShardedBy?): Builder = apply { this.shardedBy = shardedBy }
        public fun schema(schema: JsonElement?): Builder = apply { this.schema = schema }

        public fun build(): KnowledgeBaseFile = KnowledgeBaseFile(what = what, path = path, shardedBy = shardedBy, encoding = encoding, schema = schema, writtenBy = writtenBy, change = change, required = required)
    }

    public companion object {
        /** A builder of a `KnowledgeBaseFile` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(what: String, path: String, encoding: KnowledgeBaseFileEncoding, writtenBy: KnowledgeBaseFileWrittenBy, change: KnowledgeBaseFileChange, required: Boolean): Builder = Builder(what, path, encoding, writtenBy, change, required)
    }
}
