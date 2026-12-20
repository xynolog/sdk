// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** A model's ceilings as its engine has learned them: from the provider itself where the provider states them (WORKER-SERVICE.md: Ollama's /api/show, M2; Anthropic's Models API, M5; Google's models.get, M6; the window of Together's model list, M8), and otherwise from the model catalogue the service's document names (B4): all of an OpenAI model's (M7), and what a Together model writes. Semantics differ by provider shape: Anthropic and Google report maximum input tokens in contextTokens with a separate output ceiling in maxOutputTokens; Ollama reports the shared input+output window and mirrors it into both fields (there is no separate output ceiling), so maxOutputTokens === contextTokens signals a shared window. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class InferenceLimits(
    /** The context window in tokens. Anthropic and Google: maximum input tokens (output has its own ceiling). Ollama, OpenAI and Together: the shared input+output window. */
    public val contextTokens: Long,
    /** Maximum output tokens per generation. Equal to contextTokens when the provider has a single shared window. */
    public val maxOutputTokens: Long,
    /** Whether this engine accepts a caller-supplied sampling temperature (Anthropic: false, since under version 2026-10-21 of its API, which every request of an Anthropic engine names, the provider refuses a temperature on every model, WORKER-SERVICE.md M5; Ollama: always true, M2; Google, OpenAI and Together: what the model catalogue says, M6 to M8). Consumers treat only an explicit false as 'hide temperature controls' — absence means no claim. */
    public val acceptsTemperature: Boolean? = null,
) {
    /** How Java makes a `InferenceLimits`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val contextTokens: Long,
        private val maxOutputTokens: Long,
    ) {
        private var acceptsTemperature: Boolean? = null

        public fun acceptsTemperature(acceptsTemperature: Boolean?): Builder = apply { this.acceptsTemperature = acceptsTemperature }

        public fun build(): InferenceLimits = InferenceLimits(contextTokens = contextTokens, maxOutputTokens = maxOutputTokens, acceptsTemperature = acceptsTemperature)
    }

    public companion object {
        /** A builder of a `InferenceLimits` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(contextTokens: Long, maxOutputTokens: Long): Builder = Builder(contextTokens, maxOutputTokens)
    }
}
