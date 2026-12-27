// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** A rule by which the Steward asks for jobs, by its name in definitions/tables/steward/rules.ml. `resource-text`: every resource that is not archived has its text. */
@Generated
@Serializable
public enum class JobRule(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("resource-text")
    ResourceText("resource-text"),
}
