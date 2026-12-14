// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.KbDid

/** A different knowledge base answers at a registered address. Both dids, because neither alone says what to do: a person has to recognise which knowledge base they registered and which one answers. What the session's signals raise (definitions/tables/client/surface.ml's `sessionSignals`). */
@Generated
@Serializable
public data class KbIdentityConflict(
    /** The did the entry records. */
    @get:JvmExposeBoxed
    public val expectedDid: KbDid,
    /** The did the knowledge base that answered reported. */
    @get:JvmExposeBoxed
    public val observedDid: KbDid,
) {
    /** How Java makes a `KbIdentityConflict`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val expectedDid: KbDid,
        private val observedDid: KbDid,
    ) {
        public fun build(): KbIdentityConflict = KbIdentityConflict(expectedDid = expectedDid, observedDid = observedDid)
    }

    public companion object {
        /** A builder of a `KbIdentityConflict` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(expectedDid: KbDid, observedDid: KbDid): Builder = Builder(expectedDid, observedDid)
    }
}
