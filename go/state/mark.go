package state

// Marking, as one resource's state: the annotation being composed, and the
// delegated job that is running.
//
// The pending annotation. A selection (Mark.Request) becomes the annotation
// pending. Submitting it (Mark.Submit) creates it, and it stops being pending
// when the knowledge base says it is recorded; a creation that fails leaves
// it pending and says mark:create-error on the client's own bus.
// CancelPending drops it.
//
// A request and a submission are signals on the client's own bus that name
// the resource they are for, and a unit acts only on its own. A delegation, a
// cancel and a dismissal are asked of the unit itself. So several units over
// one client, one per open resource, do not answer for each other.
//
// The delegated job. RequestDelegate asks for one: the mark job of the
// parameters it is given, for this unit's resource. The motivation those
// parameters state is held until the job ends. The job is held as the queue
// has it, from its creation, and stays once it has ended, until it is dismissed
// (DismissJob) or the next is asked for. Why it ended without completing is
// held with it.

import (
	"fmt"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

// MarkStateUnit marks one resource: see the file's documentation. A state
// holding none is nil, or the zero value of a motivation.
type MarkStateUnit struct {
	client     *xynolog.Client
	resourceID api.ResourceId
	life

	pending   *xynolog.Variable[*api.PendingAnnotation]
	delegated delegated[api.Motivation]
}

var _ xynolog.StateUnit = (*MarkStateUnit)(nil)

// NewMarkStateUnit is a unit marking resourceID over client. It hears the
// client's own bus from now on.
func NewMarkStateUnit(client *xynolog.Client, resourceID api.ResourceId) *MarkStateUnit {
	u := &MarkStateUnit{
		client:     client,
		resourceID: resourceID,
		life:       newLife(),
		pending:    xynolog.NewVariable[*api.PendingAnnotation](nil),
		delegated:  newDelegated[api.Motivation](),
	}
	// One reader of every signal it hears, taken now, so what is said from here on is acted on in the order it was said.
	u.listen(client.Bus.FramesAmong(u.alive, bus.MarkRequested.Channel(), bus.MarkSubmit.Channel()), u.heard)
	return u
}

// PendingAnnotation is the annotation being composed, or nil. Its selector is
// what Mark.Submit takes.
func (u *MarkStateUnit) PendingAnnotation() xynolog.Watched[*api.PendingAnnotation] {
	return u.pending.Reading()
}

// DelegatingMotivation is the motivation of the delegated job that is under
// way, or none.
func (u *MarkStateUnit) DelegatingMotivation() xynolog.Watched[api.Motivation] {
	return u.delegated.underWay.Reading()
}

// Job is the job asked for last, as the queue has it and then as it ended. Nil
// before the queue has it, and once dismissed.
func (u *MarkStateUnit) Job() xynolog.Watched[*api.Job] { return u.delegated.job.Reading() }

// Failure is why the last job ended without completing: it failed or was
// cancelled, or it could be followed no further. Nil while one is under way,
// after one that completed, and once dismissed.
func (u *MarkStateUnit) Failure() xynolog.Watched[xynolog.DelegationFailure] {
	return u.delegated.failure.Reading()
}

// RequestDelegate delegates the annotating of this unit's resource, as the
// mark job of params, as Mark.Delegate does.
func (u *MarkStateUnit) RequestDelegate(params api.MarkJobParams, askedOf *api.UserId) {
	u.mu.Lock()
	defer u.mu.Unlock()
	if u.closed {
		return
	}
	stated, err := params.Discriminator()
	if err == nil {
		// The union refuses a motivation that is none of its members', and an absent one.
		_, err = params.Member()
	}
	if err != nil {
		// Parameters that state no motivation the union maps are no job's: none is delegated, and why is held.
		u.delegated.refuse(&xynolog.TransportError{Code: api.TransportErrorCodeError, Message: fmt.Sprintf("mark job parameters that state no motivation of theirs: %v", err)})
		return
	}
	u.delegated.show(&u.life, api.Motivation(stated), u.client.Mark.Delegate(u.resourceID, params, askedOf))
}

// CancelPending drops the annotation that is pending.
func (u *MarkStateUnit) CancelPending() {
	u.mu.Lock()
	defer u.mu.Unlock()
	if u.closed {
		return
	}
	u.pending.Set(nil)
}

// DismissJob shows the last job no more, nor why it ended.
func (u *MarkStateUnit) DismissJob() {
	u.mu.Lock()
	defer u.mu.Unlock()
	if !u.closed {
		u.delegated.dismiss()
	}
}

// heard acts on a signal of the client's own bus. A frame that is not its
// channel's, or was refused, is nobody's to act on.
func (u *MarkStateUnit) heard(frame xynolog.Frame, refused error) {
	switch frame.Channel {
	case bus.MarkRequested.Channel():
		request, err := xynolog.Heard(bus.MarkRequested, frame, refused)
		if err == nil && request.Payload.Source == u.resourceID {
			u.pending.Set(&api.PendingAnnotation{Selector: request.Payload.Selector, Motivation: request.Payload.Motivation})
		}
	case bus.MarkSubmit.Channel():
		submission, err := xynolog.Heard(bus.MarkSubmit, frame, refused)
		if err == nil && submission.Payload.Source == u.resourceID {
			go u.create(submission.Payload)
		}
	}
}

// create makes what was submitted. The annotation stops being pending here,
// when its own creation is recorded, and not on any creation's reply: a reply
// does not say which resource it was for, so another viewer's would drop this
// one's selection.
func (u *MarkStateUnit) create(submission api.MarkSubmitEvent) {
	selector := submission.Selector
	request := api.MarkAnnotationRequest{
		Motivation: submission.Motivation,
		Target:     api.AnnotationTarget{Source: u.resourceID, Selector: &selector},
		Body:       submission.Body,
	}
	// A submission says nothing of what it was made with.
	_, err := u.client.Mark.Annotation(u.alive, request, nil)
	u.mu.Lock()
	defer u.mu.Unlock()
	if u.closed {
		return
	}
	if err != nil {
		_ = xynolog.Publish(u.client.Bus, bus.MarkCreateError, api.ResourceErrorEvent{ResourceId: u.resourceID, Message: err.Error()}, api.Envelope{})
		return
	}
	u.pending.Set(nil)
}

// Close ends the unit: what it had running stops, the delegated job it was
// following is abandoned (the job goes on), and every state ends. Closing
// twice is closing once.
func (u *MarkStateUnit) Close() {
	u.mu.Lock()
	defer u.mu.Unlock()
	if !u.close() {
		return
	}
	u.pending.End()
	u.delegated.end()
}
