package api_test

// The views of a knowledge graph's main resource, held to the `cases` of
// protocol/specs/src/librarian/derive-views-cases.json.

import (
	"encoding/json"
	"os"
	"reflect"
	"testing"

	"github.com/xynolog/sdk/go/api"
)

func TestTheViewsOfAGraphAreReadAsTheTableSays(t *testing.T) {
	text, err := os.ReadFile("../../protocol/specs/src/librarian/derive-views-cases.json")
	if err != nil {
		t.Fatal(err)
	}
	var table struct {
		Cases []struct {
			Why        string             `json:"why"`
			Graph      api.KnowledgeGraph `json:"graph"`
			Resource   api.ResourceId     `json:"resource"`
			Annotation *api.AnnotationId  `json:"annotation"`
			Views      json.RawMessage    `json:"views"`
		} `json:"cases"`
	}
	if err := json.Unmarshal(text, &table); err != nil {
		t.Fatal(err)
	}
	focal, unfocused := 0, 0
	for _, stated := range table.Cases {
		if stated.Annotation != nil {
			focal++
		} else {
			unfocused++
		}
		t.Run(stated.Why, func(t *testing.T) {
			views, err := api.DeriveViews(stated.Graph, stated.Resource, stated.Annotation)
			if err != nil {
				t.Fatal(err)
			}
			written, err := json.Marshal(views)
			if err != nil {
				t.Fatal(err)
			}
			var got, want any
			if err := json.Unmarshal(written, &got); err != nil {
				t.Fatal(err)
			}
			if err := json.Unmarshal(stated.Views, &want); err != nil {
				t.Fatal(err)
			}
			if !reflect.DeepEqual(got, want) {
				t.Errorf("the views are %s, and the table says %s", written, stated.Views)
			}
		})
	}
	if focal == 0 || unfocused == 0 {
		t.Errorf("the table has %d cases with a focal annotation and %d without: it needs both", focal, unfocused)
	}
}
