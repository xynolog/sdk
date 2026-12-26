// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What refers to a resource from elsewhere: an annotation, or a conversation. Tell them apart by `kind`. */
@Generated
@Serializable(with = IncomingReferenceSerializer::class)
public sealed interface IncomingReference

@Generated
internal object IncomingReferenceSerializer : SignatureUnionSerializer<IncomingReference>(
    IncomingReference::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "id", "target"),
                allowed = null,
                fixed = listOf("kind" to listOf(Literal.Text("annotation"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "conversationId"),
                allowed = null,
                fixed = listOf("kind" to listOf(Literal.Text("conversation"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            AnnotationReference.serializer(),
            ConversationReference.serializer(),
        )
    },
)
