// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.UserId

/** An account says which workers it runs, all of them, in place of what it said last. It is answered with the jobs they hold. */
@Generated
@Serializable
public data class JobRegisterWorkersCommand(
    /** The emitter's verified DID, injected by the gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** The client that says it, by an id it makes when it begins. Its numbers count from there. */
    public val client: String,
    /** Which of its client's registrations this is, counted from 1. One with a lower number than the last of that client changes nothing. */
    public val number: Long,
    /** Every worker of the account. None: it runs none any more. */
    public val workers: kotlin.collections.List<JobWorker>,
) {
    /** How Java makes a `JobRegisterWorkersCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val client: String,
        private val number: Long,
        private val workers: kotlin.collections.List<JobWorker>,
    ) {
        private var userId: UserId? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun build(): JobRegisterWorkersCommand = JobRegisterWorkersCommand(userId = userId, client = client, number = number, workers = workers)
    }

    public companion object {
        /** A builder of a `JobRegisterWorkersCommand` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(client: String, number: Long, workers: kotlin.collections.List<JobWorker>): Builder = Builder(client, number, workers)
    }
}
