package xynologtest_test

import (
	"bytes"
	"context"
	"io"
	"os"
	"path/filepath"
	"reflect"
	"testing"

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
