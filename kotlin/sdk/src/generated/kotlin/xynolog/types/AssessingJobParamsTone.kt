// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** The stance the assessments are written from. */
@Generated
@Serializable
public enum class AssessingJobParamsTone(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("analytical")
    Analytical("analytical"),

    @SerialName("critical")
    Critical("critical"),

    @SerialName("balanced")
    Balanced("balanced"),

    @SerialName("constructive")
    Constructive("constructive"),
}
