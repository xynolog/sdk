// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.UserId

/** Asks who some principals are, or who everybody is that the knowledge base knows by name. */
@Generated
@Serializable
public data class BrowseProfilesRequest(
    /** The principals asked after. A reader that has more asks in parts. Absent: everybody. */
    public val dids: kotlin.collections.List<UserId>? = null,
) {
    /** How Java makes a `BrowseProfilesRequest`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor() {
        private var dids: kotlin.collections.List<UserId>? = null

        public fun dids(dids: kotlin.collections.List<UserId>?): Builder = apply { this.dids = dids }

        public fun build(): BrowseProfilesRequest = BrowseProfilesRequest(dids = dids)
    }

    public companion object {
        /** A builder of a `BrowseProfilesRequest` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(): Builder = Builder()
    }
}
