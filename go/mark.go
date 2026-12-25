package xynolog

// Mark: annotations, a resource's own metadata, the name of a conversation,
// and the annotating of a resource delegated as a job. Each write is confirmed: it returns when the
// knowledge base says it is recorded, and fails with the failure it answered.
// What changed then arrives on the browse queries. A write's instrument, what
// its caller did it with, is sent as it is given, and nil is none stated.

import (
	"context"
	"fmt"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

// markNamespace is annotations, a resource's own metadata, the name of a
// conversation, and the annotating of a resource delegated as a job.
type markNamespace struct {
	links *links
}

// Annotation creates an annotation on the resource its target names.
// instrument goes beside the annotation, never in it.
func (n *markNamespace) Annotation(ctx context.Context, input api.CreateAnnotationRequest, instrument *[]api.Instrument) (api.MarkCreateOkResponse, error) {
	created, err := Request(ctx, n.links.wire, bus.MarkCreateRequest, api.MarkCreateRequest{ResourceId: input.Target.Source, Request: input, Instrument: instrument})
	return created.Response, err
}

// Delete deletes an annotation.
func (n *markNamespace) Delete(ctx context.Context, resourceID api.ResourceId, annotationID api.AnnotationId, instrument *[]api.Instrument) error {
	_, err := Request(ctx, n.links.wire, bus.MarkDelete, api.MarkDeleteCommand{AnnotationId: annotationID, ResourceId: &resourceID, Instrument: instrument})
	return err
}

// Archive archives a resource.
func (n *markNamespace) Archive(ctx context.Context, resourceID api.ResourceId, instrument *[]api.Instrument) error {
	_, err := Request(ctx, n.links.wire, bus.MarkArchive, api.MarkArchiveCommand{ResourceId: resourceID, Instrument: instrument})
	return err
}

// Unarchive brings an archived resource back.
func (n *markNamespace) Unarchive(ctx context.Context, resourceID api.ResourceId, instrument *[]api.Instrument) error {
	_, err := Request(ctx, n.links.wire, bus.MarkUnarchive, api.MarkUnarchiveCommand{ResourceId: resourceID, Instrument: instrument})
	return err
}

// UpdateEntityTypes replaces a resource's own entity types: current is what
// it has now, updated the whole set it is to have.
func (n *markNamespace) UpdateEntityTypes(ctx context.Context, resourceID api.ResourceId, current, updated []string, instrument *[]api.Instrument) error {
	_, err := Request(ctx, n.links.wire, bus.MarkUpdateEntityTypes, api.MarkUpdateEntityTypesCommand{ResourceId: resourceID, CurrentEntityTypes: current, UpdatedEntityTypes: updated, Instrument: instrument})
	return err
}

// NameConversation names a conversation, in place of any name it has.
func (n *markNamespace) NameConversation(ctx context.Context, conversationID api.ConversationId, name string, instrument *[]api.Instrument) error {
	_, err := Request(ctx, n.links.wire, bus.MarkNameConversation, api.MarkNameConversationCommand{ConversationId: conversationID, Name: name, Instrument: instrument})
	return err
}

// Delegate delegates the annotating of a resource, as a mark job: its
// progress, any attempt that will be tried again, and its completion. params
// is the job's parameters, one shape for each motivation, and its motivation
// says which.
func (n *markNamespace) Delegate(resourceID api.ResourceId, params api.MarkJobParams) *Delegation[api.MarkJobCompleteCommand] {
	var create api.JobCreateCommand
	if err := create.From(api.MarkJobCreateCommand{JobType: api.MarkJobCreateCommandJobTypeMark, ResourceId: resourceID, Params: params}); err != nil {
		return refused[api.MarkJobCompleteCommand](n.links, transportErrorWithoutResponse(fmt.Sprintf("a mark job whose parameters do not encode: %v", err), api.TransportErrorCodeError))
	}
	return follow[api.MarkJobCompleteCommand](n.links, create, api.JobTypeMark, nil)
}

// Request signals that a new annotation is wanted on source.
func (n *markNamespace) Request(source api.ResourceId, selector api.AnnotationSelector, motivation api.Motivation) error {
	return signal(n.links, bus.MarkRequested, api.MarkRequestedEvent{Source: source, Selector: selector, Motivation: motivation}, api.Envelope{})
}

// Submit signals: submit the annotation that is pending.
func (n *markNamespace) Submit(input api.MarkSubmitEvent) error {
	return signal(n.links, bus.MarkSubmit, input, api.Envelope{})
}

// ReportDeleteError signals that a delete failed where nothing could show
// it. Said by whoever waited for Delete, which knows the resource.
func (n *markNamespace) ReportDeleteError(input api.ResourceErrorEvent) error {
	return signal(n.links, bus.MarkDeleteError, input, api.Envelope{})
}
