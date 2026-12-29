// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** Whose file states its models. machine: this machine's WorkerPool document, which gives it the same models everywhere. knowledge-base: each knowledge base's own Inference document. The worker local does a knowledge base's jobs with the document its stack starts on, and any other with the document of its own name, where the stack starts on another. */
@Generated
@Serializable
public enum class MachineWorkerDefinedBy(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("machine")
    Machine("machine"),

    @SerialName("knowledge-base")
    KnowledgeBase("knowledge-base"),
}
