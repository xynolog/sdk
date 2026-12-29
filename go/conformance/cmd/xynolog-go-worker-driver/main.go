// Command xynolog-go-worker-driver is the Go SDK's worker driver: a worker
// written on the SDK, as the worker conformance suite drives it
// (protocol/conformance/worker/README.md, § The worker driver).
//
// It reaches the worker's surface only as a worker's author does: Job.Claim on
// the SDK's client, the claims it returns, and the held jobs they hand out.
//
// As a worker's code does, it runs each job it is handed in a span of its own,
// job:{jobType} carrying the job's id as job.id: opened in the trace the job
// states, where the job is handed to it, and ended once its attempt is over. Everything it does for the job it does in that span, but what a case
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

// mayState is what a case states under name, as the SDK's type for it; nil when
// it states none.
func mayState[T any](args protocol.Arguments, name string) (*T, error) {
	if _, given := args[name]; !given {
		return nil, nil
	}
	value, err := asTheSuiteWroteIt[T](args, name)
	if err != nil {
		return nil, err
	}
	return &value, nil
}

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

// reachedIn is how far a case says the job got: the units finished, and the
// cursors of those it is part-way through, each nil when it states none.
func reachedIn(args protocol.Arguments) (api.JobReached, error) {
	var reached api.JobReached
	var err error
	if reached.CompletedUnits, err = mayState[[]string](args, "completedUnits"); err != nil {
		return reached, err
	}
	reached.UnitCursors, err = mayState[map[string]api.UnitCursor](args, "unitCursors")
	return reached, err
}

// running is the held job, and the span it is run in.
type running struct {
	job  xynolog.HeldJob
	span trace.Span
}

// driver is one worker, the client it works at, and what the suite asked it to
// report.
type driver struct {
	// life ends when the driver is done: what tells the suite of the
	// claims stops with it.
	life context.Context
	end  context.CancelFunc

	mu        sync.Mutex
	transport *xynolog.HTTPTransport
	client    *xynolog.Client
	closed    bool
	// worker is who works here, from the first claim on: a later client is
	// given it too.
	worker *xynolog.Worker
	claims *xynolog.Claims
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

func (d *driver) Operations() []string {
	return []string{"open", "close", "subscribe-resource", "claim", "limits", "progress", "checkpoint", "commit", "complete", "fail", "release", "vitals", "sync"}
}

func (d *driver) opened() (*xynolog.Client, error) {
	d.mu.Lock()
	defer d.mu.Unlock()
	if d.client == nil {
		return nil, protocol.Misused("no transport is open")
	}
	return d.client, nil
}

func (d *driver) claiming() (*xynolog.Claims, error) {
	d.mu.Lock()
	defer d.mu.Unlock()
	if d.claims == nil {
		return nil, protocol.Misused("the worker is not claiming")
	}
	return d.claims, nil
}

// working is the held job, for something done for it, and the context it is
// done in: the job's span, or, when the case gives continuing, a span
// elsewhere, whose parent is that traceparent. done says it is done, however
// it went, and ends the span elsewhere.
func (d *driver) working(ctx context.Context, args protocol.Arguments) (held *running, inSpan context.Context, done func(), err error) {
	d.mu.Lock()
	held = d.held
	d.mu.Unlock()
	if held == nil {
		return nil, nil, nil, protocol.Misused("the worker has held no job")
	}
	elsewhere, done, given, err := protocol.Continued(ctx, args, "elsewhere")
	if err != nil {
		return nil, nil, nil, err
	}
	if !given {
		return held, trace.ContextWithSpan(ctx, held.span), func() {}, nil
	}
	return held, elsewhere, done, nil
}

// settling is working, for the end of the job's attempt: done also ends the
// job's span.
func (d *driver) settling(ctx context.Context, args protocol.Arguments) (*running, context.Context, func(), error) {
	held, inSpan, done, err := d.working(ctx, args)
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
func (d *driver) report(state api.ConnectionState) {
	d.mu.Lock()
	defer d.mu.Unlock()
	if d.reported != state {
		d.reported = state
		protocol.Say(api.ConformanceDriverLineState{State: string(state)})
	}
}

func (d *driver) Run(ctx context.Context, _ uint64, op string, args protocol.Arguments) (any, error) {
	switch op {
	case "open":
		return nil, d.open(args)
	case "close":
		return nil, d.close()
	case "subscribe-resource":
		return nil, d.subscribeResource(args)
	case "claim":
		return nil, d.claim(args)
	case "limits":
		return nil, d.limits(args)
	case "progress":
		return nil, d.progress(ctx, args)
	case "checkpoint":
		return nil, d.checkpoint(ctx, args)
	case "commit":
		return nil, d.commit(ctx, args)
	case "complete":
		return d.complete(ctx, args)
	case "fail":
		return d.fail(ctx, args)
	case "release":
		return d.release(ctx, args)
	case "vitals":
		return d.vitals()
	case "sync":
		// Answers after everything the worker reported before it.
		return nil, nil
	}
	return nil, protocol.Misused("%s is not an operation of this driver", op)
}

// open opens a client. One that was open is closed first, as the client of a
// worker whose token is gone: its claims go with it, and the worker, with the
// job it holds, does not.
func (d *driver) open(args protocol.Arguments) error {
	d.mu.Lock()
	before, beneath := d.client, d.transport
	d.client, d.transport, d.claims = nil, nil, nil
	d.mu.Unlock()
	if before != nil {
		before.Close()
		beneath.Close()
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
	d.mu.Lock()
	d.transport, d.client, d.options, d.closed = transport, c, options, false
	d.mu.Unlock()
	d.reporters.Add(1)
	go func() {
		defer d.reporters.Done()
		for state := range transport.State().Changes(context.Background()) {
			d.report(state)
			if state == api.ConnectionStateClosed {
				return
			}
		}
	}()
	return nil
}

// close is a worker that stops: what it still holds is let go of first.
func (d *driver) close() error {
	c, err := d.opened()
	if err != nil {
		return err
	}
	d.mu.Lock()
	claims, transport := d.claims, d.transport
	d.closed = true
	d.mu.Unlock()
	if claims != nil {
		claims.Close()
	}
	c.Close()
	transport.Close()
	return nil
}

func (d *driver) subscribeResource(args protocol.Arguments) error {
	text, err := protocol.Text(args, "resource")
	if err != nil {
		return err
	}
	resource, err := api.ParseResourceId(text)
	if err != nil {
		return protocol.Misused("resource is not a resource's id: %v", err)
	}
	if _, err := d.opened(); err != nil {
		return err
	}
	d.mu.Lock()
	defer d.mu.Unlock()
	d.releases = append(d.releases, d.transport.SubscribeToResource(resource))
	return nil
}

// workerOf is who works here: a worker of what a case states, or, when it states
// no filters, the one made before.
func (d *driver) workerOf(args protocol.Arguments) (*xynolog.Worker, error) {
	accepts, err := mayState[[]api.JobFilter](args, "accepts")
	if err != nil {
		return nil, err
	}
	d.mu.Lock()
	defer d.mu.Unlock()
	if accepts == nil {
		if d.worker == nil {
			return nil, protocol.Misused("no worker was made")
		}
		return d.worker, nil
	}
	engine, err := mayState[api.Engine](args, "engine")
	if err != nil {
		return nil, err
	}
	limits, err := mayState[api.InferenceLimits](args, "limits")
	if err != nil {
		return nil, err
	}
	d.worker = xynolog.NewWorker(*accepts, engine, limits)
	return d.worker, nil
}

// claim begins claiming, and says what the claims hand out.
func (d *driver) claim(args protocol.Arguments) error {
	c, err := d.opened()
	if err != nil {
		return err
	}
	worker, err := d.workerOf(args)
	if err != nil {
		return err
	}
	d.mu.Lock()
	defer d.mu.Unlock()
	if d.claims != nil {
		return protocol.Misused("the worker is already claiming")
	}
	claims := c.Job.Claim(worker, &d.options)
	d.claims = claims
	d.reporters.Add(2)
	go func() {
		defer d.reporters.Done()
		for d.read(claims) {
		}
	}()
	go func() {
		defer d.reporters.Done()
		for stall := range claims.Stalled() {
			if d.life.Err() != nil {
				return
			}
			protocol.Say(api.ConformanceDriverLineStalled{Stalled: stall.JobId.String()})
		}
	}()
	return nil
}

// limits gives the worker's engine its limits from here on.
func (d *driver) limits(args protocol.Arguments) error {
	limits, err := asTheSuiteWroteIt[api.InferenceLimits](args, "limits")
	if err != nil {
		return err
	}
	d.mu.Lock()
	defer d.mu.Unlock()
	if d.worker == nil {
		return protocol.Misused("no worker was made")
	}
	d.worker.SetLimits(limits)
	return nil
}

// read says the refusals the claims hand out, up to the next job, and holds
// that. The loop is left with the job, which the suite's operations end: it is
// theirs then, and not the loop's. False once the claims are over.
func (d *driver) read(claims *xynolog.Claims) (goesOn bool) {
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
		d.hold(job)
		d.reporters.Add(1)
		go func() {
			defer d.reporters.Done()
			for cancelled := range job.Cancelled().Changes(d.life) {
				if cancelled {
					protocol.Say(api.ConformanceDriverLineSignalled{Signalled: job.JobId().String()})
					return
				}
			}
		}()
		claimed, err := heldJobOf(job)
		if err != nil {
			protocol.Say(api.ConformanceDriverLineErrorStream{Error: api.ConformanceFailure{Detail: err.Error()}})
			return true
		}
		protocol.Say(api.ConformanceDriverLineClaimed{Claimed: claimed})
		return true
	}
	return false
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
		Attempt:        record.Attempt,
		CompletedUnits: record.CompletedUnits,
		UnitCursors:    record.UnitCursors,
		RetryCount:     record.RetryCount,
		MaxRetries:     record.MaxRetries,
		Description:    description,
	}, nil
}

// hold holds job, and opens the span it is run in: in the trace the job
// states.
func (d *driver) hold(job xynolog.HeldJob) {
	stated := job.Trace()
	_, span := otel.Tracer(protocol.TracerName).Start(
		xynolog.Continuing(context.Background(), &stated), "job:"+string(job.JobType()),
		trace.WithSpanKind(trace.SpanKindConsumer), trace.WithAttributes(attribute.String("job.id", job.JobId().String())),
	)
	d.mu.Lock()
	defer d.mu.Unlock()
	d.held = &running{job: job, span: span}
}

func (d *driver) progress(ctx context.Context, args protocol.Arguments) error {
	percentage, err := asTheSuiteWroteIt[float64](args, "percentage")
	if err != nil {
		return err
	}
	message, err := mayState[api.JobProgressMessage](args, "message")
	if err != nil {
		return err
	}
	held, inSpan, done, err := d.working(ctx, args)
	if err != nil {
		return err
	}
	defer done()
	return held.job.Progress(inSpan, api.JobProgress{Percentage: percentage, Message: message})
}

func (d *driver) checkpoint(ctx context.Context, args protocol.Arguments) error {
	completed, err := protocol.Texts(args, "completedUnits")
	if err != nil {
		return err
	}
	unitCursors, err := mayState[map[string]api.UnitCursor](args, "unitCursors")
	if err != nil {
		return err
	}
	held, inSpan, done, err := d.working(ctx, args)
	if err != nil {
		return err
	}
	defer done()
	return held.job.Checkpoint(inSpan, api.JobCheckpoint{CompletedUnits: completed, UnitCursors: unitCursors})
}

// commit is the held job committing for itself: it cites its own id. A case
// states an annotation as the wire carries one.
func (d *driver) commit(ctx context.Context, args protocol.Arguments) error {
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
	instrument, err := protocol.Instrument(args)
	if err != nil {
		return err
	}
	held, inSpan, done, err := d.working(ctx, args)
	if err != nil {
		return err
	}
	defer done()
	return held.job.Commit(inSpan, resource, annotations, instrument)
}

// complete ends the held job's attempt with its verb's result: the verb is read
// before the result is given. A case states a result as the wire carries one,
// and the gateway refuses one that is the other verb's.
func (d *driver) complete(ctx context.Context, args protocol.Arguments) (any, error) {
	if _, err := protocol.Object(args, "result"); err != nil {
		return nil, err
	}
	instrument, err := protocol.Instrument(args)
	if err != nil {
		return nil, err
	}
	held, inSpan, done, err := d.settling(ctx, args)
	if err != nil {
		return nil, err
	}
	defer done()
	switch job := held.job.(type) {
	case *xynolog.HeldMarkJob:
		result, err := asTheSuiteWroteIt[api.MarkJobResult](args, "result")
		if err != nil {
			return nil, err
		}
		return answered(job.Complete(inSpan, result, instrument))
	case *xynolog.HeldYieldJob:
		result, err := asTheSuiteWroteIt[api.YieldJobResult](args, "result")
		if err != nil {
			return nil, err
		}
		return answered(job.Complete(inSpan, result, instrument))
	}
	return nil, protocol.Misused("a held job of no verb this driver knows: %T", held.job)
}

// answered is what the queue answered an end, for the suite to read: none beside
// the error of one it did not answer.
func answered(reply api.JobReply, err error) (any, error) {
	if err != nil {
		return nil, err
	}
	return reply, nil
}

func (d *driver) fail(ctx context.Context, args protocol.Arguments) (any, error) {
	reason, err := protocol.Text(args, "error")
	if err != nil {
		return nil, err
	}
	class, err := mayState[api.FailureClass](args, "failureClass")
	if err != nil {
		return nil, err
	}
	reached, err := reachedIn(args)
	if err != nil {
		return nil, err
	}
	instrument, err := protocol.Instrument(args)
	if err != nil {
		return nil, err
	}
	held, inSpan, done, err := d.settling(ctx, args)
	if err != nil {
		return nil, err
	}
	defer done()
	return answered(held.job.Fail(inSpan, reason, api.JobFailure{
		FailureClass: class, CompletedUnits: reached.CompletedUnits, UnitCursors: reached.UnitCursors,
	}, instrument))
}

func (d *driver) release(ctx context.Context, args protocol.Arguments) (any, error) {
	reached, err := reachedIn(args)
	if err != nil {
		return nil, err
	}
	instrument, err := protocol.Instrument(args)
	if err != nil {
		return nil, err
	}
	held, inSpan, done, err := d.settling(ctx, args)
	if err != nil {
		return nil, err
	}
	defer done()
	return answered(held.job.Release(inSpan, &reached, instrument))
}

func (d *driver) vitals() (any, error) {
	claims, err := d.claiming()
	if err != nil {
		return nil, err
	}
	return claims.Vitals(), nil
}

// Finish is the suite done with this worker, which ends as a worker that is
// killed ends. It says nothing more, of a job it holds or of anything else:
// only close stops the worker, and a job let go of here would be one no case
// accounts for. So the claims are not closed: the client's closing ends
// them, and what told the suite of them is ended here.
func (d *driver) Finish() {
	d.end()
	d.mu.Lock()
	c, transport, closed := d.client, d.transport, d.closed
	d.mu.Unlock()
	if c != nil && !closed {
		c.Close()
		transport.Close()
	}
	d.reporters.Wait()
}

func main() {
	flush, exporting := protocol.Exporting()
	protocol.Serve(func(protocol.Abandoner) protocol.Driver {
		life, end := context.WithCancel(context.Background())
		return &driver{life: life, end: end}
	})
	if exporting {
		flush()
	}
}
