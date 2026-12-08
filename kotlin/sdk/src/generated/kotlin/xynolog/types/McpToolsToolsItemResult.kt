// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The tool's structured result. A tool with none answers in text alone. */
@Generated
@Serializable(with = McpToolsToolsItemResultSerializer::class)
public sealed interface McpToolsToolsItemResult

@Generated
internal object McpToolsToolsItemResultSerializer : SignatureUnionSerializer<McpToolsToolsItemResult>(
    McpToolsToolsItemResult::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("component"),
                allowed = listOf("component"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("members"),
                allowed = listOf("members"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            McpToolsToolsItemResultWhole.serializer(),
            McpToolsToolsItemResultMembers.serializer(),
        )
    },
)
