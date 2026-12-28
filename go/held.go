package xynolog

// A job a worker holds, from its claim until its attempt is over.

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"iter"
	"maps"
	"reflect"
	"slices"
	"sync"
	"time"

	"go.opentelemetry.io/otel/trace"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/required"
)

// letGoUnsettled is the error of an attempt whose job its code let go of
// before it was ended.
const letGoUnsettled = "The worker let go of the job without settling it"

// ── The attempt, as its worker's claims know it ─────────────────────────

// holding is the attempt a worker has in hand: what its messages name it by,
// how the job stands as far as it knows, and its end once it has one.
type holding struct {
	record api.HeldJobRecord
	// trace is the one the reply that handed the job over arrived in, or the
	// one begun for it when that reply arrived in none.
	trace api.TraceCarrier
	// cancelled is whether the work has been signalled: a stop was asked for,
	// or the attempt is over.
	cancelled *Variable[bool]
	// over is done once the attempt has been given its end: nothing about it
	// changes after, and a commit that waits for the record ends.
	over context.Context
	end  context.CancelFunc
	// stallReported is whether its stall was reported. Its worker's lock holds
	// it.
	stallReported bool

	mu sync.Mutex
	// revision is that of the last copy taken of the job.
	revision int
	ending   *jobEnd
	// answer is where the call that waits for the answer to the end is given
	// it; closed with none where nobody says the end any more.
	answer chan ended
}

// settled is whether its end has been given.
func (h *holding) settled() bool { return h.over.Err() != nil }

// said is its end; nil until it has one.
func (h *holding) said() *jobEnd {
	h.mu.Lock()
	defer h.mu.Unlock()
	return h.ending
}

// endAs gives it its end: what the call that waits for the answer is given.
// False where it was ended before.
func (h *holding) endAs(end *jobEnd) (<-chan ended, bool) {
	h.mu.Lock()
	defer h.mu.Unlock()
	if h.ending != nil {
		return nil, false
	}
	h.ending = end
	h.answer = make(chan ended, 1)
	h.end()
	return h.answer, true
}

// endUnasked ends it as command says, in the job's own trace, where nobody
// waits for the answer. False where it was ended before.
func (h *holding) endUnasked(command api.JobSettleCommandMember) bool {
	end, err := endOf(command, h.spanOf(context.Background()))
	if err != nil {
		// Texts and a number, which always encode.
		panic(err)
	}
	_, first := h.endAs(end)
	return first
}

// release ends it as given back, with nothing more to say of it. False where
// it was ended before.
func (h *holding) release() bool {
	return h.endUnasked(api.ReleasedJobSettleCommand{JobId: h.record.JobId, Attempt: h.record.Attempt})
}

// failFor ends it as failed. False where it was ended before.
func (h *holding) failFor(reason string, class *api.FailureClass) bool {
	return h.endUnasked(api.FailedJobSettleCommand{JobId: h.record.JobId, Attempt: h.record.Attempt, Error: jobError(reason), FailureClass: class})
}

// answered is what its end came to.
func (h *holding) answered(came ended) {
	h.mu.Lock()
	defer h.mu.Unlock()
	if h.answer != nil {
		h.answer <- came
		h.answer = nil
	}
}

// letGo says that nobody says its end any more: the call that waits for the
// answer fails.
func (h *holding) letGo() {
	h.mu.Lock()
	defer h.mu.Unlock()
	if h.answer != nil {
		close(h.answer)
		h.answer = nil
	}
}

// signal tells the work, once, that it should stop. An attempt that was ended
// is told nothing.
func (h *holding) signal() {
	if !h.settled() {
		h.cancelled.Set(true)
	}
}

// stands is the job as the queue has it. The work is told when a stop was
// asked for, and when the job no longer runs in this attempt. A copy no later
// than the last taken says nothing.
func (h *holding) stands(job api.Job) {
	state, err := job.Member()
	if err != nil {
		// A job is read as one of its members before it is given to anybody.
		panic(err)
	}
	metadata, _ := partsOf(state)
	h.mu.Lock()
	later := metadata.Revision > h.revision
	if later {
		h.revision = metadata.Revision
	}
	h.mu.Unlock()
	if !later {
		return
	}
	if running, runs := state.(api.JobRunning); !runs || running.Attempt != h.record.Attempt || running.CancelRequested != nil {
		h.signal()
	}
}

func (h *holding) isOf(jobID api.JobId, attempt api.JobAttempt) bool {
	return h.record.JobId == jobID && h.record.Attempt == attempt
}

// inTrace is ctx in the job's trace: ctx as it is when its span is of that
// trace, so a worker's spans for the job nest; otherwise ctx continuing it.
func (h *holding) inTrace(ctx context.Context) context.Context {
	continuing := Continuing(ctx, &h.trace)
	if trace.SpanContextFromContext(ctx).TraceID() == trace.SpanContextFromContext(continuing).TraceID() {
		return ctx
	}
	return continuing
}

// spanOf is the span what is said of the job from ctx is said in.
func (h *holding) spanOf(ctx context.Context) trace.SpanContext {
	return trace.SpanContextFromContext(h.inTrace(ctx))
}

// ── The job, as its code holds it ───────────────────────────────────────

// ending is a Watched read until over is done, after which it changes no
// more.
type ending[T comparable] struct {
	watched *Variable[T]
	over    context.Context
}

func (e ending[T]) Value() T { return e.watched.Value() }

func (e ending[T]) Changes(ctx context.Context) iter.Seq[T] {
	return func(yield func(T) bool) {
		inner, cancel := context.WithCancel(ctx)
		defer cancel()
		stop := context.AfterFunc(e.over, cancel)
		defer stop()
		for value := range e.watched.Changes(inner) {
			if !yield(value) {
				return
			}
		}
	}
}

// HeldJob is a job this worker holds, from its claim until its attempt is
// over, as its verb's: a *HeldMarkJob or a *HeldYieldJob. A completion and a
// description are their verb's, so a type switch reads which before Complete
// or Description is called; every other member is the same for both.
//
// It is ended once: Complete, Fail and Release each say how, and a second is
// refused. An end is said until the queue answers it, and the call gives the
// answer: whether it was accepted, and the job as it is then. The worker holds
// the job until then, and claims no other. A caller whose ctx is done waits no
// longer, and takes nothing back: the end is said all the same. Where the
// client closes first the call fails as bus.closed, and the next client the
// worker is given to says the end.
type HeldJob interface {
	// Each member of the job as its claim handed it. CompletedUnits and
	// UnitCursors are empty on a first attempt.
	HeldJobRecordMembers
	// Record is the job as its claim handed it.
	Record() api.HeldJobRecord
	// Trace is the trace the job is run in: the one its reply arrived in, or,
	// for a reply that arrived in none, one begun for the job where its reply
	// was read, of no claim and no other job.
	Trace() api.TraceCarrier
	// Cancelled is whether the work should stop: the answer as it is, and the
	// change to it, until the attempt is ended. Somebody asked for a stop, or
	// the attempt is over at the queue. The work stops where it can, and the
	// worker says Release.
	Cancelled() Watched[bool]
	// Settled is whether the attempt was ended here: completed, failed or
	// released.
	Settled() bool
	// Progress says job:report-progress. It counts as activity.
	Progress(ctx context.Context, progress api.JobProgress) error
	// Checkpoint says job:checkpoint: what a later attempt resumes from. The
	// units finished, and the furthest each unit begun got, a finished unit's
	// cursor where it ended. It counts as activity.
	Checkpoint(ctx context.Context, checkpoint api.JobCheckpoint) error
	// Commit says mark:commit for this job, and returns once the record has
	// answered that it holds the batch.
	Commit(ctx context.Context, resourceID api.ResourceId, annotations []api.Annotation, instrument *[]api.Instrument) error
	// Fail ends the attempt: it could not be done, for reason, and for the
	// class of failure where that is known. The queue decides whether it is
	// tried again, and the answer shows it. A reason longer than an
	// api.JobError holds is cut to it.
	Fail(ctx context.Context, reason string, failure api.JobFailure, instrument *[]api.Instrument) (api.JobReply, error)
	// Release ends the attempt: it lets go of the job, once the work has
	// stopped, with what it reached, or nil for nothing to say of it. The job
	// is cancelled when a stop was asked for, and otherwise waits for somebody
	// again, with no retry spent.
	Release(ctx context.Context, reached *api.JobReached, instrument *[]api.Instrument) (api.JobReply, error)

	held() *heldJob
}

var (
	_ HeldJob = (*HeldMarkJob)(nil)
	_ HeldJob = (*HeldYieldJob)(nil)
)

// heldJob is what a held job is, whatever its verb.
type heldJob struct {
	worker *Worker
	*holding
}

func (h *heldJob) held() *heldJob { return h }

func (h *heldJob) Trace() api.TraceCarrier { return h.trace }

func (h *heldJob) Record() api.HeldJobRecord {
	record := h.record
	record.CompletedUnits = slices.Clone(h.record.CompletedUnits)
	record.UnitCursors = maps.Clone(h.record.UnitCursors)
	return record
}

func (h *heldJob) Cancelled() Watched[bool] { return ending[bool]{h.cancelled, h.over} }

func (h *heldJob) Settled() bool { return h.settled() }

// by is the claims its messages go by: those of the client its worker is given
// to.
func (h *heldJob) by(saying bus.Channel) (*Claims, error) {
	if h.settled() {
		return nil, h.alreadySettled(saying)
	}
	if at := h.worker.claims(); at != nil {
		return at, nil
	}
	return nil, &BusRequestError{
		Code:    api.BusRequestErrorCodeClosed,
		Message: fmt.Sprintf("Job %s is held by a worker that no client has: it cannot say %s", h.record.JobId, saying),
	}
}

func (h *heldJob) alreadySettled(saying bus.Channel) error {
	return transportErrorWithoutResponse(fmt.Sprintf("Job %s is already settled: it cannot say %s", h.record.JobId, saying), api.TransportErrorCodeError)
}

// say sends one of a held job's messages that nobody answers.
func say[P any](ctx context.Context, h *heldJob, c bus.Sendable[P], payload P) error {
	at, err := h.by(c.Channel())
	if err != nil {
		return err
	}
	h.worker.active()
	_, _, err = Emit(h.inTrace(ctx), at.links.wire, c, payload, api.Envelope{})
	return err
}

func (h *heldJob) Progress(ctx context.Context, progress api.JobProgress) error {
	return say(ctx, h, bus.JobReportProgress, api.JobReportProgressCommand{JobId: h.record.JobId, Attempt: h.record.Attempt, Progress: progress})
}

func (h *heldJob) Checkpoint(ctx context.Context, checkpoint api.JobCheckpoint) error {
	return say(ctx, h, bus.JobCheckpoint, api.JobCheckpointCommand{
		JobId: h.record.JobId, Attempt: h.record.Attempt, CompletedUnits: checkpoint.CompletedUnits, UnitCursors: checkpoint.UnitCursors,
	})
}

// Commit says mark:commit for this job: a batch of annotations on resourceID,
// each recorded with instrument. It returns once the record has answered that
// it holds the batch. A batch of no annotations is no commit, and nothing is
// sent. It counts as activity.
//
// The gateway taking the message says nothing of the record: a record that is
// down discards a batch the gateway accepted, and a job that counted the batch
// as done would report work that never landed. So the commit waits for the
// record's own answer.
//
// While none comes, the batch is sent again, as it was at the call, for up to
// twice the claims' MarkCommitTimeoutMs. After one that cannot be read it is
// sent again once. It may be on the record already, and is then recorded once
// all the same: an annotation is recorded once, by its id. The record's
// refusal fails the commit at once, with its reason. Any other failure is the
// last sending's own, and the record may hold the batch in spite of it.
//
// A commit still waiting when the attempt is ended, or its worker stops, fails
// then, as bus.closed. When ctx is done it fails with ctx's error, and nothing
// more is sent.
func (h *heldJob) Commit(ctx context.Context, resourceID api.ResourceId, annotations []api.Annotation, instrument *[]api.Instrument) error {
	saying := bus.MarkCommit.Request().Channel()
	at, err := h.by(saying)
	if err != nil {
		return err
	}
	if len(annotations) == 0 {
		return nil
	}
	h.worker.active()
	batch, unwritten := payloadOf(api.MarkCommitCommand{
		ResourceId: resourceID, Annotations: annotations, JobId: &h.record.JobId, Attempt: &h.record.Attempt, Instrument: instrument,
	})
	if unwritten != nil {
		return unwritten
	}
	waiting, abandon := context.WithCancel(h.inTrace(ctx))
	defer abandon()
	defer context.AfterFunc(h.over, abandon)()
	defer context.AfterFunc(at.stopped, abandon)()
	err = at.establish(waiting, batch)
	if errors.Is(err, context.Canceled) && ctx.Err() == nil {
		what := "The worker stopped"
		if h.settled() {
			what = "The attempt was ended"
		}
		return &BusRequestError{Code: api.BusRequestErrorCodeClosed, Message: fmt.Sprintf("%s while %s of job %s waited for the record", what, saying, h.record.JobId)}
	}
	return err
}

// establish sends batch until the record answers for it, or until twice
// markCommitTimeout from the call is spent (WORKER-CONTRACT A5): its error is
// then the last sending's, or ctx's once ctx is done.
func (c *Claims) establish(ctx context.Context, batch map[string]any) error {
	each := c.markCommitTimeout
	ends := time.Now().Add(2 * each)
	var timedOut, unread bool
	for {
		within := min(each, time.Until(ends))
		_, err := requestWithin(ctx, c.links.transport, bus.MarkCommit, batch, within, nil)
		if err == nil {
			return nil
		}
		failed, abandoned := requestFailed(ctx, err)
		if abandoned {
			return ctx.Err()
		}
		again := c.markCommitAgain
		switch {
		case isCode(failed, api.BusRequestErrorCodeTimeout):
			if timedOut || within < each {
				return err
			}
			timedOut, again = true, 0
		case follows(failed):
		case failed.RequestFailureCode() == api.RequestFailureCodeOfTransport(api.TransportErrorCodeError) && !unread:
			unread = true
		default:
			return err
		}
		if time.Until(ends) <= again {
			return err
		}
		select {
		case <-ctx.Done():
			return ctx.Err()
		case <-time.After(again):
		}
		// A wait can end late: on a machine that slept, or a busy one.
		if time.Until(ends) <= 0 {
			return err
		}
	}
}

// settle ends the attempt as command says. The worker's claims say it until it
// is answered, so that a caller that waits no longer takes nothing back. It is
// said in the span it was called in, where that is of the job's trace.
func (h *heldJob) settle(ctx context.Context, command api.JobSettleCommandMember) (api.JobReply, error) {
	end, err := endOf(command, h.spanOf(ctx))
	if err != nil {
		return api.JobReply{}, err
	}
	answer, first := h.endAs(end)
	if !first {
		return api.JobReply{}, h.alreadySettled(bus.JobSettle.Request().Channel())
	}
	h.worker.toldOfAnEnd(h.holding)
	select {
	case came, answered := <-answer:
		if !answered {
			return api.JobReply{}, &BusRequestError{
				Code:    api.BusRequestErrorCodeClosed,
				Message: fmt.Sprintf("The client closed before the end of job %s was answered: the next one its worker is given to says it", h.record.JobId),
			}
		}
		if came.refused != nil {
			return api.JobReply{}, came.refused
		}
		return came.reply, nil
	case <-ctx.Done():
		return api.JobReply{}, ctx.Err()
	}
}

// toldOfAnEnd has the claims the worker is given to say the end held was
// given. With none, nobody says it: the next client the worker is given to
// does.
func (w *Worker) toldOfAnEnd(held *holding) {
	if at := w.claims(); at != nil {
		at.happened(func() {})
	} else {
		held.letGo()
	}
}

// letGoOf is a job its code has let go of. One it did not end is ended as
// failed, of no class: code that lets go of its job has not done it, and the
// job's budget says whether it is tried again.
func (h *heldJob) letGoOf() {
	if h.failFor(letGoUnsettled, nil) {
		h.worker.toldOfAnEnd(h.holding)
	}
}

// giveBack gives back a job its code was never handed; nil is none.
func (h *heldJob) giveBack() {
	if h != nil && h.release() {
		h.worker.toldOfAnEnd(h.holding)
	}
}

func (h *heldJob) Fail(ctx context.Context, reason string, failure api.JobFailure, instrument *[]api.Instrument) (api.JobReply, error) {
	return h.settle(ctx, api.FailedJobSettleCommand{
		JobId: h.record.JobId, Attempt: h.record.Attempt, Error: jobError(reason), FailureClass: failure.FailureClass,
		CompletedUnits: failure.CompletedUnits, UnitCursors: failure.UnitCursors, Instrument: instrument,
	})
}

func (h *heldJob) Release(ctx context.Context, reached *api.JobReached, instrument *[]api.Instrument) (api.JobReply, error) {
	released := api.ReleasedJobSettleCommand{JobId: h.record.JobId, Attempt: h.record.Attempt, Instrument: instrument}
	if reached != nil {
		released.CompletedUnits, released.UnitCursors = reached.CompletedUnits, reached.UnitCursors
	}
	return h.settle(ctx, released)
}

// complete ends the attempt: the job is done, with result, its verb's.
func (h *heldJob) complete(ctx context.Context, result json.Marshaler, instrument *[]api.Instrument) (api.JobReply, error) {
	var reported api.JobResult
	written, err := result.MarshalJSON()
	if err == nil {
		err = reported.UnmarshalJSON(written)
	}
	if err != nil {
		return api.JobReply{}, transportErrorWithoutResponse(fmt.Sprintf("the result of job %s does not encode: %v", h.record.JobId, err), api.TransportErrorCodeError)
	}
	return h.settle(ctx, api.CompletedJobSettleCommand{JobId: h.record.JobId, Attempt: h.record.Attempt, Result: &reported, Instrument: instrument})
}

// HeldMarkJob is a mark job this worker holds, from its claim until its
// attempt is over.
type HeldMarkJob struct {
	heldJob
	description api.MarkJobParams
}

// Description is the job's params as MarkJobParams reads them, without the
// members every job's have: read once, as the job was claimed
// (WORKER-CONTRACT R3). Read them here, not from Record's Params.
func (j *HeldMarkJob) Description() api.MarkJobParams { return j.description }

// Complete ends the attempt: the job is done, with what a mark job reports.
func (j *HeldMarkJob) Complete(ctx context.Context, result api.MarkJobResult, instrument *[]api.Instrument) (api.JobReply, error) {
	return j.complete(ctx, result, instrument)
}

// HeldYieldJob is a yield job this worker holds, from its claim until its
// attempt is over.
type HeldYieldJob struct {
	heldJob
	description api.YieldJobParams
}

// Description is the job's params as YieldJobParams reads them, a
// GenerationJobParams or an AnchoredTextJobParams, without the members every
// job's have: read once, as the job was claimed (WORKER-CONTRACT R3). Read
// them here, not from Record's Params.
func (j *HeldYieldJob) Description() api.YieldJobParams { return j.description }

// Complete ends the attempt: the job is done, with what a yield job reports:
// how its resource was written, what became of the anchored text it was to add,
// or a decline.
func (j *HeldYieldJob) Complete(ctx context.Context, result api.YieldJobResult, instrument *[]api.Instrument) (api.JobReply, error) {
	return j.complete(ctx, result, instrument)
}

// ── A claim's answer, read ──────────────────────────────────────────────

// paramsAs is what a job was asked to do, read as T, its type's: params
// without the members every job's have, which JobParams names.
func paramsAs[T any](jobType api.JobType, params api.JobParams) (T, error) {
	var read T
	notIts := func(fault api.Fault) error {
		return fmt.Errorf("the params of a `%s` job are not `%s`'s: %s", jobType, reflect.TypeFor[T]().Name(), fault)
	}
	sent := map[string]any{}
	maps.Copy(sent, params.AdditionalProperties)
	encoded, err := json.Marshal(sent)
	if err != nil {
		return read, notIts(required.Undecoded)
	}
	decoded, fault, faulty := required.Read(encoded, reflect.TypeFor[T]())
	if faulty {
		return read, notIts(fault)
	}
	if json.Unmarshal(decoded, &read) != nil {
		return read, notIts(required.Undecoded)
	}
	return read, nil
}

// handedOver is the attempt a claim of w's was answered with, in the trace its
// answer arrived in, or, when it arrived in none, one of its own, begun here
// (WORKER-CONTRACT T1); and the job, for its code. No job where the params are
// not its job type's: the attempt is ended here, and never run (R3).
// Parameters that are wrong are wrong at every attempt.
func (w *Worker) handedOver(claimed api.JobClaimReply, arrivedIn *api.TraceCarrier) (*holding, HeldJob, error) {
	metadata, params := claimed.Job.Metadata, claimed.Job.Params
	// What a yield job is to make its resource from stands beside the job, and
	// is held with the rest of its parameters (R1).
	if claimed.Context != nil {
		encoded, err := json.Marshal(claimed.Context)
		if err != nil {
			return nil, nil, err
		}
		var gathered any
		if err := json.Unmarshal(encoded, &gathered); err != nil {
			return nil, nil, err
		}
		asked := map[string]any{}
		maps.Copy(asked, params.AdditionalProperties)
		asked["context"] = gathered
		params.AdditionalProperties = asked
	}
	held := &holding{
		record: api.HeldJobRecord{
			JobId:          metadata.Id,
			JobType:        metadata.Type,
			ResourceId:     params.ResourceId,
			Params:         params,
			Attempt:        claimed.Job.Attempt,
			CompletedUnits: []string{},
			UnitCursors:    map[string]api.UnitCursor{},
			RetryCount:     metadata.RetryCount,
			MaxRetries:     metadata.MaxRetries,
		},
		cancelled: NewVariable(claimed.Job.CancelRequested != nil),
		revision:  metadata.Revision,
	}
	held.over, held.end = context.WithCancel(context.Background())
	if arrivedIn != nil {
		held.trace = *arrivedIn
	} else {
		held.trace = freshTrace()
	}
	// Both appear on the job once an attempt has checkpointed. Absent, each is none.
	if units := metadata.CompletedUnits; units != nil {
		held.record.CompletedUnits = slices.Clone(*units)
	}
	if cursors := metadata.UnitCursors; cursors != nil {
		held.record.UnitCursors = maps.Clone(*cursors)
	}
	var job HeldJob
	var notIts error
	if metadata.Type == api.JobTypeMark {
		mark := &HeldMarkJob{heldJob: heldJob{worker: w, holding: held}}
		mark.description, notIts = paramsAs[api.MarkJobParams](metadata.Type, params)
		job = mark
	} else {
		yield := &HeldYieldJob{heldJob: heldJob{worker: w, holding: held}}
		yield.description, notIts = paramsAs[api.YieldJobParams](metadata.Type, params)
		job = yield
	}
	if notIts != nil {
		held.failFor(notIts.Error(), new(api.FailureClassDeterministic))
		return held, nil, nil
	}
	return held, job, nil
}
