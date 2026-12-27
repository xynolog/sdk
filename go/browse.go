package xynolog

// Browse: reads, and this viewer's own signals. The queries (Cached) are
// read once with Fresh. The one-shot reads are asked once. The signals are
// this viewer's own, with the one report among them going over the wire.

import (
	"context"
	"errors"
	"fmt"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

// joined is the engines, each with the limits it was reported to have. The
// first report of an engine is the one that stands.
func joined(entries []api.EngineEntry, reported []api.EngineLimits) api.EnginesWithLimits {
	byEngine := map[api.Engine]api.InferenceLimits{}
	for i := len(reported) - 1; i >= 0; i-- {
		byEngine[reported[i].Engine] = reported[i].Limits
	}
	engines := make(api.EnginesWithLimits, 0, len(entries))
	for _, entry := range entries {
		engine := api.EngineWithLimits{Engine: entry.Engine}
		if limits, ok := byEngine[entry.Engine]; ok {
			engine.Limits = &limits
		}
		engines = append(engines, engine)
	}
	return engines
}

// browseNamespace is reads, and this viewer's own signals.
type browseNamespace struct {
	links   *links
	content ContentTransport
	live    *live
}

// Resource is one resource's description. Watching it holds the resource's
// scope.
func (n *browseNamespace) Resource(resourceID api.ResourceId) *Cached[api.ResourceDescriptor] {
	return keyed(n.links, n.live.resource, resourceID, itself[api.ResourceDescriptor], resourceID)
}

// Resources is a page of the knowledge base's resources, among those filters
// admits: the knowledge base's own page when filters is nil or states none. It is kept
// true by what every client hears and by the events of the resources this
// client holds the scope of, and by nothing else. Finding resources by text
// is Match.Resources.
func (n *browseNamespace) Resources(filters *api.BrowseResourcesRequest) *Cached[api.ListResourcesResponse] {
	var stated api.BrowseResourcesRequest
	if filters != nil {
		stated = *filters
	}
	return keyed(n.links, n.live.resources, sentKeyOf(stated), itself[api.ListResourcesResponse], api.ResourceId{})
}

// Annotations is a resource's annotations. Watching it holds the resource's
// scope.
func (n *browseNamespace) Annotations(resourceID api.ResourceId) *Cached[[]api.Annotation] {
	return keyed(n.links, n.live.annotations, resourceID, func(answer api.GetAnnotationsResponse) []api.Annotation { return answer.Annotations }, resourceID)
}

// Annotation is one annotation of a resource. Watching it holds the
// resource's scope.
func (n *browseNamespace) Annotation(resourceID api.ResourceId, annotationID api.AnnotationId) *Cached[api.Annotation] {
	n.live.annotationOn(annotationID, resourceID)
	return keyed(n.links, n.live.annotation, annotationID, itself[api.Annotation], resourceID)
}

// EntityTypes is the knowledge base's entity types.
func (n *browseNamespace) EntityTypes() *Cached[[]string] {
	return keyed(n.links, n.live.entityTypes, whole{}, itself[[]string], api.ResourceId{})
}

// TagSchemas is the knowledge base's tag schemas.
func (n *browseNamespace) TagSchemas() *Cached[[]api.TagSchema] {
	return keyed(n.links, n.live.tagSchemas, whole{}, itself[[]api.TagSchema], api.ResourceId{})
}

// Engines is the knowledge base's engines, asked for first, with each
// model's limits as the services holding its credentials report them. A
// service that is down, silent or mistaken reports none: its models show no
// limits. Engines that cannot be had fail the read at once.
func (n *browseNamespace) Engines() *Cached[api.EnginesWithLimits] {
	return n.live.enginesWithLimits()
}

// Profiles is what the knowledge base calls its principals, each a person or a
// program, by their DIDs, or everybody when dids is nil. A reader that has more
// DIDs than one asking may name asks in parts.
func (n *browseNamespace) Profiles(ctx context.Context, dids *[]api.UserId) ([]api.Agent, error) {
	answer, err := Request(ctx, n.links.wire, bus.BrowseProfilesRequested, api.BrowseProfilesRequest{Dids: dids})
	return answer.Response.Profiles, err
}

// Events is a resource's events, each with who it is attributed to.
// Watching it holds the resource's scope.
func (n *browseNamespace) Events(resourceID api.ResourceId) *Cached[[]api.AttributedEvent] {
	return keyed(n.links, n.live.events, resourceID, itself[[]api.AttributedEvent], resourceID)
}

// Conversations is a page of the knowledge base's conversations, among those
// filters admits: the knowledge base's own page when filters is nil or states
// none. Every client hears what changes it, so watching it holds no scope.
func (n *browseNamespace) Conversations(filters *api.BrowseConversationsRequest) *Cached[api.ListConversationsResponse] {
	var stated api.BrowseConversationsRequest
	if filters != nil {
		stated = *filters
	}
	return keyed(n.links, n.live.conversations, sentKeyOf(stated), itself[api.ListConversationsResponse], api.ResourceId{})
}

// Conversation is one conversation: its turns, and the runs over it. Watching
// it holds no scope.
func (n *browseNamespace) Conversation(conversationID api.ConversationId) *Cached[api.Conversation] {
	return keyed(n.links, n.live.conversation, conversationID, itself[api.Conversation], api.ResourceId{})
}

// ConversationRun is one run over a conversation, step by step. No event says
// that a run called a tool, so it is asked again when the run ends. Watching
// it holds no scope.
func (n *browseNamespace) ConversationRun(conversationID api.ConversationId, runID api.RunId) *Cached[api.ConversationRunDetail] {
	return keyed(n.links, n.live.conversationRun, runKey{conversation: conversationID, run: runID}, itself[api.ConversationRunDetail], api.ResourceId{})
}

// ResourceContent is a resource's text, read out of its display by the rule
// every reader of a resource's text keeps (DecodeRepresentation).
func (n *browseNamespace) ResourceContent(ctx context.Context, resourceID api.ResourceId) (string, error) {
	content, err := n.content.GetBinary(ctx, resourceID, nil)
	if err != nil {
		return "", err
	}
	return DecodeRepresentation(content.Data, content.ContentType)
}

// ResourceGraph is a resource's description as linked data.
func (n *browseNamespace) ResourceGraph(ctx context.Context, resourceID api.ResourceId) (api.GetResourceResponse, error) {
	return n.content.GetResourceGraph(ctx, resourceID)
}

// ResourceAnchoredText is a resource's anchored text, of what it shows now:
// the text of a PDF, or of another file whose text is not its bytes, with where
// each word is; the decline that says why there is none; or that there is no
// such text here (no-map) or none yet (not-yet). It never waits for one.
//
// The text is one of the resource's files. The resource is described, and the
// file it names is read and unpacked. Where the file is gone or holds other
// bytes, as when another was put in its place, that is done once more, from the
// description on.
func (n *browseNamespace) ResourceAnchoredText(ctx context.Context, resourceID api.ResourceId) (api.AnchoredTextAnswer, error) {
	answer, isReplaced, err := n.describedText(ctx, resourceID)
	if isReplaced {
		answer, _, err = n.describedText(ctx, resourceID)
	}
	return answer, err
}

// describedText is the anchored text that a resource's description names, read
// as the description says it is. isReplaced is whether it failed because the
// file is not the one described: gone, or of other bytes.
func (n *browseNamespace) describedText(ctx context.Context, resourceID api.ResourceId) (answer api.AnchoredTextAnswer, isReplaced bool, err error) {
	described, err := Request(ctx, n.links.wire, bus.BrowseResourceRequested, api.BrowseResourceRequest{ResourceId: resourceID})
	if err != nil {
		return answer, false, err
	}
	checksum, absent, err := AnchoredTextChecksum(described.Response.Resource)
	if err != nil {
		return answer, false, err
	}
	if absent != nil {
		return answer, false, answer.From(*absent)
	}
	file, err := n.content.GetBinary(ctx, resourceID, &checksum)
	if err != nil {
		var failed *TransportError
		return answer, errors.As(err, &failed) && failed.Code == api.TransportErrorCodeNotFound, err
	}
	if checksumOf(file.Data) != checksum {
		return answer, true, transportErrorWithoutResponse(fmt.Sprintf("The file read as %s's anchored text is not the one of checksum %s", resourceID, checksum), api.TransportErrorCodeError)
	}
	unpacked, err := UnpackAnchoredText(file.Data)
	if err != nil {
		return answer, false, err
	}
	encoded, err := unpacked.MarshalJSON()
	if err != nil {
		return answer, false, err
	}
	return answer, false, answer.UnmarshalJSON(encoded)
}

// ResourceRepresentation is a resource's bytes, with their media type: its
// display's, or, where checksum is not nil, those of its representation that
// has it.
func (n *browseNamespace) ResourceRepresentation(ctx context.Context, resourceID api.ResourceId, checksum *string) (api.ResourceRepresentation, error) {
	return n.content.GetBinary(ctx, resourceID, checksum)
}

// ResourceRepresentationStream is the bytes ResourceRepresentation gives, as
// they arrive, with their media type.
func (n *browseNamespace) ResourceRepresentationStream(ctx context.Context, resourceID api.ResourceId, checksum *string) (api.ResourceRepresentationStream, error) {
	return n.content.GetBinaryStream(ctx, resourceID, checksum)
}

// ResourceEvents is a resource's events, each with who it is attributed to,
// asked for now.
func (n *browseNamespace) ResourceEvents(ctx context.Context, resourceID api.ResourceId) ([]api.AttributedEvent, error) {
	answer, err := Request(ctx, n.links.wire, bus.BrowseEventsRequested, api.BrowseEventsRequest{ResourceId: resourceID})
	return answer.Response.Events, err
}

// AnnotationHistory is an annotation's history: the events of the record
// that made it what it is.
func (n *browseNamespace) AnnotationHistory(ctx context.Context, resourceID api.ResourceId, annotationID api.AnnotationId) (api.GetAnnotationHistoryResponse, error) {
	answer, err := Request(ctx, n.links.wire, bus.BrowseAnnotationHistoryRequested, api.BrowseAnnotationHistoryRequest{ResourceId: resourceID, AnnotationId: annotationID})
	return answer.Response, err
}

// Files is a directory of the knowledge base's working tree, its entries in
// sort's order: a nil dirPath or sort is its default of
// option_defaults_gen.go.
func (n *browseNamespace) Files(ctx context.Context, dirPath *string, sort *api.BrowseDirectoryRequestSort) (api.BrowseDirectoryResultResponse, error) {
	order := valueOr(sort, browseFilesSort)
	answer, err := Request(ctx, n.links.wire, bus.BrowseDirectoryRequested, api.BrowseDirectoryRequest{Path: valueOr(dirPath, browseFilesDirPath), Sort: &order})
	return answer.Response, err
}

// Kb is what the knowledge base says of itself. Asked every time: a branch
// changes with no event to say so.
func (n *browseNamespace) Kb(ctx context.Context) (api.KbDescription, error) {
	answer, err := Request(ctx, n.links.wire, bus.BrowseKbRequested, api.BrowseKbRequest{})
	return answer.Response, err
}

// Click signals that this viewer clicked an annotation, and where it is on
// this viewer's screen when that is known (nil: not known).
func (n *browseNamespace) Click(annotationID api.AnnotationId, anchorRect *api.AnchorRect) error {
	return signal(n.links, bus.BrowseClick, api.BrowseClickEvent{AnnotationId: annotationID, AnchorRect: anchorRect}, api.Envelope{})
}

// OpenResource signals that this viewer opens a resource.
func (n *browseNamespace) OpenResource(resourceID api.ResourceId) error {
	return signal(n.links, bus.BrowseResourceOpen, api.BrowseResourceOpenEvent{ResourceId: resourceID}, api.Envelope{})
}

// ResourceViewed reports that this viewer viewed a resource. A report, so it
// goes over the wire; nothing awaits it.
func (n *browseNamespace) ResourceViewed(resourceID api.ResourceId) error {
	return report(n.links, bus.BrowseResourceViewed, api.BrowseResourceViewedEvent{ResourceId: resourceID})
}
