package registry

// When a registry takes two endpoints for one place, the order it shows the
// resources open in a knowledge base in, and what activating a knowledge base
// does, as every SDK takes them
// (protocol/specs/src/session/registry-cases.json).

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"slices"
	"testing"
	"time"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/required"
)

type registryCases struct {
	Cases []struct {
		Why       string         `json:"why"`
		One       api.KbEndpoint `json:"one"`
		Other     api.KbEndpoint `json:"other"`
		SamePlace bool           `json:"samePlace"`
	} `json:"cases"`
	OpenResourceOrder []struct {
		Why   string          `json:"why"`
		Open  json.RawMessage `json:"open"`
		Shown []string        `json:"shown"`
	} `json:"openResourceOrder"`
	Activations []struct {
		Why         string   `json:"why"`
		Registered  []string `json:"registered"`
		Active      *string  `json:"active"`
		Activates   string   `json:"activates"`
		Refused     bool     `json:"refused"`
		ActiveAfter *string  `json:"activeAfter"`
	} `json:"activations"`
}

func readRegistryCases(t *testing.T) registryCases {
	t.Helper()
	b, err := os.ReadFile(filepath.Join("..", "..", "protocol", "specs", "src", "session", "registry-cases.json"))
	if err != nil {
		t.Fatal(err)
	}
	var table registryCases
	if err := json.Unmarshal(b, &table); err != nil {
		t.Fatal(err)
	}
	return table
}

func TestOnePlaceIsTheTables(t *testing.T) {
	table := readRegistryCases(t)
	if len(table.Cases) == 0 {
		t.Fatal("the table states no cases")
	}
	for _, row := range table.Cases {
		if got := samePlace(row.One, row.Other); got != row.SamePlace {
			t.Errorf("%s: one place is %v, want %v", row.Why, got, row.SamePlace)
		}
		if got := samePlace(row.Other, row.One); got != row.SamePlace {
			t.Errorf("%s, the other way round: one place is %v, want %v", row.Why, got, row.SamePlace)
		}
	}
}

func TestTheOrderOpenResourcesAreShownInIsTheTables(t *testing.T) {
	table := readRegistryCases(t)
	if len(table.OpenResourceOrder) == 0 {
		t.Fatal("the table states no order of open resources")
	}
	for _, row := range table.OpenResourceOrder {
		open, ok := required.ReadAs[[]api.OpenResource](row.Open)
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
	table := readRegistryCases(t)
	if len(table.Activations) == 0 {
		t.Fatal("the table states no activations")
	}
	for _, row := range table.Activations {
		storage := xynolog.NewMemoryStorage()
		var kbs []api.KnowledgeBase
		for i, id := range row.Registered {
			var at api.KbEndpoint
			if err := at.From(api.HttpEndpoint{Host: fmt.Sprintf("kb%d.example", i), Kind: api.HttpEndpointKindHttp, Port: 443, Protocol: api.HttpEndpointProtocolHttps}); err != nil {
				t.Fatal(err)
			}
			kbs = append(kbs, api.KnowledgeBase{Id: id, Label: id, Did: fmt.Sprintf("did:web:kb%d.example", i), Endpoint: at})
		}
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
