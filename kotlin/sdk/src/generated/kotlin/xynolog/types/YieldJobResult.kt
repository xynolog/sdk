// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a `yield` job reports when it concludes without failing: the resource it made, what became of the anchored text it was to add, or a decline. None names its kind: each is told by what it alone carries, a decline by `declined`. */
@Generated
@Serializable(with = YieldJobResultSerializer::class)
public sealed interface YieldJobResult

@Generated
internal object YieldJobResultSerializer : SignatureUnionSerializer<YieldJobResult>(
    YieldJobResult::class,
    members = listOf(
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
            YieldJobDone.serializer(),
            AnchoredTextJobDone.serializer(),
            JobDeclined.serializer(),
        )
    },
)
