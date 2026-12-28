package state

// Generation, as state: whether a resource is being generated, the job, and
// why it ended without a result.
//
// A generation is under way from when it is asked for to when its job ends, a
// wait to be tried again among it. The job is held as the queue has it, from
// its creation, and stays once it has ended, until it is dismissed (DismissJob)
// or the next is asked for: what it made is in the job that is complete, and
// how far it came in the one that is not. Why it ended without a result is held
// with it.

import (
	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// YieldStateUnit is generation, as state: see the file's documentation. A
// state holding none is nil.
type YieldStateUnit struct {
	client *xynolog.Client
	locale string
	life

	// Its underWay is whether a generation is.
	delegated delegated[bool]
}

var _ xynolog.StateUnit = (*YieldStateUnit)(nil)

// NewYieldStateUnit is a unit generating over client. locale is the language
// a generation is written in when its request states none: BCP 47.
func NewYieldStateUnit(client *xynolog.Client, locale string) *YieldStateUnit {
	return &YieldStateUnit{client: client, locale: locale, life: newLife(), delegated: newDelegated[bool]()}
}

// IsGenerating is whether a generation is under way.
func (u *YieldStateUnit) IsGenerating() xynolog.Watched[bool] {
	return u.delegated.underWay.Reading()
}

// Job is the job asked for last, as the queue has it and then as it ended. Nil
// before the queue has it, and once dismissed.
func (u *YieldStateUnit) Job() xynolog.Watched[*api.Job] { return u.delegated.job.Reading() }

// Failure is why the last job ended without a result: it failed or was
// cancelled, or it could be followed no further. Nil while one is under way,
// after one that completed, and once dismissed.
func (u *YieldStateUnit) Failure() xynolog.Watched[xynolog.DelegationFailure] {
	return u.delegated.failure.Reading()
}

// Generate generates a resource from a gathered context, as Yield.Delegate
// does, in this unit's locale when params states no language.
func (u *YieldStateUnit) Generate(params api.GenerationJobParams, askedOf *api.UserId) {
	u.mu.Lock()
	defer u.mu.Unlock()
	if u.closed {
		return
	}
	if params.Language == nil || *params.Language == "" {
		locale := u.locale
		params.Language = &locale
	}
	u.delegated.show(&u.life, true, u.client.Yield.Delegate(params, askedOf))
}

// DismissJob shows the last job no more, nor why it ended.
func (u *YieldStateUnit) DismissJob() {
	u.mu.Lock()
	defer u.mu.Unlock()
	if !u.closed {
		u.delegated.dismiss()
	}
}

// Close ends the unit: the job it was following is followed no more (the job
// goes on), and every state ends. Closing twice is closing once.
func (u *YieldStateUnit) Close() {
	u.mu.Lock()
	defer u.mu.Unlock()
	if u.close() {
		u.delegated.end()
	}
}
