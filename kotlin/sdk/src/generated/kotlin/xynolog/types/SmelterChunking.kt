// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The two numbers a text is cut by before it is embedded, both in tokens, a token being taken as four code points. */
@Generated
@Serializable
public data class SmelterChunking(
    /** The size of a chunk. */
    public val chunkSize: Long,
    /** How much of a chunk the next one repeats. */
    public val overlap: Long,
) {
    /** How Java makes a `SmelterChunking`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val chunkSize: Long,
        private val overlap: Long,
    ) {
        public fun build(): SmelterChunking = SmelterChunking(chunkSize = chunkSize, overlap = overlap)
    }

    public companion object {
        /** A builder of a `SmelterChunking` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(chunkSize: Long, overlap: Long): Builder = Builder(chunkSize, overlap)
    }
}
