package annotations

// The text under a rectangle on a page of a PDF.
//
// A person annotates a PDF by drawing a rectangle on one of its pages, and the
// annotation quotes the text under it. This is the other direction of locate,
// and protocol/specs/src/annotations/text-under-cases.json holds the rule, for
// this and for every other SDK.

import (
	"cmp"
	"slices"
	"strings"

	"github.com/xynolog/sdk/go/api"
)

// covered is how much of an item's area a rectangle has to have for the item
// to be under it. A rectangle drawn by hand runs over the edges of the lines
// beside the ones it is meant for, and clips a word it is not meant for.
const covered = 0.5

// isUnder is whether item is under rectangle. An item of no area never is.
func isUnder(rectangle api.PdfCoordinate, item api.PdfTextItem) bool {
	width := min(item.X+item.Width, rectangle.X+rectangle.Width) - max(item.X, rectangle.X)
	height := min(item.Y+item.Height, rectangle.Y+rectangle.Height) - max(item.Y, rectangle.Y)
	return item.Page == rectangle.Page && width > 0 && height > 0 && width*height >= covered*item.Width*item.Height
}

// TextUnder is the text under rectangle, for the quote of an annotation drawn
// there: the items at least half of which it covers, in the text's order, each
// whole. Between two of them stands the text's own white space, or one space
// for words the rectangle missed. It is empty where the rectangle covers none,
// and then the annotation has no quote.
//
// An anchored text that has an item which is no stretch of its text is a
// SpanRefusedError, as it is to AnnotationOfSpan.
func TextUnder(anchored api.AnchoredText, rectangle api.PdfCoordinate) (string, error) {
	text := offsetsOf(anchored.Text)
	if err := refuseStrays(anchored, text); err != nil {
		return "", err
	}
	var under []api.PdfTextItem
	for _, item := range anchored.Items {
		if isUnder(rectangle, item) {
			under = append(under, item)
		}
	}
	slices.SortStableFunc(under, func(a, b api.PdfTextItem) int { return cmp.Compare(a.Start, b.Start) })
	var quoted strings.Builder
	for index, item := range under {
		if index > 0 {
			gap := text.between(min(under[index-1].End, item.Start), item.Start)
			if trimmed(gap) != "" {
				gap = " "
			}
			quoted.WriteString(gap)
		}
		quoted.WriteString(text.between(item.Start, item.End))
	}
	return trimmed(quoted.String()), nil
}
