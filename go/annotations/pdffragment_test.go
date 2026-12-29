package annotations_test

// A rectangle on a page of a PDF as a FragmentSelector and back, held to
// annotations/pdf-fragment-cases.json: the table every SDK's pair runs. No JSON
// text is a NaN or an infinity, so what the writer does with one is held here,
// with a negative zero and the round trip.

import (
	"encoding/json"
	"math"
	"reflect"
	"slices"
	"testing"

	"github.com/xynolog/sdk/go/annotations"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

// aLine is a rectangle around a line of text.
var aLine = api.PdfCoordinate{Page: 1, X: 72, Y: 700, Width: 240, Height: 12}

// selectorStated is the selector a case states.
func selectorStated(t *testing.T, why string, stated json.RawMessage) api.FragmentSelector {
	t.Helper()
	var selector api.FragmentSelector
	if err := json.Unmarshal(stated, &selector); err != nil {
		t.Fatalf("%s: the selector does not decode: %v", why, err)
	}
	return selector
}

func TestTheFunctionsOfAPdfsRectangleAreTheOnesTheTableNames(t *testing.T) {
	named := protocoldata.LoadAnnotationsPdfFragmentCases(protocolroot.Root).Functions
	if !slices.Equal(named, []string{"pdfRectangle", "pdfFragment"}) {
		t.Errorf("the table names %v, and these tests run pdfRectangle and pdfFragment", named)
	}
}

func TestASelectorFindsTheRectangleTheTableSays(t *testing.T) {
	found, none := 0, 0
	for _, c := range protocoldata.LoadAnnotationsPdfFragmentCases(protocolroot.Root).Read {
		rectangle, ok := annotations.PdfRectangle(selectorStated(t, c.Why, c.Selector))
		if c.Rectangle == nil {
			none++
			if ok {
				t.Errorf("%s: it finds %v, and the table says none", c.Why, rectangle)
			}
			continue
		}
		found++
		if want := api.PdfCoordinate(*c.Rectangle); !ok || rectangle != want {
			t.Errorf("%s: it finds %v (%t), and the table says %v", c.Why, rectangle, ok, want)
		}
	}
	if found == 0 || none == 0 {
		t.Fatalf("the table has %d selectors that find a rectangle and %d that find none", found, none)
	}
}

func TestARectangleIsWrittenOrRefusedAsTheTableSays(t *testing.T) {
	written, refused := 0, 0
	for _, c := range protocoldata.LoadAnnotationsPdfFragmentCases(protocolroot.Root).Written {
		switch {
		case c.Written != nil:
			written++
			selector, err := annotations.PdfFragment(api.PdfCoordinate(c.Written.Rectangle))
			if want := selectorStated(t, c.Written.Why, c.Written.Selector); err != nil || !reflect.DeepEqual(selector, want) {
				t.Errorf("%s: it is written %q (%v), and the table says %q", c.Written.Why, selector.Value, err, want.Value)
			}
		case c.Refused != nil:
			// A page that is not whole is refused where the rectangle is read,
			// by its type, and the others by the writer.
			var rectangle api.PdfCoordinate
			if json.Unmarshal(c.Refused.Rectangle, &rectangle) != nil {
				continue
			}
			refused++
			if selector, err := annotations.PdfFragment(rectangle); err == nil {
				t.Errorf("%s: it is written %q, and the table says it is refused", c.Refused.Why, selector.Value)
			}
		}
	}
	if written == 0 || refused == 0 {
		t.Fatalf("the table has %d rectangles written and %d refused", written, refused)
	}
}

func TestARectangleWithANumberThatIsNotFiniteIsRefused(t *testing.T) {
	for _, none := range []float64{math.NaN(), math.Inf(1), math.Inf(-1)} {
		for member, of := range map[string]func(*api.PdfCoordinate) *float64{
			"x":      func(at *api.PdfCoordinate) *float64 { return &at.X },
			"y":      func(at *api.PdfCoordinate) *float64 { return &at.Y },
			"width":  func(at *api.PdfCoordinate) *float64 { return &at.Width },
			"height": func(at *api.PdfCoordinate) *float64 { return &at.Height },
		} {
			rectangle := aLine
			*of(&rectangle) = none
			if selector, err := annotations.PdfFragment(rectangle); err == nil {
				t.Errorf("a rectangle whose %s is %v is written %q", member, none, selector.Value)
			}
		}
	}
}

func TestANegativeZeroIsWrittenAs0(t *testing.T) {
	rectangle := aLine
	rectangle.X = math.Copysign(0, -1)
	if selector, err := annotations.PdfFragment(rectangle); err != nil || selector.Value != "page=1&viewrect=0,700,240,12" {
		t.Errorf("it is written %q (%v)", selector.Value, err)
	}
}

func TestASelectorFindsTheRectangleItWasWrittenOf(t *testing.T) {
	// Every power of two there is, where the fewest digits that read back as a
	// double are the hardest to find.
	for exponent := -1074; exponent < 1024; exponent++ {
		power := math.Ldexp(1, exponent)
		rectangle := api.PdfCoordinate{Page: 1, X: power, Y: -power, Width: power / 3, Height: power * 1.1}
		selector, err := annotations.PdfFragment(rectangle)
		if err != nil {
			t.Fatalf("%v is not written: %v", rectangle, err)
		}
		if got, ok := annotations.PdfRectangle(selector); !ok || got != rectangle {
			t.Fatalf("%v is written %q, which finds %v (%t)", rectangle, selector.Value, got, ok)
		}
	}
}
