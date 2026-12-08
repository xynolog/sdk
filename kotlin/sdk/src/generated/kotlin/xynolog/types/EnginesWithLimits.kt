// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The knowledge base's engines, in the order `browse:engines-result` names them, each with the limits reported for it. */
@Generated
@Serializable
@JvmExposeBoxed
@JvmInline
public value class EnginesWithLimits(
    public val value: kotlin.collections.List<EngineWithLimits>,
)
