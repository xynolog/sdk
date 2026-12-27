// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What the dispatcher says when it concludes a job itself, where no worker's `job:complete` or `job:fail` says so: a cancellation, or the dead-worker sweep's conclusion. It is emitted once the transition is written, reaches every client, and is recorded in the job's resource's stream, as `job:cancelled` or `job:failed`. */
@Generated
@Serializable(with = JobConclusionSerializer::class)
public sealed interface JobConclusion

@Generated
internal object JobConclusionSerializer : SignatureUnionSerializer<JobConclusion>(
    JobConclusion::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("jobId", "jobType", "resourceId", "outcome", "requester"),
                allowed = null,
                fixed = listOf("jobType" to listOf(Literal.Text("mark"), Literal.Text("yield")), "outcome" to listOf(Literal.Text("cancelled")), "rule" to listOf(Literal.Text("resource-text"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("jobId", "jobType", "resourceId", "outcome", "requester", "attempt", "error", "failureClass", "willRetry"),
                allowed = null,
                fixed = listOf("jobType" to listOf(Literal.Text("mark"), Literal.Text("yield")), "outcome" to listOf(Literal.Text("failed")), "failureClass" to listOf(Literal.Text("transient"), Literal.Text("deterministic"), Literal.Text("withheld"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            CancelledJobConclusion.serializer(),
            FailedJobConclusion.serializer(),
        )
    },
)
