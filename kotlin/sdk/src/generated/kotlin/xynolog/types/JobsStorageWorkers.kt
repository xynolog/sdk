// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The KV bucket that keeps what each account said last of its workers, keyed by the SHA-256 of the account's DID. */
@Generated
@Serializable
public data class JobsStorageWorkers(
    public val name: String,
    /** The component schema each of the bucket's values is. */
    public val record: String,
) {
    /** How Java makes a `JobsStorageWorkers`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val record: String,
    ) {
        public fun build(): JobsStorageWorkers = JobsStorageWorkers(name = name, record = record)
    }

    public companion object {
        /** A builder of a `JobsStorageWorkers` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, record: String): Builder = Builder(name, record)
    }
}
