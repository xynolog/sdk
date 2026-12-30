// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** How its bytes are read. `yaml` and `json`: one value. `jsonLines`: one value to a line, compact JSON, each line ended by a single newline. `text`: UTF-8. `bytes`: as the event that records the file says, by its media type. */
@Generated
@Serializable
public enum class KnowledgeBaseFileEncoding(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("yaml")
    Yaml("yaml"),

    @SerialName("json")
    Json("json"),

    @SerialName("jsonLines")
    JsonLines("jsonLines"),

    @SerialName("text")
    Text("text"),

    @SerialName("bytes")
    Bytes("bytes"),
}
