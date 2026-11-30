package xynologtest

import (
	"encoding/json"
	"reflect"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// A test session that names no knowledge base is with the one Protocol's
// client/option-defaults.json states.
func TestATestSessionThatNamesNoKnowledgeBaseIsWithTheTables(t *testing.T) {
	var want api.KbTarget
	if err := json.Unmarshal([]byte(testingCreateTestSessionKb), &want); err != nil {
		t.Fatal(err)
	}
	test, err := NewTestSession(TestSessionConfig{Client: TestClientConfig{Timing: xynolog.DefaultClientTiming()}, Timing: xynolog.DefaultTransportTiming()})
	if err != nil {
		t.Fatal(err)
	}
	defer test.Transport.Close()
	defer test.Session.Close()
	defer test.Client.Close()
	if got := test.Session.Kb(); !reflect.DeepEqual(got, want) {
		t.Errorf("the session is with %+v, not the table's %+v", got, want)
	}
}
