// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class ArchivistMessagesRefusalsItem(
    /** The situation's name. */
    public val name: String,
    /** The operations it refuses: requests of definitions/tables/bus/registry.ml's operations that the Archivist answers. `{channel}` in the message is the one refused. */
    public val operations: kotlin.collections.List<String>,
    /** Machine-readable failure class, for consumers that must BRANCH on why a command failed rather than log it. Optional and deliberately sparse: absent means 'no class declared', and every existing failure stays that way. An enum rather than a free string so the vocabulary has an owner — an unconstrained code is a mirror with no gate, and adding one should be a deliberate spec change. `message` remains the human-readable text and is unaffected. Members: `peer-unavailable` — the channel this command was sent on has no subscriber, i.e. the service that answers it has not connected yet. Transient by nature (a peer still starting), which is what distinguishes it from a refusal: retrying is the correct response. `not-found` — what this command named is not here: a resource, or an annotation on one, that this knowledge base as the Archivist holds it does not have, or a job the queue has no record of. A verdict, not a symptom, so unlike `peer-unavailable` retrying is pointless. Of `browse:resource-requested` it is never the answer of a view that is missing or behind, so a consumer may act destructively on that one (the SDK deletes a restored tab). Absence is not denial: a future 'exists, but not for you' must travel as its own code, never as this one. `unauthorized` — that code: the caller is authenticated but not permitted to do what it asked. A verdict about the CALLER, not the resource, so retrying under the same credential cannot succeed and a consumer must never spin on it; emitted by `job:claim` for a caller whose token carries no worker role. `none-pending` — a declined claim, not an error: the queue holds no pending job of the requested types. Nothing went wrong; the one code a consumer PARKS on, meaning 'nothing to do until a wake-up'. Emitted by `job:claim` only. A `job:claim` refusal carrying neither `unauthorized` nor `none-pending` is unclassified — a malformed record or a missing injection — and a consumer treats it as 'log it, assume nothing'. */
    public val code: CommandErrorCode? = null,
    /** When it is written, and what fills each `{name}` of its text. */
    public val situation: String,
    /** The failure's `message`. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies. */
    public val message: String,
) {
    /** How Java makes a `ArchivistMessagesRefusalsItem`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val operations: kotlin.collections.List<String>,
        private val situation: String,
        private val message: String,
    ) {
        private var code: CommandErrorCode? = null

        public fun code(code: CommandErrorCode?): Builder = apply { this.code = code }

        public fun build(): ArchivistMessagesRefusalsItem = ArchivistMessagesRefusalsItem(name = name, operations = operations, code = code, situation = situation, message = message)
    }

    public companion object {
        /** A builder of a `ArchivistMessagesRefusalsItem` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, operations: kotlin.collections.List<String>, situation: String, message: String): Builder = Builder(name, operations, situation, message)
    }
}
