package servicetexts

// A text, filled by its function: each placeholder is the argument in its
// place, and a number is written in the digits its table states.

import "testing"

func TestARefusalIsItsTextWithEachPlaceholderFilled(t *testing.T) {
	got := ArchivistMessagesRefusalsUnassignedJob("mark:commit", "job-1", "res-1")
	want := "mark:commit refused: cites job job-1, but the log of res-1 holds no assignment of it, and the job did not make it"
	if got != want {
		t.Fatalf("got %q, want %q", got, want)
	}
}

func TestATextWithNoPlaceholderIsItsText(t *testing.T) {
	if got := GatewayMessagesMessagesNotFound(); got != "Not found" {
		t.Fatalf("got %q", got)
	}
}

func TestAPathIsFilledAndAnEventFilesNumberIsWrittenInItsDigits(t *testing.T) {
	if got := ArchivistLayoutEventStreamPath("2b/bb", "res-1"); got != ".xynolog/events/2b/bb/res-1" {
		t.Fatalf("got %q", got)
	}
	if got := ArchivistLayoutEventFileName(7); got != "events-000007.jsonl" {
		t.Fatalf("got %q", got)
	}
	if got := ArchivistLayoutEventFileName(1234567); got != "events-1234567.jsonl" {
		t.Fatalf("got %q", got)
	}
}
