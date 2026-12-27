// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** One time that somebody took a job, counted from 1 by the dispatcher. It is open from when they took it until they gave the job back or said how it ended. A job that is taken again is in a new attempt, whoever takes it. */
@Generated
@Serializable
@JvmExposeBoxed
@JvmInline
public value class JobAttempt(
    public val value: Long,
)
