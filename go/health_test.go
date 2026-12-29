package xynolog

// The gateway's own operations: its liveness, where a success status is alive
// and the body is detail; an address that opens one file; and a transport held
// only for them opens no stream.

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"net/http/httptest"
	"reflect"
	"slices"
	"sync/atomic"
	"testing"
	"testing/synctest"
	"time"

	"github.com/xynolog/sdk/go/api"
)

func healthOf(t *testing.T, serve http.HandlerFunc) (report string, ok bool, err error) {
	t.Helper()
	gateway := httptest.NewServer(serve)
	defer gateway.Close()
	asker := NewHTTPTransport(HTTPTransportConfig{BaseURL: gateway.URL, Token: NewVariable(""), HTTP: &http.Client{}, Timing: quickTiming()})
	defer asker.Close()
	health, ok, err := asker.HealthCheck(context.Background())
	return health.Status, ok, err
}

func TestAServingGatewayIsAliveAndReportsItself(t *testing.T) {
	status, ok, err := healthOf(t, func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/api/health" {
			t.Errorf("asked %s", r.URL.Path)
		}
		writeJSON(w, http.StatusOK, map[string]any{"status": "operational", "message": "Xynolog API is running", "version": "0.7.0", "timestamp": "2026-10-26T00:00:00.000Z"})
	})
	if err != nil || !ok || status != "operational" {
		t.Errorf("got %q, %v, %v", status, ok, err)
	}
}

// A success whose body lacks a member its schema requires is alive, with no
// report: a report that lacks one is none.
func TestASuccessWithABodyThatLacksAMemberIsAliveWithNoReport(t *testing.T) {
	_, ok, err := healthOf(t, func(w http.ResponseWriter, r *http.Request) {
		writeJSON(w, http.StatusOK, map[string]any{"status": "operational", "version": "0.7.0", "timestamp": "2026-10-26T00:00:00.000Z"})
	})
	if err != nil || ok {
		t.Errorf("got ok %v, err %v; want alive with no report", ok, err)
	}
}

// A gateway that answers with a failure status is down, and says which.
func TestAGatewayThatAnswersAFailureIsDown(t *testing.T) {
	_, _, err := healthOf(t, func(w http.ResponseWriter, r *http.Request) { w.WriteHeader(http.StatusNotImplemented) })
	var refused *TransportError
	if !errors.As(err, &refused) {
		t.Fatalf("a failure status read as alive (%v)", err)
	}
	if status, ok := refused.Status(); !ok || status != http.StatusNotImplemented {
		t.Errorf("the failure says %d (%v)", status, ok)
	}
}

// A success whose body does not read is a live gateway behind a schema this
// client does not know: alive, with no report.
func TestASuccessWithABodyThatDoesNotReadIsAlive(t *testing.T) {
	_, ok, err := healthOf(t, func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte("<html>ok</html>"))
	})
	if err != nil || ok {
		t.Errorf("got ok %v, err %v; want alive with no report", ok, err)
	}
}

// A transport that carries nothing opens no stream, token or not: asking who
// a token is, or how the gateway is, makes no request of the bus.
func TestATransportThatCarriesNothingOpensNoStream(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		var subscribed atomic.Int32
		gateway := httptest.NewTestServer(t, http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			switch r.URL.Path {
			case "/bus/subscribe":
				subscribed.Add(1)
				w.WriteHeader(http.StatusOK)
			case "/api/users/me":
				writeJSON(w, http.StatusOK, map[string]any{"did": "did:web:example.org:users:alice", "email": "a@example.com", "domain": "example.org", "name": nil, "image": nil})
			default:
				http.NotFound(w, r)
			}
		}))
		asker := NewHTTPTransport(HTTPTransportConfig{BaseURL: gateway.URL, Token: NewVariable(signedToken(1)), HTTP: gateway.Client(), Timing: quickTiming()})
		user, err := asker.GetCurrentUser(context.Background())
		time.Sleep(time.Minute)
		synctest.Wait()
		asker.Close()
		if err != nil || user.Email == nil || *user.Email != "a@example.com" {
			t.Fatalf("asked who the token is: %v", err)
		}
		if n := subscribed.Load(); n != 0 {
			t.Errorf("a transport with no channel opened %d stream(s)", n)
		}
	})
}

// An address that opens one file is made of the token the gateway mints for
// that file, and is good for as long as the gateway says. It is read with no
// bearer, and one asked for again is made of a new token.
func TestAMediaUrlOpensOneFileWithTheTokenMintedForItAndNoBearer(t *testing.T) {
	type request struct {
		line, bearer string
		body         any
	}
	const checksum = "a &/%b"
	var asked []request
	tokens := []string{"a&b=c+d", "another"}
	gateway := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		made := request{line: r.Method + " " + r.RequestURI, bearer: r.Header.Get("Authorization")}
		if r.Method == http.MethodGet {
			asked = append(asked, made)
			_, _ = w.Write([]byte("the bytes"))
			return
		}
		if err := json.NewDecoder(r.Body).Decode(&made.body); err != nil {
			t.Error(err)
		}
		asked = append(asked, made)
		writeJSON(w, http.StatusOK, map[string]any{"token": tokens[len(asked)-1], "expiresInSeconds": 90})
	}))
	defer gateway.Close()
	transport := NewHTTPTransport(HTTPTransportConfig{BaseURL: gateway.URL + "/", Token: NewVariable("a-bearer"), HTTP: &http.Client{}, Timing: quickTiming()})
	defer transport.Close()
	resource, err := api.ParseResourceId("r-1")
	if err != nil {
		t.Fatal(err)
	}

	const file = "/api/resources/r-1?checksum=a+%26%2F%25b&token="
	var given []api.MediaUrl
	for range tokens {
		address, err := transport.GetMediaUrl(context.Background(), resource, checksum)
		if err != nil {
			t.Fatal(err)
		}
		given = append(given, address)
	}
	if want := []api.MediaUrl{
		{Url: gateway.URL + file + "a%26b%3Dc%2Bd", ExpiresInSeconds: 90},
		{Url: gateway.URL + file + "another", ExpiresInSeconds: 90},
	}; !slices.Equal(given, want) {
		t.Fatalf("gave %+v, want %+v", given, want)
	}

	response, err := http.Get(given[0].Url)
	if err != nil {
		t.Fatal(err)
	}
	_ = response.Body.Close()
	mint := request{line: "POST /api/tokens/media", bearer: "Bearer a-bearer", body: map[string]any{"resourceId": "r-1", "checksum": checksum}}
	if want := []request{mint, mint, {line: "GET " + file + "a%26b%3Dc%2Bd"}}; !reflect.DeepEqual(asked, want) {
		t.Errorf("asked %+v, want %+v", asked, want)
	}
}
