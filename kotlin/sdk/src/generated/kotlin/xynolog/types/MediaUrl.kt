// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** An address that opens one file of a resource by itself, for what is given an address and nothing else: an image, a media player, a download link (contract/TRANSPORT-HTTP.md, An address that opens one file). */
@Generated
@Serializable
public data class MediaUrl(
    /** The address, under the client's own base URL. Whoever holds it can read the file until it ends. */
    public val url: String,
    /** How long the address is good for, from when the gateway minted the token in it. A read begun by then is answered whole. */
    public val expiresInSeconds: Long,
) {
    /** How Java makes a `MediaUrl`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val url: String,
        private val expiresInSeconds: Long,
    ) {
        public fun build(): MediaUrl = MediaUrl(url = url, expiresInSeconds = expiresInSeconds)
    }

    public companion object {
        /** A builder of a `MediaUrl` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(url: String, expiresInSeconds: Long): Builder = Builder(url, expiresInSeconds)
    }
}
