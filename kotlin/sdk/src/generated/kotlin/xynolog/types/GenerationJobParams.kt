// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** The parameters of a `yield` job that yields a resource: what it is asked to make (GenerationJobRequest) and the gathered context it is made from. The job's resource is derived from `context.focus` by the dispatcher (resource focus → focus.resource; annotation focus → focus.sourceResource, with the worker binding to focus.annotation), and the dispatcher refuses a parameter this schema does not name. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class GenerationJobParams(
    /** What the job yields: a resource. A job that yields a resource's anchored text takes other parameters. */
    @EncodeDefault
    public val yields: GenerationJobRequestYields = GenerationJobRequestYields.Resource,
    /** Title of the generated resource. Not empty: the gateway refuses a `job:create` whose title is. */
    public val title: String,
    /** Storage URI for the generated resource's content — AUTHORITATIVE: the worker writes exactly here and never derives a location from the title. Not empty, and there is no fallback: the gateway refuses a `job:create` whose storageUri is. No part of its path begins with a `.`, unless it is `.` alone. No other file is there, and no resource holds one there, by whatever name of the place, though the file be gone. The Archivist refuses the content otherwise, once it is made. */
    public val storageUri: String,
    /** Refining instruction, composed with `task` (task = what, prompt = how). */
    public val prompt: String? = null,
    /** Entity-type tags to stamp on the synthesized resource. Used both as a prompt bias for the generation worker and as the `entityTypes` set on the resulting resource. */
    public val entityTypes: kotlin.collections.List<String>? = null,
    /** Annotation/resource body locale — language the generated resource is written in (typically the user's UI locale). BCP-47. */
    public val language: String? = null,
    /** Source-resource locale — language of the resource being referenced, used in the prompt so the LLM understands embedded source-context snippets when source ≠ target language. BCP-47. */
    public val sourceLanguage: String? = null,
    /** Sampling temperature for the generation, sent where the engine's provider takes one (WORKER-SERVICE.md Y2). An Anthropic engine sends none, whatever the job says (D20). */
    public val temperature: WireNumber? = null,
    /** Output token budget forwarded to the model. Length never determines structure. */
    public val maxTokens: Long? = null,
    /** Requested media type of the generated resource's content. Default `text/markdown` at the worker, which validates it against its supported output set and FAILS the job for anything it can't write — not a silent fallback. */
    public val outputMediaType: SupportedMediaType? = null,
    /** What the model is asked to produce — the prompt's framing verb. The examples are the values the worker has tested framings for, the `tasks` of definitions/tables/worker/generation_choices.ml; any other string is used VERBATIM as the framing instruction (loud degrade: the worker warns, never silently falls back). Unset ⇒ 'resource'. */
    public val task: String? = null,
    /** How the output is internally segmented — shape for text-bearing media, subordinate to `outputMediaType` (never its peer). The examples are the values the worker has directives of its own for, the `structures` of definitions/tables/worker/generation_choices.ml; any other string becomes a freeform "organize as: …" directive (loud degrade). Unset ⇒ NO structure directive at all — the task framing and the model determine shape. */
    public val structure: String? = null,
    /** Ask the model to cite its sources, by the ids the gathered context labels its passages with. The model wraps the words a source supports as `[[<id>: <claim>]]`, the ids of several sources separated by commas; a bare `[[<id>]]` is replaced by the source's name. The worker checks every id against the gathered context (an id it did not show is dropped, with a warning), takes every token out of the stored content, and mints a W3C linking annotation on the new resource over exactly the words each token cites. */
    public val cite: Boolean? = null,
    /** The gathered context that grounds the generation. Its `focus` names the anchor: the DISPATCHER derives the job's resourceId from it (resource focus → focus.resource; annotation focus → focus.sourceResource, with the worker auto-binding to focus.annotation) and REJECTS a caller-supplied id — the context is authoritative. Under `cite`, the ids its embedding carries are the only valid citation targets. */
    public val context: GatheredContext,
) : YieldJobParams {
    /** How Java makes a `GenerationJobParams`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val title: String,
        private val storageUri: String,
        private val context: GatheredContext,
    ) {
        private var prompt: String? = null
        private var entityTypes: kotlin.collections.List<String>? = null
        private var language: String? = null
        private var sourceLanguage: String? = null
        private var temperature: Double? = null
        private var maxTokens: Long? = null
        private var outputMediaType: SupportedMediaType? = null
        private var task: String? = null
        private var structure: String? = null
        private var cite: Boolean? = null

        public fun prompt(prompt: String?): Builder = apply { this.prompt = prompt }
        public fun entityTypes(entityTypes: kotlin.collections.List<String>?): Builder = apply { this.entityTypes = entityTypes }
        public fun language(language: String?): Builder = apply { this.language = language }
        public fun sourceLanguage(sourceLanguage: String?): Builder = apply { this.sourceLanguage = sourceLanguage }
        public fun temperature(temperature: Double?): Builder = apply { this.temperature = temperature }
        public fun maxTokens(maxTokens: Long?): Builder = apply { this.maxTokens = maxTokens }
        public fun outputMediaType(outputMediaType: SupportedMediaType?): Builder = apply { this.outputMediaType = outputMediaType }
        public fun task(task: String?): Builder = apply { this.task = task }
        public fun structure(structure: String?): Builder = apply { this.structure = structure }
        public fun cite(cite: Boolean?): Builder = apply { this.cite = cite }

        public fun build(): GenerationJobParams = GenerationJobParams(title = title, storageUri = storageUri, prompt = prompt, entityTypes = entityTypes, language = language, sourceLanguage = sourceLanguage, temperature = temperature, maxTokens = maxTokens, outputMediaType = outputMediaType, task = task, structure = structure, cite = cite, context = context)
    }

    public companion object {
        /** A builder of a `GenerationJobParams` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(title: String, storageUri: String, context: GatheredContext): Builder = Builder(title, storageUri, context)
    }
}
