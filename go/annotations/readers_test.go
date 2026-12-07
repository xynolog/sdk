package annotations_test

// The annotation readers, held to annotations/reader-cases.json: the table
// every SDK's readers run.

import (
	"encoding/json"
	"reflect"
	"slices"
	"strings"
	"testing"

	"github.com/xynolog/sdk/go/annotations"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

// optional is a reader's answer as the table writes it: the value, or null
// for none.
func optional[T any](value T, ok bool) any {
	if !ok {
		return nil
	}
	return value
}

// read is what one reader answers of an annotation, and what a case's reads
// say it answers, as the table writes them; false for a reader this runner
// does not know.
func read(reader string, annotation api.Annotation, reads protocoldata.AnnotationsReaderCasesReads) (answer, stated any, known bool) {
	selector := annotations.TargetSelector(annotation.Target)
	switch reader {
	case "bodySource":
		id, ok := annotations.BodySource(annotation.Body)
		return optional(id.String(), ok), reads.BodySource, true
	case "isBodyResolved":
		return annotations.IsBodyResolved(annotation.Body), reads.IsBodyResolved, true
	case "targetSource":
		return annotations.TargetSource(annotation.Target).String(), reads.TargetSource, true
	case "targetSelector":
		if selector == nil {
			return nil, reads.TargetSelector, true
		}
		return *selector, reads.TargetSelector, true
	case "isHighlight":
		return annotations.IsHighlight(annotation), reads.IsHighlight, true
	case "isReference":
		return annotations.IsReference(annotation), reads.IsReference, true
	case "isAssessment":
		return annotations.IsAssessment(annotation), reads.IsAssessment, true
	case "isComment":
		return annotations.IsComment(annotation), reads.IsComment, true
	case "isTag":
		return annotations.IsTag(annotation), reads.IsTag, true
	case "commentText":
		return optional(annotations.CommentText(annotation)), reads.CommentText, true
	case "isStubReference":
		return annotations.IsStubReference(annotation), reads.IsStubReference, true
	case "isResolvedReference":
		return annotations.IsResolvedReference(annotation), reads.IsResolvedReference, true
	case "exactText":
		return annotations.ExactText(selector), reads.ExactText, true
	case "annotationExactText":
		return annotations.AnnotationExactText(annotation), reads.AnnotationExactText, true
	case "textQuoteSelector":
		if selector == nil {
			return nil, reads.TextQuoteSelector, true
		}
		return optional(annotations.TextQuoteSelector(*selector)), reads.TextQuoteSelector, true
	case "entityTypes":
		return annotations.EntityTypes(annotation), reads.EntityTypes, true
	case "tagCategory":
		return optional(annotations.TagCategory(annotation)), reads.TagCategory, true
	case "tagSchemaId":
		return optional(annotations.TagSchemaId(annotation)), reads.TagSchemaId, true
	}
	return nil, nil, false
}

// asJSON is a value as JSON reads it back, so two values compare as the wire
// writes them.
func asJSON(t *testing.T, value any) any {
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

func TestEveryReaderGivesWhatTheTableSaysOfEveryAnnotation(t *testing.T) {
	table := protocoldata.LoadAnnotationsReaderCases(protocolroot.Root)
	if len(table.Cases) == 0 || len(table.Readers) == 0 {
		t.Fatal("the table was not read")
	}
	var empty api.Annotation
	for _, reader := range table.Readers {
		if _, _, known := read(reader, empty, protocoldata.AnnotationsReaderCasesReads{}); !known {
			t.Errorf("the table names the reader %s, which this runner does not run", reader)
		}
	}
	for _, member := range reflect.VisibleFields(reflect.TypeFor[protocoldata.AnnotationsReaderCasesReads]()) {
		reader, _, _ := strings.Cut(member.Tag.Get("json"), ",")
		if !slices.Contains(table.Readers, reader) {
			t.Errorf("a case states %s, which the table names as no reader", reader)
		}
	}
	for _, stated := range table.Cases {
		var annotation api.Annotation
		if err := json.Unmarshal(stated.Annotation, &annotation); err != nil {
			t.Fatalf("%s: the annotation does not decode: %v", stated.Why, err)
		}
		for _, reader := range table.Readers {
			answer, expected, _ := read(reader, annotation, stated.Reads)
			if got, want := asJSON(t, answer), asJSON(t, expected); !reflect.DeepEqual(got, want) {
				t.Errorf("%s: %s gives %v, and the table says %v", stated.Why, reader, got, want)
			}
		}
	}
}
