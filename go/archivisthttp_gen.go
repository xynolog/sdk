// Code generated from protocol/specs/src/archivist/openapi.json and its paths — DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/go_types/archivist_http.ml)

package xynolog

// ArchivistRoute is an operation of the Archivist: its method and its path, a
// {name} for each parameter, which the caller fills.
type ArchivistRoute struct {
	Method, Path string
}

var (
	// ArchivistRouteGetHealth is getHealth.
	ArchivistRouteGetHealth = ArchivistRoute{Method: "GET", Path: "/health"}

	// ArchivistRouteListStreams is listStreams.
	ArchivistRouteListStreams = ArchivistRoute{Method: "GET", Path: "/events"}

	// ArchivistRouteGetResourceEvents is getResourceEvents.
	ArchivistRouteGetResourceEvents = ArchivistRoute{Method: "GET", Path: "/events/resources/{resourceId}"}

	// ArchivistRouteGetVocabularyEvents is getVocabularyEvents.
	ArchivistRouteGetVocabularyEvents = ArchivistRoute{Method: "GET", Path: "/events/vocabulary"}

	// ArchivistRouteGetPrincipalEvents is getPrincipalEvents.
	ArchivistRouteGetPrincipalEvents = ArchivistRoute{Method: "GET", Path: "/events/principals/{principalDid}"}

	// ArchivistRouteGetConversationEvents is getConversationEvents.
	ArchivistRouteGetConversationEvents = ArchivistRoute{Method: "GET", Path: "/events/conversations/{conversationId}"}

	// ArchivistRouteStoreResource is storeResource.
	ArchivistRouteStoreResource = ArchivistRoute{Method: "POST", Path: "/resources"}

	// ArchivistRouteGetResourceContent is getResourceContent.
	ArchivistRouteGetResourceContent = ArchivistRoute{Method: "GET", Path: "/resources/{id}/content"}

	// ArchivistRouteStoreRepresentation is storeRepresentation.
	ArchivistRouteStoreRepresentation = ArchivistRoute{Method: "POST", Path: "/resources/{id}/representations"}

	// ArchivistRouteGetResourceJsonLd is getResourceJsonLd.
	ArchivistRouteGetResourceJsonLd = ArchivistRoute{Method: "GET", Path: "/resources/{id}/jsonld"}

	// ArchivistRouteGetResourceAnnotations is getResourceAnnotations.
	ArchivistRouteGetResourceAnnotations = ArchivistRoute{Method: "GET", Path: "/resources/{id}/annotations"}

	// ArchivistRouteGetResourceAnchoredText is getResourceAnchoredText.
	ArchivistRouteGetResourceAnchoredText = ArchivistRoute{Method: "GET", Path: "/resources/{id}/anchored-text"}

	// ArchivistRoutePutResourceAnchoredText is putResourceAnchoredText.
	ArchivistRoutePutResourceAnchoredText = ArchivistRoute{Method: "PUT", Path: "/resources/{id}/anchored-text"}

	// ArchivistRouteGetConversation is getConversation.
	ArchivistRouteGetConversation = ArchivistRoute{Method: "GET", Path: "/conversations/{conversationId}"}

	// ArchivistRouteStoreMessage is storeMessage.
	ArchivistRouteStoreMessage = ArchivistRoute{Method: "PUT", Path: "/conversations/{conversationId}/turns/{turnId}"}

	// ArchivistRouteGetConversationRun is getConversationRun.
	ArchivistRouteGetConversationRun = ArchivistRoute{Method: "GET", Path: "/conversations/{conversationId}/runs/{runId}"}

	// ArchivistRouteStoreGivenText is storeGivenText.
	ArchivistRouteStoreGivenText = ArchivistRoute{Method: "POST", Path: "/given-texts"}

	// ArchivistRouteListAnchoredTextEntries is listAnchoredTextEntries.
	ArchivistRouteListAnchoredTextEntries = ArchivistRoute{Method: "GET", Path: "/anchored-text/entries"}

	// ArchivistRouteGetStoredResourceAnchoredText is
	// getStoredResourceAnchoredText.
	ArchivistRouteGetStoredResourceAnchoredText = ArchivistRoute{Method: "GET", Path: "/resources/{id}/anchored-text/stored"}

	// ArchivistRoutePutAnchoredTextStamp is putAnchoredTextStamp.
	ArchivistRoutePutAnchoredTextStamp = ArchivistRoute{Method: "PUT", Path: "/anchored-text/stamp"}
)

const (
	// ArchivistConnectSeconds is `connectSeconds`: How long the Archivist is
	// given to take a connection.
	ArchivistConnectSeconds = 5

	// ArchivistReadSeconds is `readSeconds`: How long the Archivist is given for
	// each part of an answer: for the answer to begin once its request is sent
	// whole, and for each next part. No bound is put on a whole answer.
	ArchivistReadSeconds = 20
)
