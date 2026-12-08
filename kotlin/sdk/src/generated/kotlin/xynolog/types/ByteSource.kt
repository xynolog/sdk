// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import xynolog.Generated

/** Bytes an upload sends: the same bytes each time it sends them, from the first, in order. Their length is stated when it is known and stated by nothing when it is not. Every SDK takes them in either of two kinds, told apart by who holds them. Produced bytes the caller gives as a way to open them: the SDK opens them afresh for each sending and reads them once, and whoever opened them releases what they opened, so a file larger than memory can be sent, which bytes kept whole in memory could not be, and an upload sent again has its bytes again, which a ByteStream, read once, would not. Held bytes are a handle the host holds, such as a file, and their length is the size it has when the upload begins: one upload has one length, which every sending of it states, so a sending that finds the handle another size fails the upload as bytes that give other than their length do. Where the host's own network stack sends such a handle with the rest of the body, as a browser's does, no code of the SDK reads it; elsewhere the SDK reads it through the host's own means of reading it, as it reads produced bytes. */
@Generated
public sealed interface ByteSource {
    /** Bytes the host holds: a file, which the SDK reads each time they are sent. Their length is the file's size as the upload begins. */
    public data class Held(
        /** The file. */
        public val path: java.nio.file.Path,
    ) : ByteSource

    /** Bytes the SDK opens and reads, from the first byte, each time they are sent. */
    public class Produced(
        /** Opens the bytes afresh, at the first byte: whoever calls it closes what it returns. */
        public val open: () -> java.io.InputStream,
        /** How many bytes an opening reads: null where it is not known. */
        public val length: Long?,
    ) : ByteSource

    public companion object
}
