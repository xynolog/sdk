package xynolog

// What the conformance suite cannot stage: the window of ids remembered, the
// backoff's bounds, a listener that falls behind, and the transport against a
// stand-in gateway that misbehaves at a chosen moment.

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"runtime"
	"slices"
	"strings"
	"sync"
	"testing"
	"testing/synctest"
	"time"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/timing"
)

func TestTheIdsRememberedAreTheLastOnesDelivered(t *testing.T) {
	seen := seenIDs{ids: map[string]struct{}{}, capacity: 3}
	for _, id := range []string{"a", "b", "c"} {
		if !seen.remember(id) {
			t.Fatalf("%s is taken as delivered before it was", id)
		}
	}
	if seen.remember("a") {
		t.Error("a frame delivered is delivered again")
	}
	if !seen.remember("d") {
		t.Error("d is taken as delivered before it was")
	}
	if !seen.remember("a") {
		t.Error("the oldest id is still remembered past the window")
	}
	if seen.remember("c") {
		t.Error("c, inside the window, is delivered again")
	}
}

func TestTheBackoffWaitsBetweenHalfItsCapAndItsCap(t *testing.T) {
	doubling := DefaultTransportTiming()
	doubling.Reconnect = 100 * time.Millisecond
	s := newStream(&transportShared{timing: doubling}, NewVariable(api.ConnectionStateInitial), nil)
	limits := []time.Duration{100, 200, 400, 800, 1600, 3200, 6400, 12800, 25600, 51200}
	for i := range limits {
		limits[i] *= time.Millisecond
	}
	for attempt, limit := range append(limits, timing.MaxReconnect, timing.MaxReconnect) {
		wait := s.backoff()
		if wait < limit/2 || wait > limit {
			t.Errorf("attempt %d waits %v; its cap is %v", attempt, wait, limit)
		}
	}
}

func TestASlowListenerDelaysNoOther(t *testing.T) {
	hub := NewFrameHub(NewReplyRouter())
	slow := hub.Frames(context.Background(), "beckon:focus")
	fast := hub.Frames(context.Background(), "beckon:focus")
	const count = 1000
	for n := range count {
		hub.Deliver(Frame{Channel: "beckon:focus", Payload: json.RawMessage(fmt.Sprintf(`{"resourceId":"res-1","n":%d}`, n))})
	}
	hub.Close()
	read := func(frames func(func(Frame, error) bool)) []string {
		var got []string
		for frame := range frames {
			got = append(got, string(frame.Payload))
		}
		return got
	}
	// The fast listener takes everything while the slow one has taken
	// nothing; then the slow one is given every frame, in order, as well.
	fastGot := read(fast)
	slowGot := read(slow)
	if len(fastGot) != count || len(slowGot) != count {
		t.Fatalf("the listeners took %d and %d frames of %d", len(fastGot), len(slowGot), count)
	}
	for n := range count {
		want := fmt.Sprintf(`{"resourceId":"res-1","n":%d}`, n)
		if fastGot[n] != want || slowGot[n] != want {
			t.Fatalf("frame %d is %s and %s", n, fastGot[n], slowGot[n])
		}
	}
}

// stubGateway is a gateway that does what a test tells it to, over the
// in-memory network of httptest.NewTestServer, so a test can run in a
// synctest bubble.
type stubGateway struct {
	*httptest.Server
	// http is the client that reaches it.
	http *http.Client
	mu   sync.Mutex
	// refusals is the statuses the next subscribes are refused with.
	refusals []int
	// unanswered is how many of the next subscribes are taken and never
	// answered, after any refusals.
	unanswered int
	// unfinished is how many of the next subscribes, after those, are
	// refused with a body that is begun and never finished.
	unfinished int
	// arrived is how many subscribes have arrived.
	arrived int
}

func newStubGateway(t *testing.T) *stubGateway {
	g := &stubGateway{}
	g.Server = httptest.NewTestServer(t, http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch r.URL.Path {
		case "/bus/subscribe":
			_, _ = io.Copy(io.Discard, r.Body)
			g.mu.Lock()
			g.arrived++
			var refusal int
			silent, unfinished := false, false
			if len(g.refusals) > 0 {
				refusal, g.refusals = g.refusals[0], g.refusals[1:]
			} else if g.unanswered > 0 {
				g.unanswered--
				silent = true
			} else if g.unfinished > 0 {
				g.unfinished--
				unfinished = true
			}
			g.mu.Unlock()
			if silent {
				<-r.Context().Done()
				return
			}
			if unfinished {
				w.Header().Set("Content-Type", "application/json")
				w.Header().Set("Content-Length", "100")
				w.WriteHeader(http.StatusServiceUnavailable)
				_, _ = w.Write([]byte(`{"error":"ne`))
				w.(http.Flusher).Flush()
				<-r.Context().Done()
				return
			}
			if refusal != 0 {
				w.Header().Set("Content-Type", "application/json")
				w.WriteHeader(refusal)
				_, _ = w.Write([]byte(`{"error":"refused"}`))
				return
			}
			w.Header().Set("Content-Type", "text/event-stream")
			w.WriteHeader(http.StatusOK)
			w.(http.Flusher).Flush()
			<-r.Context().Done()
		case "/bus/emit":
			w.Header().Set("Content-Type", "application/json")
			w.WriteHeader(http.StatusAccepted)
			_, _ = w.Write([]byte(`{}`))
		default:
			http.NotFound(w, r)
		}
	}))
	g.http = g.Client()
	return g
}

func (g *stubGateway) subscribes() int {
	g.mu.Lock()
	defer g.mu.Unlock()
	return g.arrived
}

// client is a transport to the stub, which cannot renew its token.
func (g *stubGateway) client() *HTTPTransport {
	return transportTo(g.URL, g.http, NewVariable("a-token"), nil)
}

// transportTo is a transport to the gateway at url, over httpClient, that
// holds token and renews it with refresher, with timing a test does not wait
// out.
func transportTo(url string, httpClient *http.Client, token *Variable[string], refresher TokenRefresher) *HTTPTransport {
	quick := DefaultTransportTiming()
	quick.Reconnect = 20 * time.Millisecond
	quick.LazyRemove = 20 * time.Millisecond
	quick.Linger = 20 * time.Millisecond
	return NewHTTPTransport(HTTPTransportConfig{
		BaseURL:   url,
		Token:     token,
		Refresher: refresher,
		Channels:  []bus.Channel{bus.BeckonFocus.Channel()},
		HTTP:      httpClient,
		Timing:    quick,
	})
}

// until waits, up to ten seconds, for probe to hold.
func until(t *testing.T, what string, probe func() bool) {
	t.Helper()
	deadline := time.Now().Add(10 * time.Second)
	for !probe() {
		if time.Now().After(deadline) {
			t.Fatalf("timed out waiting for %s", what)
		}
		time.Sleep(5 * time.Millisecond)
	}
}

func TestAListenerTakenAfterTheFirstConnectWasRefusedStillHearsTheRefusal(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		gateway := newStubGateway(t)
		gateway.refusals = []int{http.StatusServiceUnavailable}
		transport := gateway.client()
		defer transport.Close()
		// The first connect is refused and the next opens, all before anything
		// listens to the failures: the refusal is reported while no one listens.
		until(t, "the stream to open", func() bool { return transport.State().Value() == api.ConnectionStateOpen })
		if gateway.subscribes() != 2 {
			t.Fatalf("%d subscribes arrived, want 2", gateway.subscribes())
		}

		refused := firstFailure(t, transport)
		status, stated := refused.Status()
		if refused.Code != api.TransportErrorCodeUnavailable || !stated || status != http.StatusServiceUnavailable {
			t.Errorf("the refusal is heard as %q, %d (%v)", refused.Code, status, stated)
		}
	})
}

// firstFailure is the first failure the transport reports, within five
// seconds.
func firstFailure(t *testing.T, transport *HTTPTransport) *TransportError {
	t.Helper()
	heard := make(chan *TransportError, 1)
	defer transport.Failures(func(failure *TransportError) {
		select {
		case heard <- failure:
		default:
		}
	})()
	select {
	case failure := <-heard:
		return failure
	case <-time.After(5 * time.Second):
		t.Fatal("no failure is heard")
		return nil
	}
}

// A refused open is reported in the gateway's own words, when its body
// states them.
func TestARefusedOpenIsReportedInTheGatewaysWords(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		gateway := newStubGateway(t)
		gateway.refusals = []int{http.StatusServiceUnavailable}
		transport := gateway.client()
		defer transport.Close()
		if refused := firstFailure(t, transport); refused.Message != "SSE connect failed: 503: refused" {
			t.Errorf("the refusal says %q", refused.Message)
		}
	})
}

// A refused open whose body is begun and never finished is reported once
// HttpRequestTimeout has passed, with none of the gateway's words, and the
// stream is opened again.
func TestARefusalWhoseBodyNeverEndsIsReportedAtTheRequestDeadline(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		gateway := newStubGateway(t)
		gateway.unfinished = 1
		quick := DefaultTransportTiming()
		quick.Reconnect = 20 * time.Millisecond
		quick.HttpRequestTimeout = 200 * time.Millisecond
		transport := NewHTTPTransport(HTTPTransportConfig{
			BaseURL:  gateway.URL,
			Token:    NewVariable("a-token"),
			Channels: []bus.Channel{bus.BeckonFocus.Channel()},
			HTTP:     gateway.http,
			Timing:   quick,
		})
		defer transport.Close()
		refused := firstFailure(t, transport)
		status, stated := refused.Status()
		if refused.Message != "SSE connect failed: 503" || !stated || status != http.StatusServiceUnavailable {
			t.Errorf("the refusal is heard as %q, %d (%v)", refused.Message, status, stated)
		}
		until(t, "the stream to open on the subscribe after the refused one", func() bool {
			return transport.State().Value() == api.ConnectionStateOpen
		})
	})
}

// An open the gateway takes and never answers has failed once
// StreamOpenTimeout has passed, and the stream is opened again on the
// backoff, as after any open that failed.
func TestAnOpenTheGatewayNeverAnswersFailsAtItsDeadlineAndIsMadeAgain(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		gateway := newStubGateway(t)
		gateway.unanswered = 1
		quick := DefaultTransportTiming()
		quick.Reconnect = 20 * time.Millisecond
		quick.StreamOpenTimeout = 200 * time.Millisecond
		transport := NewHTTPTransport(HTTPTransportConfig{
			BaseURL:  gateway.URL,
			Token:    NewVariable("a-token"),
			Channels: []bus.Channel{bus.BeckonFocus.Channel()},
			HTTP:     gateway.http,
			Timing:   quick,
		})
		defer transport.Close()
		started := time.Now()
		until(t, "the stream to open on the subscribe after the unanswered one", func() bool {
			return transport.State().Value() == api.ConnectionStateOpen
		})
		if waited := time.Since(started); waited < quick.StreamOpenTimeout {
			t.Errorf("the stream opened %v after it started, before the unanswered open's deadline", waited)
		}
		if gateway.subscribes() != 2 {
			t.Errorf("%d subscribes arrived, want 2", gateway.subscribes())
		}
	})
}

func TestNothingTheTransportStartedOutlivesClose(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		gateway := newStubGateway(t)
		before := runtime.NumGoroutine()
		transport := gateway.client()
		frames, err := transport.Frames(context.Background(), bus.BeckonFocus.Channel())
		if err != nil {
			t.Fatal(err)
		}
		listening := make(chan struct{})
		go func() {
			defer close(listening)
			for range frames {
			}
		}()
		until(t, "the stream to open", func() bool { return transport.State().Value() == api.ConnectionStateOpen })
		// A handoff: a second connection opens beside the first, which lingers.
		release := transport.SubscribeToResource(mustResource(t, "res-1"))
		until(t, "the handoff's connect", func() bool { return gateway.subscribes() == 2 })
		release()

		transport.Close()
		select {
		case <-listening:
		case <-time.After(5 * time.Second):
			t.Fatal("a listener's sequence did not end when the transport closed")
		}
		if transport.State().Value() != api.ConnectionStateClosed {
			t.Errorf("the state is %s after Close", transport.State().Value())
		}
		gateway.http.CloseIdleConnections()
		until(t, "every goroutine the transport started to end", func() bool { return runtime.NumGoroutine() <= before })
	})
}

// A line that names no channel names no reader: it is told to the failure
// report, and the stream goes on to the frames after it.
func TestALineThatNamesNoChannelIsToldToTheFailureReportAndTheStreamGoesOn(t *testing.T) {
	gateway := newRecordingGateway(t)
	transport := gateway.transport(nil, nil)
	defer transport.Close()
	told := make(chan *TransportError, 3)
	defer transport.Failures(func(failure *TransportError) {
		select {
		case told <- failure:
		default:
		}
	})()
	heard, err := transport.Frames(context.Background(), bus.MarkAdded.Channel())
	if err != nil {
		t.Fatal(err)
	}
	payloads := make(chan string, 1)
	go func() {
		for frame := range heard {
			payloads <- string(frame.Payload)
		}
	}()
	defer transport.SubscribeToResource(mustResource(t, "res-1"))()
	until(t, "the stream to open", func() bool { return transport.State().Value() == api.ConnectionStateOpen })
	// The stream opened again for the scope: what is counted from here on is no
	// subscription's doing.
	until(t, "a subscription of the scope", func() bool { _, ok := gateway.asked(1); return ok })
	subscribes := func() int {
		gateway.mu.Lock()
		defer gateway.mu.Unlock()
		return len(gateway.subscriptions)
	}
	opened := subscribes()

	gateway.sendData("e-1", `{"channel": "mark:added", "payload": {`)
	gateway.send("e-2", map[string]any{"payload": map[string]any{"n": 1}, "scope": "res-1"})
	gateway.send("e-3", map[string]any{"channel": 7, "payload": map[string]any{"n": 1}, "scope": "res-1"})
	gateway.send("e-4", map[string]any{"channel": "mark:added", "payload": map[string]any{"annotationId": "after"}, "scope": "res-1"})

	select {
	case got := <-payloads:
		if got != `{"annotationId":"after"}` {
			t.Fatalf("heard %s", got)
		}
	case <-time.After(10 * time.Second):
		t.Fatal("the frame after is not heard")
	}
	for _, said := range []string{"it is malformed", "it has no `channel`", "its `channel` is malformed"} {
		select {
		case failure := <-told:
			_, stated := failure.Status()
			if want := "the stream carried what is not a frame: " + said; failure.Code != api.TransportErrorCodeError || stated || failure.Message != want {
				t.Errorf("told %q (%v) %q, want %q", failure.Code, stated, failure.Message, want)
			}
		case <-time.After(5 * time.Second):
			t.Fatalf("%q is not told", said)
		}
	}
	if subscribes() != opened {
		t.Errorf("the stream was opened again: it is to go on")
	}
}

// mustResource is a test's resource id, made through the kind's rule.
// mustID is text as an id of the kind parse makes.
func mustID[ID any](t *testing.T, parse func(string) (ID, error), text string) ID {
	t.Helper()
	id, err := parse(text)
	if err != nil {
		t.Fatal(err)
	}
	return id
}

func mustResource(t *testing.T, text string) api.ResourceId {
	t.Helper()
	id, err := api.ParseResourceId(text)
	if err != nil {
		t.Fatal(err)
	}
	return id
}

func TestAChannelTheStreamCannotDeliverIsRefusedAsUnsubscribed(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		transport := newStubGateway(t).client()
		defer transport.Close()
		_, err := transport.Frames(context.Background(), bus.BeckonHover.Channel())
		var refused *BusRequestError
		if !errors.As(err, &refused) || refused.Code != api.BusRequestErrorCodeUnsubscribed {
			t.Errorf("a channel the stream does not carry is refused with %v", err)
		}
	})
}

const tokenSent, tokenRenewed = "token-1", "token-2"

// renewedMeanwhile is a gateway that refuses tokenSent on one path, and the
// client's token is renewed to tokenRenewed while that refusal is on its
// way. The client hears the refusal holding a token other than the one
// refused.
type renewedMeanwhile struct {
	*httptest.Server
	token *Variable[string]
	mu    sync.Mutex
	// sent is each request's path, the token it carried and its
	// Idempotency-Key.
	sent [][3]string
}

func newRenewedMeanwhile(t *testing.T, refusing string) *renewedMeanwhile {
	g := &renewedMeanwhile{token: NewVariable(tokenSent)}
	g.Server = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, _ = io.Copy(io.Discard, r.Body)
		bearer := strings.TrimPrefix(r.Header.Get("Authorization"), "Bearer ")
		g.mu.Lock()
		g.sent = append(g.sent, [3]string{r.URL.Path, bearer, r.Header.Get("Idempotency-Key")})
		g.mu.Unlock()
		if r.URL.Path == refusing && bearer == tokenSent {
			g.token.Set(tokenRenewed)
			w.Header().Set("Content-Type", "application/json")
			w.WriteHeader(http.StatusUnauthorized)
			_, _ = w.Write([]byte(`{"error":"Invalid token"}`))
			return
		}
		switch r.URL.Path {
		case "/bus/subscribe":
			w.Header().Set("Content-Type", "text/event-stream")
			w.WriteHeader(http.StatusOK)
			w.(http.Flusher).Flush()
			<-r.Context().Done()
		case "/bus/emit":
			w.Header().Set("Content-Type", "application/json")
			w.WriteHeader(http.StatusAccepted)
			_, _ = w.Write([]byte(`{}`))
		default:
			http.NotFound(w, r)
		}
	}))
	t.Cleanup(g.Close)
	return g
}

// sentOn is the tokens the requests on path carried, in the order they arrived.
func (g *renewedMeanwhile) sentOn(path string) []string { return g.carriedOn(path, 1) }

// keysOn is the Idempotency-Keys the requests on path carried, in the order
// they arrived.
func (g *renewedMeanwhile) keysOn(path string) []string { return g.carriedOn(path, 2) }

// carriedOn is member of each request on path, in the order they arrived.
func (g *renewedMeanwhile) carriedOn(path string, member int) []string {
	g.mu.Lock()
	defer g.mu.Unlock()
	var carried []string
	for _, sent := range g.sent {
		if sent[0] == path {
			carried = append(carried, sent[member])
		}
	}
	return carried
}

// renewedRefresher answers every refusal with the token the client holds,
// as the refresher of a client whose token was renewed already does. It
// keeps each token it was told was refused.
type renewedRefresher struct {
	token   *Variable[string]
	mu      sync.Mutex
	refused []string
}

func (r *renewedRefresher) Refresh(_ context.Context, refused string) (string, bool) {
	r.mu.Lock()
	r.refused = append(r.refused, refused)
	r.mu.Unlock()
	return r.token.Value(), true
}

func (r *renewedRefresher) told() []string {
	r.mu.Lock()
	defer r.mu.Unlock()
	return slices.Clone(r.refused)
}

// recordingRoundTrip sends each request with the round trip it wraps, and
// keeps the path of each.
type recordingRoundTrip struct {
	sends http.RoundTripper
	mu    sync.Mutex
	paths []string
}

func (r *recordingRoundTrip) RoundTrip(request *http.Request) (*http.Response, error) {
	r.mu.Lock()
	r.paths = append(r.paths, request.URL.Path)
	r.mu.Unlock()
	return r.sends.RoundTrip(request)
}

func (r *recordingRoundTrip) made() []string {
	r.mu.Lock()
	defer r.mu.Unlock()
	return slices.Clone(r.paths)
}

func TestATransportMakesItsStreamItsEmitsItsRequestsAndItsContentWithItsCallersClient(t *testing.T) {
	gateway := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, _ = io.Copy(io.Discard, r.Body)
		switch r.URL.Path {
		case "/bus/subscribe":
			w.Header().Set("Content-Type", "text/event-stream")
			w.WriteHeader(http.StatusOK)
			w.(http.Flusher).Flush()
			<-r.Context().Done()
		case "/bus/emit":
			writeJSON(w, http.StatusAccepted, map[string]any{})
		case "/api/users/me":
			writeJSON(w, http.StatusOK, map[string]any{"did": "did:web:example.org:users:alice", "email": "a@example.com", "domain": "example.org", "name": nil, "image": nil})
		case "/resources/res-1":
			w.Header().Set("Content-Type", "text/plain")
			_, _ = w.Write([]byte("hello"))
		default:
			http.NotFound(w, r)
		}
	}))
	defer gateway.Close()
	callers := &recordingRoundTrip{sends: &http.Transport{}}
	transport := NewHTTPTransport(HTTPTransportConfig{
		BaseURL:  gateway.URL,
		Token:    NewVariable(signedToken(1)),
		Channels: []bus.Channel{bus.BeckonFocus.Channel()},
		HTTP:     &http.Client{Transport: callers},
		Timing:   quickTiming(),
	})
	defer transport.Close()

	until(t, "the stream to open", func() bool { return transport.State().Value() == api.ConnectionStateOpen })
	if _, _, err := transport.Emit(context.Background(), bus.BeckonFocus.Channel(), map[string]any{}, api.Envelope{}); err != nil {
		t.Fatalf("emit: %v", err)
	}
	if _, err := transport.GetCurrentUser(context.Background()); err != nil {
		t.Fatalf("asked who the token is: %v", err)
	}
	if _, err := NewHTTPContentTransport(transport).GetBinary(context.Background(), mustResource(t, "res-1"), nil); err != nil {
		t.Fatalf("read the content: %v", err)
	}

	made := callers.made()
	for _, path := range []string{"/bus/subscribe", "/bus/emit", "/api/users/me", "/resources/res-1"} {
		if !slices.Contains(made, path) {
			t.Errorf("%s was not made with the caller's client, which made %q", path, made)
		}
	}
}

// An accepted emit whose body is no BusEmitAccepted, as the table holds it,
// says nothing of the count: a null or a negative count is no count, never a
// zero and never the number it states.
func TestAnAcceptedEmitWhoseBodyIsNoBusEmitAcceptedHasNoCount(t *testing.T) {
	for _, tc := range []struct {
		name    string
		body    string
		count   int
		counted bool
	}{
		{"a count", `{"subscribers":3}`, 3, true},
		{"no count", `{}`, 0, false},
		{"a null count", `{"subscribers":null}`, 0, false},
		{"a negative count", `{"subscribers":-1}`, 0, false},
	} {
		t.Run(tc.name, func(t *testing.T) {
			gateway := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
				_, _ = io.Copy(io.Discard, r.Body)
				switch r.URL.Path {
				case "/bus/subscribe":
					w.Header().Set("Content-Type", "text/event-stream")
					w.WriteHeader(http.StatusOK)
					w.(http.Flusher).Flush()
					<-r.Context().Done()
				case "/bus/emit":
					w.Header().Set("Content-Type", "application/json")
					w.WriteHeader(http.StatusAccepted)
					_, _ = io.WriteString(w, tc.body)
				default:
					http.NotFound(w, r)
				}
			}))
			defer gateway.Close()
			transport := transportTo(gateway.URL, gateway.Client(), NewVariable(signedToken(1)), nil)
			defer transport.Close()

			count, counted, err := transport.Emit(context.Background(), bus.BeckonFocus.Channel(), map[string]any{}, api.Envelope{})
			if err != nil {
				t.Fatalf("emit: %v", err)
			}
			if count != tc.count || counted != tc.counted {
				t.Errorf("%s read as %d, counted %v; want %d, counted %v", tc.body, count, counted, tc.count, tc.counted)
			}
		})
	}
}

func TestARefusedEmitTellsItsRefresherTheTokenItSent(t *testing.T) {
	gateway := newRenewedMeanwhile(t, "/bus/emit")
	refresher := &renewedRefresher{token: gateway.token}
	transport := transportTo(gateway.URL, gateway.Client(), gateway.token, refresher)
	defer transport.Close()

	if _, _, err := transport.Emit(context.Background(), bus.BeckonFocus.Channel(), map[string]any{}, api.Envelope{}); err != nil {
		t.Fatalf("the emit sent again with the renewed token failed: %v", err)
	}
	if told := refresher.told(); !slices.Equal(told, []string{tokenSent}) {
		t.Errorf("the refresher was told %q was refused, want [%q], the token the emit sent", told, tokenSent)
	}
	if sent := gateway.sentOn("/bus/emit"); !slices.Equal(sent, []string{tokenSent, tokenRenewed}) {
		t.Errorf("the emits carried %q, want [%q %q]", sent, tokenSent, tokenRenewed)
	}
	if _, _, err := transport.Emit(context.Background(), bus.BeckonFocus.Channel(), map[string]any{}, api.Envelope{}); err != nil {
		t.Fatalf("a second emit: %v", err)
	}
	if keys := gateway.keysOn("/bus/emit"); len(keys) != 3 || keys[0] == "" || keys[1] != keys[0] || keys[2] == "" || keys[2] == keys[0] {
		t.Errorf("the emits carried the Idempotency-Keys %q, want one key on both attempts of the first emit and another on the second", keys)
	}
}

func TestARefusedConnectTellsItsRefresherTheTokenItSent(t *testing.T) {
	gateway := newRenewedMeanwhile(t, "/bus/subscribe")
	refresher := &renewedRefresher{token: gateway.token}
	transport := transportTo(gateway.URL, gateway.Client(), gateway.token, refresher)
	defer transport.Close()

	until(t, "the stream to open", func() bool { return transport.State().Value() == api.ConnectionStateOpen })
	if told := refresher.told(); !slices.Equal(told, []string{tokenSent}) {
		t.Errorf("the refresher was told %q was refused, want [%q], the token the connect sent", told, tokenSent)
	}
	if sent := gateway.sentOn("/bus/subscribe"); !slices.Equal(sent, []string{tokenSent, tokenRenewed}) {
		t.Errorf("the connects carried %q, want [%q %q]", sent, tokenSent, tokenRenewed)
	}
}

// A 429 refuses the credential only when its body is a LimitRefusal, as the
// table holds it, naming refusal-rate: a null where LimitRefusal allows none
// makes it a limit's, as its status says.
func TestA429RefusesTheCredentialOnlyByALimitRefusalNamingRefusalRate(t *testing.T) {
	for body, refuses := range map[string]bool{
		`{"error":"refused","code":"refusal-rate"}`:             true,
		`{"error":"refused","code":"emit-rate"}`:                false,
		`{"error":"refused","code":"refusal-rate","hint":null}`: false,
		`{"code":"refusal-rate"}`:                               false,
	} {
		code, got := limitRefusalTransportCode(http.StatusTooManyRequests, []byte(body))
		if got != refuses || (got && code != api.TransportErrorCodeUnauthorized) {
			t.Errorf("a 429 answering %s refuses the credential: %v (%q), want %v", body, got, code, refuses)
		}
	}
}
