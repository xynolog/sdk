// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** What the stream is of. `streams` in definitions/tables/archivist/layout.ml says what a stream of each kind is called and where it is kept. */
@Generated
@Serializable
public enum class SmelterAppliedFollowsItem(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("resource")
    Resource("resource"),

    @SerialName("vocabulary")
    Vocabulary("vocabulary"),

    @SerialName("principal")
    Principal("principal"),

    @SerialName("conversation")
    Conversation("conversation"),
}
