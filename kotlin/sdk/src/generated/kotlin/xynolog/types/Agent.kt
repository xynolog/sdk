// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** Who did something, or asked for it: a Web Annotation / W3C PROV Agent, identified by its DID and nothing else. Discriminated by @type: Person or Software (named member schemas: AgentPerson, AgentSoftware). The two are peers, and are described alike. What an agent used is no part of who it is: an act says that in its `instrument`. */
@Generated
@Serializable(with = AgentSerializer::class)
public sealed interface Agent : OneOrMoreAgents

@Generated
internal object AgentSerializer : SignatureUnionSerializer<Agent>(
    Agent::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("@type", "@id"),
                allowed = listOf("@type", "@id", "name"),
                fixed = listOf("@type" to listOf(Literal.Text("Person"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("@type", "@id"),
                allowed = listOf("@type", "@id", "name"),
                fixed = listOf("@type" to listOf(Literal.Text("Software"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            AgentPerson.serializer(),
            AgentSoftware.serializer(),
        )
    },
)
