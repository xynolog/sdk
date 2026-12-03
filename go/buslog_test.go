package xynolog

// What a bus log shows of a payload, held to protocol/specs/src/bus/log-cases.json: the
// table every bus log runs. A runner compares values, never text. And what a
// line is, held to protocol/specs/src/service-telemetry/log-lines.json's `bus`.

import (
	"bufio"
	"context"
	"encoding/json"
	"fmt"
	"maps"
	"net/http"
	"net/http/httptest"
	"os"
	"os/exec"
	"path/filepath"
	"reflect"
	"regexp"
	"slices"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/servicetables"
	"go.opentelemetry.io/otel/propagation"
)

type busLogTable struct {
	Names []string `json:"names"`
	Cases []struct {
		Why     string `json:"why"`
		Payload any    `json:"payload"`
		Shown   any    `json:"shown"`
	} `json:"cases"`
}

func readBusLogTable(t *testing.T) busLogTable {
	t.Helper()
	text, err := os.ReadFile(filepath.Join("..", "protocol", "specs", "src", "bus", "log-cases.json"))
	if err != nil {
		t.Fatal(err)
	}
	var table busLogTable
	if err := json.Unmarshal(text, &table); err != nil {
		t.Fatal(err)
	}
	if len(table.Names) == 0 || len(table.Cases) == 0 {
		t.Fatal("the table was not read")
	}
	return table
}

func TestTheValueOfAMemberUnderEachNameOfTheTableIsWithheld(t *testing.T) {
	for _, name := range readBusLogTable(t).Names {
		got := withheldFrom(map[string]any{name: "a-credential", "beside": "shown"})
		if want := map[string]any{name: withheld, "beside": "shown"}; !reflect.DeepEqual(got, want) {
			t.Errorf("%s: shown as %v", name, got)
		}
	}
}

func TestEveryPayloadOfTheTableIsShownAsTheTableSays(t *testing.T) {
	table := readBusLogTable(t)
	carrying := 0
	for _, stated := range table.Cases {
		if got := withheldFrom(stated.Payload); !reflect.DeepEqual(got, stated.Shown) {
			t.Errorf("%s: shown as %v", stated.Why, got)
		}
		if !reflect.DeepEqual(stated.Payload, stated.Shown) {
			carrying++
		}
	}
	if carrying == 0 || carrying == len(table.Cases) {
		t.Errorf("the table has no case that carries a credential, or none that carries none (%d of %d do)", carrying, len(table.Cases))
	}
}

func TestAnArrayIsReadByTheSameRuleAndAnythingElseIsShownAsItIs(t *testing.T) {
	got := withheldFrom([]any{map[string]any{"token": "a-credential"}, "token", nil})
	if want := []any{map[string]any{"token": withheld}, "token", nil}; !reflect.DeepEqual(got, want) {
		t.Errorf("an array is shown as %v", got)
	}
	for _, value := range []any{"token", 3.5, true, nil} {
		if got := withheldFrom(value); got != value {
			t.Errorf("%v is shown as %v", value, got)
		}
	}
}

// aPartsPlaceholder is the one placeholder a part's text holds.
var aPartsPlaceholder = regexp.MustCompile(`\{(\w+)\}`)

// tablesHead is the table's head of a line of op on channel.
func tablesHead(op api.ServiceTelemetryLogLinesBusOpsItem, channel string) string {
	return strings.NewReplacer("{op}", string(op), "{channel}", channel).Replace(servicetables.ServiceTelemetryLogLines.Bus.Line)
}

// partsLine is what the table says follows a line's head when the parts named
// in valued have those values: each of the table's parts in its order, its
// placeholder replaced by the first of its characters. A part of the table
// that valued does not name is one this test, and busPartValue, have not been
// told of.
func partsLine(t *testing.T, valued map[string]string) string {
	t.Helper()
	var parts strings.Builder
	for _, row := range servicetables.ServiceTelemetryLogLines.Bus.Parts {
		placeholders := aPartsPlaceholder.FindAllStringSubmatch(row.Text, -1)
		if len(placeholders) != 1 {
			t.Fatalf("the part %q holds %d placeholders", row.Text, len(placeholders))
		}
		name := placeholders[0][1]
		value, named := valued[name]
		if !named {
			continue
		}
		if row.Characters != nil {
			value = value[:min(*row.Characters, len(value))]
		}
		parts.WriteString(strings.Replace(row.Text, placeholders[0][0], value, 1))
	}
	return parts.String()
}

func TestALineIsTheTablesHeadThenEachPartWithAValueInTheTablesOrderThenThePayload(t *testing.T) {
	scope, err := api.ParseResourceId("res-1")
	if err != nil {
		t.Fatal(err)
	}
	traceID := "8f3ca4ed000000000000000000000001"
	within := &api.TraceCarrier{Traceparent: "00-" + traceID + "-b7ad6b7169203331-01"}
	correlationID := "a89a670a-1111-2222"
	every := map[string]string{"scope": scope.String(), "correlationId": correlationID, "traceId": traceID}
	head := tablesHead(api.ServiceTelemetryLogLinesBusOpsItemEMIT, "mark:create-request")
	payload := map[string]any{"resourceId": "res-1", "token": "a-credential", "note": "<a> & <b>"}

	// Every part the table names has a value, and the line says each: a part
	// the table grows by fails here until busPartValue and every give it one.
	tag := head + partsLine(t, every) + " "
	for _, row := range servicetables.ServiceTelemetryLogLines.Bus.Parts {
		if _, named := every[aPartsPlaceholder.FindStringSubmatch(row.Text)[1]]; !named {
			t.Fatalf("the table's part %q is given no value here", row.Text)
		}
	}
	line, err := busLine(api.ServiceTelemetryLogLinesBusOpsItemEMIT, "mark:create-request", payload, api.Envelope{CorrelationId: &correlationID, Scope: &scope}, within)
	if err != nil {
		t.Fatal(err)
	}
	if !strings.HasPrefix(line, tag) {
		t.Fatalf("the line is %q, want it to begin %q", line, tag)
	}
	var written any
	if err := json.Unmarshal([]byte(line[len(tag):]), &written); err != nil {
		t.Fatalf("the line's payload is not JSON: %q", line)
	}
	if want := map[string]any{"resourceId": "res-1", "token": withheld, "note": "<a> & <b>"}; !reflect.DeepEqual(written, want) {
		t.Errorf("the line shows %v", written)
	}
	if strings.Contains(line, `\u003c`) {
		t.Errorf("the line escapes what JSON need not: %q", line)
	}

	// A part with no value is left out, and the others are said as before.
	for _, absent := range []struct {
		name     string
		envelope api.Envelope
		trace    *api.TraceCarrier
	}{
		{"scope", api.Envelope{CorrelationId: &correlationID}, within},
		{"correlationId", api.Envelope{Scope: &scope}, within},
		{"traceId", api.Envelope{CorrelationId: &correlationID, Scope: &scope}, nil},
	} {
		rest := maps.Clone(every)
		delete(rest, absent.name)
		line, err := busLine(api.ServiceTelemetryLogLinesBusOpsItemEMIT, "mark:create-request", payload, absent.envelope, absent.trace)
		if err != nil {
			t.Fatal(err)
		}
		if tag := head + partsLine(t, rest) + " "; !strings.HasPrefix(line, tag) {
			t.Errorf("with no %s the line is %q, want it to begin %q", absent.name, line, tag)
		}
	}

	// With no part, the line is its head and its payload.
	bare, err := busLine(api.ServiceTelemetryLogLinesBusOpsItemGET, "content", map[string]any{"resourceId": "res-1"}, api.Envelope{}, nil)
	if err != nil {
		t.Fatal(err)
	}
	if want := tablesHead(api.ServiceTelemetryLogLinesBusOpsItemGET, "content") + ` {"resourceId":"res-1"}`; bare != want {
		t.Errorf("the line is %q, want %q", bare, want)
	}
}

// A frame a connection a handoff retired delivers is written as any frame
// received is, and then once more as LINGER: the table's head and its
// lingerNote. The bus log is written only where XYNOLOG_BUS_LOG was set when
// the process first asked, so a test process without it runs this test again
// in one with it.
func TestAFrameARetiredConnectionDeliversIsWrittenAsReceivedAndThenAsLingered(t *testing.T) {
	if !busLogged() {
		again := exec.Command(os.Args[0], "-test.run=^"+t.Name()+"$", "-test.count=1")
		again.Env = append(os.Environ(), string(ServiceEnvironmentVariableXynologBusLog)+"=1")
		if said, err := again.CombinedOutput(); err != nil {
			t.Fatalf("with the bus log written, the test failed: %v\n%s", err, said)
		}
		return
	}
	lines := busLogLines(t)

	gateway := newRecordingGateway(t)
	timing := DefaultTransportTiming()
	timing.Reconnect = 10 * time.Millisecond
	timing.LazyRemove = 10 * time.Millisecond
	// The retired connection is read for longer than the test runs.
	timing.Linger = time.Minute
	// The stream names the channel globally, so that it opens before the
	// scope is subscribed to.
	transport := NewHTTPTransport(HTTPTransportConfig{
		BaseURL:  gateway.URL,
		Token:    NewVariable("t"),
		Channels: []bus.Channel{bus.MarkAdded.Channel()},
		HTTP:     &http.Client{Transport: &http.Transport{}},
		Timing:   timing,
	})
	defer transport.Close()
	frames, err := transport.Frames(context.Background(), bus.MarkAdded.Channel())
	if err != nil {
		t.Fatal(err)
	}
	heard := make(chan string, 2)
	go func() {
		for frame := range frames {
			heard <- string(frame.Payload)
		}
	}()
	hear := func(want string) {
		t.Helper()
		select {
		case got := <-heard:
			if got != want {
				t.Fatalf("heard %s, want %s", got, want)
			}
		case <-time.After(10 * time.Second):
			t.Fatalf("%s is not heard", want)
		}
	}
	streams := func() []chan string {
		gateway.mu.Lock()
		defer gateway.mu.Unlock()
		return slices.Clone(gateway.streams)
	}
	until(t, "the stream to open", func() bool { return transport.State().Value() == api.ConnectionStateOpen && len(streams()) == 1 })
	// A handoff: the stream opens again for the scope, and the first
	// connection is retired.
	defer transport.SubscribeToResource(mustResource(t, "res-1"))()
	until(t, "a subscription of the scope", func() bool { _, ok := gateway.asked(1); return ok })
	// A frame heard on the new connection is one read after it opened, and so
	// after the first was retired.
	gateway.send("e-1", map[string]any{"channel": "mark:added", "payload": map[string]any{"annotationId": "on-the-new"}, "scope": "res-1"})
	hear(`{"annotationId":"on-the-new"}`)
	retired, err := json.Marshal(map[string]any{"channel": "mark:added", "payload": map[string]any{"annotationId": "on-the-retired"}, "scope": "res-1"})
	if err != nil {
		t.Fatal(err)
	}
	streams()[0] <- fmt.Sprintf("event: bus-event\nid: e-2\ndata: %s\n\n", retired)
	hear(`{"annotationId":"on-the-retired"}`)

	received := func(annotation string) string {
		return tablesHead(api.ServiceTelemetryLogLinesBusOpsItemRECV, "mark:added") + partsLine(t, map[string]string{"scope": "res-1"}) + ` {"annotationId":"` + annotation + `"}`
	}
	lingered := tablesHead(api.ServiceTelemetryLogLinesBusOpsItemLINGER, "mark:added") + " " + servicetables.ServiceTelemetryLogLines.Bus.LingerNote
	want := []string{received("on-the-new"), received("on-the-retired"), lingered}
	var written []string
	until(t, "the lines of both frames", func() bool {
		written = lines()
		return len(written) >= len(want)
	})
	if !slices.Equal(written, want) {
		t.Errorf("the bus log wrote\n%s\nwant\n%s", strings.Join(written, "\n"), strings.Join(want, "\n"))
	}
}

// A frame whose payload the line refuses, one holding what JSON has no text
// for, is written no line, not even a part of one: the refusal is told to the
// failure report, and the frame is delivered as it was read, and so is the
// frame after it.
func TestAFrameWhosePayloadTheLineRefusesIsDeliveredAndTheRefusalIsTold(t *testing.T) {
	if !busLogged() {
		again := exec.Command(os.Args[0], "-test.run=^"+t.Name()+"$", "-test.count=1")
		again.Env = append(os.Environ(), string(ServiceEnvironmentVariableXynologBusLog)+"=1")
		if said, err := again.CombinedOutput(); err != nil {
			t.Fatalf("with the bus log written, the test failed: %v\n%s", err, said)
		}
		return
	}
	lines := busLogLines(t)

	gateway := newRecordingGateway(t)
	transport := gateway.transport(nil, []bus.Channel{bus.BeckonFocus.Channel()})
	defer transport.Close()
	told := make(chan *TransportError, 1)
	defer transport.Failures(func(failure *TransportError) {
		select {
		case told <- failure:
		default:
		}
	})()
	frames, err := transport.Frames(context.Background(), bus.BeckonFocus.Channel())
	if err != nil {
		t.Fatal(err)
	}
	heard := make(chan string, 2)
	go func() {
		for frame := range frames {
			heard <- string(frame.Payload)
		}
	}()
	until(t, "the stream to open", func() bool { return transport.State().Value() == api.ConnectionStateOpen })
	// A number past the greatest double, which no double holds.
	gateway.sendData("e-1", `{"channel":"beckon:focus","payload":{"carried":1e400}}`)
	gateway.sendData("e-2", `{"channel":"beckon:focus","payload":{"resourceId":"res-1"}}`)

	for _, want := range []string{`{"carried":1e400}`, `{"resourceId":"res-1"}`} {
		select {
		case got := <-heard:
			if got != want {
				t.Fatalf("heard %s, want %s", got, want)
			}
		case <-time.After(10 * time.Second):
			t.Fatalf("%s is not heard", want)
		}
	}
	select {
	case failure := <-told:
		_, stated := failure.Status()
		if want := "the stream carried a payload on beckon:focus the bus log refuses: json: unsupported value: 1e400"; failure.Code != api.TransportErrorCodeError || stated || failure.Message != want {
			t.Errorf("told %q (%v) %q, want %q", failure.Code, stated, failure.Message, want)
		}
	case <-time.After(5 * time.Second):
		t.Fatal("the refusal is not told")
	}
	want := []string{tablesHead(api.ServiceTelemetryLogLinesBusOpsItemRECV, "beckon:focus") + ` {"resourceId":"res-1"}`}
	var written []string
	until(t, "the line of the frame after", func() bool {
		written = lines()
		return len(written) >= len(want)
	})
	if !slices.Equal(written, want) {
		t.Errorf("the bus log wrote\n%s\nwant\n%s", strings.Join(written, "\n"), strings.Join(want, "\n"))
	}
}

// busLogLines is what the bus log writes from here to the end of the test,
// line by line: standard error, which is read as the lines so far.
func busLogLines(t *testing.T) func() []string {
	t.Helper()
	reader, writer, err := os.Pipe()
	if err != nil {
		t.Fatal(err)
	}
	was := os.Stderr
	os.Stderr = writer
	var mu sync.Mutex
	var written []string
	read := make(chan struct{})
	go func() {
		defer close(read)
		lines := bufio.NewScanner(reader)
		for lines.Scan() {
			mu.Lock()
			written = append(written, lines.Text())
			mu.Unlock()
		}
	}()
	t.Cleanup(func() {
		os.Stderr = was
		_ = writer.Close()
		<-read
		_ = reader.Close()
	})
	return func() []string {
		mu.Lock()
		defer mu.Unlock()
		return slices.Clone(written)
	}
}

// What is sent is written in the trace its request is sent with: the trace
// the traceparent it carries names. An emit is written once, as EMIT on its
// channel, and an upload once, as PUT on content.
func TestWhatIsSentIsWrittenOnceInTheTraceItIsSentWith(t *testing.T) {
	if !busLogged() {
		again := exec.Command(os.Args[0], "-test.run=^"+t.Name()+"$", "-test.count=1")
		again.Env = append(os.Environ(), string(ServiceEnvironmentVariableXynologBusLog)+"=1")
		if said, err := again.CombinedOutput(); err != nil {
			t.Fatalf("with the bus log written, the test failed: %v\n%s", err, said)
		}
		return
	}
	propagating(t, propagation.TraceContext{})
	lines := busLogLines(t)

	var mu sync.Mutex
	sentWith := map[string][]string{}
	gateway := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		mu.Lock()
		sentWith[r.URL.Path] = append(sentWith[r.URL.Path], r.Header.Get("traceparent"))
		mu.Unlock()
		w.Header().Set("Content-Type", "application/json")
		w.WriteHeader(http.StatusAccepted)
		if r.URL.Path == RouteUploadResource.Path {
			_, _ = w.Write([]byte(`{"resourceId":"res-1"}`))
		} else {
			_, _ = w.Write([]byte(`{}`))
		}
	}))
	t.Cleanup(gateway.Close)
	transport := NewHTTPTransport(HTTPTransportConfig{BaseURL: gateway.URL, Token: NewVariable("a-token"), HTTP: &http.Client{Transport: &http.Transport{}}, Timing: DefaultTransportTiming()})
	t.Cleanup(transport.Close)
	ctx, cancel := context.WithTimeout(Continuing(context.Background(), aTrace()), 10*time.Second)
	defer cancel()
	if _, _, err := transport.Emit(ctx, bus.BeckonHover.Channel(), map[string]any{"annotationId": "a-1"}, api.Envelope{}); err != nil {
		t.Fatal(err)
	}
	putting := api.PutBinaryRequest{Name: "A name", File: api.ByteSourceOf([]byte("sixteen bytes!!!")), Format: "text/plain", StorageUri: "file://uploads/a-name.txt"}
	if _, err := NewHTTPContentTransport(transport).PutBinary(ctx, putting).Wait(ctx); err != nil {
		t.Fatal(err)
	}

	// The one line of op on channel, sent with the one traceparent the
	// gateway saw on path: its tag and the payload after it.
	written := func(op api.ServiceTelemetryLogLinesBusOpsItem, channel, path string) any {
		t.Helper()
		mu.Lock()
		sent := slices.Clone(sentWith[path])
		mu.Unlock()
		if len(sent) != 1 {
			t.Fatalf("%s was sent with %v, want one traceparent", path, sent)
		}
		fields := strings.Split(sent[0], "-")
		if len(fields) != 4 {
			t.Fatalf("%s was sent with traceparent %q", path, sent[0])
		}
		tag := tablesHead(op, channel) + partsLine(t, map[string]string{"traceId": fields[1]}) + " "
		var of []string
		for _, line := range lines() {
			if strings.HasPrefix(line, tablesHead(op, channel)) {
				of = append(of, line)
			}
		}
		if len(of) != 1 || !strings.HasPrefix(of[0], tag) {
			t.Fatalf("the bus log wrote %q, want one line beginning %q", of, tag)
		}
		var payload any
		if err := json.Unmarshal([]byte(of[0][len(tag):]), &payload); err != nil {
			t.Fatalf("the line's payload is not JSON: %q", of[0])
		}
		return payload
	}
	if got, want := written(api.ServiceTelemetryLogLinesBusOpsItemEMIT, "beckon:hover", RouteEmitOnBus.Path), map[string]any{"annotationId": "a-1"}; !reflect.DeepEqual(got, want) {
		t.Errorf("the EMIT line shows %v, want %v", got, want)
	}
	if got, want := written(api.ServiceTelemetryLogLinesBusOpsItemPUT, "content", RouteUploadResource.Path), map[string]any{"name": "A name", "format": "text/plain", "storageUri": "file://uploads/a-name.txt", "sizeBytes": float64(16)}; !reflect.DeepEqual(got, want) {
		t.Errorf("the PUT line shows %v, want %v", got, want)
	}
}
