// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A member of a component, required when the component requires it, unless optional says why the tool leaves it out. */
@Generated
@Serializable
public data class McpToolsToolsItemArgumentsItemArgumentMember(
    /** The component. */
    public val from: String,
    /** A property of the component, by its name. */
    public val member: String,
    /** Why the tool leaves out a member the component requires. */
    public val optional: String? = null,
) : McpToolsToolsItemArgumentsItem {
    /** How Java makes a `McpToolsToolsItemArgumentsItemArgumentMember`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val from: String,
        private val member: String,
    ) {
        private var optional: String? = null

        public fun optional(optional: String?): Builder = apply { this.optional = optional }

        public fun build(): McpToolsToolsItemArgumentsItemArgumentMember = McpToolsToolsItemArgumentsItemArgumentMember(from = from, member = member, optional = optional)
    }

    public companion object {
        /** A builder of a `McpToolsToolsItemArgumentsItemArgumentMember` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(from: String, member: String): Builder = Builder(from, member)
    }
}
