package resourcepath_test

import (
	"encoding/json"
	"strings"
	"testing"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/internal/resourcepath"
	"github.com/xynolog/sdk/go/protocoldata"
)

// parsed is text as an id of the kind parse makes.
func parsed[ID any](t *testing.T, parse func(string) (ID, error), text string) ID {
	t.Helper()
	id, err := parse(text)
	if err != nil {
		t.Fatal(err)
	}
	return id
}

// Every parameter the paths of the gateway's OpenAPI document name is one this
// package fills. A path that names another fails here.
func TestEveryParameterOfTheGatewaysPathsIsOneThatIsFilled(t *testing.T) {
	var document struct {
		Paths map[string]json.RawMessage `json:"paths"`
	}
	if err := json.Unmarshal(protocoldata.LoadOpenapi(protocolroot.Root), &document); err != nil {
		t.Fatal(err)
	}
	if len(document.Paths) == 0 {
		t.Fatal("the document names no paths")
	}
	conversation := parsed(t, api.ParseConversationId, "a-1")
	for path := range document.Paths {
		filled := resourcepath.Of(path, parsed(t, api.ParseResourceId, "a-1"))
		filled = resourcepath.OfTurn(filled, conversation, parsed(t, api.ParseTurnId, "a-1"))
		filled = resourcepath.OfRun(filled, conversation, parsed(t, api.ParseRunId, "a-1"))
		if strings.Contains(filled, "{") {
			t.Errorf("%s is filled as %s", path, filled)
		}
	}
}

func TestAPathNamesWhatItIsAskedFor(t *testing.T) {
	conversation := parsed(t, api.ParseConversationId, "c-1")
	for want, got := range map[string]string{
		"/resources/res_1/annotations": resourcepath.Of("/resources/{id}/annotations", parsed(t, api.ParseResourceId, "res_1")),
		"/conversations/c-1":           resourcepath.OfConversation("/conversations/{conversationId}", conversation),
		"/conversations/c-1/turns/T_1": resourcepath.OfTurn("/conversations/{conversationId}/turns/{turnId}", conversation, parsed(t, api.ParseTurnId, "T_1")),
		"/conversations/c-1/runs/R_1":  resourcepath.OfRun("/conversations/{conversationId}/runs/{runId}", conversation, parsed(t, api.ParseRunId, "R_1")),
	} {
		if got != want {
			t.Errorf("the path is %s, want %s", got, want)
		}
	}
}
