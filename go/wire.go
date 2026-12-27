package xynolog

// A client's bus over its transport: emits, frames and requests, by the
// channel's name. A request is an emit that expects a correlated reply
// (protocol/contract/TRANSPORT-CONTRACT.md § Requests).

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"iter"
	"math"
	"reflect"
	"strconv"
	"time"

	"github.com/google/uuid"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/required"
)

// Wire is the bus over a transport, keeping a client's timing: a request on
// it has the timing's BusRequestTimeout.
type Wire struct {
	transport Transport
	timing    ClientTiming
}

// NewWire is the bus over transport, keeping timing. A zero timing is
// refused: NewWire panics.
func NewWire(transport Transport, timing ClientTiming) *Wire {
	if err := timing.Refused(); err != nil {
		panic(err)
	}
	return &Wire{transport: transport, timing: timing}
}

// RequestOf sends payload over transport as the request of the operation
// whose request channel is request, and waits up to within for its reply:
// the reply's response, or nil when it carries none. A context that is done
// abandons the request: what was sent stays sent, the reply stops being
// tracked, and its error is returned. Abandoned while it waits for the
// stream, it is never sent. For what relays requests it does not read;
// Request types them.
func RequestOf(ctx context.Context, transport Transport, request bus.Channel, payload map[string]any, within time.Duration) (json.RawMessage, error) {
	operation, ok := bus.Operations[request]
	if !ok {
		return nil, fmt.Errorf("%s is the request of no operation of the registry", request)
	}
	reply, err := result(ctx, transport, request, operation, payload, within, nil)
	if err != nil {
		return nil, err
	}
	var result struct {
		Response json.RawMessage `json:"response"`
	}
	if err := json.Unmarshal(reply.Payload, &result); err != nil {
		return nil, &BusRequestError{Code: api.BusRequestErrorCodeRejected, Message: fmt.Sprintf("the reply on %s is not its result: %v", reply.Channel, err), Failure: reply.Payload}
	}
	return result.Response, nil
}

// result is a request on request, of the operation answered as operation
// says, as far as the frame that answers it on its result channel. A failure
// answered is a *BusRequestError carrying it, and a reply its transport
// refused, or a failure that is not its channel's, is a *TransportError
// saying so, at once. Every failure is a RequestFailure but ctx's error, once
// ctx is done. asking, when it is not nil, is called as the request is sent.
func result(ctx context.Context, transport Transport, request bus.Channel, operation bus.Replies, payload map[string]any, within time.Duration, asking func()) (Frame, error) {
	for _, channel := range []bus.Channel{operation.Result, operation.Failure} {
		if !transport.IsSubscribed(channel) {
			return Frame{}, &BusRequestError{
				Code:    api.BusRequestErrorCodeUnsubscribed,
				Message: fmt.Sprintf("Transport is not subscribed to reply channel %s: a reply to %s can never arrive. Add this operation's reply channels to the transport's channels.", channel, request),
			}
		}
	}
	timedOut := &BusRequestError{
		Code:    api.BusRequestErrorCodeTimeout,
		Message: fmt.Sprintf("Bus request timed out after %dms on %s", within.Milliseconds(), operation.Result),
	}
	waiting, cancel := context.WithTimeout(ctx, within)
	defer cancel()
	ended := func() error {
		if ctx.Err() != nil {
			return ctx.Err()
		}
		return timedOut
	}

	// No request before its reply can arrive: wait, inside the request's own
	// deadline, for the stream to be open. Only open delivers; a closed bus
	// fails at once rather than burning the deadline.
	open := false
	for state := range transport.State().Changes(waiting) {
		if state == api.ConnectionStateOpen {
			open = true
			break
		}
		if state == api.ConnectionStateClosed {
			return Frame{}, &BusRequestError{Code: api.BusRequestErrorCodeClosed, Message: fmt.Sprintf("Bus closed before emit on %s", request)}
		}
	}
	if !open {
		return Frame{}, ended()
	}

	// Tracked before the emit, so a stream opened while the emit is in flight
	// already names the reply.
	correlationID := uuid.NewString()
	pending := transport.TrackReply(correlationID, operation.Result, operation.Failure)
	defer pending.Release()
	if asking != nil {
		asking()
	}
	if _, _, err := transport.Emit(waiting, request, payload, api.Envelope{CorrelationId: &correlationID}); err != nil {
		if errors.Is(err, context.Canceled) || errors.Is(err, context.DeadlineExceeded) {
			return Frame{}, ended()
		}
		return Frame{}, emitFailed(err)
	}

	var reply Frame
	select {
	case frame, delivered := <-pending.Reply():
		if !delivered {
			return Frame{}, &BusRequestError{Code: api.BusRequestErrorCodeClosed, Message: fmt.Sprintf("Bus closed before a reply on %s", operation.Result)}
		}
		reply = frame
	case refusal := <-pending.Refused():
		// As a reply whose payload is not its channel's fails it.
		return Frame{}, transportErrorWithoutResponse(refusal.Error(), api.TransportErrorCodeError)
	case <-waiting.Done():
		return Frame{}, ended()
	}
	if reply.Channel == operation.Result {
		return reply, nil
	}
	return Frame{}, failureOf(reply, operation.FailurePayload)
}

// emitFailed is the failure of a request whose emit its transport failed
// with err: err itself when it is a RequestFailure, and otherwise a
// *TransportError coded error carrying it.
func emitFailed(err error) RequestFailure {
	var failure RequestFailure
	if errors.As(err, &failure) {
		return failure
	}
	return &TransportError{Code: api.TransportErrorCodeError, Message: err.Error(), cause: err}
}

// failureOf is what a request answered on its operation's failure channel,
// which carries a payload, fails with: a *BusRequestError carrying the
// failure as read, under the code the failure's own code becomes, in the
// failure's words. A code the wire does not list is read as absent, and the
// failure is a rejection. A failure with a fault as its channel's is refused,
// as a result with one is.
func failureOf(reply Frame, payload reflect.Type) error {
	read, fault, faulty := required.ReadFramePayload(reply.Payload, payload, bus.ChannelFacts[reply.Channel].Stamps)
	if !faulty {
		var failure api.CommandError
		if json.Unmarshal(read, &failure) == nil {
			return &BusRequestError{Code: api.BusRequestErrorCodeOfWire(failure.Code), Message: failure.Message, Failure: read}
		}
		fault = required.Undecoded
	}
	return transportErrorWithoutResponse(fmt.Sprintf("a payload on %s is not that channel's: %s", reply.Channel, fault), api.TransportErrorCodeError)
}

// ── By type ─────────────────────────────────────────────────────────────

// delivered is frame with its payload decoded as P; or, for a payload with a
// fault as P's, the refusal its channel's reader gives in its place, as every
// SDK's does: its fault named by its way from the frame.
func delivered[P any](frame Frame) (api.Delivered[P], *api.FrameRefusal) {
	read, fault, faulty := payloadAs[P](frame)
	if faulty {
		return api.Delivered[P]{}, refusedPayload(frame, fault)
	}
	return read, nil
}

// refusedPayload is the refusal of frame, whose payload has fault, named from
// the payload.
func refusedPayload(frame Frame, fault api.Fault) *api.FrameRefusal {
	return frameRefusal(frame, required.Within(fault, busFramePayload))
}

// payloadAs is frame with its payload decoded as P, as P's reader reads it;
// or, true, the payload's first fault as P's, named from the payload, which
// is the payload itself for one Go's decoding refuses. What a gateway stamps
// on a payload is the bus's, and P does not read it unless frame's channel
// declares it.
func payloadAs[P any](frame Frame) (api.Delivered[P], api.Fault, bool) {
	read, fault, faulty := required.ReadFramePayload(frame.Payload, reflect.TypeFor[P](), bus.ChannelFacts[frame.Channel].Stamps)
	if faulty {
		return api.Delivered[P]{}, fault, true
	}
	var payload P
	if json.Unmarshal(read, &payload) != nil {
		return api.Delivered[P]{}, required.Undecoded, true
	}
	typedFrame := api.Delivered[P]{Payload: payload, Trace: frame.Trace, CorrelationId: frame.CorrelationId, Scope: frame.Scope}
	var stamped map[string]json.RawMessage
	var user string
	if json.Unmarshal(frame.Payload, &stamped) == nil && json.Unmarshal(stamped[bus.UserField], &user) == nil {
		if parsed, err := api.ParseUserId(user); err == nil {
			typedFrame.UserId = &parsed
		}
	}
	return typedFrame, api.Fault{}, false
}

// typed is frames, each with its payload decoded as P. One whose payload is
// not P's is given as its *api.FrameRefusal, as is the refusal of one its
// transport refused, and the frames after it follow.
func typed[P any](frames iter.Seq2[Frame, error]) iter.Seq2[api.Delivered[P], error] {
	return func(yield func(api.Delivered[P], error) bool) {
		for frame, refused := range frames {
			if !yield(heardAs[P](frame, refused)) {
				return
			}
		}
	}
}

// heardAs is a frame read as P's, or the *api.FrameRefusal given in its place:
// the one its transport delivered, or its payload's as P's.
func heardAs[P any](frame Frame, refused error) (api.Delivered[P], error) {
	if refused != nil {
		return api.Delivered[P]{}, refused
	}
	read, refusal := delivered[P](frame)
	if refusal != nil {
		return api.Delivered[P]{}, refusal
	}
	return read, nil
}

// WireJSON is v written as JSON text, each number as ECMA-262's
// Number::toString writes the double nearest it (TRANSPORT-CONTRACT.md, a
// payload's numbers): `3`, `0.5`, `1e-7`, `1e+21`, negative zero `0`, and
// `9007199254740993` as `9007199254740992`. That holds for every number the
// text holds: a float64's, and one kept as the text it was read as, a
// json.Number's or a union's. The SDK writes by it every JSON text that
// holds a number: what it sends the gateway, stores, and writes in the bus
// log, and a conformance driver's lines. A NaN or an infinity, which JSON has
// no text for, is refused, as RFC 8785 refuses one, with an error that is,
// or wraps, encoding/json's *json.UnsupportedValueError; so is a number past
// the greatest double.
func WireJSON(v any) ([]byte, error) {
	written, err := json.Marshal(v)
	if err != nil {
		return nil, err
	}
	return numbersByTheRule(written)
}

// numbersByTheRule is text, JSON text encoding/json wrote, with each number
// written as WireJSON writes it. A string is kept as text states it.
func numbersByTheRule(text []byte) ([]byte, error) {
	ruled := make([]byte, 0, len(text))
	quoted, escaped := false, false
	for at := 0; at < len(text); at++ {
		c := text[at]
		switch {
		case escaped:
			escaped = false
		case quoted:
			escaped = c == '\\'
			quoted = c != '"'
		case c == '"':
			quoted = true
		case c == '-' || '0' <= c && c <= '9':
			end := at + 1
			for end < len(text) && bytes.IndexByte([]byte("0123456789+-.eE"), text[end]) >= 0 {
				end++
			}
			number, err := numberText(text[at:end])
			if err != nil {
				return nil, err
			}
			ruled = append(ruled, number...)
			at = end - 1
			continue
		}
		ruled = append(ruled, c)
	}
	return ruled, nil
}

// numberText is the JSON number token written as ECMA-262's Number::toString
// writes the double nearest it, as encoding/json writes a float64, but for
// negative zero, which it writes `-0`.
func numberText(token []byte) ([]byte, error) {
	f, err := strconv.ParseFloat(string(token), 64)
	if err != nil {
		return nil, &json.UnsupportedValueError{Str: string(token)}
	}
	if f == 0 {
		return []byte("0"), nil
	}
	format := byte('f')
	if abs := math.Abs(f); abs < 1e-6 || abs >= 1e21 {
		format = 'e'
	}
	written := strconv.AppendFloat(nil, f, format, -1, 64)
	// `1e-07` is written `1e-7`, as encoding/json writes it.
	if n := len(written); format == 'e' && n >= 4 && written[n-4] == 'e' && written[n-3] == '-' && written[n-2] == '0' {
		written[n-2] = written[n-1]
		written = written[:n-1]
	}
	return written, nil
}

// payloadOf is payload as the JSON object the untyped wire carries, written
// by WireJSON. A payload that does not encode, or is no object, is refused as
// a *TransportError coded error.
func payloadOf(payload any) (map[string]any, *TransportError) {
	encoded, err := WireJSON(payload)
	if err != nil {
		return nil, transportErrorWithoutResponse(fmt.Sprintf("a payload of %T that does not encode: %v", payload, err), api.TransportErrorCodeError)
	}
	decoder := json.NewDecoder(bytes.NewReader(encoded))
	decoder.UseNumber()
	var object map[string]any
	if err := decoder.Decode(&object); err != nil {
		return nil, transportErrorWithoutResponse(fmt.Sprintf("a payload of %T is not a JSON object: %v", payload, err), api.TransportErrorCodeError)
	}
	return object, nil
}

// Emit sends one frame on c: how many subscribers the gateway reached, or
// counted false when it kept no count. A channel nobody may emit does not
// compile here. The gateway refuses a caller who may not emit c.
func Emit[P any](ctx context.Context, w *Wire, c bus.Sendable[P], payload P, envelope api.Envelope) (subscribers int, counted bool, err error) {
	object, refused := payloadOf(payload)
	if refused != nil {
		return 0, false, refused
	}
	return w.transport.Emit(ctx, c.Channel(), object, envelope)
}

// Frames is the frames delivered on c from now on, each with its payload
// decoded, until the loop stops or ctx is done. A frame refused, by its
// transport or as one whose payload is not c's, is given as its
// *api.FrameRefusal, and the frames after it follow. A channel the transport can
// never deliver is refused, as unsubscribed. A channel a resource's scope
// carries is read for a resource (FramesOf), and does not compile here, where
// nothing would be delivered to it.
func Frames[P any](ctx context.Context, w *Wire, c bus.Global[P]) (iter.Seq2[api.Delivered[P], error], error) {
	frames, err := w.transport.Frames(ctx, c.Channel())
	if err != nil {
		return nil, err
	}
	return typed[P](frames), nil
}

// FramesOf is the frames delivered on c for resource from now on, each with
// its payload decoded or refused as Frames gives it, until the loop stops or
// ctx is done. c reaches only a
// client that holds the resource's scope, so the read holds it while it is
// read, and is given that resource's frames and no other's.
func FramesOf[P, E any](ctx context.Context, w *Wire, c bus.Scoped[P, E], resource api.ResourceId) (iter.Seq2[api.Delivered[P], error], error) {
	frames, err := w.transport.Frames(ctx, c.Channel())
	if err != nil {
		return nil, err
	}
	return func(yield func(api.Delivered[P], error) bool) {
		release := w.transport.SubscribeToResource(resource)
		defer release()
		for frame, refused := range frames {
			// A stream carries every scope it holds on the one channel, and another reader may hold another resource's.
			if frame.Scope == nil || *frame.Scope != resource {
				continue
			}
			if !yield(heardAs[P](frame, refused)) {
				return
			}
		}
	}, nil
}

// Request sends payload as the request of op, and waits up to the wire's
// BusRequestTimeout for its result, which it gives decoded. A caller that
// must have it sooner says so by ctx's deadline. It fails as RequestOf does,
// and with a *TransportError when the result that came is not op's.
func Request[Q, R, F any](ctx context.Context, w *Wire, op bus.Operation[Q, R, F], payload Q) (R, error) {
	return requestAsking(ctx, w, op, payload, nil)
}

// requestAsking is Request, calling asking, when it is not nil, as the
// request is sent.
func requestAsking[Q, R, F any](ctx context.Context, w *Wire, op bus.Operation[Q, R, F], payload Q, asking func()) (R, error) {
	object, refused := payloadOf(payload)
	if refused != nil {
		var none R
		return none, refused
	}
	return requestWithin(ctx, w.transport, op, object, w.timing.BusRequestTimeout, asking)
}

// requestWithin is requestAsking over transport, of a payload as the wire
// carries it, waiting up to within for the reply.
func requestWithin[Q, R, F any](ctx context.Context, transport Transport, op bus.Operation[Q, R, F], payload map[string]any, within time.Duration, asking func()) (R, error) {
	var none R
	reply, err := result(ctx, transport, op.Request().Channel(), op.Replies(), payload, within, asking)
	if err != nil {
		return none, err
	}
	answer, fault, faulty := payloadAs[R](reply)
	if faulty {
		return none, transportErrorWithoutResponse(fmt.Sprintf("a payload on %s is not that channel's: %s", reply.Channel, fault), api.TransportErrorCodeError)
	}
	return answer.Payload, nil
}

// Answer answers one request of op under its correlation id, and none when
// the request carried none. asked and refused are what Heard, or a typed read
// of op's request channel (Frames), gives for it: the request delivered, or
// the error given in its place.
//
// handle is handed the request delivered, in the trace it was delivered in
// (Continuing). What it answers with is sent on op's result channel. An error
// it fails with is sent on op's failure channel: a *api.CommandError as it
// is, and any other as a CommandError whose message is that error's, and
// nothing else of it. A failure states again, beside its error, each member
// op's failure names (bus.Replies' FailureNames) as the request states it:
// browse:directory-failed the request's path.
//
// A refusal (*api.FrameRefusal) is never handed to handle. It is answered on
// op's failure channel with what it says, `a frame on <channel> is not that
// channel's: <its first fault>`, beside each member the failure names as the
// refused payload states it. That is so only when the refusal carries a
// correlation id and the refused payload states each such member as the
// failure allows it; otherwise nobody can be told, and it is not answered. An
// error in asked's place that is no refusal is what Answer fails with, and
// nothing is sent.
//
// Answer fails with the error of the send, a refusal's answer included
// (protocol/specs/src/bus/answer-cases.json).
func Answer[Q, R, F any](ctx context.Context, w *Wire, op bus.Operation[Q, R, F], asked api.Delivered[Q], refused error, handle func(context.Context, api.Delivered[Q]) (R, error)) error {
	failureNames := op.Replies().FailureNames
	var refusal *api.FrameRefusal
	if errors.As(refused, &refusal) {
		if refusal.CorrelationId == nil {
			return nil
		}
		// A refused payload that is no JSON object states no member.
		stated, _ := payloadOf(refusal.Payload)
		failure, states, err := failurePayload(op.Failure(), failureNames, stated, api.CommandError{Message: refusal.Error()})
		if err != nil || !states {
			return err
		}
		return w.answer(ctx, op.Failure().Channel(), failure, refusal.CorrelationId)
	}
	if refused != nil {
		return refused
	}

	traced := Continuing(ctx, asked.Trace)
	answered, err := handle(traced, asked)
	if err == nil {
		result, unwritten := payloadOf(answered)
		if unwritten != nil {
			return unwritten
		}
		return w.answer(traced, op.Result().Channel(), result, asked.CorrelationId)
	}
	var failed *api.CommandError
	if !errors.As(err, &failed) {
		failed = &api.CommandError{Message: err.Error()}
	}
	request, unwritten := payloadOf(asked.Payload)
	if unwritten != nil {
		return unwritten
	}
	failure, states, err := failurePayload(op.Failure(), failureNames, request, *failed)
	if err != nil {
		return err
	}
	if !states {
		return transportErrorWithoutResponse(fmt.Sprintf("the failure answering a request on %s is not %s's", op.Request().Channel(), op.Failure().Channel()), api.TransportErrorCodeError)
	}
	return w.answer(traced, op.Failure().Channel(), failure, asked.CorrelationId)
}

// answer sends payload on channel, under correlationID: what answers a
// request.
func (w *Wire) answer(ctx context.Context, channel bus.Channel, payload map[string]any, correlationID *string) error {
	_, _, err := w.transport.Emit(ctx, channel, payload, api.Envelope{CorrelationId: correlationID})
	return err
}

// failurePayload is failed as a payload of failing, the failure of an operation
// whose failure names names: beside the error, each of them as stated states
// it. states is false when stated does not state each, or the failure is not
// what failing allows.
func failurePayload[F any](failing bus.Emittable[F], names []string, stated map[string]any, failed api.CommandError) (failure map[string]any, states bool, err error) {
	failure, refused := payloadOf(failed)
	if refused != nil {
		return nil, false, refused
	}
	for _, name := range names {
		value, ok := stated[name]
		if !ok {
			return nil, false, nil
		}
		failure[name] = value
	}
	written, err := WireJSON(failure)
	if err != nil {
		return nil, false, err
	}
	if _, _, faulty := required.ReadFramePayload(written, reflect.TypeFor[F](), bus.ChannelFacts[failing.Channel()].Stamps); faulty {
		return nil, false, nil
	}
	return failure, true, nil
}
