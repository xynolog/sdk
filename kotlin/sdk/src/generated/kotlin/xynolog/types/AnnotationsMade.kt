// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a job made that annotates a resource. */
@Generated
@Serializable
public data class AnnotationsMade(
    /** How many annotations were added for the job and are still there. One that was there already was not added for it, so a job asked for twice makes none the second time. */
    public val annotations: Long,
) : JobMade {
    /** How Java makes a `AnnotationsMade`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val annotations: Long,
    ) {
        public fun build(): AnnotationsMade = AnnotationsMade(annotations = annotations)
    }

    public companion object {
        /** A builder of a `AnnotationsMade` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(annotations: Long): Builder = Builder(annotations)
    }
}
