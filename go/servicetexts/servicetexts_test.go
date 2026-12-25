package servicetexts

// A text, filled by its function: each placeholder is the argument in its
// place, and a number is written in the digits its table states. Every
// function, each placeholder given its own name, answers the text of its
// table as package servicetables holds it.

import (
	"encoding/json"
	"strconv"
	"strings"
	"testing"
)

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
	if got := ArchivistLayoutStreamsResourcePath("2b/bb", "res-1"); got != ".xynolog/events/2b/bb/res-1" {
		t.Fatalf("got %q", got)
	}
	if got := ArchivistLayoutEventFileName(7); got != "events-000007.jsonl" {
		t.Fatalf("got %q", got)
	}
	if got := ArchivistLayoutEventFileName(1234567); got != "events-1234567.jsonl" {
		t.Fatalf("got %q", got)
	}
}

// textAt is the text at place in table, as package servicetables holds it.
func textAt(t *testing.T, file string, table any, place []string) string {
	t.Helper()
	written, err := json.Marshal(table)
	if err != nil {
		t.Fatalf("%s: %v", file, err)
	}
	var value any
	if err := json.Unmarshal(written, &value); err != nil {
		t.Fatalf("%s: %v", file, err)
	}
	for _, step := range place {
		switch held := value.(type) {
		case map[string]any:
			value = held[step]
		case []any:
			index, err := strconv.Atoi(step)
			if err != nil || index >= len(held) {
				t.Fatalf("%s holds no row %s at %v", file, step, place)
			}
			value = held[index]
		default:
			t.Fatalf("%s holds nothing at %v", file, place)
		}
	}
	text, ok := value.(string)
	if !ok {
		t.Fatalf("%s holds no text at %v", file, place)
	}
	return text
}

func TestEveryTextGivenItsPlaceholdersNamesIsItsTablesText(t *testing.T) {
	for _, r := range rows {
		if want := textAt(t, r.file, r.table, r.place); r.filled != want {
			t.Errorf("%s answers %q, and its table states %q", r.function, r.filled, want)
		}
	}
	for _, r := range numbered {
		want := strings.ReplaceAll(textAt(t, r.file, r.table, r.place), "{number}", r.number)
		if r.filled != want {
			t.Errorf("%s answers %q, and its table states %q", r.function, r.filled, want)
		}
	}
}
