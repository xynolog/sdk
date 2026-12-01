package registry_test

// What a registry does when another context writes what it keeps, as every
// SDK takes it (protocol/specs/src/session/registry-cases.json, its
// writtenElsewhere, openWrittenElsewhere and viewedWrittenElsewhere). Apart
// from same_place_test.go, which runs the table's other cases within the
// package: these need xynologtest's shared storage and sessions, which import
// it.

import (
	"encoding/json"
	"os"
	"path/filepath"
	"slices"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/required"
	"github.com/xynolog/sdk/go/registry"
)

type writtenElsewhereCases struct {
	WrittenElsewhere []struct {
		Why             string   `json:"why"`
		Registered      []string `json:"registered"`
		Stored          []string `json:"stored"`
		Active          *string  `json:"active"`
		RegisteredThen  []string `json:"registeredThen"`
		StoredThen      []string `json:"storedThen"`
		ActiveThen      *string  `json:"activeThen"`
		Rewritten       []string `json:"rewritten"`
		RegisteredAfter []string `json:"registeredAfter"`
		ActiveAfter     *string  `json:"activeAfter"`
		SessionAfter    bool     `json:"sessionAfter"`
	} `json:"writtenElsewhere"`
	OpenWrittenElsewhere []struct {
		Why     string          `json:"why"`
		Open    json.RawMessage `json:"open"`
		Written *string         `json:"written"`
		Shown   []string        `json:"shown"`
	} `json:"openWrittenElsewhere"`
	ViewedWrittenElsewhere []struct {
		Why         string  `json:"why"`
		Viewed      *string `json:"viewed"`
		Written     *string `json:"written"`
		ViewedAfter *string `json:"viewedAfter"`
	} `json:"viewedWrittenElsewhere"`
}

func readWrittenElsewhereCases(t *testing.T) writtenElsewhereCases {
	t.Helper()
	b, err := os.ReadFile(filepath.Join("..", "..", "protocol", "specs", "src", "session", "registry-cases.json"))
	if err != nil {
		t.Fatal(err)
	}
	var table writtenElsewhereCases
	if err := json.Unmarshal(b, &table); err != nil {
		t.Fatal(err)
	}
	return table
}

// idOf is an id as a row states it: "" for none.
func idOf(id *string) string {
	if id == nil {
		return ""
	}
	return *id
}

// signInOf is a sign-in stored for id, told apart by its refresh token.
func signInOf(id string) api.StoredSession { return tokens("r-" + id) }

// registeredOn is entries of ids, each at a gateway of its own, which its id
// names.
func registeredOn(t *testing.T, ids []string) []api.KnowledgeBase {
	t.Helper()
	kbs := []api.KnowledgeBase{}
	for _, id := range ids {
		var at api.KbEndpoint
		if err := at.From(api.HttpEndpoint{Host: id + ".example", Kind: api.HttpEndpointKindHttp, Port: 443, Protocol: api.HttpEndpointProtocolHttps}); err != nil {
			t.Fatal(err)
		}
		kbs = append(kbs, api.KnowledgeBase{Id: id, Label: id, Did: "did:web:" + id + ".example", Endpoint: at})
	}
	return kbs
}

// kbIDs is the ids of knowledge bases, in order.
func kbIDs(kbs []api.KnowledgeBase) []string {
	var held []string
	for _, kb := range kbs {
		held = append(held, kb.Id)
	}
	return held
}

// writtenAs is a sign-in as the storage keeps it.
func writtenAs(signIn api.StoredSession) string { return string(marshal(signIn)) }

func TestWhatARegistryDoesWhenAnotherContextWritesWhatItKeepsIsTheTables(t *testing.T) {
	table := readWrittenElsewhereCases(t)
	if len(table.WrittenElsewhere) == 0 {
		t.Fatal("the table states nothing written elsewhere")
	}
	for _, row := range table.WrittenElsewhere {
		t.Run(row.Why, func(t *testing.T) {
			bubble(t, func(t *testing.T, w *world) {
				must(t, registry.SaveKnowledgeBases(w.storage, registeredOn(t, row.Registered)))
				for _, id := range row.Stored {
					must(t, registry.StoreSession(w.storage, id, signInOf(id)))
				}
				if row.Active != nil {
					must(t, w.storage.Set(registry.ActiveKey, *row.Active))
				}
				b := w.browser()
				// A registry brings up the active one's session as it is made,
				// whether or not a sign-in is stored for it; the row's is open
				// only when one is, and its own sign-out leaves it active with
				// none.
				var before *xynolog.Session
				if row.Active != nil {
					before = live(t, b)
					if !slices.Contains(row.Stored, *row.Active) {
						must(t, b.SignOut(*row.Active))
						before = nil
					}
				}
				if got := b.ActiveKbId().Value(); got != idOf(row.Active) {
					t.Fatalf("%q is active before, want %q", got, idOf(row.Active))
				}
				if held := b.ActiveSession().Value() != nil; held != (before != nil) {
					t.Fatalf("a session is held before: %v, want %v", held, before != nil)
				}

				there := w.storage.Context()
				for _, id := range row.Stored {
					if !slices.Contains(row.StoredThen, id) {
						must(t, there.Delete(registry.SessionKey(id)))
					}
				}
				for _, id := range row.StoredThen {
					if !slices.Contains(row.Stored, id) {
						must(t, there.Set(registry.SessionKey(id), writtenAs(signInOf(id))))
					}
				}
				if !slices.Equal(row.RegisteredThen, row.Registered) {
					must(t, registry.SaveKnowledgeBases(there, registeredOn(t, row.RegisteredThen)))
				}
				if idOf(row.ActiveThen) != idOf(row.Active) {
					if row.ActiveThen == nil {
						must(t, there.Delete(registry.ActiveKey))
					} else {
						must(t, there.Set(registry.ActiveKey, *row.ActiveThen))
					}
				}
				for _, id := range row.Rewritten {
					must(t, there.Set(registry.SessionKey(id), writtenAs(tokens("r-anew-"+id))))
				}
				// Each write is heard as it is made; what the registry does in
				// answer has run once nothing in the bubble can.
				settle()

				if b.SessionActivating().Value() {
					t.Error("an activation is still under way")
				}
				if got := kbIDs(b.KnowledgeBases().Value()); !slices.Equal(got, row.RegisteredAfter) {
					t.Errorf("%v are held after, want %v", got, row.RegisteredAfter)
				}
				if got := b.ActiveKbId().Value(); got != idOf(row.ActiveAfter) {
					t.Errorf("%q is active after, want %q", got, idOf(row.ActiveAfter))
				}
				after := b.ActiveSession().Value()
				if held := after != nil; held != row.SessionAfter {
					t.Errorf("a session is held after: %v, want %v", held, row.SessionAfter)
				}
				if before != nil && row.SessionAfter && idOf(row.ActiveAfter) == idOf(row.Active) && after != before {
					t.Error("the session held before did not go on")
				}
				// It keeps under ActiveKey only an activation of its own: another
				// context's write of it stays.
				keeps := row.ActiveThen
				if idOf(row.ActiveAfter) != idOf(row.Active) {
					keeps = row.ActiveAfter
				}
				kept, has := w.storage.Get(registry.ActiveKey)
				if has != (keeps != nil) || kept != idOf(keeps) {
					t.Errorf("%q (%v) is kept as active, want %q", kept, has, idOf(keeps))
				}
			})
		})
	}
}

// signedInTo is a registry over a storage holding kb-a registered, signed in
// to and active, and holding kept for kb-a under key, once its session is up
// and what its arrival checks has been checked; and another context's handle
// on the storage.
func signedInTo(t *testing.T, w *world, key string, kept json.RawMessage) (*registry.XynologBrowser, xynolog.SessionStorage) {
	t.Helper()
	must(t, registry.SaveKnowledgeBases(w.storage, registeredOn(t, []string{kbA})))
	must(t, registry.StoreSession(w.storage, kbA, signInOf(kbA)))
	must(t, w.storage.Set(registry.ActiveKey, kbA))
	must(t, w.storage.Set(key, string(marshal(map[string]json.RawMessage{kbA: kept}))))
	b := w.browser()
	live(t, b)
	return b, w.storage.Context()
}

// writtenElsewhere is another context writing written under key, or deleting
// the key for nil, and what the registry does in answer let run.
func writtenElsewhere(t *testing.T, there xynolog.SessionStorage, key string, written *string) {
	t.Helper()
	if written == nil {
		must(t, there.Delete(key))
	} else {
		must(t, there.Set(key, *written))
	}
	settle()
}

func TestWhatARegistryShowsOpenWhenAnotherContextWritesItIsTheTables(t *testing.T) {
	table := readWrittenElsewhereCases(t)
	if len(table.OpenWrittenElsewhere) == 0 {
		t.Fatal("the table states nothing open written elsewhere")
	}
	for _, row := range table.OpenWrittenElsewhere {
		t.Run(row.Why, func(t *testing.T) {
			bubble(t, func(t *testing.T, w *world) {
				resources, ok := required.ReadAs[[]api.OpenResource](row.Open)
				if !ok {
					t.Fatal("the open resources do not read as a registry keeps them")
				}
				opened := ids(registry.SortOpenResources(resources))
				b, there := signedInTo(t, w, registry.OpenResourcesByKbKey, row.Open)
				if got := open(b); !slices.Equal(got, opened) {
					t.Fatalf("%v are shown open before, want %v", got, opened)
				}

				writtenElsewhere(t, there, registry.OpenResourcesByKbKey, row.Written)

				if got := open(b); !slices.Equal(got, row.Shown) {
					t.Errorf("%v are shown open after, want %v", got, row.Shown)
				}
			})
		})
	}
}

func TestWhatARegistryHoldsAsLastViewedWhenAnotherContextWritesItIsTheTables(t *testing.T) {
	table := readWrittenElsewhereCases(t)
	if len(table.ViewedWrittenElsewhere) == 0 {
		t.Fatal("the table states nothing viewed written elsewhere")
	}
	for _, row := range table.ViewedWrittenElsewhere {
		t.Run(row.Why, func(t *testing.T) {
			bubble(t, func(t *testing.T, w *world) {
				b, there := signedInTo(t, w, registry.LastViewedResourceByKbKey, marshal(row.Viewed))
				if got := b.LastViewedResource().Value().String(); got != idOf(row.Viewed) {
					t.Fatalf("%q is last viewed before, want %q", got, idOf(row.Viewed))
				}

				writtenElsewhere(t, there, registry.LastViewedResourceByKbKey, row.Written)

				if got := b.LastViewedResource().Value().String(); got != idOf(row.ViewedAfter) {
					t.Errorf("%q is last viewed after, want %q", got, idOf(row.ViewedAfter))
				}
			})
		})
	}
}
