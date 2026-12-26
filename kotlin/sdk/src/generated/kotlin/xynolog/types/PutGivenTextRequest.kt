// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import xynolog.Generated

/** What uploading a text a model is given is handed: its bytes, and which text it is. GivenTextUpload is the multipart body the content transport sends of it. */
@Generated
public data class PutGivenTextRequest(
    public val madeAs: GivenTextKind,
    /** The text's bytes, opened for each sending of the upload. */
    public val file: ByteSource,
) {
    /** How Java makes a `PutGivenTextRequest`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val madeAs: GivenTextKind,
        private val file: ByteSource,
    ) {
        public fun build(): PutGivenTextRequest = PutGivenTextRequest(madeAs = madeAs, file = file)
    }

    public companion object {
        /** A builder of a `PutGivenTextRequest` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(madeAs: GivenTextKind, file: ByteSource): Builder = Builder(madeAs, file)
    }
}
