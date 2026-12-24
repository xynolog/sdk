package registry_test

// session/registry-errors-cases.json: how a registry reads the errors of each
// session it activates, as their one reader. Every row is run here, over a
// factory that reads none of its sessions' errors, and a difference fails.
//
// Two factories build the sessions. A session's own keep-failed and
// save-refused are said only by one whose client keeps what it holds, which
// xynolog.SessionFromKept makes over the stage's gateway (keepingSessions):
// every row that says any of the session's own errors, and closing, runs over
// it. A refusal for lack of permission among them is the gateway's refusal of
// a read of a resource's bytes, in the row's message, which the transport
// says as the gateway's words. A row of only the transport's failures runs
// over the scripted transport (startedSessions), which fails with exactly a
// row's code and message and does not renew a refused token itself, and
// whose renewal records the token it is handed: a renewal it records is the
// registry's, which no row allows.

import (
	"context"
	"fmt"
	"slices"
	"sync"
	"testing"
	"testing/synctest"
	"time"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
	"github.com/xynolog/sdk/go/registry"
	"github.com/xynolog/sdk/go/xynologtest"
)

// sessionErrorCodes is codes a row states, as the generated vocabulary's
// type, whose constants are errors/codes.json's codes.
func sessionErrorCodes(codes []string) []api.SessionErrorCode {
	var vocabulary []api.SessionErrorCode
	for _, code := range codes {
		vocabulary = append(vocabulary, api.SessionErrorCode(code))
	}
	return vocabulary
}

func TestTheRegistryErrorsCases(t *testing.T) {
	table := protocoldata.LoadSessionRegistryErrorsCases(protocolroot.Root)
	if len(table.Cases) == 0 || len(table.Closing) == 0 {
		t.Fatal("a part of the registry's errors cases has no rows")
	}
	t.Run("cases", func(t *testing.T) {
		for _, c := range table.Cases {
			t.Run(c.Why, func(t *testing.T) { runRegistryErrorsCase(t, c) })
		}
	})
	t.Run("closing", func(t *testing.T) {
		for _, row := range table.Closing {
			t.Run(row.Why, func(t *testing.T) { runRegistryClosing(t, row) })
		}
	})
}

func runRegistryErrorsCase(t *testing.T, c protocoldata.SessionRegistryErrorsCasesCasesItem) {
	if len(c.Said) == 0 || c.RegistryErrors == nil {
		t.Fatal("the case states nothing said, or no registryErrors")
	}
	failures := 0
	for _, each := range c.Said {
		switch {
		case each.Own != nil:
		case each.Transport != nil:
			failures++
		default:
			t.Fatal("the case says something that is neither one of the session's own errors nor a failure of its transport")
		}
	}
	if failures == len(c.Said) {
		runTransportFailuresCase(t, c)
	} else {
		runOwnErrorsCase(t, c)
	}
}

// ── The session's own errors, over the stage ────────────────────────────

// keepingSessions is a factory of sessions over the stage's gateway, made by
// xynolog.SessionFromKept over kept: each session's client keeps what it holds
// for the person kept names, in caches. It reads none of its sessions' errors.
type keepingSessions struct {
	stage  *stage
	kept   xynolog.SignInKept
	caches xynolog.SessionStorage
}

func (f keepingSessions) Session(ctx context.Context, options registry.SessionFactoryOptions) (*xynolog.Session, func(), error) {
	issuer := f.stage.issuerOf()
	return xynolog.SessionFromKept(ctx, xynolog.SessionFromKeptConfig{
		Kb:              api.KbTarget{Endpoint: options.Kb.Endpoint, Id: options.Kb.Id, Label: options.Kb.Label},
		Kept:            f.kept,
		HTTP:            issuer.HTTP,
		ClientTiming:    xynolog.DefaultClientTiming(),
		TransportTiming: issuer.Timing,
		Channels:        bus.BridgedChannels,
		Storage:         f.caches,
		OnAuthFailed:    options.Signals.NotifySessionEnded,
	})
}

func (keepingSessions) Revoke(context.Context, api.StoredSession) {}

// stagedRegistry is a registry of kb-a at the stage, its sessions built by
// factory, closed when the test ends.
func stagedRegistry(t *testing.T, s *stage, factory registry.SessionFactory) *registry.XynologBrowser {
	t.Helper()
	storage := xynolog.NewMemoryStorage()
	must(t, registry.SaveKnowledgeBases(storage, []api.KnowledgeBase{s.registered(t, kbA)}))
	browser, err := registry.NewXynologBrowser(registry.XynologBrowserConfig{Storage: storage, SessionFactory: factory})
	must(t, err)
	closedAtTheEnd(t, browser)
	return browser
}

// keptNamingAlice keeps in kept a sign-in of the stage's issuer that names
// alice, whom the stage's gateway names too.
func keptNamingAlice(ctx context.Context, t *testing.T, s *stage, kept xynolog.SignInKept) {
	t.Helper()
	person := alicesKey
	must(t, kept.Keep(ctx, s.heldSignIn(jwt(time.Hour), "r1", &person)))
}

// runOwnErrorsCase has kb-a's session over the stage say each of what the
// case says, its own errors and its transport's refusals for lack of
// permission. While its factory builds it, a keep-failed is its sign-in
// unable to record the person the gateway names. Once it is active, a
// save-refused is the caches refusing the save a fresh resource makes, a
// keep-failed its sign-in unable to be read at that save, and a refusal for
// lack of permission the gateway's refusal of a read of a resource's bytes.
// Each is read off the registry's errors, or said through the signals, before
// the next is made, since each own error needs a save of its own.
func runOwnErrorsCase(t *testing.T, c protocoldata.SessionRegistryErrorsCasesCasesItem) {
	s := newStage(t)
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	caches := &refusing{SharedStorage: xynologtest.NewSharedStorage()}
	readable := &unreadableSignIn{MemorySignIn: &xynolog.MemorySignIn{}}
	var kept xynolog.SignInKept
	switch c.While {
	case protocoldata.SessionRegistryErrorsCasesWhileOpening:
		for _, each := range c.Said {
			if each.Own == nil || api.SessionErrorCode(each.Own.Own) != api.SessionErrorCodeKeepFailed {
				t.Fatalf("this runner cannot have a session over the stage say %s as its factory builds it", marshal(each))
			}
		}
		kept = unrecordable{&xynolog.MemorySignIn{}}
	case protocoldata.SessionRegistryErrorsCasesWhileActive:
		kept = readable
	default:
		t.Fatalf("while %q is none this runner knows", c.While)
	}
	keptNamingAlice(ctx, t, s, kept)
	gate := gated{SessionFactory: keepingSessions{stage: s, kept: kept, caches: caches}, open: make(chan struct{})}
	browser := stagedRegistry(t, s, gate)
	heard := hearRegistry(ctx, browser)
	close(gate.open)
	session := liveOver(t, browser)
	refusals := watchPermissionRefusals(ctx, t, browser)

	codes := []api.SessionErrorCode{}
	for n, each := range c.Said {
		resource := id(fmt.Sprintf("res-%d", n+1))
		if each.Transport != nil {
			if code := api.TransportErrorCode(each.Transport.Transport); code != api.TransportErrorCodeForbidden {
				t.Fatalf("over the stage this runner has the gateway refuse a read for lack of permission only, not %s", code)
			}
			s.refuseRead(resource, each.Transport.Message)
			if _, err := session.Client().Browse.ResourceRepresentation(ctx, resource, nil); err == nil {
				t.Fatal("the gateway's refusal of a read was not met")
			}
			until(t, "the refusal for lack of permission is said", func() bool {
				return slices.ContainsFunc(refusals.said(), detailed(each.Transport.Message))
			})
			continue
		}
		own := api.SessionErrorCode(each.Own.Own)
		if c.While == protocoldata.SessionRegistryErrorsCasesWhileActive {
			switch own {
			case api.SessionErrorCodeSaveRefused:
				caches.sets.Store(true)
			case api.SessionErrorCodeKeepFailed:
				readable.unreadable.Store(true)
			default:
				t.Fatalf("this runner cannot have an active session say %s", own)
			}
			_, err := session.Client().Browse.Resource(resource).Fresh(ctx)
			must(t, err)
		}
		for {
			said := heard.next(t, string(own))
			codes = append(codes, said.Code)
			if said.Code == own {
				break
			}
		}
		caches.sets.Store(false)
	}

	holdSaid(t, c, codes, refusals.said())
	// Over the stage a renewal is a request of its issuer.
	s.mu.Lock()
	asked := len(s.tokenForms)
	s.mu.Unlock()
	if asked != 0 {
		t.Errorf("the issuer was asked for a token %d times; nothing renews the session", asked)
	}
}

// ── The transport's failures, over a scripted transport ─────────────────

// failingAsItBuilds is startedSessions whose session's transport fails with
// each of failures before the session is handed back: as its factory builds
// it, before the registry has read anything.
type failingAsItBuilds struct {
	*startedSessions
	failures []*xynolog.TransportError
}

func (f failingAsItBuilds) Session(ctx context.Context, options registry.SessionFactoryOptions) (*xynolog.Session, func(), error) {
	session, end, err := f.startedSessions.Session(ctx, options)
	if err != nil {
		return nil, nil, err
	}
	for _, failure := range f.failures {
		f.last().Fail(failure)
	}
	return session, end, nil
}

// runTransportFailuresCase has kb-a's session's scripted transport fail with
// each of the case's failures, and waits for the last's effect: a refusal for
// lack of permission said through the session's signals. Once the session is
// active each is read before the next is said, so each refusal said through
// the signals is seen; as its factory builds it, all are said before the
// registry reads any.
func runTransportFailuresCase(t *testing.T, c protocoldata.SessionRegistryErrorsCasesCasesItem) {
	last := c.Said[len(c.Said)-1].Transport
	if code := api.TransportErrorCode(last.Transport); code != api.TransportErrorCodeForbidden {
		t.Fatalf("a case whose last failure is %s has no effect this runner can wait for", code)
	}
	failures := make([]*xynolog.TransportError, len(c.Said))
	for i, each := range c.Said {
		failures[i] = &xynolog.TransportError{Code: api.TransportErrorCode(each.Transport.Transport), Message: each.Transport.Message}
	}
	bubble(t, func(t *testing.T, w *world) {
		w.with(kbOfA())
		person := alice()
		sessions := &startedSessions{who: &person, renewed: jwt(2 * time.Hour)}
		var factory registry.SessionFactory
		switch c.While {
		case protocoldata.SessionRegistryErrorsCasesWhileOpening:
			factory = failingAsItBuilds{startedSessions: sessions, failures: failures}
		case protocoldata.SessionRegistryErrorsCasesWhileActive:
			factory = sessions
		default:
			t.Fatalf("while %q is none this runner knows", c.While)
		}
		gate := gated{SessionFactory: factory, open: make(chan struct{})}
		browser, err := registry.NewXynologBrowser(registry.XynologBrowserConfig{Storage: w.storage, SessionFactory: gate})
		must(t, err)
		closedAtTheEnd(t, browser)
		ctx, cancel := context.WithTimeout(context.Background(), time.Minute)
		defer cancel()
		heard := hearRegistry(ctx, browser)
		close(gate.open)
		live(t, browser)
		refusals := watchPermissionRefusals(ctx, t, browser)
		if c.While == protocoldata.SessionRegistryErrorsCasesWhileActive {
			for _, failure := range failures {
				sessions.last().Fail(failure)
				settle()
			}
		}

		until(t, "the last refusal for lack of permission is said", func() bool {
			return slices.ContainsFunc(refusals.said(), detailed(last.Message))
		})
		settle()

		holdSaid(t, c, codesOf(heard.sofar()), refusals.said())
		if handed := sessions.renewals(); len(handed) != 0 {
			t.Errorf("the registry renewed the session, handing %v", handed)
		}
	})
}

// ── What a case holds ───────────────────────────────────────────────────

// hearRegistry is what a registry says on its errors, read from now until
// they end.
func hearRegistry(ctx context.Context, browser *registry.XynologBrowser) *hearing {
	h := &hearing{said: make(chan *xynolog.SessionError, 64), ended: make(chan struct{})}
	errs := browser.Errors(ctx)
	go func() {
		defer close(h.ended)
		for failure := range errs {
			h.said <- failure
		}
	}()
	return h
}

// permissionRefusals is each refusal for lack of permission said through the
// signals of a registry's live session, from when they are watched.
type permissionRefusals struct {
	mu   sync.Mutex
	told []api.PermissionDenied
}

func watchPermissionRefusals(ctx context.Context, t *testing.T, browser *registry.XynologBrowser) *permissionRefusals {
	t.Helper()
	signals := browser.ActiveSignals().Value()
	if signals == nil {
		t.Fatal("the registry shows no signals of a live session")
	}
	refusals := &permissionRefusals{}
	changes := signals.PermissionDenied().Changes(ctx)
	go func() {
		for refusal := range changes {
			if refusal == nil {
				continue
			}
			refusals.mu.Lock()
			refusals.told = append(refusals.told, *refusal)
			refusals.mu.Unlock()
		}
	}()
	return refusals
}

func (r *permissionRefusals) said() []api.PermissionDenied {
	r.mu.Lock()
	defer r.mu.Unlock()
	return slices.Clone(r.told)
}

// detailed is whether a refusal's detail is detail.
func detailed(detail string) func(api.PermissionDenied) bool {
	return func(refusal api.PermissionDenied) bool { return refusal.Detail != nil && *refusal.Detail == detail }
}

// holdSaid holds what the case says the registry made of what its session
// said, once the last of it had its effect: codes, said on the registry's
// errors, and refusals, said through the session's signals.
func holdSaid(t *testing.T, c protocoldata.SessionRegistryErrorsCasesCasesItem, codes []api.SessionErrorCode, refusals []api.PermissionDenied) {
	t.Helper()
	if !slices.Equal(codes, sessionErrorCodes(c.RegistryErrors)) {
		t.Errorf("the registry said %v on its errors; the case's are %v", codes, c.RegistryErrors)
	}
	switch {
	case c.PermissionDenied == nil:
		if len(refusals) != 0 {
			t.Errorf("the signals said %s; the case says no refusal for lack of permission", marshal(refusals))
		}
	case len(refusals) != 1 || !detailed(*c.PermissionDenied)(refusals[0]):
		t.Errorf("the signals said %s; the case says one refusal for lack of permission, %q", marshal(refusals), *c.PermissionDenied)
	}
}

// ── How a registry's close reads ────────────────────────────────────────

// runRegistryClosing has kb-a's session over the stage owe a save of a fresh
// resource, or nothing, to caches that refuse every write once the registry
// closes, and reads the registry's errors from its close until they end. On the
// test's own clock, which nothing moves between a read and the close: a save
// owed is made by the close.
func runRegistryClosing(t *testing.T, row protocoldata.SessionRegistryErrorsCasesClosingItem) {
	if row.RegistryErrors == nil {
		t.Fatal("the row states no registryErrors")
	}
	synctest.Test(t, func(t *testing.T) {
		s := bubbledStage(t)
		ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
		defer cancel()
		kept := &xynolog.MemorySignIn{}
		keptNamingAlice(ctx, t, s, kept)
		caches := &refusing{SharedStorage: xynologtest.NewSharedStorage()}
		browser := stagedRegistry(t, s, keepingSessions{stage: s, kept: kept, caches: caches})
		session := liveOver(t, browser)
		if row.Owed {
			_, err := session.Client().Browse.Resource(id("res-1")).Fresh(ctx)
			must(t, err)
			if session.Client().PersistenceSettled() {
				t.Fatal("the client owes no save before the registry closes")
			}
		} else {
			until(t, "the client owes nothing", session.Client().PersistenceSettled)
		}

		caches.sets.Store(true)
		caches.deletes.Store(true)
		caches.updates.Store(true)
		heard := hearRegistry(ctx, browser)
		must(t, browser.Close())

		codes := codesOf(heard.rest(t))
		if ctx.Err() != nil {
			t.Fatal("the registry's errors did not end once it closed: what ended them was the wait")
		}
		if !slices.Equal(codes, sessionErrorCodes(row.RegistryErrors)) {
			t.Errorf("from its close until its errors ended the registry said %v; the row's are %v", codes, row.RegistryErrors)
		}
	})
}
