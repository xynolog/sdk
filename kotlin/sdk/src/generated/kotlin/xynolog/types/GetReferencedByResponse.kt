// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** One page of the annotations elsewhere that refer to a resource. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class GetReferencedByResponse(
    public val referencedBy: kotlin.collections.List<GetReferencedByResponseReferencedByItem>,
    /** How many annotations refer to the resource in all, of the motivation the request states where it states one, and not only on this page. */
    public val total: Long,
    /** How many of the annotations that refer to the resource were passed over before this page, as the request stated. */
    public val offset: Long,
    /** The limit the page was made with. */
    public val limit: Long,
) {
    /** How Java makes a `GetReferencedByResponse`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val referencedBy: kotlin.collections.List<GetReferencedByResponseReferencedByItem>,
        private val total: Long,
        private val offset: Long,
        private val limit: Long,
    ) {
        public fun build(): GetReferencedByResponse = GetReferencedByResponse(referencedBy = referencedBy, total = total, offset = offset, limit = limit)
    }

    public companion object {
        /** A builder of a `GetReferencedByResponse` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(referencedBy: kotlin.collections.List<GetReferencedByResponseReferencedByItem>, total: Long, offset: Long, limit: Long): Builder = Builder(referencedBy, total, offset, limit)
    }
}
