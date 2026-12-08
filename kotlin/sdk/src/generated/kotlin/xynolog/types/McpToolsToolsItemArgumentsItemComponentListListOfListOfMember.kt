// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A member of a component. */
@Generated
@Serializable
public data class McpToolsToolsItemArgumentsItemComponentListListOfListOfMember(
    /** The component. */
    public val from: String,
    /** A property of the component, by its name. */
    public val member: String,
) : McpToolsToolsItemArgumentsItemComponentListListOf {
    /** How Java makes a `McpToolsToolsItemArgumentsItemComponentListListOfListOfMember`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val from: String,
        private val member: String,
    ) {
        public fun build(): McpToolsToolsItemArgumentsItemComponentListListOfListOfMember = McpToolsToolsItemArgumentsItemComponentListListOfListOfMember(from = from, member = member)
    }

    public companion object {
        /** A builder of a `McpToolsToolsItemArgumentsItemComponentListListOfListOfMember` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(from: String, member: String): Builder = Builder(from, member)
    }
}
