package annotations

// Where a span of a PDF's text is on its pages.
//
// An annotation of a PDF is anchored by rectangles on its pages, so a span of
// the PDF's anchored text is located: one rectangle for each line it touches.
// protocol/specs/src/annotations/pdf-locate-cases.json holds the rule, for this and for
// every other SDK.
//
// A span's offsets and an item's count code points. Coordinates are PDF points
// from the bottom-left corner of the page, y growing upward.

import (
	"cmp"
	"math"
	"slices"

	"github.com/xynolog/sdk/go/api"
)

// sameLine is how many points of the first item of a line an item's y may be
// within and be on that line.
const sameLine = 2

// lines is a page's items as its lines, the top of the page first and each
// line from its left.
func lines(items []api.PdfTextItem) [][]api.PdfTextItem {
	ordered := slices.Clone(items)
	slices.SortStableFunc(ordered, func(a, b api.PdfTextItem) int {
		return cmp.Or(cmp.Compare(b.Y, a.Y), cmp.Compare(a.X, b.X))
	})
	var found [][]api.PdfTextItem
	for _, item := range ordered {
		if last := len(found) - 1; last >= 0 && math.Abs(item.Y-found[last][0].Y) <= sameLine {
			found[last] = append(found[last], item)
		} else {
			found = append(found, []api.PdfTextItem{item})
		}
	}
	return found
}

// edges is an item's left and right edges, each moved in where the span cuts
// the item: in proportion to the code points cut off.
func edges(item api.PdfTextItem, start, end int) (left, right float64) {
	count := float64(item.End - item.Start)
	left, right = item.X, item.X+item.Width
	if item.Start < start {
		left = item.X + item.Width*(float64(start-item.Start)/count)
	}
	if item.End > end {
		right = item.X + item.Width*(float64(end-item.Start)/count)
	}
	return left, right
}

// spanning is the rectangle that spans a line's items, as far as the span
// reaches into each.
func spanning(page int, line []api.PdfTextItem, start, end int) api.PdfCoordinate {
	x, right := math.Inf(1), math.Inf(-1)
	y, top := math.Inf(1), math.Inf(-1)
	for _, item := range line {
		left, itemRight := edges(item, start, end)
		x, right = min(x, left), max(right, itemRight)
		y, top = min(y, item.Y), max(top, item.Y+item.Height)
	}
	return api.PdfCoordinate{Page: page, X: x, Y: y, Width: right - x, Height: top - y}
}

// locate is the items a span of the anchored text overlaps, in the text's
// order, and a rectangle for each line of each page it touches. Pages come in
// the order their first overlapped item has in the text. A span that no item
// overlaps has neither, and an empty span overlaps none.
func locate(anchored api.AnchoredText, start, end int) ([]api.PdfTextItem, []api.PdfCoordinate) {
	// An empty span has no character for an item to hold, inside one as between two.
	if start == end {
		return nil, nil
	}
	var overlapping []api.PdfTextItem
	var pages []int
	onPage := map[int][]api.PdfTextItem{}
	for _, item := range anchored.Items {
		if item.Start < end && item.End > start {
			overlapping = append(overlapping, item)
			if _, seen := onPage[item.Page]; !seen {
				pages = append(pages, item.Page)
			}
			onPage[item.Page] = append(onPage[item.Page], item)
		}
	}
	var rectangles []api.PdfCoordinate
	for _, page := range pages {
		for _, line := range lines(onPage[page]) {
			rectangles = append(rectangles, spanning(page, line, start, end))
		}
	}
	return overlapping, rectangles
}
