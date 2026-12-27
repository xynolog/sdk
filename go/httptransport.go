package xynolog

// The transport over HTTP (protocol/contract/TRANSPORT-HTTP.md): POST /bus/emit
// for each frame out, and one held POST /bus/subscribe stream for frames in,
// which stream.go keeps.

import (
	"bytes"
	"context"
	"errors"
	"fmt"
	"io"
	"iter"
	"math/rand/v2"
	"net/http"
	"slices"
	"strings"
	"sync"
	"time"

	"github.com/google/uuid"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/kept"
	"github.com/xynolog/sdk/go/internal/once"
	"github.com/xynolog/sdk/go/internal/required"
	"github.com/xynolog/sdk/go/internal/timing"
	"github.com/xynolog/sdk/go/internal/wiretrace"
)

// TokenRefresher renews a token the gateway refused. It is asked once for a
// refused request, and once per outage of the stream.
type TokenRefresher interface {
	// Refresh is a token to send in place of refused, the token the gateway
	// refused; ok is false when there is none to give. When refused has been
	// renewed already, the token it was renewed to is given.
	Refresh(ctx context.Context, refused string) (token string, ok bool)
}

// HTTPTransportConfig is what an HTTPTransport is made with.
type HTTPTransportConfig struct {
	// BaseURL is the gateway's origin: scheme, host and port.
	BaseURL string
	// Token is the credential each request carries, as it is now; the empty
	// string is none. The stream watches it: a client with none, or with one
	// the gateway refused, opens its stream when it changes.
	Token *Variable[string]
	// Refresher renews a refused token; nil for a client that cannot renew
	// its token.
	Refresher TokenRefresher
	// Channels is the global channels the stream names.
	Channels []bus.Channel
	// Bookmarks is where the stream's place in each scope was kept: with
	// them, each scope's stream begins where they say the client's last life
	// left it; nil, at the present. The places reached from now on are noted
	// by the client's refresher, on the places coupled to the client
	// (CoupledBookmarks.CoupleTo), never by the transport.
	Bookmarks Bookmarks
	// HTTP is what the requests are made with.
	HTTP *http.Client
	// Timing is the timing the transport keeps.
	Timing TransportTiming
	// Random is what the jitter of the stream's reconnects and of an emit's
	// retries is drawn from, as EqualJitter draws it.
	Random *rand.Rand
}

// transportShared is what the transport's handle and its stream both hold.
type transportShared struct {
	baseURL   string
	http      *http.Client
	token     *Variable[string]
	refresher TokenRefresher
	// clientID is this client's address for correlated replies: one per
	// transport, not per connection, so both streams of a handoff present the
	// same one.
	clientID string
	global   []bus.Channel
	timing   TransportTiming
	random   *rand.Rand
	hub      *FrameHub
	router   *ReplyRouter
	failures *kept.Telling[*TransportError]
}

// HTTPTransport is the Transport over HTTP. Its stream opens in the
// background as soon as there is a token. Close stops it.
type HTTPTransport struct {
	shared   *transportShared
	state    *Variable[api.ConnectionState]
	commands chan<- command
	stopped  <-chan struct{}

	holdsMu sync.Mutex
	holds   map[api.ResourceId]int

	closeOnce sync.Once
}

var _ Transport = (*HTTPTransport)(nil)

// NewHTTPTransport is a transport to the gateway at config.BaseURL. A zero
// config.Timing is refused: NewHTTPTransport panics.
func NewHTTPTransport(config HTTPTransportConfig) *HTTPTransport {
	if err := config.Timing.Refused(); err != nil {
		panic(err)
	}
	router := NewReplyRouter()
	shared := &transportShared{
		baseURL:   strings.TrimRight(config.BaseURL, "/"),
		http:      config.HTTP,
		token:     config.Token,
		refresher: config.Refresher,
		clientID:  uuid.NewString(),
		global:    slices.Clone(config.Channels),
		timing:    config.Timing,
		random:    config.Random,
		hub:       NewFrameHub(router),
		router:    router,
		failures:  kept.NewTelling[*TransportError](timing.ErrorsKeptForFirstReaderCount),
	}
	state := NewVariable(api.ConnectionStateInitial)
	s := newStream(shared, state, config.Bookmarks)
	stopped := make(chan struct{})
	go s.run(stopped)
	return &HTTPTransport{
		shared:   shared,
		state:    state,
		commands: s.commands,
		stopped:  stopped,
		holds:    map[api.ResourceId]int{},
	}
}

// BaseURL is the gateway's origin.
func (t *HTTPTransport) BaseURL() string { return t.shared.baseURL }

// ClientID is the address this client's correlated replies are routed to.
func (t *HTTPTransport) ClientID() string { return t.shared.clientID }

// takeUpPlaces has the stream begin each scope it holds no place in where
// bookmarks say.
func (t *HTTPTransport) takeUpPlaces(bookmarks Bookmarks) {
	t.send(command{kind: commandTakeUpPlaces, bookmarks: bookmarks})
}

// send gives the stream a command; nothing, once the stream has stopped.
func (t *HTTPTransport) send(c command) {
	select {
	case t.commands <- c:
	case <-t.stopped:
	}
}

// Emit sends one frame. It resolves when the gateway has accepted it, with
// the number of subscribers the frame reached; counted is false when the
// gateway gave no count.
func (t *HTTPTransport) Emit(ctx context.Context, channel bus.Channel, payload map[string]any, envelope api.Envelope) (int, bool, error) {
	clientID := t.shared.clientID
	body := api.BusEmitRequest{Channel: string(channel), Payload: payload, ClientId: &clientID, CorrelationId: envelope.CorrelationId, Scope: envelope.Scope}
	ctx, span := emitting(ctx, channel, envelope.Scope)
	defer span.End()
	// Written once, before its line and any attempt: a payload that does not
	// encode is refused here, and nothing is sent.
	encoded, err := WireJSON(body)
	if err != nil {
		return 0, false, t.shared.failures.Report(transportErrorWithoutResponse(fmt.Sprintf("an emit on %s that does not serialize: %v", body.Channel, err), api.TransportErrorCodeError))
	}
	busLog(api.ServiceTelemetryLogLinesBusOpsItemEMIT, string(channel), payload, envelope, wiretrace.Active(ctx))
	return t.shared.emit(ctx, encoded)
}

// Frames is the frames delivered on any of channels from now on, in the order
// the stream delivered them, and the refusal of each frame refused that
// names its readers in its place: one listener, taken when Frames is called,
// and let go when the loop over the sequence stops, ctx is done or the
// transport closes. A channel this transport can never deliver is refused,
// as unsubscribed.
func (t *HTTPTransport) Frames(ctx context.Context, channels ...bus.Channel) (iter.Seq2[Frame, error], error) {
	if len(channels) == 0 {
		return nil, fmt.Errorf("Frames names no channel to listen to")
	}
	for _, channel := range channels {
		if !t.IsSubscribed(channel) && !slices.Contains(bus.ResourceScopedChannels, channel) {
			return nil, Unsubscribed(channel)
		}
	}
	return t.shared.hub.Frames(ctx, channels...), nil
}

// BridgeInto delivers into sink every frame the stream delivers from now on,
// and every refusal it delivers in a frame's place, each published to
// everyone there whichever scope it came on.
func (t *HTTPTransport) BridgeInto(sink FrameSink) { t.shared.hub.Bridge(sink) }

// IsSubscribed reports whether the stream delivers channel globally: whether
// a reply published there can reach this client.
func (t *HTTPTransport) IsSubscribed(channel bus.Channel) bool {
	return slices.Contains(t.shared.global, channel)
}

// SubscribeToResource takes one hold on a resource's scope. The scope is on
// the stream from its first hold to its last release; release lets this hold
// go, once.
func (t *HTTPTransport) SubscribeToResource(resource api.ResourceId) (release func()) {
	t.holdsMu.Lock()
	t.holds[resource]++
	first := t.holds[resource] == 1
	t.holdsMu.Unlock()
	if first {
		t.send(command{kind: commandAddScope, resource: resource})
	}
	var once sync.Once
	return func() {
		once.Do(func() {
			t.holdsMu.Lock()
			t.holds[resource]--
			last := t.holds[resource] == 0
			if last {
				delete(t.holds, resource)
			}
			t.holdsMu.Unlock()
			if last {
				t.send(command{kind: commandRemoveScope, resource: resource})
			}
		})
	}
}

// TrackReply awaits the reply to correlationID on one of channels. A request
// calls it before it emits, so its reply cannot arrive unawaited.
func (t *HTTPTransport) TrackReply(correlationID string, channels ...bus.Channel) *PendingReply {
	return t.shared.router.Track(correlationID, channels)
}

func (t *HTTPTransport) State() Watched[api.ConnectionState] { return t.state.Reading() }

// Failures tells told each failure the transport meets from now on: what a
// server refused, and what the gateway never answered, each before it is
// returned to its caller, until stop or the transport closes. The first
// listener is told first the latest errorsKeptForFirstReaderCount
// (protocol/specs/src/client/timing.json) since the transport was made; one who
// comes after the transport has closed, nothing.
func (t *HTTPTransport) Failures(told func(*TransportError)) (stop func()) {
	return t.shared.failures.Listen(told)
}

// Close stops the transport: the state becomes closed, every sequence ends,
// and every request still pending learns no reply will come. It returns once
// every goroutine the transport started has ended. Closing twice is closing
// once.
func (t *HTTPTransport) Close() {
	t.closeOnce.Do(func() { t.send(command{kind: commandClose}) })
	<-t.stopped
}

// renewal is the token to send a request again with once refused was
// refused: the refresher's, asked once. ok is false when there is no
// refresher, or it gives no token or the one refused.
func (s *transportShared) renewal(ctx context.Context, refused string) (string, bool) {
	if s.refresher == nil {
		return "", false
	}
	token, ok := s.refresher.Refresh(ctx, refused)
	if !ok || token == "" || token == refused {
		return "", false
	}
	return token, true
}

// emitted is one emit's answer: the count, when the gateway gave one.
type emitted struct {
	subscribers int
	counted     bool
}

// emit is one emit of body, written: POST /bus/emit, each attempt bounded by the emit timeout,
// made again inside the emit budget when a limit refused it, the gateway said
// it will recover, or nothing answered; no sooner than a refusal's
// Retry-After. An emit whose credential is refused is never retried: it is
// sent again once, at once, with a renewed token that is not the one refused.
// Any other refusal is final. Every attempt carries the emit's one
// Idempotency-Key, so the gateway knows each for the same emit. A failure is
// reported on the error stream as it is returned; an emit its caller abandoned
// reports nothing.
func (s *transportShared) emit(ctx context.Context, body []byte) (int, bool, error) {
	key := uuid.NewString()
	token := s.token.Value()
	renewed := false
	for {
		sent := token
		answer, err := RetryWithBackoff(ctx, s.timing.EmitRetry, s.random,
			func(ctx context.Context) (emitted, error) { return s.emitOnce(ctx, sent, key, body) },
			func(err error) bool {
				var refused *TransportError
				if !errors.As(err, &refused) || refused.Code == api.TransportErrorCodeUnauthorized {
					return false
				}
				status, ok := refused.Status()
				if !ok {
					return true
				}
				method := RouteEmitOnBus.Method
				return RetryRuleBoot.Retryable(RetryFacts{Status: &status, Method: &method})
			},
			func(err error) (time.Duration, bool) {
				var refused *TransportError
				if errors.As(err, &refused) {
					return refused.RetryAfter()
				}
				return 0, false
			})
		if err == nil {
			return answer.subscribers, answer.counted, nil
		}
		if ctx.Err() != nil {
			return 0, false, ctx.Err()
		}
		var refused *TransportError
		if errors.As(err, &refused) && refused.Code == api.TransportErrorCodeUnauthorized && !renewed {
			if fresh, ok := s.renewal(ctx, sent); ok {
				token, renewed = fresh, true
				continue
			}
		}
		if errors.As(err, &refused) {
			s.failures.Report(refused)
		}
		return 0, false, err
	}
}

// emitOnce is one attempt of an emit whose Idempotency-Key is key.
func (s *transportShared) emitOnce(ctx context.Context, token, key string, body []byte) (emitted, error) {
	attempt, cancel := context.WithTimeout(ctx, timing.EmitTimeout)
	defer cancel()
	request, err := http.NewRequestWithContext(attempt, RouteEmitOnBus.Method, s.baseURL+RouteEmitOnBus.Path, bytes.NewReader(body))
	if err != nil {
		return emitted{}, transportErrorWithoutResponse(fmt.Sprintf("%s cannot be asked: %v", RouteEmitOnBus.Path, err), api.TransportErrorCodeError)
	}
	request.Header.Set("Content-Type", routeEmitOnBusSends)
	request.Header.Set("Authorization", "Bearer "+token)
	request.Header.Set(RequestHeaderIdempotencyKey, key)
	carryTrace(ctx, request.Header)
	once.Request(request)
	response, err := s.http.Do(request)
	if err != nil {
		if ctx.Err() != nil {
			return emitted{}, ctx.Err()
		}
		return emitted{}, transportErrorWithoutResponse(fmt.Sprintf("%s got no answer: %v", RouteEmitOnBus.Path, err), api.TransportErrorCodeUnavailable)
	}
	defer response.Body.Close()
	answered, readErr := io.ReadAll(response.Body)
	if response.StatusCode < 200 || response.StatusCode > 299 {
		wait, hasWait := RetryAfter(response.Header.Get(ResponseHeaderRetryAfter))
		detail := string(answered)
		if len(detail) > 500 {
			detail = detail[:500]
		}
		message := fmt.Sprintf("%s %d", RouteEmitOnBus.Path, response.StatusCode)
		if detail != "" {
			message = fmt.Sprintf("%s %d: %s", RouteEmitOnBus.Path, response.StatusCode, detail)
		}
		return emitted{}, refusal(message, response.StatusCode, wait, hasWait, answered)
	}
	// No count is reported as no count, never as a zero: an absent
	// `subscribers` is the gateway saying it could not count, and a body that
	// is no BusEmitAccepted, as the table holds it, says nothing at all.
	if readErr != nil {
		return emitted{}, nil
	}
	accepted, read := required.ReadAs[api.BusEmitAccepted](answered)
	if !read || accepted.Subscribers == nil {
		return emitted{}, nil
	}
	return emitted{subscribers: *accepted.Subscribers, counted: true}, nil
}
