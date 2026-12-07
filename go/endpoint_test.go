package xynolog_test

// A knowledge base's gateway, made from its HTTP endpoint as every SDK makes
// it (session/gateway-url-cases.json, read through protocoldata).

import (
	"encoding/json"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

func TestTheGatewaysOriginIsTheTables(t *testing.T) {
	cases := protocoldata.LoadSessionGatewayUrlCases(protocolroot.Root).Cases
	if len(cases) == 0 {
		t.Fatal("the table states no cases")
	}
	for _, row := range cases {
		var endpoint api.HttpEndpoint
		if err := json.Unmarshal(row.Endpoint, &endpoint); err != nil {
			t.Fatalf("%s: the endpoint %s is no HttpEndpoint: %v", row.Why, row.Endpoint, err)
		}
		origin, err := xynolog.GatewayURL(endpoint)
		switch {
		case row.Origin == nil && err == nil:
			t.Errorf("%s: made %q of a host that is no name", row.Why, origin)
		case row.Origin != nil && err != nil:
			t.Errorf("%s: refused (%v), want %q", row.Why, err, *row.Origin)
		case row.Origin != nil && origin != *row.Origin:
			t.Errorf("%s: made %q, want %q", row.Why, origin, *row.Origin)
		}
	}
}
