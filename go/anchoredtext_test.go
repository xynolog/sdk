package xynolog_test

// A resource's anchored text, read and unpacked.

import (
	"context"
	"errors"
	"net/http"
	"net/http/httptest"
	"reflect"
	"strings"
	"testing"
	"time"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

func TestTheUnpackCases(t *testing.T) {
	unpacked, refused := 0, 0
	for _, c := range protocoldata.LoadTextUnpackCases(protocolroot.Root).Cases {
		switch {
		case c.Unpacked != nil:
			unpacked++
			read, err := xynolog.UnpackAnchoredText([]byte(c.Unpacked.Packed))
			if err != nil {
				t.Errorf("%s: %v", c.Unpacked.Why, err)
				continue
			}
			// What the file does not say is absent from what is written.
			if !reflect.DeepEqual(normal(t, read), normal(t, c.Unpacked.Unpacked)) {
				t.Errorf("%s: unpacked\n %v\nwant\n %v", c.Unpacked.Why, normal(t, read), normal(t, c.Unpacked.Unpacked))
			}
		case c.Refused != nil:
			refused++
			read, err := xynolog.UnpackAnchoredText([]byte(c.Refused.Packed))
			var failed *xynolog.TransportError
			if !errors.As(err, &failed) || failed.Code != api.TransportErrorCodeError || !strings.HasPrefix(failed.Message, "The file is not an anchored text: ") {
				t.Errorf("%s: it is unpacked as %v, and the error is %v", c.Refused.Why, normal(t, read), err)
			}
		}
	}
	if unpacked == 0 || refused == 0 {
		t.Fatalf("the table has %d cases unpacked and %d refused", unpacked, refused)
	}
}

func TestARefusedAnchoredTextSaysWhatIsWrongWithIt(t *testing.T) {
	for packed, why := range map[string]string{
		`no text at all`:            "it is no JSON",
		`{"text":"Ada","lines":[]}`: "it has no `method`",
		`{"text":"Ada","lines":[{"p":1,"y":0,"h":1,"words":[[0,1,0,3]]},{"p":1,"y":0,"h":1,"words":[[0,1,0,3],[0,1,3,4]]}],"method":"ocr"}`: "its `lines[1].words[1]` is no stretch of its text",
	} {
		if _, err := xynolog.UnpackAnchoredText([]byte(packed)); err == nil || err.Error() != "The file is not an anchored text: "+why {
			t.Errorf("%s is refused with %v, want that %s", packed, err, why)
		}
	}
}

// A refusal that doesn't say why there is no text is a failure of the read, and
// is reported as one. The shared cases (sdk/live/anchored-text-read) hold the
// refusals that are answers.
func TestARefusalThatDoesNotSayThereIsNoTextIsAFailure(t *testing.T) {
	for _, refusal := range []struct {
		status int
		body   string
		code   api.TransportErrorCode
	}{
		{http.StatusNotFound, "no such page", api.TransportErrorCodeNotFound},
		{http.StatusNotFound, `{"error":"No such page"}`, api.TransportErrorCodeNotFound},
		{http.StatusNotFound, `{"error":"No such page","code":"not-yet"}`, api.TransportErrorCodeNotFound},
		{http.StatusNotAcceptable, `{"error":"Not acceptable"}`, api.TransportErrorCodeError},
		{http.StatusForbidden, `{"error":"Not yours","code":"representation"}`, api.TransportErrorCodeForbidden},
	} {
		gateway := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
			w.WriteHeader(refusal.status)
			_, _ = w.Write([]byte(refusal.body))
		}))
		transport := xynolog.NewHTTPTransport(xynolog.HTTPTransportConfig{BaseURL: gateway.URL, Token: xynolog.NewVariable(""), HTTP: &http.Client{}, Timing: xynolog.DefaultTransportTiming()})
		reported := make(chan error, 1)
		stop := transport.Failures(func(failure *xynolog.TransportError) { reported <- failure })

		answer, err := xynolog.NewHTTPContentTransport(transport).GetAnchoredText(context.Background(), resourceOf(t, "res-1"))
		var failed *xynolog.TransportError
		if !errors.As(err, &failed) || failed.Code != refusal.code {
			t.Errorf("%d %s: the read gave %v and failed with %v, want the code %q", refusal.status, refusal.body, answer, err, refusal.code)
		}
		select {
		case told := <-reported:
			if told != err {
				t.Errorf("%d %s: %v is reported, want %v", refusal.status, refusal.body, told, err)
			}
		case <-time.After(5 * time.Second):
			t.Errorf("%d %s: the failure is reported to nobody", refusal.status, refusal.body)
		}
		stop()
		transport.Close()
		gateway.Close()
	}
}
