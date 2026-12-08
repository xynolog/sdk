// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class ConformanceDriverLineEmissionEmissionStatePending(
    /** Nothing to show yet. */
    @EncodeDefault
    public val status: ConformanceDriverLineEmissionEmissionStatePendingStatus = ConformanceDriverLineEmissionEmissionStatePendingStatus.Pending,
) : ConformanceDriverLineEmissionEmissionState {
    /** How Java makes a `ConformanceDriverLineEmissionEmissionStatePending`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor() {
        public fun build(): ConformanceDriverLineEmissionEmissionStatePending = ConformanceDriverLineEmissionEmissionStatePending()
    }

    public companion object {
        /** A builder of a `ConformanceDriverLineEmissionEmissionStatePending` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(): Builder = Builder()
    }
}
