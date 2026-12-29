// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** workers.remove's params. */
@Generated
@Serializable
public data class WorkersRemoveParams(
    /** The version of the control API the request is written to. */
    public val apiVersion: ApiVersion,
    /** The worker to remove: one this machine's document states. One a knowledge base defines is switched off with workers.withdraw. */
    @get:JvmExposeBoxed
    public val name: WorkerName,
) {
    /** How Java makes a `WorkersRemoveParams`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val apiVersion: ApiVersion,
        private val name: WorkerName,
    ) {
        public fun build(): WorkersRemoveParams = WorkersRemoveParams(apiVersion = apiVersion, name = name)
    }

    public companion object {
        /** A builder of a `WorkersRemoveParams` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(apiVersion: ApiVersion, name: WorkerName): Builder = Builder(apiVersion, name)
    }
}
