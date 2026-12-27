package state

// The job a unit delegated last, as state: whether it is under way, the job as
// it stands and then as it ended, and why it ended without completing.
//
// The job is held from the queue's answer to its creation, and stays once it
// has ended, until it is dismissed or the next is asked for. A job asked for
// before the last goes on, and is shown no more.

import (
	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// delegated is what a unit shows of the job it delegated last. T is what the
// unit says of the job that is under way, whose zero value is none. The unit's
// mu is held while what is shown changes.
type delegated[T comparable] struct {
	underWay *xynolog.Variable[T]
	job      *xynolog.Variable[*api.Job]
	failure  *xynolog.Variable[xynolog.DelegationFailure]
	// last is the job asked for last: the one shown.
	last *xynolog.Delegation
}

func newDelegated[T comparable]() delegated[T] {
	var none T
	return delegated[T]{
		underWay: xynolog.NewVariable(none),
		job:      xynolog.NewVariable[*api.Job](nil),
		failure:  xynolog.NewVariable[xynolog.DelegationFailure](nil),
	}
}

// show shows the job asked for from now on, as underWay until it ends. Called
// with unit's mu held.
func (d *delegated[T]) show(unit *life, underWay T, asked *xynolog.Delegation) {
	d.last = asked
	d.dismiss()
	d.underWay.Set(underWay)
	go func() {
		for job, failure := range asked.Events(unit.alive) {
			d.whileLast(unit, asked, func() {
				if failure != nil {
					d.failure.Set(failure)
				} else {
					d.job.Set(&job)
				}
			})
		}
		d.whileLast(unit, asked, func() {
			var none T
			d.underWay.Set(none)
		})
	}()
}

// refuse shows failure in place of a job that cannot be asked for. Called with
// the unit's mu held.
func (d *delegated[T]) refuse(failure xynolog.DelegationFailure) {
	var none T
	d.last = nil
	d.underWay.Set(none)
	d.job.Set(nil)
	d.failure.Set(failure)
}

// whileLast makes change, unless another job was asked for since asked, or the
// unit is closed.
func (d *delegated[T]) whileLast(unit *life, asked *xynolog.Delegation, change func()) {
	unit.mu.Lock()
	defer unit.mu.Unlock()
	if !unit.closed && d.last == asked {
		change()
	}
}

// dismiss shows the job no more, nor why it ended. Called with the unit's mu
// held.
func (d *delegated[T]) dismiss() {
	d.job.Set(nil)
	d.failure.Set(nil)
}

// end says that nothing is under way here any more. The job is left as it was
// seen last. Called with the unit's mu held.
func (d *delegated[T]) end() {
	var none T
	d.underWay.Set(none)
	d.underWay.End()
	d.job.End()
	d.failure.End()
}
