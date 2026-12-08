// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonPrimitive
import xynolog.Generated

/** The tool may destroy what it changes: its destructiveHint. Absent, it does not. */
@Generated
@Serializable(with = McpToolsToolsItemDestructive.Serializer::class)
public data object McpToolsToolsItemDestructive {
    internal object Serializer : ConstantSerializer<McpToolsToolsItemDestructive>(McpToolsToolsItemDestructive, JsonPrimitive(true))
}
