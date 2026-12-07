package once_test

// net/http sends a GET again by itself when a connection it reused closes
// before any answer. Counted where a server receives them, over a connection
// a first answer left open: a request sent once reaches it once.

import (
	"context"
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"net/http/httptest"
	"sync"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/discovery"
	"github.com/xynolog/sdk/go/internal/once"
)

// hangingUp is a server that closes the connection of a request for a path
// in silent unanswered once it has read its head, answers one for /moved
// with a 307 to /document, and answers each other with a JSON document; it
// counts each request by its path, and keeps the connection the first came
// over.
type hangingUp struct {
	*httptest.Server
	silent string
	mu     sync.Mutex
	asked  map[string]int
	over   map[string]string
}

func newHangingUp(t *testing.T, silent string, answer func(path string) any) *hangingUp {
	t.Helper()
	h := &hangingUp{silent: silent, asked: map[string]int{}, over: map[string]string{}}
	h.Server = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		h.mu.Lock()
		h.asked[r.URL.Path]++
		if _, kept := h.over[r.URL.Path]; !kept {
			h.over[r.URL.Path] = r.RemoteAddr
		}
		h.mu.Unlock()
		switch r.URL.Path {
		case silent:
			connection, _, err := http.NewResponseController(w).Hijack()
			if err != nil {
				panic(err)
			}
			_ = connection.Close()
		case "/moved":
			http.Redirect(w, r, "/document", http.StatusTemporaryRedirect)
		default:
			w.Header().Set("Content-Type", "application/json")
			_ = json.NewEncoder(w).Encode(answer(r.URL.Path))
		}
	}))
	t.Cleanup(h.Close)
	return h
}

func (h *hangingUp) sent(path string) int {
	h.mu.Lock()
	defer h.mu.Unlock()
	return h.asked[path]
}

// sentOverWarmed fails t unless the first request for path came over the
// connection /warm left open: one a request was sent over before, the only
// one net/http resends over.
func (h *hangingUp) sentOverWarmed(t *testing.T, path string) {
	t.Helper()
	h.mu.Lock()
	defer h.mu.Unlock()
	if h.over[path] != h.over["/warm"] {
		t.Fatalf("%s came over %s, not over %s, the connection /warm left open", path, h.over[path], h.over["/warm"])
	}
}

// warmed is a client with a connection to h that a first answer left open.
// Its body is read to the end: net/http has the connection back among its
// idle ones before that read returns. A body closed unread is drained after
// Close returns, so a request sent then can find no idle connection and dial
// its own.
func warmed(t *testing.T, h *hangingUp) *http.Client {
	t.Helper()
	client := &http.Client{Transport: &http.Transport{}}
	answer, err := client.Get(h.URL + "/warm")
	if err != nil {
		t.Fatal(err)
	}
	if _, err := io.Copy(io.Discard, answer.Body); err != nil {
		t.Fatal(err)
	}
	_ = answer.Body.Close()
	return client
}

func noDocument(string) any { return map[string]any{} }

// The stand-in counts what it holds to count: a GET sent by a client of its
// own reaches it more than once.
func TestAGetSentByNetHttpAloneReachesAServerThatNeverAnswersMoreThanOnce(t *testing.T) {
	server := newHangingUp(t, "/silent", noDocument)
	if _, err := warmed(t, server).Get(server.URL + "/silent"); err == nil {
		t.Fatal("a server that never answers answered")
	}
	server.sentOverWarmed(t, "/silent")
	if sent := server.sent("/silent"); sent < 2 {
		t.Errorf("the server received %d, want net/http's own resends too", sent)
	}
}

func TestAGetSentOnceReachesAServerThatNeverAnswersOnce(t *testing.T) {
	server := newHangingUp(t, "/silent", noDocument)
	if _, err := once.Client(warmed(t, server)).Get(server.URL + "/silent"); err == nil {
		t.Fatal("a server that never answers answered")
	}
	server.sentOverWarmed(t, "/silent")
	if sent := server.sent("/silent"); sent != 1 {
		t.Errorf("the server received %d, want 1", sent)
	}
}

// Its client follows a redirect as the client given does: a 307 among them,
// which a request sent as once.Request would not follow.
func TestAGetSentOnceFollowsA307(t *testing.T) {
	server := newHangingUp(t, "/silent", noDocument)
	answer, err := once.Client(warmed(t, server)).Get(server.URL + "/moved")
	if err != nil {
		t.Fatal(err)
	}
	_ = answer.Body.Close()
	if answer.StatusCode != http.StatusOK || server.sent("/document") != 1 {
		t.Errorf("a 307 answered %d, and its target was asked %d times; want 200 and 1", answer.StatusCode, server.sent("/document"))
	}
}

// An issuer's OpenID configuration is asked once, over the connection the
// knowledge base's resource metadata left open.
func TestAnIssuersDocumentItNeverAnswersReachesItOnce(t *testing.T) {
	const configuration = "/issuer/.well-known/openid-configuration"
	var server *hangingUp
	server = newHangingUp(t, configuration, func(string) any {
		return map[string]any{"resource": "https://kb.example", "authorization_servers": []string{server.URL + "/issuer"}, "bearer_methods_supported": []string{"header"}}
	})
	issuer := xynolog.Issuer{HTTP: &http.Client{Transport: &http.Transport{}}, Timing: xynolog.DefaultTransportTiming()}
	_, err := issuer.Discover(context.Background(), server.URL)
	var failed *xynolog.SignInError
	if !errors.As(err, &failed) || failed.Code != api.SignInErrorCodeDiscovery {
		t.Fatalf("discovered, or failed as %v, with an issuer that never answers", err)
	}
	if server.sent("/.well-known/oauth-protected-resource") != 1 {
		t.Fatalf("the resource metadata was asked %d times, want 1", server.sent("/.well-known/oauth-protected-resource"))
	}
	if sent := server.sent(configuration); sent != 1 {
		t.Errorf("the issuer received %d, want 1", sent)
	}
}

// A launcher's discovery document is read once, over a connection a first
// answer left open, and found where a 307 moved it.
func TestADiscoveryDocumentItsLauncherNeverAnswersReachesItOnce(t *testing.T) {
	server := newHangingUp(t, discovery.DiscoveryURLPath, noDocument)
	read, err := discovery.HttpDiscovery(server.URL+discovery.DiscoveryURLPath, warmed(t, server), xynolog.DefaultTransportTiming()).Read(context.Background())
	if err != nil {
		t.Fatal(err)
	}
	if member, _ := read.Member(); !isAbsent(member) {
		t.Errorf("a launcher that never answers read as %#v", member)
	}
	server.sentOverWarmed(t, discovery.DiscoveryURLPath)
	if sent := server.sent(discovery.DiscoveryURLPath); sent != 1 {
		t.Errorf("the launcher received %d, want 1", sent)
	}
}

func TestADiscoveryDocumentIsReadWhereA307MovedIt(t *testing.T) {
	server := newHangingUp(t, discovery.DiscoveryURLPath, func(string) any {
		return map[string]any{"version": 1, "kbs": []any{}}
	})
	read, err := discovery.HttpDiscovery(server.URL+"/moved", warmed(t, server), xynolog.DefaultTransportTiming()).Read(context.Background())
	if err != nil {
		t.Fatal(err)
	}
	if member, _ := read.Member(); !isManaged(member) || server.sent("/document") != 1 {
		t.Errorf("a document a 307 moved read as %#v, its target asked %d times", member, server.sent("/document"))
	}
}

func isAbsent(member any) bool {
	_, absent := member.(api.DiscoveryAbsent)
	return absent
}

func isManaged(member any) bool {
	_, managed := member.(api.DiscoveryManaged)
	return managed
}
