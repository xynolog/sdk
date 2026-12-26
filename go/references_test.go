package xynolog_test

// What refers to a resource is an annotation or a conversation, and each says
// which it is by its kind.

import (
	"context"
	"encoding/json"
	"errors"
	"reflect"
	"strings"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/xynologtest"
)

// referring is what a client reads as what refers to res-1, when the
// knowledge base answers with entry.
func referring(t *testing.T, entry string) (api.GetReferencedByResponse, error) {
	t.Helper()
	made := xynologtest.NewTestClient(xynologtest.TestClientConfig{Timing: xynolog.DefaultClientTiming()})
	t.Cleanup(func() { made.Client.Close(); made.Transport.Close() })
	made.Transport.QueueReply(bus.GatherReferencedByRequested.Request().Channel(), json.RawMessage(`{"referencedBy":[`+entry+`],"total":1,"offset":0,"limit":50}`))
	return made.Client.Gather.ReferencedBy(resourceOf(t, "res-1"), nil).Fresh(context.Background())
}

func TestWhatRefersToAResourceIsReadByItsKind(t *testing.T) {
	for entry, want := range map[string]any{
		`{"kind":"annotation","id":"ann-1","target":{"source":"res-2","selector":{"exact":"the river"}}}`: api.AnnotationReference{
			Kind: api.AnnotationReferenceKindAnnotation, Id: annotationIdOf(t, "ann-1"),
			Target: api.AnnotationReferenceTarget{Source: resourceOf(t, "res-2"), Selector: api.AnnotationReferenceTargetSelector{Exact: "the river"}},
		},
		`{"kind":"conversation","conversationId":"c-1","title":"Where does it begin?"}`: api.ConversationReference{
			Kind: api.ConversationReferenceKindConversation, ConversationId: conversationIdOf(t, "c-1"), Title: new("Where does it begin?"),
		},
	} {
		answer, err := referring(t, entry)
		if err != nil {
			t.Fatal(err)
		}
		if len(answer.ReferencedBy) != 1 {
			t.Fatalf("what refers to the resource is %+v, want one", answer.ReferencedBy)
		}
		if member, err := answer.ReferencedBy[0].Member(); err != nil || !reflect.DeepEqual(member, want) {
			t.Errorf("%s is read as %+v (%v), want %+v", entry, member, err, want)
		}
	}
}

// An entry that does not say what it is is no answer: the read fails.
func TestAReferenceThatSaysNoKindIsRefused(t *testing.T) {
	answer, err := referring(t, `{"id":"ann-1","target":{"source":"res-2","selector":{"exact":"the river"}}}`)
	var refused *xynolog.TransportError
	if !errors.As(err, &refused) || refused.Code != api.TransportErrorCodeError || !strings.Contains(refused.Message, "referencedBy") {
		t.Errorf("the read gave %+v (%v), want its answer refused, naming referencedBy", answer, err)
	}
}
