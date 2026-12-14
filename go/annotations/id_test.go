package annotations

// The id an annotation builder derives, held to annotations/id-cases.json:
// the derivation every SDK's builders use.

import (
	"encoding/json"
	"errors"
	"testing"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

func TestTheIdOfAnAnnotationIsTheTablesForWhatItIs(t *testing.T) {
	table := protocoldata.LoadAnnotationsIdCases(protocolroot.Root)
	if len(table.Cases) == 0 {
		t.Fatal("the table has no case")
	}
	for _, stated := range table.Cases {
		switch {
		case stated.Derived != nil:
			derived := stated.Derived
			id, err := annotationID(resourceIn(t, derived.Why, derived.ResourceId), api.Motivation(derived.Motivation), derived.Anchor, derived.Body)
			if err != nil {
				t.Errorf("%s: %v", derived.Why, err)
				continue
			}
			if id.String() != derived.Id {
				t.Errorf("%s: the id is %s, and the table says %s", derived.Why, id, derived.Id)
			}
		case stated.Refused != nil:
			refused := stated.Refused
			id, err := annotationID(resourceIn(t, refused.Why, refused.ResourceId), api.Motivation(refused.Motivation), refused.Anchor, refused.Body)
			if !errors.Is(err, errPastTwoTo53) {
				t.Errorf("%s: the derivation gives %s and %v, where the table refuses it", refused.Why, id, err)
			}
		default:
			t.Fatal("a case is neither derived nor refused")
		}
	}
}

// A body the caller gives is written by encoding/json, and a whole number
// in it past 2^53 is refused however the caller's own value holds it.
func TestAWholeNumberACallerGivesPast2To53IsRefused(t *testing.T) {
	resource := resourceIn(t, "a caller's body", "res-1")
	derive := func(n any) (api.AnnotationId, error) {
		body, err := json.Marshal(map[string]any{"n": n})
		if err != nil {
			t.Fatal(err)
		}
		return annotationID(resource, api.MotivationCommenting, "", body)
	}
	for _, past := range []any{float64(9007199254740994), float64(1e21), int64(1<<53 + 1), uint64(1 << 63)} {
		if id, err := derive(past); !errors.Is(err, errPastTwoTo53) {
			t.Errorf("%v (%T): the derivation gives %s and %v, where it refuses it", past, past, id, err)
		}
	}
	whole, err := derive(int64(1 << 53))
	if err != nil {
		t.Fatal(err)
	}
	double, err := derive(float64(1 << 53))
	if err != nil {
		t.Fatal(err)
	}
	if double != whole {
		t.Errorf("2^53 as a double has the id %s, and as an integer %s", double, whole)
	}
}

// A body read from text keeps that text, so a builder refuses a whole number
// in it past 2^53 that the double nearest it would have hidden.
func TestABuilderRefusesABodyReadWithAWholeNumberPast2To53(t *testing.T) {
	var body api.AnnotationBodies
	if err := json.Unmarshal([]byte(`{"type":"TextualBody","value":"x","n":9007199254740993.0}`), &body); err != nil {
		t.Fatal(err)
	}
	of := OfResource{ResourceID: resourceIn(t, "a body read", "res-1"), Motivation: api.MotivationCommenting, Body: &body}
	if annotation, err := AnnotationOfResource(of); !errors.Is(err, errPastTwoTo53) {
		t.Errorf("AnnotationOfResource gives %s and %v, where it refuses the body", annotation.Id, err)
	}
}

// resourceIn is the resource a case states.
func resourceIn(t *testing.T, why, stated string) api.ResourceId {
	t.Helper()
	resource, err := api.ParseResourceId(stated)
	if err != nil {
		t.Fatalf("%s: %v", why, err)
	}
	return resource
}
