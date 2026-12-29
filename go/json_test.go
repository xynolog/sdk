package xynolog

// What this package's own tests read JSON with, and wait with.

import (
	"encoding/json"
	"reflect"
	"testing"
	"testing/synctest"
	"time"
)

func readJSON[T any](t *testing.T, text string) T {
	t.Helper()
	var value T
	if err := json.Unmarshal([]byte(text), &value); err != nil {
		t.Fatalf("%s does not read: %v", text, err)
	}
	return value
}

// sameJSON is whether got and want are one JSON value, however each was
// written.
func sameJSON(t *testing.T, got, want string) bool {
	t.Helper()
	return reflect.DeepEqual(readJSON[any](t, got), readJSON[any](t, want))
}

// eventually waits, two seconds of the bubble's clock at most, for seen.
func eventually(t *testing.T, what string, seen func() bool) {
	t.Helper()
	for range 400 {
		synctest.Wait()
		if seen() {
			return
		}
		time.Sleep(5 * time.Millisecond)
	}
	t.Fatalf("%s did not happen", what)
}

// settledFor is long enough, on the bubble's clock, for what a test waits not
// to happen, and ends once every goroutine of the bubble is blocked.
func settledFor() {
	time.Sleep(50 * time.Millisecond)
	synctest.Wait()
}
