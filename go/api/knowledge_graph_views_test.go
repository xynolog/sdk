package api_test

// The views of a knowledge graph's main resource, held to the `cases` of
// librarian/derive-views-cases.json.

import (
	"encoding/json"
	"reflect"
	"testing"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

// writtenBack is value as JSON reads it back, so two values compare as the
// wire writes them.
func writtenBack(t *testing.T, value any) any {
	t.Helper()
	written, err := json.Marshal(value)
	if err != nil {
		t.Fatal(err)
	}
	var back any
	if err := json.Unmarshal(written, &back); err != nil {
		t.Fatal(err)
	}
	return back
}

func TestTheViewsOfAGraphAreReadAsTheTableSays(t *testing.T) {
	table := protocoldata.LoadLibrarianDeriveViewsCases(protocolroot.Root)
	if len(table.Cases) == 0 {
		t.Fatal("the table has no case")
	}
	focal, unfocused := 0, 0
	for _, stated := range table.Cases {
		if stated.Annotation != nil {
			focal++
		} else {
			unfocused++
		}
		t.Run(stated.Why, func(t *testing.T) {
			var graph api.KnowledgeGraph
			if err := json.Unmarshal(stated.Graph, &graph); err != nil {
				t.Fatal(err)
			}
			resource, err := api.ParseResourceId(stated.Resource)
			if err != nil {
				t.Fatal(err)
			}
			var annotation *api.AnnotationId
			if stated.Annotation != nil {
				id, err := api.ParseAnnotationId(*stated.Annotation)
				if err != nil {
					t.Fatal(err)
				}
				annotation = &id
			}
			views, err := api.DeriveViews(graph, resource, annotation)
			if err != nil {
				t.Fatal(err)
			}
			if got, want := writtenBack(t, views), writtenBack(t, stated.Views); !reflect.DeepEqual(got, want) {
				t.Errorf("the views are %v, and the table says %v", got, want)
			}
		})
	}
	if focal == 0 || unfocused == 0 {
		t.Errorf("the table has %d cases with a focal annotation and %d without: it needs both", focal, unfocused)
	}
}
