// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.AnnotationId

/** The payload of `match:search-failed`: a CommandError that names the reference whose candidates could not be searched for. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class MatchSearchFailed(
    /** Machine-readable failure class, for consumers that must BRANCH on why a command failed rather than log it. Optional and deliberately sparse: absent means 'no class declared', and every existing failure stays that way. An enum rather than a free string so the vocabulary has an owner — an unconstrained code is a mirror with no gate, and adding one should be a deliberate spec change. `message` remains the human-readable text and is unaffected. Members: `peer-unavailable` — the channel this command was sent on has no subscriber, i.e. the service that answers it has not connected yet, or it could not reach or write what it needs for an answer: the record, or its own store. Transient by nature, which is what distinguishes it from a refusal: retrying is the correct response. `not-found` — what this command named is not here: a resource, or an annotation on one, that this knowledge base as the Archivist holds it does not have, or a job the queue has no record of. A verdict, not a symptom, so unlike `peer-unavailable` retrying is pointless. Of `browse:resource-requested` it is never the answer of a view that is missing or behind, so a consumer may act destructively on that one (the SDK deletes a restored tab). Absence is not denial: a future 'exists, but not for you' must travel as its own code, never as this one. `not-registered` — a `job:claim` for a worker that its account has not registered, or no longer. Registering again mends it. `none-pending` — a declined claim, not an error: the queue has no job that the worker takes. Nothing went wrong; the one code a consumer PARKS on, meaning 'nothing to do until a job is announced'. Emitted by `job:claim` only. */
    public val code: CommandErrorCode? = null,
    /** Human-readable error message */
    public val message: String,
    /** Optional additional context (stack trace, field name, etc.) */
    public val details: String? = null,
    /** The reference the search was asked for. */
    @get:JvmExposeBoxed
    public val referenceId: AnnotationId,
) {
    /** How Java makes a `MatchSearchFailed`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val message: String,
        private val referenceId: AnnotationId,
    ) {
        private var code: CommandErrorCode? = null
        private var details: String? = null

        public fun code(code: CommandErrorCode?): Builder = apply { this.code = code }
        public fun details(details: String?): Builder = apply { this.details = details }

        public fun build(): MatchSearchFailed = MatchSearchFailed(code = code, message = message, details = details, referenceId = referenceId)
    }

    public companion object {
        /** A builder of a `MatchSearchFailed` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(message: String, referenceId: AnnotationId): Builder = Builder(message, referenceId)
    }
}
