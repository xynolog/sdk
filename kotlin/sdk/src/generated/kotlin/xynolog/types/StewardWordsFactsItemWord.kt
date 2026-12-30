// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public enum class StewardWordsFactsItemWord(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("resource")
    Resource("resource"),

    @SerialName("archived")
    Archived("archived"),

    @SerialName("content")
    Content("content"),

    @SerialName("decoded")
    Decoded("decoded"),

    @SerialName("derived")
    Derived("derived"),

    @SerialName("anchored")
    Anchored("anchored"),
}
