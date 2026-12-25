// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlinx.serialization.json.JsonObject
import xynolog.Generated
import xynolog.identifiers.ResourceId
import xynolog.identifiers.UserId

/** A persisted event as a history reply carries it: the stored event, and the agent its `userId` identifies. The agent is derived when the reply is made — the DID read into a Person or a Software agent, and its `name` filled in from the knowledge base's profiles — and is stored nowhere. An agent with no profile carries no `name`. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class AttributedEvent(
    /** Unique event ID (UUID) */
    public val id: String,
    /** Event type (flow verb name, e.g. mark:added) */
    public val type: String,
    /** When the event occurred */
    public val timestamp: String,
    /** DID of the user who triggered the event */
    @get:JvmExposeBoxed
    public val userId: UserId,
    /** What the emitter did this with, each thing by its name, as the command or upload that appended this event states it: their own word, which nothing checks. Who they are, `userId`, is verified. Absent when they stated nothing, and on an event no emitter's command appended. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    /** The resource whose stream the event is in. Absent from an event of any other stream. */
    @get:JvmExposeBoxed
    public val resourceId: ResourceId? = null,
    /** Event schema version */
    public val version: Long,
    /** Event-type-specific payload */
    public val payload: JsonObject,
    public val metadata: EventMetadata,
    /** Who `userId` is. */
    public val agent: Agent,
) {
    /** How Java makes a `AttributedEvent`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val id: String,
        private val type: String,
        private val timestamp: String,
        private val userId: UserId,
        private val version: Long,
        private val payload: JsonObject,
        private val metadata: EventMetadata,
        private val agent: Agent,
    ) {
        private var instrument: kotlin.collections.List<Instrument>? = null
        private var resourceId: ResourceId? = null

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        @JvmExposeBoxed
        public fun resourceId(resourceId: ResourceId?): Builder = apply { this.resourceId = resourceId }

        public fun build(): AttributedEvent = AttributedEvent(id = id, type = type, timestamp = timestamp, userId = userId, instrument = instrument, resourceId = resourceId, version = version, payload = payload, metadata = metadata, agent = agent)
    }

    public companion object {
        /** A builder of a `AttributedEvent` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(id: String, type: String, timestamp: String, userId: UserId, version: Long, payload: JsonObject, metadata: EventMetadata, agent: Agent): Builder = Builder(id, type, timestamp, userId, version, payload, metadata, agent)
    }
}
