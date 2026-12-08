// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** W3C Annotation type */
@Generated
@Serializable
public enum class AnnotationType(
    /** The value as the wire spells it. */
    public val value: String,
) {
    Annotation("Annotation"),
}
