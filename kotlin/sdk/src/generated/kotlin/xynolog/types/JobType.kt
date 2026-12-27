// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a job does, as the verb that asks for it: `mark` annotates a resource, `yield` makes one, or makes the anchored text of one. A job description is its `jobType` and the parameters that verb takes; a `mark` job's parameters state its motivation, and a `yield` job's what it yields. */
@Generated
@Serializable
public enum class JobType(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("mark")
    Mark("mark"),

    @SerialName("yield")
    Yield("yield"),
}
