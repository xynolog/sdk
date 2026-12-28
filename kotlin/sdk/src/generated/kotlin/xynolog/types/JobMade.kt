// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What was made for a job, by the record and by nobody's word. It has no discriminant of its own: the job beside it says what it makes, and the three share no member. */
@Generated
@Serializable(with = JobMadeSerializer::class)
public sealed interface JobMade

@Generated
internal object JobMadeSerializer : SignatureUnionSerializer<JobMade>(
    JobMade::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("annotations"),
                allowed = listOf("annotations"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("resourceId", "resourceName"),
                allowed = listOf("resourceId", "resourceName"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("anchoredText"),
                allowed = listOf("anchoredText"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            AnnotationsMade.serializer(),
            ResourceMade.serializer(),
            AnchoredTextMade.serializer(),
        )
    },
)
