// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated

/** The parameters of a `yield` job that yields a resource's anchored text. The resource is the `job:create`'s own `resourceId`. Whoever holds the job reads the bytes the resource's display has when it begins, and adds the text to the resource as theirs, or a decline that says why they have none. */
@Generated
@Serializable
public data class AnchoredTextJobParams(
    @EncodeDefault
    public val yields: AnchoredTextJobParamsYields = AnchoredTextJobParamsYields.AnchoredText,
    /** The media type of the resource's display, without its parameters and in lower case: of the file the text is read from, which a worker says it reads. Where the display is of another type, nothing is added. */
    public val mediaType: DerivedTextMediaType,
    /** The checksum of the anchored text this one is to take the place of. Where the bytes the display has by then have a text that is not named here, nothing is added. Where they have none, this says nothing. */
    public val replaces: String? = null,
) : YieldJobParams,
    YieldJobRequest {
    /** How Java makes a `AnchoredTextJobParams`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val mediaType: DerivedTextMediaType,
    ) {
        private var replaces: String? = null

        public fun replaces(replaces: String?): Builder = apply { this.replaces = replaces }

        public fun build(): AnchoredTextJobParams = AnchoredTextJobParams(mediaType = mediaType, replaces = replaces)
    }

    public companion object {
        /** A builder of a `AnchoredTextJobParams` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(mediaType: DerivedTextMediaType): Builder = Builder(mediaType)
    }
}
