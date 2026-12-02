package xynolog

// A resource's annotation list keeps its total as events write into it
// (protocol/specs/src/client/refresh.json, contract/CACHE-SEMANTICS.md
// B13b): an annotation the list lacks is added at its end and the total grows
// by one, and one it holds is replaced where it is and the total stays. Held
// to protocol/conformance/sdk/live/body-updated-appends.json, read as it is
// written: the list its backend answers is what the cache is first answered,
// each annotation an event it records carries is written as the client writes
// one, and each value its observer reaches or holds is the cache's list then,
// as browse.annotations shows it. The case states no total: the one the
// backend answered with stays the list's length, as refresh.json says.

import (
	"bytes"
	"context"
	"encoding/json"
	"os"
	"path/filepath"
	"testing"

	"github.com/xynolog/sdk/go/api"
)

// statedAs is what value states, with names resolved, as T.
func statedAs[T any](t *testing.T, names map[string]any, value any) T {
	t.Helper()
	resolved, known := stated(t, names, value)
	if !known {
		t.Fatalf("%v states what only a run tells", value)
	}
	text, err := json.Marshal(resolved)
	if err != nil {
		t.Fatal(err)
	}
	var read T
	if err := json.Unmarshal(text, &read); err != nil {
		t.Fatal(err)
	}
	return read
}

func TestAnAnnotationAnEventAddsGrowsTheListsTotalAndOneItReplacesKeepsIt(t *testing.T) {
	text, err := os.ReadFile(filepath.Join("..", "protocol", "conformance", "sdk", "live", "body-updated-appends.json"))
	if err != nil {
		t.Fatal(err)
	}
	decoder := json.NewDecoder(bytes.NewReader(text))
	decoder.UseNumber()
	var stating struct {
		Steps []map[string]any `json:"steps"`
	}
	if err := decoder.Decode(&stating); err != nil {
		t.Fatal(err)
	}

	ctx, cancel := context.WithCancel(context.Background())
	runner := &workers{ctx: ctx, cancel: cancel}
	var answered api.GetAnnotationsResponse
	v := &live{}
	v.annotations = NewCache(func(context.Context, api.ResourceId) (api.GetAnnotationsResponse, error) { return answered, nil }, runner.run, nil)
	t.Cleanup(func() {
		v.annotations.Close()
		cancel()
		runner.wg.Wait()
	})

	names := corpusBound()
	var resource api.ResourceId
	recorded, held := 0, 0
	for _, step := range stating.Steps {
		if bindings, ok := step["let"].(map[string]any); ok {
			boundBy(t, names, bindings)
		}
		switch {
		case step["backend"] == "annotations":
			with := statedAs[struct {
				Resource    api.ResourceId             `json:"resource"`
				Annotations api.GetAnnotationsResponse `json:"annotations"`
			}](t, names, step["with"])
			resource, answered = with.Resource, with.Annotations
			if _, err := v.annotations.Fetch(ctx, resource); err != nil {
				t.Fatal(err)
			}
		case step["backend"] == "record":
			with := statedAs[struct {
				Resource api.ResourceId `json:"resource"`
				Enriched struct {
					Annotation api.Annotation `json:"annotation"`
				} `json:"enriched"`
			}](t, names, step["with"])
			v.writeAnnotations(cacheSubject{resource: with.Resource, written: &with.Enriched.Annotation})
			recorded++
		case step["reaches"] != nil || step["holds"] != nil:
			want := statedAs[struct {
				Value any `json:"value"`
			}](t, names, step["state"]).Value
			value, ok := v.annotations.Get(resource)
			if !ok {
				t.Fatalf("the list of %s holds no value", resource)
			}
			if got := plain(t, value.Annotations); !writtenAsRead(plain(t, want), got) {
				t.Errorf("after %d events the list is %v, want %v", recorded, got, want)
			}
			if value.Total != len(value.Annotations) {
				t.Errorf("after %d events the list of %d annotations states the total %d", recorded, len(value.Annotations), value.Total)
			}
			held++
		}
	}
	if recorded < 2 || held < 3 {
		t.Fatalf("the case recorded %d events and held %d values: it was not read", recorded, held)
	}
}
