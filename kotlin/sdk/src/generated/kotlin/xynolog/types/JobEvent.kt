// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.KSerializer
import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a delegation reports as its job goes, told apart by `kind`, JobEventKind's: the queue's naming of the job first, then its progress, each failure the queue will try again, and each frame of the job's that was refused, and last its completion. A failure the queue will not try again is no event: the delegation ends with it, as an error (contract/JOBS.md). Each operation that delegates completes with its own verb's completion, a C, a branch of JobCompleteCommand. */
@Generated
@Serializable(with = JobEventSerializer::class)
public sealed interface JobEvent<out C : JobCompleteCommand> {
    /** The queue took the job. */
    @Serializable
    public data class Created(
        public val data: JobCreatedResultResponse,
    ) : JobEvent<Nothing>

    /** The job's progress. */
    @Serializable
    public data class Progress(
        public val data: JobProgress,
    ) : JobEvent<Nothing>

    /** The job failed, and the queue will try it again: its job:fail, or the dispatcher's job:conclude of the sweep, which is one, says `willRetry`. Any other failure ends the delegation instead, as job.failed (contract/JOBS.md). */
    @Serializable
    public data class Failed(
        public val data: JobFailCommand,
    ) : JobEvent<Nothing>

    /** A frame of the job's was refused: its channel, the member at fault, and why. */
    @Serializable
    public data class Refused(
        public val data: JobEventRefusedData,
    ) : JobEvent<Nothing>

    /** The job completed. */
    @Serializable
    public data class Complete<out C : JobCompleteCommand>(
        /** The completion, a C: the delegating verb's own branch of JobCompleteCommand. */
        public val data: C,
    ) : JobEvent<C>
}

@Generated
internal class JobEventSerializer<C : JobCompleteCommand>(
    c: KSerializer<C>,
) : TaggedUnionSerializer<JobEvent<C>>(
    JobEvent::class,
    tag = "kind",
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "data"),
                allowed = listOf("kind", "data"),
                fixed = listOf("kind" to listOf(Literal.Text("created"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "data"),
                allowed = listOf("kind", "data"),
                fixed = listOf("kind" to listOf(Literal.Text("progress"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "data"),
                allowed = listOf("kind", "data"),
                fixed = listOf("kind" to listOf(Literal.Text("failed"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "data"),
                allowed = listOf("kind", "data"),
                fixed = listOf("kind" to listOf(Literal.Text("refused"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "data"),
                allowed = listOf("kind", "data"),
                fixed = listOf("kind" to listOf(Literal.Text("complete"))),
                values = null,
            ),
        ),
    ),
    variants = listOf(
        Tagged("created", { it as? JobEvent.Created }, JobEvent.Created.serializer()),
        Tagged("progress", { it as? JobEvent.Progress }, JobEvent.Progress.serializer()),
        Tagged("failed", { it as? JobEvent.Failed }, JobEvent.Failed.serializer()),
        Tagged("refused", { it as? JobEvent.Refused }, JobEvent.Refused.serializer()),
        Tagged("complete", { it as? JobEvent.Complete }, JobEvent.Complete.serializer(c)),
    ),
)
