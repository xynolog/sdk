package xynolog

// Gather: assembling the context a model is given, and what refers to a
// resource.

import (
	"context"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

// gatherNamespace is assembling the context a model is given, and what
// refers to a resource.
type gatherNamespace struct {
	links *links
	live  *live
}

// Annotation is the context around one annotation, as options say: the
// window and the source's context and the target's each as stated, and as
// the gatherer decides when nil. Options nil, or none of which is stated, are
// not sent.
func (n *gatherNamespace) Annotation(resourceID api.ResourceId, annotationID api.AnnotationId, options *api.GatherAnnotationOptions) *Running[api.GatherAnnotationComplete] {
	request := api.GatherAnnotationRequest{AnnotationId: annotationID, ResourceId: resourceID}
	if options != nil && *options != (api.GatherAnnotationOptions{}) {
		request.Options = options
	}
	return &Running[api.GatherAnnotationComplete]{links: n.links, work: func(ctx context.Context, _ func(api.GatherAnnotationComplete)) (api.GatherAnnotationComplete, error) {
		return Request(ctx, n.links.wire, bus.GatherRequested, request)
	}}
}

// Resource is the context around a whole resource, gathered as options say:
// each option options leaves out, or all when it is nil, is its default of
// option_defaults_gen.go. Depth is how many links out from the resource the
// graph reaches, 1 to 3, nearest first: what a resource links to and what
// cites it are both followed. An empty exclusion excludes nothing, and is not
// sent.
func (n *gatherNamespace) Resource(ctx context.Context, resourceID api.ResourceId, options *api.GatherResourceOptions) (api.GatheredContext, error) {
	var stated api.GatherResourceOptions
	if options != nil {
		stated = *options
	}
	sent := api.GatherResourceRequestOptions{
		Depth:          valueOr(stated.Depth, gatherResourceDepth),
		MaxResources:   valueOr(stated.MaxResources, gatherResourceMaxResources),
		IncludeContent: valueOr(stated.IncludeContent, gatherResourceIncludeContent),
		IncludeSummary: valueOr(stated.IncludeSummary, gatherResourceIncludeSummary),
	}
	if stated.ExcludeEntityTypes != nil && len(*stated.ExcludeEntityTypes) > 0 {
		sent.ExcludeEntityTypes = stated.ExcludeEntityTypes
	}
	gathered, err := Request(ctx, n.links.wire, bus.GatherResourceRequested, api.GatherResourceRequest{ResourceId: resourceID, Options: sent})
	return gathered.Response, err
}

// ReferencedBy is a page of what refers to a resource, the annotations
// elsewhere and the conversations that do, each saying which it is by its kind,
// as filters state it, and the Librarian's own page where they state none. The
// answer's Total counts them all. Watching it holds the resource's scope.
func (n *gatherNamespace) ReferencedBy(resourceID api.ResourceId, filters *api.ReferencedByFilters) *Cached[api.GetReferencedByResponse] {
	var stated api.ReferencedByFilters
	if filters != nil {
		stated = *filters
	}
	return keyed(n.links, n.live.referencedBy, referringKey{resource: resourceID, filters: sentKeyOf(stated)}, itself[api.GetReferencedByResponse], resourceID)
}
