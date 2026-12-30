// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `archivist`: the Archivist, and nobody else. `person`: a person, by hand or with a tool of theirs. */
@Generated
@Serializable
public enum class KnowledgeBaseFileWrittenBy(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("archivist")
    Archivist("archivist"),

    @SerialName("person")
    Person("person"),
}
