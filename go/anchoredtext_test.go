package xynolog_test

// A resource's anchored text, chosen, read and unpacked: the two tables every
// SDK keeps to, and what a read does when the file a description names is not
// there, or holds other bytes.

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"reflect"
	"slices"
	"strings"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
	"github.com/xynolog/sdk/go/xynologtest"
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

// Two anchored texts, each the smallest there is.
const (
	noTextLayer = `{"declined":"no-text-layer"}`
	encrypted   = `{"declined":"encrypted"}`
)

// sumOf is the SHA-256 of a file's bytes, as its representation states it.
func sumOf(content string) string {
	sum := sha256.Sum256([]byte(content))
	return hex.EncodeToString(sum[:])
}

// scriptedContent is content whose next reads give what a test queued for
// them, one each, and which is the double it holds otherwise.
type scriptedContent struct {
	*xynologtest.InMemoryContent
	reads []scriptedRead
}

// scriptedRead is a file's bytes, or the code its read fails with.
type scriptedRead struct {
	bytes string
	fails api.TransportErrorCode
}

func (c *scriptedContent) GetBinary(ctx context.Context, resource api.ResourceId, checksum *string) (api.ResourceRepresentation, error) {
	// The double notes that it was asked, whatever is answered.
	held, err := c.InMemoryContent.GetBinary(ctx, resource, checksum)
	if len(c.reads) == 0 {
		return held, err
	}
	next := c.reads[0]
	c.reads = c.reads[1:]
	if next.fails != "" {
		return api.ResourceRepresentation{}, &xynolog.TransportError{Message: "scripted", Code: next.fails}
	}
	return api.ResourceRepresentation{Data: []byte(next.bytes), ContentType: "application/vnd.xynolog.anchored-text+json"}, nil
}

// textRead is what a read of res-1's anchored text gave, how often its
// description was asked for, and the checksum of each file it read.
type textRead struct {
	answer    api.AnchoredTextAnswer
	err       error
	described int
	files     []string
}

func (r textRead) code(t *testing.T) api.TransportErrorCode {
	t.Helper()
	var failed *xynolog.TransportError
	if !errors.As(r.err, &failed) {
		t.Fatalf("the read gave %v and failed with %v", normal(t, r.answer), r.err)
	}
	return failed.Code
}

// readingText reads res-1's anchored text where its description is described,
// one each time it is asked for, and its files read as reads.
func readingText(t *testing.T, described []string, reads ...scriptedRead) textRead {
	t.Helper()
	transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: bus.BridgedChannels})
	defer transport.Close()
	for _, resource := range described {
		transport.QueueReply(bus.BrowseResourceRequested.Request().Channel(), json.RawMessage(`{"resource":`+resource+`,"lastSequence":1}`))
	}
	content := &scriptedContent{InMemoryContent: xynologtest.NewInMemoryContent(), reads: reads}
	client := xynolog.NewClient(xynolog.ClientConfig{Transport: transport, Content: content, Timing: xynolog.DefaultClientTiming()})
	defer client.Close()
	var read textRead
	read.answer, read.err = client.Browse.ResourceAnchoredText(context.Background(), resourceOf(t, "res-1"))
	read.described = len(transport.RequestLog())
	for _, call := range content.Calls() {
		if call.Operation != "getBinary" || call.Checksum == nil {
			t.Fatalf("a read of an anchored text did %+v", call)
		}
		read.files = append(read.files, *call.Checksum)
	}
	return read
}

// aPaper is a PDF's description: its anchored text is packed, or it has none
// where packed is "".
func aPaper(packed string) string {
	display := sumOf("a PDF")
	representations := fmt.Sprintf(`{"mediaType":"application/pdf","rel":"display","checksum":%q}`, display)
	if packed != "" {
		representations += fmt.Sprintf(`,{"mediaType":"application/vnd.xynolog.anchored-text+json","rel":"anchored-text","checksum":%q,"contentChecksum":%q}`, sumOf(packed), display)
	}
	return `{"@context":"https://schema.org/","@id":"res-1","name":"A paper","representations":[` + representations + `]}`
}

// The text of a resource is the one the table says, and a read takes it by its
// checksum. Where there is none to take, the answer says so, and no file is
// read.
func TestTheAnchoredTextCases(t *testing.T) {
	chosen := func(why string, resource json.RawMessage) (string, *api.AnchoredTextAbsent) {
		t.Helper()
		var described api.ResourceDescriptor
		if err := json.Unmarshal(resource, &described); err != nil {
			t.Fatalf("%s: %v", why, err)
		}
		checksum, absent, err := xynolog.AnchoredTextChecksum(described)
		if err != nil {
			t.Fatalf("%s: %v", why, err)
		}
		return checksum, absent
	}
	taken, none := 0, 0
	for _, c := range protocoldata.LoadTextAnchoredTextCases(protocolroot.Root).Cases {
		switch {
		case c.Taken != nil:
			taken++
			why := c.Taken.Why
			if checksum, absent := chosen(why, c.Taken.Resource); absent != nil || checksum != c.Taken.Taken {
				t.Errorf("%s: %q is taken (%v), want %q", why, checksum, absent, c.Taken.Taken)
			}
			read := readingText(t, []string{string(c.Taken.Resource)}, scriptedRead{fails: api.TransportErrorCodeForbidden})
			if read.code(t) != api.TransportErrorCodeForbidden || read.described != 1 || !slices.Equal(read.files, []string{c.Taken.Taken}) {
				t.Errorf("%s: the read was %+v", why, read)
			}
		case c.Absent != nil:
			none++
			why, kind := c.Absent.Why, string(c.Absent.Absent)
			if checksum, absent := chosen(why, c.Absent.Resource); absent == nil || string(absent.Kind) != kind {
				t.Errorf("%s: %q is taken (%v), want none, %s", why, checksum, absent, kind)
			}
			read := readingText(t, []string{string(c.Absent.Resource)})
			if read.err != nil || !reflect.DeepEqual(normal(t, read.answer), map[string]any{"kind": kind}) || len(read.files) != 0 {
				t.Errorf("%s: the read was %+v", why, read)
			}
		}
	}
	if taken == 0 || none == 0 {
		t.Fatalf("the table has %d cases of a text and %d of none", taken, none)
	}
}

func TestADescriptionThatStatesNoRepresentationsHasNoAnchoredTextToChoose(t *testing.T) {
	var refused *xynolog.TransportError
	if checksum, absent, err := xynolog.AnchoredTextChecksum(api.ResourceDescriptor{}); !errors.As(err, &refused) || absent != nil || checksum != "" {
		t.Errorf("%q, %v and %v, want it refused as PrimaryRepresentation refuses it", checksum, absent, err)
	}
}

// The file may be written over between the description and the read. What is
// there now is what a new description names, so it is asked for once more.
func TestAnAnchoredTextGoneOrAnotherIsReadAsANewDescriptionNamesIt(t *testing.T) {
	for name, first := range map[string]scriptedRead{"gone": {fails: api.TransportErrorCodeNotFound}, "another": {bytes: encrypted}} {
		read := readingText(t, []string{aPaper(noTextLayer), aPaper(encrypted)}, first, scriptedRead{bytes: encrypted})
		if read.err != nil || !reflect.DeepEqual(normal(t, read.answer), map[string]any{"kind": "declined", "declined": "encrypted"}) ||
			read.described != 2 || !slices.Equal(read.files, []string{sumOf(noTextLayer), sumOf(encrypted)}) {
			t.Errorf("%s: the read was %+v", name, read)
		}
	}

	// The new description may name no text, and that is the answer.
	read := readingText(t, []string{aPaper(noTextLayer), aPaper("")}, scriptedRead{fails: api.TransportErrorCodeNotFound})
	if read.err != nil || !reflect.DeepEqual(normal(t, read.answer), map[string]any{"kind": "not-yet"}) || len(read.files) != 1 {
		t.Errorf("the read was %+v", read)
	}
}

func TestAnAnchoredTextGoneOrAnotherTwiceIsAFailureAndIsNotAskedForAgain(t *testing.T) {
	gone, another := scriptedRead{fails: api.TransportErrorCodeNotFound}, scriptedRead{bytes: encrypted}
	for _, c := range []struct {
		name          string
		first, second scriptedRead
		failure       api.TransportErrorCode
	}{
		{"gone twice", gone, gone, api.TransportErrorCodeNotFound},
		{"another twice", another, another, api.TransportErrorCodeError},
		{"gone, then another", gone, another, api.TransportErrorCodeError},
		{"another, then gone", another, gone, api.TransportErrorCodeNotFound},
	} {
		read := readingText(t, []string{aPaper(noTextLayer), aPaper(noTextLayer)}, c.first, c.second)
		if read.code(t) != c.failure || read.described != 2 || len(read.files) != 2 {
			t.Errorf("%s: the read was %+v", c.name, read)
		}
		if want := "The file read as res-1's anchored text is not the one of checksum " + sumOf(noTextLayer); c.second == another && read.err.Error() != want {
			t.Errorf("%s: it says %q, want %q", c.name, read.err, want)
		}
	}
}

// A file with the checksum its description says is the file. That it is no
// anchored text is not put right by reading it again, and nor is a refusal.
func TestAFileThatIsNoAnchoredTextAndAReadThatIsRefusedFailAtOnce(t *testing.T) {
	read := readingText(t, []string{aPaper("no text at all")}, scriptedRead{bytes: "no text at all"})
	if read.code(t) != api.TransportErrorCodeError || read.err.Error() != "The file is not an anchored text: it is no JSON" || read.described != 1 || len(read.files) != 1 {
		t.Errorf("the read was %+v", read)
	}
	read = readingText(t, []string{aPaper(noTextLayer)}, scriptedRead{fails: api.TransportErrorCodeUnauthorized})
	if read.code(t) != api.TransportErrorCodeUnauthorized || read.described != 1 || len(read.files) != 1 {
		t.Errorf("the read was %+v", read)
	}
}
