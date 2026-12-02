package xynologtest_test

import (
	"bytes"
	"context"
	"errors"
	"io"
	"os"
	"path/filepath"
	"reflect"
	"strings"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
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
	stored, err := content.GetBinary(context.Background(), created.ResourceId)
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
