// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** Machine-readable failure class, for consumers that must BRANCH on why a command failed rather than log it. Optional and deliberately sparse: absent means 'no class declared', and every existing failure stays that way. An enum rather than a free string so the vocabulary has an owner — an unconstrained code is a mirror with no gate, and adding one should be a deliberate spec change. `message` remains the human-readable text and is unaffected. Members: `peer-unavailable` — the channel this command was sent on has no subscriber, i.e. the service that answers it has not connected yet, or it could not reach or write what it needs for an answer: the record, or its own store. Transient by nature, which is what distinguishes it from a refusal: retrying is the correct response. `not-found` — what this command named is not here: a resource, or an annotation on one, that this knowledge base as the Archivist holds it does not have, or a job the queue has no record of. A verdict, not a symptom, so unlike `peer-unavailable` retrying is pointless. Of `browse:resource-requested` it is never the answer of a view that is missing or behind, so a consumer may act destructively on that one (the SDK deletes a restored tab). Absence is not denial: a future 'exists, but not for you' must travel as its own code, never as this one. `not-registered` — a `job:claim` for a worker that its account has not registered, or no longer. Registering again mends it. `none-pending` — a declined claim, not an error: the queue has no job that the worker takes. Nothing went wrong; the one code a consumer PARKS on, meaning 'nothing to do until a job is announced'. Emitted by `job:claim` only. */
@Generated
@Serializable
public enum class CommandErrorCode(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("peer-unavailable")
    PeerUnavailable("peer-unavailable"),

    @SerialName("not-found")
    NotFound("not-found"),

    @SerialName("not-registered")
    NotRegistered("not-registered"),

    @SerialName("none-pending")
    NonePending("none-pending"),
}
