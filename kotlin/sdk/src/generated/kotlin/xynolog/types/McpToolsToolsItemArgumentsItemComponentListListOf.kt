// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A list of a component, or of a member of one. */
@Generated
@Serializable(with = McpToolsToolsItemArgumentsItemComponentListListOfSerializer::class)
public sealed interface McpToolsToolsItemArgumentsItemComponentListListOf {
    /** A member that is a `String`, as the value itself. */
    @Serializable(with = Text.Serializer::class)
    public data class Text(public val value: String) : McpToolsToolsItemArgumentsItemComponentListListOf {
        internal object Serializer : WrapperSerializer<Text, String>(Text::class, kotlinx.serialization.serializer(), { Text(it) }, Text::value)
    }
}

@Generated
internal object McpToolsToolsItemArgumentsItemComponentListListOfSerializer : SignatureUnionSerializer<McpToolsToolsItemArgumentsItemComponentListListOf>(
    McpToolsToolsItemArgumentsItemComponentListListOf::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.TEXT,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("from", "member"),
                allowed = listOf("from", "member"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            McpToolsToolsItemArgumentsItemComponentListListOf.Text.serializer(),
            McpToolsToolsItemArgumentsItemComponentListListOfListOfMember.serializer(),
        )
    },
)
