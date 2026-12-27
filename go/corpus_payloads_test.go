package xynolog

// A client hands on what it was sent: every payload Protocol's conformance
// corpora state (the sdk suite's wire and live cases, and the worker suite's),
// read as its channel reads it and written back, is the JSON it was, each
// number in the text it was read as, which is the text every SDK writes it in,
// and every case is a ConformanceCase. A frame's payload is read as its
// channel's type, by the reader every typed read of the channel uses
// (payloadAs); a recorded event's payload, which a `record` step hands the
// backend to record, as its event's own payload, by the channel's Event. Which
// channel is of which type and kind is channel_readers_gen_test.go's, from the
// registry. What a payload states is resolved as the suite resolves it
// (the sdk suite's README.md, Values): `$var` is a value the suite
// binds before a case begins or a `let` step binds, and `$join` the text its
// parts make. A payload that captures what only a run tells (an unbound
// `$var`, or `_`) states nothing to compare, and is passed over. So is one
// that holds a `$number`, a number by the text it is written as: that text is
// a read or a written text of json/number-cases.json, which number_cases_test
// holds. So is a frame
// a `carry` step writes: one the gateway never sends, such as one BusFrame
// refuses or one whose payload is not its channel's, or one it sends only when
// it exports, its payload's trace field carrying the trace it was sent in. A
// member that a gateway stamps (its name begins with `_`) and the type does
// not name is left out as it is read. A payload an `emit` step marks
// `turnedAway` is one a client turns away, as the mark says, read off the step
// as its generated type reads it: refused, or read without the members it
// names; every other is read whole.

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"maps"
	"reflect"
	"slices"
	"strings"
	"testing"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/internal/required"
	"github.com/xynolog/sdk/go/protocoldata"
)

// channelReader is a channel, and its payload read as the channel reads it
// and written back: the JSON written, or why it is refused. sendable is
// whether Emit takes the channel's typed value, which a value is asked at run
// time by the interface the compiler asks it by.
type channelReader struct {
	channel  bus.Channel
	recorded bool
	sendable bool
	read     func(payload json.RawMessage) (json.RawMessage, error)
}

// sent is whether channel, which carries P, is one Emit takes.
func sent[P any](channel any) bool {
	_, taken := channel.(bus.Sendable[P])
	return taken
}

func readOf[P any](c bus.Of[P]) channelReader {
	return channelReader{c.Channel(), false, sent[P](c), readFrame[P](c.Channel())}
}

func readEmittable[P any](c bus.Emittable[P]) channelReader {
	return channelReader{c.Channel(), false, sent[P](c), readFrame[P](c.Channel())}
}

func readRecorded[P, E any](c bus.Recorded[P, E]) channelReader {
	return channelReader{c.Channel(), true, sent[P](c), readEvent(c.Channel(), c.Event)}
}

func readScoped[P, E any](c bus.Scoped[P, E]) channelReader {
	return channelReader{c.Channel(), true, sent[P](c), readEvent(c.Channel(), c.Event)}
}

// readFrame is a frame's payload on channel read as P, as every typed read
// of the channel reads it, and written back.
func readFrame[P any](channel bus.Channel) func(json.RawMessage) (json.RawMessage, error) {
	return func(payload json.RawMessage) (json.RawMessage, error) {
		read, fault, faulty := payloadAs[P](Frame{Channel: channel, Payload: payload})
		if faulty {
			return nil, errors.New(fault.String())
		}
		return WireJSON(read.Payload)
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
		return WireJSON(read)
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

// turnedAway is how a client turns a payload away, as an `emit` step's
// `turnedAway` says: refused, or read and written back without the members
// at readWithout, each named by the names of the members it is within and its
// own joined by dots, which hold what a reader does not recognize and leaves
// out (required.Read).
type turnedAway struct {
	refused     bool
	readWithout []string
}

// turnedAwayOf is how step says a client turns away the payload it emits;
// nil for a step that says none.
func turnedAwayOf(t *testing.T, step api.ConformanceStep) *turnedAway {
	t.Helper()
	member, err := step.Member()
	if err != nil {
		t.Fatal(err)
	}
	backend, isBackend := member.(api.ConformanceStepBackend)
	if !isBackend || backend.TurnedAway == nil {
		return nil
	}
	if backend.Backend != api.ConformanceStepBackendBackendEmit {
		t.Fatalf("a %s step says how its payload is turned away, and only an emit's can be", backend.Backend)
	}
	how, err := backend.TurnedAway.Member()
	if err != nil {
		t.Fatal(err)
	}
	switch how := how.(type) {
	case api.ConformanceStepBackendTurnedAwayRefused:
		return &turnedAway{refused: true}
	case api.ConformanceStepBackendTurnedAwayObject:
		return &turnedAway{readWithout: how.ReadWithout}
	default:
		t.Fatalf("a turnedAway this walk cannot read: %T", how)
		return nil
	}
}

// boundBy binds the names a `let` step binds, in the order of their names,
// each value it states with what is bound so far resolved. One that states
// what only a run tells binds nothing.
func boundBy(t *testing.T, names map[string]any, bindings map[string]any) {
	t.Helper()
	for _, name := range slices.Sorted(maps.Keys(bindings)) {
		if bound, ok := stated(t, names, bindings[name]); ok {
			names[name] = bound
		}
	}
}

// stated is value with what it states resolved by names; false when part of
// it is known only to a run, or is a `$number`.
func stated(t *testing.T, names map[string]any, value any) (any, bool) {
	t.Helper()
	switch value := value.(type) {
	case map[string]any:
		if _, ok := value["$number"]; ok {
			return nil, false
		}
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
// false when part of the payload is known only to a run. away is how the step
// that states it says a client turns it away; nil, it is read whole.
type corpusFrame struct {
	channel bus.Channel
	payload any
	known   bool
	away    *turnedAway
}

// corpusFrames is every frame the case text states, each with the names bound
// by its `let` steps so far, in the case's order. An object's members are
// walked in the order of their names: only a list orders steps. Each step is
// read twice: as JSON, every number as written, for what it states; and as
// its generated type, for how it says a payload is turned away.
func corpusFrames(t *testing.T, text []byte) []corpusFrame {
	t.Helper()
	decoder := json.NewDecoder(bytes.NewReader(text))
	decoder.UseNumber()
	var stating struct {
		Steps []any `json:"steps"`
	}
	if err := decoder.Decode(&stating); err != nil {
		t.Fatal(err)
	}
	var typed api.ConformanceCase
	if err := json.Unmarshal(text, &typed); err != nil {
		t.Fatal(err)
	}
	if len(typed.Steps) != len(stating.Steps) || len(typed.Steps) == 0 {
		t.Fatalf("the case was read as %d steps and as %d", len(typed.Steps), len(stating.Steps))
	}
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
				boundBy(t, names, bindings)
			}
			if channel, ok := value["channel"].(string); ok {
				if payload, ok := value["payload"]; ok {
					resolved, known := stated(t, names, payload)
					found = append(found, corpusFrame{channel: bus.Channel(channel), payload: resolved, known: known})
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
	for i, step := range stating.Steps {
		before := len(found)
		walk(step)
		away := turnedAwayOf(t, typed.Steps[i])
		if away == nil {
			continue
		}
		if len(found) != before+1 {
			t.Fatalf("step %d says how its payload is turned away, and states %d frames", i+1, len(found)-before)
		}
		found[before].away = away
	}
	return found
}

// plain is value as JSON writes and reads it, every number as it is written:
// what two values are compared as, by writtenAsRead.
func plain(t *testing.T, value any) any {
	t.Helper()
	text, err := json.Marshal(value)
	if err != nil {
		t.Fatal(err)
	}
	decoder := json.NewDecoder(bytes.NewReader(text))
	decoder.UseNumber()
	var read any
	if err := decoder.Decode(&read); err != nil {
		t.Fatal(err)
	}
	return read
}

// writtenAsRead is whether written is the JSON read is, each number written
// as it was read: `1` is not `1.0`, and `0.5` is not `0.50`.
func writtenAsRead(read, written any) bool {
	switch read := read.(type) {
	case map[string]any:
		back, ok := written.(map[string]any)
		if !ok || len(back) != len(read) {
			return false
		}
		for key, member := range read {
			if other, ok := back[key]; !ok || !writtenAsRead(member, other) {
				return false
			}
		}
		return true
	case []any:
		back, ok := written.([]any)
		if !ok || len(back) != len(read) {
			return false
		}
		for i := range read {
			if !writtenAsRead(read[i], back[i]) {
				return false
			}
		}
		return true
	case json.Number:
		back, ok := written.(json.Number)
		return ok && read == back
	default:
		return reflect.DeepEqual(read, written)
	}
}

// The walk's compare is strict for every number: the corpora state each one
// as every SDK writes it, so one written back otherwise is written wrong.
func TestANumberReadIsWrittenBackOnlyAsItWasRead(t *testing.T) {
	for _, c := range []struct {
		read, written string
		same          bool
	}{
		{`{"total":1}`, `{"total":1}`, true},
		{`{"total":1}`, `{"total":1.0}`, false},
		{`{"total":1}`, `{"total":1e0}`, false},
		{`{"total":1}`, `{"total":2}`, false},
		{`{"total":9007199254740991}`, `{"total":9007199254740991}`, true},
		{`{"score":1}`, `{"score":1.0}`, false},
		{`{"score":0.5}`, `{"score":0.50}`, false},
		{`{"score":0.5}`, `{"score":0.5}`, true},
		{`{"score":0.5}`, `{"score":0.25}`, false},
		{`[1, "1"]`, `[1, "1"]`, true},
		{`[1]`, `["1"]`, false},
	} {
		if got := writtenAsRead(plain(t, json.RawMessage(c.read)), plain(t, json.RawMessage(c.written))); got != c.same {
			t.Errorf("%s written back as %s: the same JSON %v, want %v", c.read, c.written, got, c.same)
		}
	}
}

// leftOutOf is each member of read that written leaves out, by its way from
// the payload, with its name. A way is the names of the members it is within
// and its own, joined by dots, as a frame's refusal names a member: an item of
// a list adds no name.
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
				left = append(left, leftOutOf(within(path, key), read[key], member)...)
			} else {
				left = append(left, [2]string{within(path, key), key})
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
			left = append(left, leftOutOf(path, read[i], back[i])...)
		}
		return left
	default:
		return nil
	}
}

// within is the way to the member name of the member at path, the payload
// itself at "".
func within(path, name string) string {
	if path == "" {
		return name
	}
	return path + "." + name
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

// corpusCase is a case of the conformance corpora, and the suite it is of.
type corpusCase struct {
	suite string
	protocoldata.CorpusCase
}

func (c corpusCase) String() string { return c.suite + "'s case " + c.Name }

// corpusCases is every case of the corpora: the sdk suite's, then the
// worker suite's.
func corpusCases(t *testing.T) []corpusCase {
	t.Helper()
	var cases []corpusCase
	for _, suite := range []struct {
		name  string
		cases []protocoldata.CorpusCase
	}{
		{"sdk", protocoldata.LoadSdkSuite(protocolroot.Root)},
		{"worker", protocoldata.LoadWorkerSuite(protocolroot.Root)},
	} {
		if len(suite.cases) == 0 {
			t.Fatalf("the %s suite holds no case", suite.name)
		}
		for _, c := range suite.cases {
			cases = append(cases, corpusCase{suite.name, c})
		}
	}
	return cases
}

// corpusCaseNamed is the JSON of suite's case of name.
func corpusCaseNamed(t *testing.T, suite []protocoldata.CorpusCase, name string) json.RawMessage {
	t.Helper()
	for _, c := range suite {
		if c.Name == name {
			return c.JSON
		}
	}
	t.Fatalf("the suite holds no case %s", name)
	return nil
}

// Every case of the corpora is a ConformanceCase, as the Required table and
// Go's decoding read one.
func TestEveryCaseTheCorporaStateIsAConformanceCase(t *testing.T) {
	for _, c := range corpusCases(t) {
		read, fault, faulty := required.Read(c.JSON, reflect.TypeFor[api.ConformanceCase]())
		if faulty {
			t.Errorf("%s is no ConformanceCase: %s", c, fault)
			continue
		}
		var conformanceCase api.ConformanceCase
		if err := json.Unmarshal(read, &conformanceCase); err != nil {
			t.Errorf("%s is no ConformanceCase: %v", c, err)
		}
	}
}

func TestEveryPayloadTheCorporaStateIsWrittenBackAsItWasRead(t *testing.T) {
	readers := map[bus.Channel]channelReader{}
	for _, reader := range channelReaders {
		readers[reader.channel] = reader
	}
	var failed []string
	held, recorded, refusedAsSaid, readWithoutAsSaid := 0, 0, 0, 0
	for _, c := range corpusCases(t) {
		for _, frame := range corpusFrames(t, c.JSON) {
			reader, ok := readers[frame.channel]
			if !ok {
				failed = append(failed, fmt.Sprintf("%s: %s is no channel of the registry", c, frame.channel))
				continue
			}
			if !frame.known {
				if frame.away != nil {
					failed = append(failed, fmt.Sprintf("%s %s: a payload said to be turned away states what only a run tells", c, frame.channel))
				}
				continue
			}
			payload, err := json.Marshal(frame.payload)
			if err != nil {
				t.Fatal(err)
			}
			read := plain(t, frame.payload)
			back, refused := reader.read(payload)
			var written any
			if refused == nil {
				written = plain(t, json.RawMessage(back))
			}
			switch {
			case frame.away != nil && frame.away.refused:
				if refused != nil {
					refusedAsSaid++
				} else {
					failed = append(failed, fmt.Sprintf("%s %s: %s is said to be refused, and was read as %s", c, frame.channel, payload, back))
				}
			case frame.away != nil:
				if refused != nil {
					failed = append(failed, fmt.Sprintf("%s %s: %s is said to be read, and was not: %v", c, frame.channel, payload, refused))
					continue
				}
				var ways []string
				for _, left := range leftOutOf("", read, written) {
					ways = append(ways, left[0])
				}
				if !slices.Equal(ways, frame.away.readWithout) || !writtenAsRead(withoutLeftOut(read, written), written) {
					failed = append(failed, fmt.Sprintf("%s %s: %s is said to be read without %v, and was written back as %s", c, frame.channel, payload, frame.away.readWithout, back))
				} else {
					readWithoutAsSaid++
				}
			case refused != nil:
				failed = append(failed, fmt.Sprintf("%s %s: %s was not read: %v", c, frame.channel, payload, refused))
			default:
				held++
				if reader.recorded {
					recorded++
				}
				var unstamped []string
				for _, left := range leftOutOf("", read, written) {
					if !strings.HasPrefix(left[1], "_") {
						unstamped = append(unstamped, left[0])
					}
				}
				if unstamped != nil {
					failed = append(failed, fmt.Sprintf("%s %s: %s lost %v, written back as %s", c, frame.channel, payload, unstamped, back))
				} else if !writtenAsRead(withoutLeftOut(read, written), written) {
					failed = append(failed, fmt.Sprintf("%s %s: %s was written back as %s", c, frame.channel, payload, back))
				}
			}
		}
	}
	for _, line := range failed {
		t.Error(line)
	}
	if held < 150 || recorded == 0 || refusedAsSaid == 0 || readWithoutAsSaid == 0 {
		t.Fatalf("the corpus gave %d payloads read whole, %d of them recorded, %d refused as said and %d read without what was said: the walk is reading the wrong thing", held, recorded, refusedAsSaid, readWithoutAsSaid)
	}
	t.Logf("%d payloads written back as they were read, %d of them recorded; %d refused and %d read without members, as their steps say", held, recorded, refusedAsSaid, readWithoutAsSaid)
}
