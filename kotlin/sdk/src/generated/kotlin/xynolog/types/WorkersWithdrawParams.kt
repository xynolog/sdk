// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** workers.withdraw's params. */
@Generated
@Serializable
public data class WorkersWithdrawParams(
    /** The version of the control API the request is written to. */
    public val apiVersion: ApiVersion,
    /** The worker to switch off. */
    @get:JvmExposeBoxed
    public val name: WorkerName,
    public val target: LocalTarget,
) {
    /** How Java makes a `WorkersWithdrawParams`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val apiVersion: ApiVersion,
        private val name: WorkerName,
        private val target: LocalTarget,
    ) {
        public fun build(): WorkersWithdrawParams = WorkersWithdrawParams(apiVersion = apiVersion, name = name, target = target)
    }

    public companion object {
        /** A builder of a `WorkersWithdrawParams` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(apiVersion: ApiVersion, name: WorkerName, target: LocalTarget): Builder = Builder(apiVersion, name, target)
    }
}
