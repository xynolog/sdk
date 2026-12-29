package xynolog_test

// Job.Claim: a worker's claims and the jobs it comes to hold.
//
// The rules are protocol/contract/WORKER-CONTRACT.md's, and the worker
// conformance suite (protocol/conformance/worker) holds them on the wire. These
// are the same rules over a transport the test answers by hand, where a moment
// between two frames can be chosen, and those the suite leaves to an SDK's own
// tests: a client of several workers, an error cut to its longest, and a commit
// under way when its attempt ends. The stand-in dispatcher below keeps who
// holds what, and answers each claim with what a test offered, refused, or with
// nothing pending; the stand-in record answers each commit.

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

	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/trace/noop"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/internal/sampling"
	"github.com/xynolog/sdk/go/internal/timing"
	"github.com/xynolog/sdk/go/protocoldata"
	"github.com/xynolog/sdk/go/xynologtest"
)

// js is a JSON object, as a test writes one.
type js = map[string]any

// asWire is value as the wire has it: decoded JSON.
func asWire(value any) any {
	encoded, err := json.Marshal(value)
	if err != nil {
		panic(err)
	}
	var read any
	if err := json.Unmarshal(encoded, &read); err != nil {
		panic(err)
	}
	return read
}

// sameOnTheWire fails t unless got and want are one JSON value.
func sameOnTheWire(t *testing.T, what string, got, want any) {
	t.Helper()
	if !reflect.DeepEqual(asWire(got), asWire(want)) {
		gotten, _ := json.Marshal(got)
		wanted, _ := json.Marshal(want)
		t.Errorf("%s: got %s, want %s", what, gotten, wanted)
	}
}

// readAs is value, a JSON value, read as a T.
func readAs[T any](t *testing.T, value any) T {
	t.Helper()
	encoded, err := json.Marshal(value)
	if err != nil {
		t.Fatal(err)
	}
	var read T
	if err := json.Unmarshal(encoded, &read); err != nil {
		t.Fatalf("%s does not read: %v", encoded, err)
	}
	return read
}

var (
	registerWorkers = bus.JobRegisterWorkers.Request().Channel()
	jobClaim        = bus.JobClaim.Request().Channel()
	jobSettle       = bus.JobSettle.Request().Channel()
	markCommit      = bus.MarkCommit.Request().Channel()
	jobReached      = []bus.Channel{bus.JobReportProgress.Channel(), bus.JobCheckpoint.Channel(), jobSettle}
)

// queue is the dispatcher and the record a test stands in for.
//
// What a claim is offered is held by the worker that claimed it until its end
// is said, and each list of a client's workers is answered with what is held.
// The record acknowledges every commit a test gives it no failure to answer
// with. Whether an answer arrives is the wire's: a reply the schedule drops is
// one nobody got.
type queue struct {
	mu sync.Mutex
	// offered is what the next claims are answered with.
	offered []js
	// running is the jobs somebody holds.
	running []js
	// over is how each attempt's end was answered, by the job's id.
	over map[any]js
	// refusals is the failures the next requests of an operation are answered with.
	refusals map[bus.Channel][]js
}

func (q *queue) refuse(operation bus.Channel, _ json.RawMessage) json.RawMessage {
	q.mu.Lock()
	defer q.mu.Unlock()
	var refusal js
	if scripted := q.refusals[operation]; len(scripted) > 0 {
		refusal, q.refusals[operation] = scripted[0], scripted[1:]
	} else if operation == jobClaim && len(q.offered) == 0 {
		refusal = js{"message": "No pending job matches", "code": "none-pending"}
	} else {
		return nil
	}
	encoded, _ := json.Marshal(refusal)
	return encoded
}

func idIn(job js) any { return job["metadata"].(js)["id"] }

func (q *queue) answer(operation bus.Channel, payload json.RawMessage) (json.RawMessage, error) {
	q.mu.Lock()
	defer q.mu.Unlock()
	var asked js
	if err := json.Unmarshal(payload, &asked); err != nil {
		return nil, err
	}
	named := slices.IndexFunc(q.running, func(job js) bool { return idIn(job) == asked["jobId"] })
	var reply any
	switch operation {
	case registerWorkers:
		held := []js{}
		for _, job := range q.running {
			held = append(held, js{"jobId": idIn(job), "worker": job["worker"], "attempt": job["attempt"]})
		}
		reply = js{"held": held}
	case jobClaim:
		offered := q.offered[0]
		q.offered = q.offered[1:]
		if job, isJob := offered["job"].(js); isJob {
			job["worker"] = asked["worker"]
			q.running = append(q.running, job)
		}
		reply = offered
	case jobSettle:
		// An end that was answered already is answered alike.
		if named >= 0 {
			q.over[asked["jobId"]] = js{"accepted": true, "job": endedAs(q.running[named], asked)}
			q.running = slices.Delete(q.running, named, named+1)
		}
		reply = q.over[asked["jobId"]]
	case jobStatus:
		reply = q.running[named]
	case markCommit:
		ids := []any{}
		for _, annotation := range asked["annotations"].([]any) {
			ids = append(ids, annotation.(js)["id"])
		}
		reply = js{"persisted": len(ids), "annotationIds": ids}
	default:
		return nil, fmt.Errorf("nothing is scripted to answer %s", operation)
	}
	return json.Marshal(reply)
}

// endedAs is job, which somebody held, as the queue has it once its attempt has
// end.
func endedAs(job, end js) js {
	over := maps.Clone(job)
	metadata := maps.Clone(job["metadata"].(js))
	metadata["revision"] = asWire(metadata["revision"]).(float64) + 1
	over["metadata"] = metadata
	delete(over, "worker")
	delete(over, "heardAt")
	switch end["outcome"] {
	case "completed":
		over["status"], over["completedAt"] = "complete", "2026-01-01T00:01:00.000Z"
	case "failed":
		over["status"], over["completedAt"], over["error"] = "failed", "2026-01-01T00:01:00.000Z", end["error"]
	case "released":
		over["status"] = "pending"
		over["lastAttempt"] = js{"attempt": job["attempt"], "holder": job["holder"], "endedAt": "2026-01-01T00:01:00.000Z"}
		for _, ofAnAttempt := range []string{"attempt", "holder", "startedAt", "progress", "cancelRequested"} {
			delete(over, ofAnAttempt)
		}
	}
	return over
}

// queueWorld is a client over a wire whose far end is a queue's.
type queueWorld struct {
	t         *testing.T
	queue     *queue
	client    *xynolog.Client
	transport *xynologtest.FaultyTransport
}

var workersChannels = slices.Concat(xynolog.JobClaimChannels, xynolog.JobCommitChannels)

// queueWorldOf is a client whose stream names channels, the first requests of
// which each meet one of schedule. Every one after those is answered.
func queueWorldOf(t *testing.T, channels []bus.Channel, schedule ...xynologtest.FaultAction) *queueWorld {
	t.Helper()
	for range 2000 {
		schedule = append(schedule, xynologtest.Deliver{})
	}
	q := &queue{over: map[any]js{}, refusals: map[bus.Channel][]js{}}
	transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: channels, Schedule: schedule, MakeResponse: q.answer})
	transport.RefuseWhen(q.refuse)
	made := xynologtest.NewTestClient(xynologtest.TestClientConfig{Transport: transport, Timing: xynolog.DefaultClientTiming()})
	t.Cleanup(func() {
		made.Client.Close()
		transport.Close()
	})
	return &queueWorld{t, q, made.Client, transport}
}

// newQueueWorld is a client whose list of its workers is answered, and what
// befalls the reply to each claim, end and commit after it.
func newQueueWorld(t *testing.T, schedule ...xynologtest.FaultAction) *queueWorld {
	t.Helper()
	return queueWorldOf(t, workersChannels, append([]xynologtest.FaultAction{xynologtest.Deliver{}}, schedule...)...)
}

// withAQueue runs test in a world of its own, on a clock of its own.
func withAQueue(t *testing.T, test func(t *testing.T, w *queueWorld), schedule ...xynologtest.FaultAction) {
	t.Helper()
	synctest.Test(t, func(t *testing.T) { test(t, newQueueWorld(t, schedule...)) })
}

// offer has the next claims answered with jobs, one each.
func (w *queueWorld) offer(jobs ...js) {
	for _, job := range jobs {
		w.offerReply(js{"job": job})
	}
}

func (w *queueWorld) offerReply(reply js) {
	w.queue.mu.Lock()
	defer w.queue.mu.Unlock()
	w.queue.offered = append(w.queue.offered, readAs[js](w.t, reply))
}

// hold has the queue say that job, which somebody holds, is all that runs.
func (w *queueWorld) hold(job js) {
	w.queue.mu.Lock()
	defer w.queue.mu.Unlock()
	w.queue.running = []js{readAs[js](w.t, job)}
}

// refuse has the next requests of operation answered with failures, one each.
func (w *queueWorld) refuse(operation bus.Channel, failures ...js) {
	w.queue.mu.Lock()
	defer w.queue.mu.Unlock()
	w.queue.refusals[operation] = append(w.queue.refusals[operation], failures...)
}

func (w *queueWorld) claims(accepts ...api.JobFilter) *xynolog.Claims {
	return w.client.Job.Claim(xynolog.NewWorker(accepts, nil, nil), nil)
}

// announce has the queue say how job stands, to everyone.
func (w *queueWorld) announce(job js) { w.relay(js{"jobId": idIn(job), "job": job}) }

func (w *queueWorld) relay(announcement js) {
	w.transport.Deliver(xynolog.Frame{Channel: jobAnnounce, Payload: readAs[json.RawMessage](w.t, announcement)})
}

// refuseAnnouncement delivers what the worker's transport does in place of an
// announcement it could not read: one whose payload is no object.
func (w *queueWorld) refuseAnnouncement() {
	w.transport.DeliverRefusal(&api.FrameRefusal{Channel: string(jobAnnounce), Member: "payload", Reason: api.FrameRefusalReasonMalformed, Payload: json.RawMessage(`"job-8"`)})
}

// requested is every frame sent on one of channels so far, in order.
func (w *queueWorld) requested(channels ...bus.Channel) []xynolog.Frame {
	return slices.DeleteFunc(w.transport.Emitted(), func(frame xynolog.Frame) bool { return !slices.Contains(channels, frame.Channel) })
}

// sent is the payload of every frame sent on channel so far, in order.
func (w *queueWorld) sent(channel bus.Channel) []js {
	payloads := []js{}
	for _, frame := range w.requested(channel) {
		payloads = append(payloads, readAs[js](w.t, frame.Payload))
	}
	return payloads
}

// order is the channel of every frame sent so far.
func (w *queueWorld) order() []bus.Channel {
	var channels []bus.Channel
	for _, frame := range w.transport.Emitted() {
		channels = append(channels, frame.Channel)
	}
	return channels
}

// counts fails the test unless this many lists of workers and claims were sent.
func (w *queueWorld) counts(why string, lists, claims int) {
	w.t.Helper()
	if listed, claimed := len(w.requested(registerWorkers)), len(w.requested(jobClaim)); listed != lists || claimed != claims {
		w.t.Errorf("%s: %d lists and %d claims were sent, want %d and %d", why, listed, claimed, lists, claims)
	}
}

// said is everything said of a job, in order: what it reached, and its end.
func (w *queueWorld) said() []any {
	said := []any{}
	for _, frame := range w.requested(jobReached...) {
		if frame.Scope != nil {
			w.t.Errorf("%s was sent on the scope of %s", frame.Channel, frame.Scope)
		}
		said = append(said, []any{frame.Channel, frame.Payload})
	}
	return said
}

// madeIn is the id of the trace each frame sent on channel was sent in, in
// order: "" for none.
func (w *queueWorld) madeIn(channel bus.Channel) []string {
	traces := []string{}
	for _, frame := range w.requested(channel) {
		traced := ""
		if frame.Trace != nil {
			traced = traceIn(*frame.Trace)
		}
		traces = append(traces, traced)
	}
	return traces
}

// traceIn is the id of the trace carrier states.
func traceIn(carrier api.TraceCarrier) string {
	return strings.Split(carrier.Traceparent, "-")[1]
}

// answerFirstClaim answers the first claim by hand with job, in the trace
// arrivedIn: the schedule dropped the dispatcher's own answer.
func (w *queueWorld) answerFirstClaim(job js, arrivedIn api.TraceCarrier) {
	claim := w.requested(jobClaim)[0]
	job = readAs[js](w.t, job)
	job["worker"] = readAs[js](w.t, claim.Payload)["worker"]
	w.hold(job)
	w.transport.Deliver(xynolog.Frame{
		Channel: bus.JobClaim.Result().Channel(), Envelope: api.Envelope{CorrelationId: claim.CorrelationId},
		Payload: readAs[json.RawMessage](w.t, js{"response": js{"job": job}}), Trace: &arrivedIn,
	})
}

// merged is job with more of its members.
func merged(job, more js) js {
	whole := maps.Clone(job)
	maps.Copy(whole, more)
	return whole
}

// runningJob is a job somebody holds, in its first attempt, as the queue has
// it, with more of its metadata and its params.
func runningJob(id, jobType string, metadata, params js) js {
	return js{
		"status": "running",
		"metadata": merged(js{
			"id": id, "type": jobType, "userId": "did:web:kb.example:users:u",
			"created": "2026-01-01T00:00:00.000Z", "revision": 2, "retryCount": 0, "maxRetries": 1,
		}, metadata),
		"params": merged(js{"resourceId": "res-1"}, params), "attempt": 1, "holder": "did:web:kb.example:agents:worker",
		"startedAt": "2026-01-01T00:00:01.000Z", "progress": js{}, "heardAt": "2026-01-01T00:00:01.000Z",
	}
}

// waitingJob is a mark job of motivation that waits for somebody.
func waitingJob(motivation string) js {
	return js{
		"status": "pending",
		"metadata": js{
			"id": "job-announced", "type": "mark", "userId": "did:web:kb.example:users:u",
			"created": "2026-01-01T00:00:00.000Z", "revision": 1, "retryCount": 0, "maxRetries": 1,
		},
		"params": js{"resourceId": "res-9", "motivation": motivation},
	}
}

var (
	toHighlight = js{"motivation": "highlighting"}
	toTag       = js{"motivation": "tagging", "schemaId": "legal-irac", "categories": []string{"Issue"}}
	toMake      = js{"yields": "resource", "title": "A summary", "storageUri": "file://summary.md"}
)

// highlightJobs is a running highlighting job of each id.
func highlightJobs(ids ...string) []js {
	var jobs []js
	for _, id := range ids {
		jobs = append(jobs, runningJob(id, "mark", nil, toHighlight))
	}
	return jobs
}

// contextOn is a gathered context focused on focus.
func contextOn(focus js) js {
	return js{"focus": focus, "graph": js{"nodes": []any{}, "edges": []any{}}, "metadata": js{}}
}

var resourceOne = js{"@context": "https://schema.org", "@id": "res-1", "name": "A resource", "representations": []any{}}

func anAnnotation(id string) js {
	return js{
		"@context": "http://www.w3.org/ns/anno.jsonld", "type": "Annotation", "id": id, "motivation": "highlighting",
		"target":  js{"source": "res-1", "selector": js{"type": "TextQuoteSelector", "exact": "the words of " + id}},
		"created": "2026-01-01T00:00:00.000Z",
	}
}

func batchOf(t *testing.T, ids ...string) []api.Annotation {
	t.Helper()
	annotations := []api.Annotation{}
	for _, id := range ids {
		annotations = append(annotations, readAs[api.Annotation](t, anAnnotation(id)))
	}
	return annotations
}

func filterOf(filter js) api.JobFilter {
	encoded, err := json.Marshal(filter)
	if err != nil {
		panic(err)
	}
	var read api.JobFilter
	if err := json.Unmarshal(encoded, &read); err != nil {
		panic(err)
	}
	return read
}

func marking(motivation string) api.JobFilter {
	return filterOf(js{"jobType": "mark", "params": js{"motivation": motivation}})
}

// anyJob is the filters that take every job.
var anyJob = []api.JobFilter{
	marking("highlighting"), marking("commenting"), marking("assessing"), marking("linking"), marking("tagging"),
	filterOf(js{"jobType": "yield", "params": js{"yields": "resource"}}), filterOf(js{"jobType": "yield", "params": js{"yields": "anchored-text", "mediaType": "application/pdf"}}),
}

func usedNamed(name string) *[]api.Instrument { return &[]api.Instrument{{Name: name}} }

// reader reads claims one at a time, as a loop over them does: to read on is
// to let go of the job read before.
type reader struct {
	t    *testing.T
	next func() (xynolog.HeldJob, error, bool)
	// leave leaves the loop, as a break does. It is not for a loop that waits.
	leave func()
	// waiting is each goroutine that reads on.
	waiting sync.WaitGroup
}

func readerOf(t *testing.T, claims *xynolog.Claims) *reader {
	next, leave := iter.Pull2(claims.All())
	r := &reader{t: t, next: next, leave: leave}
	t.Cleanup(func() {
		claims.Close()
		r.waiting.Wait()
		leave()
	})
	return r
}

// readFrom is what the claims handed out.
type readFrom struct {
	job     xynolog.HeldJob
	refusal *api.ClaimRefusal
	ended   bool
}

// coming reads on, on a goroutine of its own.
func (r *reader) coming() <-chan readFrom {
	came := make(chan readFrom, 1)
	r.waiting.Go(func() {
		job, err, more := r.next()
		one := readFrom{job: job, ended: !more}
		if err != nil {
			errors.As(err, &one.refusal)
		}
		came <- one
	})
	return came
}

// read is what came, within ten minutes of the test's clock.
func (r *reader) read(came <-chan readFrom) readFrom {
	r.t.Helper()
	select {
	case one := <-came:
		return one
	case <-time.After(10 * time.Minute):
		r.t.Fatal("nothing was handed out")
		return readFrom{}
	}
}

// job is the mark job the claims hand out next.
func (r *reader) job() *xynolog.HeldMarkJob { r.t.Helper(); return r.jobOf(r.coming()) }

func (r *reader) jobOf(came <-chan readFrom) *xynolog.HeldMarkJob {
	r.t.Helper()
	one := r.read(came)
	job, isMarks := one.job.(*xynolog.HeldMarkJob)
	if !isMarks {
		r.t.Fatalf("no mark job was handed out: %T, refusal %+v, ended %v", one.job, one.refusal, one.ended)
	}
	return job
}

// refusal is the refusal the claims hand out next.
func (r *reader) refusal() *api.ClaimRefusal {
	r.t.Helper()
	one := r.read(r.coming())
	if one.refusal == nil {
		r.t.Fatalf("no refusal was handed out: %T, ended %v", one.job, one.ended)
	}
	return one.refusal
}

// ended fails the test unless the claims have ended.
func (r *reader) ended() {
	r.t.Helper()
	if one := r.read(r.coming()); !one.ended {
		r.t.Fatalf("the claims handed out %T, refusal %+v, and have not ended", one.job, one.refusal)
	}
}

func isRefusedAs(refusal *api.ClaimRefusal, code api.BusRequestErrorCode) bool {
	return refusal.Code != nil && *refusal.Code == code
}

func foundSome(t *testing.T, found int) api.MarkJobResult {
	t.Helper()
	return readAs[api.MarkJobResult](t, js{"found": found})
}

// complete completes job, which found nothing, and is what the queue answered.
func complete(t *testing.T, job *xynolog.HeldMarkJob) api.JobReply {
	t.Helper()
	reply, err := job.Complete(t.Context(), foundSome(t, 0), nil)
	if err != nil {
		t.Fatal(err)
	}
	return reply
}

// taken fails t for err, that of an end that was to be answered.
func taken(t *testing.T, reply api.JobReply, err error) {
	t.Helper()
	if err != nil || !reply.Accepted {
		t.Fatalf("the end was answered %v (%v)", reply.Accepted, err)
	}
}

// failedUnder is the code err, a request's failure, has; "" for no error.
func failedUnder(t *testing.T, err error) api.RequestFailureCode {
	t.Helper()
	if err == nil {
		return ""
	}
	var failure xynolog.RequestFailure
	if !errors.As(err, &failure) {
		t.Fatalf("failed with %v, which is no request's failure", err)
	}
	return failure.RequestFailureCode()
}

// nobodyAnswers is what the gateway says while nobody who answers operation is
// connected.
func nobodyAnswers(operation bus.Channel) js {
	return js{"message": fmt.Sprintf("nobody answers %s", operation), "code": "peer-unavailable"}
}

// Whether a job matches a filter is one table, which every implementation runs:
// the dispatcher's claims answer by it, and so does each SDK's reading of an
// announcement. Both are given as the wire carries them, decoded.
func TestWhetherAJobMatchesAFilterIsTheTablesAnswer(t *testing.T) {
	answers := map[bool]bool{}
	for _, c := range protocoldata.LoadJobsFilterCases(protocolroot.Root).Cases {
		if got := xynolog.JobMatchesFilter(asWire(c.Filter), asWire(c.Job)); got != c.Matches {
			t.Errorf("%s: matched %v", c.Why, got)
		}
		answers[c.Matches] = true
	}
	if len(answers) != 2 {
		t.Errorf("the table's answers are %v: it asks one way only", answers)
	}
}

// ── A client says which workers it runs, and each claims when it is idle ──

func TestAWorkerSaysNothingUntilItsClaimsAreRead(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		claims := w.claims(anyJob...)
		synctest.Wait()
		// Claiming that never began ends at once.
		claims.Close()
		if sent := w.transport.Emitted(); len(sent) != 0 {
			t.Errorf("before its claims were read a worker sent %v", w.order())
		}
		readerOf(t, claims).ended()
	})
}

func TestAClientListsAWorkerAsItIsAndTheWorkerClaimsByItsId(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		cursor := js{"next": 1200, "size": 800, "found": 4, "emitted": 3, "errors": 0}
		job := runningJob("job-1", "mark",
			js{"retryCount": 1, "maxRetries": 3, "completedUnits": []string{"Person"}, "unitCursors": js{"Place": cursor}},
			js{"motivation": "highlighting", "density": 3})
		job["attempt"] = 4
		w.offer(job)
		engine, limits := js{"provider": "anthropic", "model": "a-model"}, js{"contextTokens": 200000, "maxOutputTokens": 8000}
		worker := xynolog.NewWorker([]api.JobFilter{marking("highlighting")}, new(readAs[api.Engine](t, engine)), new(readAs[api.InferenceLimits](t, limits)))

		held := readerOf(t, w.client.Job.Claim(worker, nil)).job()

		listed := w.sent(registerWorkers)
		sameOnTheWire(t, "the lists said", listed, []js{{
			"client": listed[0]["client"], "number": 1,
			"workers": []js{{"id": worker.Id(), "accepts": []js{{"jobType": "mark", "params": js{"motivation": "highlighting"}}}, "engine": engine, "limits": limits}},
		}})
		if client, _ := listed[0]["client"].(string); client == "" {
			t.Errorf("the client is %v", listed[0]["client"])
		}
		sameOnTheWire(t, "the claims made", w.sent(jobClaim), []js{{"worker": worker.Id()}})
		if held.JobId().String() != "job-1" || held.JobType() != api.JobTypeMark || held.ResourceId().String() != "res-1" {
			t.Errorf("held %s, a %s job of %s", held.JobId(), held.JobType(), held.ResourceId())
		}
		if held.RetryCount() != 1 || held.MaxRetries() != 3 || held.Attempt() != 4 {
			t.Errorf("retries %d of %d, attempt %d", held.RetryCount(), held.MaxRetries(), held.Attempt())
		}
		sameOnTheWire(t, "its params", held.Params(), js{"resourceId": "res-1", "motivation": "highlighting", "density": 3})
		sameOnTheWire(t, "what it resumes from", []any{held.CompletedUnits(), held.UnitCursors()}, []any{[]string{"Person"}, js{"Place": cursor}})
		if held.Cancelled().Value() || held.Settled() {
			t.Errorf("cancelled %v, settled %v", held.Cancelled().Value(), held.Settled())
		}
		complete(t, held)
	})
}

// WORKER-CONTRACT G1, G2: a client has one list, of every worker it was given,
// and all of them wait for its answer.
func TestTheWorkersOfAClientAreOneListAndNoneClaimsBeforeItIsAnswered(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := queueWorldOf(t, workersChannels, xynologtest.DropReply{}, xynologtest.DropReply{})
		first, second := xynolog.NewWorker(anyJob, nil, nil), xynolog.NewWorker([]api.JobFilter{marking("tagging")}, nil, nil)
		var claims []*xynolog.Claims
		var refusals [2][]*api.ClaimRefusal
		var reading sync.WaitGroup
		for i, worker := range []*xynolog.Worker{first, second} {
			claims = append(claims, w.client.Job.Claim(worker, nil))
			reading.Go(func() {
				for _, err := range claims[i].All() {
					var refusal *api.ClaimRefusal
					if errors.As(err, &refusal) {
						refusals[i] = append(refusals[i], refusal)
					}
				}
			})
			synctest.Wait()
		}
		// The list that was said as the first was read is unanswered, and the second worker is on the one after it.
		w.counts("with one unanswered", 1, 0)
		time.Sleep(2*timing.JobClaimTimeout - time.Millisecond)
		w.counts("before a list was answered", 2, 0)
		listed := w.sent(registerWorkers)
		numbers := []any{listed[0]["number"], listed[1]["number"]}
		if !reflect.DeepEqual(numbers, []any{1.0, 2.0}) || listed[0]["client"] != listed[1]["client"] {
			t.Errorf("the lists are numbered %v, by %v and %v", numbers, listed[0]["client"], listed[1]["client"])
		}
		var ids []any
		for _, worker := range listed[1]["workers"].([]any) {
			ids = append(ids, worker.(js)["id"])
		}
		if want := []any{string(first.Id()), string(second.Id())}; !reflect.DeepEqual(ids, want) {
			t.Errorf("the last list names %v, want the whole of them, %v", ids, want)
		}

		// The third is answered, and each claims for itself.
		time.Sleep(timing.JobClaimTimeout)
		claimed := map[any]bool{}
		for _, claim := range w.sent(jobClaim) {
			claimed[claim["worker"]] = true
		}
		if len(claimed) != 2 || !claimed[string(first.Id())] || !claimed[string(second.Id())] {
			t.Errorf("the claims were made by %v", claimed)
		}
		for _, one := range claims {
			one.Close()
		}
		reading.Wait()
		for i, of := range refusals {
			if len(of) != 2 || !isRefusedAs(of[0], api.BusRequestErrorCodeTimeout) || !isRefusedAs(of[1], api.BusRequestErrorCodeTimeout) {
				t.Errorf("worker %d was told %v of the two lists nobody answered", i+1, of)
			}
		}
	})
}

func TestAnEnginesLimitsAreSaidInAListWhenTheyBecomeKnownAndWhenTheyChange(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		worker := xynolog.NewWorker(anyJob, nil, nil)
		readerOf(t, w.client.Job.Claim(worker, nil)).coming()
		synctest.Wait()
		for _, tokens := range []int{200_000, 200_000, 100_000} {
			worker.SetLimits(api.InferenceLimits{ContextTokens: tokens, MaxOutputTokens: 8000})
			synctest.Wait()
		}
		var said []any
		for _, list := range w.sent(registerWorkers) {
			limits, _ := list["workers"].([]any)[0].(js)["limits"].(js)
			said = append(said, limits["contextTokens"])
		}
		sameOnTheWire(t, "the limits listed", said, []any{nil, 200_000, 100_000})
		if limits := worker.Limits(); limits == nil || limits.ContextTokens != 100_000 {
			t.Errorf("the worker's limits are %+v", limits)
		}
	})
}

func TestWhatAnEarlierRunOfTheProgramLeftIsEndedBeforeAnybodyClaims(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.hold(merged(highlightJobs("job-1")[0], js{"worker": "6f1c1a52-6a2f-4a7e-9d1c-0d6c1f7c2b11"}))
		w.offer(highlightJobs("job-2")...)

		job := readerOf(t, w.claims(anyJob...)).job()

		if order := w.order(); !slices.Equal(order, []bus.Channel{registerWorkers, jobSettle, jobClaim}) {
			t.Errorf("sent %v", order)
		}
		sameOnTheWire(t, "the end said", w.sent(jobSettle), []js{{
			"jobId": "job-1", "attempt": 1, "outcome": "failed", "failureClass": "transient",
			"error": "The program that was doing this job ended without saying how it went.",
		}})
		complete(t, job)
	})
}

func TestAWorkerWaitsForTheStreamToOpenBeforeItSaysAnything(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.transport.SetState(api.ConnectionStateConnecting)
		w.offer(highlightJobs("job-1")...)
		reading := readerOf(t, w.claims(anyJob...))
		came := reading.coming()
		synctest.Wait()
		w.counts("before the stream opened", 0, 0)
		w.transport.SetState(api.ConnectionStateOpen)
		job := reading.jobOf(came)
		w.counts("once it did", 1, 1)
		complete(t, job)
	})
}

func TestAWorkerClaimsAgainAsSoonAsAnEndIsAnsweredHoweverItEnded(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1", "job-2", "job-3")...)
		reading := readerOf(t, w.claims(anyJob...))

		var completed api.JobComplete
		if reply := complete(t, reading.job()); !reply.Accepted || reply.Job.As(&completed) != nil {
			t.Errorf("the completion was answered %+v", reply)
		}
		second := reading.job()
		w.counts("after a completion", 1, 2)

		var failed api.JobFailed
		if reply, err := second.Fail(t.Context(), "kaboom", api.JobFailure{}, nil); err != nil || reply.Job.As(&failed) != nil || failed.Error != "kaboom" {
			t.Errorf("the failure was answered %+v (%v)", reply, err)
		}
		third := reading.job()
		w.counts("after a failure", 1, 3)

		var waits api.JobPending
		if reply, err := third.Release(t.Context(), nil, nil); err != nil || reply.Job.As(&waits) != nil || waits.LastAttempt == nil {
			t.Errorf("the release was answered %+v (%v): the job waits for somebody again", reply, err)
		}
		synctest.Wait()
		w.counts("after a release, which asks, and is told nothing is pending", 1, 4)
	})
}

// An end that comes too late is answered all the same, and the worker goes on:
// it is no failure.
func TestAnEndTheQueueDidNotTakeIsAnAnswerAndCountsAsNoCompletion(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		claims := w.claims(anyJob...)
		job := readerOf(t, claims).job()
		anothers := merged(runningJob("job-1", "mark", js{"revision": 5}, toHighlight), js{"attempt": 2})
		w.transport.QueueReply(jobSettle, readAs[json.RawMessage](t, js{"accepted": false, "job": anothers}))

		reply := complete(t, job)

		var now api.JobRunning
		if reply.Accepted || reply.Job.As(&now) != nil || now.Attempt != 2 {
			t.Errorf("the end was answered %+v", reply)
		}
		synctest.Wait()
		if done := claims.Vitals().JobsCompleted; done != 0 {
			t.Errorf("%d completions are counted", done)
		}
		w.counts("after it", 1, 2)
	})
}

func TestAnAnnouncementOfAJobItTakesMakesAnIdleWorkerClaimAndNoOtherDoes(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		worker := xynolog.NewWorker([]api.JobFilter{marking("tagging")}, nil, nil)
		reading := readerOf(t, w.client.Job.Claim(worker, nil))
		came := reading.coming()
		synctest.Wait()
		w.counts("the first claim, answered with nothing pending", 1, 1)

		somebodys := runningJob("job-5", "mark", nil, toTag)
		w.announce(waitingJob("highlighting"))
		w.announce(somebodys)
		w.announce(merged(somebodys, js{"worker": "somebody else's worker"}))
		w.relay(js{"jobId": "job-5"})
		synctest.Wait()
		w.counts("no round trip for a job this worker does not take, or that is somebody's", 1, 1)

		w.announce(waitingJob("tagging"))
		synctest.Wait()
		w.counts("a job it takes", 1, 2)

		// It is said to hold a job it never heard of: the claim's answer was lost.
		w.offer(runningJob("job-1", "mark", nil, toTag))
		w.announce(merged(runningJob("job-1", "mark", nil, toTag), js{"worker": worker.Id()}))
		job := reading.jobOf(came)
		w.counts("a job it is said to hold", 1, 3)
		complete(t, job)
	})
}

func TestAnAnnouncementWhileAJobIsHeldCausesNoClaimAndTheEndDoes(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		job := readerOf(t, w.claims(anyJob...)).job()
		w.announce(waitingJob("highlighting"))
		synctest.Wait()
		w.counts("while holding a job", 1, 1)
		complete(t, job)
		synctest.Wait()
		w.counts("after its end", 1, 2)
	})
}

func TestWhatWakesAWorkerDuringAClaimInFlightEarnsExactlyOneMore(t *testing.T) {
	for _, woken := range []struct {
		by   string
		wake func(w *queueWorld)
	}{
		{"announcements", func(w *queueWorld) { w.announce(waitingJob("highlighting")); w.announce(waitingJob("commenting")) }},
		{"announcements that were refused", func(w *queueWorld) { w.refuseAnnouncement(); w.refuseAnnouncement() }},
	} {
		t.Run(woken.by, func(t *testing.T) {
			// The first claim's answer takes a while; every later one is prompt.
			withAQueue(t, func(t *testing.T, w *queueWorld) {
				readerOf(t, w.claims(anyJob...)).coming()
				synctest.Wait()
				// Two land while it is in flight: one bit, not a counter.
				woken.wake(w)
				synctest.Wait()
				w.counts("while it is in flight", 1, 1)
				time.Sleep(60 * time.Millisecond)
				w.counts("once it is answered", 1, 2)
				time.Sleep(time.Minute)
				w.counts("until the next idle moment", 1, 2)
			}, xynologtest.Delay{For: 50 * time.Millisecond})
		})
	}
}

func TestARefusedAnnouncementIsStampedAsHeardAndWakesAnIdleWorker(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		claims := w.claims(marking("tagging"))
		reading := readerOf(t, claims)
		came := reading.coming()
		synctest.Wait()
		if heard := claims.Vitals().LastQueuedEventAt; heard != nil {
			t.Errorf("before any announcement one was heard at %s", *heard)
		}

		// No filter can be compared with what cannot be read.
		w.offer(runningJob("job-1", "mark", nil, toTag))
		w.refuseAnnouncement()
		job := reading.jobOf(came)
		w.counts("it claims", 1, 2)
		if claims.Vitals().LastQueuedEventAt == nil {
			t.Error("it was received, and is not stamped as heard")
		}

		// It may have been of the job held, which is asked for.
		w.refuseAnnouncement()
		synctest.Wait()
		w.counts("while holding a job", 1, 2)
		sameOnTheWire(t, "the status asked for", w.sent(jobStatus), []js{{"jobId": "job-1"}})
		complete(t, job)
	})
}

func TestTheListIsSaidAgainWhenTheStreamOpensAgain(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		readerOf(t, w.claims(anyJob...)).coming()
		synctest.Wait()
		w.transport.SetState(api.ConnectionStateReconnecting)
		synctest.Wait()
		w.counts("while the stream is down", 1, 1)
		w.transport.SetState(api.ConnectionStateOpen)
		synctest.Wait()
		w.counts("regaining it asks, once the list is answered", 2, 2)
	})
}

func TestARefusalIsHandedOutWithItsCodeAndNothingPendingIsNotOne(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.refuse(jobClaim, js{"message": "the queue could not be read"})
		reading := readerOf(t, w.claims(anyJob...))
		if refusal := reading.refusal(); !isRefusedAs(refusal, api.BusRequestErrorCodeRejected) || refusal.Message != "the queue could not be read" {
			t.Errorf("handed %+v: one that states no code is a rejection", refusal)
		}
		synctest.Wait()
		w.counts("it does not ask again by itself", 1, 1)

		// An empty queue is told to nobody.
		w.announce(waitingJob("highlighting"))
		synctest.Wait()
		w.offer(highlightJobs("job-1")...)
		w.announce(waitingJob("highlighting"))
		complete(t, reading.job())
		synctest.Wait()
		w.counts("the second said nothing", 1, 4)
	})
}

// WORKER-CONTRACT C7: a queue that does not know the worker is told of it
// again. One that does not know it straight after that says why.
func TestAQueueThatDoesNotKnowTheWorkerIsToldAgainAndASecondTimeIsARefusal(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		unknown := js{"message": "no such worker", "code": "not-registered"}
		w.refuse(jobClaim, unknown)
		w.offer(highlightJobs("job-1")...)
		reading := readerOf(t, w.claims(anyJob...))
		job := reading.job()
		w.counts("once it is told again", 2, 2)

		w.refuse(jobClaim, unknown, unknown)
		complete(t, job)
		if refusal := reading.refusal(); !isRefusedAs(refusal, api.BusRequestErrorCodeNotRegistered) {
			t.Errorf("handed %+v", refusal)
		}
		w.counts("a second time", 3, 4)
	})
}

// WORKER-CONTRACT C9. A worker must not run what it cannot read, and must not
// stop claiming because of it.
func TestAReplyThatIsNoClaimedJobIsRefusedNeverHeldAndTheNextAnnouncementClaims(t *testing.T) {
	without := func(job js, name string) js {
		less := maps.Clone(job)
		delete(less, name)
		return less
	}
	whole := highlightJobs("job-1")[0]
	metadata := whole["metadata"].(js)
	for lacking, job := range map[string]js{
		"all but a status": {"status": "running"},
		"an id":            merged(whole, js{"metadata": without(metadata, "id")}),
		"a verb":           merged(whole, js{"metadata": merged(metadata, js{"type": "weave"})}),
		"params":           without(whole, "params"),
		"an attempt":       without(whole, "attempt"),
	} {
		t.Run(lacking, func(t *testing.T) {
			withAQueue(t, func(t *testing.T, w *queueWorld) {
				w.offerReply(js{"job": js{"metadata": js{"id": "job-0"}}})
				w.queue.offered[0]["job"] = readAs[js](t, job)
				if _, named := job["metadata"]; !named {
					// The stand-in keeps no job without an id.
					w.queue.offered[0]["job"] = nil
				}
				reading := readerOf(t, w.claims(anyJob...))
				if refusal := reading.refusal(); refusal.Code != nil {
					t.Errorf("handed %+v: a failure of this worker's own is under no bus code", refusal)
				}
				w.queue.mu.Lock()
				w.queue.running = nil
				w.queue.mu.Unlock()
				w.offer(whole)
				w.announce(waitingJob("highlighting"))
				held := reading.job()
				w.counts("the worker is not left with a claim in flight", 1, 2)
				complete(t, held)
			})
		})
	}
}

// WORKER-CONTRACT C10. The table's wait is ten seconds; a caller that must not
// wait it out states its own.
func TestAClaimNobodyAnswersIsGivenUpAfterItsTimeoutReportedAndMadeAgain(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		reading := readerOf(t, w.client.Job.Claim(xynolog.NewWorker(anyJob, nil, nil), &api.ClaimOptions{JobClaimTimeoutMs: new(20)}))
		began := time.Now()
		if refusal := reading.refusal(); !isRefusedAs(refusal, api.BusRequestErrorCodeTimeout) || time.Since(began) != 20*time.Millisecond {
			t.Errorf("handed %+v after %s", refusal, time.Since(began))
		}
		w.offer(highlightJobs("job-1")...)
		job := reading.job()
		if waited := time.Since(began); waited != 20*time.Millisecond+xynolog.DefaultClientTiming().JobAskAgain {
			t.Errorf("claimed again after %s, not the wait before a client asks again", waited)
		}
		complete(t, job)
	}, xynologtest.DropReply{})
}

func TestAStreamThatDoesNotNameWhatClaimingReadsCannotCarryAWorkersClaims(t *testing.T) {
	read := []bus.Channel{jobAnnounce}
	for _, asked := range []bus.Channel{registerWorkers, jobClaim, jobSettle, jobStatus} {
		read = append(read, bus.Operations[asked].Result, bus.Operations[asked].Failure)
	}
	if !slices.Equal(slices.Sorted(slices.Values(xynolog.JobClaimChannels)), slices.Sorted(slices.Values(read))) {
		t.Errorf("JobClaimChannels is %v, and claiming reads %v", xynolog.JobClaimChannels, read)
	}
	for _, channel := range xynolog.JobClaimChannels {
		t.Run(string(channel), func(t *testing.T) {
			synctest.Test(t, func(t *testing.T) {
				w := queueWorldOf(t, slices.DeleteFunc(slices.Clone(workersChannels), func(named bus.Channel) bool { return named == channel }))
				reading := readerOf(t, w.claims(anyJob...))
				if refusal := reading.refusal(); !isRefusedAs(refusal, api.BusRequestErrorCodeUnsubscribed) || !strings.Contains(refusal.Message, string(channel)) {
					t.Errorf("handed %+v", refusal)
				}
				reading.ended()
				w.counts("nothing is sent", 0, 0)
			})
		})
	}
}

// A reader ranging over the claims is handed every refusal, in order, and the
// job claimed after them. Of those met while nobody reads, the latest
// ErrorsKeptForFirstReaderCount are kept for whoever does next, the oldest
// dropped beyond them.
func TestRefusalsNobodyHasReadAreKeptUpToTheLatestHundredAndTheJobClaimedAfterThem(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		beyond := 5
		unread := timing.ErrorsKeptForFirstReaderCount + beyond
		for n := range unread + 1 {
			w.refuse(jobClaim, js{"message": fmt.Sprintf("refusal %d", n)})
		}
		reading := readerOf(t, w.claims(anyJob...))
		if first := reading.refusal(); first.Message != "refusal 0" {
			t.Fatalf("handed %+v first", first)
		}
		for range unread {
			w.announce(waitingJob("highlighting"))
			synctest.Wait()
		}
		w.offer(highlightJobs("job-1")...)
		w.announce(waitingJob("highlighting"))
		synctest.Wait()
		for n := beyond + 1; n <= unread; n++ {
			if refusal := reading.refusal(); refusal.Message != fmt.Sprintf("refusal %d", n) {
				t.Fatalf("handed %+v, want refusal %d", refusal, n)
			}
		}
		complete(t, reading.job())
	})
}

// ── The held job ────────────────────────────────────────────────────────

func TestAHeldJobSaysWhatItReachedAndItsEndByItsJobAndItsAttempt(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(merged(runningJob("job-1", "mark", js{"retryCount": 1}, toHighlight), js{"attempt": 2}))
		job := readerOf(t, w.claims(anyJob...)).job()
		cursors := js{"Place": js{"next": 1200, "size": 800, "found": 4, "emitted": 3, "errors": 0}}
		if err := job.Progress(t.Context(), api.JobProgress{Percentage: 40}); err != nil {
			t.Fatal(err)
		}
		if err := job.Checkpoint(t.Context(), api.JobCheckpoint{CompletedUnits: []string{"Person"}, UnitCursors: new(readAs[map[string]api.UnitCursor](t, cursors))}); err != nil {
			t.Fatal(err)
		}
		if err := job.Commit(t.Context(), job.ResourceId(), batchOf(t, "ann-1"), nil); err != nil {
			t.Fatal(err)
		}
		reply, err := job.Complete(t.Context(), foundSome(t, 9), nil)
		taken(t, reply, err)
		sameOnTheWire(t, "what it said", w.said(), []any{
			[]any{"job:report-progress", js{"jobId": "job-1", "attempt": 2, "progress": js{"percentage": 40}}},
			[]any{"job:checkpoint", js{"jobId": "job-1", "attempt": 2, "completedUnits": []string{"Person"}, "unitCursors": cursors}},
			[]any{"job:settle", js{"jobId": "job-1", "attempt": 2, "outcome": "completed", "result": js{"found": 9}}},
		})
	})
}

// WORKER-CONTRACT R1: what a yield job makes its resource from stands beside
// the job in the claim's answer, and is held with its params.
func TestAYieldJobIsHeldWithTheContextThatCameBesideIt(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		gathered := contextOn(js{"kind": "annotation", "annotation": anAnnotation("ann-7"), "sourceResource": resourceOne})
		w.offerReply(js{"job": runningJob("job-1", "yield", nil, toMake), "context": gathered})
		reading := readerOf(t, w.claims(anyJob...))
		job, isYields := reading.read(reading.coming()).job.(*xynolog.HeldYieldJob)
		if !isYields {
			t.Fatal("the record says yield")
		}
		sameOnTheWire(t, "the context in its params", job.Params().AdditionalProperties["context"], gathered)
		var makes api.GenerationJobParams
		if err := new(job.Description()).As(&makes); err != nil {
			t.Fatal(err)
		}
		sameOnTheWire(t, "the context it describes", makes.Context, gathered)
		result := js{"truncated": false, "citations": 2, "citationsDropped": 1}
		reply, err := job.Complete(t.Context(), readAs[api.YieldJobResult](t, result), nil)
		taken(t, reply, err)
		sameOnTheWire(t, "its result", w.sent(jobSettle)[0]["result"], result)
	})
}

// WORKER-CONTRACT R3.
func TestAJobWhoseParamsAreNotItsJobTypesIsFailedAtOnceAndNeverHandedOut(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		untitled := maps.Clone(toMake)
		delete(untitled, "title")
		w.offerReply(js{"job": runningJob("job-1", "yield", nil, untitled), "context": contextOn(js{"kind": "resource", "resource": resourceOne})})
		w.offer(
			runningJob("job-2", "mark", nil, js{"motivation": "highlighting", "density": "many"}),
			// The queue gives what it is made from, or it cannot be made.
			runningJob("job-3", "yield", nil, toMake),
			highlightJobs("job-4")[0],
		)
		job := readerOf(t, w.claims(anyJob...)).job()
		if job.JobId().String() != "job-4" {
			t.Errorf("%s was handed out", job.JobId())
		}
		w.counts("it goes on claiming after each", 1, 4)
		failed := func(id, fault string) js {
			return js{"jobId": id, "attempt": 1, "outcome": "failed", "error": fault, "failureClass": "deterministic"}
		}
		sameOnTheWire(t, "the ends said", w.sent(jobSettle), []js{
			failed("job-1", "the params of a `yield` job are not `YieldJobParams`'s: it has no `title`"),
			failed("job-2", "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed"),
			failed("job-3", "the params of a `yield` job are not `YieldJobParams`'s: it has no `context`"),
		})
		complete(t, job)
	})
}

// WORKER-CONTRACT L8.
func TestEachCallOfAHeldJobSaysTheInstrumentItWasGivenAndTheJobKeepsNone(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1", "job-2", "job-3", "job-4")...)
		reading := readerOf(t, w.claims(anyJob...))

		job := reading.job()
		if err := job.Progress(t.Context(), api.JobProgress{Percentage: 40}); err != nil {
			t.Fatal(err)
		}
		if err := job.Checkpoint(t.Context(), api.JobCheckpoint{CompletedUnits: []string{"Person"}}); err != nil {
			t.Fatal(err)
		}
		for i, instrument := range []*[]api.Instrument{usedNamed("a"), nil, {}} {
			if err := job.Commit(t.Context(), job.ResourceId(), batchOf(t, fmt.Sprintf("ann-%d", i)), instrument); err != nil {
				t.Fatal(err)
			}
		}
		complete(t, job)
		reply, err := reading.job().Complete(t.Context(), foundSome(t, 0), usedNamed("b"))
		taken(t, reply, err)
		reply, err = reading.job().Fail(t.Context(), "the model timed out", api.JobFailure{}, usedNamed("c"))
		taken(t, reply, err)
		reply, err = reading.job().Release(t.Context(), nil, usedNamed("d"))
		taken(t, reply, err)

		said := []any{}
		for _, frame := range w.requested(append([]bus.Channel{markCommit}, jobReached...)...) {
			said = append(said, []any{frame.Channel, readAs[js](t, frame.Payload)["instrument"]})
		}
		named := func(name string) []js { return []js{{"name": name}} }
		sameOnTheWire(t, "what each call said", said, []any{
			[]any{"job:report-progress", nil}, []any{"job:checkpoint", nil},
			[]any{"mark:commit", named("a")}, []any{"mark:commit", nil}, []any{"mark:commit", []js{}},
			[]any{"job:settle", nil}, []any{"job:settle", named("b")}, []any{"job:settle", named("c")}, []any{"job:settle", named("d")},
		})
	})
}

func TestAFailureAndAReleaseSayWhatWasReached(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1", "job-2")...)
		reading := readerOf(t, w.claims(anyJob...))
		units := &[]string{"Person"}
		reply, err := reading.job().Fail(t.Context(), "the answer was withheld", api.JobFailure{CompletedUnits: units, FailureClass: new(api.FailureClassWithheld)}, nil)
		taken(t, reply, err)
		reply, err = reading.job().Release(t.Context(), &api.JobReached{CompletedUnits: units}, nil)
		taken(t, reply, err)
		sameOnTheWire(t, "the ends said", w.sent(jobSettle), []js{
			{"jobId": "job-1", "attempt": 1, "outcome": "failed", "error": "the answer was withheld", "completedUnits": units, "failureClass": "withheld"},
			{"jobId": "job-2", "attempt": 1, "outcome": "released", "completedUnits": units},
		})
	})
}

// WORKER-CONTRACT L4: an error is cut to the longest its schema allows, by
// whole characters.
func TestAnErrorLongerThanItsSchemaAllowsIsCutToItsLongest(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		longest := 2000
		reply, err := readerOf(t, w.claims(anyJob...)).job().Fail(t.Context(), strings.Repeat("é", longest+1), api.JobFailure{}, nil)
		taken(t, reply, err)
		if said := w.sent(jobSettle)[0]["error"]; said != strings.Repeat("é", longest) {
			t.Errorf("the error said is %d bytes long", len(said.(string)))
		}
	})
}

// A completion that says nothing its verb reports is no end: nothing is said,
// and the job is held still.
func TestACompletionThatHoldsNoResultIsRefusedAndEndsNothing(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		job := readerOf(t, w.claims(anyJob...)).job()
		if _, err := job.Complete(t.Context(), api.MarkJobResult{}, nil); failedUnder(t, err) != "error" || job.Settled() {
			t.Errorf("completed with no result: %v, settled %v", err, job.Settled())
		}
		if ends := w.sent(jobSettle); len(ends) != 0 {
			t.Errorf("said %v", ends)
		}
		complete(t, job)
	})
}

// WORKER-CONTRACT L5: work that is done is not lost because nobody could write
// that it is.
func TestAnEndIsSaidUntilItIsAnsweredAndTheJobIsHeldUntilThen(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		claims := w.claims(anyJob...)
		job := readerOf(t, claims).job()
		w.refuse(jobSettle, js{"message": "lost"}, nobodyAnswers(jobSettle))

		began := time.Now()
		ending := make(chan api.JobReply, 1)
		go func() { ending <- complete(t, job) }()
		synctest.Wait()
		w.announce(waitingJob("highlighting"))
		time.Sleep(timing.JobClaimTimeout)
		w.counts("it holds the job still", 1, 1)
		if claims.Vitals().ActiveJob == nil {
			t.Error("no job is active while its end is said")
		}

		if reply := <-ending; !reply.Accepted {
			t.Errorf("the end was answered %+v", reply)
		}
		if waited, want := time.Since(began), timing.JobClaimTimeout+2*xynolog.DefaultClientTiming().JobAskAgain; waited != want {
			t.Errorf("the end was answered after %s, want %s", waited, want)
		}
		ends := w.sent(jobSettle)
		sameOnTheWire(t, "the ends said", ends, []js{ends[0], ends[0], ends[0]})
		synctest.Wait()
		w.counts("after it", 1, 2)
	}, xynologtest.Deliver{}, xynologtest.DropReply{})
}

// WORKER-CONTRACT L6: an end the queue refuses as it was said is said once more
// as a failure with an error alone, and its call is told of the refusal.
func TestAnEndTheQueueRefusesIsSaidOnceMoreAsAFailure(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		w.refuse(jobSettle, js{"message": "no such category"})
		job := readerOf(t, w.claims(anyJob...)).job()
		if _, err := job.Complete(t.Context(), foundSome(t, 9), usedNamed("a")); failedUnder(t, err) != "bus.rejected" {
			t.Errorf("the call was told %v", err)
		}
		sameOnTheWire(t, "the end said once more", w.sent(jobSettle)[1:], []js{{"jobId": "job-1", "attempt": 1, "outcome": "failed", "error": "no such category"}})
		synctest.Wait()
		w.counts("the attempt is over", 1, 2)
	})
}

// jobOneNow is how the queue says job-1, which the worker holds, stands at
// revision, with more of its members.
func jobOneNow(revision int, more js) js {
	return merged(runningJob("job-1", "mark", js{"revision": revision}, toHighlight), more)
}

// stopAsked is that somebody asked for a stop.
var stopAsked = js{"cancelRequested": js{"by": "did:web:kb.example:users:u", "at": "2026-01-01T00:00:05.000Z"}}

// WORKER-CONTRACT X2, X3, X4.
func TestTheWorkIsSignalledWhenAStopIsAskedForOrItsAttemptIsOver(t *testing.T) {
	for why, said := range map[string]js{
		"a stop is asked for":  {"jobId": "job-1", "job": jobOneNow(4, stopAsked)},
		"another attempt runs": {"jobId": "job-1", "job": jobOneNow(4, js{"attempt": 2})},
		"it has failed":        {"jobId": "job-1", "job": endedAs(jobOneNow(3, nil), js{"outcome": "failed", "error": "it took too long"})},
		"the queue let it go":  {"jobId": "job-1"},
	} {
		t.Run(why, func(t *testing.T) {
			withAQueue(t, func(t *testing.T, w *queueWorld) {
				w.offer(highlightJobs("job-1")...)
				job := readerOf(t, w.claims(anyJob...)).job()
				changes := gathered(t.Context(), job.Cancelled())
				// Another job's stop, a report of its own, and a copy older than one that was heard already.
				w.announce(runningJob("job-7", "mark", js{"revision": 4}, merged(toHighlight, nil)))
				w.announce(merged(runningJob("job-7", "mark", js{"revision": 5}, toHighlight), stopAsked))
				w.announce(jobOneNow(3, js{"progress": js{"percentage": 5}}))
				w.announce(jobOneNow(3, stopAsked))
				synctest.Wait()
				if job.Cancelled().Value() {
					t.Fatal("the work was signalled for none of its own")
				}
				w.relay(said)
				synctest.Wait()
				if !job.Cancelled().Value() {
					t.Error("the work was not signalled")
				}
				reply, err := job.Release(t.Context(), nil, nil)
				taken(t, reply, err)
				if seen := changes(); !slices.Equal(seen, []bool{false, true}) {
					t.Errorf("a reader of Cancelled was given %v", seen)
				}
			})
		})
	}
}

// A job a stop was asked for before its claim was answered is held as one that
// should stop.
func TestAJobClaimedWithAStopAskedForIsSignalledFromTheStart(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(jobOneNow(3, stopAsked))
		job := readerOf(t, w.claims(anyJob...)).job()
		if !job.Cancelled().Value() {
			t.Error("the work was not signalled")
		}
		reply, err := job.Release(t.Context(), nil, nil)
		taken(t, reply, err)
	})
}

// What is announced of a job right behind the reply that hands it over is read
// all the same, whichever the worker has come to handle first.
func TestAStopAnnouncedRightBehindTheReplyThatHandsTheJobOverIsHeard(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		reading := readerOf(t, w.claims(anyJob...))
		came := reading.coming()
		synctest.Wait()
		w.answerFirstClaim(jobOneNow(2, nil), aReplysTrace)
		w.announce(jobOneNow(3, stopAsked))
		job := reading.jobOf(came)
		synctest.Wait()
		if !job.Cancelled().Value() {
			t.Error("the stop was not heard")
		}
		reply, err := job.Release(t.Context(), nil, nil)
		taken(t, reply, err)
	}, xynologtest.DropReply{})
}

// WORKER-CONTRACT X1: a worker that may have missed an announcement asks how
// its job stands.
func TestAWorkerWhoseStreamOpensAgainAsksHowTheJobItHoldsStands(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		job := readerOf(t, w.claims(anyJob...)).job()
		w.transport.SetState(api.ConnectionStateReconnecting)
		synctest.Wait()
		w.hold(merged(jobOneNow(4, stopAsked), js{"worker": w.sent(jobClaim)[0]["worker"]}))
		w.transport.SetState(api.ConnectionStateOpen)
		synctest.Wait()
		sameOnTheWire(t, "the status asked for", w.sent(jobStatus), []js{{"jobId": "job-1"}})
		if !job.Cancelled().Value() {
			t.Error("the work was not signalled")
		}
		reply, err := job.Release(t.Context(), nil, nil)
		taken(t, reply, err)
	})
}

// An ask how the job held stands that may yet be answered is made again; one
// that finds no such job signals the work.
func TestAnAskHowTheJobStandsIsMadeAgainWhereItMayYetBeAnswered(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		job := readerOf(t, w.claims(anyJob...)).job()
		w.refuse(jobStatus, nobodyAnswers(jobStatus), js{"message": "no such job", "code": "not-found"})
		w.refuseAnnouncement()
		time.Sleep(xynolog.DefaultClientTiming().JobAskAgain - time.Millisecond)
		if asked := len(w.sent(jobStatus)); asked != 1 || job.Cancelled().Value() {
			t.Errorf("asked %d times, signalled %v", asked, job.Cancelled().Value())
		}
		time.Sleep(time.Millisecond)
		synctest.Wait()
		if asked := len(w.sent(jobStatus)); asked != 2 || !job.Cancelled().Value() {
			t.Errorf("asked %d times, signalled %v", asked, job.Cancelled().Value())
		}
		reply, err := job.Release(t.Context(), nil, nil)
		taken(t, reply, err)
	})
}

// unsettled is the end of a job its code let go of: failed, of no class, and the
// job's budget says whether it is tried again.
var unsettled = js{"jobId": "job-1", "attempt": 1, "outcome": "failed", "error": "The worker let go of the job without settling it"}

func TestAJobTheLoopGoesOnPastWithoutAnEndIsFailedAndTheWorkerClaimsAgain(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1", "job-2")...)
		var seen []string
		for job, err := range w.claims(anyJob...).All() {
			if err != nil {
				t.Fatal(err)
			}
			seen = append(seen, job.JobId().String())
			if len(seen) == 2 {
				break
			}
		}
		if !slices.Equal(seen, []string{"job-1", "job-2"}) {
			t.Errorf("the loop was handed %v", seen)
		}
		sameOnTheWire(t, "the ends said", w.sent(jobSettle), []js{unsettled})
	})
}

func TestAJobWhoseCodePanicsIsFailed(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		claims := w.claims(anyJob...)
		func() {
			defer func() {
				if thrown := recover(); thrown != "kaboom" {
					t.Errorf("the panic was %v", thrown)
				}
			}()
			for range claims.All() {
				panic("kaboom")
			}
		}()
		synctest.Wait()
		sameOnTheWire(t, "the ends said", w.sent(jobSettle), []js{unsettled})
	})
}

// A loop left by a break or a return leaves its job to its code.
func TestAJobWhoseLoopIsLeftIsItsCodesStill(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		reading := readerOf(t, w.claims(anyJob...))
		job := reading.job()
		reading.leave()
		time.Sleep(time.Minute)
		if ends := w.sent(jobSettle); len(ends) != 0 {
			t.Errorf("the job was ended: %v", ends)
		}
		if reply := complete(t, job); !reply.Accepted {
			t.Errorf("its end was answered %+v", reply)
		}
	})
}

func TestAJobThatWasEndedSaysNothingMoreAndCannotBeEndedAgain(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		reading := readerOf(t, w.claims(anyJob...))
		job := reading.job()
		complete(t, job)
		for saying, err := range map[bus.Channel]error{
			"job:report-progress": job.Progress(t.Context(), api.JobProgress{Percentage: 50}),
			"job:checkpoint":      job.Checkpoint(t.Context(), api.JobCheckpoint{CompletedUnits: []string{}}),
			"job:settle":          func() error { _, err := job.Release(t.Context(), nil, nil); return err }(),
		} {
			if failedUnder(t, err) != "error" || !strings.Contains(err.Error(), "Job job-1 is already settled: it cannot say "+string(saying)) {
				t.Errorf("%s: %v", saying, err)
			}
		}
		reading.coming()
		synctest.Wait()
		if said := w.said(); len(said) != 1 {
			t.Errorf("said %v: one end, and nothing after it", said)
		}
	})
}

// A caller that no longer waits for the answer has ended its job all the same:
// the worker says it.
func TestAnEndWhoseCallerWaitsNoLongerIsSaidAllTheSame(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		w.refuse(jobSettle, nobodyAnswers(jobSettle))
		job := readerOf(t, w.claims(anyJob...)).job()
		hurried, stop := context.WithTimeout(t.Context(), 5*time.Millisecond)
		defer stop()
		if _, err := job.Complete(hurried, foundSome(t, 0), nil); !errors.Is(err, context.DeadlineExceeded) {
			t.Errorf("the call failed with %v", err)
		}
		time.Sleep(2 * xynolog.DefaultClientTiming().JobAskAgain)
		ends := w.sent(jobSettle)
		sameOnTheWire(t, "the ends said", ends, []js{ends[0], ends[0]})
		w.counts("after it", 1, 2)
	})
}

// ── A worker that stops ─────────────────────────────────────────────────

// givenBack is the end of a job that was given back.
func givenBack(id string) js { return js{"jobId": id, "attempt": 1, "outcome": "released"} }

// WORKER-CONTRACT Q1.
func TestAWorkerThatStopsIsListedAsTakingNoneAndGivesBackTheJobItHolds(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1", "job-2")...)
		claims := w.claims(marking("highlighting"))
		reading := readerOf(t, claims)
		job := reading.job()

		claims.Close()
		claims.Close()

		listed := w.sent(registerWorkers)[1]
		sameOnTheWire(t, "the last list, where it has no id", []any{listed["number"], listed["workers"]},
			[]any{2, []js{{"accepts": []js{{"jobType": "mark", "params": js{"motivation": "highlighting"}}}}}})
		sameOnTheWire(t, "the ends said", w.sent(jobSettle), []js{givenBack("job-1")})
		// The work went on, and is told that the job is not its to end.
		if _, err := job.Fail(t.Context(), "too late", api.JobFailure{}, nil); err == nil || !strings.Contains(err.Error(), "already settled") {
			t.Errorf("the job that was given back was failed: %v", err)
		}
		reading.ended()
		synctest.Wait()
		if ends := len(w.sent(jobSettle)); ends != 1 {
			t.Errorf("%d ends were said", ends)
		}
		w.counts("after it stopped", 2, 1)
	})
}

func TestAWorkerThatStopsWhileItClaimsGivesBackWhatItWasGiven(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		claims := w.claims(anyJob...)
		reading := readerOf(t, claims)
		came := reading.coming()
		time.Sleep(10 * time.Millisecond)
		claims.Close()
		if one := reading.read(came); !one.ended {
			t.Errorf("%T was handed out", one.job)
		}
		time.Sleep(100 * time.Millisecond)
		sameOnTheWire(t, "the ends said", w.sent(jobSettle), []js{givenBack("job-1")})
	}, xynologtest.Delay{For: 50 * time.Millisecond})
}

// The list shows the job as held, and is answered once it is over.
func TestAJobThatEndsAsItsWorkerStopsIsNotGivenBackAfterIt(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		claims := w.claims(anyJob...)
		job := readerOf(t, claims).job()
		stopped := make(chan struct{})
		go func() {
			defer close(stopped)
			claims.Close()
		}()
		time.Sleep(10 * time.Millisecond)
		reply, err := job.Release(t.Context(), nil, nil)
		taken(t, reply, err)
		<-stopped
		time.Sleep(100 * time.Millisecond)
		sameOnTheWire(t, "the ends said", w.sent(jobSettle), []js{givenBack("job-1")})
	}, xynologtest.Deliver{}, xynologtest.Delay{For: 50 * time.Millisecond})
}

// A job that was claimed, and that nobody has read when its worker stops, has
// no code to end it.
func TestAJobNobodyHasReadIsGivenBackWhenItsWorkerStops(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.refuse(jobClaim, js{"message": "not now"})
		claims := w.claims(anyJob...)
		reading := readerOf(t, claims)
		reading.refusal()
		w.offer(highlightJobs("job-1")...)
		w.announce(waitingJob("highlighting"))
		synctest.Wait()
		w.counts("the job is claimed", 1, 2)

		claims.Close()

		sameOnTheWire(t, "the ends said", w.sent(jobSettle), []js{givenBack("job-1")})
		reading.ended()
	})
}

// One of two workers that stops takes nothing from the other.
func TestOneWorkerOfTwoStopsAndTheOtherWorksOn(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1", "job-2")...)
		stopping := w.claims(anyJob...)
		readerOf(t, stopping).job()
		staying := xynolog.NewWorker(anyJob, nil, nil)
		reading := readerOf(t, w.client.Job.Claim(staying, nil))
		job := reading.job()

		stopping.Close()

		sameOnTheWire(t, "the ends said", w.sent(jobSettle), []js{givenBack("job-1")})
		lists := w.sent(registerWorkers)
		last := lists[len(lists)-1]["workers"].([]any)
		if len(last) != 2 || last[0].(js)["id"] != nil || last[1].(js)["id"] != string(staying.Id()) {
			t.Errorf("the last list names %v", last)
		}
		w.offer(highlightJobs("job-3")...)
		complete(t, job)
		complete(t, reading.job())
	})
}

func TestAClientThatClosesEndsItsWorkersClaims(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		reading := readerOf(t, w.claims(anyJob...))
		came := reading.coming()
		synctest.Wait()
		w.client.Close()
		if one := reading.read(came); !one.ended {
			t.Errorf("the claims of a closed client handed out %T, refusal %+v", one.job, one.refusal)
		}
	})
}

// WORKER-CONTRACT L7: the job in hand is its worker's, and not its client's.
func TestAnEndAClosedClientCouldNotSayIsSaidByTheNextTheWorkerIsGivenTo(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		first := newQueueWorld(t)
		first.offer(highlightJobs("job-1")...)
		first.refuse(jobSettle, nobodyAnswers(jobSettle))
		worker := xynolog.NewWorker(anyJob, nil, nil)
		reading := readerOf(t, first.client.Job.Claim(worker, nil))
		job := reading.job()
		ending := make(chan error, 1)
		go func() {
			_, err := job.Complete(context.Background(), foundSome(t, 9), nil)
			ending <- err
		}()
		synctest.Wait()

		first.client.Close()

		if err := <-ending; failedUnder(t, err) != "bus.closed" {
			t.Errorf("the end nobody answered failed with %v", err)
		}
		reading.ended()

		second := newQueueWorld(t)
		second.hold(merged(highlightJobs("job-1")[0], js{"worker": worker.Id()}))
		second.offer(highlightJobs("job-2")...)
		next := readerOf(t, second.client.Job.Claim(worker, nil)).job()
		if next.JobId().String() != "job-2" {
			t.Errorf("%s was handed out", next.JobId())
		}
		if order := second.order(); !slices.Equal(order, []bus.Channel{registerWorkers, jobSettle, jobClaim}) {
			t.Errorf("sent %v", order)
		}
		sameOnTheWire(t, "the result said", second.sent(jobSettle)[0]["result"], js{"found": 9})
		complete(t, next)
	})
}

// A worker that is given to another client while the first still works takes its
// job with it, and the first client's claims end.
func TestAWorkerGivenToAnotherClientGoesOnThereWithTheJobInHand(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		first, second := newQueueWorld(t), newQueueWorld(t)
		first.offer(highlightJobs("job-1")...)
		worker := xynolog.NewWorker(anyJob, nil, nil)
		before := readerOf(t, first.client.Job.Claim(worker, nil))
		job := before.job()
		second.hold(merged(highlightJobs("job-1")[0], js{"worker": worker.Id()}))
		second.offer(highlightJobs("job-2")...)
		reading := readerOf(t, second.client.Job.Claim(worker, nil))
		came := reading.coming()
		synctest.Wait()
		second.counts("while the job is held", 1, 0)

		if reply := complete(t, job); !reply.Accepted {
			t.Errorf("the end was answered %+v", reply)
		}

		if said := first.said(); len(said) != 0 {
			t.Errorf("the first client said %v", said)
		}
		sameOnTheWire(t, "the end the second said", second.sent(jobSettle), []js{{"jobId": "job-1", "attempt": 1, "outcome": "completed", "result": js{"found": 0}}})
		complete(t, reading.jobOf(came))
		before.ended()
	})
}

// What a held job says while no client has its worker is refused, and its end is
// kept for the next.
func TestAJobHeldByAWorkerNoClientHasIsEndedByTheNext(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		first := newQueueWorld(t)
		first.offer(highlightJobs("job-1")...)
		worker := xynolog.NewWorker(anyJob, nil, nil)
		job := readerOf(t, first.client.Job.Claim(worker, nil)).job()
		first.client.Close()
		synctest.Wait()
		if err := job.Progress(t.Context(), api.JobProgress{Percentage: 50}); failedUnder(t, err) != "bus.closed" || job.Settled() {
			t.Errorf("progress of a job no client has: %v", err)
		}
		if _, err := job.Complete(t.Context(), foundSome(t, 1), nil); failedUnder(t, err) != "bus.closed" || !job.Settled() {
			t.Errorf("the end of a job no client has: %v", err)
		}
		second := newQueueWorld(t)
		second.hold(merged(highlightJobs("job-1")[0], js{"worker": worker.Id()}))
		readerOf(t, second.client.Job.Claim(worker, nil)).coming()
		synctest.Wait()
		sameOnTheWire(t, "the result said", second.sent(jobSettle)[0]["result"], js{"found": 1})
	})
}

// ── A held job commits for itself ───────────────────────────────────────
//
// WORKER-CONTRACT § Committing annotations (A1, A4, A5), and L9.

const (
	quickCommit = 60 * time.Millisecond
	commitAgain = 25 * time.Millisecond
)

// aCommittingJob is claims whose commits are quick, and the one job they hold.
func aCommittingJob(t *testing.T, w *queueWorld) (*xynolog.Claims, *xynolog.HeldMarkJob) {
	t.Helper()
	w.offer(highlightJobs("job-1")...)
	claims := w.client.Job.Claim(xynolog.NewWorker(anyJob, nil, nil), &api.ClaimOptions{
		MarkCommitTimeoutMs: new(int(quickCommit.Milliseconds())), MarkCommitAgainMs: new(int(commitAgain.Milliseconds())),
	})
	return claims, readerOf(t, claims).job()
}

// commitOne commits one annotation on the job's resource, and is how long that
// took and how it failed.
func commitOne(t *testing.T, ctx context.Context, job *xynolog.HeldMarkJob) (time.Duration, error) {
	t.Helper()
	batch, began := batchOf(t, "ann-1"), time.Now()
	err := job.Commit(ctx, job.ResourceId(), batch, nil)
	return time.Since(began), err
}

func TestJobCommitChannelsAreTheRepliesOfACommit(t *testing.T) {
	replies := bus.MarkCommit.Replies()
	if want := []bus.Channel{replies.Result, replies.Failure}; !slices.Equal(xynolog.JobCommitChannels, want) {
		t.Errorf("JobCommitChannels is %v, want %v", xynolog.JobCommitChannels, want)
	}
}

func TestACommitIsARequestThatCitesTheJobAndIsOverWhenTheRecordAcknowledgesItAndNotBefore(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		job := readerOf(t, w.claims(anyJob...)).job()
		// A job commits on more than one resource: here, on one that is not its own.
		began := time.Now()
		if err := job.Commit(t.Context(), resourceOf(t, "res-new"), batchOf(t, "ann-1", "ann-2"), nil); err != nil {
			t.Fatal(err)
		}
		if waited := time.Since(began); waited != 50*time.Millisecond {
			t.Errorf("the commit was over after %s, and the record acknowledged it after 50ms", waited)
		}
		sameOnTheWire(t, "the commit sent", w.sent(markCommit), []js{{
			"resourceId": "res-new", "annotations": []js{anAnnotation("ann-1"), anAnnotation("ann-2")}, "jobId": "job-1", "attempt": 1,
		}})
		if w.requested(markCommit)[0].CorrelationId == nil {
			t.Error("a commit is a request, answered at its correlation id")
		}
		complete(t, job)
	}, xynologtest.Deliver{}, xynologtest.Delay{For: 50 * time.Millisecond})
}

func TestABatchOfNoAnnotationsIsNoCommit(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		_, job := aCommittingJob(t, w)
		if err := job.Commit(t.Context(), job.ResourceId(), nil, nil); err != nil {
			t.Error(err)
		}
		if sent := w.sent(markCommit); len(sent) != 0 {
			t.Errorf("sent %v", sent)
		}
	})
}

func TestACommitTheRecordRefusesFailsWithTheRecordsReasonAndIsNotSentAgain(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.refuse(markCommit, js{"message": "the record could not append"})
		_, job := aCommittingJob(t, w)
		_, err := commitOne(t, t.Context(), job)
		if failedUnder(t, err) != "bus.rejected" || !strings.Contains(err.Error(), "the record could not append") {
			t.Errorf("failed with %v", err)
		}
		time.Sleep(3 * quickCommit)
		if sent := len(w.sent(markCommit)); sent != 1 {
			t.Errorf("sent %d times", sent)
		}
	})
}

// WORKER-CONTRACT A5: the batch sent again is the one the commit was called
// with, whatever its caller has done with the slice since.
func TestACommitNobodyAnswersIsSentAgainAtOnceAsARequestOfItsOwn(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		_, job := aCommittingJob(t, w)
		batch := batchOf(t, "ann-1", "ann-2")
		began, over := time.Now(), make(chan error, 1)
		go func() { over <- job.Commit(t.Context(), resourceOf(t, "res-new"), batch, usedNamed("a")) }()
		synctest.Wait()
		batch[0] = batchOf(t, "ann-9")[0]
		if err := <-over; err != nil || time.Since(began) != quickCommit {
			t.Errorf("established by the second: %v, after %s", err, time.Since(began))
		}
		sent := w.requested(markCommit)
		if len(sent) != 2 || string(sent[0].Payload) != string(sent[1].Payload) || *sent[0].CorrelationId == *sent[1].CorrelationId {
			t.Errorf("sent %+v", sent)
		}
	}, xynologtest.Deliver{}, xynologtest.DropReply{})
}

func TestACommitNobodyEverAnswersFailsAsItsSecondSendingDid(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		_, job := aCommittingJob(t, w)
		took, err := commitOne(t, t.Context(), job)
		if failedUnder(t, err) != "bus.timeout" || took != 2*quickCommit || len(w.sent(markCommit)) != 2 {
			t.Errorf("sent %d times, and failed with %v after %s", len(w.sent(markCommit)), err, took)
		}
	}, xynologtest.Deliver{}, xynologtest.DropReply{}, xynologtest.DropReply{})
}

// An answer that cannot be read is no yes, and no refusal either.
func TestACommitAnsweredWithWhatCannotBeReadIsSentAgainOnce(t *testing.T) {
	for unread, failure := range map[int]api.RequestFailureCode{1: "", 2: "error"} {
		withAQueue(t, func(t *testing.T, w *queueWorld) {
			w.transport.QueueReply(markCommit, make([]json.RawMessage, unread)...)
			_, job := aCommittingJob(t, w)
			took, err := commitOne(t, t.Context(), job)
			if failedUnder(t, err) != failure || took != commitAgain || len(w.sent(markCommit)) != 2 {
				t.Errorf("%d unread: sent %d times, and failed with %v after %s", unread, len(w.sent(markCommit)), err, took)
			}
		})
	}
}

func TestACommitIsSentAgainAfterAFailureTheFollowRuleNamesAndAfterNoOther(t *testing.T) {
	again := map[bool]int{}
	for _, named := range api.CodeVocabularies["busRequest"] {
		code := api.BusRequestErrorCode(named)
		wire, stated := code.Wire()
		if !stated {
			continue
		}
		failure := api.RequestFailureCodeOfBusRequest(code)
		follows := xynolog.RetryRuleFollow.Retryable(xynolog.RetryFacts{Code: &failure})
		again[follows]++
		t.Run(string(wire), func(t *testing.T) {
			withAQueue(t, func(t *testing.T, w *queueWorld) {
				w.refuse(markCommit, js{"message": "refused", "code": wire})
				_, job := aCommittingJob(t, w)
				_, err := commitOne(t, t.Context(), job)
				sent := len(w.sent(markCommit))
				if follows && (err != nil || sent != 2) || !follows && (failedUnder(t, err) != failure || sent != 1) {
					t.Errorf("sent %d times, and failed with %v", sent, err)
				}
			})
		})
	}
	if again[true] == 0 || again[false] == 0 {
		t.Errorf("the two sides are not both tried: %v", again)
	}
}

func refusedTimes(times int) []js {
	return slices.Repeat([]js{nobodyAnswers(markCommit)}, times)
}

func TestACommitIsOverWhenItsNextSendingWouldBeginAfterItsTime(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.refuse(markCommit, refusedTimes(10)...)
		_, job := aCommittingJob(t, w)
		took, err := commitOne(t, t.Context(), job)
		// Sent at 0, 25, 50, 75 and 100 of its 120 ms, and over at once then.
		if failedUnder(t, err) != "bus.peer-unavailable" || took != 4*commitAgain || len(w.sent(markCommit)) != 5 {
			t.Errorf("sent %d times, and failed with %v after %s", len(w.sent(markCommit)), err, took)
		}
	})
}

func TestASendingWaitsNoLongerThanItsCommitsTime(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.refuse(markCommit, refusedTimes(3)...)
		_, job := aCommittingJob(t, w)
		took, err := commitOne(t, t.Context(), job)
		// The fourth is sent at 75 of its 120 ms, and is given what is left.
		if failedUnder(t, err) != "bus.timeout" || took != 2*quickCommit || len(w.sent(markCommit)) != 4 {
			t.Errorf("sent %d times, and failed with %v after %s", len(w.sent(markCommit)), err, took)
		}
	}, xynologtest.Deliver{}, xynologtest.Deliver{}, xynologtest.Deliver{}, xynologtest.Deliver{}, xynologtest.DropReply{})
}

// WORKER-CONTRACT L9: what ends a commit that waits, for its answer or between
// two sendings, does not wait with it, and nothing more is sent.
func TestACommitThatWaitsIsEndedByTheEndOfItsAttemptByAStopOrByItsCaller(t *testing.T) {
	waits := map[string]struct {
		reply   xynologtest.FaultAction
		refused []js
	}{
		"while it waits for the answer": {xynologtest.DropReply{}, nil},
		"between two sendings":          {xynologtest.Deliver{}, refusedTimes(1)},
	}
	ends := map[string]struct {
		end  func(t *testing.T, claims *xynolog.Claims, job *xynolog.HeldMarkJob, abandon context.CancelFunc)
		said string
	}{
		"completed": {func(t *testing.T, _ *xynolog.Claims, job *xynolog.HeldMarkJob, _ context.CancelFunc) {
			complete(t, job)
		}, "completed"},
		"failed": {func(t *testing.T, _ *xynolog.Claims, job *xynolog.HeldMarkJob, _ context.CancelFunc) {
			reply, err := job.Fail(t.Context(), "the work failed", api.JobFailure{}, nil)
			taken(t, reply, err)
		}, "failed"},
		"released": {func(t *testing.T, _ *xynolog.Claims, job *xynolog.HeldMarkJob, _ context.CancelFunc) {
			reply, err := job.Release(t.Context(), nil, nil)
			taken(t, reply, err)
		}, "released"},
		"stopped": {func(_ *testing.T, claims *xynolog.Claims, _ *xynolog.HeldMarkJob, _ context.CancelFunc) {
			claims.Close()
		}, "released"},
		"abandoned": {func(_ *testing.T, _ *xynolog.Claims, _ *xynolog.HeldMarkJob, abandon context.CancelFunc) { abandon() }, ""},
	}
	for waiting, wait := range waits {
		for how, one := range ends {
			t.Run(how+" "+waiting, func(t *testing.T) {
				withAQueue(t, func(t *testing.T, w *queueWorld) {
					w.refuse(markCommit, wait.refused...)
					claims, job := aCommittingJob(t, w)
					ctx, abandon := context.WithCancel(t.Context())
					defer abandon()
					began, over := time.Now(), make(chan error, 1)
					go func() {
						_, err := commitOne(t, ctx, job)
						over <- err
					}()
					time.Sleep(commitAgain / 2)
					one.end(t, claims, job, abandon)
					err := <-over
					if took := time.Since(began); took != commitAgain/2 {
						t.Errorf("the commit went on for %s after its end", took-commitAgain/2)
					}
					ended := []js{}
					if one.said == "" {
						if !errors.Is(err, context.Canceled) {
							t.Errorf("failed with %v, want its context's error", err)
						}
					} else {
						ended = append(ended, js{"outcome": one.said})
						if failedUnder(t, err) != "bus.closed" {
							t.Errorf("failed with %v", err)
						}
					}
					time.Sleep(3 * quickCommit)
					if sent := len(w.sent(markCommit)); sent != 1 {
						t.Errorf("sent %d times", sent)
					}
					outcomes := []js{}
					for _, end := range w.sent(jobSettle) {
						outcomes = append(outcomes, js{"outcome": end["outcome"]})
					}
					sameOnTheWire(t, "the ends said", outcomes, ended)
				}, xynologtest.Deliver{}, wait.reply)
			})
		}
	}
}

// WORKER-CONTRACT L9, X1: a stop asked of the job ends no commit.
func TestAStopAskedOfAJobEndsNoCommit(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		_, job := aCommittingJob(t, w)
		over := make(chan error, 1)
		go func() {
			_, err := commitOne(t, t.Context(), job)
			over <- err
		}()
		synctest.Wait()
		w.announce(jobOneNow(3, stopAsked))
		synctest.Wait()
		if !job.Cancelled().Value() {
			t.Error("the stop was not signalled")
		}
		if err := <-over; err != nil || len(w.sent(markCommit)) != 2 {
			t.Errorf("sent %d times, and failed with %v", len(w.sent(markCommit)), err)
		}
	}, xynologtest.Deliver{}, xynologtest.DropReply{})
}

// A worker that never commits names nothing more in its stream.
func TestACommitOverAStreamThatNamesNoReplyToItIsNotSent(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := queueWorldOf(t, xynolog.JobClaimChannels)
		_, job := aCommittingJob(t, w)
		if _, err := commitOne(t, t.Context(), job); failedUnder(t, err) != "bus.unsubscribed" {
			t.Errorf("failed with %v", err)
		}
		if sent := w.sent(markCommit); len(sent) != 0 {
			t.Errorf("sent %v", sent)
		}
	})
}

func TestASettledJobCommitsNothing(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		_, job := aCommittingJob(t, w)
		complete(t, job)
		for _, batch := range [][]api.Annotation{batchOf(t, "ann-1"), nil} {
			if err := job.Commit(t.Context(), job.ResourceId(), batch, nil); err == nil || !strings.Contains(err.Error(), "already settled: it cannot say mark:commit") {
				t.Errorf("failed with %v", err)
			}
		}
		if sent := w.sent(markCommit); len(sent) != 0 {
			t.Errorf("sent %v", sent)
		}
	})
}

// ── Vitals and the stall rule ───────────────────────────────────────────

func TestVitalsSayWhatTheWorkerHeardHoldsAndHasDone(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		claims := w.claims(anyJob...)
		if vitals := claims.Vitals(); vitals != (api.WorkerVitals{}) {
			t.Errorf("before any claim, %+v", vitals)
		}
		reading := readerOf(t, claims)
		job := reading.job()
		holding := claims.Vitals()
		if active := holding.ActiveJob; active == nil || active.JobId != job.JobId() || active.Type != api.JobTypeMark || active.Since != *holding.LastClaimAt {
			t.Errorf("holding a job, %+v", holding)
		}
		if *holding.LastActivityAt != *holding.LastClaimAt || holding.LastQueuedEventAt != nil || holding.LastFinishedAt != nil {
			t.Errorf("holding a job, %+v", holding)
		}

		// Every announcement of a job that waits is stamped, and no other is.
		w.announce(jobOneNow(3, nil))
		synctest.Wait()
		if heard := claims.Vitals().LastQueuedEventAt; heard != nil {
			t.Errorf("what is said of a running job is stamped %s", *heard)
		}
		w.announce(waitingJob("highlighting"))
		synctest.Wait()
		if claims.Vitals().LastQueuedEventAt == nil {
			t.Error("the announcement of a waiting job is not stamped")
		}

		complete(t, job)
		if done := claims.Vitals(); done.ActiveJob != nil || done.JobsCompleted != 1 || done.LastFinishedAt == nil {
			t.Errorf("after the completion, %+v", done)
		}

		// A failure stamps the finish and counts no completion.
		w.offer(highlightJobs("job-2")...)
		w.announce(waitingJob("highlighting"))
		second := reading.job()
		time.Sleep(time.Second)
		before := *claims.Vitals().LastFinishedAt
		reply, err := second.Fail(t.Context(), "kaboom", api.JobFailure{}, nil)
		taken(t, reply, err)
		if done := claims.Vitals(); done.JobsCompleted != 1 || *done.LastFinishedAt == before {
			t.Errorf("after the failure, %+v", done)
		}
	})
}

// quickClaims is claims that look for a stall every tenth of a second, and find
// one after four.
func quickClaims(w *queueWorld) *xynolog.Claims {
	return w.client.Job.Claim(xynolog.NewWorker(anyJob, nil, nil), &api.ClaimOptions{HeldJobStallMs: new(400), HeldJobStallCheckMs: new(100)})
}

// holdSilent holds job past the stall's threshold and the next look after it,
// then completes it.
func holdSilent(t *testing.T, job *xynolog.HeldMarkJob) {
	t.Helper()
	time.Sleep(600 * time.Millisecond)
	complete(t, job)
}

func stalledJobs(stalls iter.Seq[*api.HeldJobStall]) []string {
	ids := []string{}
	for stall := range stalls {
		ids = append(ids, stall.JobId.String())
	}
	return ids
}

// WORKER-CONTRACT V2: a job that reports, or keeps committing, shows that it is
// worked on.
func TestAHeldJobThatShowsNoActivityIsStalledAndOneThatReportsOrCommitsIsNot(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1", "job-2", "job-3")...)
		claims := quickClaims(w)
		stalled := claims.Stalled()
		reading := readerOf(t, claims)
		for _, active := range []func(job *xynolog.HeldMarkJob, step int) error{
			func(job *xynolog.HeldMarkJob, step int) error {
				return job.Progress(t.Context(), api.JobProgress{Percentage: float64(step)})
			},
			func(job *xynolog.HeldMarkJob, step int) error {
				return job.Commit(t.Context(), job.ResourceId(), batchOf(t, fmt.Sprintf("ann-%d", step)), nil)
			},
		} {
			job := reading.job()
			for step := range 10 {
				time.Sleep(100 * time.Millisecond)
				if err := active(job, step); err != nil {
					t.Fatal(err)
				}
			}
			complete(t, job)
		}
		holdSilent(t, reading.job())
		claims.Close()

		stalls := slices.Collect(stalled)
		if len(stalls) != 1 || stalls[0].JobId.String() != "job-3" || stalls[0].JobType != api.JobTypeMark || stalls[0].SilentForMs != 500 || stalls[0].ThresholdMs != 400 {
			t.Errorf("stalled %+v", stalls)
		}
	})
}

func TestAWorkerThatIsIdleOrWhoseEndWaitsForItsAnswerIsNeverStalled(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		claims := quickClaims(w)
		stalled := claims.Stalled()
		reading := readerOf(t, claims)
		complete(t, reading.job())
		reading.coming()
		time.Sleep(5 * time.Second)
		claims.Close()
		if jobs := stalledJobs(stalled); len(jobs) != 0 {
			t.Errorf("stalled %v", jobs)
		}
	}, xynologtest.Deliver{}, xynologtest.DropReply{})
}

func TestAFirstReaderOfStallsHearsTheLatestBeforeItAndALaterOneOnlyWhatFollows(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		beyond := 5
		before := timing.ErrorsKeptForFirstReaderCount + beyond
		var ids []string
		for n := range before + 1 {
			ids = append(ids, fmt.Sprintf("job-%d", n))
		}
		w.offer(highlightJobs(ids...)...)
		claims := quickClaims(w)
		reading := readerOf(t, claims)
		// Each is stalled while nobody reads the stalls.
		for range before {
			holdSilent(t, reading.job())
		}

		first, later := claims.Stalled(), claims.Stalled()
		holdSilent(t, reading.job())
		claims.Close()

		if jobs := stalledJobs(first); !slices.Equal(jobs, ids[beyond:]) {
			t.Errorf("the first reader heard of %v", jobs)
		}
		if jobs := stalledJobs(later); !slices.Equal(jobs, ids[before:]) {
			t.Errorf("a later one heard of %v", jobs)
		}
	})
}

func TestAFirstReaderOfStallsWhoComesAfterTheClaimingHasEndedHearsNothing(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		claims := quickClaims(w)
		// Kept for a first reader, until the claiming ends.
		holdSilent(t, readerOf(t, claims).job())
		claims.Close()
		if jobs := stalledJobs(claims.Stalled()); len(jobs) != 0 {
			t.Errorf("heard of %v", jobs)
		}
	})
}

// ── Each job has a trace of its own (WORKER-CONTRACT T1) ────────────────

// aReplysTrace is the trace a claim's reply arrives in.
var aReplysTrace = api.TraceCarrier{
	Traceparent: "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01",
	Tracestate:  new("vendor=value"),
}

// inAnotherSpan is ctx in a span of a trace of its own, whose id is digit's.
func inAnotherSpan(ctx context.Context, digit string) context.Context {
	return xynolog.Continuing(ctx, &api.TraceCarrier{Traceparent: "00-" + strings.Repeat(digit, 32) + "-" + strings.Repeat(digit, 16) + "-01"})
}

// inTheJobsSpan is ctx in the span a worker's code opened for job, in the job's
// trace, and what is sent in that span states.
func inTheJobsSpan(ctx context.Context, job xynolog.HeldJob) (forTheJob context.Context, stated string) {
	own := job.Trace()
	forTheJob, span := (&sampling.Tracer{Samples: true}).Start(xynolog.Continuing(ctx, &own), "job:mark")
	begun := span.SpanContext()
	return forTheJob, fmt.Sprintf("00-%s-%s-%s", begun.TraceID(), begun.SpanID(), begun.TraceFlags())
}

// everyMessage is every kind of message a held job sends up to its completion.
var everyMessage = []bus.Channel{bus.JobReportProgress.Channel(), bus.JobCheckpoint.Channel(), markCommit, jobSettle}

// sendingEverything sends each of everyMessage for job from code in ctx.
func sendingEverything(t *testing.T, ctx context.Context, job *xynolog.HeldMarkJob) {
	t.Helper()
	if err := job.Progress(ctx, api.JobProgress{Percentage: 50}); err != nil {
		t.Fatal(err)
	}
	if err := job.Checkpoint(ctx, api.JobCheckpoint{CompletedUnits: []string{"Person"}}); err != nil {
		t.Fatal(err)
	}
	if err := job.Commit(ctx, job.ResourceId(), batchOf(t, "ann-1"), nil); err != nil {
		t.Fatal(err)
	}
	reply, err := job.Complete(ctx, foundSome(t, 1), nil)
	taken(t, reply, err)
}

func TestAClaimAndAListAreMadeInNoTraceWhateverSpanTheyFollow(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		reading := readerOf(t, w.claims(marking("tagging")))
		came := reading.coming()
		synctest.Wait()
		tagging := runningJob("job-1", "mark", nil, toTag)
		w.offer(tagging, merged(tagging, js{"metadata": merged(tagging["metadata"].(js), js{"id": "job-2"})}), merged(tagging, js{"metadata": merged(tagging["metadata"].(js), js{"id": "job-3"})}))
		w.announce(waitingJob("tagging"))
		for digit, end := range []func(ctx context.Context, job *xynolog.HeldMarkJob) (api.JobReply, error){
			func(ctx context.Context, job *xynolog.HeldMarkJob) (api.JobReply, error) {
				return job.Complete(ctx, foundSome(t, 0), nil)
			},
			func(ctx context.Context, job *xynolog.HeldMarkJob) (api.JobReply, error) {
				return job.Fail(ctx, "kaboom", api.JobFailure{}, nil)
			},
			func(ctx context.Context, job *xynolog.HeldMarkJob) (api.JobReply, error) {
				return job.Release(ctx, nil, nil)
			},
		} {
			reply, err := end(inAnotherSpan(t.Context(), fmt.Sprint(digit+7)), reading.jobOf(came))
			taken(t, reply, err)
			came = reading.coming()
		}
		synctest.Wait()
		// The first, the one the announcement woke, and one after each end.
		if made := w.madeIn(jobClaim); !slices.Equal(made, []string{"", "", "", "", ""}) {
			t.Errorf("the claims were made in %q", made)
		}
		if made := w.madeIn(registerWorkers); !slices.Equal(made, []string{""}) {
			t.Errorf("the lists were said in %q", made)
		}
	})
}

func TestAHeldJobStatesTheTraceItsReplyArrivedInAndOneOfItsOwnWhenItArrivedInNone(t *testing.T) {
	// The first claim's own answer is lost on the wire, and the test answers it by hand.
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		reading := readerOf(t, w.claims(anyJob...))
		came := reading.coming()
		synctest.Wait()
		w.answerFirstClaim(highlightJobs("job-1")[0], aReplysTrace)
		first := reading.jobOf(came)
		sameOnTheWire(t, "the trace the first job states", first.Trace(), aReplysTrace)

		w.offer(highlightJobs("job-2", "job-3")...)
		reply, err := first.Complete(inAnotherSpan(t.Context(), "7"), foundSome(t, 0), nil)
		taken(t, reply, err)
		var own []string
		for range 2 {
			job := reading.job()
			begun := job.Trace()
			parts := strings.Split(begun.Traceparent, "-")
			if len(parts) != 4 || parts[0] != "00" || len(parts[1]) != 32 || len(parts[2]) != 16 || parts[3] != "00" || begun.Tracestate != nil {
				t.Errorf("a job whose reply arrived in no trace states %+v, want a trace and a span of it, unsampled where no tracer is installed", begun)
			}
			own = append(own, traceIn(begun))
			complete(t, job)
		}
		if own[0] == own[1] || slices.Contains(own, traceIn(aReplysTrace)) || slices.Contains(own, strings.Repeat("7", 32)) {
			t.Errorf("the traces %v are not each job's own", own)
		}
	}, xynologtest.DropReply{})
}

// The reply is read in no trace where the installed tracer's sampler dropped its
// arrival's span, and the job is begun in a trace whose ids are not the dropped
// span's.
func TestAHeldJobWhoseReplysArrivalSpanWasDroppedStatesATraceOfItsOwn(t *testing.T) {
	dropping := &sampling.Tracer{Samples: false}
	otel.SetTracerProvider(dropping.Provider())
	t.Cleanup(func() { otel.SetTracerProvider(noop.NewTracerProvider()) })
	if read := xynolog.Received(bus.JobClaim.Result().Channel(), nil, nil); read != nil {
		t.Fatalf("a reply whose arrival span was dropped is read in %+v", read)
	}
	dropped := dropping.Begun()[0].Begun
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1")...)
		job := readerOf(t, w.claims(anyJob...)).job()
		stated := job.Trace()
		parts := strings.Split(stated.Traceparent, "-")
		if parts[3] != "00" || parts[1] == dropped.TraceID().String() || parts[2] == dropped.SpanID().String() {
			t.Errorf("the job states %s, and the dropped span is %s of %s", stated.Traceparent, dropped.SpanID(), dropped.TraceID())
		}
		complete(t, job)
	})
}

// What a job sends from code in no trace, or in a span of another, is sent in
// the job's: a job never sends under none.
func TestWhatAJobSendsIsSentInItsOwnTraceWhateverItsCodeIsIn(t *testing.T) {
	for name, codeIn := range map[string]func(context.Context) context.Context{
		"no trace":     func(ctx context.Context) context.Context { return ctx },
		"another span": func(ctx context.Context) context.Context { return inAnotherSpan(ctx, "9") },
	} {
		t.Run(name, func(t *testing.T) {
			withAQueue(t, func(t *testing.T, w *queueWorld) {
				_, job := aCommittingJob(t, w)
				own := traceIn(job.Trace())
				sendingEverything(t, codeIn(t.Context()), job)
				for _, channel := range everyMessage {
					if made := w.madeIn(channel); !slices.Equal(made, []string{own}) {
						t.Errorf("%s was sent in %q, want %q", channel, made, own)
					}
				}
			})
		})
	}
}

func TestAJobFailedOrReleasedFromCodeInAnotherTraceIsEndedInItsOwn(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		w.offer(highlightJobs("job-1", "job-2")...)
		reading := readerOf(t, w.claims(anyJob...))
		failed := reading.job()
		reply, err := failed.Fail(inAnotherSpan(t.Context(), "8"), "kaboom", api.JobFailure{}, nil)
		taken(t, reply, err)
		released := reading.job()
		reply, err = released.Release(inAnotherSpan(t.Context(), "9"), nil, nil)
		taken(t, reply, err)
		if made, want := w.madeIn(jobSettle), []string{traceIn(failed.Trace()), traceIn(released.Trace())}; !slices.Equal(made, want) {
			t.Errorf("the ends were said in %q, want %q", made, want)
		}
	})
}

// What a job sends from inside the span its worker's code opened for it, in the
// job's trace, is sent in that span: the worker's own spans for the job nest.
func TestWhatAJobSendsFromASpanOfItsOwnTraceIsSentInThatSpan(t *testing.T) {
	withAQueue(t, func(t *testing.T, w *queueWorld) {
		_, job := aCommittingJob(t, w)
		forTheJob, stated := inTheJobsSpan(t.Context(), job)
		sendingEverything(t, forTheJob, job)
		for _, channel := range everyMessage {
			sent := w.requested(channel)
			if len(sent) != 1 || sent[0].Trace == nil || sent[0].Trace.Traceparent != stated {
				t.Errorf("%s was sent as %+v, want under %s", channel, sent, stated)
			}
		}
	})
}

// What the worker itself says of a job is said in the job's trace, whether its
// reply arrived in one or not: that its params cannot be read, that its code let
// go of it, that it is given back, and the question how it stands.
func TestWhatIsSaidOfAJobByItsWorkerIsSaidInTheJobsTrace(t *testing.T) {
	unreadable := js{"motivation": "highlighting", "density": "many"}
	for why, one := range map[string]struct {
		params js
		then   func(t *testing.T, claims *xynolog.Claims, reading *reader, job xynolog.HeldJob)
	}{
		"its params cannot be read": {unreadable, nil},
		"its code let go of it":     {toHighlight, func(t *testing.T, _ *xynolog.Claims, reading *reader, _ xynolog.HeldJob) { reading.coming() }},
		"its worker stops":          {toHighlight, func(t *testing.T, claims *xynolog.Claims, _ *reader, _ xynolog.HeldJob) { claims.Close() }},
	} {
		for arrives, arrivedIn := range map[string]*api.TraceCarrier{"in a trace": &aReplysTrace, "in none": nil} {
			t.Run(why+", its reply arriving "+arrives, func(t *testing.T) {
				schedule := []xynologtest.FaultAction{xynologtest.Deliver{}}
				if arrivedIn != nil {
					schedule = []xynologtest.FaultAction{xynologtest.DropReply{}}
				}
				withAQueue(t, func(t *testing.T, w *queueWorld) {
					job := runningJob("job-1", "mark", nil, one.params)
					claims := w.claims(anyJob...)
					reading := readerOf(t, claims)
					if arrivedIn == nil {
						w.offer(job)
					}
					came := reading.coming()
					synctest.Wait()
					if arrivedIn != nil {
						w.answerFirstClaim(job, *arrivedIn)
					}
					want := ""
					if one.then != nil {
						held := reading.jobOf(came)
						want = traceIn(held.Trace())
						one.then(t, claims, reading, held)
					}
					synctest.Wait()
					ends := w.madeIn(jobSettle)
					if len(ends) != 1 || ends[0] == "" {
						t.Fatalf("the ends were said in %q", ends)
					}
					if arrivedIn != nil {
						want = traceIn(*arrivedIn)
					}
					if want != "" && ends[0] != want {
						t.Errorf("the end was said in %s, want %s", ends[0], want)
					}
				}, schedule...)
			})
		}
	}

	t.Run("two whose params cannot be read are two traces", func(t *testing.T) {
		withAQueue(t, func(t *testing.T, w *queueWorld) {
			w.offer(runningJob("job-1", "mark", nil, unreadable), runningJob("job-2", "mark", nil, unreadable), highlightJobs("job-3")[0])
			job := readerOf(t, w.claims(anyJob...)).job()
			if made := w.madeIn(jobSettle); len(made) != 2 || made[0] == made[1] || slices.Contains(made, "") || slices.Contains(made, traceIn(job.Trace())) {
				t.Errorf("their ends were said in %q, and the job after them is in %s", made, traceIn(job.Trace()))
			}
			complete(t, job)
		})
	})

	t.Run("how it stands is asked", func(t *testing.T) {
		withAQueue(t, func(t *testing.T, w *queueWorld) {
			w.offer(highlightJobs("job-1")...)
			job := readerOf(t, w.claims(anyJob...)).job()
			w.refuseAnnouncement()
			synctest.Wait()
			if made := w.madeIn(jobStatus); !slices.Equal(made, []string{traceIn(job.Trace())}) {
				t.Errorf("asked in %q, want %s", made, traceIn(job.Trace()))
			}
			complete(t, job)
		})
	})
}

// ── The worker suite's own jobs ─────────────────────────────────────────

// boundTo is value with each $var resolved by names.
func boundTo(t *testing.T, names js, value any) any {
	t.Helper()
	switch stated := value.(type) {
	case js:
		if name, isVar := stated["$var"].(string); isVar {
			bound, isBound := names[name]
			if !isBound {
				t.Fatalf("$%s is bound by nothing", name)
			}
			return bound
		}
		whole := js{}
		for name, member := range stated {
			whole[name] = boundTo(t, names, member)
		}
		return whole
	case []any:
		items := make([]any, len(stated))
		for i, item := range stated {
			items[i] = boundTo(t, names, item)
		}
		return items
	default:
		return value
	}
}

// The cases of the worker suite whose worker does a job of each kind to its end:
// a mark job, and a yield job of a resource and of a text. Each is read here and
// run as its worker driver runs it, over a stand-in that keeps the answers: a
// held job is described by its params as its verb's schema reads them, without
// the resource the dispatcher adds (WORKER-CONTRACT R3), and says on the wire
// what the case states.
func TestAJobOfEachKindIsDescribedAndDoneAsItsCaseStates(t *testing.T) {
	describes := map[string]reflect.Type{
		"lifecycle": reflect.TypeFor[api.HighlightingJobParams](), "resource-job": reflect.TypeFor[api.GenerationJobParams](), "text-job": reflect.TypeFor[api.AnchoredTextJobParams](),
	}
	ran := 0
	for _, stated := range protocoldata.LoadWorkerSuite(protocolroot.Root) {
		described, isOne := describes[stated.Name]
		if !isOne {
			continue
		}
		ran++
		t.Run(stated.Name, func(t *testing.T) {
			withAQueue(t, func(t *testing.T, w *queueWorld) { doneAsItsCaseStates(t, w, readAs[js](t, stated.JSON), described) })
		})
	}
	if ran != len(describes) {
		t.Errorf("the worker suite has %d of the %d cases", ran, len(describes))
	}
}

func doneAsItsCaseStates(t *testing.T, w *queueWorld, stated js, described reflect.Type) {
	// What the suite binds before a case begins, and the worker's id.
	names := js{"r1": "res-1", "client": "did:web:kb.example:users:u", "worker": "a worker"}
	var reading *reader
	var job xynolog.HeldJob
	said, isDescribed := []any{}, false
	for _, each := range stated["steps"].([]any) {
		step := each.(js)
		with, _ := step["with"].(js)
		if step["backend"] == "emit" && with["channel"] == string(bus.JobClaim.Result().Channel()) {
			w.offerReply(boundTo(t, names, with["payload"].(js)["response"]).(js))
			job = reading.read(reading.coming()).job
		}
		switch step["driver"] {
		case "claim":
			reading = readerOf(t, w.claims(readAs[[]api.JobFilter](t, boundTo(t, names, with["accepts"]))...))
		case "progress":
			if err := job.Progress(t.Context(), readAs[api.JobProgress](t, with)); err != nil {
				t.Fatal(err)
			}
		case "checkpoint":
			if err := job.Checkpoint(t.Context(), readAs[api.JobCheckpoint](t, with)); err != nil {
				t.Fatal(err)
			}
		case "complete":
			var instrument *[]api.Instrument
			if used, isStated := with["instrument"]; isStated {
				instrument = new(readAs[[]api.Instrument](t, used))
			}
			var reply api.JobReply
			var err error
			switch job := job.(type) {
			case *xynolog.HeldMarkJob:
				reply, err = job.Complete(t.Context(), readAs[api.MarkJobResult](t, with["result"]), instrument)
			case *xynolog.HeldYieldJob:
				reply, err = job.Complete(t.Context(), readAs[api.YieldJobResult](t, with["result"]), instrument)
			}
			taken(t, reply, err)
		case "fail":
			failure := api.JobFailure{FailureClass: new(readAs[api.FailureClass](t, with["failureClass"]))}
			reply, err := job.Fail(t.Context(), with["error"].(string), failure, nil)
			taken(t, reply, err)
		}
		if claimed, isClaimed := step["claimed"].(js); isClaimed {
			isDescribed = true
			description := boundTo(t, names, claimed["description"])
			var params any
			var err error
			switch job := job.(type) {
			case *xynolog.HeldMarkJob:
				params, err = job.Description().Member()
			case *xynolog.HeldYieldJob:
				params, err = job.Description().Member()
			}
			if err != nil || reflect.TypeOf(params) != described {
				t.Errorf("the job is described by a %T (%v), want a %s", params, err, described)
			}
			sameOnTheWire(t, "the job's description", params, description)
		}
		// What the job says is its payload: the body's other members are bound as the wire carries them, which no job decides.
		if body, isWire := step["body"].(js); isWire && slices.Contains(jobReached, bus.Channel(fmt.Sprint(body["channel"]))) {
			said = append(said, []any{body["channel"], boundTo(t, names, body["payload"])})
		}
	}
	if !isDescribed || len(said) < 2 {
		t.Errorf("the case describes no job, or says nothing of how it goes and ends: %v", said)
	}
	sameOnTheWire(t, "what the job said", w.said(), said)
}
