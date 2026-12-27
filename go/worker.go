package xynolog

// A worker, which is its program's and outlives a client: what it takes, the
// engine it does it with, and the job it has in hand.
//
// The job in hand is the worker's, and not its client's. A client can close
// while the worker's code is busy with the job, or before the end of its
// attempt is answered. The next client the worker is given to says that end,
// before the worker claims again.

import (
	"encoding/json"
	"fmt"
	"reflect"
	"slices"
	"sync"
	"time"

	"github.com/google/uuid"

	"github.com/xynolog/sdk/go/api"
)

// Worker is one of the things a program runs that take jobs: what it takes,
// and the engine it does them with. A program makes one for each of its loops
// when it starts, and gives it to Job.Claim of whatever client it has. So a
// client made after a new sign-in finds that the job in hand is its worker's,
// and says the end that is still to be said before it claims.
//
// It is given to one client at a time: given to another, it is taken from the
// first, whose claims end.
type Worker struct {
	id      api.JobWorkerId
	accepts []api.JobFilter
	engine  *api.Engine
	// filters is each of accepts as the wire carries it, which is what an
	// announcement is compared with.
	filters []any

	mu     sync.Mutex
	limits *api.InferenceLimits
	// at is the claims the worker is given to now: one client's.
	at *Claims
	// holding is the attempt in hand: one its code works on, or one whose end
	// is still to be said.
	holding *holding
	// Each by the clock a silence is measured on; zero until it happens.
	lastQueuedEventAt time.Time
	lastClaimAt       time.Time
	lastFinishedAt    time.Time
	lastActivityAt    time.Time
	heldSince         time.Time
	jobsCompleted     int
}

// NewWorker is a worker that takes the jobs accepts describes, with an id made
// here, which is never another's. engine is what it does them with, nil for
// one that uses none, and limits that engine's, nil while they are not known.
// A filter that is no filter's member, as the zero JobFilter is, is refused:
// NewWorker panics.
func NewWorker(accepts []api.JobFilter, engine *api.Engine, limits *api.InferenceLimits) *Worker {
	w := &Worker{
		id:      api.JobWorkerId(uuid.NewString()),
		accepts: slices.Clone(accepts),
		engine:  copied(engine),
		limits:  copied(limits),
	}
	for _, accepted := range w.accepts {
		encoded, err := accepted.MarshalJSON()
		var filter any
		if err == nil {
			err = json.Unmarshal(encoded, &filter)
		}
		if err != nil {
			panic(fmt.Errorf("a filter of a worker does not read: %w", err))
		}
		w.filters = append(w.filters, filter)
	}
	return w
}

// copied is a pointer to a copy of what value points at; nil for nil.
func copied[T any](value *T) *T {
	if value == nil {
		return nil
	}
	return new(*value)
}

// Id is the worker's id, by which it claims.
func (w *Worker) Id() api.JobWorkerId { return w.id }

// Accepts is the jobs it takes: each that matches any one of these.
func (w *Worker) Accepts() []api.JobFilter { return slices.Clone(w.accepts) }

// Engine is what it does them with; nil for one that uses none, as one that
// reads files for their text.
func (w *Worker) Engine() *api.Engine { return copied(w.engine) }

// Limits is its engine's limits; nil while they are not known.
func (w *Worker) Limits() *api.InferenceLimits {
	w.mu.Lock()
	defer w.mu.Unlock()
	return copied(w.limits)
}

// SetLimits says that its engine's limits are limits. The client it is given
// to says so to the queue.
func (w *Worker) SetLimits(limits api.InferenceLimits) {
	w.mu.Lock()
	changed := w.limits == nil || !reflect.DeepEqual(*w.limits, limits)
	w.limits = &limits
	at := w.at
	w.mu.Unlock()
	if changed && at != nil {
		at.roster.ask()
	}
}

// listed is the worker as its client lists it: with its id when it takes jobs,
// and without when it takes none.
func (w *Worker) listed(takes bool) api.JobWorker {
	listed := api.JobWorker{Accepts: w.accepts, Engine: w.engine, Limits: w.Limits()}
	if takes {
		listed.Id = &w.id
	}
	return listed
}

// takes is whether job, as the wire carries it, is one the worker takes.
func (w *Worker) takes(job any) bool {
	return slices.ContainsFunc(w.filters, func(filter any) bool { return JobMatchesFilter(filter, job) })
}

// attach gives the worker to c, and takes it from the claims that had it,
// which it returns.
func (w *Worker) attach(c *Claims) (before *Claims) {
	w.mu.Lock()
	defer w.mu.Unlock()
	before, w.at = w.at, c
	return before
}

// detach takes the worker from c, whose claims have ended. A call that waits
// for the answer to an end fails as bus.closed, and the end stays the worker's
// to say.
func (w *Worker) detach(c *Claims) {
	w.mu.Lock()
	if w.at != c {
		w.mu.Unlock()
		return
	}
	w.at = nil
	held := w.holding
	w.mu.Unlock()
	if held != nil {
		held.letGo()
	}
}

// claims is the claims the worker is given to now; nil for none.
func (w *Worker) claims() *Claims {
	w.mu.Lock()
	defer w.mu.Unlock()
	return w.at
}

// inHand is the attempt in hand; nil for none.
func (w *Worker) inHand() *holding {
	w.mu.Lock()
	defer w.mu.Unlock()
	return w.holding
}

// hold takes held as the attempt in hand.
func (w *Worker) hold(held *holding) {
	w.mu.Lock()
	defer w.mu.Unlock()
	now := time.Now()
	w.holding = held
	w.lastClaimAt, w.lastActivityAt, w.heldSince = now, now, now
}

// finished says that the end of the attempt in hand was answered: completed
// when that is how it ended.
func (w *Worker) finished(completed bool) {
	w.mu.Lock()
	defer w.mu.Unlock()
	now := time.Now()
	w.holding = nil
	w.heldSince = time.Time{}
	w.lastFinishedAt, w.lastActivityAt = now, now
	if completed {
		w.jobsCompleted++
	}
}

// active is the work showing it is alive.
func (w *Worker) active() {
	w.mu.Lock()
	defer w.mu.Unlock()
	w.lastActivityAt = time.Now()
}

// queued is a job that waits, heard of.
func (w *Worker) queued() {
	w.mu.Lock()
	defer w.mu.Unlock()
	w.lastQueuedEventAt = time.Now()
}

// stalled is the attempt in hand, when it has shown no activity for longer
// than threshold; nil otherwise. One is reported once. One whose end waits for
// its answer is never stalled.
func (w *Worker) stalled(threshold time.Duration) *api.HeldJobStall {
	w.mu.Lock()
	defer w.mu.Unlock()
	held := w.holding
	if held == nil || held.settled() {
		return nil
	}
	silentFor := time.Since(w.lastActivityAt)
	if silentFor <= threshold || held.stallReported {
		return nil
	}
	held.stallReported = true
	return &api.HeldJobStall{
		JobId: held.record.JobId, JobType: held.record.JobType,
		HeldSince: stamp(w.heldSince), LastActivityAt: stamp(w.lastActivityAt),
		SilentForMs: int(silentFor.Milliseconds()), ThresholdMs: int(threshold.Milliseconds()),
	}
}

func (w *Worker) vitals() api.WorkerVitals {
	w.mu.Lock()
	defer w.mu.Unlock()
	vitals := api.WorkerVitals{
		LastQueuedEventAt: stampedAt(w.lastQueuedEventAt),
		LastClaimAt:       stampedAt(w.lastClaimAt),
		LastFinishedAt:    stampedAt(w.lastFinishedAt),
		LastActivityAt:    stampedAt(w.lastActivityAt),
		JobsCompleted:     w.jobsCompleted,
	}
	if held := w.holding; held != nil {
		vitals.ActiveJob = &api.WorkerActiveJob{JobId: held.record.JobId, Type: held.record.JobType, Since: stamp(w.heldSince)}
	}
	return vitals
}

// stamp is at as the wire writes a time: RFC 3339, in UTC, to the
// millisecond.
func stamp(at time.Time) string { return at.UTC().Format("2006-01-02T15:04:05.000Z07:00") }

// stampedAt is at as the wire writes a time; nil for the zero time, which
// has not happened.
func stampedAt(at time.Time) *string {
	if at.IsZero() {
		return nil
	}
	return new(stamp(at))
}
