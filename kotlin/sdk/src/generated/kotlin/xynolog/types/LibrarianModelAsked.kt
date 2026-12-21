// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** How the last thing a Librarian asked of one of its models ended (LIBRARIAN.md § Health): `unasked` of one it has asked nothing since it started. */
@Generated
@Serializable
public enum class LibrarianModelAsked(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("unasked")
    Unasked("unasked"),

    @SerialName("answered")
    Answered("answered"),

    @SerialName("failed")
    Failed("failed"),
}
