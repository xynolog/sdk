// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.UserId

/** One of the sender's workers asks for the next job it takes. What it takes is in the account's registration, and a worker that is not in it is given none. A worker that holds a job is given that one again. */
@Generated
@Serializable
public data class JobClaimCommand(
    /** The emitter's verified DID, injected by the gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    /** The worker's id, as the account registered it. */
    @get:JvmExposeBoxed
    public val worker: JobWorkerId,
) {
    /** How Java makes a `JobClaimCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val worker: JobWorkerId,
    ) {
        private var userId: UserId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        public fun build(): JobClaimCommand = JobClaimCommand(userId = userId, instrument = instrument, worker = worker)
    }

    public companion object {
        /** A builder of a `JobClaimCommand` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(worker: JobWorkerId): Builder = Builder(worker)
    }
}
