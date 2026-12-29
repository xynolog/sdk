// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.ResourceId

/** A `yield` job, which makes what its `params` say it `yields`. One that yields an anchored text names the resource whose text it is, in `resourceId`. One that yields a resource names none: it is about the resource its context focuses on, which the Dispatcher reads from `params.context.focus`. */
@Generated
@Serializable
public data class YieldJobDescription(
    @EncodeDefault
    public val jobType: YieldJobDescriptionJobType = YieldJobDescriptionJobType.Yield,
    /** The resource whose anchored text is yielded. On a job that yields one, and on no other. */
    @get:JvmExposeBoxed
    public val resourceId: ResourceId? = null,
    public val params: YieldJobParams,
) : JobDescription {
    /** How Java makes a `YieldJobDescription`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val params: YieldJobParams,
    ) {
        private var resourceId: ResourceId? = null

        @JvmExposeBoxed
        public fun resourceId(resourceId: ResourceId?): Builder = apply { this.resourceId = resourceId }

        public fun build(): YieldJobDescription = YieldJobDescription(resourceId = resourceId, params = params)
    }

    public companion object {
        /** A builder of a `YieldJobDescription` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(params: YieldJobParams): Builder = Builder(params)
    }
}
