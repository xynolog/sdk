// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** One knowledge base this machine knows: a local clone that is registered or has a stack recorded here, or a codespace stack recorded here. Registration, the directory, the stack and the forward are separate facts, each stated as it is. Told apart by `placement`, a KbPlacement: a local root names its clone's path, and a codespace root its repository and codespace. */
@Generated
@Serializable(with = RootSerializer::class)
public sealed interface Root

@Generated
internal object RootSerializer : SignatureUnionSerializer<Root>(
    Root::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("placement", "path", "present", "registered", "recorded"),
                allowed = listOf("placement", "path", "present", "current", "registered", "recorded", "lastUsed", "did", "siteName", "identityError", "config", "configs"),
                fixed = listOf("placement" to listOf(Literal.Text("local")), "current" to listOf(Literal.Text("cwd"), Literal.Text("xynolog-root"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("placement", "repo", "codespace", "registered"),
                allowed = listOf("placement", "repo", "codespace", "registered", "did", "siteName", "codespaceState", "forwardPort", "forwarded", "reachable"),
                fixed = listOf("placement" to listOf(Literal.Text("codespace"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LocalRoot.serializer(),
            CodespaceRoot.serializer(),
        )
    },
)
