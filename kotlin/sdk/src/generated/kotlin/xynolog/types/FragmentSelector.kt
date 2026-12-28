// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** W3C Web Annotation FragmentSelector: a part of a PDF, named by RFC 3778's parameters `page` and `viewrect`, or of audio or video, named by a Media Fragments fragment. A `viewrect` here is measured from the page's bottom left corner, and not from the top left as in the RFC (contract/W3C-SELECTORS.md). The resource's media type says which of the two its value is read as, whether or not `conformsTo` does. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class FragmentSelector(
    @EncodeDefault
    public val type: FragmentSelectorType = FragmentSelectorType.FragmentSelector,
    /** The fragment, without its '#' (e.g., 'page=1&viewrect=100,200,50,30' of a PDF, 't=12.5,17' of audio or video) */
    public val value: String,
    /** URI identifying the fragment syntax specification */
    public val conformsTo: String? = null,
) : Selector {
    /** How Java makes a `FragmentSelector`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val value: String,
    ) {
        private var conformsTo: String? = null

        public fun conformsTo(conformsTo: String?): Builder = apply { this.conformsTo = conformsTo }

        public fun build(): FragmentSelector = FragmentSelector(value = value, conformsTo = conformsTo)
    }

    public companion object {
        /** A builder of a `FragmentSelector` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(value: String): Builder = Builder(value)
    }
}
