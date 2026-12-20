// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** What its values are in, as UCUM writes it: the unit the metric is exported with. Absent where its values count things, and it is exported with none. */
@Generated
@Serializable
public enum class ServiceTelemetryTelemetryMetricsItemUnit(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("ms")
    Ms("ms"),

    @SerialName("s")
    S("s"),
    By("By"),
}
