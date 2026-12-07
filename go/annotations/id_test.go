package annotations

// The id an annotation builder derives, held to annotations/id-cases.json:
// the derivation every SDK's builders use.

import (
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
		resource, err := api.ParseResourceId(stated.ResourceId)
		if err != nil {
			t.Fatalf("%s: %v", stated.Why, err)
		}
		id, err := annotationID(resource, api.Motivation(stated.Motivation), stated.Anchor, stated.Body)
		if err != nil {
			t.Errorf("%s: %v", stated.Why, err)
			continue
		}
		if id.String() != stated.Id {
			t.Errorf("%s: the id is %s, and the table says %s", stated.Why, id, stated.Id)
		}
	}
}
