// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.UserId

/** The workers one account runs, as it said last. It says what the account takes, and not that it is there now. */
@Generated
@Serializable
public data class JobWorkersOfAccount(
    /** The account's DID, which holds what its workers claim. */
    @get:JvmExposeBoxed
    public val account: UserId,
    /** When it said so, as an ISO 8601 timestamp. */
    public val registeredAt: String,
    public val workers: kotlin.collections.List<JobWorker>,
) {
    /** How Java makes a `JobWorkersOfAccount`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val account: UserId,
        private val registeredAt: String,
        private val workers: kotlin.collections.List<JobWorker>,
    ) {
        public fun build(): JobWorkersOfAccount = JobWorkersOfAccount(account = account, registeredAt = registeredAt, workers = workers)
    }

    public companion object {
        /** A builder of a `JobWorkersOfAccount` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(account: UserId, registeredAt: String, workers: kotlin.collections.List<JobWorker>): Builder = Builder(account, registeredAt, workers)
    }
}
