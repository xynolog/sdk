// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonPrimitive
import xynolog.Generated

/** The tool changes nothing: its readOnlyHint. Absent, it may. */
@Generated
@Serializable(with = McpToolsToolsItemReadOnly.Serializer::class)
public data object McpToolsToolsItemReadOnly {
    internal object Serializer : ConstantSerializer<McpToolsToolsItemReadOnly>(McpToolsToolsItemReadOnly, JsonPrimitive(true))
}
