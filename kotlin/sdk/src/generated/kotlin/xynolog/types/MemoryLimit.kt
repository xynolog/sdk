// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The memory ceiling: a whole number of gigabytes or megabytes, `8G` or `512M`. */
@Generated
@Serializable
@JvmExposeBoxed
@JvmInline
public value class MemoryLimit(
    public val value: String,
)
