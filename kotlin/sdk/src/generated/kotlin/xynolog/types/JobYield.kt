// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a `yield` job yields. `resource`: a new resource, made from a gathered context. `anchored-text`: the text of a resource that is there, with the place of each word, which is added to it. */
@Generated
@Serializable
public enum class JobYield(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("resource")
    Resource("resource"),

    @SerialName("anchored-text")
    AnchoredText("anchored-text"),
}
