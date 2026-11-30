package state

// Matching, run for whoever asks on the client's own bus.
//
// A search is asked for by a signal (Match.RequestSearch), which carries a
// correlation id. This unit runs it, and answers on the same bus under the
// same id: match:search-results, or match:search-failed with the reference it
// was for and what went wrong. It holds no state of its own: what it found is
// what it said.

import (
	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

// MatchStateUnit runs the searches asked for on its client's own bus: see
// the file's documentation.
type MatchStateUnit struct {
	client *xynolog.Client
	life
}

var _ xynolog.StateUnit = (*MatchStateUnit)(nil)

// NewMatchStateUnit is a unit matching over client. It hears the client's
// own bus from now on.
func NewMatchStateUnit(client *xynolog.Client) *MatchStateUnit {
	u := &MatchStateUnit{client: client, life: newLife()}
	// Taken now, so that a search asked for from here on is heard.
	u.listen(client.Bus.FramesOn(u.alive, bus.MatchSearchRequested.Request().Channel(), api.ResourceId{}), u.heard)
	return u
}

// heard runs a search asked for. A frame that is not a request's, or was
// refused, is nobody's to act on.
func (u *MatchStateUnit) heard(frame xynolog.Frame, refused error) {
	asked, err := xynolog.Decoded(bus.MatchSearchRequested.Request(), frame, refused)
	if err == nil {
		var correlationID string
		if asked.CorrelationId != nil {
			correlationID = *asked.CorrelationId
		}
		go u.search(asked.Payload, correlationID)
	}
}

// search runs one search, and says what it came to under the asker's id. A
// request that states no option of the search leaves it to the namespace.
func (u *MatchStateUnit) search(request api.MatchSearchRequest, correlationID string) {
	options := api.MatchSearchOptions{Limit: request.Limit, UseSemanticScoring: request.UseSemanticScoring}
	found, err := u.client.Match.Search(request.ResourceId, request.ReferenceId, request.Context, options).Wait(u.alive)
	u.mu.Lock()
	defer u.mu.Unlock()
	if u.closed {
		return
	}
	answer := xynolog.Envelope{CorrelationID: correlationID}
	if err != nil {
		_ = xynolog.Publish(u.client.Bus, bus.MatchSearchFailed, api.MatchSearchFailed{ReferenceId: request.ReferenceId, Message: err.Error()}, answer)
		return
	}
	_ = xynolog.Publish(u.client.Bus, bus.MatchSearchResults, found, answer)
}

// Close ends the unit: the searches under way are abandoned, and nothing
// more is heard or said. Closing twice is closing once.
func (u *MatchStateUnit) Close() {
	u.mu.Lock()
	defer u.mu.Unlock()
	u.close()
}
