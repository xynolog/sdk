// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** What became of the text. `added`: the content has it. The rest say why nothing was added. `other-media-type`: the resource has no display, or one that is not of the job's `mediaType`. `already-there`: the content has an anchored text, and the job does not name it as the one to replace. `content-unrecorded`: the display's file holds bytes the record does not say it has, as when new content was saved there and is not recorded yet. */
@Generated
@Serializable
public enum class AnchoredTextJobDoneAnchoredText(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("added")
    Added("added"),

    @SerialName("other-media-type")
    OtherMediaType("other-media-type"),

    @SerialName("already-there")
    AlreadyThere("already-there"),

    @SerialName("content-unrecorded")
    ContentUnrecorded("content-unrecorded"),
}
