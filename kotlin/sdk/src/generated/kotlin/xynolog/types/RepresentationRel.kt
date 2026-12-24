// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** What this rendition is for. `display`: what a reader shows and annotations attach to, the resource's content; a resource has one. `source`: what the display was made from, in the form it is edited in (a drawing beside its picture, Markdown beside its PDF). `thumbnail`, `preview`, `optimized`: the display made smaller or quicker to show. `anchored-text`: the content's words and where each is. `other`: none of these. Where a rendition came from is not said here. */
@Generated
@Serializable
public enum class RepresentationRel(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("display")
    Display("display"),

    @SerialName("source")
    Source("source"),

    @SerialName("thumbnail")
    Thumbnail("thumbnail"),

    @SerialName("preview")
    Preview("preview"),

    @SerialName("optimized")
    Optimized("optimized"),

    @SerialName("anchored-text")
    AnchoredText("anchored-text"),

    @SerialName("other")
    Other("other"),
}
