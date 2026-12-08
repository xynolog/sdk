// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable(with = McpToolsToolsItemResultMembersMembersValueSerializer::class)
public sealed interface McpToolsToolsItemResultMembersMembersValue

@Generated
internal object McpToolsToolsItemResultMembersMembersValueSerializer : SignatureUnionSerializer<McpToolsToolsItemResultMembersMembersValue>(
    McpToolsToolsItemResultMembersMembersValue::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("from", "member", "required"),
                allowed = listOf("from", "member", "required"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("required", "schema"),
                allowed = listOf("required", "schema"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("required", "listOf"),
                allowed = listOf("required", "listOf"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("required", "own"),
                allowed = listOf("required", "own"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            McpToolsToolsItemResultMembersMembersValueResultMember.serializer(),
            McpToolsToolsItemResultMembersMembersValueResultComponent.serializer(),
            McpToolsToolsItemResultMembersMembersValueResultComponentList.serializer(),
            McpToolsToolsItemResultMembersMembersValueResultOwn.serializer(),
        )
    },
)
