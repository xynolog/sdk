// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a worker is called: one to forty lower-case letters, digits and inner hyphens. It names one worker of a machine, its container there, and its account at each knowledge base it serves, whose issuer calls it by this name. */
@Generated
@Serializable
@JvmExposeBoxed
@JvmInline
public value class WorkerName(
    public val value: String,
)
