// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** `p-<scope>-<sequenceNumber>` — the id of a persisted event delivered on a scoped subscription, or of the `bus:resume-gap` that stands for every event up to that one. Resumable: send it back as that scope's `lastEventId`. Stable across connections, so a client dedups by it. */
@Generated
@Serializable
@JvmExposeBoxed
@JvmInline
public value class PersistedEventId(
    public val value: String,
)
