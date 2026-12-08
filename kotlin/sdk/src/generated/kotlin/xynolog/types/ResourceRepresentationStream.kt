// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import xynolog.Generated

/** A resource's bytes as the content transport answers them, read as they arrive, with the media type it answered with. */
@Generated
public data class ResourceRepresentationStream(
    /** The bytes, in order, as they arrive: read once. */
    public val stream: ByteStream,
    /** The media type the content transport answered with. */
    public val contentType: String,
) {
    /** How Java makes a `ResourceRepresentationStream`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val stream: ByteStream,
        private val contentType: String,
    ) {
        public fun build(): ResourceRepresentationStream = ResourceRepresentationStream(stream = stream, contentType = contentType)
    }

    public companion object {
        /** A builder of a `ResourceRepresentationStream` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(stream: ByteStream, contentType: String): Builder = Builder(stream, contentType)
    }
}
