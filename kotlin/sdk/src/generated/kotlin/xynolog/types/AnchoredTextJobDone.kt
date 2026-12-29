// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a `yield` job that yields an anchored text reports, where it read a text or added nothing. Where the resource has no text to read, that is added as a decline, and the job reports JobDeclined. */
@Generated
@Serializable
public data class AnchoredTextJobDone(
    /** What became of the text. `added`: the content has it. The rest say why nothing was added. `other-media-type`: the resource has no display, or one that is not of the job's `mediaType`. `already-there`: the content has an anchored text, and the job does not name it as the one to replace. `content-unrecorded`: the display's file holds bytes the record does not say it has, as when new content was saved there and is not recorded yet. */
    public val anchoredText: AnchoredTextJobDoneAnchoredText,
    /** The content this is about, on a job that was to add a resource's anchored text: the checksum of the bytes the job read, or, where it read none, of the display's by the record. Absent where the record has none to name, since the resource has no display or its file holds bytes the record does not say it has; and on any other job. */
    public val contentChecksum: String? = null,
) : JobResult,
    YieldJobResult {
    /** How Java makes a `AnchoredTextJobDone`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val anchoredText: AnchoredTextJobDoneAnchoredText,
    ) {
        private var contentChecksum: String? = null

        public fun contentChecksum(contentChecksum: String?): Builder = apply { this.contentChecksum = contentChecksum }

        public fun build(): AnchoredTextJobDone = AnchoredTextJobDone(anchoredText = anchoredText, contentChecksum = contentChecksum)
    }

    public companion object {
        /** A builder of a `AnchoredTextJobDone` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(anchoredText: AnchoredTextJobDoneAnchoredText): Builder = Builder(anchoredText)
    }
}
