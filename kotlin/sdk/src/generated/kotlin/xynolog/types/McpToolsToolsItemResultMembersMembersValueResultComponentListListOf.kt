// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A list of a component, or of a member of one. */
@Generated
@Serializable(with = McpToolsToolsItemResultMembersMembersValueResultComponentListListOfSerializer::class)
public sealed interface McpToolsToolsItemResultMembersMembersValueResultComponentListListOf {
    /** A member that is a `String`, as the value itself. */
    @Serializable(with = Text.Serializer::class)
    public data class Text(public val value: String) : McpToolsToolsItemResultMembersMembersValueResultComponentListListOf {
        internal object Serializer : WrapperSerializer<Text, String>(Text::class, kotlinx.serialization.serializer(), { Text(it) }, Text::value)
    }
}

@Generated
internal object McpToolsToolsItemResultMembersMembersValueResultComponentListListOfSerializer : SignatureUnionSerializer<McpToolsToolsItemResultMembersMembersValueResultComponentListListOf>(
    McpToolsToolsItemResultMembersMembersValueResultComponentListListOf::class,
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
            McpToolsToolsItemResultMembersMembersValueResultComponentListListOf.Text.serializer(),
            McpToolsToolsItemResultMembersMembersValueResultComponentListListOfListOfMember.serializer(),
        )
    },
)
