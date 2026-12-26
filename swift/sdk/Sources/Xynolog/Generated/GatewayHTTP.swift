// Generated from protocol/specs/src/openapi.json and its paths; do not edit.
// Regenerate: make generate (codegen/lib/gateway_http/swift.ml)
import Foundation

/// An operation of the gateway: its method, its path, a `{name}` for each parameter, which the
/// caller fills, and whether it is asked with an `Idempotency-Key`.
public struct GatewayRoute: Sendable {
  public let method: String
  public let path: String
  public let keyed: Bool
  /// `getHealth`.
  public static let getHealth = GatewayRoute(method: "GET", path: "/api/health", keyed: false)
  /// `getHealthAtRoot`.
  public static let getHealthAtRoot = GatewayRoute(method: "GET", path: "/", keyed: false)
  /// `getOpenApiDocument`.
  public static let getOpenApiDocument = GatewayRoute(
    method: "GET", path: "/api/openapi.json", keyed: false)
  /// `getProtectedResourceMetadata`.
  public static let getProtectedResourceMetadata = GatewayRoute(
    method: "GET", path: "/.well-known/oauth-protected-resource", keyed: false)
  /// `createMediaToken`.
  public static let createMediaToken = GatewayRoute(
    method: "POST", path: "/api/tokens/media", keyed: false)
  /// `getCurrentUser`.
  public static let getCurrentUser = GatewayRoute(
    method: "GET", path: "/api/users/me", keyed: false)
  /// `getStatus`.
  public static let getStatus = GatewayRoute(method: "GET", path: "/api/status", keyed: false)
  /// `subscribeToBus`.
  public static let subscribeToBus = GatewayRoute(
    method: "POST", path: "/bus/subscribe", keyed: false)
  /// `emitOnBus`.
  public static let emitOnBus = GatewayRoute(method: "POST", path: "/bus/emit", keyed: true)
  /// `uploadResource`.
  public static let uploadResource = GatewayRoute(method: "POST", path: "/resources", keyed: true)
  /// `getResourceRepresentation`.
  public static let getResourceRepresentation = GatewayRoute(
    method: "GET", path: "/resources/{id}", keyed: false)
  /// `uploadRepresentation`.
  public static let uploadRepresentation = GatewayRoute(
    method: "POST", path: "/resources/{id}/representations", keyed: true)
  /// `getResourceJsonLd`.
  public static let getResourceJsonLd = GatewayRoute(
    method: "GET", path: "/resources/{id}/jsonld", keyed: false)
  /// `getResourceAnnotations`.
  public static let getResourceAnnotations = GatewayRoute(
    method: "GET", path: "/resources/{id}/annotations", keyed: false)
  /// `getResourceAnchoredText`.
  public static let getResourceAnchoredText = GatewayRoute(
    method: "GET", path: "/resources/{id}/anchored-text", keyed: false)
  /// `getResourceRepresentationWithMediaToken`.
  public static let getResourceRepresentationWithMediaToken = GatewayRoute(
    method: "GET", path: "/api/resources/{id}", keyed: false)
  /// `getConversation`.
  public static let getConversation = GatewayRoute(
    method: "GET", path: "/conversations/{conversationId}", keyed: false)
  /// `uploadMessage`.
  public static let uploadMessage = GatewayRoute(
    method: "PUT", path: "/conversations/{conversationId}/turns/{turnId}", keyed: false)
  /// `getConversationRun`.
  public static let getConversationRun = GatewayRoute(
    method: "GET", path: "/conversations/{conversationId}/runs/{runId}", keyed: false)
  /// `uploadGivenText`.
  public static let uploadGivenText = GatewayRoute(
    method: "POST", path: "/given-texts", keyed: false)
}

/// An operation of the archivist: its method, and its path, a `{name}` for each parameter, which
/// the caller fills.
public struct ArchivistRoute: Sendable {
  public let method: String
  public let path: String
  /// `getHealth`.
  public static let getHealth = ArchivistRoute(method: "GET", path: "/health")
  /// `listStreams`.
  public static let listStreams = ArchivistRoute(method: "GET", path: "/events")
  /// `getResourceEvents`.
  public static let getResourceEvents = ArchivistRoute(
    method: "GET", path: "/events/resources/{resourceId}")
  /// `getVocabularyEvents`.
  public static let getVocabularyEvents = ArchivistRoute(method: "GET", path: "/events/vocabulary")
  /// `getPrincipalEvents`.
  public static let getPrincipalEvents = ArchivistRoute(
    method: "GET", path: "/events/principals/{principalDid}")
  /// `getConversationEvents`.
  public static let getConversationEvents = ArchivistRoute(
    method: "GET", path: "/events/conversations/{conversationId}")
  /// `storeResource`.
  public static let storeResource = ArchivistRoute(method: "POST", path: "/resources")
  /// `getResourceContent`.
  public static let getResourceContent = ArchivistRoute(
    method: "GET", path: "/resources/{id}/content")
  /// `storeRepresentation`.
  public static let storeRepresentation = ArchivistRoute(
    method: "POST", path: "/resources/{id}/representations")
  /// `getResourceJsonLd`.
  public static let getResourceJsonLd = ArchivistRoute(
    method: "GET", path: "/resources/{id}/jsonld")
  /// `getResourceAnnotations`.
  public static let getResourceAnnotations = ArchivistRoute(
    method: "GET", path: "/resources/{id}/annotations")
  /// `getResourceAnchoredText`.
  public static let getResourceAnchoredText = ArchivistRoute(
    method: "GET", path: "/resources/{id}/anchored-text")
  /// `putResourceAnchoredText`.
  public static let putResourceAnchoredText = ArchivistRoute(
    method: "PUT", path: "/resources/{id}/anchored-text")
  /// `getConversation`.
  public static let getConversation = ArchivistRoute(
    method: "GET", path: "/conversations/{conversationId}")
  /// `storeMessage`.
  public static let storeMessage = ArchivistRoute(
    method: "PUT", path: "/conversations/{conversationId}/turns/{turnId}")
  /// `getConversationRun`.
  public static let getConversationRun = ArchivistRoute(
    method: "GET", path: "/conversations/{conversationId}/runs/{runId}")
  /// `storeGivenText`.
  public static let storeGivenText = ArchivistRoute(method: "POST", path: "/given-texts")
  /// `listAnchoredTextEntries`.
  public static let listAnchoredTextEntries = ArchivistRoute(
    method: "GET", path: "/anchored-text/entries")
  /// `getStoredResourceAnchoredText`.
  public static let getStoredResourceAnchoredText = ArchivistRoute(
    method: "GET", path: "/resources/{id}/anchored-text/stored")
  /// `putAnchoredTextStamp`.
  public static let putAnchoredTextStamp = ArchivistRoute(
    method: "PUT", path: "/anchored-text/stamp")
  /// `connectSeconds`: How long the Archivist is given to take a connection.
  public static let connectSeconds = 5
  /// `readSeconds`: How long the Archivist is given for each part of an answer: for the answer to
  /// begin once its request is sent whole, and for each next part. No bound is put on a whole
  /// answer.
  public static let readSeconds = 20
}

/// The media type each operation sends and answers with, where it has a body.
public enum GatewayMedia {
  public static let getHealthAnswers = "application/json"
  public static let getHealthAtRootAnswers = "application/json"
  public static let getOpenApiDocumentAnswers = "application/json"
  public static let getProtectedResourceMetadataAnswers = "application/json"
  public static let createMediaTokenSends = "application/json"
  public static let createMediaTokenAnswers = "application/json"
  public static let getCurrentUserAnswers = "application/json"
  public static let getStatusAnswers = "application/json"
  public static let subscribeToBusSends = "application/json"
  public static let subscribeToBusAnswers = "text/event-stream"
  public static let emitOnBusSends = "application/json"
  public static let emitOnBusAnswers = "application/json"
  public static let uploadResourceSends = "multipart/form-data"
  public static let uploadResourceAnswers = "application/json"
  public static let getResourceRepresentationAnswers = "*/*"
  public static let uploadRepresentationSends = "multipart/form-data"
  public static let uploadRepresentationAnswers = "application/json"
  public static let getResourceJsonLdAnswers = "application/ld+json"
  public static let getResourceAnnotationsAnswers = "application/json"
  public static let getResourceAnchoredTextAnswers = "application/json"
  public static let getResourceRepresentationWithMediaTokenAnswers = "*/*"
  public static let getConversationAnswers = "application/json"
  public static let uploadMessageSends = "multipart/form-data"
  public static let uploadMessageAnswers = "application/json"
  public static let getConversationRunAnswers = "application/json"
  public static let uploadGivenTextSends = "multipart/form-data"
  public static let uploadGivenTextAnswers = "application/json"
}

/// Each header the gateway's operations are asked with.
public enum GatewayRequestHeader {
  public static let idempotencyKey = "Idempotency-Key"
  public static let ifRange = "If-Range"
  public static let range = "Range"
  public static let traceparent = "traceparent"
  public static let tracestate = "tracestate"
}

/// Each header the gateway's operations answer with.
public enum GatewayResponseHeader {
  public static let acceptRanges = "Accept-Ranges"
  public static let cacheControl = "Cache-Control"
  public static let contentLength = "Content-Length"
  public static let contentRange = "Content-Range"
  public static let link = "Link"
  public static let retryAfter = "Retry-After"
  public static let wwwAuthenticate = "WWW-Authenticate"
}

/// Each query parameter the gateway's operations take, a credential's by its security scheme.
public enum GatewayQueryParameter {
  public static let checksum = "checksum"
  public static let mediaToken = "token"
}

/// A member of a `ResourceUpload`, by the name it is sent under.
public enum ResourceUploadField: String, Sendable, CaseIterable {
  case name
  case file
  case representation
  case representationFields
  case format
  case storageUri
  case language
  case entityTypes
  case sourceAnnotationId
  case sourceResourceId
  case generationPrompt
  case originatedFrom
  case instrument
  case jobId
  case isDraft
  case cloneToken
  case archiveOriginal
}

/// A member of a `RepresentationUpload`, by the name it is sent under.
public enum RepresentationUploadField: String, Sendable, CaseIterable {
  case format
  case rel
  case storageUri
  case language
  case instrument
  case file
}

/// A member of a `MessageUpload`, by the name it is sent under.
public enum MessageUploadField: String, Sendable, CaseIterable {
  case name
  case file
  case format
  case priorTurnId
  case runId
  case instrument
}

/// A member of a `GivenTextUpload`, by the name it is sent under.
public enum GivenTextUploadField: String, Sendable, CaseIterable {
  case madeAs
  case file
}

/// The form a service account posts with a client secret, each member by its name, in the schema's
/// order.
public func clientSecretForm(clientId: String, clientSecret: String) -> [(String, String)] {
  return [
    ("grant_type", ClientSecretFormGrantType.clientCredentials.rawValue), ("client_id", clientId),
    ("client_secret", clientSecret),
  ]
}

/// The media type a text a model is given is sent as, by which text it is: what the knowledge base
/// keeps it as.
func givenTextFormat(of madeAs: GivenTextKind) -> String {
  switch madeAs {
  case .instructions: return "text/plain"
  case .toolDefinitions: return "application/json"
  }
}
