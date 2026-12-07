package annotations_test

// The annotation a worker commits, held to annotations/builder-cases.json:
// the table every SDK's builders run. AnnotationOfSpan runs its `cases`, and
// AnnotationOfResource its `resources`.

import (
	"encoding/json"
	"errors"
	"reflect"
	"slices"
	"testing"
	"time"

	"github.com/xynolog/sdk/go/annotations"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

// createdLayout is an RFC 3339 date-time in UTC to the millisecond.
const createdLayout = "2006-01-02T15:04:05.000Z"

// builderCase is what a case of the table states, whichever it is: why, and
// the annotation built or the refusal.
type builderCase struct {
	why        string
	annotation json.RawMessage
	refused    api.SpanRefusal
}

// offset is a span's offset as Go states it, an int; false for a number the
// table states that no int is.
func offset(stated float64) (int, bool) {
	whole := int(stated)
	return whole, float64(whole) == stated
}

// decodedAs is raw, a member the table states as JSON, read as the wire reads
// a T.
func decodedAs[T any](t *testing.T, why string, raw json.RawMessage) T {
	t.Helper()
	var read T
	if err := json.Unmarshal(raw, &read); err != nil {
		t.Fatalf("%s: %s does not read as %T: %v", why, raw, read, err)
	}
	return read
}

// resourceOf is the resource a case names.
func resourceOf(t *testing.T, why, stated string) api.ResourceId {
	t.Helper()
	resource, err := api.ParseResourceId(stated)
	if err != nil {
		t.Fatalf("%s: %v", why, err)
	}
	return resource
}

// agentOf is what made the annotation, as a worker states it, read as the
// wire reads an agent.
func agentOf(t *testing.T, why string, stated protocoldata.AnnotationsBuilderCasesGenerator) api.Agent {
	t.Helper()
	written, err := json.Marshal(stated)
	if err != nil {
		t.Fatalf("%s: %v", why, err)
	}
	return decodedAs[api.Agent](t, why, written)
}

// bodyOf is the body a case gives, nil for none.
func bodyOf(t *testing.T, why string, stated json.RawMessage) *api.AnnotationBodies {
	t.Helper()
	if stated == nil {
		return nil
	}
	return decodedAs[*api.AnnotationBodies](t, why, stated)
}

// asBuilt is what the case built, checked against what the table says: the
// annotation less what no case can state, which is checked here to be the
// moment it was built, or the refusal.
func asBuilt(t *testing.T, unstated []string, stated builderCase, build func() (api.Annotation, error)) {
	t.Helper()
	before := time.Now().UTC().Truncate(time.Millisecond)
	annotation, err := build()
	after := time.Now().UTC()
	if stated.refused != "" {
		var refusal *annotations.SpanRefusedError
		if !errors.As(err, &refusal) || refusal.Code != stated.refused {
			t.Errorf("%s: built with %v, and the table says it is refused, %s", stated.why, err, stated.refused)
		}
		return
	}
	if err != nil {
		t.Errorf("%s: %v", stated.why, err)
		return
	}
	written, ok := asJSON(t, annotation).(map[string]any)
	if !ok {
		t.Fatalf("%s: an annotation is not written as an object", stated.why)
	}
	if !slices.Equal(unstated, []string{"created"}) {
		t.Fatalf("the table says no case states %v, and this runner checks created alone", unstated)
	}
	created, isText := written["created"].(string)
	at, err := time.Parse(createdLayout, created)
	if !isText || err != nil || at.Before(before) || at.After(after) {
		t.Errorf("%s: created %v, which is not the moment it was built in UTC to the millisecond", stated.why, written["created"])
	}
	delete(written, "created")
	var want any
	if err := json.Unmarshal(stated.annotation, &want); err != nil {
		t.Fatal(err)
	}
	if !reflect.DeepEqual(any(written), want) {
		t.Errorf("%s: built %v, and the table says %v", stated.why, written, want)
	}
}

func readBuilderTable(t *testing.T) protocoldata.AnnotationsBuilderCases {
	t.Helper()
	table := protocoldata.LoadAnnotationsBuilderCases(protocolroot.Root)
	if len(table.Cases) == 0 || len(table.Resources) == 0 {
		t.Fatal("the table was not read")
	}
	return table
}

func TestAnnotationOfSpanBuildsOrRefusesAsTheTableSays(t *testing.T) {
	table := readBuilderTable(t)
	for _, item := range table.Cases {
		var (
			stated builderCase
			of     annotations.OfSpan
			// given is the span of a refused case, as given, which may be no TextSpan.
			given *protocoldata.AnnotationsBuilderCasesSpan
		)
		switch {
		case item.TextBuilt != nil:
			row := item.TextBuilt
			stated = builderCase{why: row.Why, annotation: row.Annotation}
			of = annotations.OfSpan{ResourceID: resourceOf(t, row.Why, row.ResourceId), Motivation: api.Motivation(row.Motivation), Generator: agentOf(t, row.Why, row.Generator), Body: bodyOf(t, row.Why, row.Body)}
			of.Span = decodedAs[api.TextSpan](t, row.Why, row.Span)
			of.Text = row.Text
		case item.TextRefused != nil:
			row := item.TextRefused
			stated = builderCase{why: row.Why, refused: api.SpanRefusal(row.Refused)}
			of = annotations.OfSpan{ResourceID: resourceOf(t, row.Why, row.ResourceId), Motivation: api.Motivation(row.Motivation), Generator: agentOf(t, row.Why, row.Generator), Body: bodyOf(t, row.Why, row.Body)}
			given = &row.Span
			of.Text = row.Text
		case item.PdfBuilt != nil:
			row := item.PdfBuilt
			stated = builderCase{why: row.Why, annotation: row.Annotation}
			of = annotations.OfSpan{ResourceID: resourceOf(t, row.Why, row.ResourceId), Motivation: api.Motivation(row.Motivation), Generator: agentOf(t, row.Why, row.Generator), Body: bodyOf(t, row.Why, row.Body)}
			of.Span = decodedAs[api.TextSpan](t, row.Why, row.Span)
			of.Anchored = new(decodedAs[api.AnchoredText](t, row.Why, row.Anchored))
		case item.PdfRefused != nil:
			row := item.PdfRefused
			stated = builderCase{why: row.Why, refused: api.SpanRefusal(row.Refused)}
			of = annotations.OfSpan{ResourceID: resourceOf(t, row.Why, row.ResourceId), Motivation: api.Motivation(row.Motivation), Generator: agentOf(t, row.Why, row.Generator), Body: bodyOf(t, row.Why, row.Body)}
			given = &row.Span
			of.Anchored = new(decodedAs[api.AnchoredText](t, row.Why, row.Anchored))
		default:
			t.Fatal("a case of no member the table's model states")
		}
		if given != nil {
			start, startOK := offset(given.Start)
			end, endOK := offset(given.End)
			if !startOK || !endOK {
				// A span here holds two ints, so an offset that is no whole number is refused where the span is made.
				if stated.refused != api.SpanRefusalSpanOutOfRange {
					t.Errorf("%s: offsets %v to %v are no ints, and the table says %q", stated.why, given.Start, given.End, stated.refused)
				}
				continue
			}
			of.Span = api.TextSpan{Start: start, End: end, Exact: given.Exact, Prefix: given.Prefix, Suffix: given.Suffix}
		}
		asBuilt(t, table.Unstated.Cases, stated, func() (api.Annotation, error) { return annotations.AnnotationOfSpan(of) })
	}
}

func TestAnnotationOfResourceBuildsAsTheTableSays(t *testing.T) {
	table := readBuilderTable(t)
	for _, row := range table.Resources {
		of := annotations.OfResource{ResourceID: resourceOf(t, row.Why, row.ResourceId), Motivation: api.Motivation(row.Motivation), Body: bodyOf(t, row.Why, row.Body)}
		if row.Generator != nil {
			of.Generator = new(agentOf(t, row.Why, *row.Generator))
		}
		asBuilt(t, table.Unstated.Resources, builderCase{why: row.Why, annotation: row.Annotation}, func() (api.Annotation, error) { return annotations.AnnotationOfResource(of) })
	}
}

func TestABuilderRefusesWhatItWasNotGiven(t *testing.T) {
	resource, err := api.ParseResourceId("res-1")
	if err != nil {
		t.Fatal(err)
	}
	var generator api.Agent
	if err := generator.UnmarshalJSON([]byte(`{"@type":"Software","@id":"did:web:kb.example:agents:a","name":"a"}`)); err != nil {
		t.Fatal(err)
	}
	span := api.TextSpan{Start: 0, End: 3, Exact: "Ada"}
	whole := annotations.OfSpan{ResourceID: resource, Motivation: api.MotivationHighlighting, Generator: generator, Span: span, Text: "Ada"}
	if _, err := annotations.AnnotationOfSpan(whole); err != nil {
		t.Fatalf("the span every check below takes one thing from is refused: %v", err)
	}
	for why, of := range map[string]annotations.OfSpan{
		"no resource":             {Motivation: whole.Motivation, Generator: whole.Generator, Span: span, Text: whole.Text},
		"no motivation":           {ResourceID: resource, Generator: whole.Generator, Span: span, Text: whole.Text},
		"no generator":            {ResourceID: resource, Motivation: whole.Motivation, Span: span, Text: whole.Text},
		"a text and a PDF's both": {ResourceID: resource, Motivation: whole.Motivation, Generator: whole.Generator, Span: span, Text: whole.Text, Anchored: &api.AnchoredText{Text: "Ada"}},
	} {
		if _, err := annotations.AnnotationOfSpan(of); err == nil {
			t.Errorf("an annotation of a span was built with %s", why)
		}
	}
	for why, of := range map[string]annotations.OfResource{
		"no resource":   {Motivation: api.MotivationLinking},
		"no motivation": {ResourceID: resource},
	} {
		if _, err := annotations.AnnotationOfResource(of); err == nil {
			t.Errorf("an annotation of a resource was built with %s", why)
		}
	}
}
