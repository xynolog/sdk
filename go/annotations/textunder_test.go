package annotations_test

import (
	"encoding/json"
	"errors"
	"testing"

	"github.com/xynolog/sdk/go/annotations"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

func TestTheTextUnderCases(t *testing.T) {
	under := func(why string, anchored json.RawMessage, rect protocoldata.AnnotationsTextUnderCasesPdfCoordinate) (string, error) {
		t.Helper()
		var text api.AnchoredText
		if err := json.Unmarshal(anchored, &text); err != nil {
			t.Fatalf("%s: %v", why, err)
		}
		return annotations.TextUnder(text, api.PdfCoordinate(rect))
	}
	answered, refused := 0, 0
	for _, c := range protocoldata.LoadAnnotationsTextUnderCases(protocolroot.Root).Cases {
		switch {
		case c.Answered != nil:
			answered++
			if got, err := under(c.Answered.Why, c.Answered.Anchored, c.Answered.Rect); err != nil || got != c.Answered.Under {
				t.Errorf("%s: the text under it is %q (%v), want %q", c.Answered.Why, got, err, c.Answered.Under)
			}
		case c.Refused != nil:
			refused++
			got, err := under(c.Refused.Why, c.Refused.Anchored, c.Refused.Rect)
			var refusal *annotations.SpanRefusedError
			if !errors.As(err, &refusal) || string(refusal.Code) != c.Refused.Refused {
				t.Errorf("%s: the text under it is %q and the error %v, which is not %s", c.Refused.Why, got, err, c.Refused.Refused)
			}
		}
	}
	if answered == 0 || refused == 0 {
		t.Fatalf("the table has %d cases answered and %d refused", answered, refused)
	}
}
