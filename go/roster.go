package xynolog

// Which workers a client's program runs, said to the queue (WORKER-CONTRACT §
// Saying who works here).
//
// A client says one list, of every worker it was given, and its answer says
// what the account's workers hold. The list is the client's to say, and no
// worker says one of its own. One list is unanswered at a time, and whatever
// asks for another meanwhile has one more said, as things are by then.

import (
	"context"
	"iter"
	"slices"
	"sync"
	"time"

	"github.com/google/uuid"
	"go.opentelemetry.io/otel/trace"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

// endedUnsaid is the error of an attempt that an earlier run of the program
// left behind.
const endedUnsaid = "The program that was doing this job ended without saying how it went."

// roster is the workers a client was given. It does nothing until it is given
// one.
type roster struct {
	links *links
	// client is the client's own id, made with it.
	client string

	mu sync.Mutex
	// number is how many lists have been said.
	number  int
	members []*member
	// asked is whether a list is to be said, and saying the one that is
	// unanswered.
	asked    bool
	saying   *list
	askAgain *time.Timer
	// open is whether the stream is, read while a worker's claims are.
	open     bool
	watching context.CancelFunc
	// ending is how many attempts of an earlier run are being ended, and
	// leftBehind which they are; answered is whether the list they were on is
	// still to be told.
	ending     int
	leftBehind []api.JobHeld
	answered   bool
}

// member is a worker the client was given.
type member struct {
	worker   *Worker
	standing standing
	// claims is the worker's here, until they end.
	claims *Claims
	// stops is whether its claims wait for the next list's answer.
	stops bool
}

// standing is how a worker stands at a client that was given it.
type standing int

const (
	// takesJobs is a worker that takes jobs.
	takesJobs standing = iota
	// takesNone is one that was told to stop, and is listed as one that takes
	// no job.
	takesNone
	// elsewhere is one that was given to another client, which lists it.
	elsewhere
)

// list is a list as it was said.
type list struct {
	// takes is whether it lists a worker that takes jobs.
	takes bool
	// within is how long it waits for its answer.
	within time.Duration
	// stops is the claims that wait for its answer to end.
	stops []*Claims
}

func newRoster(l *links) *roster {
	return &roster{links: l, client: uuid.NewString()}
}

// ask has a list said, or one more when one is unanswered.
func (r *roster) ask() {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.asked = true
	r.turn()
}

// join says that c's worker takes jobs here. c is told what becomes of each
// list from then on.
func (r *roster) join(c *Claims) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.members = slices.DeleteFunc(r.members, func(m *member) bool { return m.worker == c.worker })
	r.members = append(r.members, &member{worker: c.worker, claims: c})
	r.asked = true
	if r.watching == nil {
		r.watch()
	}
	r.turn()
}

// stop says that the worker of c takes no more jobs: a list says so at once. c
// is told what the account's workers hold by its answer (lastListed).
func (r *roster) stop(c *Claims) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if m := r.memberOf(c); m != nil {
		m.standing, m.stops = takesNone, true
		r.asked = true
	}
	r.turn()
}

// leave says that c has ended: it is told nothing more. A worker that went to
// another client is on this one's list no more, of which nothing is said.
func (r *roster) leave(c *Claims, displaced bool) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if m := r.memberOf(c); m != nil {
		if displaced {
			m.standing = elsewhere
		}
		m.claims, m.stops = nil, false
	}
	r.turn()
}

func (r *roster) memberOf(c *Claims) *member {
	at := slices.IndexFunc(r.members, func(m *member) bool { return m.claims == c })
	if at < 0 {
		return nil
	}
	return r.members[at]
}

// The rest is called with r.mu held.

// watch reads the stream's state until no worker's claims are left. Each
// change of it takes back what was listed, and has the list said again once the
// stream is open.
func (r *roster) watch() {
	watching, stop := context.WithCancel(r.links.life)
	next, leave := iter.Pull(r.links.transport.State().Changes(watching))
	state, _ := next()
	r.open = state == api.ConnectionStateOpen
	r.watching = stop
	if state == api.ConnectionStateClosed {
		r.close()
	}
	go func() {
		defer leave()
		for state, more := next(); more; state, more = next() {
			r.changed(watching, state)
		}
		r.mu.Lock()
		defer r.mu.Unlock()
		if r.links.life.Err() != nil {
			r.close()
		}
	}()
}

// changed is state as the stream's, for as long as it is watched. It takes
// r.mu itself.
func (r *roster) changed(watching context.Context, state api.ConnectionState) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if watching.Err() != nil {
		return
	}
	if state == api.ConnectionStateClosed {
		r.close()
		return
	}
	r.open = state == api.ConnectionStateOpen
	r.answered = false
	r.tell((*Claims).dropped)
	r.asked = true
	r.turn()
}

// turn says a list, or tells of the last one, as things ask for it.
func (r *roster) turn() {
	if r.answered && r.ending == 0 {
		r.answered, r.leftBehind = false, nil
		// One that comes after it is as things are by then, and is told when it
		// is answered.
		if !r.asked {
			r.tell((*Claims).listed)
		}
	}
	if r.saying == nil {
		r.say()
	}
	if r.saying == nil && r.ending == 0 && r.watching != nil && !r.isRead() {
		r.watching()
		r.watching = nil
	}
}

// isRead is whether a worker's claims are left to say a list for.
func (r *roster) isRead() bool {
	return slices.ContainsFunc(r.members, func(m *member) bool { return m.claims != nil })
}

// tell tells each worker's claims.
func (r *roster) tell(told func(*Claims)) {
	for _, m := range r.members {
		if c := m.claims; c != nil {
			c.happened(func() { told(c) })
		}
	}
}

// say says the list, if one is asked for. It waits for the stream to be open,
// unless a worker is stopping: that is said at once, or not at all.
func (r *roster) say() {
	stopping := slices.ContainsFunc(r.members, func(m *member) bool { return m.stops })
	if !r.asked || !r.open && !stopping {
		return
	}
	r.asked = false
	if !r.isRead() {
		return
	}
	said := &list{}
	workers := []api.JobWorker{}
	for _, m := range r.members {
		if m.standing != elsewhere {
			workers = append(workers, m.worker.listed(m.standing == takesJobs))
			said.takes = said.takes || m.standing == takesJobs
		}
		if m.claims == nil {
			continue
		}
		said.within = max(said.within, m.claims.jobClaimTimeout)
		if m.stops {
			m.stops = false
			said.stops = append(said.stops, m.claims)
		}
	}
	if r.askAgain != nil {
		r.askAgain.Stop()
		r.askAgain = nil
	}
	r.answered = false
	r.number++
	r.saying = said
	command := api.JobRegisterWorkersCommand{Client: r.client, Number: r.number, Workers: workers}
	go func() {
		held, err := r.sayOnce(command, said.within)
		r.mu.Lock()
		defer r.mu.Unlock()
		r.saying = nil
		if err == nil {
			r.answeredWith(said, held)
		} else if failure, abandoned := requestFailed(r.links.life, err); !abandoned {
			r.refused(said, failure)
		}
		r.turn()
	}()
}

func (r *roster) sayOnce(command api.JobRegisterWorkersCommand, within time.Duration) ([]api.JobHeld, error) {
	object, unwritten := payloadOf(command)
	if unwritten != nil {
		return nil, unwritten
	}
	answer, err := requestWithin(r.links.life, r.links.transport, bus.JobRegisterWorkers, object, within, nil)
	return answer.Response.Held, err
}

// answeredWith is what the account's workers hold, as the answer to said has
// it. Each attempt of a worker the client was never given is one that an
// earlier run of its program left behind, and is ended before any worker is
// told that it is listed.
func (r *roster) answeredWith(said *list, held []api.JobHeld) {
	for _, c := range said.stops {
		c.happened(func() { c.lastListed(held, true) })
	}
	for _, left := range held {
		given := slices.ContainsFunc(r.members, func(m *member) bool { return m.worker.id == left.Worker })
		if given || slices.Contains(r.leftBehind, left) {
			continue
		}
		r.leftBehind = append(r.leftBehind, left)
		r.ending++
		go func() {
			r.endLeftBehind(left, said.within)
			r.mu.Lock()
			defer r.mu.Unlock()
			r.ending--
			r.turn()
		}()
	}
	r.answered = r.open
}

// endLeftBehind ends an attempt an earlier run of the program left behind. How
// that is answered is nobody's to act on: the attempt is over, or the next list
// shows it again.
func (r *roster) endLeftBehind(left api.JobHeld, within time.Duration) {
	end, err := endOf(api.FailedJobSettleCommand{
		JobId: left.JobId, Attempt: left.Attempt, Error: jobError(endedUnsaid), FailureClass: new(api.FailureClassTransient),
	}, ofItsOwn())
	if err != nil {
		// Texts and a number, which always encode.
		panic(err)
	}
	end.say(r.links.life, r.links, endWaits{answer: within, again: r.links.timing.JobAskAgain}, nil)
}

// ofItsOwn is a span of a trace begun here, for what is said of a job whose
// own trace is not known.
func ofItsOwn() trace.SpanContext {
	begun := freshTrace()
	return trace.SpanContextFromContext(Continuing(context.Background(), &begun))
}

// refused is why said was not taken. Each worker's claims report it as a
// refusal. A list said for a stop alone is said once, and nobody is told of its
// failure.
func (r *roster) refused(said *list, failure RequestFailure) {
	for _, c := range said.stops {
		c.happened(func() { c.lastListed(nil, false) })
	}
	// The client closes, which its claims see for themselves.
	if !said.takes || isCode(failure, api.BusRequestErrorCodeClosed) {
		return
	}
	if follows(failure) {
		var again *time.Timer
		again = time.AfterFunc(r.links.timing.JobAskAgain, func() {
			r.mu.Lock()
			defer r.mu.Unlock()
			if r.askAgain == again {
				r.askAgain = nil
				r.asked = true
				r.turn()
			}
		})
		r.askAgain = again
	}
	r.tell(func(c *Claims) { c.notListed(claimRefusalOf(failure)) })
}

// close says that the client's stream has ended, and with it each worker's
// claims.
func (r *roster) close() {
	if r.askAgain != nil {
		r.askAgain.Stop()
		r.askAgain = nil
	}
	r.asked, r.answered = false, false
	for _, m := range r.members {
		if c := m.claims; c != nil {
			m.claims, m.stops = nil, false
			c.happened(c.closed)
		}
	}
	r.turn()
}
