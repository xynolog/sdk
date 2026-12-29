// Code generated from protocol/specs/src/openapi.json and its paths; DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/gateway_http/go.ml)

package xynolog

import (
	"net/url"

	"github.com/xynolog/sdk/go/api"
)

// GatewayRoute is an operation of the gateway: its method, its path, a {name}
// for each parameter, which the caller fills, and whether it is asked with an
// Idempotency-Key.
type GatewayRoute struct {
	Method, Path string
	Keyed        bool
}

// RouteGetHealth is getHealth.
var RouteGetHealth = GatewayRoute{Method: "GET", Path: "/api/health", Keyed: false}

// RouteGetHealthAtRoot is getHealthAtRoot.
var RouteGetHealthAtRoot = GatewayRoute{Method: "GET", Path: "/", Keyed: false}

// RouteGetOpenApiDocument is getOpenApiDocument.
var RouteGetOpenApiDocument = GatewayRoute{Method: "GET", Path: "/api/openapi.json", Keyed: false}

// RouteGetProtectedResourceMetadata is getProtectedResourceMetadata.
var RouteGetProtectedResourceMetadata = GatewayRoute{Method: "GET", Path: "/.well-known/oauth-protected-resource", Keyed: false}

// RouteCreateMediaToken is createMediaToken.
var RouteCreateMediaToken = GatewayRoute{Method: "POST", Path: "/api/tokens/media", Keyed: false}

// RouteGetCurrentUser is getCurrentUser.
var RouteGetCurrentUser = GatewayRoute{Method: "GET", Path: "/api/users/me", Keyed: false}

// RouteGetStatus is getStatus.
var RouteGetStatus = GatewayRoute{Method: "GET", Path: "/api/status", Keyed: false}

// RouteSubscribeToBus is subscribeToBus.
var RouteSubscribeToBus = GatewayRoute{Method: "POST", Path: "/bus/subscribe", Keyed: false}

// RouteEmitOnBus is emitOnBus.
var RouteEmitOnBus = GatewayRoute{Method: "POST", Path: "/bus/emit", Keyed: true}

// RouteUploadResource is uploadResource.
var RouteUploadResource = GatewayRoute{Method: "POST", Path: "/resources", Keyed: true}

// RouteGetResourceRepresentation is getResourceRepresentation.
var RouteGetResourceRepresentation = GatewayRoute{Method: "GET", Path: "/resources/{id}", Keyed: false}

// RouteGetResourceRepresentationAsLdJson is
// getResourceRepresentationAsLdJson.
var RouteGetResourceRepresentationAsLdJson = GatewayRoute{Method: "GET", Path: "/resources/{id}", Keyed: false}

// RouteUploadRepresentation is uploadRepresentation.
var RouteUploadRepresentation = GatewayRoute{Method: "POST", Path: "/resources/{id}/representations", Keyed: true}

// RouteGetResourceAnnotations is getResourceAnnotations.
var RouteGetResourceAnnotations = GatewayRoute{Method: "GET", Path: "/resources/{id}/annotations", Keyed: false}

// RouteGetResourceRepresentationWithMediaToken is
// getResourceRepresentationWithMediaToken.
var RouteGetResourceRepresentationWithMediaToken = GatewayRoute{Method: "GET", Path: "/api/resources/{id}", Keyed: false}

// RouteGetResourceRepresentationWithMediaTokenAsLdJson is
// getResourceRepresentationWithMediaTokenAsLdJson.
var RouteGetResourceRepresentationWithMediaTokenAsLdJson = GatewayRoute{Method: "GET", Path: "/api/resources/{id}", Keyed: false}

// RouteGetConversation is getConversation.
var RouteGetConversation = GatewayRoute{Method: "GET", Path: "/conversations/{conversationId}", Keyed: false}

// RouteUploadMessage is uploadMessage.
var RouteUploadMessage = GatewayRoute{Method: "PUT", Path: "/conversations/{conversationId}/turns/{turnId}", Keyed: false}

// RouteGetConversationRun is getConversationRun.
var RouteGetConversationRun = GatewayRoute{Method: "GET", Path: "/conversations/{conversationId}/runs/{runId}", Keyed: false}

// RouteUploadGivenText is uploadGivenText.
var RouteUploadGivenText = GatewayRoute{Method: "POST", Path: "/given-texts", Keyed: false}

// The media type each operation sends and answers with, where it has a body.
const (
	routeGetHealthAnswers                                       = "application/json"
	routeGetHealthAtRootAnswers                                 = "application/json"
	routeGetOpenApiDocumentAnswers                              = "application/json"
	routeGetProtectedResourceMetadataAnswers                    = "application/json"
	routeCreateMediaTokenSends                                  = "application/json"
	routeCreateMediaTokenAnswers                                = "application/json"
	routeGetCurrentUserAnswers                                  = "application/json"
	routeGetStatusAnswers                                       = "application/json"
	routeSubscribeToBusSends                                    = "application/json"
	routeSubscribeToBusAnswers                                  = "text/event-stream"
	routeEmitOnBusSends                                         = "application/json"
	routeEmitOnBusAnswers                                       = "application/json"
	routeUploadResourceSends                                    = "multipart/form-data"
	routeUploadResourceAnswers                                  = "application/json"
	routeGetResourceRepresentationAnswers                       = "*/*"
	routeGetResourceRepresentationAsLdJsonAnswers               = "application/ld+json"
	routeUploadRepresentationSends                              = "multipart/form-data"
	routeUploadRepresentationAnswers                            = "application/json"
	routeGetResourceAnnotationsAnswers                          = "application/json"
	routeGetResourceRepresentationWithMediaTokenAnswers         = "*/*"
	routeGetResourceRepresentationWithMediaTokenAsLdJsonAnswers = "application/ld+json"
	routeGetConversationAnswers                                 = "application/json"
	routeUploadMessageSends                                     = "multipart/form-data"
	routeUploadMessageAnswers                                   = "application/json"
	routeGetConversationRunAnswers                              = "application/json"
	routeUploadGivenTextSends                                   = "multipart/form-data"
	routeUploadGivenTextAnswers                                 = "application/json"
)

// Each header the gateway's operations are asked with.
const (
	RequestHeaderIdempotencyKey = "Idempotency-Key"
	RequestHeaderIfRange        = "If-Range"
	RequestHeaderRange          = "Range"
	RequestHeaderTraceparent    = "traceparent"
	RequestHeaderTracestate     = "tracestate"
)

// Each header the gateway's operations answer with.
const (
	ResponseHeaderAcceptRanges    = "Accept-Ranges"
	ResponseHeaderCacheControl    = "Cache-Control"
	ResponseHeaderContentLength   = "Content-Length"
	ResponseHeaderContentLocation = "Content-Location"
	ResponseHeaderContentRange    = "Content-Range"
	ResponseHeaderRetryAfter      = "Retry-After"
	ResponseHeaderVary            = "Vary"
	ResponseHeaderWWWAuthenticate = "WWW-Authenticate"
)

// Each query parameter the gateway's operations take.
const (
	queryChecksum = "checksum"
)

const (
	// MediaTokenQuery is the query parameter a mediaToken credential is sent in.
	MediaTokenQuery = "token"
)

// uploadField is a member of the multipart form an upload sends, and whether
// every upload sends it.
type uploadField struct {
	name     string
	required bool
}

// The name each member of a ResourceUpload is sent under.
const (
	resourceUploadFieldName                 = "name"
	resourceUploadFieldFile                 = "file"
	resourceUploadFieldRepresentation       = "representation"
	resourceUploadFieldRepresentationFields = "representationFields"
	resourceUploadFieldFormat               = "format"
	resourceUploadFieldStorageUri           = "storageUri"
	resourceUploadFieldLanguage             = "language"
	resourceUploadFieldEntityTypes          = "entityTypes"
	resourceUploadFieldSourceAnnotationId   = "sourceAnnotationId"
	resourceUploadFieldSourceResourceId     = "sourceResourceId"
	resourceUploadFieldGenerationPrompt     = "generationPrompt"
	resourceUploadFieldOriginatedFrom       = "originatedFrom"
	resourceUploadFieldInstrument           = "instrument"
	resourceUploadFieldJobId                = "jobId"
	resourceUploadFieldAttempt              = "attempt"
	resourceUploadFieldIsDraft              = "isDraft"
	resourceUploadFieldCloneToken           = "cloneToken"
	resourceUploadFieldArchiveOriginal      = "archiveOriginal"
)

// resourceUploadFields is every member of a ResourceUpload, in the schema's
// order.
var resourceUploadFields = []uploadField{
	{name: resourceUploadFieldName, required: true},
	{name: resourceUploadFieldFile, required: true},
	{name: resourceUploadFieldRepresentation, required: false},
	{name: resourceUploadFieldRepresentationFields, required: false},
	{name: resourceUploadFieldFormat, required: true},
	{name: resourceUploadFieldStorageUri, required: true},
	{name: resourceUploadFieldLanguage, required: false},
	{name: resourceUploadFieldEntityTypes, required: false},
	{name: resourceUploadFieldSourceAnnotationId, required: false},
	{name: resourceUploadFieldSourceResourceId, required: false},
	{name: resourceUploadFieldGenerationPrompt, required: false},
	{name: resourceUploadFieldOriginatedFrom, required: false},
	{name: resourceUploadFieldInstrument, required: false},
	{name: resourceUploadFieldJobId, required: false},
	{name: resourceUploadFieldAttempt, required: false},
	{name: resourceUploadFieldIsDraft, required: false},
	{name: resourceUploadFieldCloneToken, required: false},
	{name: resourceUploadFieldArchiveOriginal, required: false},
}

// The name each member of a RepresentationUpload is sent under.
const (
	representationUploadFieldFormat     = "format"
	representationUploadFieldRel        = "rel"
	representationUploadFieldStorageUri = "storageUri"
	representationUploadFieldLanguage   = "language"
	representationUploadFieldInstrument = "instrument"
	representationUploadFieldFile       = "file"
)

// representationUploadFields is every member of a RepresentationUpload, in
// the schema's order.
var representationUploadFields = []uploadField{
	{name: representationUploadFieldFormat, required: true},
	{name: representationUploadFieldRel, required: true},
	{name: representationUploadFieldStorageUri, required: true},
	{name: representationUploadFieldLanguage, required: false},
	{name: representationUploadFieldInstrument, required: false},
	{name: representationUploadFieldFile, required: true},
}

// The name each member of a AnchoredTextUpload is sent under.
const (
	anchoredTextUploadFieldFormat          = "format"
	anchoredTextUploadFieldRel             = "rel"
	anchoredTextUploadFieldContentChecksum = "contentChecksum"
	anchoredTextUploadFieldReplaces        = "replaces"
	anchoredTextUploadFieldJobId           = "jobId"
	anchoredTextUploadFieldAttempt         = "attempt"
	anchoredTextUploadFieldLanguage        = "language"
	anchoredTextUploadFieldInstrument      = "instrument"
	anchoredTextUploadFieldFile            = "file"
)

// anchoredTextUploadFields is every member of a AnchoredTextUpload, in the
// schema's order.
var anchoredTextUploadFields = []uploadField{
	{name: anchoredTextUploadFieldFormat, required: true},
	{name: anchoredTextUploadFieldRel, required: true},
	{name: anchoredTextUploadFieldContentChecksum, required: true},
	{name: anchoredTextUploadFieldReplaces, required: false},
	{name: anchoredTextUploadFieldJobId, required: false},
	{name: anchoredTextUploadFieldAttempt, required: false},
	{name: anchoredTextUploadFieldLanguage, required: false},
	{name: anchoredTextUploadFieldInstrument, required: false},
	{name: anchoredTextUploadFieldFile, required: true},
}

// The name each member of a MessageUpload is sent under.
const (
	messageUploadFieldName        = "name"
	messageUploadFieldFile        = "file"
	messageUploadFieldFormat      = "format"
	messageUploadFieldPriorTurnId = "priorTurnId"
	messageUploadFieldRunId       = "runId"
	messageUploadFieldInstrument  = "instrument"
)

// messageUploadFields is every member of a MessageUpload, in the schema's
// order.
var messageUploadFields = []uploadField{
	{name: messageUploadFieldName, required: true},
	{name: messageUploadFieldFile, required: true},
	{name: messageUploadFieldFormat, required: true},
	{name: messageUploadFieldPriorTurnId, required: false},
	{name: messageUploadFieldRunId, required: false},
	{name: messageUploadFieldInstrument, required: false},
}

// The name each member of a GivenTextUpload is sent under.
const (
	givenTextUploadFieldMadeAs = "madeAs"
	givenTextUploadFieldFile   = "file"
)

// givenTextUploadFields is every member of a GivenTextUpload, in the schema's
// order.
var givenTextUploadFields = []uploadField{
	{name: givenTextUploadFieldMadeAs, required: true},
	{name: givenTextUploadFieldFile, required: true},
}

// The name each member of a bus frame (BusFrame) is written under.
const (
	busFrameChannel       = "channel"
	busFrameCorrelationId = "correlationId"
	busFramePayload       = "payload"
	busFrameScope         = "scope"
)

// clientSecretForm is the form a service account posts with a client secret.
func clientSecretForm(clientID string, clientSecret string) url.Values {
	return url.Values{"grant_type": {string(api.ClientSecretFormGrantTypeClientCredentials)}, "client_id": {clientID}, "client_secret": {clientSecret}}
}

// givenTextFormats is the media type a text a model is given is sent as, by
// which text it is: what the knowledge base keeps it as.
var givenTextFormats = map[api.GivenTextKind]string{
	api.GivenTextKindInstructions:    "text/plain",
	api.GivenTextKindToolDefinitions: "application/json",
}
