package xynolog

// The bus log: with XYNOLOG_BUS_LOG set, a line on standard error for each
// frame a transport sends or receives, each read of content and each upload.
//
//	[bus EMIT] mark:create-request scope=res-1 cid=a89a670a trace=8f3ca4ed {"resourceId":"res-1"}
//
// Every Xynolog SDK writes it, in one form, so that the lines of several
// processes read as one timeline (protocol/contract/EVENT-BUS.md § Wire format). A
// line is what was sent or asked for, written when it is, in the form
// protocol/specs/src/service-telemetry/log-lines.json's `bus` states: its op
// and the frame's channel, or `content` for a read or an upload; the
// resource's scope, the correlation id and the id of the trace what it says
// travels in, each where there is one, to as many characters as the table
// says; and the payload, as JSON. It goes to standard error, as every SDK's does: a
// program's standard output is its own, and a line there would be read as one
// of its answers.
//
// Set is any value that is not empty. The variable is read once, when the
// first line would be written.
//
// No line holds a credential. The value of a member whose whole name is one a
// credential goes by is not written, wherever in a payload it is: [withheld]
// is written in its place, as every bus log writes it
// (protocol/specs/src/bus/log-cases.json).

import (
	"bytes"
	"encoding/json"
	"fmt"
	"os"
	"strings"
	"sync"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/servicetables"
)

// withheld is what a line says in place of a credential.
const withheld = "[withheld]"

// busLogged is whether the bus log is written: what the process's
// environment said when this was first asked.
var busLogged = sync.OnceValue(func() bool { return os.Getenv(string(ServiceEnvironmentVariableXynologBusLog)) != "" })

// withheldFrom is a decoded payload as a line shows it: as it is, less the value of
// each credential.
func withheldFrom(value any) any {
	switch value := value.(type) {
	case map[string]any:
		out := make(map[string]any, len(value))
		for name, member := range value {
			if credentials[name] {
				out[name] = withheld
			} else {
				out[name] = withheldFrom(member)
			}
		}
		return out
	case []any:
		out := make([]any, len(value))
		for i, item := range value {
			out[i] = withheldFrom(item)
		}
		return out
	}
	return value
}

// shownText is a payload as a line writes it: as JSON, less the value of each
// credential.
func shownText(payload any) (string, error) {
	written, err := WireJSON(payload)
	if err != nil {
		return "", err
	}
	decoder := json.NewDecoder(bytes.NewReader(written))
	decoder.UseNumber()
	var value any
	if err := decoder.Decode(&value); err != nil {
		return "", err
	}
	var text bytes.Buffer
	encoder := json.NewEncoder(&text)
	encoder.SetEscapeHTML(false)
	if err := encoder.Encode(withheldFrom(value)); err != nil {
		return "", err
	}
	return strings.TrimSuffix(text.String(), "\n"), nil
}

// busLine is the line of one frame sent or received, or of one read or upload
// of content, that travels in trace: its head, then each of the table's parts
// that has a value, then the payload. A payload WireJSON refuses has no line:
// its refusal is returned.
func busLine(op api.ServiceTelemetryLogLinesBusOpsItem, channel string, payload any, envelope api.Envelope, trace *api.TraceCarrier) (string, error) {
	text, err := shownText(payload)
	if err != nil {
		return "", err
	}
	var line strings.Builder
	line.WriteString(busHead(op, channel))
	for _, row := range servicetables.ServiceTelemetryLogLines.Bus.Parts {
		part := busPartIn(row.Text)
		value := busPartValue(part, envelope, trace)
		if value == "" {
			continue
		}
		if shown := []rune(value); row.Characters != nil && len(shown) > *row.Characters {
			value = string(shown[:*row.Characters])
		}
		line.WriteString(strings.Replace(row.Text, "{"+string(part)+"}", value, 1))
	}
	line.WriteByte(' ')
	line.WriteString(text)
	return line.String(), nil
}

// busHead is the table's head of a line: op, and the channel it was done on.
func busHead(op api.ServiceTelemetryLogLinesBusOpsItem, channel string) string {
	return strings.NewReplacer("{op}", string(op), "{channel}", channel).Replace(servicetables.ServiceTelemetryLogLines.Bus.Line)
}

// busPartIn is the part whose placeholder a part's text holds. The generator
// writes busParts from the same table, refusing a text that holds none.
func busPartIn(text string) busPart {
	for _, part := range busParts {
		if strings.Contains(text, "{"+string(part)+"}") {
			return part
		}
	}
	panic(fmt.Sprintf("the bus log's part %q holds no part's placeholder", text))
}

// busPartValue is what part is of a line of a frame with envelope that
// travels in trace: empty where there is none.
func busPartValue(part busPart, envelope api.Envelope, trace *api.TraceCarrier) string {
	switch part {
	case busPartScope:
		if scope := envelope.Scope; scope != nil {
			return scope.String()
		}
	case busPartCorrelationId:
		if id := envelope.CorrelationId; id != nil {
			return *id
		}
	case busPartTraceId:
		// A traceparent's second field is the trace's id.
		if trace != nil {
			if fields := strings.Split(trace.Traceparent, "-"); len(fields) > 1 {
				return fields[1]
			}
		}
	}
	return ""
}

// busLog writes the line of one frame sent, or of one read or upload of
// content, when the bus log is written, in the trace its request is sent
// with.
func busLog(op api.ServiceTelemetryLogLinesBusOpsItem, channel string, payload any, envelope api.Envelope, trace *api.TraceCarrier) {
	if !busLogged() {
		return
	}
	line, err := busLine(op, channel, payload, envelope, trace)
	if err != nil {
		// An emit's payload was written before its line, and what a read or
		// an upload asks is strings, booleans and a length: none is refused.
		panic(fmt.Sprintf("the bus log refuses a payload that was written: %v", err))
	}
	fmt.Fprintln(os.Stderr, line)
}

// busLogReceived writes the line of a frame received, when the bus log is
// written, in the trace it is delivered in. A payload the line refuses, one
// holding what JSON has no text for, has no line: its refusal is returned.
func busLogReceived(channel string, payload json.RawMessage, envelope api.Envelope, trace *api.TraceCarrier) error {
	if !busLogged() {
		return nil
	}
	line, err := busLine(api.ServiceTelemetryLogLinesBusOpsItemRECV, channel, payload, envelope, trace)
	if err != nil {
		return err
	}
	fmt.Fprintln(os.Stderr, line)
	return nil
}

// busLingered writes, when the bus log is written, the line of a frame a
// connection a handoff retired delivered, after the line of its receipt: its
// channel and the table's note in place of the parts and the payload
// (protocol/specs/src/service-telemetry/log-lines.json, `lingerNote`).
func busLingered(channel string) {
	if busLogged() {
		fmt.Fprintln(os.Stderr, busHead(api.ServiceTelemetryLogLinesBusOpsItemLINGER, channel)+" "+servicetables.ServiceTelemetryLogLines.Bus.LingerNote)
	}
}
