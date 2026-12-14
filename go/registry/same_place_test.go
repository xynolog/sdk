package registry

// When a registry takes two endpoints for one place, the order it shows the
// resources open in a knowledge base in, what activating a knowledge base
// does, and what signing out of one and removing one do, as every SDK takes
// them (session/registry-cases.json).

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"slices"
	"testing"
	"time"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/internal/required"
	"github.com/xynolog/sdk/go/protocoldata"
)

// endpointOf is an endpoint a row states.
func endpointOf(t *testing.T, stated json.RawMessage) api.KbEndpoint {
	t.Helper()
	var at api.KbEndpoint
	if err := json.Unmarshal(stated, &at); err != nil {
		t.Fatal(err)
	}
	return at
}

func TestOnePlaceIsTheTables(t *testing.T) {
	table := protocoldata.LoadSessionRegistryCases(protocolroot.Root)
	if len(table.Cases) == 0 {
		t.Fatal("the table states no cases")
	}
	for _, row := range table.Cases {
		one, other := endpointOf(t, row.One), endpointOf(t, row.Other)
		if got := samePlace(one, other); got != row.SamePlace {
			t.Errorf("%s: one place is %v, want %v", row.Why, got, row.SamePlace)
		}
		if got := samePlace(other, one); got != row.SamePlace {
			t.Errorf("%s, the other way round: one place is %v, want %v", row.Why, got, row.SamePlace)
		}
	}
}

func TestTheOrderOpenResourcesAreShownInIsTheTables(t *testing.T) {
	table := protocoldata.LoadSessionRegistryCases(protocolroot.Root)
	if len(table.OpenResourceOrder) == 0 {
		t.Fatal("the table states no order of open resources")
	}
	for _, row := range table.OpenResourceOrder {
		stated, err := json.Marshal(row.Open)
		if err != nil {
			t.Fatal(err)
		}
		open, ok := required.ReadAs[[]api.OpenResource](stated)
		if !ok {
			t.Fatalf("%s: the open resources do not read as a registry keeps them", row.Why)
		}
		var shown []string
		for _, resource := range SortOpenResources(open) {
			shown = append(shown, resource.Id.String())
		}
		if !slices.Equal(shown, row.Shown) {
			t.Errorf("%s: shown %v, want %v", row.Why, shown, row.Shown)
		}
	}
}

// unreached is the factory of a registry whose knowledge bases are never
// reached: each session it is asked for is refused, as one it cannot reach is.
type unreached struct{}

func (unreached) Session(_ context.Context, options SessionFactoryOptions) (*xynolog.Session, func(), error) {
	return nil, nil, &xynolog.SessionError{Code: api.SessionErrorCodeConstructFailed, Message: "never reached", KbID: options.Kb.Id}
}

func (unreached) Revoke(context.Context, api.StoredSession) {}

// activeOf is an active id as a row states it: "" for none.
func activeOf(id *string) string {
	if id == nil {
		return ""
	}
	return *id
}

func TestActivatingAKnowledgeBaseIsTheTables(t *testing.T) {
	table := protocoldata.LoadSessionRegistryCases(protocolroot.Root)
	if len(table.Activations) == 0 {
		t.Fatal("the table states no activations")
	}
	for _, row := range table.Activations {
		storage := xynolog.NewMemoryStorage()
		kbs := registeredOn(t, row.Registered)
		if err := SaveKnowledgeBases(storage, kbs); err != nil {
			t.Fatal(err)
		}
		if row.Active != nil {
			if err := storage.Set(ActiveKey, *row.Active); err != nil {
				t.Fatal(err)
			}
		}
		b, err := NewXynologBrowser(XynologBrowserConfig{Storage: storage, SessionFactory: unreached{}})
		if err != nil {
			t.Fatal(err)
		}
		// A registry holding entries makes the first active: none is active once it is asked for none.
		if row.Active == nil {
			if err := b.SetActiveKb(""); err != nil {
				t.Fatal(err)
			}
		}
		if got := b.ActiveKbId().Value(); got != activeOf(row.Active) {
			t.Fatalf("%s: %q is active before, want %q", row.Why, got, activeOf(row.Active))
		}

		err = b.SetActiveKb(row.Activates)
		var unknown *UnknownKbError
		var coded xynolog.CodedError
		switch {
		case row.Refused && (!errors.As(err, &unknown) || unknown.KbID != row.Activates):
			t.Errorf("%s: activating %q gave %v, want the refusal naming it", row.Why, row.Activates, err)
		case row.Refused && errors.As(err, &coded):
			t.Errorf("%s: the refusal of %q carries the code %q, and a caller's mistake has none", row.Why, row.Activates, coded.ErrorCode())
		case !row.Refused && err != nil:
			t.Errorf("%s: activating %q gave %v", row.Why, row.Activates, err)
		}
		if got := b.ActiveKbId().Value(); got != activeOf(row.ActiveAfter) {
			t.Errorf("%s: %q is active after, want %q", row.Why, got, activeOf(row.ActiveAfter))
		}
		kept, has := storage.Get(ActiveKey)
		if has != (row.ActiveAfter != nil) || kept != activeOf(row.ActiveAfter) {
			t.Errorf("%s: %q (%v) is kept as active, want %q", row.Why, kept, has, activeOf(row.ActiveAfter))
		}
		if got := LoadKnowledgeBases(storage); len(got) != len(kbs) {
			t.Errorf("%s: %d knowledge bases are kept after, want %d", row.Why, len(got), len(kbs))
		}
		if err := b.Close(); err != nil {
			t.Fatal(err)
		}
	}
}

// revoking is a factory whose knowledge bases are never reached, which says
// each sign-in it is asked to revoke.
type revoking struct {
	unreached
	revoked chan api.StoredSession
}

func (r revoking) Revoke(_ context.Context, signIn api.StoredSession) { r.revoked <- signIn }

// signInOf is a sign-in stored for id, told apart by its refresh token.
func signInOf(id string) api.StoredSession {
	return api.StoredSession{Access: "an-access-token", Refresh: "r-" + id, ClientId: "xynolog-browser", TokenEndpoint: "https://issuer.test/token"}
}

// registeredOn is entries of ids, each at its own gateway.
func registeredOn(t *testing.T, ids []string) []api.KnowledgeBase {
	t.Helper()
	var kbs []api.KnowledgeBase
	for i, id := range ids {
		var at api.KbEndpoint
		if err := at.From(api.HttpEndpoint{Host: fmt.Sprintf("kb%d.example", i), Kind: api.HttpEndpointKindHttp, Port: 443, Protocol: api.HttpEndpointProtocolHttps}); err != nil {
			t.Fatal(err)
		}
		did, err := api.ParseKbDid(fmt.Sprintf("did:web:kb%d.example", i))
		if err != nil {
			t.Fatal(err)
		}
		kbs = append(kbs, api.KnowledgeBase{Id: id, Label: id, Did: did, Endpoint: at})
	}
	return kbs
}

func TestSigningOutOfAndRemovingAKnowledgeBaseIsTheTables(t *testing.T) {
	table := protocoldata.LoadSessionRegistryCases(protocolroot.Root)
	if len(table.Forgets) == 0 {
		t.Fatal("the table states no sign-outs or removals")
	}
	for _, row := range table.Forgets {
		storage := xynolog.NewMemoryStorage()
		kbs := registeredOn(t, row.Registered)
		if err := SaveKnowledgeBases(storage, kbs); err != nil {
			t.Fatal(err)
		}
		for _, id := range row.Stored {
			if err := StoreSession(storage, id, signInOf(id)); err != nil {
				t.Fatal(err)
			}
		}
		if row.Active != nil {
			if err := storage.Set(ActiveKey, *row.Active); err != nil {
				t.Fatal(err)
			}
		}
		factory := revoking{revoked: make(chan api.StoredSession, len(row.Stored)+1)}
		b, err := NewXynologBrowser(XynologBrowserConfig{Storage: storage, SessionFactory: factory})
		if err != nil {
			t.Fatal(err)
		}
		// A registry holding entries brings one up as it is made: the row starts once that is over, its session refused.
		if len(kbs) > 0 {
			ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
			refused := false
			for range b.Errors(ctx) {
				refused = true
				break
			}
			cancel()
			if !refused {
				t.Fatalf("%s: the registry did not finish bringing up the active knowledge base", row.Why)
			}
		}
		if row.Active == nil {
			if err := b.SetActiveKb(""); err != nil {
				t.Fatal(err)
			}
		}

		switch row.By {
		case protocoldata.SessionRegistryCasesBySignOut:
			err = b.SignOut(row.Forgets)
		case protocoldata.SessionRegistryCasesByRemoval:
			err = b.RemoveKb(row.Forgets)
		default:
			t.Fatalf("%s: by %q is none this runner knows", row.Why, row.By)
		}
		var unknown *UnknownKbError
		var coded xynolog.CodedError
		switch {
		case row.Refused && (!errors.As(err, &unknown) || unknown.KbID != row.Forgets):
			t.Errorf("%s: forgetting %q by %s gave %v, want the refusal naming it", row.Why, row.Forgets, row.By, err)
		case row.Refused && errors.As(err, &coded):
			t.Errorf("%s: the refusal of %q carries the code %q, and a caller's mistake has none", row.Why, row.Forgets, coded.ErrorCode())
		case !row.Refused && err != nil:
			t.Errorf("%s: forgetting %q by %s gave %v", row.Why, row.Forgets, row.By, err)
		}

		var registered, kept []string
		for _, kb := range b.KnowledgeBases().Value() {
			registered = append(registered, kb.Id)
		}
		for _, kb := range LoadKnowledgeBases(storage) {
			kept = append(kept, kb.Id)
		}
		if !slices.Equal(registered, row.RegisteredAfter) || !slices.Equal(kept, row.RegisteredAfter) {
			t.Errorf("%s: %v are registered and %v kept after, want %v", row.Why, registered, kept, row.RegisteredAfter)
		}
		for _, id := range slices.Concat(row.Registered, row.Stored, []string{row.Forgets}) {
			if _, stored := storage.Get(SessionKey(id)); stored != slices.Contains(row.StoredAfter, id) {
				t.Errorf("%s: a sign-in is stored for %q after: %v, want %v", row.Why, id, stored, !stored)
			}
		}
		if got := b.ActiveKbId().Value(); got != activeOf(row.ActiveAfter) {
			t.Errorf("%s: %q is active after, want %q", row.Why, got, activeOf(row.ActiveAfter))
		}
		active, has := storage.Get(ActiveKey)
		if has != (row.ActiveAfter != nil) || active != activeOf(row.ActiveAfter) {
			t.Errorf("%s: %q (%v) is kept as active, want %q", row.Why, active, has, activeOf(row.ActiveAfter))
		}
		// Each sign-in the row forgets, one stored before and not after, is
		// revoked at its issuer, by a removal as by a sign-out, though no entry
		// is held of it.
		var forgotten []string
		for _, id := range row.Stored {
			if !slices.Contains(row.StoredAfter, id) {
				forgotten = append(forgotten, signInOf(id).Refresh)
			}
		}
		for range forgotten {
			select {
			case revoked := <-factory.revoked:
				if !slices.Contains(forgotten, revoked.Refresh) {
					t.Errorf("%s: the sign-in revoked is %q, which the row keeps", row.Why, revoked.Refresh)
				}
			case <-time.After(5 * time.Second):
				t.Errorf("%s: of the sign-ins it forgot, %v, one was never revoked", row.Why, forgotten)
			}
		}
		if err := b.Close(); err != nil {
			t.Fatal(err)
		}
		select {
		case revoked := <-factory.revoked:
			t.Errorf("%s: %q was revoked, and the row forgets no more than %v", row.Why, revoked.Refresh, forgotten)
		default:
		}
	}
}
