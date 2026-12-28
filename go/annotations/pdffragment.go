package annotations

// A rectangle on a page of a PDF, written as a FragmentSelector and read from
// one.
//
// A rectangle is in PDF points from the bottom-left corner of its page, y
// growing upward. A selector's value has the parameters of RFC 3778, page and
// viewrect, and not its rectangle, which the RFC measures from the page's top
// left corner. How a value is written and read is Protocol's own rule:
// protocol/specs/src/annotations/pdf-fragment-cases.json holds it, for this and
// for every other SDK.

import (
	"fmt"
	"math"
	"regexp"
	"strconv"
	"strings"

	"github.com/xynolog/sdk/go/api"
)

// pdfFragments is what the selector of a rectangle on a page of a PDF conforms
// to.
const pdfFragments = "http://tools.ietf.org/rfc/rfc3778"

// lastPage is the greatest page an api.PdfCoordinate has. The first is 1.
const lastPage int64 = 1<<53 - 1

// A page's digits and a viewrect's number. strconv reads other texts too, such
// as +1 and inf.
var (
	pageDigits     = regexp.MustCompile(`^[0-9]+$`)
	viewrectNumber = regexp.MustCompile(`^-?[0-9]+(\.[0-9]+)?$`)
)

// decimal is a finite number in the digits a payload writes it in, and never
// with an exponent, which a viewrect has no form for. A negative zero is 0.
func decimal(number float64) string {
	if number == 0 {
		return "0"
	}
	return strconv.FormatFloat(number, 'f', -1, 64)
}

// PdfFragment is the selector of a rectangle on a page of a PDF, for an
// annotation drawn there. PdfRectangle reads it back as the same rectangle.
//
// A rectangle that no reader would find is an error: one on a page below 1 or
// above 9007199254740991, or with a number that is not finite.
func PdfFragment(rectangle api.PdfCoordinate) (api.FragmentSelector, error) {
	if rectangle.Page < 1 || int64(rectangle.Page) > lastPage {
		return api.FragmentSelector{}, fmt.Errorf("%d is no page of a PDF: the first is 1, and the last %d", rectangle.Page, lastPage)
	}
	viewrect := []float64{rectangle.X, rectangle.Y, rectangle.Width, rectangle.Height}
	written := make([]string, len(viewrect))
	for i, number := range viewrect {
		if math.IsNaN(number) || math.IsInf(number, 0) {
			return api.FragmentSelector{}, fmt.Errorf("%v is no rectangle on a page of a PDF: its numbers are not all finite", viewrect)
		}
		written[i] = decimal(number)
	}
	conformsTo := pdfFragments
	return api.FragmentSelector{
		Type:       api.FragmentSelectorTypeFragmentSelector,
		ConformsTo: &conformsTo,
		Value:      fmt.Sprintf("page=%d&viewrect=%s", rectangle.Page, strings.Join(written, ",")),
	}, nil
}

// PdfRectangle is the rectangle on a page of a PDF that a selector finds, and
// false where it finds none: a recording's selector, or one whose value lacks a
// page or a viewrect or has one that is none. What the selector conforms to is
// not read.
func PdfRectangle(selector api.FragmentSelector) (api.PdfCoordinate, bool) {
	parameters := map[string]string{}
	for piece := range strings.SplitSeq(selector.Value, "&") {
		name, value, isParameter := strings.Cut(piece, "=")
		if _, given := parameters[name]; isParameter && !given {
			parameters[name] = value
		}
	}
	if !pageDigits.MatchString(parameters["page"]) {
		return api.PdfCoordinate{}, false
	}
	page, err := strconv.Atoi(parameters["page"])
	if err != nil || page < 1 || int64(page) > lastPage {
		return api.PdfCoordinate{}, false
	}
	numbers := strings.Split(parameters["viewrect"], ",")
	if len(numbers) != 4 {
		return api.PdfCoordinate{}, false
	}
	var viewrect [4]float64
	for i, number := range numbers {
		if !viewrectNumber.MatchString(number) {
			return api.PdfCoordinate{}, false
		}
		// The one error left is a number past the greatest double.
		if viewrect[i], err = strconv.ParseFloat(number, 64); err != nil {
			return api.PdfCoordinate{}, false
		}
	}
	return api.PdfCoordinate{Page: page, X: viewrect[0], Y: viewrect[1], Width: viewrect[2], Height: viewrect[3]}, true
}
