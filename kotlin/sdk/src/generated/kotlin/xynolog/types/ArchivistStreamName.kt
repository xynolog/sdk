// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a stream of the record is called, by what it is of: `resources/` and a resource's id, `vocabulary`, `principals/` and the DID of a person or an agent, as it is spelled, or `conversations/` and a conversation's id. `xyno:`, the knowledge base's DID, `/` and this name are the link to what the stream is of. Its pattern is `streams` in definitions/tables/archivist/layout.ml: each kind's `name`, its id's own pattern in place of the id. */
@Generated
@Serializable
@JvmExposeBoxed
@JvmInline
public value class ArchivistStreamName(
    public val value: String,
)
