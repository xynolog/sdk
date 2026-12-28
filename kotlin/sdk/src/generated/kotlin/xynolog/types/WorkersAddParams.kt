// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** workers.add's params: a worker's name, and the models it is given. The launcher writes both into this machine's WorkerPool document, where a person can change them. */
@Generated
@Serializable
public data class WorkersAddParams(
    /** The version of the control API the request is written to. */
    public val apiVersion: ApiVersion,
    /** What the new worker is called. A name that a worker of this machine has, or one a knowledge base here defines, is refused. */
    @get:JvmExposeBoxed
    public val name: WorkerName,
    /** The provider of its models. */
    public val inference: RootsInitParamsInference,
    /** The model it does each job with. Absent: the one roots.init binds for the provider. */
    public val model: String? = null,
) {
    /** How Java makes a `WorkersAddParams`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val apiVersion: ApiVersion,
        private val name: WorkerName,
        private val inference: RootsInitParamsInference,
    ) {
        private var model: String? = null

        public fun model(model: String?): Builder = apply { this.model = model }

        public fun build(): WorkersAddParams = WorkersAddParams(apiVersion = apiVersion, name = name, inference = inference, model = model)
    }

    public companion object {
        /** A builder of a `WorkersAddParams` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(apiVersion: ApiVersion, name: WorkerName, inference: RootsInitParamsInference): Builder = Builder(apiVersion, name, inference)
    }
}
