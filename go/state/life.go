package state

import (
	"context"
	"iter"
	"sync"

	xynolog "github.com/xynolog/sdk/go"
)

// life is a unit's: whether it is closed, and the context its work runs
// under, done once it is. mu is held while the unit changes what it holds,
// so a change of several states, and a test of one before it is changed,
// are one step.
type life struct {
	mu     sync.Mutex
	closed bool
	alive  context.Context
	end    context.CancelFunc
}

func newLife() life {
	alive, end := context.WithCancel(context.Background())
	return life{alive: alive, end: end}
}

// close marks the unit closed and stops its work, and reports whether it was
// open. Called with mu held.
func (l *life) close() bool {
	if l.closed {
		return false
	}
	l.closed = true
	l.end()
	return true
}

// listen hands heard each frame of frames, and each refusal given in a
// frame's place, in order, on a goroutine of its own, until the unit is
// closed. heard is called with mu held, and not once
// the unit is closed.
func (l *life) listen(frames iter.Seq2[xynolog.Frame, error], heard func(xynolog.Frame, error)) {
	go func() {
		for frame, refused := range frames {
			l.mu.Lock()
			if l.closed {
				l.mu.Unlock()
				return
			}
			heard(frame, refused)
			l.mu.Unlock()
		}
	}()
}
