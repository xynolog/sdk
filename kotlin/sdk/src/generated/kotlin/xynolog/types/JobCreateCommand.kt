// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.UserId

/** Ask for a job. It is for whoever sends this. Its id comes from them, the job's resource and `key`, so an ask that is sent twice is one job. */
@Generated
@Serializable
public data class JobCreateCommand(
    /** The emitter's verified DID, injected by the gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** What tells this ask from every other of the same person for the same resource. Their client makes one for each ask, and sends the same one again when it has no answer. */
    public val key: String,
    /** The DID of the one principal who may take the job: it was asked of them by name. Absent: anybody may. */
    @get:JvmExposeBoxed
    public val askedOf: UserId? = null,
    /** What is asked for. */
    public val job: JobDescription,
) {
    /** How Java makes a `JobCreateCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val key: String,
        private val job: JobDescription,
    ) {
        private var userId: UserId? = null
        private var askedOf: UserId? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        @JvmExposeBoxed
        public fun askedOf(askedOf: UserId?): Builder = apply { this.askedOf = askedOf }

        public fun build(): JobCreateCommand = JobCreateCommand(userId = userId, key = key, askedOf = askedOf, job = job)
    }

    public companion object {
        /** A builder of a `JobCreateCommand` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(key: String, job: JobDescription): Builder = Builder(key, job)
    }
}
