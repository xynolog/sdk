package xynolog_test

// Following a job (protocol/contract/JOBS.md § Following a job), through the two
// methods that create one: Mark.Delegate and Yield.Delegate.

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"iter"
	"math"
	"reflect"
	"slices"
	"sort"
	"strings"
	"testing"
	"testing/synctest"
	"time"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/xynologtest"
)

// followContext is a gathered context whose focus is res-1.
const followContext = `{"focus":{"kind":"resource","resource":{"@context":"https://schema.org","@id":"res-1","name":"A resource","representations":[]}},"graph":{"nodes":[],"edges":[]},"metadata":{}}`

// generated is what a yield job reports it made.
const generated = `{"resourceId":"res-summary","resourceName":"A summary","truncated":false,"citations":0,"citationsDropped":0}`

var (
	jobCreate   = bus.JobCreate.Request().Channel()
	jobStatus   = bus.JobStatusRequested.Request().Channel()
	jobCancel   = bus.JobCancelRequested.Request().Channel()
	jobProgress = bus.JobReportProgress.Channel()
	jobComplete = bus.JobComplete.Channel()
	jobFail     = bus.JobFail.Channel()
	jobConclude = bus.JobConclude.Channel()
)

// jobTiming is the client's waits, with a followed job's silence and status
// poll as stated.
func jobTiming(silence, poll time.Duration) xynolog.ClientTiming {
	timing := xynolog.DefaultClientTiming()
	timing.JobSilence, timing.JobStatusPoll = silence, poll
	return timing
}

// jobWorld is a client over a transport whose job:create is answered with
// job-1, or by the test when it is not answered.
func jobWorld(t *testing.T, answered bool, timing xynolog.ClientTiming) (*xynolog.Client, *xynologtest.FaultyTransport) {
	t.Helper()
	if answered {
		return creatingWorld(t, json.RawMessage(`{"jobId":"job-1"}`), timing)
	}
	// Each reply is lost on its way, and the test answers what it means to.
	transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{
		Channels:     bus.BridgedChannels,
		Schedule:     []xynologtest.FaultAction{xynologtest.DropReply{}},
		MakeResponse: func(bus.Channel, json.RawMessage) (json.RawMessage, error) { return nil, nil },
	})
	return worldOver(t, transport, timing)
}

// creatingWorld is a client over a transport whose job:create is answered
// with created.
func creatingWorld(t *testing.T, created json.RawMessage, timing xynolog.ClientTiming) (*xynolog.Client, *xynologtest.FaultyTransport) {
	t.Helper()
	transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: bus.BridgedChannels})
	transport.QueueReply(jobCreate, created)
	return worldOver(t, transport, timing)
}

func worldOver(t *testing.T, transport *xynologtest.FaultyTransport, timing xynolog.ClientTiming) (*xynolog.Client, *xynologtest.FaultyTransport) {
	t.Helper()
	made := xynologtest.NewTestClient(xynologtest.TestClientConfig{Transport: transport, Timing: timing})
	t.Cleanup(func() {
		made.Client.Close()
		transport.Close()
	})
	return made.Client, transport
}

func highlighting(t *testing.T, c *xynolog.Client) *xynolog.Delegation[api.MarkJobCompleteCommand] {
	t.Helper()
	var params api.MarkJobParams
	if err := params.From(api.HighlightingJobParams{Motivation: api.HighlightingJobParamsMotivationHighlighting}); err != nil {
		t.Fatal(err)
	}
	return c.Mark.Delegate(resourceOf(t, "res-1"), params)
}

func generation(t *testing.T, c *xynolog.Client, stallMs *int, maxTokens *int) *xynolog.Delegation[api.YieldJobCompleteCommand] {
	t.Helper()
	var params api.GenerationJobParams
	if err := json.Unmarshal([]byte(`{"title":"A summary","storageUri":"file://a-summary.md","context":`+followContext+`}`), &params); err != nil {
		t.Fatal(err)
	}
	params.MaxTokens = maxTokens
	return c.Yield.Delegate(params, stallMs)
}

func resourceOf(t *testing.T, text string) api.ResourceId {
	t.Helper()
	id, err := api.ParseResourceId(text)
	if err != nil {
		t.Fatal(err)
	}
	return id
}

// say publishes a frame of the lifecycle of the job jobID, which is of that
// type, on the client's own bus.
func say(t *testing.T, c *xynolog.Client, channel bus.Channel, jobID, of string, more map[string]any) {
	t.Helper()
	payload := map[string]any{"resourceId": "res-1", "jobId": jobID, "jobType": of}
	for name, value := range more {
		payload[name] = value
	}
	encoded, err := json.Marshal(payload)
	if err != nil {
		t.Fatal(err)
	}
	c.Bus.Deliver(xynolog.Frame{Channel: channel, Payload: encoded})
}

func progressOf(percentage float64) map[string]any {
	return map[string]any{"percentage": percentage, "progress": map[string]any{"percentage": percentage}}
}

// statusOf is the response of a job:status-result answering job-1, a mark job
// of res-1, as the queue holds it in the state of, with more of its members.
func statusOf(t *testing.T, of string, more map[string]any) json.RawMessage {
	t.Helper()
	return statusOfA(t, "mark", of, more)
}

// statusOfA is statusOf of a job of type verb.
func statusOfA(t *testing.T, verb, of string, more map[string]any) json.RawMessage {
	t.Helper()
	response := map[string]any{
		"status":   of,
		"metadata": map[string]any{"id": "job-1", "type": verb, "userId": "did:web:example.org:users:alice", "created": "2026-10-01T00:00:00.000Z", "revision": 2, "retryCount": 0, "maxRetries": 1},
		"params":   map[string]any{"resourceId": "res-1"},
	}
	switch of {
	case "running":
		response["startedAt"], response["progress"] = "2026-10-01T00:00:01.000Z", map[string]any{}
	case "complete":
		// A job completed without a result is stored with an empty one.
		response["startedAt"], response["completedAt"], response["result"] = "2026-10-01T00:00:01.000Z", "2026-10-01T00:00:05.000Z", map[string]any{}
	default:
		response["completedAt"] = "2026-10-01T00:00:05.000Z"
	}
	for name, value := range more {
		response[name] = value
	}
	encoded, err := json.Marshal(response)
	if err != nil {
		t.Fatal(err)
	}
	return encoded
}

// statuses is n answers of a status.
func statuses(answer json.RawMessage, n int) []json.RawMessage {
	return slices.Repeat([]json.RawMessage{answer}, n)
}

func requestsOn(transport *xynologtest.FaultyTransport, channel bus.Channel) []xynologtest.RequestLogEntry {
	var on []xynologtest.RequestLogEntry
	for _, request := range transport.RequestLog() {
		if request.Channel == channel {
			on = append(on, request)
		}
	}
	return on
}

// waitUntil waits, limit at most, for done.
func waitUntil(t *testing.T, what string, limit time.Duration, done func() bool) {
	t.Helper()
	for deadline := time.Now().Add(limit); !done(); time.Sleep(5 * time.Millisecond) {
		if time.Now().After(deadline) {
			t.Fatalf("%s did not happen within %s", what, limit)
		}
	}
}

// created waits for the n-th job:create to have been sent.
func created(t *testing.T, fake *xynologtest.FaultyTransport, n int) xynologtest.RequestLogEntry {
	t.Helper()
	waitUntil(t, fmt.Sprintf("job:create number %d", n), time.Second, func() bool { return len(requestsOn(fake, jobCreate)) >= n })
	return requestsOn(fake, jobCreate)[n-1]
}

func kindOf[C api.JobCompleteCommandMember](event api.JobEvent[C]) string {
	switch event := event.(type) {
	case api.JobEventCreated[C]:
		return "created " + event.Data.JobId.String()
	case api.JobEventProgress[C]:
		return fmt.Sprintf("progress %g", event.Data.Percentage)
	case api.JobEventFailed[C]:
		return "failed"
	case api.JobEventRefused[C]:
		return fmt.Sprintf("refused %s %s %s", event.Data.Channel, event.Data.Member, event.Data.Reason)
	case api.JobEventComplete[C]:
		return "complete"
	}
	return fmt.Sprintf("an event of no kind: %T", event)
}

// codeOf is an error's code, or its words when it has none.
func codeOf(err error) string {
	var coded xynolog.CodedError
	if errors.As(err, &coded) {
		return coded.ErrorCode()
	}
	return err.Error()
}

// followedJob is everything a follower gave: each event's kind, and the code
// of the failure that ended it; and the events and the failure themselves.
type followedJob[C api.JobCompleteCommandMember] struct {
	kinds   []string
	seen    []api.JobEvent[C]
	failure xynolog.DelegationFailure
}

// following ranges over events on a goroutine of its own.
func following[C api.JobCompleteCommandMember](events iter.Seq2[api.JobEvent[C], xynolog.DelegationFailure]) <-chan followedJob[C] {
	out := make(chan followedJob[C], 1)
	go func() {
		var got followedJob[C]
		for event, failure := range events {
			if failure != nil {
				got.failure = failure
				got.kinds = append(got.kinds, "error "+failure.ErrorCode())
				continue
			}
			got.seen = append(got.seen, event)
			got.kinds = append(got.kinds, kindOf(event))
		}
		out <- got
	}()
	return out
}

func followedWithin[C api.JobCompleteCommandMember](t *testing.T, ch <-chan followedJob[C], limit time.Duration) followedJob[C] {
	t.Helper()
	select {
	case got := <-ch:
		return got
	case <-time.After(limit):
		t.Fatalf("the follower did not end within %s", limit)
		panic("unreachable")
	}
}

// waited is a delegation's Wait on a goroutine of its own.
type waitedFor[C any] struct {
	done C
	err  error
}

func waiting[C api.JobCompleteCommandMember](d *xynolog.Delegation[C]) <-chan waitedFor[C] {
	out := make(chan waitedFor[C], 1)
	go func() {
		done, err := d.Wait(context.Background())
		out <- waitedFor[C]{done, err}
	}()
	return out
}

func waitedWithin[C any](t *testing.T, ch <-chan waitedFor[C], limit time.Duration) waitedFor[C] {
	t.Helper()
	select {
	case got := <-ch:
		return got
	case <-time.After(limit):
		t.Fatalf("the wait did not end within %s", limit)
		panic("unreachable")
	}
}

func TestAJobReportsItsProgressAndEndsWithItsCompletion(t *testing.T) {
	t.Parallel()
	c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
	followed := following(highlighting(t, c).Events(context.Background()))
	sent := created(t, fake, 1)
	if want := map[string]any{"jobType": "mark", "resourceId": "res-1", "params": map[string]any{"motivation": "highlighting"}}; !reflect.DeepEqual(normal(t, sent.Payload), want) {
		t.Fatalf("job:create sent %v, want %v", normal(t, sent.Payload), want)
	}
	say(t, c, jobProgress, "job-1", "mark", progressOf(10))
	// Another job's frames are not this follower's.
	say(t, c, jobProgress, "job-2", "mark", progressOf(99))
	say(t, c, jobComplete, "job-2", "mark", nil)
	say(t, c, jobProgress, "job-1", "mark", progressOf(60))
	// Progress that states nothing of how far the job is, reports nothing.
	say(t, c, jobProgress, "job-1", "mark", map[string]any{"percentage": 70})
	say(t, c, jobComplete, "job-1", "mark", map[string]any{"result": map[string]any{"found": 3, "persisted": 2, "errors": 1}})
	got := followedWithin(t, followed, time.Second)
	if want := []string{"created job-1", "progress 10", "progress 60", "complete"}; !slices.Equal(got.kinds, want) {
		t.Fatalf("the follower gave %v, want %v", got.kinds, want)
	}
	// Its completion is the last of its events.
	last, ok := got.seen[len(got.seen)-1].(api.JobEventComplete[api.MarkJobCompleteCommand])
	if !ok {
		t.Fatalf("the last event is a %T", got.seen[len(got.seen)-1])
	}
	if last.Data.JobId.String() != "job-1" || last.Data.ResourceId.String() != "res-1" || last.Data.Result == nil {
		t.Fatalf("the completion is %+v", last.Data)
	}
	var counts api.MarkJobDone
	if err := last.Data.Result.As(&counts); err != nil || counts.Found != 3 || counts.Persisted != 2 || counts.Errors == nil || *counts.Errors != 1 {
		t.Fatalf("the completion's result reads as %+v (%v)", counts, err)
	}
	if asked := requestsOn(fake, jobStatus); len(asked) != 0 {
		t.Fatalf("a job heard from was asked for its status %d times", len(asked))
	}
}

// The id is what Job.Cancel names: the queue's answer to the job's creation,
// a follower's first event.
func TestAJobIsNamedBeforeAnythingElseOfItIsGiven(t *testing.T) {
	t.Parallel()
	c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
	followed := following(highlighting(t, c).Events(context.Background()))
	created(t, fake, 1)
	say(t, c, jobComplete, "job-1", "mark", nil)
	got := followedWithin(t, followed, time.Second)
	if len(got.kinds) == 0 || got.kinds[0] != "created job-1" {
		t.Fatalf("the follower gave %v first", got.kinds)
	}
	first, err := json.Marshal(got.seen[0])
	if err != nil {
		t.Fatal(err)
	}
	if string(first) != `{"kind":"created","data":{"jobId":"job-1"}}` {
		t.Fatalf("the first event is written %s", first)
	}
}

func TestWaitedForAJobGivesItsCompletion(t *testing.T) {
	t.Parallel()
	c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
	waited := waiting(highlighting(t, c))
	created(t, fake, 1)
	say(t, c, jobProgress, "job-1", "mark", progressOf(10))
	say(t, c, jobComplete, "job-1", "mark", map[string]any{"result": map[string]any{"found": 2, "persisted": 2}})
	got := waitedWithin(t, waited, time.Second)
	if got.err != nil {
		t.Fatal(got.err)
	}
	// The completion itself: a mark job's, whose result is what a mark job reports.
	if got.done.JobId.String() != "job-1" || got.done.JobType != api.MarkJobCompleteCommandJobTypeMark || got.done.ResourceId.String() != "res-1" || got.done.Result == nil {
		t.Fatalf("the completion is %+v", got.done)
	}
	var counts api.MarkJobDone
	if err := got.done.Result.As(&counts); err != nil || counts.Found != 2 || counts.Persisted != 2 {
		t.Fatalf("the result reads as %+v (%v)", counts, err)
	}
}

func TestWhatAMarkJobReportsIsItsCountsOrADecline(t *testing.T) {
	t.Parallel()
	for name, result := range map[string]map[string]any{
		"counts":    {"found": 4, "persisted": 3},
		"a decline": {"declined": true, "reason": "encrypted"},
	} {
		t.Run(name, func(t *testing.T) {
			t.Parallel()
			c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
			waited := waiting(highlighting(t, c))
			created(t, fake, 1)
			say(t, c, jobComplete, "job-1", "mark", map[string]any{"result": result})
			got := waitedWithin(t, waited, time.Second)
			if got.err != nil || got.done.Result == nil {
				t.Fatalf("the completion is %+v (%v)", got.done, got.err)
			}
			written, err := got.done.Result.MarshalJSON()
			if err != nil || !reflect.DeepEqual(normal(t, json.RawMessage(written)), normal(t, result)) {
				t.Fatalf("the result is %s, want %v", written, result)
			}
		})
	}
}

func TestWaitedForAGenerationGivesTheResourceItMade(t *testing.T) {
	t.Parallel()
	c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
	waited := waiting(generation(t, c, nil, nil))
	created(t, fake, 1)
	var made map[string]any
	if err := json.Unmarshal([]byte(generated), &made); err != nil {
		t.Fatal(err)
	}
	say(t, c, jobComplete, "job-1", "yield", map[string]any{"result": made})
	got := waitedWithin(t, waited, time.Second)
	if got.err != nil || got.done.JobType != api.YieldJobCompleteCommandJobTypeYield || got.done.Result == nil {
		t.Fatalf("the completion is %+v (%v)", got.done, got.err)
	}
	var done api.YieldJobDone
	if err := got.done.Result.As(&done); err != nil || done.ResourceId.String() != "res-summary" || done.ResourceName != "A summary" || done.Truncated {
		t.Fatalf("the result reads as %+v (%v)", done, err)
	}
}

func TestADelegationIsWaitedForOrRangedOverAndOnce(t *testing.T) {
	t.Parallel()
	c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
	read := highlighting(t, c)
	followed := following(read.Events(context.Background()))
	created(t, fake, 1)
	say(t, c, jobComplete, "job-1", "mark", nil)
	if got := followedWithin(t, followed, time.Second); !slices.Equal(got.kinds, []string{"created job-1", "complete"}) {
		t.Fatalf("the follower gave %v", got.kinds)
	}
	if _, err := read.Wait(context.Background()); err == nil {
		t.Fatal("a delegation ranged over is waited for too")
	}
	if !rangingPanics(read) {
		t.Fatal("a delegation ranged over is ranged over again")
	}

	fake.QueueReply(jobCreate, json.RawMessage(`{"jobId":"job-1"}`))
	awaited := highlighting(t, c)
	waited := waiting(awaited)
	created(t, fake, 2)
	if !rangingPanics(awaited) {
		t.Fatal("a delegation waited for is ranged over too")
	}
	say(t, c, jobComplete, "job-1", "mark", nil)
	if got := waitedWithin(t, waited, time.Second); got.err != nil {
		t.Fatal(got.err)
	}
	// Each was one job, created once.
	if n := len(requestsOn(fake, jobCreate)); n != 2 {
		t.Fatalf("two delegations created %d jobs", n)
	}
}

// rangingPanics reports whether ranging over d panics, as ranging over a
// delegation already consumed does.
func rangingPanics[C api.JobCompleteCommandMember](d *xynolog.Delegation[C]) (panicked bool) {
	defer func() { panicked = recover() != nil }()
	for range d.Events(context.Background()) {
	}
	return false
}

func TestNothingIsSentUntilADelegationIsWaitedForOrRangedOver(t *testing.T) {
	t.Parallel()
	synctest.Test(t, func(t *testing.T) {
		c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
		highlighting(t, c)
		time.Sleep(50 * time.Millisecond)
		if sent := fake.Emitted(); len(sent) != 0 {
			t.Fatalf("a delegation nobody consumed sent %d frames", len(sent))
		}
	})
}

func TestFramesThatArriveBeforeTheJobsIdIsKnownAreKeptAndHandledInTheOrderTheyCame(t *testing.T) {
	t.Parallel()
	synctest.Test(t, func(t *testing.T) {
		c, fake := jobWorld(t, false, xynolog.DefaultClientTiming())
		followed := following(highlighting(t, c).Events(context.Background()))
		request := created(t, fake, 1)
		say(t, c, jobProgress, "job-1", "mark", progressOf(10))
		say(t, c, jobProgress, "job-2", "mark", progressOf(99))
		say(t, c, jobComplete, "job-1", "mark", nil)
		time.Sleep(50 * time.Millisecond)
		select {
		case got := <-followed:
			t.Fatalf("the follower ended before its job was named: %v", got.kinds)
		default:
		}
		fake.Deliver(xynolog.Frame{Channel: bus.JobCreate.Result().Channel(), Envelope: api.Envelope{CorrelationId: request.CorrelationId}, Payload: json.RawMessage(`{"response":{"jobId":"job-1"}}`)})
		if got := followedWithin(t, followed, time.Second); !slices.Equal(got.kinds, []string{"created job-1", "progress 10", "complete"}) {
			t.Fatalf("the follower gave %v", got.kinds)
		}
	})
}

func TestASilentJobIsAskedForItsStatusUntilItsStatusIsAnEnd(t *testing.T) {
	t.Parallel()
	synctest.Test(t, func(t *testing.T) {
		silence, poll := 200*time.Millisecond, 300*time.Millisecond
		c, fake := jobWorld(t, true, jobTiming(silence, poll))
		fake.QueueReply(jobStatus, statusOf(t, "running", nil), statusOf(t, "complete", nil))
		followed := following(highlighting(t, c).Events(context.Background()))
		created(t, fake, 1)
		time.Sleep(silence / 2)
		if asked := requestsOn(fake, jobStatus); len(asked) != 0 {
			t.Fatalf("a job asked for its status before its silence: %d times", len(asked))
		}
		waitUntil(t, "the first status ask", time.Second, func() bool { return len(requestsOn(fake, jobStatus)) >= 1 })
		first := time.Now()
		if asked := requestsOn(fake, jobStatus)[0]; !reflect.DeepEqual(normal(t, asked.Payload), map[string]any{"jobId": "job-1"}) {
			t.Fatalf("the status ask sent %v", normal(t, asked.Payload))
		}
		got := followedWithin(t, followed, 2*time.Second)
		// The second ask comes a poll after the first, and not before.
		if since := time.Since(first); since < poll/2 {
			t.Fatalf("the second status ask came %s after the first, before its poll of %s", since, poll)
		}
		if !slices.Equal(got.kinds, []string{"created job-1", "complete"}) {
			t.Fatalf("the follower gave %v", got.kinds)
		}
		if asked := requestsOn(fake, jobStatus); len(asked) != 2 {
			t.Fatalf("the status was asked for %d times, want 2", len(asked))
		}
		// What the stream did not carry, from the status: which says what the job was, and the follower knows what it was about.
		done, ok := got.seen[1].(api.JobEventComplete[api.MarkJobCompleteCommand])
		if !ok || done.Data.JobId.String() != "job-1" || done.Data.ResourceId.String() != "res-1" || done.Data.JobType != api.MarkJobCompleteCommandJobTypeMark || done.Data.Result != nil {
			t.Fatalf("the completion learned from the status is %+v", got.seen[1])
		}
	})
}

func TestAStatusCarriesTheResultItsJobWasStoredWithAndAnEmptyOneIsNone(t *testing.T) {
	t.Parallel()
	for name, c := range map[string]struct {
		result map[string]any
		reads  bool
	}{
		"stored": {map[string]any{"found": 3, "persisted": 2}, true},
		"empty":  {map[string]any{}, false},
	} {
		t.Run(name, func(t *testing.T) {
			t.Parallel()
			client, fake := jobWorld(t, true, jobTiming(50*time.Millisecond, 50*time.Millisecond))
			fake.QueueReply(jobStatus, statusOf(t, "complete", map[string]any{"result": c.result}))
			got := followedWithin(t, following(highlighting(t, client).Events(context.Background())), 2*time.Second)
			if !slices.Equal(got.kinds, []string{"created job-1", "complete"}) {
				t.Fatalf("the follower gave %v", got.kinds)
			}
			done := got.seen[1].(api.JobEventComplete[api.MarkJobCompleteCommand])
			if (done.Data.Result != nil) != c.reads {
				t.Fatalf("the completion's result is %v, want one: %v", done.Data.Result, c.reads)
			}
			if c.reads {
				var counts api.MarkJobDone
				if err := done.Data.Result.As(&counts); err != nil || counts.Found != 3 || counts.Persisted != 2 {
					t.Fatalf("the result reads as %+v (%v)", counts, err)
				}
			}
		})
	}
}

func TestACompletionHeardThatIsAnotherVerbsEndsTheFollowerAndIsNoFailureOfTheJob(t *testing.T) {
	t.Parallel()
	c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
	waited := waiting(highlighting(t, c))
	created(t, fake, 1)
	var made map[string]any
	if err := json.Unmarshal([]byte(generated), &made); err != nil {
		t.Fatal(err)
	}
	// The job that was delegated is a mark job, and this says a yield job completed.
	say(t, c, jobComplete, "job-1", "yield", map[string]any{"result": made})
	got := waitedWithin(t, waited, time.Second)
	var ended *xynolog.TransportError
	if !errors.As(got.err, &ended) || ended.Code != api.TransportErrorCodeError || !strings.Contains(ended.Message, "is a yield job's, and the job delegated is a mark job") {
		t.Fatalf("the follower ended with %v", got.err)
	}
	var failed *xynolog.JobError
	if errors.As(got.err, &failed) {
		t.Fatal("an answer that is not the protocol's is said to be the job's failure")
	}
	if asked := requestsOn(fake, jobCancel); len(asked) != 0 {
		t.Fatalf("its cancellation was asked for %d times", len(asked))
	}
}

func TestAStatusWhoseCompletionIsNotTheVerbsEndsTheFollowerAndIsNoFailureOfTheJob(t *testing.T) {
	t.Parallel()
	var made map[string]any
	if err := json.Unmarshal([]byte(generated), &made); err != nil {
		t.Fatal(err)
	}
	for _, c := range []struct {
		name      string
		delegated api.JobType
		answered  string
		said      map[string]any
	}{
		{"a mark job, and the status is a yield job's", api.JobTypeMark, "yield", nil},
		{"a mark job, and the status is a yield job's with its result", api.JobTypeMark, "yield", map[string]any{"result": made}},
		{"a mark job, and the result is a generation's", api.JobTypeMark, "mark", map[string]any{"result": made}},
		{"a yield job, and the status is a mark job's", api.JobTypeYield, "mark", nil},
		{"a yield job, and the result is a mark job's counts", api.JobTypeYield, "yield", map[string]any{"result": map[string]any{"found": 3, "persisted": 2}}},
	} {
		t.Run(c.name, func(t *testing.T) {
			t.Parallel()
			client, fake := jobWorld(t, true, jobTiming(50*time.Millisecond, 50*time.Millisecond))
			fake.QueueReply(jobStatus, statusOfA(t, c.answered, "complete", c.said))
			var kinds []string
			if c.delegated == api.JobTypeMark {
				kinds = followedWithin(t, following(highlighting(t, client).Events(context.Background())), 2*time.Second).kinds
			} else {
				kinds = followedWithin(t, following(generation(t, client, nil, nil).Events(context.Background())), 2*time.Second).kinds
			}
			// What the knowledge base answered is not the protocol's: no completion is made of it, and the job is not said to have failed.
			if !slices.Equal(kinds, []string{"created job-1", "error error"}) {
				t.Fatalf("the follower gave %v", kinds)
			}
		})
	}
}

func TestAStatusWhoseCompletionIsNotTheVerbsIsToldAsWhatItIs(t *testing.T) {
	t.Parallel()
	const carried = "words-of-what-the-job-made"
	c, fake := jobWorld(t, true, jobTiming(50*time.Millisecond, 50*time.Millisecond))
	fake.QueueReply(jobStatus, statusOf(t, "complete", map[string]any{"result": map[string]any{"resourceId": "res-summary", "resourceName": carried, "truncated": false, "citations": 0, "citationsDropped": 0}}))
	got := waitedWithin(t, waiting(highlighting(t, c)), 2*time.Second)
	var ended *xynolog.TransportError
	if !errors.As(got.err, &ended) || ended.Code != api.TransportErrorCodeError {
		t.Fatalf("the follower ended with %v", got.err)
	}
	// It is said by what it lacks, and in none of the words of what the job made.
	if ended.Message != "The status of job job-1 is not a completed mark job's: its `result` is malformed" {
		t.Fatalf("it is told as %q", ended.Message)
	}
	if strings.Contains(ended.Message, carried) {
		t.Fatal("it is told in the words of what the job made")
	}
}

func TestEveryFrameOfTheJobStartsTheSilenceAgain(t *testing.T) {
	t.Parallel()
	synctest.Test(t, func(t *testing.T) {
		silence := 300 * time.Millisecond
		c, fake := jobWorld(t, true, jobTiming(silence, silence))
		refuseStatusAsks(fake, peerUnavailable)
		followed := following(highlighting(t, c).Events(context.Background()))
		created(t, fake, 1)
		time.Sleep(200 * time.Millisecond)
		say(t, c, jobProgress, "job-1", "mark", progressOf(10))
		time.Sleep(200 * time.Millisecond)
		if asked := requestsOn(fake, jobStatus); len(asked) != 0 {
			t.Fatalf("a job heard from %s ago was asked for its status", 200*time.Millisecond)
		}
		waitUntil(t, "the first status ask", time.Second, func() bool { return len(requestsOn(fake, jobStatus)) >= 1 })
		// A status that could not be had for a while is asked for again at the next poll.
		waitUntil(t, "the second status ask", time.Second, func() bool { return len(requestsOn(fake, jobStatus)) >= 2 })
		select {
		case got := <-followed:
			t.Fatalf("the follower ended on a status it could not have: %v", got.kinds)
		default:
		}
		c.Close()
		if got := followedWithin(t, followed, time.Second); !slices.Equal(got.kinds, []string{"created job-1", "progress 10", "error bus.closed"}) {
			t.Fatalf("the follower gave %v", got.kinds)
		}
	})
}

// peerUnavailable is a bus refusal that the service that answers is not
// connected yet: one the follow rule asks again at.
const peerUnavailable = `{"code":"peer-unavailable","message":"no queue is connected yet"}`

// refuseStatusAsks has the gateway refuse every job:status-requested with
// failure.
func refuseStatusAsks(fake *xynologtest.FaultyTransport, failure string) {
	fake.RefuseWhen(func(operation bus.Channel, _ json.RawMessage) json.RawMessage {
		if operation == jobStatus {
			return json.RawMessage(failure)
		}
		return nil
	})
}

// A status ask that fails with a code the follow rule names is asked again at
// the next poll, and the follower learns the job's end from the status it
// then has.
func TestAStatusAskThatMayPassIsAskedAgainAtTheNextPoll(t *testing.T) {
	t.Parallel()
	poll := 100 * time.Millisecond
	c, fake := jobWorld(t, true, jobTiming(poll, poll))
	asks := 0
	fake.RefuseWhen(func(operation bus.Channel, _ json.RawMessage) json.RawMessage {
		if operation != jobStatus {
			return nil
		}
		if asks++; asks == 1 {
			return json.RawMessage(peerUnavailable)
		}
		return nil
	})
	fake.QueueReply(jobStatus, statusOf(t, "complete", nil))
	followed := following(highlighting(t, c).Events(context.Background()))
	created(t, fake, 1)
	if got := followedWithin(t, followed, time.Second); !slices.Equal(got.kinds, []string{"created job-1", "complete"}) {
		t.Fatalf("the follower gave %v", got.kinds)
	}
	if asked := requestsOn(fake, jobStatus); len(asked) != 2 {
		t.Fatalf("the status was asked for %d times, want 2", len(asked))
	}
}

// A status ask that fails with a code the follow rule does not name ends the
// follower with that failure, its code a DelegationFailureCode, and the job
// is not cancelled: asking again cannot mend it.
func TestAStatusAskThatCannotPassEndsTheFollowerAndNotTheJob(t *testing.T) {
	t.Parallel()
	poll := 100 * time.Millisecond
	c, fake := jobWorld(t, true, jobTiming(poll, poll))
	refuseStatusAsks(fake, `{"message":"no job job-1 is held"}`)
	got := waitedWithin(t, waiting(highlighting(t, c)), time.Second)
	var ended xynolog.DelegationFailure
	if !errors.As(got.err, &ended) || ended.DelegationFailureCode() != api.DelegationFailureCodeOfBusRequest(api.BusRequestErrorCodeRejected) {
		t.Fatalf("the follower ended with %v", got.err)
	}
	if asked := requestsOn(fake, jobStatus); len(asked) != 1 {
		t.Fatalf("the status was asked for %d times, want 1", len(asked))
	}
	if cancelled := requestsOn(fake, jobCancel); len(cancelled) != 0 {
		t.Fatalf("the job was asked to be cancelled %d times", len(cancelled))
	}
}

func TestAStatusThatIsAnEndAndNoCompletionEndsTheFollowerWithIt(t *testing.T) {
	t.Parallel()
	for _, c := range []struct {
		name, of string
		more     map[string]any
		code     api.JobErrorCode
		message  string
	}{
		{"failed", "failed", map[string]any{"error": "the worker gave up"}, api.JobErrorCodeFailed, "the worker gave up"},
		{"cancelled", "cancelled", nil, api.JobErrorCodeCancelled, "The job was cancelled"},
	} {
		t.Run(c.name, func(t *testing.T) {
			t.Parallel()
			client, fake := jobWorld(t, true, jobTiming(50*time.Millisecond, 50*time.Millisecond))
			fake.QueueReply(jobStatus, statusOf(t, c.of, c.more))
			got := waitedWithin(t, waiting(highlighting(t, client)), 2*time.Second)
			var ended *xynolog.JobError
			if !errors.As(got.err, &ended) || ended.Code != c.code || ended.Message != c.message || ended.JobID.String() != "job-1" {
				t.Fatalf("the follower ended with %v", got.err)
			}
		})
	}
}

func TestAFailureTheQueueWillRetryIsReportedAndFollowedPast(t *testing.T) {
	t.Parallel()
	synctest.Test(t, func(t *testing.T) {
		silence := 100 * time.Millisecond
		c, fake := jobWorld(t, true, jobTiming(silence, silence))
		followed := following(highlighting(t, c).Events(context.Background()))
		created(t, fake, 1)
		say(t, c, jobFail, "job-1", "mark", map[string]any{"error": "a blip", "willRetry": true})
		// The attempt that died is not asked about, however long the next takes.
		time.Sleep(3*silence + 50*time.Millisecond)
		if asked := requestsOn(fake, jobStatus); len(asked) != 0 {
			t.Fatalf("the attempt that died was asked about %d times", len(asked))
		}
		say(t, c, jobProgress, "job-1", "mark", progressOf(60))
		say(t, c, jobComplete, "job-1", "mark", nil)
		got := followedWithin(t, followed, time.Second)
		if !slices.Equal(got.kinds, []string{"created job-1", "failed", "progress 60", "complete"}) {
			t.Fatalf("the follower gave %v", got.kinds)
		}
		if setback, ok := got.seen[1].(api.JobEventFailed[api.MarkJobCompleteCommand]); !ok || setback.Data.Error != "a blip" {
			t.Fatalf("the setback is %+v", got.seen[1])
		}
	})
}

// concluded is what the dispatcher's job:conclude says of a job of outcome
// beside what every frame of a job does, and more.
func concluded(outcome string, more map[string]any) map[string]any {
	said := map[string]any{"outcome": outcome, "requester": "did:web:example.org:users:alice"}
	for name, value := range more {
		said[name] = value
	}
	return said
}

func TestACancellationTheDispatcherAnnouncesEndsTheFollowerOfItsJobAlone(t *testing.T) {
	t.Parallel()
	synctest.Test(t, func(t *testing.T) {
		c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
		followed := following(highlighting(t, c).Events(context.Background()))
		created(t, fake, 1)
		cancelled := concluded("cancelled", map[string]any{"cancelledBy": "did:web:example.org:users:alice"})
		say(t, c, jobConclude, "job-2", "mark", cancelled)
		say(t, c, jobProgress, "job-1", "mark", progressOf(10))
		say(t, c, jobConclude, "job-1", "mark", cancelled)
		got := followedWithin(t, followed, time.Second)
		if !slices.Equal(got.kinds, []string{"created job-1", "progress 10", "error job.cancelled"}) {
			t.Fatalf("the follower gave %v", got.kinds)
		}
		if asked := requestsOn(fake, jobStatus); len(asked) != 0 {
			t.Fatalf("a job said to be cancelled was asked for its status %d times", len(asked))
		}
	})
}

// The conclusion of a job whose worker went silent is the job:fail it stands
// for: a setback says what a job:fail names and nothing else, and one that is
// final ends the follower with its class.
func TestTheConclusionOfASilentWorkersJobIsReadAsTheFailureItStandsFor(t *testing.T) {
	t.Parallel()
	synctest.Test(t, func(t *testing.T) {
		silence := 100 * time.Millisecond
		c, fake := jobWorld(t, true, jobTiming(silence, silence))
		waited := following(highlighting(t, c).Events(context.Background()))
		created(t, fake, 1)
		swept := func(attempt int, willRetry bool) map[string]any {
			return concluded("failed", map[string]any{"_userId": "did:web:example.org:services:dispatcher", "attempt": attempt, "error": "worker presumed dead", "failureClass": "transient", "willRetry": willRetry})
		}
		say(t, c, jobConclude, "job-1", "mark", swept(1, true))
		// The attempt that died is not asked about, however long the next takes.
		time.Sleep(3*silence + 50*time.Millisecond)
		if asked := requestsOn(fake, jobStatus); len(asked) != 0 {
			t.Fatalf("the attempt that died was asked about %d times", len(asked))
		}
		say(t, c, jobConclude, "job-1", "mark", swept(2, false))
		got := followedWithin(t, waited, time.Second)
		if !slices.Equal(got.kinds, []string{"created job-1", "failed", "error job.failed"}) {
			t.Fatalf("the follower gave %v", got.kinds)
		}
		setback, err := json.Marshal(got.seen[1])
		if err != nil {
			t.Fatal(err)
		}
		if want := `{"kind":"failed","data":{"_userId":"did:web:example.org:services:dispatcher","resourceId":"res-1","jobId":"job-1","jobType":"mark","attempt":1,"error":"worker presumed dead","failureClass":"transient","willRetry":true}}`; string(setback) != want {
			t.Fatalf("the setback is written %s, want %s", setback, want)
		}
		var ended *xynolog.JobError
		if !errors.As(got.failure, &ended) || ended.Message != "worker presumed dead" || ended.FailureClass == nil || *ended.FailureClass != api.FailureClassTransient {
			t.Fatalf("the follower ended with %v", got.failure)
		}
	})
}

func TestAFailureThatIsFinalEndsTheFollowerAndOneThatDoesNotSayIsFinal(t *testing.T) {
	t.Parallel()
	for name, said := range map[string]map[string]any{
		"it says it will not be tried again": {"willRetry": false},
		"it does not say":                    {},
	} {
		t.Run(name, func(t *testing.T) {
			t.Parallel()
			c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
			waited := waiting(highlighting(t, c))
			created(t, fake, 1)
			failure := map[string]any{"error": "the budget is spent"}
			for name, value := range said {
				failure[name] = value
			}
			say(t, c, jobFail, "job-1", "mark", failure)
			got := waitedWithin(t, waited, time.Second)
			var ended *xynolog.JobError
			if !errors.As(got.err, &ended) || ended.Code != api.JobErrorCodeFailed || ended.Message != "the budget is spent" || ended.JobID.String() != "job-1" {
				t.Fatalf("the follower ended with %v", got.err)
			}
		})
	}
}

func TestAnOptionOfAJobGivenAsNothingIsNotSent(t *testing.T) {
	t.Parallel()
	c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
	fake.QueueReply(jobCreate, json.RawMessage(`{"jobId":"job-2"}`))
	var params api.MarkJobParams
	density := 1.5
	if err := params.From(api.CommentingJobParams{Motivation: api.CommentingJobParamsMotivationCommenting, Density: &density}); err != nil {
		t.Fatal(err)
	}
	commenting := waiting(c.Mark.Delegate(resourceOf(t, "res-1"), params))
	created(t, fake, 1)
	// What the context holds deeper is sent as it came: a null that came is a null that goes.
	came := `{"focus":{"kind":"resource","resource":{"@context":"https://schema.org","@id":"res-1","name":"A resource","description":null,"representations":[]}},"graph":{"nodes":[],"edges":[]},"metadata":{}}`
	var asked api.GenerationJobParams
	if err := json.Unmarshal([]byte(`{"title":"A summary","storageUri":"file://a-summary.md","context":`+came+`}`), &asked); err != nil {
		t.Fatal(err)
	}
	generating := waiting(c.Yield.Delegate(asked, nil))
	created(t, fake, 2)
	var cameAs map[string]any
	if err := json.Unmarshal([]byte(came), &cameAs); err != nil {
		t.Fatal(err)
	}
	var sent []any
	for _, request := range requestsOn(fake, jobCreate) {
		sent = append(sent, normal(t, request.Payload))
	}
	want := []any{
		map[string]any{"jobType": "mark", "resourceId": "res-1", "params": map[string]any{"motivation": "commenting", "density": 1.5}},
		map[string]any{"jobType": "yield", "params": map[string]any{"title": "A summary", "storageUri": "file://a-summary.md", "context": cameAs}},
	}
	if !reflect.DeepEqual(sent, want) {
		t.Fatalf("job:create sent\n %v\nwant\n %v", sent, want)
	}
	say(t, c, jobComplete, "job-1", "mark", nil)
	say(t, c, jobComplete, "job-2", "yield", nil)
	if got := waitedWithin(t, commenting, time.Second); got.err != nil {
		t.Fatal(got.err)
	}
	if got := waitedWithin(t, generating, time.Second); got.err != nil {
		t.Fatal(got.err)
	}
}

func TestAJobWhoseCreationIsRefusedIsItsFollowersFailure(t *testing.T) {
	t.Parallel()
	c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
	fake.RefuseWhen(func(operation bus.Channel, _ json.RawMessage) json.RawMessage {
		if operation == jobCreate {
			return json.RawMessage(`{"message":"the queue refused it"}`)
		}
		return nil
	})
	got := waitedWithin(t, waiting(highlighting(t, c)), time.Second)
	var refused *xynolog.BusRequestError
	if !errors.As(got.err, &refused) || refused.Code != api.BusRequestErrorCodeRejected {
		t.Fatalf("the follower ended with %v", got.err)
	}
}

// A job whose parameters do not encode is never created: its follower ends
// with a transport error coded error, as a payload that does not encode is
// refused anywhere, and nothing is sent.
func TestAJobWhoseParametersDoNotEncodeIsItsFollowersFailureAndNothingIsSent(t *testing.T) {
	t.Parallel()
	c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
	var params api.GenerationJobParams
	if err := json.Unmarshal([]byte(`{"title":"A summary","storageUri":"file://a-summary.md","context":`+followContext+`}`), &params); err != nil {
		t.Fatal(err)
	}
	unencodable := math.NaN()
	params.Temperature = &unencodable
	for name, ended := range map[string]error{
		"mark":  waitedWithin(t, waiting(c.Mark.Delegate(resourceOf(t, "res-1"), api.MarkJobParams{})), time.Second).err,
		"yield": waitedWithin(t, waiting(c.Yield.Delegate(params, nil)), time.Second).err,
	} {
		var refused *xynolog.TransportError
		if !errors.As(ended, &refused) || refused.Code != api.TransportErrorCodeError {
			t.Errorf("%s: the follower ended with %v", name, ended)
		}
	}
	if sent := fake.Emitted(); len(sent) != 0 {
		t.Fatalf("a job whose parameters do not encode sent %d frames", len(sent))
	}
}

// A job:created naming no job lacks a member its schema requires, and is
// refused as it is decoded: its follower ends with the refusal, where it
// would otherwise wait for a job it can never recognise.
func TestACreationThatNamesNoJobIsItsFollowersFailure(t *testing.T) {
	t.Parallel()
	c, _ := creatingWorld(t, json.RawMessage(`{}`), xynolog.DefaultClientTiming())
	got := waitedWithin(t, waiting(highlighting(t, c)), time.Second)
	var ended *xynolog.TransportError
	if !errors.As(got.err, &ended) || ended.Code != api.TransportErrorCodeError || !strings.Contains(ended.Message, "response.jobId") {
		t.Fatalf("the follower ended with %v", got.err)
	}
}

// A frame that is not its channel's is no word of any job: one that lacks a
// member its schema requires, and a completion whose result is not its
// verb's, are each reported as refused, naming the first fault of its
// payload, and the job is followed past them.
func TestAFrameThatIsNotItsChannelsIsReportedAsRefusedAndFollowedPast(t *testing.T) {
	t.Parallel()
	c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
	followed := following(highlighting(t, c).Events(context.Background()))
	created(t, fake, 1)
	var made map[string]any
	if err := json.Unmarshal([]byte(generated), &made); err != nil {
		t.Fatal(err)
	}
	encoded, err := json.Marshal(map[string]any{"jobId": "job-1", "jobType": "mark"})
	if err != nil {
		t.Fatal(err)
	}
	// A completion with no resource, and one whose result is a generation's.
	c.Bus.Deliver(xynolog.Frame{Channel: jobComplete, Payload: encoded})
	say(t, c, jobComplete, "job-1", "mark", map[string]any{"result": made})
	say(t, c, jobComplete, "job-1", "mark", map[string]any{"result": map[string]any{"found": 1, "persisted": 1}})
	got := followedWithin(t, followed, time.Second)
	if want := []string{"created job-1", "refused job:complete payload.resourceId lacks", "refused job:complete payload.result.found lacks", "complete"}; !slices.Equal(got.kinds, want) {
		t.Fatalf("the follower gave %v, want %v", got.kinds, want)
	}
	done := got.seen[3].(api.JobEventComplete[api.MarkJobCompleteCommand])
	var counts api.MarkJobDone
	if err := done.Data.Result.As(&counts); err != nil || counts.Found != 1 {
		t.Fatalf("the completion followed is %+v (%v)", counts, err)
	}
}

// A frame of the lifecycle its reading refused names no job: it is reported
// once the job is named, in the order it came among the job's frames,
// naming its channel, member and reason and nothing more; and one that
// comes after the job's end is not reported.
func TestARefusedFrameOfTheLifecycleIsReportedOnceTheJobIsNamedInTheOrderItCame(t *testing.T) {
	t.Parallel()
	synctest.Test(t, func(t *testing.T) {
		c, fake := jobWorld(t, false, xynolog.DefaultClientTiming())
		followed := following(highlighting(t, c).Events(context.Background()))
		request := created(t, fake, 1)
		// One its transport refused, and one whose payload is not its channel's.
		c.Bus.DeliverRefusal(&api.FrameRefusal{Channel: string(jobFail), Member: "payload.error", Reason: api.FrameRefusalReasonLacks, Payload: json.RawMessage(`{"jobId":"job-1"}`)})
		say(t, c, jobProgress, "job-1", "mark", progressOf(10))
		c.Bus.Deliver(xynolog.Frame{Channel: jobProgress, Payload: json.RawMessage(`{"resourceId":"res-1","jobType":"mark","percentage":20}`)})
		time.Sleep(50 * time.Millisecond)
		select {
		case got := <-followed:
			t.Fatalf("the follower ended before its job was named: %v", got.kinds)
		default:
		}
		fake.Deliver(xynolog.Frame{Channel: bus.JobCreate.Result().Channel(), Envelope: api.Envelope{CorrelationId: request.CorrelationId}, Payload: json.RawMessage(`{"response":{"jobId":"job-1"}}`)})
		say(t, c, jobComplete, "job-1", "mark", nil)
		c.Bus.DeliverRefusal(&api.FrameRefusal{Channel: string(jobComplete), Member: "payload.jobId", Reason: api.FrameRefusalReasonLacks})
		got := followedWithin(t, followed, time.Second)
		if want := []string{"created job-1", "refused job:fail payload.error lacks", "progress 10", "refused job:report-progress payload.jobId lacks", "complete"}; !slices.Equal(got.kinds, want) {
			t.Fatalf("the follower gave %v, want %v", got.kinds, want)
		}
		written, err := json.Marshal(got.seen[1])
		if err != nil {
			t.Fatal(err)
		}
		if string(written) != `{"kind":"refused","data":{"channel":"job:fail","member":"payload.error","reason":"lacks"}}` {
			t.Fatalf("a refused frame is written %s", written)
		}
	})
}

// A refused frame is no word of the job: the silence it comes in goes on
// being counted, and the job's status is asked for when it ends.
func TestARefusedFrameDoesNotStartTheSilenceAgain(t *testing.T) {
	t.Parallel()
	synctest.Test(t, func(t *testing.T) {
		silence := 600 * time.Millisecond
		c, fake := jobWorld(t, true, jobTiming(silence, time.Minute))
		fake.QueueReply(jobStatus, statusOf(t, "complete", nil))
		followed := following(highlighting(t, c).Events(context.Background()))
		created(t, fake, 1)
		time.Sleep(400 * time.Millisecond)
		c.Bus.DeliverRefusal(&api.FrameRefusal{Channel: string(jobComplete), Member: "payload.jobId", Reason: api.FrameRefusalReasonLacks})
		// Started again, the silence would end 600ms from here.
		waitUntil(t, "the status ask the silence owes", 400*time.Millisecond, func() bool { return len(requestsOn(fake, jobStatus)) >= 1 })
		if got := followedWithin(t, followed, time.Second); !slices.Equal(got.kinds, []string{"created job-1", "refused job:complete payload.jobId lacks", "complete"}) {
			t.Fatalf("the follower gave %v", got.kinds)
		}
	})
}

// Nor does a refused frame start a generation's stall deadline again.
func TestARefusedFrameDoesNotStartTheStallDeadlineAgain(t *testing.T) {
	t.Parallel()
	synctest.Test(t, func(t *testing.T) {
		c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
		stall := 600 * time.Millisecond
		followed := following(generation(t, c, new(int(stall.Milliseconds())), nil).Events(context.Background()))
		created(t, fake, 1)
		start := time.Now()
		time.Sleep(400 * time.Millisecond)
		c.Bus.DeliverRefusal(&api.FrameRefusal{Channel: string(jobProgress), Member: "payload.jobId", Reason: api.FrameRefusalReasonLacks})
		got := followedWithin(t, followed, 2*time.Second)
		if want := []string{"created job-1", "refused job:report-progress payload.jobId lacks", "error job.stalled"}; !slices.Equal(got.kinds, want) {
			t.Fatalf("the follower gave %v, want %v", got.kinds, want)
		}
		// Started again, the deadline would end 1000ms after the job was named.
		if ended := time.Since(start); ended >= stall+300*time.Millisecond {
			t.Fatalf("the generation stalled %s after it was named, and its deadline is %s", ended, stall)
		}
	})
}

// ── A generation, which may stall ───────────────────────────────────────

func TestAGenerationThatSaysNothingIsCancelledAndGivenUpOn(t *testing.T) {
	t.Parallel()
	synctest.Test(t, func(t *testing.T) {
		c, fake := jobWorld(t, true, jobTiming(50*time.Millisecond, 50*time.Millisecond))
		// Its status says it is running for as long as it is asked: only the deadline ends it.
		fake.QueueReply(jobStatus, statuses(statusOf(t, "running", nil), 100)...)
		stall := 600 * time.Millisecond
		waited := waiting(generation(t, c, new(int(stall.Milliseconds())), nil))
		sent := created(t, fake, 1)
		var payload map[string]json.RawMessage
		if err := json.Unmarshal(sent.Payload, &payload); err != nil {
			t.Fatal(err)
		}
		var members []string
		for name := range payload {
			members = append(members, name)
		}
		sort.Strings(members)
		if !slices.Equal(members, []string{"jobType", "params"}) {
			t.Fatalf("job:create sent %v", members)
		}
		time.Sleep(stall / 2)
		select {
		case got := <-waited:
			t.Fatalf("the generation was given up on before its deadline: %v", got.err)
		default:
		}
		if asked := requestsOn(fake, jobCancel); len(asked) != 0 {
			t.Fatalf("its cancellation was asked for before its deadline")
		}
		got := waitedWithin(t, waited, 2*time.Second)
		var ended *xynolog.JobError
		if !errors.As(got.err, &ended) || ended.Code != api.JobErrorCodeStalled || ended.JobID.String() != "job-1" {
			t.Fatalf("the follower ended with %v", got.err)
		}
		if ended.Message != "The job stalled: nothing was heard of it within 600ms" {
			t.Fatalf("the stall is told as %q", ended.Message)
		}
		waitUntil(t, "the cancellation", time.Second, func() bool { return len(requestsOn(fake, jobCancel)) == 1 })
		if asked := requestsOn(fake, jobCancel)[0]; !reflect.DeepEqual(normal(t, asked.Payload), map[string]any{"jobId": "job-1"}) {
			t.Fatalf("the cancellation sent %v", normal(t, asked.Payload))
		}
	})
}

func TestAGenerationThatStallsBeforeItsJobIsKnownHasNothingToCancel(t *testing.T) {
	t.Parallel()
	synctest.Test(t, func(t *testing.T) {
		c, fake := jobWorld(t, false, xynolog.DefaultClientTiming())
		got := waitedWithin(t, waiting(generation(t, c, new(200), nil)), 2*time.Second)
		var ended *xynolog.JobError
		if !errors.As(got.err, &ended) || ended.Code != api.JobErrorCodeStalled || !ended.JobID.IsZero() {
			t.Fatalf("the follower ended with %v", got.err)
		}
		time.Sleep(50 * time.Millisecond)
		if asked := requestsOn(fake, jobCancel); len(asked) != 0 {
			t.Fatalf("a job nobody named was asked to be cancelled")
		}
	})
}

func TestWhatAGenerationSaysStartsItsStallDeadlineAgainAndASetbackIsFollowedPast(t *testing.T) {
	t.Parallel()
	synctest.Test(t, func(t *testing.T) {
		c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
		stall, step := 600*time.Millisecond, 350*time.Millisecond
		followed := following(generation(t, c, new(int(stall.Milliseconds())), nil).Events(context.Background()))
		created(t, fake, 1)
		time.Sleep(step)
		say(t, c, jobProgress, "job-1", "yield", progressOf(10))
		time.Sleep(step)
		// The setback was heard: a deadline left running would cancel the attempt that is coming.
		say(t, c, jobFail, "job-1", "yield", map[string]any{"error": "a blip", "willRetry": true})
		time.Sleep(step)
		select {
		case got := <-followed:
			t.Fatalf("the generation ended while it was heard from: %v", got.kinds)
		default:
		}
		if asked := requestsOn(fake, jobCancel); len(asked) != 0 {
			t.Fatal("a generation heard from was asked to be cancelled")
		}
		say(t, c, jobComplete, "job-1", "yield", nil)
		if got := followedWithin(t, followed, time.Second); !slices.Equal(got.kinds, []string{"created job-1", "progress 10", "failed", "complete"}) {
			t.Fatalf("the follower gave %v", got.kinds)
		}
		time.Sleep(stall + 100*time.Millisecond)
		if asked := requestsOn(fake, jobCancel); len(asked) != 0 {
			t.Fatal("a generation that completed was asked to be cancelled")
		}
	})
}

// On the test's own clock: the table's waits for a generation are minutes.
func TestAGenerationWaitsAsLongAsItsLengthAllowsWhenNoDeadlineIsStated(t *testing.T) {
	t.Parallel()
	synctest.Test(t, func(t *testing.T) {
		c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
		fake.QueueReply(jobStatus, statuses(statusOf(t, "running", nil), 100)...)
		// Four thousand tokens allow five minutes, past the floor of two.
		waited := waiting(generation(t, c, nil, new(4000)))
		created(t, fake, 1)
		time.Sleep(4 * time.Minute)
		select {
		case got := <-waited:
			t.Fatalf("the generation was given up on before its length allowed: %v", got.err)
		default:
		}
		got := waitedWithin(t, waited, 2*time.Minute)
		var ended *xynolog.JobError
		if !errors.As(got.err, &ended) || ended.Code != api.JobErrorCodeStalled || ended.Message != "The job stalled: nothing was heard of it within 300000ms" {
			t.Fatalf("the follower ended with %v", got.err)
		}
	})
}

// ── A client's waits, and its end ───────────────────────────────────────

func TestAClientToldOtherWaitsKeepsThem(t *testing.T) {
	t.Parallel()
	c, fake := jobWorld(t, true, jobTiming(50*time.Millisecond, 20*time.Millisecond))
	fake.QueueReply(jobStatus, statusOf(t, "complete", nil))
	// No clock is moved: a twentieth of a second is waited out.
	got := waitedWithin(t, waiting(highlighting(t, c)), time.Second)
	if got.err != nil || got.done.JobId.String() != "job-1" || got.done.Result != nil {
		t.Fatalf("the completion is %+v (%v)", got.done, got.err)
	}
}

func TestAClientThatClosesEndsTheJobsItWasFollowing(t *testing.T) {
	t.Parallel()
	synctest.Test(t, func(t *testing.T) {
		c, fake := jobWorld(t, true, xynolog.DefaultClientTiming())
		fake.QueueReply(jobCreate, json.RawMessage(`{"jobId":"job-2"}`))
		followed := following(highlighting(t, c).Events(context.Background()))
		created(t, fake, 1)
		waited := waiting(highlighting(t, c))
		created(t, fake, 2)
		// Its follower has named the first job by the time the client closes.
		time.Sleep(100 * time.Millisecond)
		c.Close()
		if got := followedWithin(t, followed, time.Second); !slices.Equal(got.kinds, []string{"created job-1", "error bus.closed"}) {
			t.Fatalf("the follower gave %v", got.kinds)
		}
		got := waitedWithin(t, waited, time.Second)
		var closed *xynolog.BusRequestError
		if !errors.As(got.err, &closed) || closed.Code != api.BusRequestErrorCodeClosed {
			t.Fatalf("the wait ended with %v", got.err)
		}
	})
}
