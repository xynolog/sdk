package xynologtest_test

import (
	"bytes"
	"context"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"reflect"
	"slices"
	"strings"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/servicetexts"
	"github.com/xynolog/sdk/go/xynologtest"
)

// An upload is kept under an id of the double's making, and reports its
// size, that all of it was sent, and the resource made.
func TestAnUploadInMemoryReportsItsSizeThatAllOfItWasSentAndTheResourceMade(t *testing.T) {
	content := xynologtest.NewInMemoryContent()
	upload := content.PutBinary(context.Background(), api.PutBinaryRequest{
		Name: "Notes", File: api.ByteSourceOf([]byte("some notes")), Format: "text/plain", StorageUri: "file://notes.txt",
	})
	var reports []any
	for progress := range upload.Progress() {
		member, err := progress.Member()
		if err != nil {
			t.Fatal(err)
		}
		reports = append(reports, member)
	}
	created, err := upload.Wait(context.Background())
	if err != nil {
		t.Fatal(err)
	}
	if created.ResourceId.String() != "test-content-1" {
		t.Errorf("the upload is kept as %s", created.ResourceId)
	}
	want := []any{
		api.UploadProgressStarted{Phase: api.UploadProgressStartedPhaseStarted, TotalBytes: new(10)},
		api.UploadProgressProgress{Phase: api.UploadProgressProgressPhaseProgress, BytesUploaded: 10, TotalBytes: new(10)},
		api.UploadProgressFinished{Phase: api.UploadProgressFinishedPhaseFinished, ResourceId: created.ResourceId},
	}
	if !reflect.DeepEqual(reports, want) {
		t.Errorf("the upload reported %+v, want %+v", reports, want)
	}
}

// A held file is stored from its first byte, wherever its caller left its
// offset, and is left open there.
func TestAHeldFileInMemoryIsStoredWholeAndLeftWhereItWas(t *testing.T) {
	path := filepath.Join(t.TempDir(), "held")
	if err := os.WriteFile(path, []byte("held notes"), 0o600); err != nil {
		t.Fatal(err)
	}
	file, err := os.Open(path)
	if err != nil {
		t.Fatal(err)
	}
	defer file.Close()
	if _, err := file.Seek(4, io.SeekStart); err != nil {
		t.Fatal(err)
	}
	content := xynologtest.NewInMemoryContent()
	created, err := content.PutBinary(context.Background(), api.PutBinaryRequest{
		Name: "Notes", File: api.HeldBytes{File: file}, Format: "text/plain", StorageUri: "file://held.txt",
	}).Wait(context.Background())
	if err != nil {
		t.Fatal(err)
	}
	stored, err := content.GetBinary(context.Background(), created.ResourceId, nil)
	if err != nil {
		t.Fatal(err)
	}
	if !bytes.Equal(stored.Data, []byte("held notes")) {
		t.Errorf("the double stored %q, want the whole file", stored.Data)
	}
	if at, err := file.Seek(0, io.SeekCurrent); err != nil || at != 4 {
		t.Errorf("the caller's file is at offset %d (%v), want 4, where its caller left it", at, err)
	}
}

// A held file that cannot be sized, one already closed or a directory, which
// is no regular file, begins stating no size and fails as the transport fails
// it, with nothing stored.
func TestAHeldFileInMemoryThatCannotBeSizedBeginsStatingNoneAndFails(t *testing.T) {
	for _, c := range []struct {
		name   string
		held   func(t *testing.T) *os.File
		caused func(failed *xynolog.TransportError) bool
	}{
		{"closed", func(t *testing.T) *os.File {
			file, err := os.Create(filepath.Join(t.TempDir(), "held"))
			if err != nil {
				t.Fatal(err)
			}
			if err := file.Close(); err != nil {
				t.Fatal(err)
			}
			return file
		}, func(failed *xynolog.TransportError) bool { return errors.Is(failed, os.ErrClosed) }},
		{"a directory", func(t *testing.T) *os.File {
			directory, err := os.Open(t.TempDir())
			if err != nil {
				t.Fatal(err)
			}
			t.Cleanup(func() { _ = directory.Close() })
			return directory
		}, func(failed *xynolog.TransportError) bool {
			return strings.HasSuffix(failed.Message, "its source failed: it is not a regular file") && errors.Unwrap(failed) == nil
		}},
	} {
		t.Run(c.name, func(t *testing.T) {
			content := xynologtest.NewInMemoryContent()
			upload := content.PutBinary(context.Background(), api.PutBinaryRequest{
				Name: "Notes", File: api.HeldBytes{File: c.held(t)}, Format: "text/plain", StorageUri: "file://held.txt",
			})
			var reports []any
			for progress := range upload.Progress() {
				member, err := progress.Member()
				if err != nil {
					t.Fatal(err)
				}
				reports = append(reports, member)
			}
			_, err := upload.Wait(context.Background())
			var failed *xynolog.TransportError
			if !errors.As(err, &failed) || failed.Code != api.TransportErrorCodeError || !c.caused(failed) {
				t.Fatalf("the upload failed with %v, want the code %q, the file's own failure", err, api.TransportErrorCodeError)
			}
			want := []any{api.UploadProgressStarted{Phase: api.UploadProgressStartedPhaseStarted}}
			if !reflect.DeepEqual(reports, want) {
				t.Errorf("the upload reported %+v, want %+v", reports, want)
			}
			if calls := content.Calls(); len(calls) != 0 {
				t.Errorf("the double recorded %+v of an upload that failed", calls)
			}
		})
	}
}

// releasing is an opening of a source that says on released that it was
// closed.
type releasing struct {
	io.Reader
	released *int
}

func (r releasing) Close() error {
	*r.released++
	return nil
}

// brokenRead gives nothing, failing with failure.
type brokenRead struct{ failure error }

func (b brokenRead) Read([]byte) (int, error) { return 0, b.failure }

// A source that cannot be opened, whose read fails, or that gives fewer or
// more bytes than the length it states fails the upload as the SDK's
// transport fails it: a *TransportError coded error, the source's own error
// its cause, what it opened closed, and nothing stored.
func TestAnUploadInMemoryWhoseSourceFailsFailsAsTheTransportFailsIt(t *testing.T) {
	unopened := errors.New("the file is gone")
	unread := errors.New("the disk is gone")
	for _, c := range []struct {
		name   string
		opens  func() (io.Reader, error)
		states int64
		// cause is the failure's cause: nil for a length the source did not
		// keep to.
		cause  error
		opened int
	}{
		{"cannot be opened", func() (io.Reader, error) { return nil, unopened }, 5, unopened, 0},
		{"read fails", func() (io.Reader, error) { return brokenRead{unread}, nil }, 5, unread, 1},
		{"fewer", func() (io.Reader, error) { return bytes.NewReader([]byte("few")), nil }, 5, nil, 1},
		{"more", func() (io.Reader, error) { return bytes.NewReader([]byte("too many")), nil }, 5, nil, 1},
	} {
		t.Run(c.name, func(t *testing.T) {
			opened, released := 0, 0
			source := api.ProducedBytes{Open: func() (io.ReadCloser, error) {
				read, err := c.opens()
				if err != nil {
					return nil, err
				}
				opened++
				return releasing{Reader: read, released: &released}, nil
			}, Length: new(c.states)}
			content := xynologtest.NewInMemoryContent()
			_, err := content.PutBinary(context.Background(), api.PutBinaryRequest{
				Name: "Notes", File: source, Format: "text/plain", StorageUri: "file://notes.txt",
			}).Wait(context.Background())
			var failed *xynolog.TransportError
			if !errors.As(err, &failed) || failed.Code != api.TransportErrorCodeError || !strings.Contains(failed.Message, "its source failed") {
				t.Fatalf("the upload failed with %v, want the code %q, its source failed", err, api.TransportErrorCodeError)
			}
			if cause := errors.Unwrap(failed); cause != c.cause {
				t.Errorf("the failure's cause is %v, want %v", cause, c.cause)
			}
			if opened != c.opened || released != c.opened {
				t.Errorf("the source was opened %d times and closed %d times, want %d of each", opened, released, c.opened)
			}
			if calls := content.Calls(); len(calls) != 0 {
				t.Errorf("the double recorded %+v of an upload that failed", calls)
			}
		})
	}
}

// A resource in memory holds its display and each further file, brought with
// it or added later, and says of each what its upload stated, its checksum
// and its size. Each is read by its checksum, and the display by its own or by
// none. Bytes it holds already add nothing, and are answered with what holds
// them.
func TestAResourceInMemoryHoldsSeveralFilesEachReadByItsChecksum(t *testing.T) {
	ctx := context.Background()
	content := xynologtest.NewInMemoryContent()
	app, pen := []api.Instrument{{Name: "notes-app", Version: new("3.1")}}, []api.Instrument{{Name: "Apple Pencil"}}
	upload := content.PutBinary(ctx, api.PutBinaryRequest{
		Name: "Sketch", File: api.ByteSourceOf([]byte("picture")), Format: "image/png", StorageUri: "file://sketch.png", Instrument: &app,
		Representations: &[]api.PutRepresentationRequest{{File: api.ByteSourceOf([]byte("strokes")), Format: "application/vnd.apple.drawing", Rel: api.AddedRepresentationRoleSource, StorageUri: "file://sketch.drawing", Instrument: &pen}},
	})
	for progress := range upload.Progress() {
		member, err := progress.Member()
		if err != nil {
			t.Fatal(err)
		}
		if sent, ok := member.(api.UploadProgressProgress); ok && (sent.BytesUploaded != 14 || sent.TotalBytes == nil || *sent.TotalBytes != 14) {
			t.Errorf("the upload reported %+v, want the 14 bytes of its two files as one", sent)
		}
	}
	created, err := upload.Wait(ctx)
	if err != nil {
		t.Fatal(err)
	}
	add := func(file, storageURI string) api.Representation {
		t.Helper()
		added, err := content.PutRepresentation(ctx, created.ResourceId, api.PutRepresentationRequest{
			File: api.ByteSourceOf([]byte(file)), Format: "text/plain", Rel: api.AddedRepresentationRoleOther, StorageUri: storageURI, Language: new("es"),
		}).Wait(ctx)
		if err != nil {
			t.Fatal(err)
		}
		return added.Representation
	}
	const ofWords = "dba36bffa5cab0f922d087a3aeb179f9d4e745df40b323e1b1471402848c8a3e"
	words := add("words", "file://sketch.txt")
	if want := (api.Representation{
		MediaType: "text/plain", Rel: new(api.RepresentationRelOther), StorageUri: new("file://sketch.txt"), Language: new("es"), Checksum: new(ofWords), ByteSize: new(5),
	}); !reflect.DeepEqual(words, want) {
		t.Errorf("the file added is %+v, want %+v", words, want)
	}
	if again := add("words", "file://elsewhere.txt"); !reflect.DeepEqual(again, words) {
		t.Errorf("bytes the resource holds are answered with %+v, want what holds them, %+v", again, words)
	}
	source := add("strokes", "file://elsewhere.drawing")
	if *source.Rel != api.RepresentationRelSource || *source.StorageUri != "file://sketch.drawing" || !reflect.DeepEqual(source.Instrument, &pen) {
		t.Errorf("the file brought with the resource is held as %+v", source)
	}
	display := add("picture", "file://elsewhere.png")
	if *display.Rel != api.RepresentationRelDisplay || *display.StorageUri != "file://sketch.png" || !reflect.DeepEqual(display.Instrument, &app) {
		t.Errorf("the display is held as %+v", display)
	}

	for _, c := range []struct {
		checksum         *string
		bytes, mediaType string
	}{
		{nil, "picture", "image/png"},
		{display.Checksum, "picture", "image/png"},
		{source.Checksum, "strokes", "application/vnd.apple.drawing"},
		{words.Checksum, "words", "text/plain"},
	} {
		read, err := content.GetBinary(ctx, created.ResourceId, c.checksum)
		if err != nil || string(read.Data) != c.bytes || read.ContentType != c.mediaType {
			t.Errorf("read %q of %q (%v), want %q of %q", read.Data, read.ContentType, err, c.bytes, c.mediaType)
		}
		stream, err := content.GetBinaryStream(ctx, created.ResourceId, c.checksum)
		if err != nil {
			t.Fatal(err)
		}
		if streamed, err := io.ReadAll(stream.Stream); err != nil || string(streamed) != c.bytes || stream.ContentType != c.mediaType {
			t.Errorf("streamed %q of %q (%v), want %q of %q", streamed, stream.ContentType, err, c.bytes, c.mediaType)
		}
	}
	_, err = content.GetBinary(ctx, created.ResourceId, new("no checksum of these"))
	var refused *xynolog.TransportError
	if !errors.As(err, &refused) || refused.Code != api.TransportErrorCodeNotFound {
		t.Errorf("a read by a checksum the resource has not failed with %v, want the code %q", err, api.TransportErrorCodeNotFound)
	}

	// A display seeded in its place leaves the other files as they are.
	content.Seed(created.ResourceId, api.ResourceRepresentation{Data: []byte("another"), ContentType: "image/jpeg"})
	if read, err := content.GetBinary(ctx, created.ResourceId, nil); err != nil || string(read.Data) != "another" {
		t.Errorf("the display seeded is read as %q (%v)", read.Data, err)
	}
	if read, err := content.GetBinary(ctx, created.ResourceId, source.Checksum); err != nil || string(read.Data) != "strokes" {
		t.Errorf("after a display is seeded, the source is read as %q (%v)", read.Data, err)
	}
}

// No file replaces one. Bytes a resource does not hold yet are refused at a
// place where a file is already, another resource's, the resource's own or one
// of the same upload, and nothing of that upload is stored.
func TestAFileInMemoryAtAPlaceAnotherHasIsRefusedWithItsWholeUpload(t *testing.T) {
	ctx := context.Background()
	content := xynologtest.NewInMemoryContent()
	beside := func(file, place string) api.PutRepresentationRequest {
		return api.PutRepresentationRequest{File: api.ByteSourceOf([]byte(file)), Format: "text/plain", Rel: api.AddedRepresentationRoleOther, StorageUri: place}
	}
	put := func(file, place string, further ...api.PutRepresentationRequest) (api.CreateResourceResponse, error) {
		request := api.PutBinaryRequest{Name: "Notes", File: api.ByteSourceOf([]byte(file)), Format: "text/plain", StorageUri: place}
		if len(further) > 0 {
			request.Representations = &further
		}
		return content.PutBinary(ctx, request).Wait(ctx)
	}
	made, err := put("notes", "file://a.txt", beside("outline", "file://a.md"))
	if err != nil {
		t.Fatal(err)
	}

	isRefused := func(err error, place string) {
		t.Helper()
		var refused *xynolog.TransportError
		if !errors.As(err, &refused) || refused.Code != api.TransportErrorCodeConflict || refused.Message != "Another file is at this storage URI: "+place {
			t.Fatalf("the upload ended with %v, want the code %q, of %s", err, api.TransportErrorCodeConflict, place)
		}
		if status, ok := refused.Status(); !ok || status != http.StatusConflict {
			t.Errorf("the refusal says the status %d (%t), want %d", status, ok, http.StatusConflict)
		}
	}
	// The bytes the other resource has there are no reason to share its file.
	_, err = put("notes", "file://a.txt")
	isRefused(err, "file://a.txt")
	_, err = put("other", "file://a.md")
	isRefused(err, "file://a.md")
	_, err = put("other", "file://b.txt", beside("more", "file://a.md"))
	isRefused(err, "file://a.md")
	_, err = put("other", "file://b.txt", beside("more", "file://b.txt"))
	isRefused(err, "file://b.txt")
	_, err = content.PutRepresentation(ctx, made.ResourceId, beside("more", "file://a.txt")).Wait(ctx)
	isRefused(err, "file://a.txt")
	// Each was made, as a call that is answered is.
	if calls := content.Calls(); len(calls) != 6 {
		t.Errorf("the double recorded %d calls, want the 6 made", len(calls))
	}

	// Nothing of a refused upload was stored: its own place is free, and its id.
	// Its further file has the display's bytes, which the resource holds already.
	next, err := put("other", "file://b.txt", beside("other", "file://a.txt"))
	if err != nil || next.ResourceId.String() != "test-content-2" {
		t.Errorf("the upload after those refused made %v (%v), want test-content-2", next.ResourceId, err)
	}
	_, err = content.PutRepresentation(ctx, made.ResourceId, beside("more", "file://b.txt")).Wait(ctx)
	isRefused(err, "file://b.txt")
	held, err := content.PutRepresentation(ctx, made.ResourceId, beside("outline", "file://b.txt")).Wait(ctx)
	if err != nil || *held.Representation.StorageUri != "file://a.md" {
		t.Errorf("bytes the resource holds are answered with %+v (%v), want the file at file://a.md", held.Representation, err)
	}
}

// A read of a resource's anchored text gives what a test seeded, in one call,
// and not what was put; one nobody seeded is not found.
func TestAnAnchoredTextReadInMemoryIsTheOneSeeded(t *testing.T) {
	ctx := context.Background()
	content := xynologtest.NewInMemoryContent()
	resource, err := api.ParseResourceId("res-1")
	if err != nil {
		t.Fatal(err)
	}
	var refused *xynolog.TransportError
	if _, err := content.GetAnchoredText(ctx, resource); !errors.As(err, &refused) || refused.Code != api.TransportErrorCodeNotFound {
		t.Errorf("a text nobody seeded is read with %v, want the code %q", err, api.TransportErrorCodeNotFound)
	}
	var seeded api.AnchoredTextAnswer
	if err := seeded.From(api.AnchoredTextAbsent{Kind: api.AnchoredTextAbsentKindNotYet}); err != nil {
		t.Fatal(err)
	}
	content.SeedAnchoredText(resource, seeded)
	if answer, err := content.GetAnchoredText(ctx, resource); err != nil || !reflect.DeepEqual(answer, seeded) {
		t.Errorf("the text seeded is read as %v (%v), want %v", answer, err, seeded)
	}
	if calls := content.Calls(); len(calls) != 2 || calls[1].Operation != "getAnchoredText" || calls[1].Resource != resource {
		t.Errorf("the double recorded %+v, want the two reads", calls)
	}
}

// A file added to a resource nobody stored is refused as not-found, as a
// gateway refuses it, and is recorded, as a read of one is; none of it is
// stored.
func TestAFileAddedInMemoryToAResourceNobodyStoredIsNotFound(t *testing.T) {
	ctx := context.Background()
	content := xynologtest.NewInMemoryContent()
	unknown, err := api.ParseResourceId("res-1")
	if err != nil {
		t.Fatal(err)
	}
	_, err = content.PutRepresentation(ctx, unknown, api.PutRepresentationRequest{
		File: api.ByteSourceOf([]byte("words")), Format: "text/plain", Rel: api.AddedRepresentationRoleOther, StorageUri: "file://sketch.txt",
	}).Wait(ctx)
	var refused *xynolog.TransportError
	if !errors.As(err, &refused) || refused.Code != api.TransportErrorCodeNotFound {
		t.Fatalf("the upload ended with %v, want the code %q", err, api.TransportErrorCodeNotFound)
	}
	if status, ok := refused.Status(); !ok || status != http.StatusNotFound {
		t.Errorf("the refusal says the status %d (%t), want %d", status, ok, http.StatusNotFound)
	}
	if calls := content.Calls(); len(calls) != 1 || calls[0].Operation != "putRepresentation" || calls[0].Resource != unknown || calls[0].Added == nil {
		t.Errorf("the double recorded %+v, want the one upload", calls)
	}
	content.Seed(unknown, api.ResourceRepresentation{Data: []byte("picture"), ContentType: "image/png"})
	const ofWords = "dba36bffa5cab0f922d087a3aeb179f9d4e745df40b323e1b1471402848c8a3e"
	if read, err := content.GetBinary(ctx, unknown, new(ofWords)); !errors.As(err, &refused) || refused.Code != api.TransportErrorCodeNotFound {
		t.Errorf("the file refused is read as %q (%v)", read.Data, err)
	}
}

// An added file's source that fails ends its upload in the transport's words,
// which name the resource it was going to, and records nothing.
func TestAFileAddedInMemoryWhoseSourceFailsNamesItsResource(t *testing.T) {
	ctx := context.Background()
	content := xynologtest.NewInMemoryContent()
	resource, err := api.ParseResourceId("res-1")
	if err != nil {
		t.Fatal(err)
	}
	content.Seed(resource, api.ResourceRepresentation{Data: []byte("picture"), ContentType: "image/png"})
	gone := errors.New("the file is gone")
	_, err = content.PutRepresentation(ctx, resource, api.PutRepresentationRequest{
		File: api.ProducedBytes{Open: func() (io.ReadCloser, error) { return nil, gone }}, Format: "text/plain", Rel: api.AddedRepresentationRoleOther, StorageUri: "file://sketch.txt",
	}).Wait(ctx)
	var failed *xynolog.TransportError
	if !errors.As(err, &failed) || !errors.Is(failed, gone) || !strings.HasPrefix(failed.Message, "POST /resources/res-1/representations: its source failed: ") {
		t.Errorf("the upload failed with %v, want the transport's words, with its source's own error", err)
	}
	if calls := content.Calls(); len(calls) != 0 {
		t.Errorf("the double recorded %+v of an upload that failed", calls)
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

// aText is packed as an anchored text read from the bytes of a checksum.
func aText(packed, contentChecksum string) api.PutAnchoredTextRequest {
	return api.PutAnchoredTextRequest{File: api.ByteSourceOf([]byte(packed)), ContentChecksum: contentChecksum}
}

// A text of a PDF is one of the PDF's files, and the PDF's description names
// it.
func TestAnAnchoredTextPutInMemoryIsDescribed(t *testing.T) {
	ctx := context.Background()
	made := xynologtest.NewTestClient(xynologtest.TestClientConfig{Timing: xynolog.DefaultClientTiming()})
	defer made.Client.Close()
	resource := parsed(t, api.ParseResourceId, "res-1")
	made.Content.Seed(resource, api.ResourceRepresentation{Data: []byte("a PDF"), ContentType: "application/pdf"})

	reader := []api.Instrument{{Name: "a reader"}}
	putting := aText(noTextLayer, sumOf("a PDF"))
	putting.Language, putting.Instrument = new("en"), &reader
	answered, err := made.Client.Yield.AnchoredText(ctx, resource, putting).Wait(ctx)
	if err != nil {
		t.Fatal(err)
	}
	// Nobody names where it is kept.
	if want := (api.Representation{
		MediaType: "application/vnd.xynolog.anchored-text+json", Rel: new(api.RepresentationRelAnchoredText), Checksum: new(sumOf(noTextLayer)),
		ContentChecksum: new(sumOf("a PDF")), ByteSize: new(len(noTextLayer)), Language: new("en"), Instrument: &reader,
	}); !reflect.DeepEqual(answered.Representation, want) {
		t.Errorf("the upload is answered with %+v, want %+v", answered.Representation, want)
	}
	calls := made.Content.Calls()
	if len(calls) != 1 || calls[0].Operation != "putAnchoredText" || calls[0].Resource != resource || calls[0].AnchoredText == nil {
		t.Errorf("the double recorded %+v, want the one upload", calls)
	}

	held := made.Content.Representations(resource)
	if len(held) != 2 || *held[0].Rel != api.RepresentationRelDisplay || !reflect.DeepEqual(held[1], answered.Representation) {
		t.Fatalf("the resource says it holds %+v", held)
	}
}

// The bytes of a display have at most one text. Another takes its place where
// the upload names the one that is there, and one sent again is there already,
// whatever it names.
func TestAnAnchoredTextInMemoryTakesThePlaceOfTheOneItNamesAlone(t *testing.T) {
	ctx := context.Background()
	content := xynologtest.NewInMemoryContent()
	resource, display := parsed(t, api.ParseResourceId, "res-1"), sumOf("a PDF")
	content.Seed(resource, api.ResourceRepresentation{Data: []byte("a PDF"), ContentType: "application/pdf"})
	put := func(packed string, replaces *string) (api.Representation, error) {
		putting := aText(packed, display)
		putting.Replaces = replaces
		answered, err := content.PutAnchoredText(ctx, resource, putting).Wait(ctx)
		return answered.Representation, err
	}
	first, err := put(noTextLayer, nil)
	if err != nil {
		t.Fatal(err)
	}
	for name, replaces := range map[string]*string{"naming none": nil, "naming one that was never there": new(sumOf("never there"))} {
		_, err := put(encrypted, replaces)
		refusedWith(t, name, err, http.StatusConflict, servicetexts.ArchivistMessagesHttpRepresentationTextReplaced(sumOf(noTextLayer)))
		if again, err := put(noTextLayer, replaces); err != nil || !reflect.DeepEqual(again, first) {
			t.Errorf("%s: the one that is there, sent again, is %+v (%v), want %+v", name, again, err, first)
		}
	}
	second, err := put(encrypted, new(sumOf(noTextLayer)))
	if err != nil {
		t.Fatal(err)
	}
	if held := content.Representations(resource); len(held) != 2 || !reflect.DeepEqual(held[1], second) {
		t.Errorf("the resource says it holds %+v, want its display and %+v", held, second)
	}
	var gone *xynolog.TransportError
	if read, err := content.GetBinary(ctx, resource, new(sumOf(noTextLayer))); !errors.As(err, &gone) || gone.Code != api.TransportErrorCodeNotFound {
		t.Errorf("the text that was replaced is read as %q (%v)", read.Data, err)
	}
}

// refusedWith fails t unless err is a refusal of status, in the words says.
func refusedWith(t *testing.T, name string, err error, status int, says string) {
	t.Helper()
	var refused *xynolog.TransportError
	if !errors.As(err, &refused) || refused.Message != says {
		t.Errorf("%s: it is refused with %v, want %q", name, err, says)
		return
	}
	if stated, _ := refused.Status(); stated != status {
		t.Errorf("%s: the refusal says the status %d, want %d", name, stated, status)
	}
}

// It is refused as a knowledge base refuses it, and nothing is stored.
func TestAnAnchoredTextInMemoryThatIsNoneOrIsOfAnotherContentIsRefused(t *testing.T) {
	ctx := context.Background()
	content := xynologtest.NewInMemoryContent()
	paper, sketch, unknown := parsed(t, api.ParseResourceId, "res-1"), parsed(t, api.ParseResourceId, "res-2"), parsed(t, api.ParseResourceId, "res-3")
	content.Seed(paper, api.ResourceRepresentation{Data: []byte("a PDF"), ContentType: "application/pdf"})
	content.Seed(sketch, api.ResourceRepresentation{Data: []byte("a picture"), ContentType: "image/png"})
	replacing := aText(noTextLayer, sumOf("a PDF"))
	replacing.Replaces = new(sumOf("never there"))
	for _, c := range []struct {
		name     string
		resource api.ResourceId
		putting  api.PutAnchoredTextRequest
		status   int
		says     string
	}{
		{"no text", paper, aText("no text", sumOf("a PDF")), http.StatusBadRequest, "The file is not an anchored text: it is no JSON"},
		{"of a picture", sketch, aText(noTextLayer, sumOf("a picture")), http.StatusBadRequest, servicetexts.ArchivistMessagesHttpRepresentationTextNotDerived("image/png")},
		{"of other bytes", paper, aText(noTextLayer, sumOf("a picture")), http.StatusBadRequest, servicetexts.ArchivistMessagesHttpRepresentationTextOfOtherContent()},
		{"in place of one, and there is none", paper, replacing, http.StatusConflict, servicetexts.ArchivistMessagesHttpRepresentationTextReplaced("none")},
		{"of a resource nobody stored", unknown, aText(noTextLayer, sumOf("a PDF")), http.StatusNotFound, "InMemoryContent: no content stored for res-3"},
	} {
		before := content.Representations(c.resource)
		_, err := content.PutAnchoredText(ctx, c.resource, c.putting).Wait(ctx)
		refusedWith(t, c.name, err, c.status, c.says)
		if held := content.Representations(c.resource); !reflect.DeepEqual(held, before) {
			t.Errorf("%s: the resource says it holds %+v, and it held %+v", c.name, held, before)
		}
	}
}

// parsed is text as an id of the kind parse makes.
func parsed[ID any](t *testing.T, parse func(string) (ID, error), text string) ID {
	t.Helper()
	id, err := parse(text)
	if err != nil {
		t.Fatal(err)
	}
	return id
}

// A turn's message is one resource in memory, however often it is put, and so
// is a text a model is given; another turn's is another. Each is read as any
// resource is, and says what its upload stated of it.
func TestATurnsMessageAndAGivenTextAreEachOneResourceInMemory(t *testing.T) {
	ctx := context.Background()
	content := xynologtest.NewInMemoryContent()
	conversation := parsed(t, api.ParseConversationId, "c-1")
	message := api.PutMessageRequest{Name: "Asked", File: api.ByteSourceOf([]byte("Where does it begin?")), Format: "text/markdown"}
	put := func(turn string) string {
		t.Helper()
		made, err := content.PutMessage(ctx, conversation, parsed(t, api.ParseTurnId, turn), message).Wait(ctx)
		if err != nil {
			t.Fatal(err)
		}
		return made.ResourceId.String()
	}
	give := func(madeAs api.GivenTextKind, text string) string {
		t.Helper()
		kept, err := content.PutGivenText(ctx, api.PutGivenTextRequest{MadeAs: madeAs, File: api.ByteSourceOf([]byte(text))}).Wait(ctx)
		if err != nil {
			t.Fatal(err)
		}
		return kept.ResourceId.String()
	}
	made := []string{
		put("t-1"), put("t-1"), put("t-2"),
		give(api.GivenTextKindInstructions, "Answer in one sentence."), give(api.GivenTextKindInstructions, "Answer in one sentence."), give(api.GivenTextKindToolDefinitions, "[]"),
	}
	if want := []string{"test-content-1", "test-content-1", "test-content-2", "test-content-3", "test-content-3", "test-content-4"}; !slices.Equal(made, want) {
		t.Fatalf("the resources made are %q, want %q", made, want)
	}
	for resource, want := range map[string]api.ResourceRepresentation{
		"test-content-1": {Data: []byte("Where does it begin?"), ContentType: "text/markdown"},
		"test-content-3": {Data: []byte("Answer in one sentence."), ContentType: "text/plain"},
		"test-content-4": {Data: []byte("[]"), ContentType: "application/json"},
	} {
		read, err := content.GetBinary(ctx, parsed(t, api.ParseResourceId, resource), nil)
		if err != nil || !bytes.Equal(read.Data, want.Data) || read.ContentType != want.ContentType {
			t.Errorf("%s is read as %q of %q (%v), want %q of %q", resource, read.Data, read.ContentType, err, want.Data, want.ContentType)
		}
	}
	calls := content.Calls()
	if first := calls[0]; first.Operation != "putMessage" || first.Conversation != conversation || first.Turn.String() != "t-1" || first.Message == nil {
		t.Errorf("the first call recorded is %+v", first)
	}
	if fourth := calls[3]; fourth.Operation != "putGivenText" || fourth.GivenText == nil || fourth.GivenText.MadeAs != api.GivenTextKindInstructions {
		t.Errorf("the fourth call recorded is %+v", fourth)
	}
}

// A given text whose word is none a gateway takes is refused in memory as the
// transport refuses it, and is stored as nothing.
func TestAGivenTextInMemoryOfNoWordAGatewayTakesIsRefused(t *testing.T) {
	content := xynologtest.NewInMemoryContent()
	_, err := content.PutGivenText(context.Background(), api.PutGivenTextRequest{MadeAs: "recipe", File: api.ByteSourceOf([]byte("Boil the water."))}).Wait(context.Background())
	var refused *xynolog.TransportError
	if !errors.As(err, &refused) || refused.Code != api.TransportErrorCodeError || !strings.Contains(refused.Message, `"recipe"`) {
		t.Errorf("the given text failed with %v, want the code %q, naming the word", err, api.TransportErrorCodeError)
	}
	if calls := content.Calls(); len(calls) != 0 {
		t.Errorf("the double recorded %+v of an upload that failed", calls)
	}
}

// A conversation and a run are read as the test seeded them, and one nobody
// seeded is refused by name, as not-found, as a gateway's would be.
func TestAConversationAndARunInMemoryAreReadAsTheyWereSeeded(t *testing.T) {
	made := xynologtest.NewTestClient(xynologtest.TestClientConfig{Timing: xynolog.DefaultClientTiming()})
	t.Cleanup(func() { made.Client.Close(); made.Transport.Close() })
	ctx := context.Background()
	conversationID, runID := parsed(t, api.ParseConversationId, "c-1"), parsed(t, api.ParseRunId, "run-1")
	unread := func(err error, naming string) {
		t.Helper()
		var refused *xynolog.TransportError
		if !errors.As(err, &refused) || refused.Code != api.TransportErrorCodeNotFound || !strings.Contains(refused.Message, naming) {
			t.Errorf("the read failed with %v, want the code %q for %q", err, api.TransportErrorCodeNotFound, naming)
		}
	}
	_, err := made.Client.Browse.Conversation(conversationID).Fresh(ctx)
	unread(err, "no conversation stored for c-1")
	_, err = made.Client.Browse.ConversationRun(conversationID, runID).Fresh(ctx)
	unread(err, "no run stored for c-1/run-1")

	var conversation api.Conversation
	if err := json.Unmarshal([]byte(`{"conversationId":"c-1","title":"Asked","turns":[{"turnId":"t-1","message":{"resourceId":"res-1","contentChecksum":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"},"by":{"@type":"Person","@id":"did:web:example.org:users:ada"},"added":"2026-10-06T00:00:00.000Z"}],"runs":[]}`), &conversation); err != nil {
		t.Fatal(err)
	}
	var run api.ConversationRunDetail
	if err := json.Unmarshal([]byte(`{"conversationId":"c-1","run":{"runId":"run-1","answersTurnId":"t-1","given":[],"shownFromTurnId":"t-1","by":{"@type":"Person","@id":"did:web:example.org:users:ada"},"started":"2026-10-06T00:00:00.000Z","state":"open"},"steps":[]}`), &run); err != nil {
		t.Fatal(err)
	}
	made.Content.SeedConversation(conversation)
	made.Content.SeedConversationRun(run)
	if read, err := made.Client.Browse.Conversation(conversationID).Fresh(ctx); err != nil || !reflect.DeepEqual(read, conversation) {
		t.Errorf("the conversation is read as %+v (%v), want %+v", read, err, conversation)
	}
	if read, err := made.Client.Browse.ConversationRun(conversationID, runID).Fresh(ctx); err != nil || !reflect.DeepEqual(read, run) {
		t.Errorf("the run is read as %+v (%v), want %+v", read, err, run)
	}
	if sent := made.Transport.Emitted(); len(sent) != 0 {
		t.Errorf("the reads sent %+v over the bus, want nothing", sent)
	}
}
