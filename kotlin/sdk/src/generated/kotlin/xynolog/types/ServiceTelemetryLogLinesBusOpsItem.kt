// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public enum class ServiceTelemetryLogLinesBusOpsItem(
    /** The value as the wire spells it. */
    public val value: String,
) {
    EMIT("EMIT"),
    RECV("RECV"),
    SSE("SSE"),
    PUT("PUT"),
    GET("GET"),
    LINGER("LINGER"),
}
