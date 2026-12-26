package xynolog_test

// What the content transport carries of a conversation: a turn's message and
// a text a model is given, each sent as its own form, and a conversation and a
// run over it, read. How each is sent again is exchange_test.go's.

import (
	"context"
	"errors"
	"net/http"
	"net/http/httptest"
	"reflect"
	"slices"
	"strings"
	"sync"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// A message goes to its turn's own path as the form a MessageUpload is: its
// fields under their own names, what it was made with as JSON text, and its
// bytes unchanged, under its name and its media type. The upload resolves with
// the resource the message is.
func TestAMessageIsSentToItsTurnAsItsForm(t *testing.T) {
	said := []byte("It begins in the hills.\n")
	for _, c := range []struct {
		name    string
		message api.PutMessageRequest
		stated  []formPart
	}{
		{"with what it must state", api.PutMessageRequest{}, nil},
		{
			"with the turn it comes after, the run that made it and what wrote it",
			api.PutMessageRequest{PriorTurnId: new(turnIdOf(t, "t-1")), RunId: new(runIdOf(t, "run-1")), Instrument: &[]api.Instrument{{Name: "gemma3:27b", Provider: new("ollama")}}},
			[]formPart{{name: "priorTurnId", content: "t-1"}, {name: "runId", content: "run-1"}, {name: "instrument", content: `[{"name":"gemma3:27b","provider":"ollama"}]`}},
		},
	} {
		t.Run(c.name, func(t *testing.T) {
			gateway := newUploadGateway(t, create)
			c.message.Name, c.message.File, c.message.Format = "In the hills", api.ByteSourceOf(said), "text/markdown"
			made, err := waitFor(t, uploader(t, gateway).PutMessage(context.Background(), conversationIdOf(t, "c-1"), turnIdOf(t, "t-1"), c.message))
			if err != nil {
				t.Fatal(err)
			}
			if made.ResourceId.String() != "res-1" {
				t.Errorf("the message is %q, want the gateway's answer", made.ResourceId)
			}
			if !slices.Equal(gateway.asked, []string{"PUT /conversations/c-1/turns/t-1"}) {
				t.Errorf("the message was sent as %q", gateway.asked)
			}
			want := slices.Concat([]formPart{{name: "name", content: "In the hills"}, {name: "format", content: "text/markdown"}}, c.stated, []formPart{{"file", "In the hills", "text/markdown", string(said)}})
			if got := gateway.parts(t, 0); !reflect.DeepEqual(got, want) {
				t.Errorf("the message's parts are\n%+v, want\n%+v", got, want)
			}
		})
	}
}

// A text a model is given goes as the form a GivenTextUpload is: the word for
// which text it is, and its bytes unchanged, under that word and the media
// type the word is kept as.
func TestAGivenTextIsSentAsWhatItsWordIsKeptAs(t *testing.T) {
	for madeAs, mediaType := range map[api.GivenTextKind]string{api.GivenTextKindInstructions: "text/plain", api.GivenTextKindToolDefinitions: "application/json"} {
		t.Run(string(madeAs), func(t *testing.T) {
			gateway := newUploadGateway(t, create)
			kept, err := waitFor(t, uploader(t, gateway).PutGivenText(context.Background(), api.PutGivenTextRequest{MadeAs: madeAs, File: api.ByteSourceOf([]byte("[]"))}))
			if err != nil {
				t.Fatal(err)
			}
			if kept.ResourceId.String() != "res-1" {
				t.Errorf("the text is %q, want the gateway's answer", kept.ResourceId)
			}
			if !slices.Equal(gateway.asked, []string{"POST /given-texts"}) {
				t.Errorf("the text was sent as %q", gateway.asked)
			}
			if got, want := gateway.parts(t, 0), []formPart{{name: "madeAs", content: string(madeAs)}, {"file", string(madeAs), mediaType, "[]"}}; !reflect.DeepEqual(got, want) {
				t.Errorf("the text's parts are\n%+v, want\n%+v", got, want)
			}
		})
	}
}

// A given text whose word is none the gateway takes has no media type, and is
// refused before it is begun: no other word's is sent in its place.
func TestAGivenTextOfNoWordTheGatewayTakesIsNotSent(t *testing.T) {
	gateway := newUploadGateway(t)
	content, failures := listening(t, gateway.URL, nil)
	var counted countedSource
	reports, err := settled(t, content.PutGivenText(context.Background(), api.PutGivenTextRequest{MadeAs: "recipe", File: counted.source([]byte("Boil the water."), true)}))
	var failed *xynolog.TransportError
	if !errors.As(err, &failed) || failed.Code != api.TransportErrorCodeError || !strings.Contains(failed.Message, `"recipe"`) {
		t.Errorf("the given text failed with %v, want the code %q, naming the word", err, api.TransportErrorCodeError)
	}
	if said := failures(); len(said) != 1 || said[0] != failed {
		t.Errorf("the failure stream said %v, want the upload's own failure, once", said)
	}
	if len(reports) != 0 || gateway.begun() != 0 {
		t.Errorf("the given text reported %v and was sent %d times, want neither", reports, gateway.begun())
	}
	counted.releasedAll(t, 0)
}

// readGateway answers each path of answers with it, and any other as not
// found, and keeps what it was asked.
func readGateway(t *testing.T, answers map[string]string) (url string, asked func() []string) {
	t.Helper()
	var mu sync.Mutex
	var requests []string
	gateway := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		mu.Lock()
		requests = append(requests, r.Method+" "+r.RequestURI)
		mu.Unlock()
		answer, known := answers[r.RequestURI]
		if !known {
			refuse(http.StatusNotFound)(w, r)
			return
		}
		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write([]byte(answer))
	}))
	t.Cleanup(gateway.Close)
	return gateway.URL, func() []string {
		mu.Lock()
		defer mu.Unlock()
		return slices.Clone(requests)
	}
}

const (
	aConversation = `{"conversationId":"c-1","title":"Where does it begin?","turns":[{"turnId":"t-1","message":{"resourceId":"res-1","contentChecksum":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"},"by":{"@type":"Person","@id":"did:web:example.org:users:ada"},"added":"2026-10-06T00:00:00.000Z"}],"runs":[]}`
	aRun          = `{"conversationId":"c-1","run":{"runId":"run-1","answersTurnId":"t-1","given":[],"shownFromTurnId":"t-1","by":{"@type":"Person","@id":"did:web:example.org:users:ada"},"started":"2026-10-06T00:00:00.000Z","state":"open"},"steps":[{"said":"I will look.","calls":[{"callId":"call-1","tool":"match_search","arguments":{"limit":5,"within":{"shelf":null}}}],"by":{"@type":"Person","@id":"did:web:example.org:users:ada"},"called":"2026-10-06T00:00:01.000Z"}]}`
)

// A conversation and a run over it are each read from their own path, and
// given as the gateway said them, a call's arguments among them.
func TestAConversationAndARunAreReadFromTheirOwnPaths(t *testing.T) {
	url, asked := readGateway(t, map[string]string{"/conversations/c-1": aConversation, "/conversations/c-1/runs/run-1": aRun})
	content := uploaderTo(t, url)
	conversation, err := content.GetConversation(context.Background(), conversationIdOf(t, "c-1"))
	if err != nil {
		t.Fatal(err)
	}
	run, err := content.GetConversationRun(context.Background(), conversationIdOf(t, "c-1"), runIdOf(t, "run-1"))
	if err != nil {
		t.Fatal(err)
	}
	for _, read := range []struct {
		value any
		said  string
	}{{conversation, aConversation}, {run, aRun}} {
		if written, err := xynolog.WireJSON(read.value); err != nil || !sameJSON(t, written, []byte(read.said)) {
			t.Errorf("what was read is %s (%v), want %s", written, err, read.said)
		}
	}
	if want := []string{"GET /conversations/c-1", "GET /conversations/c-1/runs/run-1"}; !slices.Equal(asked(), want) {
		t.Errorf("the gateway was asked %q, want %q", asked(), want)
	}
}

// A conversation or a run the gateway does not have fails its read as
// not-found, with the status it was refused with, reported once.
func TestAConversationOrARunTheGatewayDoesNotHaveIsNotFound(t *testing.T) {
	for name, read := range map[string]func(content *xynolog.HTTPContentTransport) error{
		"a conversation": func(content *xynolog.HTTPContentTransport) error {
			_, err := content.GetConversation(context.Background(), conversationIdOf(t, "c-1"))
			return err
		},
		"a run": func(content *xynolog.HTTPContentTransport) error {
			_, err := content.GetConversationRun(context.Background(), conversationIdOf(t, "c-1"), runIdOf(t, "run-1"))
			return err
		},
	} {
		t.Run(name, func(t *testing.T) {
			url, asked := readGateway(t, nil)
			content, failures := listening(t, url, nil)
			err := read(content)
			var failed *xynolog.TransportError
			if !errors.As(err, &failed) || failed.Code != api.TransportErrorCodeNotFound {
				t.Fatalf("the read failed with %v, want the code %q", err, api.TransportErrorCodeNotFound)
			}
			if status, answered := failed.Status(); status != http.StatusNotFound || !answered {
				t.Errorf("the failure's status is %d (%v), want %d", status, answered, http.StatusNotFound)
			}
			if len(asked()) != 1 {
				t.Errorf("the gateway was asked %q, want once", asked())
			}
			if said := failures(); len(said) != 1 || said[0] != failed {
				t.Errorf("the failure stream said %v, want the read's own failure, once", said)
			}
		})
	}
}
