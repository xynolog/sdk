// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. */
@Generated
@Serializable
public data class ArchivistLayoutStreams(
    /** A resource's stream. */
    public val resource: ArchivistLayoutStreamsResource,
    /** The vocabulary's stream. There is one, so it is not sharded. */
    public val vocabulary: ArchivistLayoutStreamsVocabulary,
    /** A person's stream, or an agent's. */
    public val principal: ArchivistLayoutStreamsPrincipal,
) {
    /** How Java makes a `ArchivistLayoutStreams`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val resource: ArchivistLayoutStreamsResource,
        private val vocabulary: ArchivistLayoutStreamsVocabulary,
        private val principal: ArchivistLayoutStreamsPrincipal,
    ) {
        public fun build(): ArchivistLayoutStreams = ArchivistLayoutStreams(resource = resource, vocabulary = vocabulary, principal = principal)
    }

    public companion object {
        /** A builder of a `ArchivistLayoutStreams` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(resource: ArchivistLayoutStreamsResource, vocabulary: ArchivistLayoutStreamsVocabulary, principal: ArchivistLayoutStreamsPrincipal): Builder = Builder(resource, vocabulary, principal)
    }
}
