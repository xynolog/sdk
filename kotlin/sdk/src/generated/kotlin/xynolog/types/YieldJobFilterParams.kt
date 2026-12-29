// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class YieldJobFilterParams(
    public val yields: JobYield,
    /** The type of file whose text is yielded. Stated where that is what is yielded, and nowhere else. */
    public val mediaType: DerivedTextMediaType? = null,
) {
    /** How Java makes a `YieldJobFilterParams`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val yields: JobYield,
    ) {
        private var mediaType: DerivedTextMediaType? = null

        public fun mediaType(mediaType: DerivedTextMediaType?): Builder = apply { this.mediaType = mediaType }

        public fun build(): YieldJobFilterParams = YieldJobFilterParams(yields = yields, mediaType = mediaType)
    }

    public companion object {
        /** A builder of a `YieldJobFilterParams` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(yields: JobYield): Builder = Builder(yields)
    }
}
