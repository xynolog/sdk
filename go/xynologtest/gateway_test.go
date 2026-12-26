package xynologtest_test

import (
	"context"
	"errors"
	"slices"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/xynologtest"
)

// An operation nobody scripted is refused, naming it. Every call is recorded
// with what it was given, answered or not.
func TestAStubGatewayRefusesWhatNobodyScriptedAndRecordsEveryCall(t *testing.T) {
	resource, err := api.ParseResourceId("res-1")
	if err != nil {
		t.Fatal(err)
	}
	gateway := &xynologtest.StubGateway{}
	_, err = gateway.GetMediaUrl(context.Background(), resource, "c-1")
	var refused *xynolog.TransportError
	if !errors.As(err, &refused) || refused.Message != "StubGateway: not scripted: getMediaUrl" {
		t.Fatalf("a call nobody scripted gave %v", err)
	}

	scripted := api.MediaUrl{Url: "https://kb.example/a-file", ExpiresInSeconds: 90}
	gateway.MediaUrl(scripted)
	answered, err := gateway.GetMediaUrl(context.Background(), resource, "c-2")
	if err != nil || answered != scripted {
		t.Fatalf("answered %+v (%v), want %+v", answered, err, scripted)
	}
	if calls, want := gateway.Calls(), []xynologtest.GatewayCall{
		{Operation: "getMediaUrl", Resource: resource, Checksum: "c-1"},
		{Operation: "getMediaUrl", Resource: resource, Checksum: "c-2"},
	}; !slices.Equal(calls, want) {
		t.Errorf("recorded %+v, want %+v", calls, want)
	}
}
