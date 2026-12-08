// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class ControlServiceGroupsGroupsItem(
    /** The group. */
    public val group: ServiceGroup,
    /** Its roles, in the order status reads them. */
    public val roles: kotlin.collections.List<ServiceRole>,
) {
    /** How Java makes a `ControlServiceGroupsGroupsItem`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val group: ServiceGroup,
        private val roles: kotlin.collections.List<ServiceRole>,
    ) {
        public fun build(): ControlServiceGroupsGroupsItem = ControlServiceGroupsGroupsItem(group = group, roles = roles)
    }

    public companion object {
        /** A builder of a `ControlServiceGroupsGroupsItem` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(group: ServiceGroup, roles: kotlin.collections.List<ServiceRole>): Builder = Builder(group, roles)
    }
}
