// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class MediaTokenResponse(
    /** The media token, for the `token` query parameter of `GET /api/resources/{id}`, beside the `checksum` it was asked for. */
    public val token: String,
    /** How long the token is good for, from when it was minted: its `exp` less its `iat`. */
    public val expiresInSeconds: Long,
) {
    /** How Java makes a `MediaTokenResponse`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val token: String,
        private val expiresInSeconds: Long,
    ) {
        public fun build(): MediaTokenResponse = MediaTokenResponse(token = token, expiresInSeconds = expiresInSeconds)
    }

    public companion object {
        /** A builder of a `MediaTokenResponse` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(token: String, expiresInSeconds: Long): Builder = Builder(token, expiresInSeconds)
    }
}
