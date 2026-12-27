package xynolog

// Job: asking for a job, taking one and ending one's attempt at it, asking for
// one to be stopped, how each stands, by itself, in a list and as it is
// announced, who takes which, and, for a worker, the claiming of them.
// Mark.Delegate and Yield.Delegate ask for a job and follow it.

import (
	"context"
	"iter"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

// jobNamespace is jobs, for whoever asks for one, and for whoever does one.
type jobNamespace struct {
	links  *links
	roster *roster
}

// Announce is every job:announce from now on, until ctx is done: a job as the
// queue has it after a change, or, with no job, the queue's letting go of one.
func (n *jobNamespace) Announce(ctx context.Context) iter.Seq2[api.Delivered[api.JobAnnouncement], error] {
	return Published(ctx, n.links.own, bus.JobAnnounce)
}

// Status is the job as the queue holds it: which of Job's members it is says
// its status.
func (n *jobNamespace) Status(ctx context.Context, jobID api.JobId) (api.Job, error) {
	answer, err := Request(ctx, n.links.wire, bus.JobStatusRequested, api.JobStatusRequest{JobId: jobID})
	return answer.Response, err
}

// List is one page of the jobs the queue has, or of one resource's, oldest
// first: the open ones, and each that ended, for as long as the queue keeps
// it. page.After is the Next of the page before; an answer with no Next is the
// last page, however many jobs it has.
func (n *jobNamespace) List(ctx context.Context, page api.JobListRequest) (api.JobListResponse, error) {
	answer, err := Request(ctx, n.links.wire, bus.JobListRequested, page)
	return answer.Response, err
}

// Create asks for a job: the job as the queue has it. askedOf is whom alone it
// is asked of, by name; nil for whoever takes it. Each call asks for a job of
// its own.
func (n *jobNamespace) Create(ctx context.Context, job api.JobDescription, askedOf *api.UserId) (api.Job, error) {
	answer, err := Request(ctx, n.links.wire, bus.JobCreate, createOf(job, askedOf))
	return answer.Response, err
}

// Take takes a job that waits, by its id, as somebody does who saw it: job is
// the job as they saw it, and is given to them while no attempt has been made
// at it since. Accepted is whether they hold it: with it comes what the job is
// to make a resource from, and what was made for it so far. That somebody was
// sooner is no error: the job says who holds it.
func (n *jobNamespace) Take(ctx context.Context, job api.Job, instrument *[]api.Instrument) (api.JobTakeReply, error) {
	state, err := job.Member()
	if err != nil {
		return api.JobTakeReply{}, transportErrorWithoutResponse("a job that is in no state a job has: "+err.Error(), api.TransportErrorCodeError)
	}
	metadata, _ := partsOf(state)
	answer, err := Request(ctx, n.links.wire, bus.JobTake, api.JobTakeCommand{JobId: metadata.Id, LastAttempt: lastAttemptOf(state), Instrument: instrument})
	return answer.Response, err
}

// lastAttemptOf is the attempt that was the last to be over, by the job as it
// was seen; 0 for none.
func lastAttemptOf(state any) int {
	var last *api.JobLastAttempt
	switch job := state.(type) {
	case api.JobPending:
		last = job.LastAttempt
	case api.JobRunning:
		last = job.LastAttempt
	}
	if last == nil {
		return 0
	}
	return int(last.Attempt)
}

// Complete ends the attempt job is held in, as its holder: the work is done.
// result is what they have to say of it, of its kind of job, and nil for
// nothing.
func (n *jobNamespace) Complete(ctx context.Context, job api.JobRunning, result *api.JobResult, instrument *[]api.Instrument) (api.JobReply, error) {
	return n.settle(ctx, api.CompletedJobSettleCommand{JobId: job.Metadata.Id, Attempt: job.Attempt, Result: result, Instrument: instrument})
}

// Release ends the attempt job is held in, as its holder: they let go of it.
// reached is what they finished of it, for whoever takes it next, and nil for
// nothing to say. The job waits for somebody again, or is cancelled where a
// stop was asked for.
func (n *jobNamespace) Release(ctx context.Context, job api.JobRunning, reached *api.JobReached, instrument *[]api.Instrument) (api.JobReply, error) {
	released := api.ReleasedJobSettleCommand{JobId: job.Metadata.Id, Attempt: job.Attempt, Instrument: instrument}
	if reached != nil {
		released.CompletedUnits, released.UnitCursors = reached.CompletedUnits, reached.UnitCursors
	}
	return n.settle(ctx, released)
}

func (n *jobNamespace) settle(ctx context.Context, end api.JobSettleCommandMember) (api.JobReply, error) {
	var command api.JobSettleCommand
	if err := command.From(end); err != nil {
		return api.JobReply{}, transportErrorWithoutResponse("the end of an attempt that does not encode: "+err.Error(), api.TransportErrorCodeError)
	}
	answer, err := Request(ctx, n.links.wire, bus.JobSettle, command)
	return answer.Response, err
}

// Cancel asks for a job to be stopped: whether that is asked for, and the job
// as it stands. A job that waits is cancelled outright. One that somebody
// holds is left to them to let go of, so accepted is no word that it has
// stopped. A job that is over is not accepted.
func (n *jobNamespace) Cancel(ctx context.Context, jobID api.JobId, instrument *[]api.Instrument) (api.JobReply, error) {
	answer, err := Request(ctx, n.links.wire, bus.JobCancelRequested, api.JobCancelRequest{JobId: jobID, Instrument: instrument})
	return answer.Response, err
}

// Workers is who takes jobs here: each account that has said which workers it
// runs, what each takes and the engine it works with, as the account said
// last. It says what an account takes, and not that it is there.
func (n *jobNamespace) Workers(ctx context.Context) ([]api.JobWorkersOfAccount, error) {
	answer, err := Request(ctx, n.links.wire, bus.JobWorkersRequested, api.JobWorkersRequest{})
	return answer.Response.Accounts, err
}

// Claim is a worker's side: claim the jobs worker takes, and hold one at a
// time. Claiming begins when the claims are first ranged over, once the client
// has said which workers it was given. Each job they hand out says how far it
// is, commits its own annotations and ends its attempt once
// (protocol/contract/WORKER-CONTRACT.md). The transport's stream must name
// JobClaimChannels, and JobCommitChannels for a worker that commits. Each wait
// options leaves out (nil) is protocol/specs/src/client/timing.json's:
// jobClaimTimeoutMs, heldJobStallMs, heldJobStallCheckMs, markCommitTimeoutMs
// and markCommitAgainMs.
func (n *jobNamespace) Claim(worker *Worker, options *api.ClaimOptions) *Claims {
	return newClaims(n.links, n.roster, worker, options)
}
