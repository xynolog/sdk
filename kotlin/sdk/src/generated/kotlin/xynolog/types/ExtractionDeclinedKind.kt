// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** Discriminant — both ExtractionOutcome members carry `kind`, single-valued: the category here, the detail in `declined`. */
@Generated
@Serializable
public enum class ExtractionDeclinedKind(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("declined")
    Declined("declined"),
}
