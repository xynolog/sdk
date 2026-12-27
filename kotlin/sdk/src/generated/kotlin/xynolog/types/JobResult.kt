// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a job reports when it concludes without failing: a `mark` job's counts, the resource a `yield` job made or what became of the anchored text it was to add, or a decline from any. A result has no discriminant of its own: the job description beside it says which job it answers, and the four share no member, so each is told from the others by what it alone carries. */
@Generated
@Serializable(with = JobResultSerializer::class)
public sealed interface JobResult : JobStoredResult

@Generated
internal object JobResultSerializer : SignatureUnionSerializer<JobResult>(
    JobResult::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("found", "persisted"),
                allowed = listOf("found", "persisted", "errors", "byCategory", "underReportedPieces", "uncheckedPieces"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("resourceId", "resourceName", "truncated", "citations", "citationsDropped"),
                allowed = listOf("resourceId", "resourceName", "truncated", "citations", "citationsDropped"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("anchoredText"),
                allowed = listOf("anchoredText", "contentChecksum"),
                fixed = listOf("anchoredText" to listOf(Literal.Text("added"), Literal.Text("other-media-type"), Literal.Text("already-there"), Literal.Text("content-unrecorded"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("declined", "reason"),
                allowed = listOf("declined", "reason", "contentChecksum"),
                fixed = listOf("declined" to listOf(Literal.Boolean(true)), "reason" to listOf(Literal.Text("no-text-layer"), Literal.Text("encrypted"), Literal.Text("corrupt"), Literal.Text("too-large"), Literal.Text("empty"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            MarkJobDone.serializer(),
            YieldJobDone.serializer(),
            AnchoredTextJobDone.serializer(),
            JobDeclined.serializer(),
        )
    },
)
