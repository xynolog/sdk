package xynolog_test

// A resource's further files, beside its display: sent with it, added to it
// later, and read by checksum.

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"io"
	"mime"
	"mime/multipart"
	"net/http"
	"net/http/httptest"
	"net/textproto"
	"net/url"
	"os"
	"reflect"
	"slices"
	"strings"
	"sync"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/xynologtest"
)

// The picture, the strokes it was drawn as, and the words written on it.
var (
	picture = []byte("the picture")
	strokes = []byte{0x00, 0x01, 0x02, 0x03, 0xfe, 0xfd, 0xfc, 0xff}
	words   = []byte("Las palabras")
)

// aSketch is an upload of a resource whose display is picture's source, with
// further beside it, each a file of a sketch at a place of its own.
func aSketch(display api.ByteSource, further ...api.ByteSource) api.PutBinaryRequest {
	request := api.PutBinaryRequest{Name: "A sketch", File: display, Format: "image/png", StorageUri: "file://uploads/sketch.png"}
	if len(further) > 0 {
		request.Representations = &[]api.PutRepresentationRequest{}
	}
	for i, file := range further {
		*request.Representations = append(*request.Representations, []api.PutRepresentationRequest{
			{File: file, Format: "application/vnd.apple.drawing", Rel: api.AddedRepresentationRoleSource, StorageUri: "file://uploads/sketch.drawing"},
			{File: file, Format: "text/plain", Rel: api.AddedRepresentationRoleOther, StorageUri: "file://sketch.txt", Language: new("es")},
		}[i])
	}
	return request
}

// sentPart is one part of an upload's form, and its bytes.
type sentPart struct {
	*multipart.Part
	content string
}

// sentParts is the parts of the at-th upload that arrived, in the order they
// were sent.
func (g *uploadGateway) sentParts(t *testing.T, at int) []sentPart {
	t.Helper()
	mediaType, stated, err := mime.ParseMediaType(g.stating("Content-Type")[at])
	if err != nil || mediaType != "multipart/form-data" {
		t.Fatalf("the upload is a %q (%v)", mediaType, err)
	}
	var parts []sentPart
	reader := multipart.NewReader(bytes.NewReader(g.whole()[at]), stated["boundary"])
	for {
		part, err := reader.NextRawPart()
		if err == io.EOF {
			return parts
		}
		if err != nil {
			t.Fatal(err)
		}
		content, err := io.ReadAll(part)
		if err != nil {
			t.Fatal(err)
		}
		parts = append(parts, sentPart{part, string(content)})
	}
}

// formPart is one part of an upload's form, as its gateway reads it.
type formPart struct{ name, filename, mediaType, content string }

// parts is what the gateway reads of each of sentParts.
func (g *uploadGateway) parts(t *testing.T, at int) []formPart {
	t.Helper()
	var parts []formPart
	for _, part := range g.sentParts(t, at) {
		parts = append(parts, formPart{part.FormName(), part.FileName(), part.Header.Get("Content-Type"), part.content})
	}
	return parts
}

// An upload carries a resource's further files with it: a part each, in the
// order given, its bytes unchanged, under the last segment of where it goes
// and its own media type; and what they are, in the same order, as JSON. What
// the resource's content was made with is JSON text in a field of its own, and
// what a further file was, JSON text among what is said of that file.
func TestAnUploadCarriesAResourcesFurtherFiles(t *testing.T) {
	gateway := newUploadGateway(t, create)
	request := aSketch(api.ByteSourceOf(picture), api.ByteSourceOf(strokes), api.ByteSourceOf(words))
	request.Instrument = &[]api.Instrument{{Name: "gemma3:27b", Provider: new("ollama")}, {Name: "notes-app", Version: new("3.1")}}
	(*request.Representations)[0].Instrument = &[]api.Instrument{{Name: "Apple Pencil"}}
	if _, err := waitFor(t, uploader(t, gateway).PutBinary(context.Background(), request)); err != nil {
		t.Fatal(err)
	}
	want := []formPart{
		{name: "name", content: "A sketch"},
		{name: "representationFields", content: `[{"format":"application/vnd.apple.drawing","rel":"source","storageUri":"file://uploads/sketch.drawing","instrument":"[{\"name\":\"Apple Pencil\"}]"},{"format":"text/plain","rel":"other","storageUri":"file://sketch.txt","language":"es"}]`},
		{name: "format", content: "image/png"},
		{name: "storageUri", content: "file://uploads/sketch.png"},
		{name: "instrument", content: `[{"name":"gemma3:27b","provider":"ollama"},{"name":"notes-app","version":"3.1"}]`},
		{"file", "A sketch", "image/png", string(picture)},
		{"representation", "sketch.drawing", "application/vnd.apple.drawing", string(strokes)},
		{"representation", "sketch.txt", "text/plain", string(words)},
	}
	if got := gateway.parts(t, 0); !reflect.DeepEqual(got, want) {
		t.Errorf("the upload's parts are\n%+v, want\n%+v", got, want)
	}
	if stated, sent := gateway.stated()[0], int64(len(gateway.whole()[0])); stated != sent {
		t.Errorf("the upload stated a length of %d, and is %d bytes", stated, sent)
	}
}

// A file's part is headed by its name and its media type and nothing else,
// whatever the name holds, a resource's name or the last segment of where a
// further file goes: a character that would end the name, or the line, is
// escaped, and a file with no name states an empty one. The file's bytes are
// sent as they are.
func TestAFilesPartIsHeadedByItsNameAndItsMediaTypeAlone(t *testing.T) {
	for _, c := range []struct{ name, holding, stated string }{
		{"no name", "", ""},
		{"blanks", "  ", "  "},
		{"quotes", `a "best" one`, `a \"best\" one`},
		{"backslashes", `a\b\`, `a\\b\\`},
		{"a line break", "a\r\nX-Own: 1", "a%0D%0AX-Own: 1"},
		{"text beyond ASCII", "un dibujo de ñandú 絵.png", "un dibujo de ñandú 絵.png"},
	} {
		t.Run(c.name, func(t *testing.T) {
			gateway := newUploadGateway(t, create, create)
			content := uploader(t, gateway)
			further := api.PutRepresentationRequest{File: api.ByteSourceOf(strokes), Format: "text/plain; charset=utf-8", Rel: api.AddedRepresentationRoleOther, StorageUri: "file://uploads/" + c.holding}
			request := aSketch(api.ByteSourceOf(picture))
			request.Name, request.Representations = c.holding, &[]api.PutRepresentationRequest{further}
			if _, err := waitFor(t, content.PutBinary(context.Background(), request)); err != nil {
				t.Fatal(err)
			}
			if _, err := waitFor(t, content.PutRepresentation(context.Background(), resourceOf(t, "res-1"), further)); err != nil {
				t.Fatal(err)
			}
			headed := func(field, mediaType string) textproto.MIMEHeader {
				return textproto.MIMEHeader{
					"Content-Disposition": {`form-data; name="` + field + `"; filename="` + c.stated + `"`},
					"Content-Type":        {mediaType},
				}
			}
			var headers []textproto.MIMEHeader
			var contents []string
			for at := range 2 {
				for _, part := range gateway.sentParts(t, at) {
					if part.Header.Get("Content-Type") != "" {
						headers, contents = append(headers, part.Header), append(contents, part.content)
					}
				}
			}
			if want := []textproto.MIMEHeader{headed("file", "image/png"), headed("representation", further.Format), headed("file", further.Format)}; !reflect.DeepEqual(headers, want) {
				t.Errorf("the files' parts are headed\n%q, want\n%q", headers, want)
			}
			if want := []string{string(picture), string(strokes), string(strokes)}; !slices.Equal(contents, want) {
				t.Errorf("the files' bytes are %q, want %q", contents, want)
			}
		})
	}
}

// A form that cannot be written ends its upload under the code error, reported
// once, before the upload begins: none of its sources is opened, and nothing
// is sent. A format that holds a line break would head its file's part with a
// line of its own; an instrument set to a number no double holds is no JSON.
func TestAFormThatCannotBeWrittenEndsTheUploadBeforeItBegins(t *testing.T) {
	var unwritable []api.Instrument
	if err := json.Unmarshal([]byte(`[{"name":"gemma3:27b","settings":{"temperature":1e400}}]`), &unwritable); err != nil {
		t.Fatal(err)
	}
	for _, fault := range []struct {
		name, said string
		in         func(format *string, instrument **[]api.Instrument)
	}{
		{"a format that holds a line break", "line break", func(format *string, _ **[]api.Instrument) { *format = "text/plain\r\nX-Own: 1" }},
		{"an instrument set to a number no double holds", "1e400", func(_ *string, instrument **[]api.Instrument) { *instrument = &unwritable }},
	} {
		for _, of := range []struct {
			name string
			send func(t *testing.T, content *xynolog.HTTPContentTransport, file api.ByteSource) ([]any, error)
		}{
			{"a display's", func(t *testing.T, content *xynolog.HTTPContentTransport, file api.ByteSource) ([]any, error) {
				request := aSketch(file)
				fault.in(&request.Format, &request.Instrument)
				return settled(t, content.PutBinary(context.Background(), request))
			}},
			{"a further file's", func(t *testing.T, content *xynolog.HTTPContentTransport, file api.ByteSource) ([]any, error) {
				request := aSketch(file, file)
				further := &(*request.Representations)[0]
				fault.in(&further.Format, &further.Instrument)
				return settled(t, content.PutBinary(context.Background(), request))
			}},
			{"an added file's", func(t *testing.T, content *xynolog.HTTPContentTransport, file api.ByteSource) ([]any, error) {
				request := api.PutRepresentationRequest{File: file, Format: "text/plain", Rel: api.AddedRepresentationRoleOther, StorageUri: "file://sketch.txt"}
				fault.in(&request.Format, &request.Instrument)
				return settled(t, content.PutRepresentation(context.Background(), resourceOf(t, "res-1"), request))
			}},
			{"a message's", func(t *testing.T, content *xynolog.HTTPContentTransport, file api.ByteSource) ([]any, error) {
				request := aMessage(t, file)
				fault.in(&request.Format, &request.Instrument)
				return settled(t, content.PutMessage(context.Background(), conversationIdOf(t, "c-1"), turnIdOf(t, "t-1"), request))
			}},
		} {
			t.Run(fault.name+", "+of.name, func(t *testing.T) {
				gateway := newUploadGateway(t, create)
				content, failures := listening(t, gateway.URL, nil)
				var counted countedSource
				reports, err := of.send(t, content, counted.source(strokes, true))
				var failed *xynolog.TransportError
				if !errors.As(err, &failed) || failed.Code != api.TransportErrorCodeError || !strings.Contains(failed.Message, fault.said) {
					t.Errorf("the upload ended with %v, want the code %q, for %q", err, api.TransportErrorCodeError, fault.said)
				}
				if said := failures(); len(said) != 1 || said[0] != failed {
					t.Errorf("the failure stream said %v, want the upload's own failure, once", said)
				}
				if len(reports) != 0 || gateway.begun() != 0 {
					t.Errorf("the upload reported %v and was sent %d times, want neither", reports, gateway.begun())
				}
				counted.releasedAll(t, 0)
			})
		}
	}
}

// An upload of a resource with no further files says nothing of any, whether
// it states no list of them or an empty one.
func TestAnUploadWithNoFurtherFilesSaysNothingOfAny(t *testing.T) {
	for name, further := range map[string]*[]api.PutRepresentationRequest{"none stated": nil, "an empty list": {}} {
		t.Run(name, func(t *testing.T) {
			gateway := newUploadGateway(t, create)
			request := aSketch(api.ByteSourceOf(picture))
			request.Representations = further
			if _, err := waitFor(t, uploader(t, gateway).PutBinary(context.Background(), request)); err != nil {
				t.Fatal(err)
			}
			var names []string
			for _, part := range gateway.parts(t, 0) {
				names = append(names, part.name)
			}
			if want := []string{"name", "format", "storageUri", "file"}; !slices.Equal(names, want) {
				t.Errorf("the upload's parts are %q, want %q", names, want)
			}
		})
	}
}

// An upload of several files counts their bytes as one, sent once or twice:
// of a size that is all of theirs, never less than it last said, and all of
// them at the end. One of them stating no length, it states none and is sent
// with none. Each source is opened afresh for each sending, and closed.
func TestAnUploadOfSeveralFilesReportsThemAsOne(t *testing.T) {
	for _, c := range []struct {
		name  string
		sizes [3]int
		sized [3]bool
	}{
		{"each states its length", [3]int{100000, 70000, 90000}, [3]bool{true, true, true}},
		{"the first and the last are empty", [3]int{0, 70000, 0}, [3]bool{true, true, true}},
		{"all are empty", [3]int{}, [3]bool{true, true, true}},
		{"the display states no length", [3]int{100000, 70000, 90000}, [3]bool{false, true, true}},
		{"a further one states no length", [3]int{100000, 70000, 90000}, [3]bool{true, true, false}},
	} {
		for sendings, answers := range [][]func(http.ResponseWriter, *http.Request){{create}, {hangUp(t), create}} {
			t.Run(c.name+map[int]string{0: "", 1: ", sent twice"}[sendings], func(t *testing.T) {
				gateway := newUploadGateway(t, answers...)
				var counted [3]countedSource
				var files [3]api.ByteSource
				total, size := 0, new(int)
				for i := range files {
					files[i] = counted[i].source(bytes.Repeat([]byte{byte('a' + i)}, c.sizes[i]), c.sized[i])
					total += c.sizes[i]
					if !c.sized[i] {
						size = nil
					}
				}
				if size != nil {
					*size = total
				}
				reports, err := settled(t, uploader(t, gateway).PutBinary(context.Background(), aSketch(files[0], files[1:]...)))
				if err != nil {
					t.Fatal(err)
				}
				countsForward(t, reports, total, size)
				bodies := gateway.whole()
				for i, stated := range gateway.stated() {
					if want := int64(len(bodies[i])); (size != nil && stated != want) || (size == nil && stated != -1) {
						t.Errorf("sending %d stated a length of %d, and is %d bytes", i+1, stated, want)
					}
				}
				for i := range counted {
					counted[i].releasedAll(t, len(answers))
				}
				if len(answers) == 2 {
					sentTwice(t, gateway, true)
				}
			})
		}
	}
}

// A further file's source that fails ends the upload under the code error,
// its own error the cause, not retried and reported once; and what was opened
// of every source is closed. One that cannot be opened, or a held one that
// cannot be sized, ends it before any of it is sent.
func TestAFurtherFileWhoseSourceFailsEndsTheUpload(t *testing.T) {
	gone := errors.New("the disk is gone")
	for _, c := range []struct {
		name string
		// failing is the failing source, whose openings counted counts.
		failing func(t *testing.T, counted *countedSource) api.ByteSource
		cause   error
		// opened is how many times the display is opened, and the failing
		// source.
		opened, failingOpened int
		unsent                bool
	}{
		{"cannot be opened", func(*testing.T, *countedSource) api.ByteSource {
			return api.ProducedBytes{Open: func() (io.ReadCloser, error) { return nil, gone }}
		}, gone, 1, 0, true},
		{"cannot be sized", func(t *testing.T, _ *countedSource) api.ByteSource {
			file, _ := heldFile(t, strokes, 0)
			if err := file.Close(); err != nil {
				t.Fatal(err)
			}
			return api.HeldBytes{File: file}
		}, os.ErrClosed, 0, 0, true},
		{"fails to read", func(_ *testing.T, counted *countedSource) api.ByteSource {
			source := counted.source(nil, false)
			open := source.Open
			source.Open = func() (io.ReadCloser, error) {
				opened, err := open()
				return struct {
					io.Reader
					io.Closer
				}{failingSource{given: bytes.NewReader(strokes), failure: gone}, opened}, err
			}
			return source
		}, gone, 1, 1, false},
		{"gives less than it states", func(_ *testing.T, counted *countedSource) api.ByteSource {
			source := counted.source(strokes, true)
			source.Length = new(int64(len(strokes) + 1))
			return source
		}, nil, 1, 1, false},
		{"gives more than it states", func(_ *testing.T, counted *countedSource) api.ByteSource {
			source := counted.source(strokes, true)
			source.Length = new(int64(len(strokes) - 1))
			return source
		}, nil, 1, 1, false},
	} {
		t.Run(c.name, func(t *testing.T) {
			gateway := newUploadGateway(t)
			content, failures := listening(t, gateway.URL, nil)
			var display, failing, after countedSource
			_, err := waitFor(t, content.PutBinary(context.Background(), aSketch(display.source(picture, true), c.failing(t, &failing), after.source(words, true))))
			failed := failedOnce(t, gateway, nil, err)
			if c.cause != nil && !errors.Is(failed, c.cause) || c.cause == nil && errors.Unwrap(failed) != nil {
				t.Errorf("the failure %v has the cause %v, want %v", failed, errors.Unwrap(failed), c.cause)
			}
			if c.unsent && gateway.begun() != 0 {
				t.Errorf("the upload was begun %d times, want never", gateway.begun())
			}
			display.releasedAll(t, c.opened)
			failing.releasedAll(t, c.failingOpened)
			// Every source is opened before any is sent, so one after the
			// failing one is opened unless that one could not be.
			after.releasedAll(t, c.failingOpened)
			if said := failures(); len(said) != 1 || said[0] != failed {
				t.Errorf("the failure stream said %v, want the upload's own failure, once", said)
			}
		})
	}
}

// A file added to a resource goes to the resource's representations, as the
// form a RepresentationUpload is, and the upload resolves with the whole of
// what the gateway answers.
func TestAnAddedFileIsSentToItsResourcesRepresentations(t *testing.T) {
	for _, c := range []struct {
		name       string
		language   *string
		instrument *[]api.Instrument
		stated     []formPart
	}{
		{"with a language and an instrument", new("es"), &[]api.Instrument{{Name: "Apple Pencil"}}, []formPart{{name: "language", content: "es"}, {name: "instrument", content: `[{"name":"Apple Pencil"}]`}}},
		{"with an instrument that is an empty list", nil, &[]api.Instrument{}, []formPart{{name: "instrument", content: "[]"}}},
		{"with neither", nil, nil, nil},
	} {
		t.Run(c.name, func(t *testing.T) {
			gateway := newUploadGateway(t, create)
			added, err := waitFor(t, uploader(t, gateway).PutRepresentation(context.Background(), resourceOf(t, "res-1"), api.PutRepresentationRequest{
				File: api.ByteSourceOf(strokes), Format: "application/vnd.apple.drawing", Rel: api.AddedRepresentationRoleSource, StorageUri: "file://uploads/sketch.drawing", Language: c.language, Instrument: c.instrument,
			}))
			if err != nil {
				t.Fatal(err)
			}
			if written, err := xynolog.WireJSON(added); err != nil || !sameJSON(t, written, []byte(`{"representation":`+anAddedRepresentation+`}`)) {
				t.Errorf("the upload resolved with %s (%v), want the gateway's answer", written, err)
			}
			if !slices.Equal(gateway.asked, []string{addsARepresentation}) {
				t.Errorf("the file was sent as %q", gateway.asked)
			}
			want := slices.Concat([]formPart{
				{name: "format", content: "application/vnd.apple.drawing"},
				{name: "rel", content: "source"},
				{name: "storageUri", content: "file://uploads/sketch.drawing"},
			}, c.stated, []formPart{{"file", "sketch.drawing", "application/vnd.apple.drawing", string(strokes)}})
			if got := gateway.parts(t, 0); !reflect.DeepEqual(got, want) {
				t.Errorf("the upload's parts are\n%+v, want\n%+v", got, want)
			}
		})
	}
}

// An anchored text goes where any file added to a resource does, as the form an
// AnchoredTextUpload is. Its caller names no place and no type for it: its file
// is named by what it is of its resource.
func TestAnAnchoredTextIsSentToItsResourcesRepresentations(t *testing.T) {
	const packed = `{"declined":"encrypted"}`
	job, err := api.ParseJobId("job-1")
	if err != nil {
		t.Fatal(err)
	}
	for _, c := range []struct {
		name    string
		putting api.PutAnchoredTextRequest
		stated  []formPart
	}{
		{"with all it can say", api.PutAnchoredTextRequest{Replaces: new("aaaa"), JobId: &job, Attempt: new(api.JobAttempt(2)), Language: new("es"), Instrument: &[]api.Instrument{{Name: "gemma3:27b"}}}, []formPart{
			{name: "replaces", content: "aaaa"}, {name: "jobId", content: "job-1"}, {name: "attempt", content: "2"}, {name: "language", content: "es"}, {name: "instrument", content: `[{"name":"gemma3:27b"}]`},
		}},
		{"with what it must", api.PutAnchoredTextRequest{}, nil},
		{"with a language that is empty", api.PutAnchoredTextRequest{Language: new("")}, nil},
	} {
		t.Run(c.name, func(t *testing.T) {
			c.putting.File, c.putting.ContentChecksum = api.ByteSourceOf([]byte(packed)), "cccc"
			gateway := newUploadGateway(t, create)
			added, err := waitFor(t, uploader(t, gateway).PutAnchoredText(context.Background(), resourceOf(t, "res-1"), c.putting))
			if err != nil {
				t.Fatal(err)
			}
			if written, err := xynolog.WireJSON(added); err != nil || !sameJSON(t, written, []byte(`{"representation":`+anAddedRepresentation+`}`)) {
				t.Errorf("the upload resolved with %s (%v), want the gateway's answer", written, err)
			}
			if !slices.Equal(gateway.asked, []string{addsARepresentation}) {
				t.Errorf("the text was sent as %q", gateway.asked)
			}
			want := slices.Concat([]formPart{
				{name: "format", content: "application/vnd.xynolog.anchored-text+json"},
				{name: "rel", content: "anchored-text"},
				{name: "contentChecksum", content: "cccc"},
			}, c.stated, []formPart{{"file", "anchored-text", "application/vnd.xynolog.anchored-text+json", packed}})
			if got := gateway.parts(t, 0); !reflect.DeepEqual(got, want) {
				t.Errorf("the upload's parts are\n%+v, want\n%+v", got, want)
			}
		})
	}
}

// An added file's source that fails ends its upload as a resource's does, and
// the failure names where it was going.
func TestAnAddedFileWhoseSourceFailsEndsItsUpload(t *testing.T) {
	gateway := newUploadGateway(t)
	gone := errors.New("the file is gone")
	_, err := waitFor(t, uploader(t, gateway).PutRepresentation(context.Background(), resourceOf(t, "res-1"), api.PutRepresentationRequest{
		File: api.ProducedBytes{Open: func() (io.ReadCloser, error) { return nil, gone }}, Format: "text/plain", Rel: api.AddedRepresentationRoleOther, StorageUri: "file://sketch.txt",
	}))
	if failed := failedOnce(t, gateway, nil, err); !errors.Is(failed, gone) || !strings.HasPrefix(failed.Message, "POST /resources/res-1/representations: ") {
		t.Errorf("the failure is %v, want one of the representation's upload, with its source's own error", failed)
	}
}

// A read given a checksum asks for the representation that has it, whole or
// as a stream, and one given none asks as it always has.
func TestAReadByChecksumAsksForTheRepresentationThatHasIt(t *testing.T) {
	var mu sync.Mutex
	var asked []string
	gateway := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		mu.Lock()
		asked = append(asked, r.Method+" "+r.RequestURI)
		mu.Unlock()
		w.Header().Set("Content-Type", "application/vnd.apple.drawing")
		_, _ = w.Write(strokes)
	}))
	t.Cleanup(gateway.Close)
	transport := xynolog.NewHTTPTransport(xynolog.HTTPTransportConfig{BaseURL: gateway.URL, Token: xynolog.NewVariable("a-token"), HTTP: &http.Client{Transport: &http.Transport{}}, Timing: xynolog.DefaultTransportTiming()})
	t.Cleanup(transport.Close)
	content := xynolog.NewHTTPContentTransport(transport)
	resource := resourceOf(t, "res-1")

	for _, c := range []struct {
		checksum *string
		asks     string
	}{
		{nil, "GET /resources/res-1"},
		{new("19e95faba16b7003"), "GET /resources/res-1?checksum=19e95faba16b7003"},
		{new("no/checksum&all"), "GET /resources/res-1?checksum=" + url.QueryEscape("no/checksum&all")},
	} {
		asked = nil
		whole, err := content.GetBinary(context.Background(), resource, c.checksum)
		if err != nil {
			t.Fatal(err)
		}
		stream, err := content.GetBinaryStream(context.Background(), resource, c.checksum)
		if err != nil {
			t.Fatal(err)
		}
		streamed, err := io.ReadAll(stream.Stream)
		if err != nil {
			t.Fatal(err)
		}
		_ = stream.Stream.Close()
		if !bytes.Equal(whole.Data, strokes) || !bytes.Equal(streamed, strokes) || whole.ContentType != "application/vnd.apple.drawing" || stream.ContentType != whole.ContentType {
			t.Errorf("read %q of %s, and streamed %q of %s", whole.Data, whole.ContentType, streamed, stream.ContentType)
		}
		if !slices.Equal(asked, []string{c.asks, c.asks}) {
			t.Errorf("the gateway was asked %q, want %q of each read", asked, c.asks)
		}
	}
}

// Yield.Representation is an upload in flight, as Yield.Resource is: its
// progress ends with the resource it adds to, and waited for it gives the
// representation as the resource holds it, which Browse then reads by its
// checksum, while its content is still its display.
func TestAClientAddsAFileToAResourceAndReadsItByItsChecksum(t *testing.T) {
	made := xynologtest.NewTestClient(xynologtest.TestClientConfig{Timing: xynolog.DefaultClientTiming()})
	t.Cleanup(func() { made.Client.Close(); made.Transport.Close() })
	ctx := context.Background()
	created, err := waitFor(t, made.Client.Yield.Resource(ctx, api.PutBinaryRequest{Name: "Notes", File: api.ByteSourceOf(words), Format: "text/plain", StorageUri: "file://notes.txt"}))
	if err != nil {
		t.Fatal(err)
	}
	upload := made.Client.Yield.Representation(ctx, created.ResourceId, api.PutRepresentationRequest{
		File: api.ByteSourceOf(strokes), Format: "application/vnd.apple.drawing", Rel: api.AddedRepresentationRoleSource, StorageUri: "file://notes.drawing",
	})
	reports := reported(t, upload)
	want := []any{
		api.UploadProgressStarted{Phase: api.UploadProgressStartedPhaseStarted, TotalBytes: new(len(strokes))},
		api.UploadProgressProgress{Phase: api.UploadProgressProgressPhaseProgress, BytesUploaded: len(strokes), TotalBytes: new(len(strokes))},
		api.UploadProgressFinished{Phase: api.UploadProgressFinishedPhaseFinished, ResourceId: created.ResourceId},
	}
	if !reflect.DeepEqual(reports, want) {
		t.Errorf("the upload reported %+v, want %+v", reports, want)
	}
	added, err := waitFor(t, upload)
	if err != nil {
		t.Fatal(err)
	}
	if rel := added.Representation.Rel; rel == nil || *rel != api.RepresentationRelSource {
		t.Errorf("the upload added %+v, want a source", added.Representation)
	}

	read, err := made.Client.Browse.ResourceRepresentation(ctx, created.ResourceId, &added.Representation.Checksum)
	if err != nil || !bytes.Equal(read.Data, strokes) || read.ContentType != "application/vnd.apple.drawing" {
		t.Errorf("read by its checksum, the file is %q of %q (%v)", read.Data, read.ContentType, err)
	}
	stream, err := made.Client.Browse.ResourceRepresentationStream(ctx, created.ResourceId, &added.Representation.Checksum)
	if err != nil {
		t.Fatal(err)
	}
	if streamed, err := io.ReadAll(stream.Stream); err != nil || !bytes.Equal(streamed, strokes) {
		t.Errorf("streamed by its checksum, the file is %q (%v)", streamed, err)
	}
	if text, err := made.Client.Browse.ResourceContent(ctx, created.ResourceId); err != nil || text != string(words) {
		t.Errorf("the resource's text is %q (%v), want its display's, %q", text, err, words)
	}
}
