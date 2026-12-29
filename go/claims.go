package xynolog

// A worker's side of the job queue: Job.Claim.
//
// A worker is any party that takes jobs and says how each one went. What it
// promises the dispatcher, and everyone who follows a job, is
// protocol/contract/WORKER-CONTRACT.md; this file, with worker.go, roster.go,
// ending.go and held.go, is that contract for Go, and the worker conformance
// suite (protocol/conformance/worker) holds it on the wire.
//
// THE MODEL. A program makes a Worker for each of its loops, and gives it to
// Job.Claim of the client it has. The client says which workers it was given,
// and each then asks the queue for a job at every moment it becomes idle, and
// never otherwise. The dispatcher answers with a job the worker takes, which it
// holds from then on, or declines. Queue state is the truth, and no message
// carries correctness. The idle moments:
//
//   - its client's list of workers is answered, and the worker holds nothing.
//     The client says the list as its claims are first ranged over, and again
//     when its stream opens again;
//   - the end of its attempt is answered;
//   - an announcement wakes it: of a job that waits and that it takes, or of
//     one that it is said to hold and does not.
//
// An announcement (job:announce) is a WAKE-UP with no memory. While the worker
// holds nothing it causes a claim; while a claim is in flight it earns exactly
// one more, so a wake-up cannot be lost in that window; while a job is held it
// causes none, because the end of the attempt does. The check of a wake-up is a
// PRE-FILTER: the worker asks its own filters' question of the job
// (JobMatchesFilter), the comparison the dispatcher makes, and does not spend a
// round trip to be declined. An announcement the transport refused cannot be
// compared, so it counts as one that matches.
//
// AN ATTEMPT ENDS ONCE. Complete, Fail and Release each end it, and a second is
// refused. An end is said until it is answered, and the worker holds the job
// until then: work that is done is not lost because nobody could write that it
// is. The call returns the queue's answer. A job the loop over the claims goes
// on past without ending it is failed.
//
// THE JOB IN HAND IS THE WORKER'S, not its client's. An end that was not
// answered before the client closed fails its call as bus.closed, and the next
// client the worker is given to says it, before the worker claims.
//
// A HELD JOB IS FOLLOWED. The dispatcher stops no job: somebody asks for a
// stop, the job says so, and the worker stops. The claims read each
// announcement of the job held, and ask for its status when they may have
// missed one. The work is told of a stop, and of an attempt that is over at the
// queue, by Cancelled.
//
// A HELD JOB COMMITS FOR ITSELF. Commit sends a batch of annotations to the
// record, citing the job and the attempt, and returns once the record has
// answered. A batch nobody answered for is sent again, which records nothing
// twice, and nothing else is asked. So a worker says neither which job a batch
// is for nor how its commits went.
//
// A HELD JOB SAYS WHAT EACH CALL WAS GIVEN, AND KEEPS NONE OF IT
// (WORKER-CONTRACT L8). Commit, Complete, Fail and Release each take an
// instrument, what the worker did its work with, and send it in their own
// message: one given nil sends none, whatever the call before it was given. An
// end the SDK says on its own carries none. Who did the work a worker never
// says: the knowledge base takes it from the account the worker acts as.
//
// The claiming runs on a goroutine of its own, begun when the claims are first
// ranged over. So a stop reaches the held job, a stall is looked for, and every
// announcement is read, while whoever holds the job is busy with the work and
// reads nothing.
//
// EACH JOB HAS A TRACE OF ITS OWN (WORKER-CONTRACT T1). A claim is made as the
// client's, never in the context of the code that ended the job before it: so
// it is in no trace. A held job states the trace its reply arrived in (Trace),
// or, when its reply arrived in none, a trace begun for it where its reply is
// read, which is no claim's and no other job's. Every message it sends is sent
// in that one, those the SDK says for it on its own among them: under a span of
// the job's trace, in that span, and under a span of another trace, or none,
// continuing the job's. A worker's span for the job continues it: trace :=
// job.Trace(), then Continuing(ctx, &trace).
//
//	worker := xynolog.NewWorker(accepts, &engine, nil)
//	claims := client.Job.Claim(worker, nil)
//	defer claims.Close()
//	for job, err := range claims.All() {
//		if err != nil {
//			continue // a refusal: its host judges what it means
//		}
//		switch held := job.(type) {
//		case *xynolog.HeldMarkJob:
//			held.Complete(ctx, result, &instrument)
//		}
//	}

import (
	"context"
	"encoding/json"
	"fmt"
	"iter"
	"reflect"
	"slices"
	"strings"
	"sync"
	"time"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/kept"
	"github.com/xynolog/sdk/go/internal/timing"
)

// JobMatchesFilter is whether job matches filter, both as the wire carries
// them (decoded JSON): a filter as a worker states it, and a job by its
// jobType and its params. A filter is a partial job description: a job matches
// when every field the filter states equals the job's at the same path, and
// what the filter leaves out is not compared.
// protocol/specs/src/jobs/filter-cases.json holds every implementation to one
// answer.
func JobMatchesFilter(filter, job any) bool {
	stated, ok := filter.(map[string]any)
	if !ok {
		return false
	}
	return states(stated, job)
}

// states is whether actual states everything stated does, at the same paths.
func states(stated, actual any) bool {
	if object, ok := stated.(map[string]any); ok {
		held, ok := actual.(map[string]any)
		if !ok {
			return false
		}
		for name, value := range object {
			present, has := held[name]
			if !has || !states(value, present) {
				return false
			}
		}
		return true
	}
	// A number is the number it is, however it was written: decoded, 1 and
	// 1.0 are one float64, and neither is true.
	return reflect.DeepEqual(stated, actual)
}

// ── What is handed to the worker's code ─────────────────────────────────

// handed is what the claims hand out next: a job, or a refusal.
type handed struct {
	job     HeldJob
	refusal *api.ClaimRefusal
}

// handing is what the claims hand to whoever ranges over them, in order: at
// most one job, and the latest ErrorsKeptForFirstReaderCount refusals not yet
// read. A reader busy with its job reads nothing, and refusals may come
// meanwhile.
type handing struct {
	mu      sync.Mutex
	changed *sync.Cond
	waiting []handed
	ended   bool
}

func newHanding() *handing {
	h := &handing{}
	h.changed = sync.NewCond(&h.mu)
	return h
}

func (h *handing) hand(next handed) {
	h.mu.Lock()
	defer h.mu.Unlock()
	h.waiting = append(h.waiting, next)
	refusals := 0
	for _, waiting := range h.waiting {
		if waiting.refusal != nil {
			refusals++
		}
	}
	if refusals > timing.ErrorsKeptForFirstReaderCount {
		oldest := slices.IndexFunc(h.waiting, func(waiting handed) bool { return waiting.refusal != nil })
		h.waiting = slices.Delete(h.waiting, oldest, oldest+1)
	}
	h.changed.Broadcast()
}

// unread takes back the job nobody has read; nil for none.
func (h *handing) unread() *heldJob {
	h.mu.Lock()
	defer h.mu.Unlock()
	at := slices.IndexFunc(h.waiting, func(waiting handed) bool { return waiting.job != nil })
	if at < 0 {
		return nil
	}
	job := h.waiting[at].job.held()
	h.waiting = slices.Delete(h.waiting, at, at+1)
	return job
}

// end says that nothing more is handed out. A refusal that was, and was not
// read, still is.
func (h *handing) end() {
	h.mu.Lock()
	defer h.mu.Unlock()
	h.ended = true
	h.changed.Broadcast()
}

// next is the next one, once there is one; false after the end.
func (h *handing) next() (handed, bool) {
	h.mu.Lock()
	defer h.mu.Unlock()
	for len(h.waiting) == 0 {
		if h.ended {
			return handed{}, false
		}
		h.changed.Wait()
	}
	next := h.waiting[0]
	h.waiting = slices.Delete(h.waiting, 0, 1)
	return next, true
}

// ── The claims ──────────────────────────────────────────────────────────

// Claims is a worker's claims, from Job.Claim: each job the worker comes to
// hold, one at a time, and each claim that was refused. They are ranged over
// (All). The next job is claimed when the end of the one held is answered, and
// a refusal does not end the claims: the worker waits for its next idle
// moment, and what the refusal means is its host's to judge.
//
// Claiming begins when the claims are first ranged over. It ends when Close is
// called, when the worker is given to another client, when the client closes,
// or when the transport's stream ends.
type Claims struct {
	links  *links
	roster *roster
	worker *Worker
	// Each wait is the one the claims' options state, or the table's.
	jobClaimTimeout   time.Duration
	heldJobStall      time.Duration
	heldJobStallCheck time.Duration
	markCommitTimeout time.Duration
	markCommitAgain   time.Duration

	handing *handing
	stalls  *kept.Stream[*api.HeldJobStall]
	begin   sync.Once
	// over is closed once the claiming is.
	over chan struct{}
	// stopped is done once the worker stopped or its client closed, and not
	// where it was given to another: a commit that waits for the record ends.
	stopped context.Context
	stop    context.CancelFunc
	// happenings is what happens to the claims, handled in order, one at a
	// time, by the goroutine of run: all that follows here is that goroutine's.
	happenings *kept.Queue[func()]

	// life is what the claims' own requests are made in: done once the
	// claiming is over.
	life context.Context
	end  context.CancelFunc
	// known is whether the client's list was ever answered, and isListed
	// whether it is still: a drop takes it back.
	known, isListed bool
	stallCheck      *time.Timer
	// takesNoMore is whether the worker was told to stop, and stopping is
	// closed then: an end is said once more, and no longer.
	takesNoMore bool
	stopping    chan struct{}
	// wants is whether an idle moment has asked for a claim. While one is in
	// flight it earns one more.
	wants      bool
	claiming   *underWay
	claimAgain *time.Timer
	// unknown is whether the client says its list again because the queue did
	// not know the worker, and firstSince whether the claim in flight is the
	// first after that.
	unknown, firstSince bool
	// arrived is each job handed over by a reply that was delivered during the
	// claim in flight, with what was announced of the job since. The reply is
	// read from the stream beside what follows it there, so an announcement of
	// the job may be handled before the claim's answer is.
	arrived map[string][]announced

	// saying is whether the end of the attempt in hand is being said, and
	// unanswered whether it went unanswered, and is said here no more: it is
	// the worker's to say at its next client.
	saying, unanswered bool

	// missed is whether the job held may have changed unheard since it was
	// last asked for.
	missed   bool
	inquiry  *underWay
	askAgain *time.Timer

	// lastList is what the worker waits for once it takes no more: what its
	// client's last list shows it to hold; and givingBack how many attempts of
	// those that nobody here has are being given back.
	lastList   *lastList
	givingBack int
	// unread is the job nobody had read when the worker was told to stop.
	unread *heldJob
	// finished is whether nothing more is to happen here, and displaced whether
	// that is because the worker was given to another client.
	finished, displaced bool
}

// underWay is a request in flight, abandoned by its cancel.
type underWay struct{ cancel context.CancelFunc }

// announced is a frame of job:announce, or the refusal of one.
type announced struct {
	frame   Frame
	refused bool
}

// lastList is the last list of a worker that stops.
type lastList struct {
	// inHand is the attempt that was in hand as the list was asked for; nil
	// for none. It may have been ended since, and is let go of then.
	inHand *holding
	unheld *time.Timer
}

func newClaims(l *links, r *roster, worker *Worker, options *api.ClaimOptions) *Claims {
	var stated api.ClaimOptions
	if options != nil {
		stated = *options
	}
	c := &Claims{
		links:             l,
		roster:            r,
		worker:            worker,
		jobClaimTimeout:   waitStated(stated.JobClaimTimeoutMs, timing.JobClaimTimeout),
		heldJobStall:      waitStated(stated.HeldJobStallMs, timing.HeldJobStall),
		heldJobStallCheck: waitStated(stated.HeldJobStallCheckMs, timing.HeldJobStallCheck),
		markCommitTimeout: waitStated(stated.MarkCommitTimeoutMs, timing.MarkCommitTimeout),
		markCommitAgain:   waitStated(stated.MarkCommitAgainMs, timing.MarkCommitAgain),
		handing:           newHanding(),
		stalls:            kept.NewStream[*api.HeldJobStall](timing.ErrorsKeptForFirstReaderCount),
		over:              make(chan struct{}),
		happenings:        kept.NewQueue[func()](),
		stopping:          make(chan struct{}),
		// What an earlier client missed of a job in hand is not known.
		missed: true,
	}
	c.life, c.end = context.WithCancel(l.life)
	c.stopped, c.stop = context.WithCancel(context.Background())
	return c
}

// waitStated is the wait ms states, or otherwise when it states none.
func waitStated(ms *int, otherwise time.Duration) time.Duration {
	if ms == nil {
		return otherwise
	}
	return time.Duration(*ms) * time.Millisecond
}

// All is the claims as they are ranged over: each job the worker comes to
// hold, or, as its error, an *api.ClaimRefusal: a claim, or a list of its
// client's workers, that was refused. Ranging it the first time begins
// claiming; the sequence ends when the claims do. While nobody reads, the
// latest errorsKeptForFirstReaderCount
// (protocol/specs/src/client/timing.json) of the refusals are kept. A transport
// whose stream does not name JobClaimChannels cannot carry a worker's claims:
// they are refused as unsubscribed, and end.
//
// The loop's body has the job until it is done with it. A body that goes on to
// the next with its job not ended has let go of it, and so has one that panics:
// the job is ended as failed, of no class, and its budget says whether it is
// tried again. A loop left by a break or a return leaves its job to its code,
// which ends it, or has Close give it back.
func (c *Claims) All() iter.Seq2[HeldJob, error] {
	return func(yield func(HeldJob, error) bool) {
		c.begin.Do(c.start)
		for {
			next, ok := c.handing.next()
			if !ok {
				return
			}
			if next.refusal != nil {
				if !yield(nil, next.refusal) {
					return
				}
				continue
			}
			// One its worker gave back meanwhile is nobody's.
			if !next.job.Settled() && !handTo(yield, next.job) {
				return
			}
		}
	}
}

// handTo hands job to a loop's body, and is whether the loop goes on.
func handTo(yield func(HeldJob, error) bool, job HeldJob) (goesOn bool) {
	left := false
	defer func() {
		if !left {
			job.held().letGoOf()
		}
	}()
	goesOn = yield(job, nil)
	left = !goesOn
	return goesOn
}

// Vitals is what this worker can say of itself (WORKER-CONTRACT V1), each
// stamp nil until it has happened.
//
// LastQueuedEventAt is when a job that waits was last heard of, whether it is
// one the worker takes or not, or an announcement was refused by its
// transport. On an idle stack with an empty queue it stands still by design,
// so a still stamp alone is not a fault of the stream. LastActivityAt (a claim,
// a progress report, a checkpoint, a commit, an end) is the liveness of the
// work: a job stuck partway stops advancing it, and that is what the stall rule
// reads. LastFinishedAt is when an end was last answered, whatever its outcome:
// a worker that fails and moves on is alive.
func (c *Claims) Vitals() api.WorkerVitals { return c.worker.vitals() }

// Stalled is each held job that has shown no activity for longer than the
// claims' HeldJobStallMs, reported once (WORKER-CONTRACT V2); what its host
// does then is the host's. Its first reader is given the latest
// errorsKeptForFirstReaderCount (protocol/specs/src/client/timing.json)
// reported since the claims were made, the oldest dropped beyond them, in
// order, and every later one what is reported from then on; reporting never
// waits for a reader. It ends when the claims end, and a reader who comes
// after that, the first among them, is given nothing.
func (c *Claims) Stalled() iter.Seq[*api.HeldJobStall] { return c.stalls.Reported(nil) }

// Close takes no more jobs, and lets go of the one in hand. The client says so
// to the queue, and gives back what the answer shows the worker to hold. An end
// that is being said is waited for instead. A commit that waits for the record
// is not: it fails, as bus.closed. Close returns once each has been answered,
// or has waited as long as a claim does. Closing twice is closing once.
func (c *Claims) Close() {
	// Claiming that never began never will.
	c.begin.Do(func() { c.finish() })
	c.happened(c.takeNoMore)
	<-c.over
}

// ── The loop ────────────────────────────────────────────────────────────

// start begins the claiming.
func (c *Claims) start() {
	var unnamed []string
	for _, channel := range JobClaimChannels {
		if !c.links.transport.IsSubscribed(channel) {
			unnamed = append(unnamed, string(channel))
		}
	}
	// Read as the stream delivers them, and not as this SDK types them, in one
	// order: the comparison of an announcement with a filter knows no field by
	// name, so a job this SDK cannot type still wakes a worker that takes it.
	var frames iter.Seq2[Frame, error]
	var err error
	if len(unnamed) == 0 {
		frames, err = c.links.transport.Frames(c.life, bus.JobClaim.Result().Channel(), bus.JobAnnounce.Channel())
	}
	if len(unnamed) > 0 || err != nil {
		// A worker on such a stream would never be answered, woken or told of a
		// stop, with nothing to show for it.
		c.handing.hand(handed{refusal: &api.ClaimRefusal{
			Code: new(api.BusRequestErrorCodeUnsubscribed),
			Message: fmt.Sprintf("This transport's stream does not name %s: a worker on it would never be answered, woken or told of a stop. Give the transport JobClaimChannels.",
				strings.Join(unnamed, ", ")),
		}})
		c.finish()
		return
	}
	if before := c.worker.attach(c); before != nil {
		before.happened(before.displace)
	}
	go c.hear(frames)
	go c.run()
	c.roster.join(c)
}

// happened has what happened handled, after all that happened before it, and
// then begins what the claims' state asks for. After their end it is nothing.
func (c *Claims) happened(what func()) { c.happenings.Push(what) }

// run handles what happens, until the claims are over.
func (c *Claims) run() {
	c.stallCheck = time.AfterFunc(c.heldJobStallCheck, func() { c.happened(c.lookForStall) })
	for !c.finished {
		what, _ := c.happenings.Next(nil)
		what()
		c.turn()
	}
	c.finish()
}

// turn begins what the state asks for: the end of the attempt in hand said,
// the job's status asked for, or a claim made; and says so once the worker
// takes no more and has nothing left to say here.
func (c *Claims) turn() {
	if c.finished {
		return
	}
	held := c.worker.inHand()
	switch {
	case held == nil:
		if !c.takesNoMore && c.isListed && c.wants && c.claiming == nil {
			c.claim()
		}
	case held.settled():
		c.askNoMore()
		if end := held.said(); end != nil && c.known && !c.unanswered && !c.saying {
			c.say(held, end)
		}
	case c.isListed && c.missed && c.inquiry == nil:
		c.inquire(held)
	}
	if c.takesNoMore && c.lastList == nil && c.givingBack == 0 {
		// An attempt that could not be ended as it stopped is the worker's still.
		c.finished = c.worker.inHand() == nil || !c.saying
	}
}

// ── What its client tells it ────────────────────────────────────────────

// dropped is the stream, dropped: the list is to be said again before the
// worker claims.
func (c *Claims) dropped() { c.isListed, c.missed = false, true }

// listed is the client's list, answered.
func (c *Claims) listed() { c.known, c.isListed, c.wants = true, true, true }

// notListed is the client's list, not taken.
func (c *Claims) notListed(refusal *api.ClaimRefusal) {
	if !c.takesNoMore {
		c.handing.hand(handed{refusal: refusal})
	}
}

// closed is the client, closed, or its stream, ended.
func (c *Claims) closed() { c.finished = true }

// displace is the worker, given to another client.
func (c *Claims) displace() { c.finished, c.displaced = true, true }

// ── A claim ─────────────────────────────────────────────────────────────

// claim asks once. A claim names its worker, never a job, and is made in no
// trace. A reply that does not read as a claimed job is refused and never run
// (WORKER-CONTRACT C9): one that lacks a member its schema requires, a job id,
// an attempt or parameters among them, as it is decoded.
func (c *Claims) claim() {
	ctx, cancel := context.WithCancel(c.life)
	claiming := &underWay{cancel}
	c.claiming, c.wants = claiming, false
	stopTimer(&c.claimAgain)
	c.firstSince, c.unknown = c.unknown, false
	c.arrived = map[string][]announced{}
	go func() {
		defer cancel()
		answer, err := claimed(ctx, c.links, c.worker.id, c.jobClaimTimeout)
		var failure RequestFailure
		var abandoned bool
		if err != nil {
			failure, abandoned = requestFailed(ctx, err)
		}
		c.happened(func() {
			if c.claiming != claiming {
				return
			}
			c.claiming = nil
			switch {
			case err == nil:
				c.claimed(answer)
			case !abandoned:
				c.notClaimed(failure)
			}
		})
	}()
}

// claimed is a claim by the worker's id, as far as the frame that answers it on
// its result channel: its payload, and the trace it arrived in.
func claimed(ctx context.Context, l *links, worker api.JobWorkerId, within time.Duration) (api.Delivered[api.JobClaimedResult], error) {
	object, unwritten := payloadOf(api.JobClaimCommand{Worker: worker})
	if unwritten != nil {
		return api.Delivered[api.JobClaimedResult]{}, unwritten
	}
	reply, err := result(ctx, l.transport, bus.JobClaim.Request().Channel(), bus.JobClaim.Replies(), object, within, nil)
	if err != nil {
		return api.Delivered[api.JobClaimedResult]{}, err
	}
	answer, refusal := delivered[api.JobClaimedResult](reply)
	if refusal != nil {
		return api.Delivered[api.JobClaimedResult]{}, transportErrorWithoutResponse(refusal.Error(), api.TransportErrorCodeError)
	}
	return answer, nil
}

func (c *Claims) claimed(answer api.Delivered[api.JobClaimedResult]) {
	held, job, err := c.worker.handedOver(answer.Payload.Response, answer.Trace)
	if err != nil {
		c.handing.hand(handed{refusal: &api.ClaimRefusal{Message: err.Error()}})
		return
	}
	// What was said of the job while the stream was down is not known.
	c.missed = !c.isListed
	c.worker.hold(held)
	for _, since := range c.arrived[held.record.JobId.String()] {
		c.follow(held, since)
	}
	c.arrived = nil
	if job != nil {
		c.handing.hand(handed{job: job})
	}
}

func (c *Claims) notClaimed(failure RequestFailure) {
	switch {
	case isCode(failure, api.BusRequestErrorCodeNonePending):
		return
	case isCode(failure, api.BusRequestErrorCodeNotRegistered) && !c.firstSince:
		c.unknown, c.isListed = true, false
		c.roster.ask()
		return
	case follows(failure):
		c.after(&c.claimAgain, func() { c.wants = true })
	}
	c.handing.hand(handed{refusal: claimRefusalOf(failure)})
}

// after has what done after the client's JobAskAgain, by the timer kept in
// timer, unless that is stopped first.
func (c *Claims) after(timer **time.Timer, what func()) {
	stopTimer(timer)
	var due *time.Timer
	due = time.AfterFunc(c.links.timing.JobAskAgain, func() {
		c.happened(func() {
			if *timer == due {
				*timer = nil
				what()
			}
		})
	})
	*timer = due
}

func stopTimer(timer **time.Timer) {
	if *timer != nil {
		(*timer).Stop()
		*timer = nil
	}
}

// ── The attempt in hand ─────────────────────────────────────────────────

// say has end said, that of the attempt held.
func (c *Claims) say(held *holding, end *jobEnd) {
	c.saying = true
	go func() {
		came, answered := end.say(c.life, c.links, endWaits{answer: c.jobClaimTimeout, again: c.links.timing.JobAskAgain}, c.stopping)
		c.happened(func() {
			c.saying = false
			if !answered {
				c.unanswered = true
				return
			}
			c.worker.finished(end.completes && came.refused == nil && came.reply.Accepted)
			held.answered(came)
			c.wants = true
		})
	}()
}

// inquire asks how the job held stands, in its trace, as every message of the
// job is (WORKER-CONTRACT T1).
func (c *Claims) inquire(held *holding) {
	ctx, cancel := context.WithCancel(Continuing(c.life, &held.trace))
	inquiry := &underWay{cancel}
	c.inquiry, c.missed = inquiry, false
	stopTimer(&c.askAgain)
	go func() {
		defer cancel()
		answer, err := Request(ctx, c.links.wire, bus.JobStatusRequested, api.JobStatusRequest{JobId: held.record.JobId})
		var failure RequestFailure
		var abandoned bool
		if err != nil {
			failure, abandoned = requestFailed(ctx, err)
		}
		c.happened(func() {
			if c.inquiry != inquiry {
				return
			}
			c.inquiry = nil
			switch {
			case err == nil:
				held.stands(answer.Response)
			case abandoned:
			case isCode(failure, api.BusRequestErrorCodeNotFound):
				held.signal()
			case follows(failure):
				c.after(&c.askAgain, func() { c.missed = true })
			}
		})
	}()
}

// askNoMore asks nothing more of a job that was ended.
func (c *Claims) askNoMore() {
	stopTimer(&c.askAgain)
	if c.inquiry != nil {
		c.inquiry.cancel()
		c.inquiry = nil
	}
}

func (c *Claims) lookForStall() {
	c.stallCheck.Reset(c.heldJobStallCheck)
	if stall := c.worker.stalled(c.heldJobStall); stall != nil {
		c.stalls.Report(stall)
	}
}

// ── What is announced ───────────────────────────────────────────────────

// hear reads the replies that hand jobs over, and the announcements, as the
// transport delivers them. It ends with the transport, and the claims with it:
// nothing more can be claimed.
func (c *Claims) hear(frames iter.Seq2[Frame, error]) {
	for frame, refused := range frames {
		if frame.Channel == bus.JobAnnounce.Channel() {
			c.happened(func() { c.announced(announced{frame, refused != nil}) })
		} else if refused == nil {
			c.happened(func() { c.arrives(frame) })
		}
	}
	c.happened(c.closed)
}

// arrives is a reply that hands a job over. Every worker's reach a stream that
// names their channel, and a job is claimed by one.
func (c *Claims) arrives(frame Frame) {
	if c.claiming == nil {
		return
	}
	var reply struct {
		Response struct {
			Job struct {
				Metadata struct {
					ID string `json:"id"`
				} `json:"metadata"`
			} `json:"job"`
		} `json:"response"`
	}
	// One that names no job is refused where the claim's answer is read.
	if json.Unmarshal(frame.Payload, &reply) == nil {
		c.arrived[reply.Response.Job.Metadata.ID] = nil
	}
}

// announced is an announcement. It wakes an idle worker when it is of a job
// that waits and that the worker takes, or of one it is said to hold and does
// not. One that was refused was received all the same, and may have been of any
// job.
func (c *Claims) announced(said announced) {
	var payload struct {
		JobID any `json:"jobId"`
		Job   any `json:"job"`
	}
	if !said.refused {
		_ = json.Unmarshal(said.frame.Payload, &payload)
	}
	job, _ := payload.Job.(map[string]any)
	waits := job["status"] == string(api.JobPendingStatusPending)
	if waits || said.refused {
		c.worker.queued()
	}
	if held := c.worker.inHand(); held != nil {
		if said.refused || payload.JobID == held.record.JobId.String() {
			c.follow(held, said)
		}
		return
	}
	for id, since := range c.arrived {
		if said.refused || payload.JobID == id {
			c.arrived[id] = append(since, said)
		}
	}
	switch {
	case said.refused:
		c.wants = true
	case waits:
		metadata, _ := job["metadata"].(map[string]any)
		if c.worker.takes(map[string]any{"jobType": metadata["type"], "params": job["params"]}) {
			c.wants = true
		}
	case job["status"] == string(api.JobRunningStatusRunning) && job["worker"] == string(c.worker.id):
		// The answer to its claim was lost.
		c.wants = true
	}
}

// follow is what an announcement of the job held says of it, or one that was
// refused, which may have been of it.
func (c *Claims) follow(held *holding, said announced) {
	if held.settled() {
		return
	}
	if said.refused {
		c.missed = true
		return
	}
	read, refusal := delivered[api.JobAnnouncement](said.frame)
	switch {
	case refusal != nil:
		c.missed = true
	case read.Payload.Job == nil:
		held.signal()
	default:
		held.stands(*read.Payload.Job)
	}
}

// ── Its end ─────────────────────────────────────────────────────────────

// takeNoMore is the worker, told to stop. Its client says so, and what the
// answer shows the worker to hold is let go of.
func (c *Claims) takeNoMore() {
	if c.takesNoMore {
		return
	}
	c.takesNoMore = true
	// What the claim in flight is given, the list's answer shows.
	stopTimer(&c.claimAgain)
	if c.claiming != nil {
		c.claiming.cancel()
		c.claiming = nil
	}
	close(c.stopping)
	c.unread = c.handing.unread()
	last := &lastList{inHand: c.worker.inHand()}
	last.unheld = time.AfterFunc(c.jobClaimTimeout, func() {
		c.happened(func() {
			if c.lastList == last {
				c.lastListed(nil, false)
			}
		})
	})
	c.lastList = last
	c.roster.stop(c)
}

// lastListed is what the account's workers hold, once this one takes no more:
// what the client's last list was answered with, or false where it was not.
func (c *Claims) lastListed(shown []api.JobHeld, answered bool) {
	if c.lastList == nil {
		return
	}
	inHand := c.lastList.inHand
	c.lastList.unheld.Stop()
	c.lastList = nil
	if answered {
		c.known = true
	} else {
		c.unanswered = true
	}
	for _, job := range shown {
		switch {
		case job.Worker != c.worker.id:
		case inHand != nil && inHand.isOf(job.JobId, job.Attempt):
			inHand.release()
		default:
			c.giveBack(job)
		}
	}
	// Not given back, it is the worker's still, and its end is owed.
	c.unread.giveBack()
}

// giveBack gives back an attempt nobody here has the job of. It is said once.
func (c *Claims) giveBack(job api.JobHeld) {
	end, err := endOf(api.ReleasedJobSettleCommand{JobId: job.JobId, Attempt: job.Attempt}, ofItsOwn())
	if err != nil {
		// Texts and a number, which always encode.
		panic(err)
	}
	c.givingBack++
	go func() {
		end.say(c.life, c.links, endWaits{answer: c.jobClaimTimeout}, c.stopping)
		c.happened(func() { c.givingBack-- })
	}()
}

// finish ends the claims: the worker stopped, or was given to another client,
// or its client closed.
func (c *Claims) finish() {
	c.happenings.Close()
	stopTimer(&c.stallCheck)
	stopTimer(&c.claimAgain)
	stopTimer(&c.askAgain)
	if c.lastList != nil {
		c.lastList.unheld.Stop()
	}
	if !c.displaced {
		c.stop()
		c.worker.detach(c)
	}
	c.end()
	c.roster.leave(c, c.displaced)
	// Nobody has a job that was not read. It is given back, by the next client
	// the worker is given to where this one says nothing more.
	c.unread.giveBack()
	c.handing.unread().giveBack()
	c.stalls.Close()
	c.handing.end()
	close(c.over)
}
