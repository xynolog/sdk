// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** One event of a job, as the dispatcher has the Archivist append it. */
@Generated
@Serializable(with = JobAppendEventSerializer::class)
public sealed interface JobAppendEvent

@Generated
internal object JobAppendEventSerializer : SignatureUnionSerializer<JobAppendEvent>(
    JobAppendEvent::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("type", "payload"),
                allowed = listOf("type", "payload"),
                fixed = listOf("type" to listOf(Literal.Text("job:assigned"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("type", "payload"),
                allowed = listOf("type", "payload"),
                fixed = listOf("type" to listOf(Literal.Text("job:cancel-accepted"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("type", "payload"),
                allowed = listOf("type", "payload"),
                fixed = listOf("type" to listOf(Literal.Text("job:released"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("type", "payload"),
                allowed = listOf("type", "payload"),
                fixed = listOf("type" to listOf(Literal.Text("job:completed"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("type", "payload"),
                allowed = listOf("type", "payload"),
                fixed = listOf("type" to listOf(Literal.Text("job:failed"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("type", "payload"),
                allowed = listOf("type", "payload"),
                fixed = listOf("type" to listOf(Literal.Text("job:cancelled"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            AssignedJobAppend.serializer(),
            CancelAcceptedJobAppend.serializer(),
            ReleasedJobAppend.serializer(),
            CompletedJobAppend.serializer(),
            FailedJobAppend.serializer(),
            CancelledJobAppend.serializer(),
        )
    },
)
