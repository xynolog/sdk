// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** The multipart upload of a text a model is given beside a conversation: its instructions, or the definitions of its tools. A client sends it to the gateway's `POST /given-texts`, which forwards it untouched to the Archivist's route of the same path. The same text is one resource, whoever sends it and for whichever conversation, so an upload says nothing else of it. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class GivenTextUpload(
    public val madeAs: GivenTextKind,
    /** The text, in UTF-8. Tool definitions are JSON, spelled in any way: the knowledge base keeps them as canonical JSON, so that the same tools are the same text. */
    public val file: Binary,
) {
    /** How Java makes a `GivenTextUpload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val madeAs: GivenTextKind,
        private val file: Binary,
    ) {
        public fun build(): GivenTextUpload = GivenTextUpload(madeAs = madeAs, file = file)
    }

    public companion object {
        /** A builder of a `GivenTextUpload` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(madeAs: GivenTextKind, file: Binary): Builder = Builder(madeAs, file)
    }
}
