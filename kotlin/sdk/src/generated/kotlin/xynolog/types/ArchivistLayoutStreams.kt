// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. */
@Generated
@Serializable
public data class ArchivistLayoutStreams(
    /** A resource's stream. Its directory also holds the resource's anchored texts, each named by the content it was read from, which is no event file's name. */
    public val resource: ArchivistLayoutStreamsResource,
    /** The vocabulary's stream. There is one, so it is not sharded. */
    public val vocabulary: ArchivistLayoutStreamsVocabulary,
    /** A person's stream, or an agent's. */
    public val principal: ArchivistLayoutStreamsPrincipal,
    /** A conversation's stream. Its directory also holds the files of the conversation's messages, each named by its resource's id, which is no event file's name. */
    public val conversation: ArchivistLayoutStreamsConversation,
) {
    /** How Java makes a `ArchivistLayoutStreams`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val resource: ArchivistLayoutStreamsResource,
        private val vocabulary: ArchivistLayoutStreamsVocabulary,
        private val principal: ArchivistLayoutStreamsPrincipal,
        private val conversation: ArchivistLayoutStreamsConversation,
    ) {
        public fun build(): ArchivistLayoutStreams = ArchivistLayoutStreams(resource = resource, vocabulary = vocabulary, principal = principal, conversation = conversation)
    }

    public companion object {
        /** A builder of a `ArchivistLayoutStreams` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(resource: ArchivistLayoutStreamsResource, vocabulary: ArchivistLayoutStreamsVocabulary, principal: ArchivistLayoutStreamsPrincipal, conversation: ArchivistLayoutStreamsConversation): Builder = Builder(resource, vocabulary, principal, conversation)
    }
}
