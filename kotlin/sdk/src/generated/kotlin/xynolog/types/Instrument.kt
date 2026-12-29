// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** One thing an act was done with: a model, a text extractor, an application, a pen. It is what the one who acted says, recorded as theirs and not checked. Who acted is never said here: that is the event's `userId`, which the gateway verified. */
@Generated
@Serializable
public data class Instrument(
    /** What the thing is called. A model's is the identifier its provider gives it (e.g. gemma2:27b, claude-sonnet-5). At most 256 code points. */
    public val name: String,
    /** Who serves the thing, where somebody does (e.g. ollama, anthropic). At most 256 code points. */
    public val provider: String? = null,
    /** Which version of the thing it was. At most 256 code points. */
    public val version: String? = null,
    /** How the thing was set (e.g. temperature, maxTokens): at most 64 settings, by names of the writer's choosing of at most 64 code points, each a number, true or false, or a text of at most 256 code points. A name a credential goes by is refused; a credential under any other name is recorded as any setting is. */
    public val settings: kotlin.collections.Map<String, InstrumentSettingsValue>? = null,
) {
    /** How Java makes a `Instrument`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
    ) {
        private var provider: String? = null
        private var version: String? = null
        private var settings: kotlin.collections.Map<String, InstrumentSettingsValue>? = null

        public fun provider(provider: String?): Builder = apply { this.provider = provider }
        public fun version(version: String?): Builder = apply { this.version = version }
        public fun settings(settings: kotlin.collections.Map<String, InstrumentSettingsValue>?): Builder = apply { this.settings = settings }

        public fun build(): Instrument = Instrument(name = name, provider = provider, version = version, settings = settings)
    }

    public companion object {
        /** A builder of a `Instrument` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String): Builder = Builder(name)
    }
}
