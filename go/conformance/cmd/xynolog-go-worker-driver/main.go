// Command xynolog-go-worker-driver is the Go SDK's worker driver: a worker
// written on the SDK, as the worker conformance suite drives it
// (protocol/conformance/worker/README.md, § The worker driver).
//
// It reaches the worker's surface only as a worker's author does: Job.Claim on
// the SDK's client, the claims it returns, and the held jobs they hand out.
//
// As a worker's code does, it runs each job it is handed in a span of its own,
// job:{jobType} carrying the job's id as job.id: opened in the trace the job
// states, where the job is handed to it, and ended once it has settled the
// job. Everything it does for the job it does in that span, but what a case
// gives continuing, a traceparent: that it does as a worker's code serving
// something else does, in a span of its own, elsewhere, in that trace, which
// carries no job.id. Started with OTEL_EXPORTER_OTLP_ENDPOINT in its
// environment, it exports its telemetry there over OTLP/HTTP, and has
// exported all of it by the time it exits.
package main

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"slices"
	"sync"

	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/trace"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/conformance/internal/protocol"
)

// asTheSuiteWroteIt is what a case states as the wire carries it, as the
// SDK's type for it. One the type refuses is the suite's mistake.
func asTheSuiteWroteIt[T any](args protocol.Arguments, name string) (T, error) {
	var value T
	raw, given := args[name]
	if !given {
		return value, protocol.Misused("%s is not given", name)
	}
	if err := json.Unmarshal(raw, &value); err != nil {
		return value, protocol.Misused("%s: %v", name, err)
	}
	return value, nil
}

// cursors is the cursors a case states for the units a job is part-way
// through; nil when it states none.
func cursors(args protocol.Arguments) (map[string]api.UnitCursor, error) {
	if _, given := args["unitCursors"]; !given {
		return nil, nil
	}
	return asTheSuiteWroteIt[map[string]api.UnitCursor](args, "unitCursors")
}

// units is the units a case states as finished; nil when it states none.
func units(args protocol.Arguments) ([]string, error) {
	if _, given := args["completedUnits"]; !given {
		return nil, nil
	}
	return protocol.Texts(args, "completedUnits")
}

// running is the held job, and the span it is run in.
type running struct {
	job  xynolog.HeldJob
	span trace.Span
}

// worker is one worker, and what the suite asked it to report.
type worker struct {
	// life ends when the driver is done: what tells the suite of the
	// claims stops with it.
	life context.Context
	end  context.CancelFunc

	mu        sync.Mutex
	transport *xynolog.HTTPTransport
	client    *xynolog.Client
	closed    bool
	claims    *xynolog.Claims
	// options is the claims' waits, as the case's timing states them.
	options api.ClaimOptions
	// held is the job the worker last came to hold, as its claims handed it
	// out.
	held     *running
	releases []func()
	reported api.ConnectionState
	// reporters is what says what the worker observes.
	reporters sync.WaitGroup
}

func (w *worker) Operations() []string {
	return []string{"open", "close", "subscribe-resource", "claim", "start", "progress", "checkpoint", "commit", "complete", "fail", "cancel", "vitals", "sync"}
}

func (w *worker) opened() (*xynolog.Client, error) {
	w.mu.Lock()
	defer w.mu.Unlock()
	if w.client == nil {
		return nil, protocol.Misused("no transport is open")
	}
	return w.client, nil
}

func (w *worker) claiming() (*xynolog.Claims, error) {
	w.mu.Lock()
	defer w.mu.Unlock()
	if w.claims == nil {
		return nil, protocol.Misused("the worker is not claiming")
	}
	return w.claims, nil
}

// tracerName is the tracer the driver's own spans are begun by.
const tracerName = "xynolog-conformance-driver"

// working is the held job, for something done for it, and the context it is
// done in: the job's span, or, when the case gives continuing, a span
// elsewhere, whose parent is that traceparent. done says it is done, however
// it went, and ends the span elsewhere.
func (w *worker) working(ctx context.Context, args protocol.Arguments) (held *running, inSpan context.Context, done func(), err error) {
	w.mu.Lock()
	held = w.held
	w.mu.Unlock()
	if held == nil {
		return nil, nil, nil, protocol.Misused("the worker has held no job")
	}
	traceparent, given, err := protocol.OptionalText(args, "continuing")
	if err != nil {
		return nil, nil, nil, err
	}
	if !given {
		return held, trace.ContextWithSpan(ctx, held.span), func() {}, nil
	}
	parent := trace.SpanContextFromContext(xynolog.Continuing(context.Background(), &api.TraceCarrier{Traceparent: traceparent}))
	if !parent.IsValid() {
		return nil, nil, nil, protocol.Misused("continuing is no W3C traceparent: %s", traceparent)
	}
	elsewhere, span := otel.Tracer(tracerName).Start(trace.ContextWithRemoteSpanContext(ctx, parent), "elsewhere")
	return held, elsewhere, func() { span.End() }, nil
}

// settling is working, for the job's settle: done also ends the job's span.
func (w *worker) settling(ctx context.Context, args protocol.Arguments) (*running, context.Context, func(), error) {
	held, inSpan, done, err := w.working(ctx, args)
	if err != nil {
		return nil, nil, nil, err
	}
	return held, inSpan, func() {
		done()
		held.span.End()
	}, nil
}

// report says the state the transport is in, unless it is the one last
// said.
func (w *worker) report(state api.ConnectionState) {
	w.mu.Lock()
	defer w.mu.Unlock()
	if w.reported != state {
		w.reported = state
		protocol.Say(api.ConformanceDriverLineState{State: string(state)})
	}
}

func (w *worker) Run(ctx context.Context, _ uint64, op string, args protocol.Arguments) (any, error) {
	switch op {
	case "open":
		return nil, w.open(args)
	case "close":
		return nil, w.close()
	case "subscribe-resource":
		return nil, w.subscribeResource(args)
	case "claim":
		return nil, w.claim(args)
	case "start":
		return nil, w.start(ctx, args)
	case "progress":
		return nil, w.progress(ctx, args)
	case "checkpoint":
		return nil, w.checkpoint(ctx, args)
	case "commit":
		return nil, w.commit(ctx, args)
	case "complete":
		return nil, w.complete(ctx, args)
	case "fail":
		return nil, w.fail(ctx, args)
	case "cancel":
		return nil, w.cancel(ctx, args)
	case "vitals":
		return w.vitals()
	case "sync":
		// Answers after everything the worker reported before it.
		return nil, nil
	}
	return nil, protocol.Misused("%s is not an operation of this driver", op)
}

func (w *worker) open(args protocol.Arguments) error {
	w.mu.Lock()
	open := w.client != nil
	w.mu.Unlock()
	if open {
		return protocol.Misused("a transport is already open")
	}
	clientTiming, transportTiming := xynolog.DefaultClientTiming(), xynolog.DefaultTransportTiming()
	var options api.ClaimOptions
	if err := protocol.Timing(args, &clientTiming, &transportTiming, &options); err != nil {
		return err
	}
	baseURL, err := protocol.Text(args, "baseUrl")
	if err != nil {
		return err
	}
	token, err := protocol.Text(args, "token")
	if err != nil {
		return err
	}
	var commits bool
	if raw, given := args["commits"]; given && json.Unmarshal(raw, &commits) != nil {
		return protocol.Misused("commits must be a boolean")
	}
	// What a worker's stream names for its claims, and for its commits when
	// it will make any, and no more: this worker awaits nothing else.
	channels := slices.Clone(xynolog.JobClaimChannels)
	if commits {
		channels = append(channels, xynolog.JobCommitChannels...)
	}
	transport := xynolog.NewHTTPTransport(xynolog.HTTPTransportConfig{
		BaseURL: baseURL, Token: xynolog.NewVariable(token), Channels: channels, HTTP: &http.Client{}, Timing: transportTiming,
	})
	// Taken at once, so every failure from the first request on is said, each
	// before the call that met it returns, until the transport closes.
	transport.Failures(func(failed *xynolog.TransportError) {
		protocol.Say(api.ConformanceDriverLineErrorStream{Error: protocol.Failure(failed)})
	})
	c := xynolog.NewClient(xynolog.ClientConfig{Transport: transport, Content: xynolog.NewHTTPContentTransport(transport), Gateway: transport, Timing: clientTiming})
	w.mu.Lock()
	w.transport, w.client, w.options = transport, c, options
	w.mu.Unlock()
	w.reporters.Add(1)
	go func() {
		defer w.reporters.Done()
		for state := range transport.State().Changes(context.Background()) {
			w.report(state)
			if state == api.ConnectionStateClosed {
				return
			}
		}
	}()
	return nil
}

// close is a worker that stops: a job it still holds is failed first.
func (w *worker) close() error {
	c, err := w.opened()
	if err != nil {
		return err
	}
	w.mu.Lock()
	claims, transport := w.claims, w.transport
	w.closed = true
	w.mu.Unlock()
	if claims != nil {
		claims.Close()
	}
	c.Close()
	transport.Close()
	return nil
}

func (w *worker) subscribeResource(args protocol.Arguments) error {
	text, err := protocol.Text(args, "resource")
	if err != nil {
		return err
	}
	resource, err := api.ParseResourceId(text)
	if err != nil {
		return protocol.Misused("resource is not a resource's id: %v", err)
	}
	if _, err := w.opened(); err != nil {
		return err
	}
	w.mu.Lock()
	defer w.mu.Unlock()
	w.releases = append(w.releases, w.transport.SubscribeToResource(resource))
	return nil
}

// claim begins claiming, and says what the claims hand out.
func (w *worker) claim(args protocol.Arguments) error {
	c, err := w.opened()
	if err != nil {
		return err
	}
	accepts, err := asTheSuiteWroteIt[[]api.JobFilter](args, "accepts")
	if err != nil {
		return err
	}
	w.mu.Lock()
	defer w.mu.Unlock()
	if w.claims != nil {
		return protocol.Misused("the worker is already claiming")
	}
	options := w.options
	options.Accepts = accepts
	claims := c.Job.Claim(options)
	w.claims = claims
	w.reporters.Add(2)
	go func() {
		defer w.reporters.Done()
		w.reading(claims)
	}()
	go func() {
		defer w.reporters.Done()
		for stall := range claims.Stalled() {
			if w.life.Err() != nil {
				return
			}
			protocol.Say(api.ConformanceDriverLineStalled{Stalled: stall.JobId.String()})
		}
	}()
	return nil
}

func (w *worker) reading(claims *xynolog.Claims) {
	for job, err := range claims.All() {
		if err != nil {
			var refusal *api.ClaimRefusal
			if !errors.As(err, &refusal) {
				protocol.Say(api.ConformanceDriverLineRefused{Refused: api.ConformanceFailure{Detail: err.Error()}})
				continue
			}
			refused := api.ConformanceFailure{Detail: refusal.Message}
			if refusal.Code != nil {
				code := string(*refusal.Code)
				refused.Code = &code
			}
			protocol.Say(api.ConformanceDriverLineRefused{Refused: refused})
			continue
		}
		w.hold(job)
		w.reporters.Add(1)
		go func() {
			defer w.reporters.Done()
			for cancelled := range job.Cancelled().Changes(w.life) {
				if cancelled {
					protocol.Say(api.ConformanceDriverLineSignalled{Signalled: job.JobId().String()})
					return
				}
			}
		}()
		claimed, err := heldJobOf(job)
		if err != nil {
			protocol.Say(api.ConformanceDriverLineErrorStream{Error: api.ConformanceFailure{Detail: err.Error()}})
			continue
		}
		protocol.Say(api.ConformanceDriverLineClaimed{Claimed: claimed})
	}
}

// heldJobOf is job as a claimed line reports it: its record, and its
// description as its verb's.
func heldJobOf(job xynolog.HeldJob) (api.ConformanceHeldJob, error) {
	var description api.ConformanceHeldJobDescription
	var err error
	switch held := job.(type) {
	case *xynolog.HeldMarkJob:
		err = description.From(held.Description())
	case *xynolog.HeldYieldJob:
		err = description.From(held.Description())
	default:
		err = fmt.Errorf("a held job of no verb: %T", job)
	}
	if err != nil {
		return api.ConformanceHeldJob{}, err
	}
	record := job.Record()
	return api.ConformanceHeldJob{
		JobId:          record.JobId,
		JobType:        record.JobType,
		ResourceId:     record.ResourceId,
		Params:         record.Params,
		CompletedUnits: record.CompletedUnits,
		UnitCursors:    record.UnitCursors,
		RetryCount:     record.RetryCount,
		MaxRetries:     record.MaxRetries,
		Description:    description,
	}, nil
}

// hold holds job, and opens the span it is run in: in the trace the job
// states.
func (w *worker) hold(job xynolog.HeldJob) {
	stated := job.Trace()
	_, span := otel.Tracer(tracerName).Start(
		xynolog.Continuing(context.Background(), &stated), "job:"+string(job.JobType()),
		trace.WithSpanKind(trace.SpanKindConsumer), trace.WithAttributes(attribute.String("job.id", job.JobId().String())),
	)
	w.mu.Lock()
	defer w.mu.Unlock()
	w.held = &running{job: job, span: span}
}

func (w *worker) start(ctx context.Context, args protocol.Arguments) error {
	held, inSpan, done, err := w.working(ctx, args)
	if err != nil {
		return err
	}
	defer done()
	return held.job.Start(inSpan)
}

func (w *worker) progress(ctx context.Context, args protocol.Arguments) error {
	stated := protocol.Arguments{}
	for _, name := range []string{"percentage", "message"} {
		if raw, given := args[name]; given {
			stated[name] = raw
		}
	}
	encoded, err := json.Marshal(stated)
	if err != nil {
		return protocol.Misused("progress: %v", err)
	}
	progress, err := asTheSuiteWroteIt[api.JobProgress](protocol.Arguments{"progress": encoded}, "progress")
	if err != nil {
		return err
	}
	held, inSpan, done, err := w.working(ctx, args)
	if err != nil {
		return err
	}
	defer done()
	return held.job.Progress(inSpan, progress)
}

func (w *worker) checkpoint(ctx context.Context, args protocol.Arguments) error {
	completed, err := protocol.Texts(args, "completedUnits")
	if err != nil {
		return err
	}
	checkpoint := api.JobCheckpoint{CompletedUnits: completed}
	unitCursors, err := cursors(args)
	if err != nil {
		return err
	}
	if unitCursors != nil {
		checkpoint.UnitCursors = &unitCursors
	}
	held, inSpan, done, err := w.working(ctx, args)
	if err != nil {
		return err
	}
	defer done()
	return held.job.Checkpoint(inSpan, checkpoint)
}

// commit is the held job committing for itself: it cites its own id, and
// remembers what the commit observed for its settle. A case states an
// annotation as the wire carries one.
func (w *worker) commit(ctx context.Context, args protocol.Arguments) error {
	text, err := protocol.Text(args, "resourceId")
	if err != nil {
		return err
	}
	resource, err := api.ParseResourceId(text)
	if err != nil {
		return protocol.Misused("resourceId is not a resource's id: %v", err)
	}
	annotations, err := asTheSuiteWroteIt[[]api.Annotation](args, "annotations")
	if err != nil {
		return err
	}
	held, inSpan, done, err := w.working(ctx, args)
	if err != nil {
		return err
	}
	defer done()
	return held.job.Commit(inSpan, resource, annotations)
}

// complete settles the held job with its verb's result: the verb is read
// before the result is given. A case states a result as the wire carries
// one, and the gateway refuses one that is the other verb's.
func (w *worker) complete(ctx context.Context, args protocol.Arguments) error {
	if _, err := protocol.Object(args, "result"); err != nil {
		return err
	}
	held, inSpan, done, err := w.settling(ctx, args)
	if err != nil {
		return err
	}
	defer done()
	switch job := held.job.(type) {
	case *xynolog.HeldMarkJob:
		result, err := asTheSuiteWroteIt[api.MarkJobResult](args, "result")
		if err != nil {
			return err
		}
		return job.Complete(inSpan, result)
	case *xynolog.HeldYieldJob:
		result, err := asTheSuiteWroteIt[api.YieldJobResult](args, "result")
		if err != nil {
			return err
		}
		return job.Complete(inSpan, result)
	}
	return protocol.Misused("a held job of no verb this driver knows: %T", held.job)
}

func (w *worker) fail(ctx context.Context, args protocol.Arguments) error {
	message, err := protocol.Text(args, "error")
	if err != nil {
		return err
	}
	var failure api.JobFailure
	if _, given := args["failureClass"]; given {
		class, err := asTheSuiteWroteIt[api.FailureClass](args, "failureClass")
		if err != nil {
			return err
		}
		failure.FailureClass = &class
	}
	completed, err := units(args)
	if err != nil {
		return err
	}
	if completed != nil {
		failure.CompletedUnits = &completed
	}
	unitCursors, err := cursors(args)
	if err != nil {
		return err
	}
	if unitCursors != nil {
		failure.UnitCursors = &unitCursors
	}
	held, inSpan, done, err := w.settling(ctx, args)
	if err != nil {
		return err
	}
	defer done()
	return held.job.Fail(inSpan, message, failure)
}

func (w *worker) cancel(ctx context.Context, args protocol.Arguments) error {
	var reached api.JobReached
	completed, err := units(args)
	if err != nil {
		return err
	}
	if completed != nil {
		reached.CompletedUnits = &completed
	}
	unitCursors, err := cursors(args)
	if err != nil {
		return err
	}
	if unitCursors != nil {
		reached.UnitCursors = &unitCursors
	}
	held, inSpan, done, err := w.settling(ctx, args)
	if err != nil {
		return err
	}
	defer done()
	return held.job.Cancel(inSpan, reached)
}

func (w *worker) vitals() (any, error) {
	claims, err := w.claiming()
	if err != nil {
		return nil, err
	}
	return claims.Vitals(), nil
}

// Finish is the suite done with this worker, which ends as a worker that is
// killed ends. It says nothing more, of a job it holds or of anything else:
// only close stops the worker, and a job failed here would be one no case
// accounts for. So the claims are not closed: the client's closing ends
// them, and what told the suite of them is ended here.
func (w *worker) Finish() {
	w.end()
	w.mu.Lock()
	c, transport, closed := w.client, w.transport, w.closed
	w.mu.Unlock()
	if c != nil && !closed {
		c.Close()
		transport.Close()
	}
	w.reporters.Wait()
}

func main() {
	flush, exporting := protocol.Exporting()
	protocol.Serve(func(protocol.Abandoner) protocol.Driver {
		life, end := context.WithCancel(context.Background())
		return &worker{life: life, end: end}
	})
	if exporting {
		flush()
	}
}
