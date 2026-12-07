package xynolog

// What a session does, by the session table every SDK runs
// (session/cases.json, startup and refusal): what it renews and whom it asks,
// how it ends, and what it says. The session asks a gateway who its token is
// as a session over a kept sign-in asks it, and its asks are counted as the
// requests that gateway is sent, never as the calls the session makes; each
// renewal is scripted, and holds to being handed the token it renews.

import (
	"context"
	"errors"
	"fmt"
	"net/http"
	"net/http/httptest"
	"slices"
	"sync"
	"testing"
	"time"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

// sessionRow is what a startup or a refusal row states of what the session
// does: how its issuer answers each renewal, the asks and renewals it makes,
// how it ends, what it tells and says, and whether the sign-in is kept.
type sessionRow struct {
	why      string
	issuer   []protocoldata.SessionCasesIssuerItem
	asks     int
	renewals int
	ends     protocoldata.SessionCasesEnds
	told     *protocoldata.SessionCasesSessionEndReason
	says     *string
	kept     bool
}

func readSessionRows(t *testing.T) (startup []protocoldata.SessionCasesStartupItem, refusal []protocoldata.SessionCasesRefusalItem) {
	t.Helper()
	table := protocoldata.LoadSessionCases(protocolroot.Root)
	if len(table.Startup) < 10 || len(table.Refusal) < 4 {
		t.Fatalf("the table states %d startup and %d refusal rows: it was not read", len(table.Startup), len(table.Refusal))
	}
	return table.Startup, table.Refusal
}

// lasting is a JWT that expires lifetime from now, told apart by n.
func lasting(t *testing.T, lifetime time.Duration, n int) string {
	now := time.Now()
	return aToken(t, map[string]any{"iat": now.Unix(), "exp": now.Add(lifetime).Unix(), "n": n})
}

// scripted is the nth answer of script, whose last answer repeats.
func scripted[A any](script []A, n int) A { return script[min(n, len(script)-1)] }

// tableGateway answers each ask of who a token is as its script says, the
// last answer repeating: `accepts`, with a name told apart from every other
// answer's; `refuses`, a 401; `unreachable`, a 503, an answer, so that no ask
// is sent again. It counts each request it is sent.
type tableGateway struct {
	server *httptest.Server

	mu     sync.Mutex
	script []protocoldata.SessionCasesGatewayItem
	asked  int
	// named is the name it last said a token is.
	named string
}

func newTableGateway(t *testing.T, script []protocoldata.SessionCasesGatewayItem) *tableGateway {
	g := &tableGateway{script: script}
	g.server = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != RouteGetCurrentUser.Path {
			http.NotFound(w, r)
			return
		}
		g.mu.Lock()
		answer := scripted(g.script, g.asked)
		g.asked++
		name := fmt.Sprintf("Alice %d", g.asked)
		if answer == protocoldata.SessionCasesGatewayItemAccepts {
			g.named = name
		}
		g.mu.Unlock()
		switch answer {
		case protocoldata.SessionCasesGatewayItemAccepts:
			writeJSON(w, http.StatusOK, map[string]any{"did": "did:web:example.org:users:alice", "email": "a@example.com", "domain": "example.org", "name": name, "image": nil})
		case protocoldata.SessionCasesGatewayItemRefuses:
			writeJSON(w, http.StatusUnauthorized, map[string]any{"error": "Invalid token"})
		case protocoldata.SessionCasesGatewayItemUnreachable:
			writeJSON(w, http.StatusServiceUnavailable, map[string]any{"error": "Service unavailable"})
		default:
			panic(fmt.Sprintf("the gateway %s", answer))
		}
	}))
	t.Cleanup(g.server.Close)
	return g
}

func (g *tableGateway) counted() (asked int, named string) {
	g.mu.Lock()
	defer g.mu.Unlock()
	return g.asked, g.named
}

// fromTheIssuer is how a renewal fails at an issuer that answers status, or
// closes the connection answering nothing when status is 0: what
// Issuer.Refresh returns.
func fromTheIssuer(t *testing.T, status int) error {
	t.Helper()
	issuer := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if status == 0 {
			conn, _, err := w.(http.Hijacker).Hijack()
			if err != nil {
				panic(err)
			}
			_ = conn.Close()
			return
		}
		writeJSON(w, status, map[string]any{"error": "invalid_grant", "error_description": "Token is not active"})
	}))
	defer issuer.Close()
	_, err := Issuer{HTTP: &http.Client{}, Timing: quickTiming()}.Refresh(context.Background(), issuer.URL+"/token", ScriptClientID, "a-refresh-token")
	if err == nil {
		t.Fatalf("an issuer that answers %d renewed", status)
	}
	return err
}

// tableSession is a session of a row: started on the token stored, asking
// the gateway, renewing as the row's issuer answers, and what it did.
type tableSession struct {
	*Session
	gateway *tableGateway
	kept    *MemorySignIn
	token   *Variable[string]

	mu        sync.Mutex
	renewals  []renewal // what refresh answers, in order; nothing once they are spent
	renewed   int
	handed    []string
	told      []api.SessionEndReason
	said      []string
	saidEnded chan struct{}
	closed    func()
}

// renewal is what a scripted refresh answers: a token, or why there is none.
type renewal struct {
	token string
	err   error
}

// startTable starts a session on stored ("" for none), asking the gateway
// whose script is asked, and renewing with renewals.
func startTable(t *testing.T, stored string, asked []protocoldata.SessionCasesGatewayItem, renewals []renewal) *tableSession {
	t.Helper()
	s := &tableSession{gateway: newTableGateway(t, asked), kept: &MemorySignIn{}, token: NewVariable(""), renewals: renewals, saidEnded: make(chan struct{})}
	if stored != "" {
		if err := s.kept.Keep(context.Background(), api.StoredSession{Access: api.AccessToken(stored), Refresh: "a-refresh-token", ClientId: ScriptClientID, TokenEndpoint: "https://issuer.test/token"}); err != nil {
			t.Fatal(err)
		}
	}
	wire := newWorkerWire()
	client := NewClient(ClientConfig{Transport: wire, Timing: DefaultClientTiming()})
	session, err := StartSession(context.Background(), SessionConfig{
		Kb: api.KbTarget{Id: "kb-alpha"}, Client: client, Token: s.token, Kept: s.kept,
		Refresh:  s.refresh,
		Validate: asking(s.gateway.server.URL, &http.Client{}, quickTiming(), nil),
		OnAuthFailed: func(reason api.SessionEndReason) {
			s.mu.Lock()
			defer s.mu.Unlock()
			s.told = append(s.told, reason)
		},
		Timing: quickTiming(),
	})
	if err != nil {
		client.Close()
		wire.Close()
		t.Fatal(err)
	}
	s.Session = session
	errs := session.Errors()
	go func() {
		defer close(s.saidEnded)
		for failure := range errs {
			var own *SessionError
			if errors.As(failure, &own) {
				s.mu.Lock()
				s.said = append(s.said, string(own.Code))
				s.mu.Unlock()
			}
		}
	}()
	s.closed = sync.OnceFunc(func() {
		client.Close()
		session.Close()
		wire.Close()
	})
	t.Cleanup(s.closed)
	ready, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	if err := session.Ready(ready); err != nil {
		t.Fatalf("the session was not ready: %v", err)
	}
	return s
}

func (s *tableSession) refresh(_ context.Context, renewing string) (string, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.renewed++
	s.handed = append(s.handed, renewing)
	if len(s.renewals) == 0 {
		return "", nil
	}
	answer := s.renewals[0]
	s.renewals = s.renewals[1:]
	return answer.token, answer.err
}

// renewalsOf is what the row's issuer answers each of its renewals, each
// renewed token told apart by tokenOf.
func renewalsOf(t *testing.T, row sessionRow, tokenOf func(n int) string) []renewal {
	var renewals []renewal
	for n := range row.renewals {
		switch answer := scripted(row.issuer, n); answer {
		case protocoldata.SessionCasesIssuerItemRenews:
			renewals = append(renewals, renewal{token: tokenOf(n)})
		case protocoldata.SessionCasesIssuerItemRefuses:
			renewals = append(renewals, renewal{err: fromTheIssuer(t, http.StatusBadRequest)})
		case protocoldata.SessionCasesIssuerItemUnreachable:
			renewals = append(renewals, renewal{err: fromTheIssuer(t, 0)})
		default:
			t.Fatalf("%s: the issuer %s", row.why, answer)
		}
	}
	return renewals
}

func (s *tableSession) ends() protocoldata.SessionCasesEnds {
	if s.token.Value() == "" {
		return protocoldata.SessionCasesEndsSignedOut
	}
	if s.User().Value() == nil {
		return protocoldata.SessionCasesEndsUnconfirmed
	}
	return protocoldata.SessionCasesEndsSignedIn
}

// isAsStated holds the session to the row, asked counted from the gateway's
// askedBefore-th request, and each of its renewals to being handed renews,
// the token it renews: the token the row stored, at the start, or the one
// its session started on, at a refusal.
func (s *tableSession) isAsStated(t *testing.T, row sessionRow, askedBefore int, renews string) {
	t.Helper()
	asked, named := s.gateway.counted()
	s.mu.Lock()
	renewed, handed := s.renewed, slices.Clone(s.handed)
	s.mu.Unlock()
	if asked-askedBefore != row.asks || renewed != row.renewals {
		t.Errorf("%s: the gateway was sent %d requests and %d renewals were made, want %d and %d", row.why, asked-askedBefore, renewed, row.asks, row.renewals)
	}
	for n, each := range handed {
		if each != renews {
			t.Errorf("%s: renewal #%d was handed %q, want the token it renews", row.why, n+1, each)
		}
	}
	if got := s.ends(); got != row.ends {
		t.Errorf("%s: ended %s, want %s", row.why, got, row.ends)
	}
	if user := s.User().Value(); row.ends == protocoldata.SessionCasesEndsSignedIn && (user == nil || user.Name == nil || *user.Name != named) {
		t.Errorf("%s: signed in as someone the gateway did not last say the token is", row.why)
	}
	s.closed()
	select {
	case <-s.saidEnded:
	case <-time.After(10 * time.Second):
		t.Fatal("the session's errors stream did not end once the session was closed")
	}
	s.mu.Lock()
	told, said := slices.Clone(s.told), slices.Clone(s.said)
	s.mu.Unlock()
	var wantTold []api.SessionEndReason
	if row.told != nil {
		wantTold = []api.SessionEndReason{api.SessionEndReason(*row.told)}
	}
	if !slices.Equal(told, wantTold) {
		t.Errorf("%s: told %v, want %v", row.why, told, wantTold)
	}
	var wantSaid []string
	if row.says != nil {
		wantSaid = []string{*row.says}
	}
	if !slices.Equal(said, wantSaid) {
		t.Errorf("%s: said %v, want %v", row.why, said, wantSaid)
	}
	_, kept, err := s.kept.Held(context.Background())
	if err != nil {
		t.Fatal(err)
	}
	if kept != row.kept {
		t.Errorf("%s: kept is %v, want %v", row.why, kept, row.kept)
	}
}

func TestASessionStartsAsTheTableStates(t *testing.T) {
	startup, _ := readSessionRows(t)
	for _, row := range startup {
		stated := sessionRow{row.Why, row.Issuer, row.Asks, row.Renewals, row.Ends, row.Told, row.Error, row.Kept}
		t.Run(row.Why, func(t *testing.T) {
			stored := map[protocoldata.SessionCasesStored]string{
				protocoldata.SessionCasesStoredNone:      "",
				protocoldata.SessionCasesStoredUnexpired: lasting(t, time.Hour, 0),
				protocoldata.SessionCasesStoredExpired:   lasting(t, -time.Minute, 0),
			}[row.Stored]
			s := startTable(t, stored, row.Gateway, renewalsOf(t, stated, func(n int) string { return lasting(t, time.Hour, n+1) }))
			s.isAsStated(t, stated, 0, stored)
		})
	}
}

func TestARefusedSessionRenewsAndAsksAsTheTableStates(t *testing.T) {
	_, refusal := readSessionRows(t)
	for _, row := range refusal {
		stated := sessionRow{row.Why, row.Issuer, row.Asks, row.Renewals, row.Ends, row.Told, row.Error, row.Kept}
		t.Run(row.Why, func(t *testing.T) {
			// The session starts signed in: the gateway accepts the kept token.
			// Then the row's answers.
			startedOn := lasting(t, time.Hour, 0)
			s := startTable(t, startedOn, append([]protocoldata.SessionCasesGatewayItem{protocoldata.SessionCasesGatewayItemAccepts}, row.Gateway...), renewalsOf(t, stated, func(int) string { return lasting(t, time.Hour, 1) }))
			if got := s.ends(); got != protocoldata.SessionCasesEndsSignedIn {
				t.Fatalf("the session started %s, not signed in", got)
			}
			var refused string
			switch row.Refused {
			case protocoldata.SessionCasesRefusedHeld:
				refused = s.token.Value()
			case protocoldata.SessionCasesRefusedReplaced:
				refused = lasting(t, time.Hour, -1)
			default:
				t.Fatalf("%s: the gateway refused a token the table calls %q", row.Why, row.Refused)
			}
			given, ok := s.Refresh(context.Background(), refused)
			if ok != row.Given {
				t.Errorf("%s: refresh gave a token: %v, want %v", row.Why, ok, row.Given)
			}
			if ok && given != s.token.Value() {
				t.Errorf("%s: refresh gave a token that is not the session's", row.Why)
			}
			s.isAsStated(t, stated, 1, startedOn)
		})
	}
}
