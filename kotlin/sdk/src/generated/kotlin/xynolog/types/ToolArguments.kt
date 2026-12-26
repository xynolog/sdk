// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A tool call's arguments, by name, as the model gave them, in no model API's shape. A member under a name a credential goes by is refused, however deep in them it is; a credential under any other name is recorded as any argument is. */
@Generated
@Serializable
@JvmExposeBoxed
@JvmInline
public value class ToolArguments(
    public val value: kotlin.collections.Map<String, ToolArgument>,
)
