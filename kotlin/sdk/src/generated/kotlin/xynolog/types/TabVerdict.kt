// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** What checking an open resource against its knowledge base concluded. */
@Generated
@Serializable
public enum class TabVerdict(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("gone")
    Gone("gone"),

    @SerialName("ready")
    Ready("ready"),

    @SerialName("unknown")
    Unknown("unknown"),
}
