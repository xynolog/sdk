package xynolog

// Job: a job's lifecycle as it is announced, its status, the queue's jobs, a
// job's cancellation, and, for a worker, the claiming of jobs. Creating a job is Mark.Delegate
// and Yield.Delegate.

import (
	"context"
	"iter"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

// jobNamespace is jobs: their lifecycle, their status, the list of those the
// queue has, their cancellation, and a worker's claiming of them.
type jobNamespace struct {
	links *links
}

// Queued is every job:queued from now on, until ctx is done: each a mark job's announcement or
// a yield job's, as its jobType says.
func (n *jobNamespace) Queued(ctx context.Context) iter.Seq2[api.Delivered[api.JobQueuedEvent], error] {
	return Published(ctx, n.links.own, bus.JobQueued)
}

// Progress is every job:report-progress from now on, of every job, until
// ctx is done.
func (n *jobNamespace) Progress(ctx context.Context) iter.Seq2[api.Delivered[api.JobReportProgressCommand], error] {
	return Published(ctx, n.links.own, bus.JobReportProgress)
}

// Complete is every job:complete from now on, of every job, until ctx is
// done: each a mark
// job's completion or a yield job's, as its jobType says.
func (n *jobNamespace) Complete(ctx context.Context) iter.Seq2[api.Delivered[api.JobCompleteCommand], error] {
	return Published(ctx, n.links.own, bus.JobComplete)
}

// Fail is every job:fail from now on, of every job, until ctx is done.
func (n *jobNamespace) Fail(ctx context.Context) iter.Seq2[api.Delivered[api.JobFailCommand], error] {
	return Published(ctx, n.links.own, bus.JobFail)
}

// Conclude is every job:conclude from now on, of every job, until ctx is
// done: each a cancellation, or the dispatcher's conclusion of a job whose
// worker went silent, as its outcome says.
func (n *jobNamespace) Conclude(ctx context.Context) iter.Seq2[api.Delivered[api.JobConclusion], error] {
	return Published(ctx, n.links.own, bus.JobConclude)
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

// Cancel cancels one job: whether the queue acted on it. A pending job is
// cancelled outright. A running one is left to its worker, so true means
// accepted, not stopped. False is a job the queue does not know, or one
// already over.
func (n *jobNamespace) Cancel(ctx context.Context, jobID api.JobId) (bool, error) {
	answer, err := Request(ctx, n.links.wire, bus.JobCancelRequested, api.JobCancelRequest{JobId: jobID})
	return answer.Response.Cancelled, err
}

// Claim is a worker's side: claim the jobs options.Accepts describes, and
// hold one at a time. Claiming begins when the claims are first ranged over, and each job
// they hand out says its own lifecycle, commits its own annotations and
// settles once (protocol/contract/WORKER-CONTRACT.md). The transport's stream
// must name JobClaimChannels, and JobCommitChannels for a worker that
// commits. Each wait options leaves out (nil) is
// protocol/specs/src/client/timing.json's: jobClaimTimeoutMs, heldJobStallMs,
// heldJobStallCheckMs, markCommitTimeoutMs and markCommitAgainMs.
func (n *jobNamespace) Claim(options api.ClaimOptions) *Claims {
	return newClaims(n.links, options)
}
