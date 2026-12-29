// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What the holder of a `mark` job says of it once it is done: its counts, or a decline. Neither names its kind: a decline is the one with `declined`. */
@Generated
@Serializable(with = MarkJobResultSerializer::class)
public sealed interface MarkJobResult

@Generated
internal object MarkJobResultSerializer : SignatureUnionSerializer<MarkJobResult>(
    MarkJobResult::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("found"),
                allowed = listOf("found", "errors", "byCategory", "underReportedPieces", "uncheckedPieces"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("declined", "reason"),
                allowed = listOf("declined", "reason", "contentChecksum"),
                fixed = listOf("declined" to listOf(Literal.Boolean(true)), "reason" to listOf(Literal.Text("no-text-layer"), Literal.Text("encrypted"), Literal.Text("corrupt"), Literal.Text("too-large"), Literal.Text("language-not-taken"), Literal.Text("empty"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            MarkJobDone.serializer(),
            JobDeclined.serializer(),
        )
    },
)
