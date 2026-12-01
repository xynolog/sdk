package xynolog

// A client hands on what it was sent: every payload Protocol's conformance
// corpora state (protocol/conformance/sdk/wire, sdk/live and worker/cases),
// read as its channel reads it and written back, is the JSON it was, and
// every case is a ConformanceCase. A frame's payload is read as its channel's type, by the reader every typed
// read of the channel uses (payloadAs); a recorded event's payload, which a
// `record` step hands the backend to record, as its event's own payload, by
// the channel's Event. Which channel is of which type and kind is
// channel_readers_gen_test.go's, from the registry. What a payload states is
// resolved as the suite resolves it (protocol/conformance/sdk/README.md,
// Values): `$var` is a value the suite binds before a case begins or a `let`
// step binds, and `$join` the text its parts make. A payload that captures
// what only a run tells (an unbound `$var`, or `_`) states nothing to
// compare, and is passed over. So is a frame a `carry` step writes: the
// gateway never sends it, it is written for a client to refuse, and its case
// holds the refusal. A member that a gateway stamps (its name begins with
// `_`) and the type does not name is left out as it is read.

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"io/fs"
	"maps"
	"os"
	"path/filepath"
	"reflect"
	"slices"
	"strings"
	"testing"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/required"
)

// channelReader is a channel, and its payload read as the channel reads it
// and written back: the JSON written, or why it is refused.
type channelReader struct {
	channel  bus.Channel
	recorded bool
	read     func(payload json.RawMessage) (json.RawMessage, error)
}

func readOf[P any](c bus.Of[P]) channelReader {
	return channelReader{c.Channel(), false, readFrame[P](c.Channel())}
}

func readEmittable[P any](c bus.Emittable[P]) channelReader {
	return channelReader{c.Channel(), false, readFrame[P](c.Channel())}
}

func readRecorded[P, E any](c bus.Recorded[P, E]) channelReader {
	return channelReader{c.Channel(), true, readEvent(c.Channel(), c.Event)}
}

func readScoped[P, E any](c bus.Scoped[P, E]) channelReader {
	return channelReader{c.Channel(), true, readEvent(c.Channel(), c.Event)}
}

// readFrame is a frame's payload on channel read as P, as every typed read
// of the channel reads it, and written back.
func readFrame[P any](channel bus.Channel) func(json.RawMessage) (json.RawMessage, error) {
	return func(payload json.RawMessage) (json.RawMessage, error) {
		read, fault, faulty := payloadAs[P](Frame{Channel: channel, Payload: payload})
		if faulty {
			return nil, errors.New(fault.String())
		}
		return json.Marshal(read.Payload)
	}
}

// readEvent is an event's own payload read as event reads it out of a stored
// event of channel's type that carries it, and written back. The stored event
// is the client's, as the suite binds it.
func readEvent[P, E any](channel bus.Channel, event func(P) (E, error)) func(json.RawMessage) (json.RawMessage, error) {
	return func(payload json.RawMessage) (json.RawMessage, error) {
		text, err := json.Marshal(map[string]any{
			"id":      "recorded",
			"type":    channel,
			"userId":  corpusBound()["client"],
			"payload": payload,
		})
		if err != nil {
			return nil, err
		}
		var stored P
		if err := json.Unmarshal(text, &stored); err != nil {
			return nil, err
		}
		read, err := event(stored)
		if err != nil {
			return nil, err
		}
		return json.Marshal(read)
	}
}

// corpusBound is each value the suite binds before every case begins.
func corpusBound() map[string]any {
	bound := map[string]any{}
	for _, name := range []string{"r1", "r2", "r3", "a1", "a2"} {
		bound[name] = name
	}
	for _, name := range []string{"client", "participant"} {
		bound[name] = "did:web:example.org:users:" + name
	}
	return bound
}

// turnedAway is a payload the corpus states to see a client turn it away, in
// the file it is in, with why: refused, or read and written back without the
// members at readWithout, a code it does not recognize, which a reader
// leaves out (required.Read).
type turnedAway struct {
	file        string
	payload     string
	readWithout []string
	why         string
}

// turnedAways is each payload the corpus states to see a client turn it
// away: each must be found, and be read as it says.
var turnedAways = []turnedAway{
	{
		file:        "failure-codes.json",
		payload:     `{"message":"a code from the future","code":"not-invented-yet"}`,
		readWithout: []string{"$.code"},
		why:         "a failure's code no client knows: the request is rejected (errors/codes.json, busRequest's unrecognizedFailure), and the failure is its channel's",
	},
	{
		file:    "failure-codes.json",
		payload: `{"code":"not-found"}`,
		why:     "a failure with no words, which the case expects every client to refuse",
	},
	{
		file:    "malformed-reply.json",
		payload: `{"response":{"status":"running","params":{"resourceId":"r1"}}}`,
		why:     "a reply missing what its schema requires, which the case expects a client to refuse",
	},
}

// stated is value with what it states resolved by names; false when part of
// it is known only to a run.
func stated(t *testing.T, names map[string]any, value any) (any, bool) {
	t.Helper()
	switch value := value.(type) {
	case map[string]any:
		if name, ok := value["$var"]; ok {
			named, ok := name.(string)
			if !ok {
				t.Fatalf("a $var names no value: %v", name)
			}
			bound, ok := names[named]
			return bound, ok
		}
		if parts, ok := value["$join"]; ok {
			items, ok := parts.([]any)
			if !ok {
				t.Fatalf("a $join joins no list: %v", parts)
			}
			var text strings.Builder
			for _, part := range items {
				part, ok := stated(t, names, part)
				if !ok {
					return nil, false
				}
				switch part := part.(type) {
				case string:
					text.WriteString(part)
				case json.Number:
					text.WriteString(part.String())
				default:
					t.Fatalf("a $join joins a part that is no text: %v", part)
				}
			}
			return text.String(), true
		}
		resolved := map[string]any{}
		for key, member := range value {
			member, ok := stated(t, names, member)
			if !ok {
				return nil, false
			}
			resolved[key] = member
		}
		return resolved, true
	case []any:
		resolved := make([]any, len(value))
		for i, item := range value {
			item, ok := stated(t, names, item)
			if !ok {
				return nil, false
			}
			resolved[i] = item
		}
		return resolved, true
	case string:
		return value, value != "_"
	default:
		return value, true
	}
}

// corpusFrame is a channel a case names and the payload it states; known is
// false when part of the payload is known only to a run.
type corpusFrame struct {
	channel bus.Channel
	payload any
	known   bool
}

// corpusFrames is every frame value states, each with the names bound by its
// `let` steps so far, in the case's order. An object's members are walked in
// the order of their names: only a list orders steps.
func corpusFrames(t *testing.T, value any) []corpusFrame {
	t.Helper()
	names := corpusBound()
	var found []corpusFrame
	var walk func(value any)
	walk = func(value any) {
		switch value := value.(type) {
		case map[string]any:
			if value["backend"] == "carry" {
				return
			}
			if bindings, ok := value["let"].(map[string]any); ok {
				for _, name := range slices.Sorted(maps.Keys(bindings)) {
					if bound, ok := stated(t, names, bindings[name]); ok {
						names[name] = bound
					}
				}
			}
			if channel, ok := value["channel"].(string); ok {
				if payload, ok := value["payload"]; ok {
					resolved, known := stated(t, names, payload)
					found = append(found, corpusFrame{bus.Channel(channel), resolved, known})
				}
			}
			for _, key := range slices.Sorted(maps.Keys(value)) {
				walk(value[key])
			}
		case []any:
			for _, item := range value {
				walk(item)
			}
		}
	}
	walk(value)
	return found
}

// plain is value as JSON writes and reads it, every number a float64: what
// two values are compared as.
func plain(t *testing.T, value any) any {
	t.Helper()
	text, err := json.Marshal(value)
	if err != nil {
		t.Fatal(err)
	}
	var read any
	if err := json.Unmarshal(text, &read); err != nil {
		t.Fatal(err)
	}
	return read
}

// leftOutOf is each member of read that written leaves out, by its way from
// the payload, with its name.
func leftOutOf(path string, read, written any) [][2]string {
	switch read := read.(type) {
	case map[string]any:
		back, ok := written.(map[string]any)
		if !ok {
			return nil
		}
		var left [][2]string
		for _, key := range slices.Sorted(maps.Keys(read)) {
			if member, ok := back[key]; ok {
				left = append(left, leftOutOf(path+"."+key, read[key], member)...)
			} else {
				left = append(left, [2]string{path + "." + key, key})
			}
		}
		return left
	case []any:
		back, ok := written.([]any)
		if !ok || len(back) != len(read) {
			return nil
		}
		var left [][2]string
		for i := range read {
			left = append(left, leftOutOf(fmt.Sprintf("%s[%d]", path, i), read[i], back[i])...)
		}
		return left
	default:
		return nil
	}
}

// withoutLeftOut is value without the members written leaves out.
func withoutLeftOut(value, written any) any {
	switch value := value.(type) {
	case map[string]any:
		back, ok := written.(map[string]any)
		if !ok {
			return value
		}
		kept := map[string]any{}
		for key, member := range value {
			if other, ok := back[key]; ok {
				kept[key] = withoutLeftOut(member, other)
			}
		}
		return kept
	case []any:
		back, ok := written.([]any)
		if !ok || len(back) != len(value) {
			return value
		}
		kept := make([]any, len(value))
		for i := range value {
			kept[i] = withoutLeftOut(value[i], back[i])
		}
		return kept
	default:
		return value
	}
}

// corpusParts are the conformance corpora's directories, under
// protocol/conformance: each JSON file in one is a case.
var corpusParts = []string{"sdk/wire", "sdk/live", "worker/cases"}

// corpusFiles is every case file of the corpora.
func corpusFiles(t *testing.T) []string {
	var files []string
	for _, part := range corpusParts {
		root := filepath.Join("..", "protocol", "conformance", filepath.FromSlash(part))
		err := filepath.WalkDir(root, func(path string, entry fs.DirEntry, err error) error {
			if err == nil && !entry.IsDir() && filepath.Ext(path) == ".json" {
				files = append(files, path)
			}
			return err
		})
		if err != nil {
			t.Fatal(err)
		}
	}
	return files
}

// Every case of the corpora is a ConformanceCase, as the Required table and
// Go's decoding read one.
func TestEveryCaseTheCorporaStateIsAConformanceCase(t *testing.T) {
	files := corpusFiles(t)
	if len(files) == 0 {
		t.Fatal("the corpora hold no case: the walk reads the wrong place")
	}
	for _, path := range files {
		text, err := os.ReadFile(path)
		if err != nil {
			t.Fatal(err)
		}
		read, fault, faulty := required.Read(text, reflect.TypeFor[api.ConformanceCase]())
		if faulty {
			t.Errorf("%s is no ConformanceCase: %s", path, fault)
			continue
		}
		var conformanceCase api.ConformanceCase
		if err := json.Unmarshal(read, &conformanceCase); err != nil {
			t.Errorf("%s is no ConformanceCase: %v", path, err)
		}
	}
}

func TestEveryPayloadTheCorporaStateIsWrittenBackAsItWasRead(t *testing.T) {
	readers := map[bus.Channel]channelReader{}
	for _, reader := range channelReaders {
		readers[reader.channel] = reader
	}
	saidAway := make([]any, len(turnedAways))
	for i, away := range turnedAways {
		if err := json.Unmarshal([]byte(away.payload), &saidAway[i]); err != nil {
			t.Fatal(err)
		}
	}
	var failed []string
	found := make([]bool, len(turnedAways))
	held, recorded := 0, 0
	for _, path := range corpusFiles(t) {
		text, err := os.ReadFile(path)
		if err != nil {
			t.Fatal(err)
		}
		decoder := json.NewDecoder(bytes.NewReader(text))
		decoder.UseNumber()
		var value any
		if err := decoder.Decode(&value); err != nil {
			t.Fatalf("%s: %v", path, err)
		}
		file := filepath.Base(path)
		for _, frame := range corpusFrames(t, value) {
			reader, ok := readers[frame.channel]
			if !ok {
				failed = append(failed, fmt.Sprintf("%s: %s is no channel of the registry", path, frame.channel))
				continue
			}
			if !frame.known {
				continue
			}
			payload, err := json.Marshal(frame.payload)
			if err != nil {
				t.Fatal(err)
			}
			read := plain(t, frame.payload)
			said := -1
			for i, away := range turnedAways {
				if away.file == file && reflect.DeepEqual(read, saidAway[i]) {
					said = i
					found[i] = true
				}
			}
			back, refused := reader.read(payload)
			var written any
			if refused == nil {
				written = plain(t, json.RawMessage(back))
			}
			switch {
			case said >= 0 && turnedAways[said].readWithout == nil:
				if refused == nil {
					failed = append(failed, fmt.Sprintf("%s %s: %s is said to be refused, and was read as %s", path, frame.channel, payload, back))
				}
			case said >= 0:
				if refused != nil {
					failed = append(failed, fmt.Sprintf("%s %s: %s is said to be read, and was not: %v", path, frame.channel, payload, refused))
					continue
				}
				var ways []string
				for _, left := range leftOutOf("$", read, written) {
					ways = append(ways, left[0])
				}
				if !slices.Equal(ways, turnedAways[said].readWithout) || !reflect.DeepEqual(withoutLeftOut(read, written), written) {
					failed = append(failed, fmt.Sprintf("%s %s: %s is said to be read without %v, and was written back as %s", path, frame.channel, payload, turnedAways[said].readWithout, back))
				}
			case refused != nil:
				failed = append(failed, fmt.Sprintf("%s %s: %s was not read: %v", path, frame.channel, payload, refused))
			default:
				held++
				if reader.recorded {
					recorded++
				}
				var unstamped []string
				for _, left := range leftOutOf("$", read, written) {
					if !strings.HasPrefix(left[1], "_") {
						unstamped = append(unstamped, left[0])
					}
				}
				if unstamped != nil {
					failed = append(failed, fmt.Sprintf("%s %s: %s lost %v, written back as %s", path, frame.channel, payload, unstamped, back))
				} else if !reflect.DeepEqual(withoutLeftOut(read, written), written) {
					failed = append(failed, fmt.Sprintf("%s %s: %s was written back as %s", path, frame.channel, payload, back))
				}
			}
		}
	}
	for _, line := range failed {
		t.Error(line)
	}
	for i, away := range turnedAways {
		if !found[i] {
			t.Errorf("a payload said to be turned away is not in the corpus: %s in %s (%s)", away.payload, away.file, away.why)
		}
	}
	if held < 150 || recorded == 0 {
		t.Fatalf("the corpus gave %d payloads, %d of them recorded: the walk is reading the wrong thing", held, recorded)
	}
	t.Logf("%d payloads written back as they were read, %d of them recorded", held, recorded)
}
