// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable

/** What decides it. */
@Serializable(with = ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBySerializer::class)
public sealed interface ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy

internal object ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBySerializer : SignatureUnionSerializer<ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy>(
    ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedBy::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("member"),
                allowed = listOf("member"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("parameter"),
                allowed = listOf("parameter"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByMember.serializer(),
            ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedByByParameter.serializer(),
        )
    },
)
