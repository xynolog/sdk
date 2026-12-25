// Code generated from protocol/specs/src/openapi.json and its paths; DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/gateway_http/go.ml)

package xynolog

import (
	"net/url"

	"github.com/xynolog/sdk/go/api"
)

// GatewayRoute is an operation of the gateway: its method and its path, a
// {name} for each parameter, which the caller fills.
type GatewayRoute struct {
	Method, Path string
}

// RouteGetHealth is getHealth.
var RouteGetHealth = GatewayRoute{Method: "GET", Path: "/api/health"}

// RouteGetHealthAtRoot is getHealthAtRoot.
var RouteGetHealthAtRoot = GatewayRoute{Method: "GET", Path: "/"}

// RouteGetOpenApiDocument is getOpenApiDocument.
var RouteGetOpenApiDocument = GatewayRoute{Method: "GET", Path: "/api/openapi.json"}

// RouteGetProtectedResourceMetadata is getProtectedResourceMetadata.
var RouteGetProtectedResourceMetadata = GatewayRoute{Method: "GET", Path: "/.well-known/oauth-protected-resource"}

// RouteCreateMediaToken is createMediaToken.
var RouteCreateMediaToken = GatewayRoute{Method: "POST", Path: "/api/tokens/media"}

// RouteGetCurrentUser is getCurrentUser.
var RouteGetCurrentUser = GatewayRoute{Method: "GET", Path: "/api/users/me"}

// RouteGetStatus is getStatus.
var RouteGetStatus = GatewayRoute{Method: "GET", Path: "/api/status"}

// RouteSubscribeToBus is subscribeToBus.
var RouteSubscribeToBus = GatewayRoute{Method: "POST", Path: "/bus/subscribe"}

// RouteEmitOnBus is emitOnBus.
var RouteEmitOnBus = GatewayRoute{Method: "POST", Path: "/bus/emit"}

// RouteUploadResource is uploadResource.
var RouteUploadResource = GatewayRoute{Method: "POST", Path: "/resources"}

// RouteGetResourceRepresentation is getResourceRepresentation.
var RouteGetResourceRepresentation = GatewayRoute{Method: "GET", Path: "/resources/{id}"}

// RouteUploadRepresentation is uploadRepresentation.
var RouteUploadRepresentation = GatewayRoute{Method: "POST", Path: "/resources/{id}/representations"}

// RouteGetResourceJsonLd is getResourceJsonLd.
var RouteGetResourceJsonLd = GatewayRoute{Method: "GET", Path: "/resources/{id}/jsonld"}

// RouteGetResourceAnnotations is getResourceAnnotations.
var RouteGetResourceAnnotations = GatewayRoute{Method: "GET", Path: "/resources/{id}/annotations"}

// RouteGetResourceAnchoredText is getResourceAnchoredText.
var RouteGetResourceAnchoredText = GatewayRoute{Method: "GET", Path: "/resources/{id}/anchored-text"}

// RouteGetResourceRepresentationWithMediaToken is
// getResourceRepresentationWithMediaToken.
var RouteGetResourceRepresentationWithMediaToken = GatewayRoute{Method: "GET", Path: "/api/resources/{id}"}

// The media type each operation sends and answers with, where it has a body.
const (
	routeGetHealthAnswers                               = "application/json"
	routeGetHealthAtRootAnswers                         = "application/json"
	routeGetOpenApiDocumentAnswers                      = "application/json"
	routeGetProtectedResourceMetadataAnswers            = "application/json"
	routeCreateMediaTokenSends                          = "application/json"
	routeCreateMediaTokenAnswers                        = "application/json"
	routeGetCurrentUserAnswers                          = "application/json"
	routeGetStatusAnswers                               = "application/json"
	routeSubscribeToBusSends                            = "application/json"
	routeSubscribeToBusAnswers                          = "text/event-stream"
	routeEmitOnBusSends                                 = "application/json"
	routeEmitOnBusAnswers                               = "application/json"
	routeUploadResourceSends                            = "multipart/form-data"
	routeUploadResourceAnswers                          = "application/json"
	routeGetResourceRepresentationAnswers               = "*/*"
	routeUploadRepresentationSends                      = "multipart/form-data"
	routeUploadRepresentationAnswers                    = "application/json"
	routeGetResourceJsonLdAnswers                       = "application/ld+json"
	routeGetResourceAnnotationsAnswers                  = "application/json"
	routeGetResourceAnchoredTextAnswers                 = "application/json"
	routeGetResourceRepresentationWithMediaTokenAnswers = "*/*"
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
	ResponseHeaderContentRange    = "Content-Range"
	ResponseHeaderLink            = "Link"
	ResponseHeaderRetryAfter      = "Retry-After"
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
