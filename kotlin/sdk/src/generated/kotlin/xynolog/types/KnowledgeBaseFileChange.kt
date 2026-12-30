// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** Whether a file that is there may change. `appended`: it grows, and what is in it stays. `writtenOver`: a later one takes its place. `never`: what is recorded of it is so for good, and other bytes in its place are a crash's or a hand's. */
@Generated
@Serializable
public enum class KnowledgeBaseFileChange(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("appended")
    Appended("appended"),

    @SerialName("writtenOver")
    WrittenOver("writtenOver"),

    @SerialName("never")
    Never("never"),
}
