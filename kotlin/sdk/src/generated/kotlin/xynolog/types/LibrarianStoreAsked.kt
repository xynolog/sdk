// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** How the last thing a Librarian asked of one of its stores ended (LIBRARIAN.md § Health). Reaching a store at its start is such a thing, so none is ever unasked. */
@Generated
@Serializable
public enum class LibrarianStoreAsked(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("answered")
    Answered("answered"),

    @SerialName("failed")
    Failed("failed"),
}
