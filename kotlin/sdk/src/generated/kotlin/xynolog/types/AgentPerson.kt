// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** A human participant, the Person branch of Agent: who they are, and nothing else. */
@Generated
@Serializable
public data class AgentPerson(
    @SerialName("@type")
    @EncodeDefault
    public val type: AgentPersonType = AgentPersonType.Person,
    /** DID-shaped identifier (e.g. did:web:host:users:email%40host) */
    @SerialName("@id")
    public val id: String,
    /** Display name. ABSENT until resolved: a Person is identified by `@id` and nothing else, and what they are called is recorded once per change on the knowledge base's own log and filled in when a record is read. An artifact therefore never freezes a name, which is what lets a correction reach every artifact its subject ever wrote. Absent also means genuinely unknown — a DID this knowledge base has no profile for. */
    public val name: String? = null,
) : Agent {
    /** How Java makes a `AgentPerson`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val id: String,
    ) {
        private var name: String? = null

        public fun name(name: String?): Builder = apply { this.name = name }

        public fun build(): AgentPerson = AgentPerson(id = id, name = name)
    }

    public companion object {
        /** A builder of a `AgentPerson` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(id: String): Builder = Builder(id)
    }
}
