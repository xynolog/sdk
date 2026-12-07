package annotations

// Where a span of a PDF's text is on its pages, held to the `cases` of
// annotations/pdf-locate-cases.json. The table's `claims` and `landing` are
// the first-party worker's, and no SDK's.

import (
	"encoding/json"
	"slices"
	"testing"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

func TestASpanIsLocatedAsTheTableSays(t *testing.T) {
	table := protocoldata.LoadAnnotationsPdfLocateCases(protocolroot.Root)
	if len(table.Cases) == 0 {
		t.Fatal("the table has no case")
	}
	for _, stated := range table.Cases {
		var anchored api.AnchoredText
		if err := json.Unmarshal(stated.Anchored, &anchored); err != nil {
			t.Fatalf("%s: the anchored text does not decode: %v", stated.Why, err)
		}
		statedOverlapping := make([]api.PdfTextItem, len(stated.Overlapping))
		for i, item := range stated.Overlapping {
			if err := json.Unmarshal(item, &statedOverlapping[i]); err != nil {
				t.Fatalf("%s: an overlapping item does not decode: %v", stated.Why, err)
			}
		}
		statedRects := make([]api.PdfCoordinate, len(stated.Rects))
		for i, at := range stated.Rects {
			statedRects[i] = api.PdfCoordinate(at)
		}
		overlapping, rectangles := locate(anchored, stated.Span.Start, stated.Span.End)
		if !slices.Equal(overlapping, statedOverlapping) {
			t.Errorf("%s: the span overlaps %v, and the table says %v", stated.Why, overlapping, statedOverlapping)
		}
		fragments := make([]string, len(rectangles))
		for i, at := range rectangles {
			fragments[i] = fragmentOf(at)
		}
		if !slices.Equal(rectangles, statedRects) {
			t.Errorf("%s: the rectangles are %v, and the table says %v", stated.Why, rectangles, statedRects)
		}
		if !slices.Equal(fragments, stated.Fragments) {
			t.Errorf("%s: the fragments are %v, and the table says %v", stated.Why, fragments, stated.Fragments)
		}
	}
}

func TestANumberIsWrittenAsTheShortestDecimalWithNoExponent(t *testing.T) {
	hairline := api.PdfCoordinate{Page: 1, X: 72, Y: 700.25, Width: 0.00005, Height: 12}
	if got := fragmentOf(hairline); got != "page=1&viewrect=72,700.25,0.00005,12" {
		t.Errorf("a hairline is written %s", got)
	}
}
