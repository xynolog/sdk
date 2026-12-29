// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** One engine a worker runs: a model, or the programs that read files for their text. The two share no member: an entry that states `reads` is one that reads files, and any other has a model. */
@Generated
@Serializable(with = WorkerEngineConfigSerializer::class)
public sealed interface WorkerEngineConfig

@Generated
internal object WorkerEngineConfigSerializer : SignatureUnionSerializer<WorkerEngineConfig>(
    WorkerEngineConfig::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("engine", "jobs", "baseUrl"),
                allowed = listOf("engine", "jobs", "baseUrl", "apiKeyEnv"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("reads"),
                allowed = listOf("reads"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            WorkerModelEngineConfig.serializer(),
            WorkerReaderEngineConfig.serializer(),
        )
    },
)
