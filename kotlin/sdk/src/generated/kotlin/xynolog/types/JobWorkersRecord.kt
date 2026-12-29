// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What an account said last of its workers, as the queue stores it: with the client that said it and its number, by which a copy that comes late is told. Where the queue keeps these records is the job storage layout, definitions/tables/jobs/storage.ml. */
@Generated
@Serializable
public data class JobWorkersRecord(
    public val said: JobWorkersOfAccount,
    /** The client that says it, by an id it makes when it begins. Its numbers count from there. */
    public val client: String,
    /** Which of its client's registrations this is, counted from 1. One with a lower number than the last of that client changes nothing. */
    public val number: Long,
) {
    /** How Java makes a `JobWorkersRecord`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val said: JobWorkersOfAccount,
        private val client: String,
        private val number: Long,
    ) {
        public fun build(): JobWorkersRecord = JobWorkersRecord(said = said, client = client, number = number)
    }

    public companion object {
        /** A builder of a `JobWorkersRecord` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(said: JobWorkersOfAccount, client: String, number: Long): Builder = Builder(said, client, number)
    }
}
