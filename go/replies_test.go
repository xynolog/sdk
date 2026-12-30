package xynolog_test

// A reply with a fault, a member it lacks or one that is malformed, is
// refused before it is decoded, wherever the fault is, as every SDK refuses
// it: over the bus, as a *TransportError coded error that says the payload is
// not its channel's and names the fault; over HTTP, as one that says the
// answer is not its declared body. A reply its transport refused fails its
// request at once, as one whose payload is not its channel's does.

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"net/http/httptest"
	"testing"
	"testing/synctest"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/xynologtest"
)

// aResource is a resource that states what its schema requires.
const aResource = `{"@context":"https://schema.org/","@id":"res-1","name":"A resource","representations":[{"mediaType":"text/plain","checksum":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08"}]}`

// refusedAs holds that err is a *TransportError coded error whose message is
// said.
func refusedAs(t *testing.T, why string, err error, said string) {
	t.Helper()
	var refused *xynolog.TransportError
	if !errors.As(err, &refused) {
		t.Errorf("%s: read, or failed as %v, and it has a fault", why, err)
		return
	}
	if refused.Code != api.TransportErrorCodeError || refused.Message != said {
		t.Errorf("%s: refused as %s %q, not as an error saying %q", why, refused.Code, refused.Message, said)
	}
}

// asked is the result of a browse:resource-requested whose reply's response
// is response.
func asked(t *testing.T, response string) (api.BrowseResourceResult, error) {
	t.Helper()
	transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: bus.ReplyChannelsFor(bus.BrowseResourceRequested.Request().Channel())})
	transport.QueueReply(bus.BrowseResourceRequested.Request().Channel(), json.RawMessage(response))
	defer transport.Close()
	resource, err := api.ParseResourceId("res-1")
	if err != nil {
		t.Fatal(err)
	}
	return xynolog.Request(context.Background(), xynolog.NewWire(transport, xynolog.DefaultClientTiming()), bus.BrowseResourceRequested, api.BrowseResourceRequest{ResourceId: resource})
}

func TestAReplyWithAFaultIsRefusedNamingIt(t *testing.T) {
	for _, c := range []struct{ why, response, said string }{
		{"no resource", `{"lastSequence":1}`, "it has no `response.resource`"},
		{"a resource that is null", `{"resource":null,"lastSequence":1}`, "it has no `response.resource`"},
		{"a resource with no name", `{"resource":{"@context":"https://schema.org/","@id":"res-1","representations":[]},"lastSequence":1}`, "it has no `response.resource.name`"},
		{"a resource with no representations", `{"resource":{"@context":"https://schema.org/","@id":"res-1","name":"A resource"},"lastSequence":1}`, "it has no `response.resource.representations`"},
		{
			"a representation listed with no media type",
			`{"resource":{"@context":"https://schema.org/","@id":"res-1","name":"A resource","representations":[{"mediaType":"text/plain","checksum":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08"},{"storageUri":"file://a.txt"}]},"lastSequence":1}`,
			"it has no `response.resource.representations.mediaType`",
		},
		{
			"one representation, with no media type",
			`{"resource":{"@context":"https://schema.org/","@id":"res-1","name":"A resource","representations":{"storageUri":"file://a.txt"}},"lastSequence":1}`,
			"it has no `response.resource.representations.mediaType`",
		},
		{
			"an agent of the type the discriminator names, without what that type requires",
			`{"resource":{"@context":"https://schema.org/","@id":"res-1","name":"A resource","representations":[],"wasAttributedTo":{"@type":"Software"}},"lastSequence":1}`,
			"it has no `response.resource.wasAttributedTo.@id`",
		},
		{
			"an agent with a member its type does not have",
			`{"resource":{"@context":"https://schema.org/","@id":"res-1","name":"A resource","representations":[],"wasAttributedTo":{"@type":"Software","@id":"did:web:kb.example:agents:a","model":"gemma3:27b"}},"lastSequence":1}`,
			"its `response.resource.wasAttributedTo.model` is malformed",
		},
		{
			"representations that are neither one representation nor a list of them",
			`{"resource":{"@context":"https://schema.org/","@id":"res-1","name":"A resource","representations":"text/plain"},"lastSequence":1}`,
			"its `response.resource.representations` is malformed",
		},
		{"a name that is a number", `{"resource":{"@context":"https://schema.org/","@id":"res-1","name":1998,"representations":[]},"lastSequence":1}`, "its `response.resource.name` is malformed"},
		{"a sequence that is not a whole number", `{"resource":` + aResource + `,"lastSequence":1.5}`, "its `response.lastSequence` is malformed"},
	} {
		_, err := asked(t, c.response)
		refusedAs(t, c.why, err, "a payload on browse:resource-result is not that channel's: "+c.said)
	}
}

func TestAReplyThatCarriesWhatItsSchemaRequiresIsRead(t *testing.T) {
	for _, response := range []string{
		`{"resource":` + aResource + `,"lastSequence":1}`,
		// A member it may leave out, and a list where one agent or a list of
		// them may be, are no fault.
		`{"resource":{"@context":"https://schema.org/","@id":"res-1","name":"A resource","representations":[],"wasAttributedTo":[{"@type":"Person","@id":"did:web:kb.example:users:u"}]},"lastSequence":1}`,
	} {
		read, err := asked(t, response)
		if err != nil || read.Response.Resource.Name != "A resource" {
			t.Errorf("%s: read %+v, %v", response, read, err)
		}
	}
}

// A reply whose response its registry entry wraps is held to what the
// response's schema requires, from the response.
func TestAWrappedResponseIsHeldToItsSchemaFromTheResponse(t *testing.T) {
	transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: bus.ReplyChannelsFor(bus.JobCancelRequested.Request().Channel())})
	defer transport.Close()
	transport.QueueReply(bus.JobCancelRequested.Request().Channel(), json.RawMessage(`{}`))
	job, err := api.ParseJobId("job-1")
	if err != nil {
		t.Fatal(err)
	}
	_, err = xynolog.Request(context.Background(), xynolog.NewWire(transport, xynolog.DefaultClientTiming()), bus.JobCancelRequested, api.JobCancelRequest{JobId: job})
	refusedAs(t, "an empty response", err, "a payload on job:cancel-ok is not that channel's: it has no `response.accepted`")
	transport.QueueReply(bus.JobCancelRequested.Request().Channel(), nil)
	_, err = xynolog.Request(context.Background(), xynolog.NewWire(transport, xynolog.DefaultClientTiming()), bus.JobCancelRequested, api.JobCancelRequest{JobId: job})
	refusedAs(t, "no response", err, "a payload on job:cancel-ok is not that channel's: it has no `response`")
}

// failed is what a browse:resource-requested its gateway answers with failure
// fails with: asked by type, and asked by its request channel.
func failed(t *testing.T, failure string) (byType, byChannel error) {
	t.Helper()
	transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: bus.ReplyChannelsFor(bus.BrowseResourceRequested.Request().Channel())})
	defer transport.Close()
	transport.RefuseWhen(func(bus.Channel, json.RawMessage) json.RawMessage { return json.RawMessage(failure) })
	resource, err := api.ParseResourceId("res-1")
	if err != nil {
		t.Fatal(err)
	}
	timing := xynolog.DefaultClientTiming()
	_, byType = xynolog.Request(context.Background(), xynolog.NewWire(transport, timing), bus.BrowseResourceRequested, api.BrowseResourceRequest{ResourceId: resource})
	_, byChannel = xynolog.RequestOf(context.Background(), transport, bus.BrowseResourceRequested.Request().Channel(), map[string]any{"resourceId": "res-1"}, timing.BusRequestTimeout)
	return byType, byChannel
}

// A failure is held to its channel's schema as a result is: one with no
// words, or with a code that is no text, is not its channel's, and is refused
// naming its first fault. It is given no words.
func TestAFailureWithAFaultIsRefusedNamingIt(t *testing.T) {
	for _, c := range []struct{ why, failure, said string }{
		{"no words", `{}`, "it has no `message`"},
		{"a code but no words", `{"code":"not-found"}`, "it has no `message`"},
		{"a code that is no text", `{"message":"refused","code":7}`, "its `code` is malformed"},
	} {
		byType, byChannel := failed(t, c.failure)
		refusedAs(t, c.why+", asked by type", byType, "a payload on browse:resource-failed is not that channel's: "+c.said)
		refusedAs(t, c.why+", asked by channel", byChannel, "a payload on browse:resource-failed is not that channel's: "+c.said)
	}
}

// A failure whose code the wire does not list is a rejection that keeps the
// failure's words, as protocol/specs/src/errors/codes.json says.
func TestAFailureWhoseCodeTheWireDoesNotListIsRejectedInItsOwnWords(t *testing.T) {
	byType, byChannel := failed(t, `{"message":"a code from a later peer","code":"not-a-code-yet"}`)
	for _, err := range []error{byType, byChannel} {
		var rejected *xynolog.BusRequestError
		if !errors.As(err, &rejected) || rejected.Code != api.BusRequestErrorCodeRejected || rejected.Message != "a code from a later peer" {
			t.Errorf("failed with %v, not as a rejection in the failure's words", err)
		}
	}
}

func TestAnAnswerWithAFaultIsRefusedNamingIt(t *testing.T) {
	for _, c := range []struct{ why, answer, said string }{
		{"a user with no domain", `{"did":"did:web:example.org:users:alice","email":null,"name":null,"image":null}`, "it has no `domain`"},
		{"a user whose image is a number", `{"did":"did:web:example.org:users:alice","domain":"example.org","email":null,"name":null,"image":7}`, "its `image` is malformed"},
		{"a user that is no object", `"alice"`, "it is malformed"},
	} {
		gateway := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			w.Header().Set("Content-Type", "application/json")
			_, _ = w.Write([]byte(c.answer))
		}))
		transport := xynolog.NewHTTPTransport(xynolog.HTTPTransportConfig{BaseURL: gateway.URL, Token: xynolog.NewVariable(""), HTTP: &http.Client{}, Timing: xynolog.DefaultTransportTiming()})
		_, err := transport.GetCurrentUser(context.Background())
		refusedAs(t, c.why, err, "GET /api/users/me answered what is not its declared body: "+c.said)
		var refused *xynolog.TransportError
		if errors.As(err, &refused) {
			if status, ok := refused.Status(); !ok || status != http.StatusOK {
				t.Errorf("%s: the refusal states status %d (%v), not the answer's", c.why, status, ok)
			}
		}
		transport.Close()
		gateway.Close()
	}
}

// A reply its transport refused is told at once to the request awaiting the
// correlation id the refusal carries, which fails with it as it fails for a
// reply whose payload is not its channel's, in the words a frame's refusal
// is said in. A refusal that carries no correlation id reaches no request.
func TestARequestIsToldAtOnceOfAReplyItsTransportRefused(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		// The reply the gateway answers with is lost on its way, and the refusals are delivered by hand.
		transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: bus.ReplyChannelsFor(bus.BrowseResourceRequested.Request().Channel()), Schedule: []xynologtest.FaultAction{xynologtest.DropReply{}}})
		defer transport.Close()
		transport.QueueReply(bus.BrowseResourceRequested.Request().Channel(), json.RawMessage(`{"resource":`+aResource+`,"lastSequence":1}`))
		resource, err := api.ParseResourceId("res-1")
		if err != nil {
			t.Fatal(err)
		}
		asked := make(chan error, 1)
		go func() {
			_, err := xynolog.Request(t.Context(), xynolog.NewWire(transport, xynolog.DefaultClientTiming()), bus.BrowseResourceRequested, api.BrowseResourceRequest{ResourceId: resource})
			asked <- err
		}()
		synctest.Wait()
		pending := transport.PendingReplies()
		if len(pending) == 0 {
			t.Fatal("the request awaits no reply")
		}
		awaited := pending[0]
		result := bus.BrowseResourceRequested.Result().Channel()

		transport.DeliverRefusal(&api.FrameRefusal{Channel: string(result), Member: "correlationId", Reason: api.FrameRefusalReasonMalformed})
		synctest.Wait()
		select {
		case err := <-asked:
			t.Fatalf("a refusal that carries no correlation id ended the request: %v", err)
		default:
		}

		transport.DeliverRefusal(&api.FrameRefusal{Channel: string(result), Member: "addedByALaterGateway", Reason: api.FrameRefusalReasonMalformed, CorrelationId: &awaited})
		synctest.Wait()
		select {
		case err := <-asked:
			refusedAs(t, "a reply its transport refused", err, "a frame on browse:resource-result is not that channel's: its `addedByALaterGateway` is malformed")
		default:
			t.Fatal("the request was not told of the reply its transport refused")
		}
	})
}

// emitFailing is a transport whose every emit fails with err, an error of
// its own.
type emitFailing struct {
	*xynologtest.FaultyTransport
	err error
}

func (t emitFailing) Emit(context.Context, bus.Channel, map[string]any, api.Envelope) (int, bool, error) {
	return 0, false, t.err
}

// A request whose emit its transport failed with an error that is none of
// the SDK's fails with a transport error coded error, which carries it: a
// request fails with a RequestFailure, whatever its transport is.
func TestARequestWhoseEmitFailedWithAnErrorOfItsTransportsOwnIsATransportError(t *testing.T) {
	transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: bus.ReplyChannelsFor(bus.BrowseResourceRequested.Request().Channel())})
	defer transport.Close()
	own := errors.New("the socket refused it")
	_, err := xynolog.RequestOf(context.Background(), emitFailing{transport, own}, bus.BrowseResourceRequested.Request().Channel(), map[string]any{"resourceId": "res-1"}, xynolog.DefaultClientTiming().BusRequestTimeout)
	var refused *xynolog.TransportError
	if !errors.As(err, &refused) || refused.Code != api.TransportErrorCodeError || !errors.Is(err, own) {
		t.Fatalf("the request failed with %v", err)
	}
}
