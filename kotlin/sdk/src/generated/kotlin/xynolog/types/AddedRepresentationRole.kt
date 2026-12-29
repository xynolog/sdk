// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a file added to a resource is for, as Representation's `rel` says it. Never `display`: a resource has one, the file it was created with. Never `anchored-text`: AnchoredTextFields is what an upload states of one. */
@Generated
@Serializable
public enum class AddedRepresentationRole(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("source")
    Source("source"),

    @SerialName("thumbnail")
    Thumbnail("thumbnail"),

    @SerialName("preview")
    Preview("preview"),

    @SerialName("optimized")
    Optimized("optimized"),

    @SerialName("other")
    Other("other"),
}
