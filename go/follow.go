package xynolog

// Following a job from its creation to its end (protocol/contract/JOBS.md §
// Following a job).
//
// A follower gives the job, each time it learns of a change of it. The first
// is what the queue answered its job:create with. It is told how its job goes,
// and never asks because time has passed: it reads the job as the queue has it
// after each change (job:announce), and gives each copy later than the last it
// gave, by its revision. What there is to say of a job is all in it: who holds
// it, how far they are, that an attempt is over and why, that a stop was asked
// for, and how it ended.
//
// An announcement is a passing frame: a stream that is down when one is
// published does not carry it later. So the follower asks for the job's status
// when it may have missed something: its stream opened again after a drop, an
// announcement was refused, or the queue let go of the job. It has one ask
// unanswered at a time, and whatever comes up meanwhile, or before the job has
// its id, is one more. An ask that fails is made again after the client's
// JobAskAgain when its code is one RetryRuleFollow names; any other failure
// ends the follower with that failure, a DelegationFailure, and the job is not
// cancelled. A follower whose context is done is abandoned: it ends with
// neither the job complete nor a failure, and asks for nothing more.
//
// The follower listens before it creates the job: an announcement of the job
// can be read from the stream beside the reply that names it. Those that arrive
// before the job's id is known are held, and the job's are given after the
// reply.
//
// It ends with its job. One that is complete is given, and the follower is
// done. One that failed, or was cancelled, is given, and then the follower
// fails, as job.failed with the job's error or as job.cancelled. An attempt
// that failed and is to be tried again is no end: the job waits again. A
// follower gives up on no job by itself, however long nothing is said of it:
// whoever has it may be a person, who may need days for it.

import (
	"context"
	"fmt"
	"iter"
	"sync/atomic"
	"time"

	"github.com/google/uuid"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

// Delegation is a job another party does (Mark.Delegate, Yield.Delegate,
// Yield.DelegateAnchoredText), consumed one of two ways, once:
//
//   - waited for (Wait), it gives the job once it is complete;
//   - ranged over (Events), it gives the job at each change, as it ended last,
//     and ends.
//
// A job that does not complete is a failure, given after the job as it ended: a
// DelegationFailure, of how the job ended or of a request of its follower that
// failed. Nothing is sent until it is first waited for or ranged over; its
// caller abandons it by cancelling the context it gave Wait or Events, or by
// stopping the loop: the job goes on, and is followed no more. A follower the
// client's closing ends, while its caller still waits, fails as closed.
type Delegation struct {
	links *links
	// follow follows the job: it gives each copy of it through give, from the
	// goroutine that runs it, and ends with the job complete or the failure in
	// its place; abandoned, with neither, once ctx is done.
	follow func(ctx context.Context, give func(api.Job)) (complete api.JobComplete, failure DelegationFailure, abandoned bool)
	taken  atomic.Bool
}

// Wait follows the job and gives it once it is complete, or its
// DelegationFailure; ctx's error when ctx is done first.
func (d *Delegation) Wait(ctx context.Context) (api.JobComplete, error) {
	if !d.taken.CompareAndSwap(false, true) {
		return api.JobComplete{}, errTakenTwice
	}
	inner, stop := d.links.within(ctx)
	defer stop()
	complete, failure, abandoned := d.follow(inner, func(api.Job) {})
	switch {
	case abandoned:
		if closed := d.links.closedBefore(ctx); closed != nil {
			return api.JobComplete{}, closed
		}
		return api.JobComplete{}, ctx.Err()
	case failure != nil:
		return api.JobComplete{}, failure
	}
	return complete, nil
}

// Events follows the job as it is ranged over: the job at each change, as it
// ended last, and then its DelegationFailure where it did not complete. It
// ends with neither when ctx is done first. Ranging over a delegation already
// waited for or ranged over panics.
func (d *Delegation) Events(ctx context.Context) iter.Seq2[api.Job, DelegationFailure] {
	return func(yield func(api.Job, DelegationFailure) bool) {
		if !d.taken.CompareAndSwap(false, true) {
			panic(errTakenTwice)
		}
		inner, stop := d.links.within(ctx)
		defer stop()
		reading := true
		_, failure, abandoned := d.follow(inner, func(job api.Job) {
			if reading {
				reading = yield(job, nil)
				if !reading {
					stop()
				}
			}
		})
		if !reading {
			return
		}
		if abandoned {
			if closed := d.links.closedBefore(ctx); closed != nil {
				yield(api.Job{}, closed)
			}
		} else if failure != nil {
			yield(api.Job{}, failure)
		}
	}
}

// createOf is the asking for job, of askedOf where somebody is asked by name.
// Its key is made here, a new one for each: asked twice, two jobs are.
func createOf(job api.JobDescription, askedOf *api.UserId) api.JobCreateCommand {
	return api.JobCreateCommand{Key: uuid.NewString(), Job: job, AskedOf: askedOf}
}

// follow asks for job, and follows it.
func follow(l *links, job api.JobDescriptionMember, askedOf *api.UserId) *Delegation {
	var asked api.JobDescription
	if err := asked.From(job); err != nil {
		return refused(l, transportErrorWithoutResponse(fmt.Sprintf("a job whose parameters do not encode: %v", err), api.TransportErrorCodeError))
	}
	create := createOf(asked, askedOf)
	return &Delegation{links: l, follow: func(ctx context.Context, give func(api.Job)) (api.JobComplete, DelegationFailure, bool) {
		return followed(ctx, l, create, give)
	}}
}

// refused is a delegation whose job could not be written: consumed, it fails
// with failure, and nothing is sent.
func refused(l *links, failure *TransportError) *Delegation {
	return &Delegation{links: l, follow: func(context.Context, func(api.Job)) (api.JobComplete, DelegationFailure, bool) {
		return api.JobComplete{}, failure, false
	}}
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

// follower is a job followed, by the last copy given of it.
type follower struct {
	jobID    api.JobId
	revision int
	give     func(api.Job)
}

// take gives job, unless it is no later than the last given. over is whether
// the job has ended: complete, or with a failure in its place.
func (f *follower) take(job api.Job) (complete api.JobComplete, failure DelegationFailure, over bool) {
	state, err := job.Member()
	if err != nil {
		// A job is read as one of its members before it is given to anybody.
		panic(err)
	}
	metadata, _ := partsOf(state)
	if metadata.Revision <= f.revision {
		return api.JobComplete{}, nil, false
	}
	f.revision = metadata.Revision
	f.give(job)
	switch ended := state.(type) {
	case api.JobComplete:
		return ended, nil, true
	case api.JobFailed:
		return api.JobComplete{}, &JobError{Code: api.JobErrorCodeFailed, Message: string(ended.Error), JobID: f.jobID, FailureClass: ended.FailureClass}, true
	case api.JobCancelled:
		return api.JobComplete{}, &JobError{Code: api.JobErrorCodeCancelled, Message: "The job was cancelled", JobID: f.jobID}, true
	}
	return api.JobComplete{}, nil, false
}

func followed(ctx context.Context, l *links, create api.JobCreateCommand, give func(api.Job)) (api.JobComplete, DelegationFailure, bool) {
	var none api.JobComplete
	frames, leave := l.own.listenAmong(bus.JobAnnounce.Channel())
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
	// job is nil until its id is known, and held is what was announced before that.
	var job *follower
	var held []api.JobAnnouncement
	// mayHaveMissed is whether something has come up that no ask has been made for since.
	var mayHaveMissed bool
	var askAgain <-chan time.Time

	for {
		if ctx.Err() != nil {
			return none, nil, true
		}
		if mayHaveMissed && asking == nil && job != nil {
			mayHaveMissed, askAgain = false, nil
			answers := make(chan outcome[api.JobStatusResult], 1)
			asking = answers
			go func() {
				status, err := Request(asked, l.wire, bus.JobStatusRequested, api.JobStatusRequest{JobId: job.jobID})
				answers <- outcome[api.JobStatusResult]{status, err}
			}()
		}

		var said []api.JobAnnouncement
		select {
		case <-ctx.Done():
		case created := <-creating:
			if created.err != nil {
				failure, abandoned := requestFailed(ctx, created.err)
				return none, failure, abandoned
			}
			creating = nil
			first := created.value.Response
			state, err := first.Member()
			if err != nil {
				// A job is read as one of its members before it is given to anybody.
				panic(err)
			}
			metadata, _ := partsOf(state)
			job = &follower{jobID: metadata.Id, give: give}
			// The reply is the first copy its follower gives, and what was announced meanwhile comes after it.
			said = append([]api.JobAnnouncement{{JobId: metadata.Id, Job: &first}}, held...)
			held = nil
		case <-frames.Ready():
			items, closed := frames.Drain()
			for _, item := range items {
				announced, refusal := announcementOf(item)
				switch {
				case refusal != nil:
					// It may have been of this job.
					mayHaveMissed = true
				case job == nil:
					held = append(held, announced)
				default:
					said = append(said, announced)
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
		case <-askAgain:
			mayHaveMissed = true
		case status := <-asking:
			asking = nil
			if status.err != nil {
				failed, abandoned := requestFailed(ctx, status.err)
				if abandoned {
					return none, nil, true
				}
				if !follows(failed) {
					// Asking again cannot mend it: the follower ends with its code, and the job goes on.
					return none, failed, false
				}
				askAgain = time.After(l.timing.JobAskAgain)
				break
			}
			said = []api.JobAnnouncement{{JobId: job.jobID, Job: &status.value.Response}}
		}

		for _, one := range said {
			if one.JobId != job.jobID {
				continue
			}
			if one.Job == nil {
				// The queue let go of the job: an ask for its status fails, which ends the follower.
				mayHaveMissed = true
				continue
			}
			if complete, failure, over := job.take(*one.Job); over {
				return complete, failure, false
			}
		}
	}
}

// announcementOf is what arrived on job:announce, or its refusal: the one its
// transport gave in its place, or its payload's.
func announcementOf(one arrival) (api.JobAnnouncement, *api.FrameRefusal) {
	if one.refusal != nil {
		return api.JobAnnouncement{}, one.refusal
	}
	read, refusal := delivered[api.JobAnnouncement](one.frame)
	return read.Payload, refusal
}
