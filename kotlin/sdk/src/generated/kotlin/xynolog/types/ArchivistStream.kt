// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** One stream of the record, by its name, and where it stands: the sequence number of its last event. */
@Generated
@Serializable
public data class ArchivistStream(
    @get:JvmExposeBoxed
    public val name: ArchivistStreamName,
    /** The sequence number of the stream's last event when it was read. */
    public val lastSequence: Long,
) {
    /** How Java makes a `ArchivistStream`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: ArchivistStreamName,
        private val lastSequence: Long,
    ) {
        public fun build(): ArchivistStream = ArchivistStream(name = name, lastSequence = lastSequence)
    }

    public companion object {
        /** A builder of a `ArchivistStream` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(name: ArchivistStreamName, lastSequence: Long): Builder = Builder(name, lastSequence)
    }
}
