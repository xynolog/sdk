// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/**
 * The 406 of a read of a resource's bytes: an ErrorResponse whose `code` says why none of the resource's representations is of a media type the read's `Accept` allows, and so whether to come back.
 *
 * `not-yet` — an anchored text would do, the resource's display is of a type whose text is derived by reading it, and nobody has added a text read from its present bytes. The same read is answered once somebody has.
 *
 * `no-such-type` — the resource has nothing the read allows, and no text to wait for.
 */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class RepresentationNotAcceptable(
    /** What went wrong, in a sentence. */
    public val error: String,
    /** A machine-readable class, when the route defines one. */
    public val code: RepresentationNotAcceptableCode,
    /** What the caller can do about it, when there is something to say. */
    public val hint: String? = null,
    public val details: JsonElement? = null,
) {
    /** How Java makes a `RepresentationNotAcceptable`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val error: String,
        private val code: RepresentationNotAcceptableCode,
    ) {
        private var hint: String? = null
        private var details: JsonElement? = null

        public fun hint(hint: String?): Builder = apply { this.hint = hint }
        public fun details(details: JsonElement?): Builder = apply { this.details = details }

        public fun build(): RepresentationNotAcceptable = RepresentationNotAcceptable(error = error, code = code, hint = hint, details = details)
    }

    public companion object {
        /** A builder of a `RepresentationNotAcceptable` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(error: String, code: RepresentationNotAcceptableCode): Builder = Builder(error, code)
    }
}
