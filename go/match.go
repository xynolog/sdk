package xynolog

// Match: searching, for what a reference could refer to, and for resources
// by text.

import (
	"context"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

// matchNamespace is searching: for what a reference could refer to, and for
// resources by text.
type matchNamespace struct {
	links *links
	live  *live
}

// Search is the candidates for a reference, given its gathered context:
// matchSearchLimit of them when options or its Limit is nil, scored as the
// Librarian scores unasked when options or its UseSemanticScoring is nil.
func (n *matchNamespace) Search(resourceID api.ResourceId, referenceID api.AnnotationId, gathered api.GatheredContext, options *api.MatchSearchOptions) *Running[api.MatchSearchResult] {
	var stated api.MatchSearchOptions
	if options != nil {
		stated = *options
	}
	limit := valueOr(stated.Limit, matchSearchLimit)
	request := api.MatchSearchRequest{ResourceId: resourceID, ReferenceId: referenceID, Context: gathered, Limit: &limit, UseSemanticScoring: stated.UseSemanticScoring}
	return &Running[api.MatchSearchResult]{links: n.links, work: func(ctx context.Context, _ func(api.MatchSearchResult)) (api.MatchSearchResult, error) {
		return Request(ctx, n.links.wire, bus.MatchSearchRequested, request)
	}}
}

// RequestSearch signals that a search is wanted. The client's own state runs
// it, and answers under correlationID.
func (n *matchNamespace) RequestSearch(input api.MatchSearchRequest, correlationID string) error {
	return signal(n.links, bus.MatchSearchRequested.Request(), input, api.Envelope{CorrelationId: &correlationID})
}

// Resources is a page of the resources a search for search finds, among
// those filters admits: the Librarian's own page when filters is nil or
// states none.
// The text is matched lexically and, when nothing matches, by meaning: the
// answer's MatchKind says which it is.
func (n *matchNamespace) Resources(search string, filters *api.ResourceSearchFilters) *Cached[api.MatchResourcesResponse] {
	var stated api.ResourceSearchFilters
	if filters != nil {
		stated = *filters
	}
	return keyed(n.links, n.live.matchedResources, searchKey{search: search, filters: sentKeyOf(stated)}, itself[api.MatchResourcesResponse], api.ResourceId{})
}
