package xynolog

// Job.Claim: a worker's claims and the jobs it comes to hold.
//
// The rules are contract/WORKER-CONTRACT.md's, and the worker conformance
// suite holds them on the wire. These are the same rules over a transport the
// test answers by hand: the stand-in dispatcher below answers each job:claim
// with what a test offered, refused, or with nothing pending, and the
// stand-in record answers each commit. Two tables are run here too: whether a
// job matches a filter, and whether a failed job is retried.

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"iter"
	"maps"
	"reflect"
	"slices"
	"strings"
	"sync"
	"testing"
	"testing/synctest"
	"time"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/internal/sampling"
	"github.com/xynolog/sdk/go/internal/timing"
	"github.com/xynolog/sdk/go/internal/wiretrace"
	"github.com/xynolog/sdk/go/protocoldata"
)

// workerWire is a transport a test answers by hand: every request goes to
// answer, and every other emit is kept, in order.
type workerWire struct {
	hub    *FrameHub
	router *ReplyRouter
	state  *Variable[api.ConnectionState]
	// channels is what its stream names; nil names every channel.
	channels []bus.Channel
	// answer is what a request is answered with: the reply's payload, whether
	// it is the failure, and whether any reply comes at all.
	answer func(request bus.Channel, payload map[string]any) (reply string, refused, answered bool)
	// replyTrace is the trace every reply arrives in.
	replyTrace *api.TraceCarrier

	mu    sync.Mutex
	said  []sentFrame
	asked []sentFrame
	// sentIn is the trace each emit was sent in, in order: nil for none.
	sentIn []tracedFrame
	once   sync.Once
}

// tracedFrame is one emit, and the trace it was sent in.
type tracedFrame struct {
	sentFrame
	trace *api.TraceCarrier
}

// sentFrame is one emit, as the wire carried it.
type sentFrame struct {
	channel bus.Channel
	payload string
}

var _ Transport = (*workerWire)(nil)

func newWorkerWire() *workerWire {
	router := NewReplyRouter()
	return &workerWire{hub: NewFrameHub(router), router: router, state: NewVariable(api.ConnectionStateOpen)}
}

func (w *workerWire) BaseURL() string { return "http://worker.test" }

func (w *workerWire) Emit(ctx context.Context, channel bus.Channel, payload map[string]any, envelope api.Envelope) (int, bool, error) {
	encoded, err := json.Marshal(payload)
	if err != nil {
		return 0, false, err
	}
	w.mu.Lock()
	sent := sentFrame{channel, string(encoded)}
	w.sentIn = append(w.sentIn, tracedFrame{sent, wiretrace.Active(ctx)})
	if envelope.CorrelationId == nil {
		w.said = append(w.said, sent)
	} else {
		w.asked = append(w.asked, sent)
	}
	w.mu.Unlock()
	replies, isRequest := bus.Operations[channel]
	if envelope.CorrelationId == nil || !isRequest {
		return 0, false, nil
	}
	reply, refused, answered := w.answer(channel, payload)
	if !answered {
		return 0, false, nil
	}
	frame := Frame{Channel: replies.Result, Envelope: api.Envelope{CorrelationId: envelope.CorrelationId}, Payload: json.RawMessage(reply), Trace: w.replyTrace}
	if refused {
		frame.Channel = replies.Failure
	}
	w.hub.Deliver(frame)
	return 0, false, nil
}

func (w *workerWire) Frames(ctx context.Context, channels ...bus.Channel) (iter.Seq2[Frame, error], error) {
	return w.hub.Frames(ctx, channels...), nil
}

func (w *workerWire) IsSubscribed(channel bus.Channel) bool {
	return w.channels == nil || slices.Contains(w.channels, channel)
}

func (w *workerWire) SubscribeToResource(api.ResourceId) (release func()) { return func() {} }

func (w *workerWire) TrackReply(correlationID string, channels ...bus.Channel) *PendingReply {
	return w.router.Track(correlationID, channels)
}

func (w *workerWire) State() Watched[api.ConnectionState] { return w.state }

func (w *workerWire) BridgeInto(sink FrameSink) { w.hub.Bridge(sink) }

func (w *workerWire) Failures(func(*TransportError)) (stop func()) { return func() {} }

func (w *workerWire) Close() {
	w.once.Do(func() {
		w.state.Set(api.ConnectionStateClosed)
		w.router.Close()
		w.hub.Close()
	})
}

// relay is a broadcast the gateway relays to this worker.
func (w *workerWire) relay(channel bus.Channel, payload string) {
	w.hub.Deliver(Frame{Channel: channel, Payload: json.RawMessage(payload)})
}

// refuse is a broadcast on channel the gateway relays to this worker, which
// its transport refuses: its payload is no object.
func (w *workerWire) refuse(channel bus.Channel) {
	w.hub.DeliverRefusal(&api.FrameRefusal{Channel: string(channel), Member: "payload", Reason: api.FrameRefusalReasonMalformed, Payload: json.RawMessage(`"job-8"`)})
}

// sent is the payload of every emit on channel so far, in order.
func (w *workerWire) sent(channel bus.Channel) []string {
	w.mu.Lock()
	defer w.mu.Unlock()
	var payloads []string
	for _, frame := range slices.Concat(w.asked, w.said) {
		if frame.channel == channel {
			payloads = append(payloads, frame.payload)
		}
	}
	return payloads
}

// tracedFrames is every emit so far and the trace it was sent in, in order.
func (w *workerWire) tracedFrames() []tracedFrame {
	w.mu.Lock()
	defer w.mu.Unlock()
	return slices.Clone(w.sentIn)
}

// lifecycle is everything said that is no request, in order.
func (w *workerWire) lifecycle() []sentFrame {
	w.mu.Lock()
	defer w.mu.Unlock()
	return slices.Clone(w.said)
}

// committed is what becomes of one mark:commit: its reply's payload and
// whether that is the failure, or lost, when no reply comes.
type committed struct {
	reply         string
	refused, lost bool
}

var (
	acknowledged = committed{reply: `{"response": {"persisted": 1, "annotationIds": ["ann-1"]}}`}
	lost         = committed{lost: true}
	// unreadable is a mark:commit-ok that is none: it lacks what it must hold.
	unreadable = committed{reply: `{"response": {}}`}
)

// refusedAs is a mark:commit-failed under code; one under no code for "".
func refusedAs(code api.CommandErrorCode) committed {
	if code == "" {
		return committed{reply: `{"message": "the record could not append"}`, refused: true}
	}
	return committed{reply: fmt.Sprintf(`{"message": "refused", "code": %q}`, code), refused: true}
}

// claimWorld is a client, a stand-in dispatcher that answers its claims, and
// a stand-in record that answers its commits. The record acknowledges every
// commit, unless a test has it do otherwise.
type claimWorld struct {
	wire   *workerWire
	client *Client

	mu       sync.Mutex
	offered  []string
	refusals []string
	// commits is what becomes of the next commits, in order. One after them is
	// acknowledged.
	commits []committed
	// claimTurns, when a test makes it, holds each claim in flight until
	// the test gives it a turn, or closes it.
	claimTurns chan struct{}
}

func newClaimWorld(t *testing.T) *claimWorld {
	t.Helper()
	w := &claimWorld{wire: newWorkerWire()}
	w.wire.answer = w.answer
	w.client = NewClient(ClientConfig{Transport: w.wire, Timing: DefaultClientTiming()})
	t.Cleanup(func() {
		w.client.Close()
		w.wire.Close()
	})
	return w
}

func (w *claimWorld) offer(jobs ...string) {
	w.mu.Lock()
	defer w.mu.Unlock()
	w.offered = append(w.offered, jobs...)
}

func (w *claimWorld) answer(request bus.Channel, payload map[string]any) (string, bool, bool) {
	if request == bus.JobClaim.Request().Channel() && w.claimTurns != nil {
		<-w.claimTurns
	}
	w.mu.Lock()
	defer w.mu.Unlock()
	switch request {
	case bus.JobClaim.Request().Channel():
		if len(w.refusals) > 0 {
			refusal := w.refusals[0]
			w.refusals = w.refusals[1:]
			return refusal, true, true
		}
		if len(w.offered) == 0 {
			return `{"message": "No pending job matches", "code": "none-pending"}`, true, true
		}
		job := w.offered[0]
		w.offered = w.offered[1:]
		return `{"response": ` + job + `}`, false, true
	case bus.MarkCommit.Request().Channel():
		next := acknowledged
		if len(w.commits) > 0 {
			next, w.commits = w.commits[0], w.commits[1:]
		}
		return next.reply, next.refused, !next.lost
	}
	return `{"message": "nothing is scripted to answer this"}`, true, true
}

// running is a running job as the dispatcher returns one from a claim, its
// metadata and params given as JSON members to add.
func running(jobID, jobType, metadata, params string) string {
	if metadata != "" {
		metadata = ", " + metadata
	}
	if params != "" {
		params = ", " + params
	}
	return `{"status": "running", "metadata": {"id": "` + jobID + `", "type": "` + jobType + `", "userId": "did:web:kb.example:users:u",
		"created": "2026-01-01T00:00:00.000Z", "revision": 2, "retryCount": 0, "maxRetries": 1` + metadata + `},
		"params": {"resourceId": "res-1"` + params + `}, "startedAt": "2026-01-01T00:00:01.000Z", "progress": {}}`
}

// highlighting is a highlighting job's params, as running adds them.
const highlighting = `"motivation": "highlighting"`

// tagging is a tagging job's params, as the caller sent them.
const tagging = `"motivation": "tagging", "schemaId": "legal-irac", "categories": ["Issue"]`

// generation is a yield job's params: what it makes, and the gathered context it is made from.
func generation(gathered string) string {
	return `"yields": "resource", "title": "A summary", "storageUri": "file://summary.md", "context": ` + gathered
}

// queuedOf is an announcement of a mark job of motivation. It states less
// than the spec has a job state, on purpose: an announcement is compared with
// a claim as it came.
func queuedOf(motivation string) string {
	return `{"jobId": "job-announced", "jobType": "mark", "resourceId": "res-9", "userId": "did:web:kb.example:users:u", "params": {"motivation": "` + motivation + `"}}`
}

func annotationJSON(id string) string {
	return `{"@context": "http://www.w3.org/ns/anno.jsonld", "type": "Annotation", "id": "` + id + `", "motivation": "highlighting",
		"target": {"source": "res-1", "selector": {"type": "TextQuoteSelector", "exact": "the words of ` + id + `"}}, "created": "2026-01-01T00:00:00.000Z"}`
}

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

// claiming is a claim of the jobs text's filters accept, its waits the
// client's.
func claiming(t *testing.T, text string) api.ClaimOptions {
	return api.ClaimOptions{Accepts: readJSON[[]api.JobFilter](t, text)}
}

const everything = `[{"jobType": "mark", "params": {"motivation": "highlighting"}}, {"jobType": "mark", "params": {"motivation": "commenting"}},
	{"jobType": "mark", "params": {"motivation": "assessing"}}, {"jobType": "mark", "params": {"motivation": "linking"}},
	{"jobType": "mark", "params": {"motivation": "tagging"}}, {"jobType": "yield"}]`

// handed is the claims, pulled one at a time.
type handed struct {
	next func() (HeldJob, error, bool)
	stop func()
}

func pulling(t *testing.T, claims *Claims) *handed {
	next, stop := iter.Pull2(claims.All())
	t.Cleanup(stop)
	return &handed{next, stop}
}

type pulled struct {
	job HeldJob
	err error
	ok  bool
}

// asking pulls the next of the claims, and came is what they hand out. The
// first pull begins claiming.
func (h *handed) asking() (came <-chan pulled) {
	pulling := make(chan pulled, 1)
	go func() {
		job, err, ok := h.next()
		pulling <- pulled{job, err, ok}
	}()
	return pulling
}

// take is what the claims hand out next, within two seconds.
func (h *handed) take(t *testing.T) pulled {
	t.Helper()
	return cameWithin(t, h.asking())
}

// cameWithin is what came, within two seconds.
func cameWithin(t *testing.T, came <-chan pulled) pulled {
	t.Helper()
	select {
	case one := <-came:
		return one
	case <-time.After(2 * time.Second):
		t.Fatal("nothing was handed out")
		return pulled{}
	}
}

// held is the job the claims hand out next.
func (h *handed) held(t *testing.T) HeldJob {
	t.Helper()
	one := h.take(t)
	if !one.ok || one.err != nil {
		t.Fatalf("a job was not handed out: ended %v, refused %v", !one.ok, one.err)
	}
	return one.job
}

// eventually waits, two seconds at most, for seen.
func eventually(t *testing.T, what string, seen func() bool) {
	t.Helper()
	for range 400 {
		if seen() {
			return
		}
		time.Sleep(5 * time.Millisecond)
	}
	t.Fatalf("%s did not happen", what)
}

// settledFor is long enough for what a test waits not to happen. In a
// synctest bubble it ends once every goroutine of the bubble is blocked.
func settledFor() { time.Sleep(50 * time.Millisecond) }

func finish(t *testing.T, job HeldJob) {
	t.Helper()
	mark, ok := job.(*HeldMarkJob)
	if !ok {
		t.Fatalf("%T is no mark job", job)
	}
	if err := mark.Complete(context.Background(), readJSON[api.MarkJobResult](t, `{"found": 0, "persisted": 0}`), nil); err != nil {
		t.Fatal(err)
	}
}

// JobMatchesFilter is asked of a filter and a job as the wire carries them,
// decoded JSON: each case's, written as JSON and read back.
func TestWhetherAJobMatchesAFilterIsTheTablesAnswer(t *testing.T) {
	cases := protocoldata.LoadJobsFilterCases(protocolroot.Root).Cases
	if len(cases) == 0 {
		t.Fatal("the table has no case")
	}
	asked := map[bool]bool{}
	for _, c := range cases {
		job, err := json.Marshal(c.Job)
		if err != nil {
			t.Fatal(err)
		}
		if got := JobMatchesFilter(readJSON[any](t, string(c.Filter)), readJSON[any](t, string(job))); got != c.Matches {
			t.Errorf("%s: matched %v", c.Why, got)
		}
		asked[c.Matches] = true
	}
	if len(asked) != 2 {
		t.Error("the table asks both ways")
	}
}

func TestWhetherAFailedJobIsRetriedIsTheTablesAnswer(t *testing.T) {
	cases := protocoldata.LoadJobsRetryCases(protocolroot.Root).Cases
	if len(cases) == 0 {
		t.Fatal("the table has no case")
	}
	for _, c := range cases {
		var class *api.FailureClass
		if c.FailureClass != nil {
			stated := api.FailureClass(*c.FailureClass)
			class = &stated
		}
		if got := WillRetryAfter(c.RetryCount, c.MaxRetries, class); got != c.Retries {
			t.Errorf("%s: retried %v", c.Why, got)
		}
	}
}

// Every class of failure the spec names has its answer here, and nothing the
// spec does not name does.
func TestEveryFailureClassTheSpecNamesIsAnswered(t *testing.T) {
	var answered []string
	for class := range retriedClasses {
		answered = append(answered, string(class))
	}
	slices.Sort(answered)
	var stated struct {
		Enum []string `json:"enum"`
	}
	if err := json.Unmarshal(protocoldata.LoadSchema(protocolroot.Root, "https://xynolog.org/protocol/FailureClass.json"), &stated); err != nil {
		t.Fatal(err)
	}
	if !slices.Equal(slices.Sorted(slices.Values(stated.Enum)), answered) {
		t.Errorf("the spec names %v, and this SDK answers %v", stated.Enum, answered)
	}
}

func TestClaimsNothingUntilRangedThenHoldsTheJobAsTheRecordStatesIt(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newClaimWorld(t)
		cursor := `{"next": 1200, "size": 800, "found": 4, "emitted": 3, "errors": 0}`
		w.offer(running("job-1", "mark", `"retryCount": 1, "maxRetries": 3, "completedUnits": ["Person"], "unitCursors": {"Place": `+cursor+`}`,
			`"motivation": "highlighting", "density": 3`))
		claims := w.client.Job.Claim(claiming(t, `[{"jobType": "mark", "params": {"motivation": "highlighting"}}]`))
		defer claims.Close()
		settledFor()
		if sent := w.wire.sent(bus.JobClaim.Request().Channel()); len(sent) != 0 {
			t.Fatalf("claimed before the claims were ranged over: %v", sent)
		}
		job := pulling(t, claims).held(t)
		sent := w.wire.sent(bus.JobClaim.Request().Channel())
		if len(sent) != 1 || !sameJSON(t, sent[0], `{"accepts": [{"jobType": "mark", "params": {"motivation": "highlighting"}}]}`) {
			t.Fatalf("the claim sent %v", sent)
		}
		if job.JobId().String() != "job-1" || job.JobType() != api.JobTypeMark || job.ResourceId().String() != "res-1" {
			t.Errorf("held %s, a %s job of %s", job.JobId(), job.JobType(), job.ResourceId())
		}
		if job.RetryCount() != 1 || job.MaxRetries() != 3 || job.Attempt() != 2 {
			t.Errorf("retries %d of %d, attempt %d", job.RetryCount(), job.MaxRetries(), job.Attempt())
		}
		if !slices.Equal(job.CompletedUnits(), []string{"Person"}) || job.UnitCursors()["Place"].Next != 1200 {
			t.Errorf("resumes from %v and %v", job.CompletedUnits(), job.UnitCursors())
		}
		if !job.AnnotationId().IsZero() || job.Cancelled().Value() || job.Settled() {
			t.Errorf("anchored to %q, cancelled %v, settled %v", job.AnnotationId(), job.Cancelled().Value(), job.Settled())
		}
		finish(t, job)
	})
}

func TestClaimsAgainWhenAJobIsSettledAndAnAnnouncementWhileOneIsHeldIsIgnored(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newClaimWorld(t)
		w.offer(running("job-1", "mark", "", highlighting), running("job-2", "mark", "", highlighting), running("job-3", "mark", "", highlighting))
		claims := w.client.Job.Claim(claiming(t, everything))
		defer claims.Close()
		pull := pulling(t, claims)
		claimsSent := func() int { return len(w.wire.sent(bus.JobClaim.Request().Channel())) }
		first := pull.held(t)
		w.wire.relay(bus.JobQueued.Channel(), queuedOf("highlighting"))
		settledFor()
		if claimsSent() != 1 {
			t.Fatalf("%d claims while holding a job", claimsSent())
		}
		finish(t, first)
		second := pull.held(t)
		if claimsSent() != 2 || second.JobId().String() != "job-2" {
			t.Fatalf("%d claims, holding %s", claimsSent(), second.JobId())
		}
		if err := second.Fail(context.Background(), "kaboom", api.JobFailure{}, nil); err != nil {
			t.Fatal(err)
		}
		third := pull.held(t)
		if err := third.Cancel(context.Background(), api.JobReached{}); err != nil {
			t.Fatal(err)
		}
		eventually(t, "the settle asks, and is told nothing is pending", func() bool { return claimsSent() == 4 })
	})
}

func TestAMatchingAnnouncementClaimsAndOneThatMatchesNoFilterDoesNot(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newClaimWorld(t)
		claims := w.client.Job.Claim(claiming(t, `[{"jobType": "mark", "params": {"motivation": "tagging"}}]`))
		defer claims.Close()
		claimsSent := func() int { return len(w.wire.sent(bus.JobClaim.Request().Channel())) }
		pull := pulling(t, claims)
		reading := make(chan HeldJob, 1)
		go func() {
			job, _, _ := pull.next()
			reading <- job
		}()
		eventually(t, "the first claim, answered with nothing pending", func() bool { return claimsSent() == 1 })
		w.wire.relay(bus.JobQueued.Channel(), queuedOf("highlighting"))
		settledFor()
		if claimsSent() != 1 {
			t.Fatal("a round trip for a job this worker does not take")
		}
		w.offer(running("job-1", "mark", "", tagging))
		w.wire.relay(bus.JobQueued.Channel(), queuedOf("tagging"))
		select {
		case job := <-reading:
			finish(t, job)
		case <-time.After(2 * time.Second):
			t.Fatal("the matching announcement claimed nothing")
		}
		eventually(t, "the settle asks", func() bool { return claimsSent() == 3 })
	})
}

// An announcement its transport refused was received all the same, and is
// stamped; no filter can be compared with what cannot be read, so it wakes
// an idle worker as a matching one would.
func TestARefusedAnnouncementIsStampedAndClaimsForAnIdleWorker(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newClaimWorld(t)
		claims := w.client.Job.Claim(claiming(t, `[{"jobType": "mark", "params": {"motivation": "tagging"}}]`))
		defer claims.Close()
		claimsSent := func() int { return len(w.wire.sent(bus.JobClaim.Request().Channel())) }
		came := pulling(t, claims).asking()
		eventually(t, "the first claim, answered with nothing pending", func() bool { return claimsSent() == 1 })
		if stamped := claims.Vitals().LastQueuedEventAt; stamped != nil {
			t.Fatalf("stamped %s before any announcement", *stamped)
		}
		w.offer(running("job-1", "mark", "", tagging))
		w.wire.refuse(bus.JobQueued.Channel())
		one := cameWithin(t, came)
		if !one.ok || one.err != nil {
			t.Fatalf("the refused announcement claimed nothing: ended %v, refused %v", !one.ok, one.err)
		}
		if claims.Vitals().LastQueuedEventAt == nil {
			t.Error("the refused announcement was not stamped")
		}
		finish(t, one.job)
	})
}

// A refused announcement that arrives while a claim is in flight is owed
// exactly one more claim, and one that arrives while a job is held is
// ignored: the settle claims.
func TestARefusedAnnouncementClaimsOnceMoreAfterAClaimInFlightAndNotWhileAJobIsHeld(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newClaimWorld(t)
		turns := make(chan struct{})
		w.claimTurns = turns
		claims := w.client.Job.Claim(claiming(t, everything))
		defer claims.Close()
		// Before the claims close: what is in flight is answered.
		defer close(turns)
		claimsSent := func() int { return len(w.wire.sent(bus.JobClaim.Request().Channel())) }
		came := pulling(t, claims).asking()
		eventually(t, "the first claim", func() bool { return claimsSent() == 1 })
		w.wire.refuse(bus.JobQueued.Channel())
		settledFor()
		if claimsSent() != 1 {
			t.Fatalf("%d claims while one was in flight", claimsSent())
		}
		turns <- struct{}{}
		eventually(t, "the claim the refused announcement is owed", func() bool { return claimsSent() == 2 })
		turns <- struct{}{}
		settledFor()
		if claimsSent() != 2 {
			t.Fatalf("%d claims, and one more was owed", claimsSent())
		}
		w.offer(running("job-1", "mark", "", highlighting))
		w.wire.refuse(bus.JobQueued.Channel())
		eventually(t, "the claim of an idle worker", func() bool { return claimsSent() == 3 })
		turns <- struct{}{}
		if one := cameWithin(t, came); !one.ok || one.err != nil {
			t.Fatalf("a job was not handed out: ended %v, refused %v", !one.ok, one.err)
		}
		w.wire.refuse(bus.JobQueued.Channel())
		settledFor()
		if claimsSent() != 3 {
			t.Fatalf("%d claims while holding a job", claimsSent())
		}
	})
}

func TestClaimsWhenTheStreamOpensAndWhenItOpensAgain(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newClaimWorld(t)
		w.wire.state.Set(api.ConnectionStateConnecting)
		claims := w.client.Job.Claim(claiming(t, everything))
		defer claims.Close()
		claimsSent := func() int { return len(w.wire.sent(bus.JobClaim.Request().Channel())) }
		go func() {
			for range claims.All() {
			}
		}()
		settledFor()
		if claimsSent() != 0 {
			t.Fatal("a claim on a closed stream would only be refused here")
		}
		w.wire.state.Set(api.ConnectionStateOpen)
		eventually(t, "the stream opening asks", func() bool { return claimsSent() == 1 })
		w.wire.state.Set(api.ConnectionStateReconnecting)
		settledFor()
		if claimsSent() != 1 {
			t.Fatal("losing the stream claimed")
		}
		w.wire.state.Set(api.ConnectionStateOpen)
		eventually(t, "regaining it asks", func() bool { return claimsSent() == 2 })
	})
}

func TestARefusalIsHandedOutWithItsCodeAndAReplyThatNamesNoJobIsRefusedHere(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newClaimWorld(t)
		w.refusals = append(w.refusals, `{"message": "the caller is not a worker for this knowledge base", "code": "unauthorized"}`)
		claims := w.client.Job.Claim(claiming(t, everything))
		defer claims.Close()
		pull := pulling(t, claims)
		var refused *api.ClaimRefusal
		if one := pull.take(t); !errors.As(one.err, &refused) || refused.Code == nil || *refused.Code != api.BusRequestErrorCodeUnauthorized ||
			refused.Message != "the caller is not a worker for this knowledge base" {
			t.Fatalf("handed out %+v", one)
		}
		settledFor()
		if sent := w.wire.sent(bus.JobClaim.Request().Channel()); len(sent) != 1 {
			t.Fatalf("it asked again by itself: %d claims", len(sent))
		}
		// WORKER-CONTRACT C9: a worker must not run what it cannot read, and goes on claiming.
		w.offer(`{"status": "running"}`)
		w.wire.relay(bus.JobQueued.Channel(), queuedOf("highlighting"))
		if one := pull.take(t); !errors.As(one.err, &refused) || refused.Code != nil {
			t.Fatalf("a reply that names no job was handed out as %+v", one)
		}
		w.offer(running("job-1", "mark", "", highlighting))
		w.wire.relay(bus.JobQueued.Channel(), queuedOf("highlighting"))
		finish(t, pull.held(t))
	})
}

func TestAStreamThatDoesNotNameWhatClaimingReadsCannotCarryAWorkersClaims(t *testing.T) {
	w := newClaimWorld(t)
	// A worker on such a stream would claim once and never be woken, with nothing to show for it.
	w.wire.channels = []bus.Channel{"job:claimed", "job:claim-failed"}
	claims := w.client.Job.Claim(claiming(t, everything))
	defer claims.Close()
	one := pulling(t, claims).take(t)
	var refused *BusRequestError
	if !errors.As(one.err, &refused) || refused.Code != api.BusRequestErrorCodeUnsubscribed {
		t.Fatalf("handed out %+v", one)
	}
	if sent := w.wire.sent(bus.JobClaim.Request().Channel()); len(sent) != 0 {
		t.Fatalf("it claimed: %v", sent)
	}
}

func TestAHeldJobSaysItsWholeLifecycleItself(t *testing.T) {
	w := newClaimWorld(t)
	w.offer(running("job-1", "mark", `"retryCount": 1`, highlighting))
	cursor := `{"next": 1200, "size": 800, "found": 4, "emitted": 3, "errors": 0}`
	claims := w.client.Job.Claim(claiming(t, everything))
	job, ok := pulling(t, claims).held(t).(*HeldMarkJob)
	if !ok {
		t.Fatal("a mark job is held as a *HeldMarkJob")
	}
	ctx := context.Background()
	if err := job.Start(ctx, nil); err != nil {
		t.Fatal(err)
	}
	if err := job.Progress(ctx, api.JobProgress{Percentage: 40}); err != nil {
		t.Fatal(err)
	}
	if err := job.Checkpoint(ctx, api.JobCheckpoint{CompletedUnits: []string{"Person"}, UnitCursors: &map[string]api.UnitCursor{"Place": readJSON[api.UnitCursor](t, cursor)}}); err != nil {
		t.Fatal(err)
	}
	if err := job.Commit(ctx, job.ResourceId(), []api.Annotation{readJSON[api.Annotation](t, annotationJSON("ann-1"))}, nil); err != nil {
		t.Fatal(err)
	}
	if err := job.Complete(ctx, readJSON[api.MarkJobResult](t, `{"found": 9, "persisted": 7}`), nil); err != nil {
		t.Fatal(err)
	}
	if err := job.Fail(ctx, "too late", api.JobFailure{}, nil); err == nil {
		t.Fatal("a settled job settled again")
	}
	claims.Close()
	identity := `"resourceId": "res-1", "jobId": "job-1", "jobType": "mark", "attempt": 2`
	want := []sentFrame{
		{"job:start", `{` + identity + `}`},
		{"job:report-progress", `{` + identity + `, "percentage": 40, "progress": {"percentage": 40}}`},
		{"job:checkpoint", `{"jobId": "job-1", "completedUnits": ["Person"], "unitCursors": {"Place": ` + cursor + `}}`},
		{"job:complete", `{` + identity + `, "result": {"found": 9, "persisted": 7}}`},
	}
	said := w.wire.lifecycle()
	if len(said) != len(want) {
		t.Fatalf("said %v", said)
	}
	for i := range want {
		if said[i].channel != want[i].channel || !sameJSON(t, said[i].payload, want[i].payload) {
			t.Errorf("said %s %s, not %s %s", said[i].channel, said[i].payload, want[i].channel, want[i].payload)
		}
	}
}

// WORKER-CONTRACT L9: a message carries the instrument its own call was given,
// an empty list too, and no other message of the job carries one.
func TestAMessageOfAHeldJobCarriesTheInstrumentOfItsOwnCallAlone(t *testing.T) {
	ctx := context.Background()
	// act is a call of a held job, and the channel of the message it sends.
	type act struct {
		channel bus.Channel
		do      func(job HeldJob, instrument *[]api.Instrument) error
	}
	start := act{bus.JobStart.Channel(), func(job HeldJob, instrument *[]api.Instrument) error { return job.Start(ctx, instrument) }}
	commit := act{bus.MarkCommit.Request().Channel(), func(job HeldJob, instrument *[]api.Instrument) error {
		return job.Commit(ctx, job.ResourceId(), []api.Annotation{readJSON[api.Annotation](t, annotationJSON("ann-1"))}, instrument)
	}}
	completeMark := act{bus.JobComplete.Channel(), func(job HeldJob, instrument *[]api.Instrument) error {
		return job.(*HeldMarkJob).Complete(ctx, readJSON[api.MarkJobResult](t, `{"found": 1, "persisted": 1}`), instrument)
	}}
	completeYield := act{bus.JobComplete.Channel(), func(job HeldJob, instrument *[]api.Instrument) error {
		return job.(*HeldYieldJob).Complete(ctx, readJSON[api.YieldJobResult](t, `{"resourceId": "res-1", "resourceName": "Ouranos", "truncated": false, "citations": 0, "citationsDropped": 0}`), instrument)
	}}
	fail := act{bus.JobFail.Channel(), func(job HeldJob, instrument *[]api.Instrument) error {
		return job.Fail(ctx, "kaboom", api.JobFailure{}, instrument)
	}}
	marking := running("job-1", "mark", "", highlighting)
	yielding := running("job-1", "yield", "", generation(`{"focus": {"kind": "resource", "resource": {"@context": "https://schema.org", "@id": "res-1", "name": "A resource", "representations": []}},
		"graph": {"nodes": [], "edges": []}, "metadata": {}}`))
	for _, life := range []struct {
		name, job string
		acts      []act
	}{
		{"a mark job completed", marking, []act{start, commit, commit, completeMark}},
		{"a mark job failed", marking, []act{start, commit, fail}},
		{"a yield job completed", yielding, []act{start, completeYield}},
	} {
		for given := range life.acts {
			for _, stated := range []string{`[{"name": "gemma3:27b", "provider": "ollama", "settings": {"temperature": 0.2}}, {"name": "notes-app", "version": "3.1"}]`, `[]`} {
				t.Run(fmt.Sprintf("%s, its call %d given %s", life.name, given+1, stated), func(t *testing.T) {
					w := newClaimWorld(t)
					w.offer(life.job)
					claims := w.client.Job.Claim(claiming(t, everything))
					defer claims.Close()
					job := pulling(t, claims).held(t)
					for at, act := range life.acts {
						var instrument *[]api.Instrument
						if at == given {
							instrument = new(readJSON[[]api.Instrument](t, stated))
						}
						if err := act.do(job, instrument); err != nil {
							t.Fatal(err)
						}
					}
					var sent []sentFrame
					for _, frame := range w.wire.tracedFrames() {
						if frame.channel != bus.JobClaim.Request().Channel() {
							sent = append(sent, frame.sentFrame)
						}
					}
					if len(sent) != len(life.acts) {
						t.Fatalf("sent %v", sent)
					}
					for at, act := range life.acts {
						carried, carries := readJSON[map[string]json.RawMessage](t, sent[at].payload)["instrument"]
						if sent[at].channel != act.channel || carries != (at == given) || carries && !sameJSON(t, string(carried), stated) {
							t.Errorf("call %d sent %s %s", at+1, sent[at].channel, sent[at].payload)
						}
					}
				})
			}
		}
	}
}

func TestAYieldJobFocusedOnAnAnnotationIsAnchoredToItAndSaysSo(t *testing.T) {
	w := newClaimWorld(t)
	w.offer(running("job-1", "yield", `"maxRetries": 0`, generation(`{"focus": {"kind": "annotation", "annotation": `+annotationJSON("ann-7")+`,
		"sourceResource": {"@context": "https://schema.org", "@id": "res-1", "name": "A resource", "representations": []}},
		"graph": {"nodes": [], "edges": []}, "metadata": {}}`)))
	claims := w.client.Job.Claim(claiming(t, everything))
	defer claims.Close()
	job, ok := pulling(t, claims).held(t).(*HeldYieldJob)
	if !ok {
		t.Fatal("a yield job is held as a *HeldYieldJob")
	}
	if job.AnnotationId().String() != "ann-7" {
		t.Fatalf("anchored to %q", job.AnnotationId())
	}
	ctx := context.Background()
	if err := job.Start(ctx, nil); err != nil {
		t.Fatal(err)
	}
	if err := job.Start(ctx, nil); err == nil {
		t.Fatal("job:start was said twice")
	}
	if err := job.Progress(ctx, api.JobProgress{Percentage: 5}); err != nil {
		t.Fatal(err)
	}
	if err := job.Complete(ctx, readJSON[api.YieldJobResult](t, `{"resourceId": "res-1", "resourceName": "Ouranos", "truncated": false, "citations": 0, "citationsDropped": 0}`), nil); err != nil {
		t.Fatal(err)
	}
	identity := `"resourceId": "res-1", "jobId": "job-1", "jobType": "yield", "attempt": 1, "annotationId": "ann-7"`
	said := w.wire.lifecycle()
	// What it yields is said once, as it starts.
	if len(said) != 3 || !sameJSON(t, said[0].payload, `{`+identity+`, "yields": "resource"}`) ||
		!sameJSON(t, said[1].payload, `{`+identity+`, "percentage": 5, "progress": {"percentage": 5, "annotationId": "ann-7"}}`) ||
		!sameJSON(t, said[2].payload, `{`+identity+`, "result": {"resourceId": "res-1", "resourceName": "Ouranos", "truncated": false, "citations": 0, "citationsDropped": 0}}`) {
		t.Fatalf("said %v", said)
	}
}

// A job for a text is a yield job: it is described as what it is, says at its
// start that it yields a text, and is anchored to no annotation.
func TestAJobForATextIsAYieldJobThatSaysWhatItYields(t *testing.T) {
	w := newClaimWorld(t)
	w.offer(running("job-1", "yield", `"maxRetries": 0`, `"yields": "anchored-text", "mediaType": "application/pdf"`))
	claims := w.client.Job.Claim(claiming(t, `[{"jobType": "yield", "params": {"yields": "anchored-text", "mediaType": "application/pdf"}}]`))
	defer claims.Close()
	job, ok := pulling(t, claims).held(t).(*HeldYieldJob)
	if !ok {
		t.Fatal("a job for a text is held as a *HeldYieldJob")
	}
	described, err := job.Description().Member()
	if err != nil {
		t.Fatal(err)
	}
	if want := (api.AnchoredTextJobParams{Yields: api.AnchoredTextJobParamsYieldsAnchoredText, MediaType: "application/pdf"}); !reflect.DeepEqual(described, want) {
		t.Fatalf("it is described as %+v, want %+v", described, want)
	}
	if !job.AnnotationId().IsZero() {
		t.Fatalf("anchored to %q", job.AnnotationId())
	}
	ctx := context.Background()
	if err := job.Start(ctx, nil); err != nil {
		t.Fatal(err)
	}
	result := `{"anchoredText": "added", "contentChecksum": "` + strings.Repeat("9f", 32) + `"}`
	if err := job.Complete(ctx, readJSON[api.YieldJobResult](t, result), nil); err != nil {
		t.Fatal(err)
	}
	identity := `"resourceId": "res-1", "jobId": "job-1", "jobType": "yield", "attempt": 1`
	said := w.wire.lifecycle()
	if len(said) != 2 || !sameJSON(t, said[0].payload, `{`+identity+`, "yields": "anchored-text"}`) ||
		!sameJSON(t, said[1].payload, `{`+identity+`, "result": `+result+`}`) {
		t.Fatalf("said %v", said)
	}
}

// WORKER-CONTRACT L1: an anchored job's failure names its annotation, as its
// start and its progress do (the worker suite's case anchored-job).
func TestAJobAnchoredToAnAnnotationNamesItWhenItFails(t *testing.T) {
	w := newClaimWorld(t)
	w.offer(running("job-1", "yield", `"maxRetries": 3`, generation(`{"focus": {"kind": "annotation", "annotation": `+annotationJSON("ann-7")+`,
		"sourceResource": {"@context": "https://schema.org", "@id": "res-1", "name": "A resource", "representations": []}},
		"graph": {"nodes": [], "edges": []}, "metadata": {}}`)))
	claims := w.client.Job.Claim(claiming(t, everything))
	defer claims.Close()
	job := pulling(t, claims).held(t)
	ctx := context.Background()
	if err := job.Start(ctx, nil); err != nil {
		t.Fatal(err)
	}
	transient := api.FailureClassTransient
	if err := job.Fail(ctx, "the model timed out", api.JobFailure{FailureClass: &transient}, nil); err != nil {
		t.Fatal(err)
	}
	said := w.wire.lifecycle()
	if len(said) != 2 || said[1].channel != bus.JobFail.Channel() ||
		!sameJSON(t, said[1].payload, `{"resourceId": "res-1", "jobId": "job-1", "jobType": "yield", "annotationId": "ann-7", "attempt": 1,
			"error": "the model timed out", "failureClass": "transient", "willRetry": true}`) {
		t.Fatalf("said %v", said)
	}
}

// WORKER-CONTRACT R3: a job whose params are not its job type's is failed at
// once, as deterministic, and never run; the worker goes on claiming. A null
// where the context allows none is a fault, not an absence.
func TestAJobWhoseParamsAreNotItsJobTypesIsFailedAtOnceAndNeverHandedOut(t *testing.T) {
	w := newClaimWorld(t)
	resource := `{"@context": "https://schema.org", "@id": "res-1", "name": "A resource", "representations": []}`
	w.offer(running("job-1", "yield", `"maxRetries": 3`, `"yields": "resource", "storageUri": "file://generated/one.md", "context": {"focus": {"kind": "resource", "resource": `+resource+`},
		"graph": {"nodes": [], "edges": []}, "metadata": {}}`),
		running("job-2", "mark", `"retryCount": 1, "maxRetries": 3`, `"motivation": "highlighting", "density": "many"`),
		running("job-3", "yield", "", generation(`{"focus": {"kind": "annotation", "annotation": `+annotationJSON("ann-7")+`, "sourceResource": `+resource+`},
		"graph": {"nodes": [], "edges": []}, "metadata": {}, "semanticContext": null}`)),
		running("job-4", "mark", "", highlighting))
	claims := w.client.Job.Claim(claiming(t, everything))
	defer claims.Close()
	job := pulling(t, claims).held(t)
	if job.JobId().String() != "job-4" {
		t.Fatalf("handed out %s", job.JobId())
	}
	if sent := w.wire.sent(bus.JobClaim.Request().Channel()); len(sent) != 4 {
		t.Fatalf("%d claims, and it goes on claiming after each", len(sent))
	}
	failed := func(id, jobType string, attempt int, fault string) sentFrame {
		return sentFrame{"job:fail", fmt.Sprintf(`{"resourceId": "res-1", "jobId": %q, "jobType": %q, "attempt": %d, "error": %q, "failureClass": "deterministic", "willRetry": false}`,
			id, jobType, attempt, fault)}
	}
	want := []sentFrame{
		failed("job-1", "yield", 1, "the params of a `yield` job are not `YieldJobParams`'s: it has no `title`"),
		failed("job-2", "mark", 2, "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed"),
		failed("job-3", "yield", 1, "the params of a `yield` job are not `YieldJobParams`'s: its `context.semanticContext` is malformed"),
	}
	said := w.wire.lifecycle()
	if len(said) != len(want) {
		t.Fatalf("said %v, and no job:start for any", said)
	}
	for i := range want {
		if said[i].channel != want[i].channel || !sameJSON(t, said[i].payload, want[i].payload) {
			t.Errorf("said %s %s, not %s %s", said[i].channel, said[i].payload, want[i].channel, want[i].payload)
		}
	}
	finish(t, job)
}

func TestAFailureSaysWhetherItWillBeRetriedAndACancelSaysOnlyWhatItsCommandNames(t *testing.T) {
	w := newClaimWorld(t)
	w.offer(running("job-1", "mark", `"retryCount": 0, "maxRetries": 1`, highlighting), running("job-2", "mark", `"retryCount": 1, "maxRetries": 1`, highlighting),
		running("job-3", "mark", "", highlighting))
	claims := w.client.Job.Claim(claiming(t, everything))
	pull := pulling(t, claims)
	ctx := context.Background()
	if err := pull.held(t).Fail(ctx, "the model timed out", api.JobFailure{CompletedUnits: &[]string{"Person"}}, nil); err != nil {
		t.Fatal(err)
	}
	if err := pull.held(t).Fail(ctx, "the model timed out", api.JobFailure{}, nil); err != nil {
		t.Fatal(err)
	}
	if err := pull.held(t).Cancel(ctx, api.JobReached{CompletedUnits: &[]string{"Person"}}); err != nil {
		t.Fatal(err)
	}
	claims.Close()
	base := `"resourceId": "res-1", "jobType": "mark"`
	failed := w.wire.sent(bus.JobFail.Channel())
	// A class the worker does not know is not stated.
	if len(failed) != 2 ||
		!sameJSON(t, failed[0], `{`+base+`, "jobId": "job-1", "attempt": 1, "error": "the model timed out", "completedUnits": ["Person"], "willRetry": true}`) ||
		!sameJSON(t, failed[1], `{`+base+`, "jobId": "job-2", "attempt": 2, "error": "the model timed out", "willRetry": false}`) {
		t.Fatalf("failed %v", failed)
	}
	if cancelled := w.wire.sent(bus.JobCancel.Channel()); len(cancelled) != 1 || !sameJSON(t, cancelled[0], `{`+base+`, "jobId": "job-3", "completedUnits": ["Person"]}`) {
		t.Fatalf("cancelled %v", cancelled)
	}
}

func TestACancellationThatNamesTheHeldJobIsSignalledAndAnyOtherIsNot(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newClaimWorld(t)
		w.offer(running("job-1", "mark", "", highlighting))
		claims := w.client.Job.Claim(claiming(t, everything))
		defer claims.Close()
		job := pulling(t, claims).held(t)
		w.wire.relay(bus.JobCancelRequested.Request().Channel(), `{"jobId": "job-7"}`)
		settledFor()
		if job.Cancelled().Value() {
			t.Fatal("a cancellation of another job was signalled")
		}
		w.wire.relay(bus.JobCancelRequested.Request().Channel(), `{"jobId": "job-1"}`)
		eventually(t, "the cancellation", job.Cancelled().Value)
		if err := job.Cancel(context.Background(), api.JobReached{}); err != nil {
			t.Fatal(err)
		}
		// Settled: whoever watches for a cancellation is told there is no more.
		for range job.Cancelled().Changes(context.Background()) {
		}
	})
}

// WORKER-CONTRACT L8. The failure is the SDK's own, so by L9 it carries no
// instrument, though the job's start carried one.
func TestAWorkerThatClosesFailsTheJobItHoldsAndClaimsNothingMore(t *testing.T) {
	w := newClaimWorld(t)
	w.offer(running("job-1", "mark", "", highlighting))
	claims := w.client.Job.Claim(claiming(t, everything))
	pull := pulling(t, claims)
	job := pull.held(t)
	if err := job.Start(context.Background(), &[]api.Instrument{{Name: "gemma3:27b"}}); err != nil {
		t.Fatal(err)
	}
	claims.Close()
	if failed := w.wire.sent(bus.JobFail.Channel()); len(failed) != 1 || !sameJSON(t, failed[0],
		`{"resourceId": "res-1", "jobId": "job-1", "jobType": "mark", "attempt": 1, "error": "The worker stopped while it held the job", "willRetry": true}`) {
		t.Fatalf("failed %v", failed)
	}
	if !job.Settled() {
		t.Fatal("the job is not settled")
	}
	if one := pull.take(t); one.ok {
		t.Fatalf("closed claims handed out %+v", one)
	}
	if sent := w.wire.sent(bus.JobClaim.Request().Channel()); len(sent) != 1 {
		t.Fatalf("%d claims", len(sent))
	}
	claims.Close()
}

func TestClosingTheClientEndsTheClaimsForWhoeverRangesOverThem(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newClaimWorld(t)
		claims := w.client.Job.Claim(claiming(t, everything))
		came := pulling(t, claims).asking()
		eventually(t, "a claim", func() bool { return len(w.wire.sent(bus.JobClaim.Request().Channel())) == 1 })
		w.client.Close()
		if one := cameWithin(t, came); one.ok {
			t.Fatalf("the claims of a closed client handed out %+v", one)
		}
	})
}

// commitOf has job commit two annotations, and is what came of it, and how
// long it took.
func commitOf(t *testing.T, ctx context.Context, job HeldJob) (time.Duration, error) {
	t.Helper()
	batch := []api.Annotation{readJSON[api.Annotation](t, annotationJSON("ann-0")), readJSON[api.Annotation](t, annotationJSON("ann-1"))}
	began := time.Now()
	err := job.Commit(ctx, job.ResourceId(), batch, &[]api.Instrument{{Name: "gemma3:27b"}})
	return time.Since(began), err
}

// committing runs a test of a held job's commits, on a clock of its own: the
// record does each of becomes with the commits, in order.
func committing(t *testing.T, becomes []committed, test func(t *testing.T, w *claimWorld, claims *Claims, job *HeldMarkJob)) {
	t.Helper()
	synctest.Test(t, func(t *testing.T) {
		w := newClaimWorld(t)
		w.commits = slices.Clone(becomes)
		w.offer(running("job-1", "mark", "", highlighting))
		claims := w.client.Job.Claim(claiming(t, everything))
		defer claims.Close()
		test(t, w, claims, pulling(t, claims).held(t).(*HeldMarkJob))
	})
}

// commitsSent is every mark:commit sent, in order.
func (w *claimWorld) commitsSent() []string { return w.wire.sent(bus.MarkCommit.Request().Channel()) }

// failedUnder is the code err, a request's failure, has; "" for no error, and
// a fatal for any other.
func failedUnder(t *testing.T, err error) api.RequestFailureCode {
	t.Helper()
	if err == nil {
		return ""
	}
	var failure RequestFailure
	if !errors.As(err, &failure) {
		t.Fatalf("failed with %v, which is no request's failure", err)
	}
	return failure.RequestFailureCode()
}

// WORKER-CONTRACT A5: which failures of a sending have the batch sent again,
// when, and when the commit is over.
func TestACommitIsSentAgainUntilTheRecordAnswersOrItsTimeIsSpent(t *testing.T) {
	const (
		each  = timing.MarkCommitTimeout
		again = timing.MarkCommitAgain
	)
	timedOut := api.RequestFailureCodeOfBusRequest(api.BusRequestErrorCodeTimeout)
	unconnected := refusedAs(api.CommandErrorCodePeerUnavailable)
	for _, one := range []struct {
		name    string
		becomes []committed
		sent    int
		took    time.Duration
		failed  api.RequestFailureCode
	}{
		{"acknowledged", []committed{acknowledged}, 1, 0, ""},
		{"lost once: again at once", []committed{lost, acknowledged}, 2, each, ""},
		{"lost twice: over", []committed{lost, lost, acknowledged}, 2, 2 * each, timedOut},
		{"nobody connected: again after the wait, each time", []committed{unconnected, unconnected, acknowledged}, 3, 2 * again, ""},
		{"nobody ever connected: over when the next would begin at its end", slices.Repeat([]committed{unconnected}, 100), int(2 * each / again), 2*each - again, unconnected.code()},
		{"unreadable once: again after the wait", []committed{unreadable, acknowledged}, 2, again, ""},
		{"unreadable twice: over", []committed{unreadable, unreadable, acknowledged}, 2, again, api.RequestFailureCodeOfTransport(api.TransportErrorCodeError)},
		{"lost, then nobody connected, then lost: over", []committed{lost, unconnected, lost, acknowledged}, 3, 2 * each, timedOut},
		{"nobody connected, then lost, then lost: the last given what is left", []committed{unconnected, lost, lost, acknowledged}, 3, 2 * each, timedOut},
	} {
		t.Run(one.name, func(t *testing.T) {
			committing(t, one.becomes, func(t *testing.T, w *claimWorld, _ *Claims, job *HeldMarkJob) {
				took, err := commitOf(t, context.Background(), job)
				if failed := failedUnder(t, err); failed != one.failed || took != one.took {
					t.Errorf("failed as %q after %v, want %q after %v", failed, took, one.failed, one.took)
				}
				sent := w.commitsSent()
				if len(sent) != one.sent {
					t.Fatalf("sent %d times, want %d", len(sent), one.sent)
				}
				for _, batch := range sent {
					if batch != sent[0] {
						t.Errorf("sent %s, and then %s", sent[0], batch)
					}
				}
				if asked := w.wire.sent(bus.BrowseAnnotationRequested.Request().Channel()); len(asked) != 0 {
					t.Errorf("asked %v", asked)
				}
			})
		})
	}
}

// code is the code a request answered with this failure has.
func (c committed) code() api.RequestFailureCode {
	var failure api.CommandError
	if err := json.Unmarshal([]byte(c.reply), &failure); err != nil {
		panic(err)
	}
	return api.RequestFailureCodeOfBusRequest(api.BusRequestErrorCodeOfWire(failure.Code))
}

// WORKER-CONTRACT A5: the record's refusal fails the commit at once, with its
// reason, under each code the wire lists and under none. Only a code the
// follow rule names has the batch sent again.
func TestACommitTheRecordRefusesIsSentAgainOnlyUnderACodeTheFollowRuleNames(t *testing.T) {
	refusals := map[string]committed{"no code": refusedAs("")}
	for _, code := range api.CodeVocabularies["busRequest"] {
		if wire, stated := api.BusRequestErrorCode(code).Wire(); stated {
			refusals[string(wire)] = refusedAs(wire)
		}
	}
	followed := 0
	for name, refusal := range refusals {
		code := refusal.code()
		want := 1
		if RetryRuleFollow.Retryable(RetryFacts{Code: &code}) {
			want, followed = 2, followed+1
		}
		t.Run(name, func(t *testing.T) {
			committing(t, []committed{refusal}, func(t *testing.T, w *claimWorld, _ *Claims, job *HeldMarkJob) {
				_, err := commitOf(t, context.Background(), job)
				if sent := len(w.commitsSent()); sent != want || (err == nil) != (want == 2) {
					t.Errorf("sent %d times, want %d, and failed with %v", sent, want, err)
				}
				if want == 1 && failedUnder(t, err) != code {
					t.Errorf("failed with %v, want its refusal's code %s", err, code)
				}
			})
		})
	}
	if followed == 0 || followed == len(refusals) {
		t.Errorf("%d of %d refusals are sent again: the two sides are not both tried", followed, len(refusals))
	}
}

func TestACommitCitesItsJobAndABatchOfNoAnnotationsIsNone(t *testing.T) {
	committing(t, nil, func(t *testing.T, w *claimWorld, _ *Claims, job *HeldMarkJob) {
		if err := job.Commit(context.Background(), job.ResourceId(), nil, nil); err != nil {
			t.Fatal(err)
		}
		if sent := w.commitsSent(); len(sent) != 0 {
			t.Fatalf("sent %v", sent)
		}
		if _, err := commitOf(t, context.Background(), job); err != nil {
			t.Fatal(err)
		}
		if sent := w.commitsSent(); len(sent) != 1 || readJSON[map[string]any](t, sent[0])["jobId"] != "job-1" {
			t.Fatalf("sent %v", sent)
		}
	})
}

// WORKER-CONTRACT A5: the batch sent again is the one the commit was called
// with, whatever its caller has done with the slice since.
func TestABatchSentAgainIsTheOneTheCommitWasCalledWith(t *testing.T) {
	committing(t, []committed{lost}, func(t *testing.T, w *claimWorld, _ *Claims, job *HeldMarkJob) {
		batch := []api.Annotation{readJSON[api.Annotation](t, annotationJSON("ann-0"))}
		over := make(chan error, 1)
		go func() { over <- job.Commit(context.Background(), job.ResourceId(), batch, nil) }()
		synctest.Wait()
		batch[0] = readJSON[api.Annotation](t, annotationJSON("ann-1"))
		if err := <-over; err != nil {
			t.Fatal(err)
		}
		if sent := w.commitsSent(); len(sent) != 2 || sent[0] != sent[1] {
			t.Fatalf("sent %v", sent)
		}
	})
}

// WORKER-CONTRACT L10: what ends a commit that waits, in the wait for an
// answer and in the wait between two sendings, does not wait with it, and
// nothing more is sent.
func TestACommitThatWaitsIsEndedByASettleAStopOrItsCaller(t *testing.T) {
	unconnected := refusedAs(api.CommandErrorCodePeerUnavailable)
	waits := map[string][]committed{
		"while it waits for the answer": {lost},
		"between two sendings":          {unconnected},
	}
	closed := api.RequestFailureCodeOfBusRequest(api.BusRequestErrorCodeClosed)
	ends := map[string]struct {
		end      func(t *testing.T, claims *Claims, job *HeldMarkJob, abandon context.CancelFunc)
		settled  bool
		saidLast bus.Channel
	}{
		"completed": {func(t *testing.T, _ *Claims, job *HeldMarkJob, _ context.CancelFunc) { finish(t, job) }, true, bus.JobComplete.Channel()},
		"failed": {func(t *testing.T, _ *Claims, job *HeldMarkJob, _ context.CancelFunc) {
			if err := job.Fail(context.Background(), "the work failed", api.JobFailure{}, nil); err != nil {
				t.Error(err)
			}
		}, true, bus.JobFail.Channel()},
		"cancelled": {func(t *testing.T, _ *Claims, job *HeldMarkJob, _ context.CancelFunc) {
			if err := job.Cancel(context.Background(), api.JobReached{}); err != nil {
				t.Error(err)
			}
		}, true, bus.JobCancel.Channel()},
		"stopped":   {func(_ *testing.T, claims *Claims, _ *HeldMarkJob, _ context.CancelFunc) { claims.Close() }, true, bus.JobFail.Channel()},
		"abandoned": {func(_ *testing.T, _ *Claims, _ *HeldMarkJob, abandon context.CancelFunc) { abandon() }, false, ""},
	}
	for waiting, becomes := range waits {
		for how, one := range ends {
			t.Run(how+" "+waiting, func(t *testing.T) {
				committing(t, becomes, func(t *testing.T, w *claimWorld, claims *Claims, job *HeldMarkJob) {
					ctx, abandon := context.WithCancel(context.Background())
					defer abandon()
					type outcome struct {
						took time.Duration
						err  error
					}
					over := make(chan outcome, 1)
					go func() {
						took, err := commitOf(t, ctx, job)
						over <- outcome{took, err}
					}()
					time.Sleep(time.Second)
					one.end(t, claims, job, abandon)
					ended := <-over
					if ended.took != time.Second {
						t.Errorf("the commit went on for %v after its end", ended.took-time.Second)
					}
					switch {
					case !one.settled && !errors.Is(ended.err, context.Canceled):
						t.Errorf("failed with %v, want its context's error", ended.err)
					case one.settled && failedUnder(t, ended.err) != closed:
						t.Errorf("failed with %v, want %s", ended.err, closed)
					}
					time.Sleep(4 * timing.MarkCommitTimeout)
					if sent := w.commitsSent(); len(sent) != 1 {
						t.Errorf("sent %d times, want once", len(sent))
					}
					said := w.wire.lifecycle()
					if one.settled && (len(said) == 0 || said[len(said)-1].channel != one.saidLast) {
						t.Errorf("said %v, want %s last", said, one.saidLast)
					}
					if !one.settled && len(said) != 0 {
						t.Errorf("said %v of a commit its caller abandoned", said)
					}
				})
			})
		}
	}
}

// WORKER-CONTRACT L10, X1: a cancellation asked of the job ends no commit.
func TestACancellationAskedOfAJobEndsNoCommit(t *testing.T) {
	committing(t, []committed{lost}, func(t *testing.T, w *claimWorld, _ *Claims, job *HeldMarkJob) {
		over := make(chan error, 1)
		go func() {
			_, err := commitOf(t, context.Background(), job)
			over <- err
		}()
		synctest.Wait()
		w.wire.relay(bus.JobCancelRequested.Request().Channel(), `{"jobId": "job-1"}`)
		synctest.Wait()
		if !job.Cancelled().Value() {
			t.Fatal("the cancellation was not signalled")
		}
		if err := <-over; err != nil {
			t.Fatal(err)
		}
		if sent := w.commitsSent(); len(sent) != 2 {
			t.Fatalf("sent %d times, want twice", len(sent))
		}
	})
}

func TestAStreamThatNamesNoReplyToACommitCarriesNone(t *testing.T) {
	committing(t, nil, func(t *testing.T, w *claimWorld, _ *Claims, job *HeldMarkJob) {
		w.wire.channels = JobClaimChannels
		_, err := commitOf(t, context.Background(), job)
		if failed := failedUnder(t, err); failed != api.RequestFailureCodeOfBusRequest(api.BusRequestErrorCodeUnsubscribed) {
			t.Fatalf("failed with %v", err)
		}
		if sent := w.commitsSent(); len(sent) != 0 {
			t.Fatalf("sent %v", sent)
		}
	})
}

func TestTheChannelsOfAWorkerThatCommitsAreTheRepliesOfACommit(t *testing.T) {
	replies := bus.MarkCommit.Replies()
	if want := []bus.Channel{replies.Result, replies.Failure}; !slices.Equal(JobCommitChannels, want) {
		t.Errorf("JobCommitChannels is %v, want %v", JobCommitChannels, want)
	}
}

func TestVitalsSayWhatTheWorkerHoldsAndHasDoneAndASilentHeldJobIsStalled(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newClaimWorld(t)
		w.offer(running("job-1", "mark", "", highlighting))
		options := claiming(t, everything)
		options.HeldJobStallMs, options.HeldJobStallCheckMs = new(50), new(10)
		claims := w.client.Job.Claim(options)
		defer claims.Close()
		if vitals := claims.Vitals(); vitals.ActiveJob != nil || vitals.LastClaimAt != nil || vitals.JobsCompleted != 0 {
			t.Fatalf("before any claim, %+v", vitals)
		}
		pull := pulling(t, claims)
		job := pull.held(t)
		vitals := claims.Vitals()
		if vitals.ActiveJob == nil || vitals.ActiveJob.JobId != job.JobId() || vitals.LastClaimAt == nil {
			t.Fatalf("holding a job, %+v", vitals)
		}
		w.wire.relay(bus.JobQueued.Channel(), queuedOf("tagging"))
		eventually(t, "the announcement is stamped", func() bool { return claims.Vitals().LastQueuedEventAt != nil })
		stalled := make(chan *api.HeldJobStall, 1)
		go func() {
			for stall := range claims.Stalled() {
				stalled <- stall
				return
			}
		}()
		select {
		case stall := <-stalled:
			// Silent for longer than the threshold, which whole milliseconds may round to it.
			if stall.JobId != job.JobId() || stall.ThresholdMs != *options.HeldJobStallMs || stall.SilentForMs < stall.ThresholdMs {
				t.Fatalf("stalled %+v", stall)
			}
		case <-time.After(2 * time.Second):
			t.Fatal("the held job's stall was not reported")
		}
		finish(t, job)
		if vitals := claims.Vitals(); vitals.ActiveJob != nil || vitals.JobsCompleted != 1 || vitals.LastFinishedAt == nil {
			t.Fatalf("after the settle, %+v", vitals)
		}
	})
}

// The first reader of the stalls is given, of those reported before it came,
// the latest ErrorsKeptForFirstReaderCount, in order, and a later reader only
// what is reported after it came; each ends when the claims do.
func TestTheFirstReaderOfTheStallsIsGivenTheLatestReportedBeforeItAndALaterReaderWhatFollows(t *testing.T) {
	w := newClaimWorld(t)
	claims := w.client.Job.Claim(claiming(t, everything))
	beyond := 5
	reported := make([]*api.HeldJobStall, timing.ErrorsKeptForFirstReaderCount+beyond)
	for n := range reported {
		reported[n] = claims.stalls.Report(&api.HeldJobStall{SilentForMs: n})
	}
	first, later := claims.Stalled(), claims.Stalled()
	following := claims.stalls.Report(&api.HeldJobStall{SilentForMs: len(reported)})
	claims.Close()

	if heard := slices.Collect(first); !slices.Equal(heard, append(slices.Clone(reported[beyond:]), following)) {
		t.Errorf("the first reader was given %d stalls, want the latest %d reported before it, in order, and the one after", len(heard), timing.ErrorsKeptForFirstReaderCount)
	}
	if heard := slices.Collect(later); !slices.Equal(heard, []*api.HeldJobStall{following}) {
		t.Errorf("a later reader was given %v, want only the stall reported after it came", heard)
	}
}

// A first reader of the stalls who comes after the claims have ended is given
// nothing: what was kept for it was let go of at the end.
func TestAFirstReaderOfTheStallsWhoComesAfterTheClaimsEndedIsGivenNothing(t *testing.T) {
	w := newClaimWorld(t)
	claims := w.client.Job.Claim(claiming(t, everything))
	claims.stalls.Report(&api.HeldJobStall{})
	claims.Close()

	if heard := slices.Collect(claims.Stalled()); len(heard) != 0 {
		t.Errorf("a first reader after the claims ended was given %v, want nothing", heard)
	}
}

// A reader ranging over the claims is handed every refusal, in order, however
// slowly it takes them, and the job claimed after them.
func TestAReaderRangingOverTheClaimsIsHandedEveryRefusalHoweverSlowlyItTakesThem(t *testing.T) {
	w := newClaimWorld(t)
	untaken := timing.ErrorsKeptForFirstReaderCount + 5
	w.refusing(untaken + 1)
	claims := w.client.Job.Claim(claiming(t, everything))
	defer claims.Close()
	pull := pulling(t, claims)
	if one := pull.take(t); !refusedWith(one, 0) {
		t.Fatalf("the first claim handed out %+v, want refusal 0", one)
	}

	// The reader's loop is still under way, in the body that took refusal 0.
	w.claimEachAnnounced(t, untaken)
	w.offer(running("job-1", "mark", "", highlighting))
	w.claimEachAnnounced(t, 1)

	for n := 1; n <= untaken; n++ {
		if one := pull.take(t); !refusedWith(one, n) {
			t.Fatalf("handed out %+v, want refusal %d: every refusal, in order", one, n)
		}
	}
	finish(t, pull.held(t))
}

// Of the refusals met while nobody ranges over the claims, the latest
// ErrorsKeptForFirstReaderCount are kept for the next range, the oldest
// dropped beyond them, and a job claimed after them is handed out all the
// same.
func TestClaimsNobodyRangesOverKeepTheLatestRefusalsAndTheJobClaimedAfterThem(t *testing.T) {
	w := newClaimWorld(t)
	beyond := 5
	unread := timing.ErrorsKeptForFirstReaderCount + beyond
	w.refusing(unread + 1)
	claims := w.client.Job.Claim(claiming(t, everything))
	defer claims.Close()
	first := pulling(t, claims)
	if one := first.take(t); !refusedWith(one, 0) {
		t.Fatalf("the first claim handed out %+v, want refusal 0", one)
	}
	first.stop()

	w.claimEachAnnounced(t, unread)
	w.offer(running("job-1", "mark", "", highlighting))
	w.claimEachAnnounced(t, 1)

	next := pulling(t, claims)
	for n := beyond + 1; n <= unread; n++ {
		if one := next.take(t); !refusedWith(one, n) {
			t.Fatalf("handed out %+v, want refusal %d: the latest %d refusals, in order", one, n, timing.ErrorsKeptForFirstReaderCount)
		}
	}
	finish(t, next.held(t))
}

// refusing has the dispatcher refuse the next count claims, the nth with the
// message "refusal n".
func (w *claimWorld) refusing(count int) {
	w.mu.Lock()
	defer w.mu.Unlock()
	for n := range count {
		w.refusals = append(w.refusals, fmt.Sprintf(`{"message": "refusal %d", "code": "unauthorized"}`, n))
	}
}

// refusedWith is whether one is the refusal "refusal n".
func refusedWith(one pulled, n int) bool {
	var refusal *api.ClaimRefusal
	return errors.As(one.err, &refusal) && refusal.Message == fmt.Sprintf("refusal %d", n)
}

// claimsSent is how many claims the worker has sent.
func (w *claimWorld) claimsSent() int { return len(w.wire.sent(bus.JobClaim.Request().Channel())) }

// claimEachAnnounced announces a job count times, each once the claim the
// announcement before it woke has been sent.
func (w *claimWorld) claimEachAnnounced(t *testing.T, count int) {
	t.Helper()
	sent := w.claimsSent()
	for n := 1; n <= count; n++ {
		w.wire.relay(bus.JobQueued.Channel(), queuedOf("highlighting"))
		eventually(t, fmt.Sprintf("claim %d", n), func() bool { return w.claimsSent() == sent+n })
	}
}

// WORKER-CONTRACT T1: a job whose reply arrived in no trace has one of its
// own all the same, begun where the reply is read. Each message the job
// sends is sent in it, the job:fail the SDK says for params that are not the
// job type's among them; it is no claim's, and no other job's.
func TestAJobWhoseReplyArrivedInNoTraceSendsEachMessageInATraceOfItsOwn(t *testing.T) {
	w := newClaimWorld(t)
	resource := `{"@context": "https://schema.org", "@id": "res-1", "name": "A resource", "representations": []}`
	w.offer(running("job-1", "yield", `"maxRetries": 3`, `"yields": "resource", "storageUri": "file://generated/one.md", "context": {"focus": {"kind": "resource", "resource": `+resource+`},
		"graph": {"nodes": [], "edges": []}, "metadata": {}}`),
		running("job-2", "mark", "", highlighting))
	claims := w.client.Job.Claim(claiming(t, everything))
	defer claims.Close()
	job := pulling(t, claims).held(t)
	held := job.Trace()
	if job.JobId().String() != "job-2" || held.Traceparent == "" {
		t.Fatalf("held %s, in the trace %+v", job.JobId(), held)
	}
	ctx := context.Background()
	if err := job.Start(ctx, nil); err != nil {
		t.Fatal(err)
	}
	if err := job.(*HeldMarkJob).Complete(ctx, readJSON[api.MarkJobResult](t, `{"found": 9, "persisted": 7}`), nil); err != nil {
		t.Fatal(err)
	}

	// The trace id of a traceparent, 00-<trace id>-<span id>-<flags>.
	traceOf := func(carrier *api.TraceCarrier) string { return strings.Split(carrier.Traceparent, "-")[1] }
	jobs := map[string]map[string]bool{}
	var claimsIn []string
	for _, sent := range w.wire.tracedFrames() {
		if sent.channel == bus.JobClaim.Request().Channel() {
			if sent.trace != nil {
				claimsIn = append(claimsIn, traceOf(sent.trace))
			}
			continue
		}
		var of struct {
			JobId string `json:"jobId"`
		}
		if err := json.Unmarshal([]byte(sent.payload), &of); err != nil {
			t.Fatal(err)
		}
		if sent.trace == nil {
			t.Errorf("%s of %s was sent under no trace", sent.channel, of.JobId)
			continue
		}
		// No tracer is installed to sample it: the trace is written unsampled.
		if flags := strings.Split(sent.trace.Traceparent, "-")[3]; flags != "00" {
			t.Errorf("%s of %s was sent in %s, flagged %s", sent.channel, of.JobId, sent.trace.Traceparent, flags)
		}
		if jobs[of.JobId] == nil {
			jobs[of.JobId] = map[string]bool{}
		}
		jobs[of.JobId][traceOf(sent.trace)] = true
	}
	if len(jobs) != 2 || len(jobs["job-1"]) != 1 || len(jobs["job-2"]) != 1 {
		t.Fatalf("the jobs' messages were sent in %v", jobs)
	}
	if maps.Equal(jobs["job-1"], jobs["job-2"]) {
		t.Errorf("two jobs sent their messages in one trace: %v", jobs)
	}
	if !jobs["job-2"][traceOf(&held)] {
		t.Errorf("job-2 states the trace %+v, and sent its messages in %v", held, jobs["job-2"])
	}
	for _, claimed := range claimsIn {
		if jobs["job-1"][claimed] || jobs["job-2"][claimed] {
			t.Errorf("a job sent its messages in the trace of a claim, %s", claimed)
		}
	}
}

func TestAHeldJobStatesTheTraceItsReplyArrivedIn(t *testing.T) {
	w := newClaimWorld(t)
	w.wire.replyTrace = &api.TraceCarrier{Traceparent: "00-11111111111111111111111111111111-1111111111111111-01"}
	w.offer(running("job-1", "mark", "", highlighting))
	claims := w.client.Job.Claim(claiming(t, everything))
	defer claims.Close()
	if job := pulling(t, claims).held(t); !reflect.DeepEqual(job.Trace(), *w.wire.replyTrace) {
		t.Fatalf("the job states %+v", job.Trace())
	}
}

// sentInTrace is the channel of each message a job sent, a claim's aside, in
// order; it fails for each sent in a trace that is not want.
func sentInTrace(t *testing.T, w *workerWire, want api.TraceCarrier) []bus.Channel {
	t.Helper()
	var channels []bus.Channel
	for _, sent := range w.tracedFrames() {
		if sent.channel == bus.JobClaim.Request().Channel() {
			continue
		}
		channels = append(channels, sent.channel)
		if sent.trace == nil || !reflect.DeepEqual(*sent.trace, want) {
			t.Errorf("%s was sent in %+v, not %+v", sent.channel, sent.trace, want)
		}
	}
	return channels
}

// everyKindOfMessage is a job's start, a commit whose first answer is lost,
// sent twice, and the job's completion: each kind of message a held job
// sends.
var everyKindOfMessage = []bus.Channel{
	bus.JobStart.Channel(), bus.MarkCommit.Request().Channel(), bus.MarkCommit.Request().Channel(), bus.JobComplete.Channel(),
}

// sayingEveryKindOfMessage has job, under ctx, send everyKindOfMessage.
func sayingEveryKindOfMessage(t *testing.T, ctx context.Context, job *HeldMarkJob) {
	t.Helper()
	if err := job.Start(ctx, nil); err != nil {
		t.Fatal(err)
	}
	if err := job.Commit(ctx, job.ResourceId(), []api.Annotation{readJSON[api.Annotation](t, annotationJSON("ann-1"))}, nil); err != nil {
		t.Fatal(err)
	}
	if err := job.Complete(ctx, readJSON[api.MarkJobResult](t, `{"found": 1, "persisted": 1}`), nil); err != nil {
		t.Fatal(err)
	}
}

// unacknowledged runs test with a mark job held in the trace its reply arrived
// in, whose first commit's answer is lost.
func unacknowledged(t *testing.T, test func(t *testing.T, w *claimWorld, job *HeldMarkJob)) {
	t.Helper()
	synctest.Test(t, func(t *testing.T) {
		w := newClaimWorld(t)
		w.wire.replyTrace = &api.TraceCarrier{Traceparent: "00-11111111111111111111111111111111-1111111111111111-01"}
		w.commits = []committed{lost}
		w.offer(running("job-1", "mark", "", highlighting))
		claims := w.client.Job.Claim(claiming(t, everything))
		defer claims.Close()
		test(t, w, pulling(t, claims).held(t).(*HeldMarkJob))
	})
}

// WORKER-CONTRACT T1: a held job sends every message in its own trace. Code
// serving something else, in a span of another trace, has the job send each
// kind of message: each goes in the job's trace, continuing its carrier.
func TestAHeldJobSendsInItsOwnTraceUnderASpanOfAnother(t *testing.T) {
	unacknowledged(t, func(t *testing.T, w *claimWorld, job *HeldMarkJob) {
		other := api.TraceCarrier{Traceparent: "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01"}
		elsewhere, span := (&sampling.Tracer{}).Start(Continuing(context.Background(), &other), "elsewhere")
		defer span.End()
		sayingEveryKindOfMessage(t, elsewhere, job)
		if sent := sentInTrace(t, w.wire, job.Trace()); !slices.Equal(sent, everyKindOfMessage) {
			t.Errorf("sent %v", sent)
		}
	})
}

// WORKER-CONTRACT T1: a worker's own span for a job, in the job's trace, is
// kept: what the job sends under it is sent in that span.
func TestAHeldJobSendsInTheWorkersSpanForIt(t *testing.T) {
	unacknowledged(t, func(t *testing.T, w *claimWorld, job *HeldMarkJob) {
		stated := job.Trace()
		forTheJob, span := (&sampling.Tracer{}).Start(Continuing(context.Background(), &stated), "job:mark")
		defer span.End()
		sayingEveryKindOfMessage(t, forTheJob, job)
		if sent := sentInTrace(t, w.wire, *wiretrace.Active(forTheJob)); !slices.Equal(sent, everyKindOfMessage) {
			t.Errorf("sent %v", sent)
		}
	})
}

// WORKER-CONTRACT T1: a held job states a trace all the same when the
// installed tracer's sampler dropped its reply's arrival span. The reply is
// read in no trace, and the job is begun in a fresh trace of its own, written
// unsampled, whose ids are not the dropped span's.
func TestAHeldJobWhoseRepliesArrivalSpanWasDroppedStatesAFreshTrace(t *testing.T) {
	dropping := &sampling.Tracer{Samples: false}
	tracing(t, dropping.Provider())
	reply := bus.JobClaim.Replies().Result
	w := newClaimWorld(t)
	w.wire.replyTrace = Received(reply, nil, nil)
	if w.wire.replyTrace != nil {
		t.Fatalf("a reply whose arrival span was dropped is read in %+v", w.wire.replyTrace)
	}
	dropped := dropping.RootsNamed(spanBusRecv.named(reply))
	if len(dropped) != 1 {
		t.Fatalf("the tracer began %v", dropped)
	}
	w.offer(running("job-1", "mark", "", highlighting))
	claims := w.client.Job.Claim(claiming(t, everything))
	defer claims.Close()
	held := pulling(t, claims).held(t).Trace()
	parts := strings.Split(held.Traceparent, "-")
	if len(parts) != 4 || parts[0] != "00" || parts[3] != "00" || held.Tracestate != nil {
		t.Fatalf("the job states %+v", held)
	}
	if parts[1] == dropped[0].Begun.TraceID().String() || parts[2] == dropped[0].Begun.SpanID().String() {
		t.Errorf("the job states %s, with the ids of the dropped span %s", held.Traceparent, traceparentOf(dropped[0].Begun))
	}
}

// WORKER-CONTRACT R3: a held job gives its params as the worker read them,
// typed by its verb, without what the dispatcher adds (the members JobParams
// names). Each case's reply is handed over, and the held job describes the
// params that reply carried.
func TestAHeldJobDescribesItsParamsAsItsVerbReadThem(t *testing.T) {
	suite := protocoldata.LoadWorkerSuite(protocolroot.Root)
	for _, name := range []string{"lifecycle", "anchored-job"} {
		var stating struct {
			Steps []map[string]any `json:"steps"`
		}
		if err := json.Unmarshal(corpusCaseNamed(t, suite, name), &stating); err != nil {
			t.Fatal(err)
		}
		names := corpusBound()
		var reply json.RawMessage
		for _, step := range stating.Steps {
			if bindings, ok := step["let"].(map[string]any); ok {
				boundBy(t, names, bindings)
			}
			with, _ := step["with"].(map[string]any)
			if step["backend"] == "emit" && with["channel"] == string(bus.JobClaim.Replies().Result) {
				reply = statedAs[json.RawMessage](t, names, with["payload"].(map[string]any)["response"])
				break
			}
		}
		if reply == nil {
			t.Fatalf("%s hands over no job", name)
		}
		var handedOver api.JobRunning
		if err := json.Unmarshal(reply, &handedOver); err != nil {
			t.Fatal(err)
		}
		sent, err := json.Marshal(handedOver.Params.AdditionalProperties)
		if err != nil {
			t.Fatal(err)
		}

		w := newClaimWorld(t)
		w.offer(string(reply))
		claims := w.client.Job.Claim(claiming(t, everything))
		var description any
		switch job := pulling(t, claims).held(t).(type) {
		case *HeldMarkJob:
			description = job.Description()
		case *HeldYieldJob:
			description = job.Description()
		}
		claims.Close()
		described, err := json.Marshal(description)
		if err != nil {
			t.Fatal(err)
		}
		if !sameJSON(t, string(described), string(sent)) {
			t.Errorf("%s: the held job describes %s, and its reply carried %s", name, described, sent)
		}
	}
}
