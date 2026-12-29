package xynolog

// Received or stored text that holds a number past the greatest double, or a
// raw character below U+0020 in a string, is no JSON wherever it holds it
// (TRANSPORT-CONTRACT): each reader no case table runs refuses it as it
// refuses text that is no JSON, and reads the greatest double.

import (
	"context"
	"encoding/base64"
	"fmt"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

const greatestDouble = "1.7976931348623157e308"

func TestABodyHoldingANumberNoDoubleHoldsIsMalformed(t *testing.T) {
	annotated := func(temperature string) error {
		gateway := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
			w.Header().Set("Content-Type", "application/json")
			fmt.Fprintf(w, `{"annotations":[{"@context":"http://www.w3.org/ns/anno.jsonld","type":"Annotation","id":"ann-1","motivation":"highlighting","target":{"source":"res-1"},"created":"2026-01-01T00:00:00.000Z","instrument":[{"name":"gemma3:27b","settings":{"temperature":%s}}]}],"total":1}`, temperature)
		}))
		defer gateway.Close()
		transport := NewHTTPTransport(HTTPTransportConfig{BaseURL: gateway.URL, Token: NewVariable(""), HTTP: &http.Client{}, Timing: quickTiming()})
		defer transport.Close()
		_, err := NewHTTPContentTransport(transport).GetAnnotations(context.Background(), mustResource(t, "res-1"))
		return err
	}
	if err := annotated("1e400"); err == nil || !strings.HasSuffix(err.Error(), "answered what is not its declared body: it is malformed") {
		t.Errorf("a body holding 1e400 in a union's member gives %v", err)
	}
	if err := annotated(greatestDouble); err != nil {
		t.Errorf("a body holding the greatest double gives %v", err)
	}
}

func TestAnIssuersAnswerHoldingANumberNoDoubleHoldsIsNoAnswer(t *testing.T) {
	served := func(n string) *httptest.Server {
		var issuer *httptest.Server
		issuer = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			w.Header().Set("Content-Type", "application/json")
			switch r.URL.Path {
			case "/.well-known/oauth-protected-resource":
				fmt.Fprintf(w, `{"resource":%q,"authorization_servers":[%q],"bearer_methods_supported":["header"]}`, issuer.URL, issuer.URL+"/realm")
			case "/realm/.well-known/openid-configuration":
				fmt.Fprintf(w, `{"issuer":%q,"authorization_endpoint":%q,"token_endpoint":%q,"x_number":%s}`, issuer.URL+"/realm", issuer.URL+"/auth", issuer.URL+"/token", n)
			case "/.well-known/openid-configuration":
				fmt.Fprintf(w, `{"issuer":%q,"token_endpoint":%q}`, issuer.URL, issuer.URL+"/token")
			case "/token":
				fmt.Fprintf(w, `{"access_token":"opaque-token","token_type":"Bearer","expires_in":%s}`, n)
			default:
				http.NotFound(w, r)
			}
		}))
		t.Cleanup(issuer.Close)
		return issuer
	}
	for _, c := range []struct {
		n     string
		found bool
	}{{"1e400", false}, {greatestDouble, true}} {
		issuer := served(c.n)
		asking := Issuer{HTTP: &http.Client{}, Timing: quickTiming()}
		if _, err := asking.Discover(context.Background(), issuer.URL); (err == nil) != c.found {
			t.Errorf("issuer metadata holding %s: discovered with %v", c.n, err)
		}
		authorization, err := NewServiceToken(SecretCredential{Issuer: issuer.URL, ClientID: "c", ClientSecret: "s"}, asking).Authorization(context.Background())
		if c.n != greatestDouble && (err == nil || authorization != "") {
			t.Errorf("a token answer holding %s gives %q, %v", c.n, authorization, err)
		}
		if c.n == greatestDouble && (err != nil || authorization == "") {
			t.Errorf("a token answer holding %s gives %q, %v", c.n, authorization, err)
		}
	}
}

func TestATokensClaimsHoldingANumberNoDoubleHoldsOrARawControlAreNone(t *testing.T) {
	token := func(claims string) string {
		return "eyJhbGciOiJub25lIn0." + base64.RawURLEncoding.EncodeToString([]byte(claims)) + ".c2lnbmF0dXJl"
	}
	for _, claims := range []string{
		`{"sub":"alice","exp":2000000000,"n":1e400}`,
		`{"sub":"alice","exp":2000000000,"n":-1e400}`,
		"{\"sub\":\"al\x01ice\",\"exp\":2000000000}",
		"{\"sub\":\"alice\",\"exp\":2000000000,\"a\x1fb\":1}",
	} {
		if sub, ok := TextClaim(token(claims), "sub"); ok {
			t.Errorf("%q: sub read as %q", claims, sub)
		}
		if exp, ok := TokenExpiry(token(claims)); ok {
			t.Errorf("%q: exp read as %s", claims, exp)
		}
	}
	held := token(`{"sub":"alice","exp":2000000000,"n":` + greatestDouble + `}`)
	if sub, ok := TextClaim(held, "sub"); !ok || sub != "alice" {
		t.Errorf("beside the greatest double, sub read as %q (%v)", sub, ok)
	}
	if _, ok := TokenExpiry(held); !ok {
		t.Error("beside the greatest double, no exp read")
	}
}

func TestStoredPlacesHoldingANumberNoDoubleHoldsAreNone(t *testing.T) {
	storage := NewMemoryStorage()
	for _, stored := range []string{`{"res-2": "p-res-2-3", "res-1": 1e400}`, "{\"res-2\": \"p-res-2-3\", \"res-1\": \"p-res-1-\x011\"}"} {
		storage.Set(keptPlacesKey, stored)
		if got := NewCoupledBookmarks(storage, keptPlacesKey).Load(); len(got) != 0 {
			t.Errorf("%q reads as places %v", stored, got)
		}
	}
	storage.Set(keptPlacesKey, `{"res-2": "p-res-2-3", "res-1": `+greatestDouble+`}`)
	if got := NewCoupledBookmarks(storage, keptPlacesKey).Load(); len(got) != 1 {
		t.Errorf("beside the greatest double, places read as %v", got)
	}
}
