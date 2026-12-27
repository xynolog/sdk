package annotations_test

import (
	"errors"
	"testing"

	"github.com/xynolog/sdk/go/annotations"
	"github.com/xynolog/sdk/go/api"
)

func TestAnAnchoredTextWithAnItemOutsideItIsRefusedWhereverTheRectangleIs(t *testing.T) {
	anchored := api.AnchoredText{
		Text:  "Hello",
		Items: []api.PdfTextItem{{Start: 0, End: 6, Page: 1, X: 72, Y: 700, Width: 30, Height: 12}},
	}
	elsewhere := api.PdfCoordinate{Page: 2, X: 0, Y: 0, Width: 10, Height: 10}
	under, err := annotations.TextUnder(anchored, elsewhere)
	var refusal *annotations.SpanRefusedError
	if !errors.As(err, &refusal) || refusal.Code != api.SpanRefusalItemOutOfRange {
		t.Errorf("the text under it is %q and the error %v, which is not %s", under, err, api.SpanRefusalItemOutOfRange)
	}
}
