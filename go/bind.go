package xynolog

// Bind: linking a reference to what it refers to.

import (
	"context"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

// bindNamespace is linking a reference to what it refers to.
type bindNamespace struct {
	links *links
}

// Body applies operations to an annotation's body: adding, removing or
// replacing what it links to. It returns when the knowledge base says the
// body is recorded. instrument, what its caller did it with, is sent as it is
// given, and nil is none stated.
func (n *bindNamespace) Body(ctx context.Context, resourceID api.ResourceId, annotationID api.AnnotationId, operations []api.BindBodyOperation, instrument *[]api.Instrument) error {
	_, err := Request(ctx, n.links.wire, bus.BindUpdateBody, api.BindUpdateBodyCommand{AnnotationId: annotationID, ResourceId: resourceID, Operations: operations, Instrument: instrument})
	return err
}

// Initiate signals that the linking of a reference is begun.
func (n *bindNamespace) Initiate(input api.BindInitiateCommand) error {
	return signal(n.links, bus.BindInitiate, input, api.Envelope{})
}

// ReportBodyError signals that a body's update failed where nothing could
// show it. Said by whoever waited for Body, which knows the resource.
func (n *bindNamespace) ReportBodyError(input api.ResourceErrorEvent) error {
	return signal(n.links, bus.BindBodyError, input, api.Envelope{})
}
