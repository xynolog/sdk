package api_test

import (
	"encoding/json"
	"testing"

	"github.com/xynolog/sdk/go/api"
)

// A tool call's arguments are the model's own, and are written as they were:
// a null is a null and not an absence, and an integer has no fraction. So they
// are whether an application made the call or read it.
func TestAToolCallsArgumentsAreWrittenAsTheyWere(t *testing.T) {
	const said = `{"callId":"call-1","tool":"match_search","arguments":{"exact":false,"limit":5,"query":"the river","types":["Place"],"within":{"shelf":null}}}`
	callID, err := api.ParseCallId("call-1")
	if err != nil {
		t.Fatal(err)
	}
	made := api.ToolCall{CallId: callID, Tool: "match_search", Arguments: api.ToolArguments{
		"query": "the river", "limit": 5, "exact": false, "types": []string{"Place"}, "within": map[string]any{"shelf": nil},
	}}
	var read api.ToolCall
	if err := json.Unmarshal([]byte(said), &read); err != nil {
		t.Fatal(err)
	}
	for how, call := range map[string]api.ToolCall{"made": made, "read": read} {
		written, err := json.Marshal(call)
		if err != nil {
			t.Fatal(err)
		}
		if string(written) != said {
			t.Errorf("a call %s is written\n%s, want\n%s", how, written, said)
		}
	}
}
