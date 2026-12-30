// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What of Lean's a case that Lean writes is there for: declarations of lean/, by their names. An implementation that fails the case has one of these wrong. Each case of a table that Lean writes states them. */
@Generated
@Serializable
@JvmExposeBoxed
@JvmInline
public value class LeanAxioms(
    public val value: kotlin.collections.List<String>,
)
