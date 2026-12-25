// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** A software peer, the Software branch of Agent: an agent, which is an account as a person is. It is who it is, and nothing else: the model it ran, and how that was set, are its act's `instrument`. Its `name` is no part of what the knowledge base writes: what its issuer calls it is its profile, and readers fill it in, as they do a person's. */
@Generated
@Serializable
public data class AgentSoftware(
    @SerialName("@type")
    @EncodeDefault
    public val type: AgentSoftwareType = AgentSoftwareType.Software,
    /** The agent's DID: did:web:<domain>:agents:<subject>, its account at the knowledge base's issuer */
    @SerialName("@id")
    public val id: String,
    /** What the agent is called. ABSENT until resolved: filled in from its profile when a record is read, as a Person's name is. Absent also where its issuer has given it no name. Not parsed. */
    public val name: String? = null,
) : Agent {
    /** How Java makes a `AgentSoftware`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val id: String,
    ) {
        private var name: String? = null

        public fun name(name: String?): Builder = apply { this.name = name }

        public fun build(): AgentSoftware = AgentSoftware(id = id, name = name)
    }

    public companion object {
        /** A builder of a `AgentSoftware` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(id: String): Builder = Builder(id)
    }
}
