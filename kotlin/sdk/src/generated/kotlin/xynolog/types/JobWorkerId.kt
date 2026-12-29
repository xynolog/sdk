// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The id of one worker of an account, which its program makes when it starts, anew each time. A worker is its account and its id together. */
@Generated
@Serializable
@JvmExposeBoxed
@JvmInline
public value class JobWorkerId(
    public val value: String,
)
