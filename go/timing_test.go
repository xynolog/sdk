package xynolog_test

// A timing record is the caller's to state, and every maker takes it: a
// record left out, or a member of one left out, is zero and refused where it
// is made, and the record stated is what each request waits.

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"strings"
	"testing"
	"testing/synctest"
	"time"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/xynologtest"
)

func refusesAZeroRecord(t *testing.T, what string, make func()) {
	t.Helper()
	defer func() {
		t.Helper()
		if recover() == nil {
			t.Errorf("%s took a zero timing record", what)
		}
	}()
	make()
}

func TestAMakerThatGivesNoErrorPanicsAtAZeroTimingRecord(t *testing.T) {
	transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{})
	defer transport.Close()
	refusesAZeroRecord(t, "NewWire", func() { xynolog.NewWire(transport, xynolog.ClientTiming{}) })
	refusesAZeroRecord(t, "NewClient", func() {
		xynolog.NewClient(xynolog.ClientConfig{Transport: transport, Content: xynologtest.NewInMemoryContent(), Gateway: &xynologtest.StubGateway{}})
	})
	refusesAZeroRecord(t, "NewHTTPTransport", func() {
		xynolog.NewHTTPTransport(xynolog.HTTPTransportConfig{BaseURL: "http://gateway.test", Token: xynolog.NewVariable(""), HTTP: http.DefaultClient})
	})
	refusesAZeroRecord(t, "NewServiceToken", func() {
		xynolog.NewServiceToken(xynolog.SecretCredential{Issuer: "http://issuer.test", ClientID: "agent", ClientSecret: "secret"}, xynolog.Issuer{HTTP: http.DefaultClient})
	})
}

func TestATimingRecordWithAMemberLeftOutIsRefusedNamingEachMemberLeftOut(t *testing.T) {
	if err := errors.Join(xynolog.DefaultClientTiming().Refused(), xynolog.DefaultTransportTiming().Refused()); err != nil {
		t.Fatalf("the table's records are refused: %v", err)
	}
	client := xynolog.DefaultClientTiming()
	client.JobAskAgain = 0
	transport := xynolog.DefaultTransportTiming()
	transport.EmitRetry.MaxDelayMs = 0
	transport.Linger = 0
	for record, refused := range map[string]error{"ClientTiming.JobAskAgain zero": client.Refused(), "TransportTiming.EmitRetry.MaxDelayMs, TransportTiming.Linger zero": transport.Refused()} {
		if refused == nil || !strings.Contains(refused.Error(), record) {
			t.Errorf("a record that leaves %s is refused with %v", record, refused)
		}
	}
	wire := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{})
	defer wire.Close()
	refusesAZeroRecord(t, "NewWire", func() { xynolog.NewWire(wire, client) })
}

func TestAMakerThatGivesAnErrorRefusesAZeroTimingRecordBeforeAnythingIsAsked(t *testing.T) {
	ctx := context.Background()
	nothingAsked := &http.Client{Transport: answering(func(request *http.Request) (*http.Response, error) {
		t.Errorf("%s %s was asked", request.Method, request.URL)
		return nil, errors.New("not asked")
	})}
	issuer := xynolog.Issuer{HTTP: nothingAsked}
	refused := map[string]error{}
	_, refused["Issuer.Discover"] = issuer.Discover(ctx, "http://gateway.test")
	_, refused["Issuer.Refresh"] = issuer.Refresh(ctx, "http://issuer.test/token", "client", "refresh")
	refused["Issuer.Revoke"] = issuer.Revoke(ctx, "http://issuer.test/revoke", "client", "refresh")
	device := "http://issuer.test/device"
	_, refused["Issuer.SignInWithDeviceGrant"] = issuer.SignInWithDeviceGrant(ctx, api.PendingAuthorizationIssuer{Device: &device}, func(api.DeviceCode) {})
	_, _, refused["CompleteAuthorization"] = xynolog.CompleteAuthorization(ctx, issuer, "http://app.test/callback", xynolog.NewMemoryStorage())
	_, refused["SignInAgent"] = xynolog.SignInAgent(ctx, xynolog.AgentConfig{Gateway: "http://gateway.test", HTTP: nothingAsked})
	_, refused["DescribeConnection"] = xynolog.DescribeConnection(ctx, api.HttpEndpoint{}, "token", nothingAsked, xynolog.DefaultClientTiming(), xynolog.TransportTiming{}, nil)
	for maker, err := range refused {
		if err == nil {
			t.Errorf("%s took a zero timing record", maker)
		}
	}

	kb := api.KbTarget{Id: "kb"}
	sessions := map[string]error{}
	_, sessions["StartSession"] = xynolog.StartSession(ctx, xynolog.SessionConfig{Kb: kb, Kept: &xynolog.MemorySignIn{}})
	_, _, sessions["SessionFromKept"] = xynolog.SessionFromKept(ctx, xynolog.SessionFromKeptConfig{Kb: kb, Kept: &xynolog.MemorySignIn{}, HTTP: nothingAsked, TransportTiming: xynolog.DefaultTransportTiming()})
	for maker, err := range sessions {
		var failed *xynolog.SessionError
		if !errors.As(err, &failed) || failed.Code != api.SessionErrorCodeConstructFailed {
			t.Errorf("%s failed with %v, not session.construct-failed", maker, err)
		}
	}
}

func TestARequestOnAWireWaitsTheWiresOwnDeadline(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: bus.ReplyChannelsFor(bus.BrowseResourceRequested.Request().Channel()), Schedule: []xynologtest.FaultAction{xynologtest.DropReply{}}})
		defer transport.Close()
		transport.QueueReply(bus.BrowseResourceRequested.Request().Channel(), json.RawMessage(`{"resource":`+aResource+`,"lastSequence":1}`))
		resource, err := api.ParseResourceId("res-1")
		if err != nil {
			t.Fatal(err)
		}
		timing := xynolog.DefaultClientTiming()
		timing.BusRequestTimeout = 3 * time.Second
		started := time.Now()

		_, err = xynolog.Request(context.Background(), xynolog.NewWire(transport, timing), bus.BrowseResourceRequested, api.BrowseResourceRequest{ResourceId: resource})

		if took := time.Since(started); took != timing.BusRequestTimeout {
			t.Errorf("the request waited %s, not the wire's %s", took, timing.BusRequestTimeout)
		}
		var timedOut *xynolog.BusRequestError
		if !errors.As(err, &timedOut) || timedOut.Code != api.BusRequestErrorCodeTimeout || timedOut.Message != "Bus request timed out after 3000ms on browse:resource-result" {
			t.Errorf("the request failed with %v, not as timed out at the wire's deadline", err)
		}
	})
}
