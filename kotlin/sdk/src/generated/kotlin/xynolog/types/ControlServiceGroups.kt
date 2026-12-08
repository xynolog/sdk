// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/control/service_groups.ml: each service group's roles. */
@Generated
@Serializable
public data class ControlServiceGroups(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    public val groups: kotlin.collections.List<ControlServiceGroupsGroupsItem>,
) {
    /** How Java makes a `ControlServiceGroups`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val groups: kotlin.collections.List<ControlServiceGroupsGroupsItem>,
    ) {
        public fun build(): ControlServiceGroups = ControlServiceGroups(comment = comment, groups = groups)
    }

    public companion object {
        /** A builder of a `ControlServiceGroups` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, groups: kotlin.collections.List<ControlServiceGroupsGroupsItem>): Builder = Builder(comment, groups)
    }
}
