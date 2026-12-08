// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** How well an OCR engine read the pixels. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class OcrConfidence(
    /** Mean per-word confidence, 0-100. */
    public val mean: WireNumber,
    /** Words the engine was unsure of. */
    public val lowConfidenceWords: Long,
    public val totalWords: Long,
) {
    /** How Java makes a `OcrConfidence`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val mean: WireNumber,
        private val lowConfidenceWords: Long,
        private val totalWords: Long,
    ) {
        public fun build(): OcrConfidence = OcrConfidence(mean = mean, lowConfidenceWords = lowConfidenceWords, totalWords = totalWords)
    }

    public companion object {
        /** A builder of a `OcrConfidence` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(mean: WireNumber, lowConfidenceWords: Long, totalWords: Long): Builder = Builder(mean, lowConfidenceWords, totalWords)
    }
}
