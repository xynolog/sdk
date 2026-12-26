// Generated from protocol/specs/src/archivist/openapi.json; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/service_tables.ml)

package xynolog.services

import xynolog.Generated

/** An operation of the Archivist's HTTP surface: its method, and its path, a `{name}` for each parameter, which the caller fills. */
@Generated
public enum class ArchivistRoute(
    public val method: String,
    public val path: String,
) {
    /** Liveness */
    GetHealth("GET", "/health"),

    /** Every stream of the event log, and where each stands */
    ListStreams("GET", "/events"),

    /** The events of a resource from one sequence number, a page at a time */
    GetResourceEvents("GET", "/events/resources/{resourceId}"),

    /** The events of the vocabulary from one sequence number, a page at a time */
    GetVocabularyEvents("GET", "/events/vocabulary"),

    /** The events of a principal from one sequence number, a page at a time */
    GetPrincipalEvents("GET", "/events/principals/{principalDid}"),

    /** The events of a conversation from one sequence number, a page at a time */
    GetConversationEvents("GET", "/events/conversations/{conversationId}"),

    /** Store an upload and record the resource */
    StoreResource("POST", "/resources"),

    /** A resource's bytes */
    GetResourceContent("GET", "/resources/{id}/content"),

    /** Store a file and add it to a resource */
    StoreRepresentation("POST", "/resources/{id}/representations"),

    /** A resource's linked-data description */
    GetResourceJsonLd("GET", "/resources/{id}/jsonld"),

    /** A resource's annotations */
    GetResourceAnnotations("GET", "/resources/{id}/annotations"),

    /** A resource's anchored text */
    GetResourceAnchoredText("GET", "/resources/{id}/anchored-text"),

    /** Store a resource's anchored text */
    PutResourceAnchoredText("PUT", "/resources/{id}/anchored-text"),

    /** A conversation */
    GetConversation("GET", "/conversations/{conversationId}"),

    /** Store a message and add its turn */
    StoreMessage("PUT", "/conversations/{conversationId}/turns/{turnId}"),

    /** A run of a conversation */
    GetConversationRun("GET", "/conversations/{conversationId}/runs/{runId}"),

    /** Store a text a model is given */
    StoreGivenText("POST", "/given-texts"),

    /** The anchored-text store's keys */
    ListAnchoredTextEntries("GET", "/anchored-text/entries"),

    /** The anchored-text entry stored for a resource's content */
    GetStoredResourceAnchoredText("GET", "/resources/{id}/anchored-text/stored"),

    /** State the anchored-text store's stamp */
    PutAnchoredTextStamp("PUT", "/anchored-text/stamp"),
}

/** How long a caller waits for the Archivist. */
@Generated
public object ArchivistWaits {
    /** `connectSeconds`: How long the Archivist is given to take a connection. */
    public const val CONNECT_SECONDS: Long = 5

    /** `readSeconds`: How long the Archivist is given for each part of an answer: for the answer to begin once its request is sent whole, and for each next part. No bound is put on a whole answer. */
    public const val READ_SECONDS: Long = 20
}
