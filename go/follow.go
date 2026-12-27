package xynolog

// Following a job from its creation to its end (protocol/contract/JOBS.md §
// Following a job).
//
// A follower is told how its job goes, and never asks because time has
// passed. It hears what happens to the job, its progress and its end, and the
// job as the queue has it after each change (job:announce), which it reads as
// it reads a status: an end is the job's end though the frame that said it
// was lost, and a job that waits or runs is not reported. Of two copies of
// the job, announced or asked for, the later has the higher revision, and one
// no later than the last taken changes nothing.
//
// All of it comes as passing frames: a stream that is down when one is
// published does not carry it later. So the follower asks for the job's
// status when it may have missed something: its stream opened again after a
// drop, a frame was refused, or the queue let go of the job. It has one ask
// unanswered at a time, and whatever comes up meanwhile, or before the job
// has its id, is one more. An ask that fails is made again after the client's
// JobAskAgain when its code is one RetryRuleFollow names; any other failure
// ends the follower with that failure, a DelegationFailure, and the job is
// not cancelled. A follower whose context is done is abandoned: it ends with
// neither a completion nor a failure, and asks for nothing more.
//
// The follower listens before it creates the job: a frame of the job can be
// read from the stream beside the reply that names it. Frames that arrive
// before the job's id is known are held, and the job's are then handled in
// the order they came. The reply itself is the follower's first event: it
// names the job, to Job.Cancel and to Job.Status.
//
// A failure the queue will retry is reported and followed past: the job is
// not over. A failure it will not retry ends the follower with job.failed. The
// dispatcher concludes a job itself where no worker says how it ended, with a
// job:conclude: a cancellation ends the follower with job.cancelled, and the
// conclusion of a job whose worker went silent is read as the job:fail it
// stands for.
//
// A follower given a stall deadline asks for the cancellation of a job that
// runs and says nothing for that long, and ends with job.stalled. The deadline
// runs only while the job does: a copy of the job that says it runs starts it,
// and each later one and each report of progress starts it again; a setback,
// and a copy that says the job waits, stop it. A report starts no deadline
// that is stopped: channels have no order between them, so it may be of an
// attempt that is over.
//
// A frame of the lifecycle the follower's reading refuses, its transport
// refusing it or its payload not being its channel's, names no job: it is
// reported as an api.JobEventRefused, held like the job's own frames until
// the job is named, and followed past. It is no word of the job, so it does not
// start the stall deadline again.
//
// A job completes as its verb's jobs do: a mark job with a
// MarkJobCompleteCommand, a yield job with a YieldJobCompleteCommand. The
// follower of a job is told which, and reads the completion as that one,
// whether it heard it or learned it from the job as the queue has it. A completion that
// is another verb's is not the job's failure: it is an answer that is not the
// protocol's, and ends the follower with a *TransportError.

import (
	"context"
	"encoding/json"
	"fmt"
	"iter"
	"reflect"
	"sync/atomic"
	"time"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/required"
)

// Delegation is a job another party does (Mark.Delegate, Yield.Delegate),
// consumed one of two ways, once:
//
//   - waited for (Wait), it gives the job's completion;
//   - ranged over (Events), it gives every event of the job, the
//     completion's the last of them, and ends.
//
// C is the completion its verb's jobs give: api.MarkJobCompleteCommand,
// whose Result is a mark job's counts or a decline, or
// api.YieldJobCompleteCommand, whose Result is the resource a yield job made
// or a decline. A job that does not complete is a failure, given where the
// completion would have been: a DelegationFailure, of how the job ended or of
// a request of its follower that failed. Nothing is sent until it is first
// waited for or ranged over; its caller abandons it by cancelling the context
// it gave Wait or Events, or by stopping the loop: the job goes on, and is
// followed no more. A follower the client's closing ends, while its caller
// still waits, fails as closed.
type Delegation[C api.JobCompleteCommandMember] struct {
	links *links
	// follow follows the job: it reports each event before its end through
	// report, from the goroutine that runs it, and ends with the job's
	// completion or the failure in its place; abandoned, with neither, once
	// ctx is done.
	follow func(ctx context.Context, report func(api.JobEvent[C])) (completion C, failure DelegationFailure, abandoned bool)
	taken  atomic.Bool
}

// Wait follows the job and gives its completion, or its DelegationFailure;
// ctx's error when ctx is done first.
func (d *Delegation[C]) Wait(ctx context.Context) (C, error) {
	var none C
	if !d.taken.CompareAndSwap(false, true) {
		return none, errTakenTwice
	}
	inner, stop := d.links.within(ctx)
	defer stop()
	completion, failure, abandoned := d.follow(inner, func(api.JobEvent[C]) {})
	switch {
	case abandoned:
		if closed := d.links.closedBefore(ctx); closed != nil {
			return none, closed
		}
		return none, ctx.Err()
	case failure != nil:
		return none, failure
	}
	return completion, nil
}

// Events follows the job as it is ranged over: every event, the completion
// the last, or the job's DelegationFailure where the completion would have
// been. It ends with neither when ctx is done first. Ranging over a
// delegation already waited for or ranged over panics.
func (d *Delegation[C]) Events(ctx context.Context) iter.Seq2[api.JobEvent[C], DelegationFailure] {
	return func(yield func(api.JobEvent[C], DelegationFailure) bool) {
		if !d.taken.CompareAndSwap(false, true) {
			panic(errTakenTwice)
		}
		inner, stop := d.links.within(ctx)
		defer stop()
		reading := true
		completion, failure, abandoned := d.follow(inner, func(event api.JobEvent[C]) {
			if reading {
				reading = yield(event, nil)
				if !reading {
					stop()
				}
			}
		})
		if !reading {
			return
		}
		switch {
		case abandoned:
			if closed := d.links.closedBefore(ctx); closed != nil {
				yield(nil, closed)
			}
		case failure != nil:
			yield(nil, failure)
		default:
			yield(api.JobEventComplete[C]{Data: completion}, nil)
		}
	}
}

// follow creates a job and follows it to the completion its verb's jobs give,
// C. delegated is the job's verb. stall is how long the job may run and say
// nothing before its follower gives up on it; nil when it never does.
func follow[C api.JobCompleteCommandMember](l *links, create api.JobCreateCommand, delegated api.JobType, stall *time.Duration) *Delegation[C] {
	return &Delegation[C]{links: l, follow: func(ctx context.Context, report func(api.JobEvent[C])) (C, DelegationFailure, bool) {
		return followed[C](ctx, l, create, delegated, stall, report)
	}}
}

// lifecycle is what is said of a job, by channel: by its worker, by the
// dispatcher where it concludes the job itself, and by the dispatcher of the
// job as the queue has it.
var lifecycle = []bus.Channel{bus.JobReportProgress.Channel(), bus.JobComplete.Channel(), bus.JobFail.Channel(), bus.JobConclude.Channel(), bus.JobAnnounce.Channel()}

// heard is a frame of some job's lifecycle, read as its channel's; or the
// refusal of one, which names no job.
type heard struct {
	channel  bus.Channel
	refusal  *api.FrameRefusal
	jobID    api.JobId
	jobType  api.JobType
	progress api.JobReportProgressCommand
	// fail is a job:fail, or a failed conclusion read as the one it stands for.
	fail api.JobFailCommand
	// cancelled is whether a conclusion is a cancellation.
	cancelled bool
	// complete is a completion as it came, to be read as the delegated
	// verb's.
	complete json.RawMessage
	// announced is the job as the queue has it; nil when the queue let go of
	// it.
	announced *api.Job
}

// hear reads what arrived as its channel's: the refusal its transport gave
// in a frame's place, the refusal of a payload that is not its channel's,
// or what the frame says of its job. False for a frame of no channel of the
// lifecycle. A completion is its channel's when it is a completion of the
// verb it states, its result that verb's.
func hear(one arrival) (heard, bool) {
	if one.refusal != nil {
		return heard{channel: bus.Channel(one.refusal.Channel), refusal: one.refusal}, true
	}
	frame := one.frame
	said := heard{channel: frame.Channel}
	switch frame.Channel {
	case bus.JobReportProgress.Channel():
		read, refusal := delivered[api.JobReportProgressCommand](frame)
		said.refusal, said.progress = refusal, read.Payload
		said.jobID, said.jobType = read.Payload.JobId, read.Payload.JobType
	case bus.JobFail.Channel():
		read, refusal := delivered[api.JobFailCommand](frame)
		said.refusal, said.fail = refusal, read.Payload
		said.jobID, said.jobType = read.Payload.JobId, read.Payload.JobType
	case bus.JobConclude.Channel():
		read, refusal := delivered[api.JobConclusion](frame)
		if said.refusal = refusal; refusal != nil {
			break
		}
		var cancelled api.CancelledJobConclusion
		if outcome, err := read.Payload.Discriminator(); err == nil && outcome == string(api.CancelledJobConclusionOutcomeCancelled) && read.Payload.As(&cancelled) == nil {
			said.jobID, said.jobType, said.cancelled = cancelled.JobId, cancelled.JobType, true
			break
		}
		// A failed conclusion is a job:fail that states more, which reading it as one leaves behind.
		failed, refusal := delivered[api.JobFailCommand](frame)
		said.refusal, said.fail = refusal, failed.Payload
		said.jobID, said.jobType = failed.Payload.JobId, failed.Payload.JobType
	case bus.JobComplete.Channel():
		if _, said.refusal = delivered[api.JobCompleteCommand](frame); said.refusal != nil {
			break
		}
		var named struct {
			JobID   api.JobId   `json:"jobId"`
			JobType api.JobType `json:"jobType"`
		}
		if json.Unmarshal(frame.Payload, &named) != nil {
			said.refusal = refusedPayload(frame, required.Undecoded)
			break
		}
		said.jobID, said.jobType, said.complete = named.JobID, named.JobType, frame.Payload
	case bus.JobAnnounce.Channel():
		read, refusal := delivered[api.JobAnnouncement](frame)
		said.refusal, said.announced = refusal, read.Payload.Job
		said.jobID = read.Payload.JobId
	default:
		return heard{}, false
	}
	return said, true
}

// resultMembers is each verb's result union: the spec's MarkJobResult and
// YieldJobResult, read here for a job as the queue has it, which states a
// result of any verb's. Their members share no required member, so a result is
// the one member whose required members it carries all of; the generated As*
// accessors are bare decodings and cannot say.
var resultMembers = map[api.JobType][]reflect.Type{
	api.JobTypeMark:  {reflect.TypeFor[api.MarkJobDone](), reflect.TypeFor[api.JobDeclined]()},
	api.JobTypeYield: {reflect.TypeFor[api.YieldJobDone](), reflect.TypeFor[api.AnchoredTextJobDone](), reflect.TypeFor[api.JobDeclined]()},
}

// isVerbsResult is whether result is exactly one member of verb's result
// union.
func isVerbsResult(verb api.JobType, result []byte) bool {
	matched := 0
	for _, member := range resultMembers[verb] {
		if required.Carries(result, member) {
			matched++
		}
	}
	return matched == 1
}

// learned is the completion a complete job stands for, read as the delegated
// verb's, C. A job states its type, and a result of any verb's.
func learned[C any](delegated api.JobType, job api.JobComplete) (C, *TransportError) {
	var completion C
	unread := func(why string) (C, *TransportError) {
		return completion, transportErrorWithoutResponse(fmt.Sprintf("Job %s, as the queue has it, is not a completed %s job's: %s", job.Metadata.Id, delegated, why), api.TransportErrorCodeError)
	}
	if job.Metadata.Type != delegated {
		return unread(fmt.Sprintf("it is a %s job's", job.Metadata.Type))
	}
	stated := map[string]any{"resourceId": job.Params.ResourceId, "jobId": job.Metadata.Id, "jobType": job.Metadata.Type}
	raw, err := job.Result.MarshalJSON()
	if err != nil {
		return unread(err.Error())
	}
	// A job completed without a result is stored with an empty one: an object that holds nothing.
	var fields map[string]json.RawMessage
	if json.Unmarshal(raw, &fields) != nil || len(fields) > 0 {
		if !isVerbsResult(delegated, raw) {
			return unread(api.Fault{Member: "result", Reason: api.FrameRefusalReasonMalformed}.String())
		}
		stated["result"] = json.RawMessage(raw)
	}
	encoded, err := json.Marshal(stated)
	if err != nil {
		return unread(err.Error())
	}
	if err := json.Unmarshal(encoded, &completion); err != nil {
		return unread(err.Error())
	}
	return completion, nil
}

// cancelledJob is how the follower of the job jobID ends once it was
// cancelled, whether it heard so or learned it from the job as the queue has it.
func cancelledJob(jobID api.JobId) *JobError {
	return &JobError{Code: api.JobErrorCodeCancelled, Message: "The job was cancelled", JobID: jobID}
}

// requestFailed is how a request of the follower that failed with err ends
// it: with its failure, which is a request's (result); abandoned, with none,
// when ctx is done.
func requestFailed(ctx context.Context, err error) (failure RequestFailure, abandoned bool) {
	if ctx.Err() != nil {
		return nil, true
	}
	return err.(RequestFailure), false
}

// outcome is what a request the follower made in the background came to.
type outcome[R any] struct {
	value R
	err   error
}

// tellReopenings signals reopened each time the stream opens from now on,
// until ctx is done.
func (l *links) tellReopenings(ctx context.Context, reopened chan<- struct{}) {
	next, stop := iter.Pull(l.transport.State().Changes(ctx))
	// The state it is in now is read before tellReopenings returns, so none that follows is taken for it.
	next()
	go func() {
		defer stop()
		for state, more := next(); more; state, more = next() {
			// Each open given is an opening, though the state it opened from was
			// missed: a state given again has changed since.
			if state == api.ConnectionStateOpen {
				select {
				case reopened <- struct{}{}:
				default:
				}
			}
		}
	}()
}

func followed[C api.JobCompleteCommandMember](ctx context.Context, l *links, create api.JobCreateCommand, delegated api.JobType, stall *time.Duration, report func(api.JobEvent[C])) (C, DelegationFailure, bool) {
	var none C
	// One reader of the job's channels, so the job's frames are heard in the order they were published.
	frames, leave := l.own.listenAmong(lifecycle...)
	defer leave()
	// The follower's requests end with it.
	asked, stop := context.WithCancel(ctx)
	defer stop()

	reopened := make(chan struct{}, 1)
	watch := func() { l.tellReopenings(asked, reopened) }
	if l.transport.State().Value() == api.ConnectionStateOpen {
		watch()
		watch = nil
	}
	creating := make(chan outcome[api.JobCreatedResult], 1)
	go func() {
		// A stream's first opening follows no drop. job:create waits for it, so a stream that was not open is watched
		// from when that is sent.
		created, err := requestAsking(asked, l.wire, bus.JobCreate, create, watch)
		creating <- outcome[api.JobCreatedResult]{created, err}
	}()
	var asking chan outcome[api.JobStatusResult]
	var jobID api.JobId
	var held []heard
	// mayHaveMissed is whether something has come up that no ask has been made for since.
	var mayHaveMissed bool
	// revision is that of the last copy taken of the job.
	var revision int
	var askAgainAt, stallAt time.Time
	timer := time.NewTimer(0)
	<-timer.C
	defer timer.Stop()

	// later is whether a copy of the job is later than the last taken, and takes it if so.
	later := func(metadata api.JobMetadata) bool {
		if metadata.Revision <= revision {
			return false
		}
		revision = metadata.Revision
		return true
	}

	for {
		if ctx.Err() != nil {
			return none, nil, true
		}
		now := time.Now()
		if !stallAt.IsZero() && !now.Before(stallAt) {
			// Asked for as the client's work: the follower ends here, and the
			// request must outlive it.
			l.run(func(ctx context.Context) {
				_, _ = Request(ctx, l.wire, bus.JobCancelRequested, api.JobCancelRequest{JobId: jobID})
			})
			return none, &JobError{Code: api.JobErrorCodeStalled, Message: fmt.Sprintf("The job stalled: nothing was heard of it within %dms", stall.Milliseconds()), JobID: jobID}, false
		}
		if !askAgainAt.IsZero() && !now.Before(askAgainAt) {
			mayHaveMissed = true
		}
		if mayHaveMissed && asking == nil && !jobID.IsZero() {
			mayHaveMissed, askAgainAt = false, time.Time{}
			answers := make(chan outcome[api.JobStatusResult], 1)
			asking = answers
			go func() {
				status, err := Request(asked, l.wire, bus.JobStatusRequested, api.JobStatusRequest{JobId: jobID})
				answers <- outcome[api.JobStatusResult]{status, err}
			}()
		}
		var due time.Time
		for _, at := range []time.Time{askAgainAt, stallAt} {
			if !at.IsZero() && (due.IsZero() || at.Before(due)) {
				due = at
			}
		}
		var wake <-chan time.Time
		if !due.IsZero() {
			timer.Reset(max(time.Until(due), 0))
			wake = timer.C
		}

		var said []heard
		select {
		case <-ctx.Done():
		case created := <-creating:
			if created.err != nil {
				failure, abandoned := requestFailed(ctx, created.err)
				return none, failure, abandoned
			}
			creating = nil
			jobID = created.value.Response.JobId
			// Ahead of the frames held for it: the job's id is the first thing its follower gives.
			report(api.JobEventCreated[C]{Data: created.value.Response})
			said, held = held, nil
		case <-frames.Ready():
			items, closed := frames.Drain()
			for _, item := range items {
				if one, ok := hear(item); ok {
					if jobID.IsZero() {
						held = append(held, one)
					} else {
						said = append(said, one)
					}
				}
			}
			if closed && len(items) == 0 {
				return none, &BusRequestError{Code: api.BusRequestErrorCodeClosed, Message: "The client closed while it was following a job"}, false
			}
			if closed {
				// What came before the close is handled; the next turn ends the follower.
				frames.Signal()
			}
		case <-reopened:
			mayHaveMissed = true
		case status := <-asking:
			asking = nil
			if status.err != nil {
				failed, abandoned := requestFailed(ctx, status.err)
				if abandoned {
					return none, nil, true
				}
				code := failed.RequestFailureCode()
				if !RetryRuleFollow.Retryable(RetryFacts{Code: &code}) {
					// Asking again cannot mend it: the follower ends with its code, and the job goes on.
					return none, failed, false
				}
				askAgainAt = time.Now().Add(l.timing.JobAskAgain)
				break
			}
			// Read as it is when it is announced.
			said = []heard{{channel: bus.JobAnnounce.Channel(), jobID: jobID, announced: &status.value.Response}}
		case <-wake:
		}

		for _, one := range said {
			if one.refusal != nil {
				// It names no job, and may have been of this one.
				report(api.JobEventRefused[C]{Data: api.JobEventRefusedData{Channel: one.refusal.Channel, Member: one.refusal.Member, Reason: one.refusal.Reason}})
				mayHaveMissed = true
				continue
			}
			if one.jobID != jobID {
				continue
			}
			switch one.channel {
			case bus.JobAnnounce.Channel():
				if one.announced == nil {
					// The queue let go of the job: an ask for its status fails, which ends the follower.
					mayHaveMissed = true
					continue
				}
				current, err := one.announced.Member()
				if err != nil {
					return none, transportErrorWithoutResponse(fmt.Sprintf("Job %s, as the queue has it, is in no state a job has: %v", jobID, err), api.TransportErrorCodeError), false
				}
				switch job := current.(type) {
				case api.JobPending:
					if later(job.Metadata) {
						stallAt = time.Time{}
					}
				case api.JobRunning:
					if later(job.Metadata) && stall != nil {
						stallAt = time.Now().Add(*stall)
					}
				case api.JobComplete:
					if later(job.Metadata) {
						completion, unread := learned[C](delegated, job)
						if unread != nil {
							return none, unread, false
						}
						return completion, nil, false
					}
				case api.JobFailed:
					if later(job.Metadata) {
						return none, &JobError{Code: api.JobErrorCodeFailed, Message: job.Error, JobID: job.Metadata.Id, FailureClass: job.FailureClass}, false
					}
				case api.JobCancelled:
					if later(job.Metadata) {
						return none, cancelledJob(job.Metadata.Id), false
					}
				}
			case bus.JobReportProgress.Channel():
				if one.progress.Progress != nil {
					report(api.JobEventProgress[C]{Data: *one.progress.Progress})
				}
				if !stallAt.IsZero() {
					stallAt = time.Now().Add(*stall)
				}
			case bus.JobFail.Channel(), bus.JobConclude.Channel():
				if one.cancelled {
					return none, cancelledJob(one.jobID), false
				}
				// Absent reads as final: a follower that ends early is seen, one that never ends is not.
				if one.fail.WillRetry == nil || !*one.fail.WillRetry {
					return none, &JobError{Code: api.JobErrorCodeFailed, Message: one.fail.Error, JobID: one.fail.JobId, FailureClass: one.fail.FailureClass}, false
				}
				// The queue re-queues the job and another attempt continues it: until that one runs, the job waits.
				stallAt = time.Time{}
				report(api.JobEventFailed[C]{Data: one.fail})
			default:
				// What is left is that the job completed, read as the delegated verb's completion.
				if one.jobType != delegated {
					return none, transportErrorWithoutResponse(fmt.Sprintf("The job:complete of job %s is a %s job's, and the job delegated is a %s job", one.jobID, one.jobType, delegated), api.TransportErrorCodeError), false
				}
				var completion C
				if err := json.Unmarshal(one.complete, &completion); err != nil {
					return none, transportErrorWithoutResponse(fmt.Sprintf("The job:complete of job %s is not a completed %s job's: %v", one.jobID, delegated, err), api.TransportErrorCodeError), false
				}
				return completion, nil, false
			}
		}
	}
}

// refused is a delegation whose job could not be written: consumed, it fails
// with failure, and nothing is sent.
func refused[C api.JobCompleteCommandMember](l *links, failure *TransportError) *Delegation[C] {
	return &Delegation[C]{links: l, follow: func(context.Context, func(api.JobEvent[C])) (C, DelegationFailure, bool) {
		var none C
		return none, failure, false
	}}
}
