// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a job is: its `jobType` and enough parameters to be well formed. A `mark` job names its resource and, in its parameters, its motivation. A `yield` job says what it yields, and names its context or its resource. */
@Generated
@Serializable(with = JobDescriptionSerializer::class)
public sealed interface JobDescription

@Generated
internal object JobDescriptionSerializer : SignatureUnionSerializer<JobDescription>(
    JobDescription::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("jobType", "resourceId", "params"),
                allowed = listOf("jobType", "resourceId", "params"),
                fixed = listOf("jobType" to listOf(Literal.Text("mark"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("jobType", "params"),
                allowed = listOf("jobType", "resourceId", "params"),
                fixed = listOf("jobType" to listOf(Literal.Text("yield"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            MarkJobDescription.serializer(),
            YieldJobDescription.serializer(),
        )
    },
)
