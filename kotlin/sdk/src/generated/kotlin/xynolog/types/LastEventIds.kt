// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.ResourceId

/** Where a knowledge base's stream was: for each scope, a resource's id, the id of the last recorded event delivered on it. */
@Generated
@Serializable
@JvmExposeBoxed
@JvmInline
public value class LastEventIds(
    public val value: kotlin.collections.Map<ResourceId, PersistedEventId>,
)
