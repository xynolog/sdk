// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The holder of a job ends their attempt at it: it is done, it failed, or they give it back. It is taken from the holder alone, and for the attempt that is open. */
@Generated
@Serializable(with = JobSettleCommandSerializer::class)
public sealed interface JobSettleCommand

@Generated
internal object JobSettleCommandSerializer : SignatureUnionSerializer<JobSettleCommand>(
    JobSettleCommand::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("jobId", "attempt", "outcome"),
                allowed = listOf("_userId", "instrument", "jobId", "attempt", "outcome", "result"),
                fixed = listOf("outcome" to listOf(Literal.Text("completed"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("jobId", "attempt", "outcome", "error"),
                allowed = listOf("_userId", "instrument", "jobId", "attempt", "outcome", "error", "failureClass", "completedUnits", "unitCursors"),
                fixed = listOf("outcome" to listOf(Literal.Text("failed")), "failureClass" to listOf(Literal.Text("transient"), Literal.Text("deterministic"), Literal.Text("withheld"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("jobId", "attempt", "outcome"),
                allowed = listOf("_userId", "instrument", "jobId", "attempt", "outcome", "completedUnits", "unitCursors"),
                fixed = listOf("outcome" to listOf(Literal.Text("released"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            CompletedJobSettleCommand.serializer(),
            FailedJobSettleCommand.serializer(),
            ReleasedJobSettleCommand.serializer(),
        )
    },
)
