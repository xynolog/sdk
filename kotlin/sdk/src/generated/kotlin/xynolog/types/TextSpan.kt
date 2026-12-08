// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A span of a text: the code points from `start` up to but not including `end`, the words they are, and maybe the text just before and just after them. */
@Generated
@Serializable
public data class TextSpan(
    /** The offset the span starts at, in Unicode code points from the text's start. */
    public val start: Long,
    /** The offset just past the span, in Unicode code points from the text's start. */
    public val end: Long,
    /** The words quoted. */
    public val exact: String,
    /** The text just before them. */
    public val prefix: String? = null,
    /** The text just after them. */
    public val suffix: String? = null,
) {
    /** How Java makes a `TextSpan`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val start: Long,
        private val end: Long,
        private val exact: String,
    ) {
        private var prefix: String? = null
        private var suffix: String? = null

        public fun prefix(prefix: String?): Builder = apply { this.prefix = prefix }
        public fun suffix(suffix: String?): Builder = apply { this.suffix = suffix }

        public fun build(): TextSpan = TextSpan(start = start, end = end, exact = exact, prefix = prefix, suffix = suffix)
    }

    public companion object {
        /** A builder of a `TextSpan` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(start: Long, end: Long, exact: String): Builder = Builder(start, end, exact)
    }
}
