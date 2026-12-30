// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** A part of a path that a table writes in braces, by its name, and what fills it. */
@Generated
@Serializable
public data class PathHole(
    /** Its name, as it is in the braces. */
    public val name: String,
    /** What fills it, in prose. */
    public val what: String,
    /** The schema of the text that fills it. */
    public val schema: JsonElement,
) {
    /** How Java makes a `PathHole`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val what: String,
        private val schema: JsonElement,
    ) {
        public fun build(): PathHole = PathHole(name = name, what = what, schema = schema)
    }

    public companion object {
        /** A builder of a `PathHole` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, what: String, schema: JsonElement): Builder = Builder(name, what, schema)
    }
}
