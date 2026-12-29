// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What went wrong with a job, in words, for whoever asked for it. A client that has more to say cuts it to this. */
@Generated
@Serializable
@JvmExposeBoxed
@JvmInline
public value class JobError(
    public val value: String,
)
