package api_test

// What types_gen.go writes of each kind of schema: a union told apart by a
// property is read as the member its value names, an enum admits its values
// and nothing else, and a list a schema requires is written as the empty list
// where Go holds it as nil.

import (
	"encoding/json"
	"reflect"
	"strings"
	"testing"

	"github.com/xynolog/sdk/go/api"
)

func TestAKbReadVerdictIsTheMemberItsKindNames(t *testing.T) {
	for wire, member := range map[string]any{
		`{"kind":"recorded"}`: api.KbReadVerdictRecorded{},
		`{"kind":"conflict","observedDid":"did:web:example.org:kb-b","observedName":"B"}`: api.KbReadVerdictConflict{},
		`{"kind":"no-verdict"}`: api.KbReadVerdictNoVerdict{},
	} {
		var read api.KbReadVerdict
		if err := json.Unmarshal([]byte(wire), &read); err != nil {
			t.Fatalf("%s: %v", wire, err)
		}
		kind, err := read.Discriminator()
		if err != nil || !strings.Contains(wire, `"kind":"`+kind+`"`) {
			t.Errorf("%s: its kind is %q (%v)", wire, kind, err)
		}
		m, err := read.Member()
		if err != nil {
			t.Errorf("%s: %v", wire, err)
		} else if reflect.TypeOf(m) != reflect.TypeOf(member) {
			t.Errorf("%s: read as %T, where it is a %T", wire, m, member)
		}
	}
}

func TestATabCheckIsGoneReadyOrUnknownAndNothingElse(t *testing.T) {
	for wire, member := range map[string]any{
		`{"verdict":"gone"}`:             api.TabCheckGone{},
		`{"verdict":"ready","name":"A"}`: api.TabCheckReady{},
		`{"verdict":"unknown"}`:          api.TabCheckUnknown{},
	} {
		var check api.TabCheck
		if err := json.Unmarshal([]byte(wire), &check); err != nil {
			t.Fatalf("%s: %v", wire, err)
		}
		verdict, err := check.Discriminator()
		if err != nil || !strings.Contains(wire, `"verdict":"`+verdict+`"`) {
			t.Errorf("%s: its verdict is %q (%v)", wire, verdict, err)
		}
		if m, err := check.Member(); err != nil {
			t.Errorf("%s: %v", wire, err)
		} else if reflect.TypeOf(m) != reflect.TypeOf(member) {
			t.Errorf("%s: read as %T, where it is a %T", wire, m, member)
		}
	}
	var check api.TabCheck
	if err := json.Unmarshal([]byte(`{"verdict":"closed"}`), &check); err != nil {
		t.Fatal(err)
	}
	if m, err := check.Member(); err == nil {
		t.Errorf("a verdict no member states is a check, read as %T", m)
	}
}

func TestAnEnumAdmitsItsValuesAndNoOther(t *testing.T) {
	type enum interface{ Valid() bool }
	for name, values := range map[string][2]enum{
		"CacheStatus":     {api.CacheStatusPending, api.CacheStatus("stale")},
		"ConnectionState": {api.ConnectionStateInitial, api.ConnectionState("asleep")},
		"ControlSender":   {api.ControlSenderClient, api.ControlSender("nobody")},
		"KbReadVerdictConflictKind": {
			api.KbReadVerdictConflictKindConflict, api.KbReadVerdictConflictKind("recorded"),
		},
		"TabCheckGoneVerdict": {api.TabCheckGoneVerdictGone, api.TabCheckGoneVerdict("ready")},
		"KbPlacement":         {api.KbPlacementLocal, api.KbPlacement("moon")},
		"InferenceProvider":   {api.InferenceProviderAnthropic, api.InferenceProvider("oracle")},
		"System":              {api.SystemMacos, api.System("plan9")},
		"LimitRefusalValueCode": {
			api.LimitRefusalValueCodeStreams, api.LimitRefusalValueCode("patience"),
		},
		"DateTimeFormat": {
			api.ClientOptionDefaultsDefaultsItemSchemaDateTimeFormatDateTime,
			api.ClientOptionDefaultsDefaultsItemSchemaDateTimeFormat("date"),
		},
		"DateTimeType": {
			api.ClientOptionDefaultsDefaultsItemSchemaDateTimeTypeInteger,
			api.ClientOptionDefaultsDefaultsItemSchemaDateTimeType("array"),
		},
		"DecidedIn": {
			api.ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedInTakes,
			api.ClientOptionDefaultsDefaultsItemSchemaDecidedDecidedIn("nowhere"),
		},
	} {
		if !values[0].Valid() {
			t.Errorf("%s refuses %v, one of its values", name, values[0])
		}
		if values[1].Valid() {
			t.Errorf("%s admits %v, none of its values", name, values[1])
		}
	}
}

func TestAListItsSchemaRequiresIsWrittenEmptyWhereGoHoldsNil(t *testing.T) {
	resource, err := api.ParseResourceId("res-1")
	if err != nil {
		t.Fatal(err)
	}
	linking := api.MarkJobCreateCommand{ResourceId: resource}
	if err := linking.Params.From(api.LinkingJobParams{}); err != nil {
		t.Fatal(err)
	}
	for _, c := range []struct {
		value any
		lists []string
	}{
		{api.ClientConnectionStates{}, []string{"states"}},
		{api.ClientConnectionStatesStatesItem{State: api.ConnectionStateOpen}, []string{"moves"}},
		{api.ClientOptionDefaults{}, []string{"defaults"}},
		{api.ControlRpcCodes{}, []string{"codes"}},
		{api.PrincipalsRoles{}, []string{"roles"}},
		{api.LinkingJobParams{Motivation: api.LinkingJobParamsMotivationLinking}, []string{"entityTypes"}},
	} {
		written, err := json.Marshal(c.value)
		if err != nil {
			t.Errorf("%T: %v", c.value, err)
			continue
		}
		var members map[string]json.RawMessage
		if err := json.Unmarshal(written, &members); err != nil {
			t.Fatalf("%T: %v", c.value, err)
		}
		for _, list := range c.lists {
			if string(members[list]) != "[]" {
				t.Errorf("%T writes its %s as %s", c.value, list, members[list])
			}
		}
	}
	var written struct {
		Params map[string]json.RawMessage `json:"params"`
	}
	raw, err := json.Marshal(linking)
	if err != nil {
		t.Fatal(err)
	}
	if err := json.Unmarshal(raw, &written); err != nil {
		t.Fatal(err)
	}
	if string(written.Params["motivation"]) != `"linking"` || string(written.Params["entityTypes"]) != "[]" {
		t.Errorf("a linking job writes its params as %s", raw)
	}
}
