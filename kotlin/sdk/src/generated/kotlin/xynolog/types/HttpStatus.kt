// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** An HTTP response's status code, as the tables state one. No API states it, so it is no component. */
@Generated
@Serializable
@JvmExposeBoxed
@JvmInline
public value class HttpStatus(
    public val value: Long,
)
