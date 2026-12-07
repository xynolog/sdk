package xynolog

// A service account's assertion of itself, held to
// session/client-assertion-cases.json: the thumbprint a key is named by, and
// the header and claims an assertion carries. The signature over them, and the
// form a grant posts, are held in keycredential_test.go, where a grant's
// assertion is checked with the key's public half as an issuer checks it.

import (
	"crypto/rsa"
	"encoding/base64"
	"encoding/json"
	"math/big"
	"reflect"
	"testing"

	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

func readAssertionTable(t *testing.T) protocoldata.SessionClientAssertionCases {
	t.Helper()
	table := protocoldata.LoadSessionClientAssertionCases(protocolroot.Root)
	if len(table.Cases) == 0 || len(table.Thumbprints) == 0 || len(table.Form) == 0 {
		t.Fatal("session/client-assertion-cases.json states no case")
	}
	return table
}

func publicKeyOf(t *testing.T, why string, jwk protocoldata.SessionClientAssertionCasesJwk) *rsa.PublicKey {
	t.Helper()
	if jwk.Kty != "RSA" {
		t.Fatalf("%s: its key is not RSA", why)
	}
	n, err := base64.RawURLEncoding.DecodeString(jwk.N)
	if err != nil {
		t.Fatal(err)
	}
	e, err := base64.RawURLEncoding.DecodeString(jwk.E)
	if err != nil {
		t.Fatal(err)
	}
	return &rsa.PublicKey{N: new(big.Int).SetBytes(n), E: int(new(big.Int).SetBytes(e).Int64())}
}

// asJSON is a value as its JSON decodes, so numbers compare as numbers and
// members by name.
func asJSON(t *testing.T, v any) map[string]any {
	t.Helper()
	b, err := json.Marshal(v)
	if err != nil {
		t.Fatal(err)
	}
	var out map[string]any
	if err := json.Unmarshal(b, &out); err != nil {
		t.Fatal(err)
	}
	return out
}

func TestAKeyIsNamedByItsThumbprint(t *testing.T) {
	for _, c := range readAssertionTable(t).Thumbprints {
		if got := JWKThumbprint(publicKeyOf(t, c.Why, c.Jwk)); got != c.Thumbprint {
			t.Errorf("%s: thumbprint %s, want %s", c.Why, got, c.Thumbprint)
		}
	}
}

func TestAnAssertionCarriesTheHeaderAndClaimsTheTableStates(t *testing.T) {
	for _, c := range readAssertionTable(t).Cases {
		if got, want := asJSON(t, assertionHeaderOf(publicKeyOf(t, c.Why, c.Jwk))), asJSON(t, c.Header); !reflect.DeepEqual(got, want) {
			t.Errorf("%s: header %v, want %v", c.Why, got, want)
		}
		if got, want := asJSON(t, assertionClaimsOf(c.ClientId, c.TokenEndpoint, int64(c.IssuedAt), c.Jti)), asJSON(t, c.Claims); !reflect.DeepEqual(got, want) {
			t.Errorf("%s: claims %v, want %v", c.Why, got, want)
		}
	}
}
