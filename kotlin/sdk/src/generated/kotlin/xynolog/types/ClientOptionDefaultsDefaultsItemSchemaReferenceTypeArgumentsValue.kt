// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable(with = ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueSerializer::class)
public sealed interface ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue

@Generated
internal object ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueSerializer : SignatureUnionSerializer<ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue>(
    ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValue::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("typeParameter"),
                allowed = listOf("typeParameter"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("decided"),
                allowed = listOf("decided"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueTypeParameter.serializer(),
            ClientOptionDefaultsDefaultsItemSchemaReferenceTypeArgumentsValueDecided.serializer(),
        )
    },
)
