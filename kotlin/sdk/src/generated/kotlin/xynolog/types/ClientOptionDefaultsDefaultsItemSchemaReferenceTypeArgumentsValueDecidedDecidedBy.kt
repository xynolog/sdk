// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What decides it. */
@Generated
@Serializable(with = ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBySerializer::class)
public sealed interface ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy

@Generated
internal object ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBySerializer : SignatureUnionSerializer<ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy>(
    ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedBy::class,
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
            ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByMember.serializer(),
            ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecidedDecidedByByParameter.serializer(),
        )
    },
)
