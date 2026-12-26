// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** A value within a tool call's arguments: any JSON, with no member, at any depth, under a name a credential goes by. */
@Generated
@Serializable
@JvmExposeBoxed
@JvmInline
public value class ToolArgument(
    public val value: JsonElement,
)
