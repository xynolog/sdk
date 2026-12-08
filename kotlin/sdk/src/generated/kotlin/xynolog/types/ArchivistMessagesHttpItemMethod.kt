// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The route's method. */
@Generated
@Serializable
public enum class ArchivistMessagesHttpItemMethod(
    /** The value as the wire spells it. */
    public val value: String,
) {
    GET("GET"),
    PUT("PUT"),
    POST("POST"),
}
