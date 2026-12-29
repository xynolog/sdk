// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** The media type of an anchored text, which no upload gives a file of another `rel`. The bytes are a PageAnchoredText. */
@Generated
@Serializable
public enum class AnchoredTextFieldsFormat(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("application/vnd.xynolog.anchored-text+json")
    ApplicationVndXynologAnchoredTextPlusJson("application/vnd.xynolog.anchored-text+json"),
}
