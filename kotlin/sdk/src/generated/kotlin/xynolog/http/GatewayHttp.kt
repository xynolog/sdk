// Generated from protocol/specs/src/openapi.json and its paths; do not edit.
// Regenerate: make generate (codegen/lib/gateway_http/kotlin.ml)

package xynolog.http

import xynolog.types.ClientSecretFormGrantType
import xynolog.types.GivenTextKind

/** An operation of the gateway: its method, its path, a `{name}` for each parameter, which the caller fills, and whether it is asked with an `Idempotency-Key`. */
internal data class GatewayRoute(val method: String, val path: String, val keyed: Boolean)

/** `getHealth`. */
internal val GET_HEALTH = GatewayRoute(method = "GET", path = "/api/health", keyed = false)

/** `getHealthAtRoot`. */
internal val GET_HEALTH_AT_ROOT = GatewayRoute(method = "GET", path = "/", keyed = false)

/** `getOpenApiDocument`. */
internal val GET_OPEN_API_DOCUMENT = GatewayRoute(method = "GET", path = "/api/openapi.json", keyed = false)

/** `getProtectedResourceMetadata`. */
internal val GET_PROTECTED_RESOURCE_METADATA = GatewayRoute(method = "GET", path = "/.well-known/oauth-protected-resource", keyed = false)

/** `createMediaToken`. */
internal val CREATE_MEDIA_TOKEN = GatewayRoute(method = "POST", path = "/api/tokens/media", keyed = false)

/** `getCurrentUser`. */
internal val GET_CURRENT_USER = GatewayRoute(method = "GET", path = "/api/users/me", keyed = false)

/** `getStatus`. */
internal val GET_STATUS = GatewayRoute(method = "GET", path = "/api/status", keyed = false)

/** `subscribeToBus`. */
internal val SUBSCRIBE_TO_BUS = GatewayRoute(method = "POST", path = "/bus/subscribe", keyed = false)

/** `emitOnBus`. */
internal val EMIT_ON_BUS = GatewayRoute(method = "POST", path = "/bus/emit", keyed = true)

/** `uploadResource`. */
internal val UPLOAD_RESOURCE = GatewayRoute(method = "POST", path = "/resources", keyed = true)

/** `getResourceRepresentation`. */
internal val GET_RESOURCE_REPRESENTATION = GatewayRoute(method = "GET", path = "/resources/{id}", keyed = false)

/** `getResourceRepresentationAsLdJson`. */
internal val GET_RESOURCE_REPRESENTATION_AS_LD_JSON = GatewayRoute(method = "GET", path = "/resources/{id}", keyed = false)

/** `uploadRepresentation`. */
internal val UPLOAD_REPRESENTATION = GatewayRoute(method = "POST", path = "/resources/{id}/representations", keyed = true)

/** `getResourceAnnotations`. */
internal val GET_RESOURCE_ANNOTATIONS = GatewayRoute(method = "GET", path = "/resources/{id}/annotations", keyed = false)

/** `getResourceRepresentationWithMediaToken`. */
internal val GET_RESOURCE_REPRESENTATION_WITH_MEDIA_TOKEN = GatewayRoute(method = "GET", path = "/api/resources/{id}", keyed = false)

/** `getResourceRepresentationWithMediaTokenAsLdJson`. */
internal val GET_RESOURCE_REPRESENTATION_WITH_MEDIA_TOKEN_AS_LD_JSON = GatewayRoute(method = "GET", path = "/api/resources/{id}", keyed = false)

/** `getConversation`. */
internal val GET_CONVERSATION = GatewayRoute(method = "GET", path = "/conversations/{conversationId}", keyed = false)

/** `uploadMessage`. */
internal val UPLOAD_MESSAGE = GatewayRoute(method = "PUT", path = "/conversations/{conversationId}/turns/{turnId}", keyed = false)

/** `getConversationRun`. */
internal val GET_CONVERSATION_RUN = GatewayRoute(method = "GET", path = "/conversations/{conversationId}/runs/{runId}", keyed = false)

/** `uploadGivenText`. */
internal val UPLOAD_GIVEN_TEXT = GatewayRoute(method = "POST", path = "/given-texts", keyed = false)

internal const val GET_HEALTH_ANSWERS = "application/json"
internal const val GET_HEALTH_AT_ROOT_ANSWERS = "application/json"
internal const val GET_OPEN_API_DOCUMENT_ANSWERS = "application/json"
internal const val GET_PROTECTED_RESOURCE_METADATA_ANSWERS = "application/json"
internal const val CREATE_MEDIA_TOKEN_SENDS = "application/json"
internal const val CREATE_MEDIA_TOKEN_ANSWERS = "application/json"
internal const val GET_CURRENT_USER_ANSWERS = "application/json"
internal const val GET_STATUS_ANSWERS = "application/json"
internal const val SUBSCRIBE_TO_BUS_SENDS = "application/json"
internal const val SUBSCRIBE_TO_BUS_ANSWERS = "text/event-stream"
internal const val EMIT_ON_BUS_SENDS = "application/json"
internal const val EMIT_ON_BUS_ANSWERS = "application/json"
internal const val UPLOAD_RESOURCE_SENDS = "multipart/form-data"
internal const val UPLOAD_RESOURCE_ANSWERS = "application/json"
internal const val GET_RESOURCE_REPRESENTATION_ANSWERS = "*/*"
internal const val GET_RESOURCE_REPRESENTATION_AS_LD_JSON_ANSWERS = "application/ld+json"
internal const val UPLOAD_REPRESENTATION_SENDS = "multipart/form-data"
internal const val UPLOAD_REPRESENTATION_ANSWERS = "application/json"
internal const val GET_RESOURCE_ANNOTATIONS_ANSWERS = "application/json"
internal const val GET_RESOURCE_REPRESENTATION_WITH_MEDIA_TOKEN_ANSWERS = "*/*"
internal const val GET_RESOURCE_REPRESENTATION_WITH_MEDIA_TOKEN_AS_LD_JSON_ANSWERS = "application/ld+json"
internal const val GET_CONVERSATION_ANSWERS = "application/json"
internal const val UPLOAD_MESSAGE_SENDS = "multipart/form-data"
internal const val UPLOAD_MESSAGE_ANSWERS = "application/json"
internal const val GET_CONVERSATION_RUN_ANSWERS = "application/json"
internal const val UPLOAD_GIVEN_TEXT_SENDS = "multipart/form-data"
internal const val UPLOAD_GIVEN_TEXT_ANSWERS = "application/json"

internal const val REQUEST_HEADER_IDEMPOTENCY_KEY = "Idempotency-Key"
internal const val REQUEST_HEADER_IF_RANGE = "If-Range"
internal const val REQUEST_HEADER_RANGE = "Range"
internal const val REQUEST_HEADER_TRACEPARENT = "traceparent"
internal const val REQUEST_HEADER_TRACESTATE = "tracestate"
internal const val RESPONSE_HEADER_ACCEPT_RANGES = "Accept-Ranges"
internal const val RESPONSE_HEADER_CACHE_CONTROL = "Cache-Control"
internal const val RESPONSE_HEADER_CONTENT_LENGTH = "Content-Length"
internal const val RESPONSE_HEADER_CONTENT_LOCATION = "Content-Location"
internal const val RESPONSE_HEADER_CONTENT_RANGE = "Content-Range"
internal const val RESPONSE_HEADER_RETRY_AFTER = "Retry-After"
internal const val RESPONSE_HEADER_VARY = "Vary"
internal const val RESPONSE_HEADER_WWW_AUTHENTICATE = "WWW-Authenticate"

internal const val QUERY_CHECKSUM = "checksum"
internal const val QUERY_MEDIA_TOKEN = "token"

/** A member of a `ResourceUpload`, in the schema's order. */
internal enum class ResourceUploadField(val wire: String, val required: Boolean) {
    Name("name", true),
    File("file", true),
    Representation("representation", false),
    RepresentationFields("representationFields", false),
    Format("format", true),
    StorageUri("storageUri", true),
    Language("language", false),
    EntityTypes("entityTypes", false),
    SourceAnnotationId("sourceAnnotationId", false),
    SourceResourceId("sourceResourceId", false),
    GenerationPrompt("generationPrompt", false),
    OriginatedFrom("originatedFrom", false),
    Instrument("instrument", false),
    JobId("jobId", false),
    Attempt("attempt", false),
    IsDraft("isDraft", false),
    CloneToken("cloneToken", false),
    ArchiveOriginal("archiveOriginal", false),
}

/** A member of a `RepresentationUpload`, in the schema's order. */
internal enum class RepresentationUploadField(val wire: String, val required: Boolean) {
    Format("format", true),
    Rel("rel", true),
    StorageUri("storageUri", true),
    Language("language", false),
    Instrument("instrument", false),
    File("file", true),
}

/** A member of a `AnchoredTextUpload`, in the schema's order. */
internal enum class AnchoredTextUploadField(val wire: String, val required: Boolean) {
    Format("format", true),
    Rel("rel", true),
    ContentChecksum("contentChecksum", true),
    Replaces("replaces", false),
    JobId("jobId", false),
    Attempt("attempt", false),
    Language("language", false),
    Instrument("instrument", false),
    File("file", true),
}

/** A member of a `MessageUpload`, in the schema's order. */
internal enum class MessageUploadField(val wire: String, val required: Boolean) {
    Name("name", true),
    File("file", true),
    Format("format", true),
    PriorTurnId("priorTurnId", false),
    RunId("runId", false),
    Instrument("instrument", false),
}

/** A member of a `GivenTextUpload`, in the schema's order. */
internal enum class GivenTextUploadField(val wire: String, val required: Boolean) {
    MadeAs("madeAs", true),
    File("file", true),
}

internal const val BUS_FRAME_CHANNEL = "channel"
internal const val BUS_FRAME_CORRELATION_ID = "correlationId"
internal const val BUS_FRAME_PAYLOAD = "payload"
internal const val BUS_FRAME_SCOPE = "scope"

/** The form a service account posts with a client secret, each member by its name, in the schema's order. */
internal fun clientSecretForm(clientId: String, clientSecret: String): List<Pair<String, String>> = listOf("grant_type" to ClientSecretFormGrantType.ClientCredentials.value, "client_id" to clientId, "client_secret" to clientSecret)

/** The media type a text a model is given is sent as, by which text it is: what the knowledge base keeps it as. */
internal fun givenTextFormat(madeAs: GivenTextKind): String = when (madeAs) {
    GivenTextKind.Instructions -> "text/plain"
    GivenTextKind.ToolDefinitions -> "application/json"
}
