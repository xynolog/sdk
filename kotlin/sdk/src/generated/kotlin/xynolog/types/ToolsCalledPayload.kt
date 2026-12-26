// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.ConversationId
import xynolog.identifiers.RunId

/** Payload for conversation:tools-called domain event: a model called tools, all at once. It is recorded before any of them is run. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class ToolsCalledPayload(
    @get:JvmExposeBoxed
    public val conversationId: ConversationId,
    @get:JvmExposeBoxed
    public val runId: RunId,
    /** What the model said beside its calls, in its own words. Absent when it said nothing. */
    public val said: String? = null,
    /** Each call, in the order the model made them. */
    public val calls: kotlin.collections.List<ToolCall>,
) {
    /** How Java makes a `ToolsCalledPayload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val conversationId: ConversationId,
        private val runId: RunId,
        private val calls: kotlin.collections.List<ToolCall>,
    ) {
        private var said: String? = null

        public fun said(said: String?): Builder = apply { this.said = said }

        public fun build(): ToolsCalledPayload = ToolsCalledPayload(conversationId = conversationId, runId = runId, said = said, calls = calls)
    }

    public companion object {
        /** A builder of a `ToolsCalledPayload` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(conversationId: ConversationId, runId: RunId, calls: kotlin.collections.List<ToolCall>): Builder = Builder(conversationId, runId, calls)
    }
}
