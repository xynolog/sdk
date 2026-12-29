package xynolog

// A resource's anchored text: the text of a PDF, or of another file whose text
// is not its bytes, with where each word is.
//
// It is one of the resource's files, which Browse.ResourceAnchoredText asks for
// and unpacks. UnpackAnchoredText unpacks one that a program holds already.
//
// Every SDK has this, and protocol/specs/src/text/unpack-cases.json holds each
// to one answer. This package's tests run it.

import (
	"encoding/json"
	"fmt"
	"math"
	"reflect"
	"unicode/utf8"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/required"
)

// UnpackAnchoredText is the bytes of an anchored text unpacked: the text with
// an item for each word, in the file's order, and what the file says of how it
// was read; or the decline that says why there is none.
//
// A file is taken whole or refused whole. One that is no JSON, is not of the
// shape PageAnchoredText, or has a word that is no stretch of its text is
// refused as a *TransportError whose code is api.TransportErrorCodeError.
func UnpackAnchoredText(data []byte) (api.ExtractionOutcome, error) {
	var outcome api.ExtractionOutcome
	if required.NotJSON(data) != nil {
		return outcome, noAnchoredText("it is no JSON")
	}
	read, fault, faulty := required.Read(data, reflect.TypeFor[api.PageAnchoredText]())
	if faulty {
		return outcome, noAnchoredText(fault.String())
	}
	var packed api.PageAnchoredText
	if json.Unmarshal(read, &packed) != nil {
		return outcome, noAnchoredText(required.Undecoded.String())
	}
	member, err := packed.Member()
	if err != nil {
		return outcome, noAnchoredText(required.Undecoded.String())
	}
	switch packed := member.(type) {
	case api.PageAnchoredTextDeclined:
		return outcome, outcome.From(api.ExtractionDeclined{Kind: api.ExtractionDeclinedKindDeclined, Declined: packed.Declined})
	case api.PageAnchoredTextExtracted:
		length := utf8.RuneCountInString(packed.Text)
		items := []api.PdfTextItem{}
		for at, line := range packed.Lines {
			for place, word := range line.Words {
				item, ok := itemOf(line, word, length)
				if !ok {
					return outcome, noAnchoredText(fmt.Sprintf("its `lines[%d].words[%d]` is no stretch of its text", at, place))
				}
				items = append(items, item)
			}
		}
		return outcome, outcome.From(api.ExtractedText{
			Kind: api.ExtractedTextKindExtracted, Text: packed.Text, Items: items, Method: packed.Method, PdfClass: packed.PdfClass,
			OcrConfidence: packed.OcrConfidence, UnreadPages: packed.UnreadPages,
		})
	default:
		panic(fmt.Sprintf("a PageAnchoredText is a %T", member))
	}
}

// itemOf is a word of line, [x, width, start, end], as an item; false where it
// is no stretch of a text of length code points.
func itemOf(line api.PageAnchoredTextExtractedLinesItem, word []float64, length int) (api.PdfTextItem, bool) {
	if len(word) != 4 {
		return api.PdfTextItem{}, false
	}
	start, end := word[2], word[3]
	if start != math.Trunc(start) || end != math.Trunc(end) || start < 0 || start >= end || end > float64(length) {
		return api.PdfTextItem{}, false
	}
	return api.PdfTextItem{Start: int(start), End: int(end), Page: line.P, X: word[0], Y: line.Y, Width: word[1], Height: line.H}, true
}

// noAnchoredText refuses a file as no anchored text, for why.
func noAnchoredText(why string) error {
	return transportErrorWithoutResponse("The file is not an anchored text: "+why, api.TransportErrorCodeError)
}
