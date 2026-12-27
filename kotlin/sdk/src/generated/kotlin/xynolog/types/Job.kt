// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A job as the dispatcher holds it, and as everybody is given it: stored, answered, listed and announced alike, so that one `metadata.revision` is one job. Its `status` decides what else it says. What a job that yields a resource is to make it from, its `context`, is never in it: it stands beside the job where the queue stores it, in a JobRecord, and where whoever holds it is given it (`job:take-ok`, `job:claimed`). */
@Generated
@Serializable(with = JobSerializer::class)
public sealed interface Job

@Generated
internal object JobSerializer : SignatureUnionSerializer<Job>(
    Job::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("status", "metadata", "params"),
                allowed = listOf("status", "metadata", "params", "lastAttempt"),
                fixed = listOf("status" to listOf(Literal.Text("pending"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("status", "metadata", "params", "attempt", "holder", "startedAt", "progress", "heardAt"),
                allowed = listOf("status", "metadata", "params", "attempt", "holder", "startedAt", "progress", "heardAt", "worker", "cancelRequested", "lastAttempt"),
                fixed = listOf("status" to listOf(Literal.Text("running"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("status", "metadata", "params", "attempt", "holder", "startedAt", "progress", "completedAt"),
                allowed = listOf("status", "metadata", "params", "attempt", "holder", "startedAt", "progress", "completedAt", "cancelRequested", "made", "result"),
                fixed = listOf("status" to listOf(Literal.Text("complete"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("status", "metadata", "params", "completedAt", "error"),
                allowed = listOf("status", "metadata", "params", "attempt", "holder", "startedAt", "progress", "completedAt", "cancelRequested", "made", "error", "failureClass"),
                fixed = listOf("status" to listOf(Literal.Text("failed")), "failureClass" to listOf(Literal.Text("transient"), Literal.Text("deterministic"), Literal.Text("withheld"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("status", "metadata", "params", "completedAt", "cancelRequested"),
                allowed = listOf("status", "metadata", "params", "attempt", "holder", "startedAt", "progress", "completedAt", "cancelRequested", "made"),
                fixed = listOf("status" to listOf(Literal.Text("cancelled"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            JobPending.serializer(),
            JobRunning.serializer(),
            JobComplete.serializer(),
            JobFailed.serializer(),
            JobCancelled.serializer(),
        )
    },
)
