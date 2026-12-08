// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** How each log line is written to stdout (definitions/tables/service_telemetry/log_lines.ml): `json`, one JSON object per line; or `simple`, a line of words followed by any metadata as JSON. */
@Generated
@Serializable
public enum class LogFormat(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("json")
    Json("json"),

    @SerialName("simple")
    Simple("simple"),
}
