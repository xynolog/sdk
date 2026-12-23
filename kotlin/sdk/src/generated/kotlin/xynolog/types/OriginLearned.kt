// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** How the address a resource came from was learned, in the word of whoever yielded the resource. 'given': the application the content was in handed the address over with it. 'read': the address was looked for, as in the page a browser had in front, so it may be the wrong one. 'stated': a person typed the address, or corrected it. Never defaulted: an address whose learning is not known is not recorded. */
@Generated
@Serializable
public enum class OriginLearned(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("given")
    Given("given"),

    @SerialName("read")
    Read("read"),

    @SerialName("stated")
    Stated("stated"),
}
