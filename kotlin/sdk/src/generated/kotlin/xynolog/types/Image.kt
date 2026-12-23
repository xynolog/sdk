// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The container image a service runs, as a registry names it: `ghcr.io/xynolog/xynolog-gateway:26.12.0`. */
@Generated
@Serializable
@JvmExposeBoxed
@JvmInline
public value class Image(
    public val value: String,
)
