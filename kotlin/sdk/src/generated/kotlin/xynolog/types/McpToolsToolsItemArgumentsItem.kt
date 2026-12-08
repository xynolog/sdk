// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable(with = McpToolsToolsItemArgumentsItemSerializer::class)
public sealed interface McpToolsToolsItemArgumentsItem

@Generated
internal object McpToolsToolsItemArgumentsItemSerializer : SignatureUnionSerializer<McpToolsToolsItemArgumentsItem>(
    McpToolsToolsItemArgumentsItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("from", "member"),
                allowed = listOf("from", "member", "optional"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "required", "schema"),
                allowed = listOf("name", "required", "schema"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "required", "listOf"),
                allowed = listOf("name", "required", "listOf"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("name", "required", "own"),
                allowed = listOf("name", "required", "own"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            McpToolsToolsItemArgumentsItemArgumentMember.serializer(),
            McpToolsToolsItemArgumentsItemComponent.serializer(),
            McpToolsToolsItemArgumentsItemComponentList.serializer(),
            McpToolsToolsItemArgumentsItemOwn.serializer(),
        )
    },
)
