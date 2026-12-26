// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** Request to browse resources with optional filtering and pagination */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class BrowseResourcesRequest(
    public val archived: Boolean? = null,
    public val entityType: String? = null,
    /** True for the resources that were made for a conversation alone, its messages and the texts models were given, and false for all the others. Absent for every resource. */
    public val madeForConversation: Boolean? = null,
    /** How many of the resources the filters admit are passed over before the page begins. */
    public val offset: Long? = null,
    /** The most resources a page has. */
    public val limit: Long? = null,
) {
    /** How Java makes a `BrowseResourcesRequest`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor() {
        private var archived: Boolean? = null
        private var entityType: String? = null
        private var madeForConversation: Boolean? = null
        private var offset: Long? = null
        private var limit: Long? = null

        public fun archived(archived: Boolean?): Builder = apply { this.archived = archived }
        public fun entityType(entityType: String?): Builder = apply { this.entityType = entityType }
        public fun madeForConversation(madeForConversation: Boolean?): Builder = apply { this.madeForConversation = madeForConversation }
        public fun offset(offset: Long?): Builder = apply { this.offset = offset }
        public fun limit(limit: Long?): Builder = apply { this.limit = limit }

        public fun build(): BrowseResourcesRequest = BrowseResourcesRequest(archived = archived, entityType = entityType, madeForConversation = madeForConversation, offset = offset, limit = limit)
    }

    public companion object {
        /** A builder of a `BrowseResourcesRequest` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(): Builder = Builder()
    }
}
