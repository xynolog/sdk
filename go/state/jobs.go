package state

// Every job of a knowledge base, or of one of its resources, as one state:
// every job the queue has, whoever asked for it, the open ones and each that
// ended, for as long as the queue keeps it.
//
// It rests on the queue's word alone (protocol/contract/JOBS.md § Following
// every job). It lists the jobs each time its client's stream opens, a page
// after another, and takes each change of a job as the dispatcher announces
// it. Of two copies of a job it holds the one of the higher revision, however
// each reached it. An announcement it cannot read may be of any job, so it
// lists them all again. A listing that fails is told as the state's Failure,
// and the jobs stay as they were last known; one that may yet succeed is begun
// again after the client's JobStatusPoll. It starts no job and cancels none.

import (
	"cmp"
	"encoding/json"
	"slices"
	"time"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/clienttiming"
)

// jobsPerPage is how many jobs each page is asked for.
const jobsPerPage = 200

// JobsStateUnit is every job of a knowledge base, or of one of its resources,
// as one state: see the file's documentation. Each state it shows is a new
// JobsState, read and not changed.
type JobsStateUnit struct {
	client     *xynolog.Client
	resourceID *api.ResourceId
	life

	state *xynolog.Variable[*api.JobsState]
	held  map[api.JobId]heldJob
	// listing is the listing under way, nil when none is: an answer to any
	// other is not read.
	listing *jobListing
	// waiting is the wait to list again, nil when none is.
	waiting *time.Timer
}

// jobListing is one listing: the jobs it has given, and those announced since
// it began.
type jobListing struct{ heardOf map[api.JobId]bool }

// heldJob is a job, and what each of Job's members states of it.
type heldJob struct {
	job   api.Job
	about aboutJob
}

type aboutJob struct {
	Metadata api.JobMetadata `json:"metadata"`
	Params   struct {
		ResourceId api.ResourceId `json:"resourceId"`
	} `json:"params"`
}

func read(job api.Job) (heldJob, error) {
	held := heldJob{job: job}
	raw, err := job.MarshalJSON()
	if err == nil {
		err = json.Unmarshal(raw, &held.about)
	}
	return held, err
}

var _ xynolog.StateUnit = (*JobsStateUnit)(nil)

// NewJobsStateUnit is a unit following every job of client's knowledge base,
// or, given a resourceID, the jobs of that resource.
func NewJobsStateUnit(client *xynolog.Client, resourceID *api.ResourceId) *JobsStateUnit {
	u := &JobsStateUnit{
		client:     client,
		resourceID: resourceID,
		life:       newLife(),
		state:      xynolog.NewVariable(&api.JobsState{Jobs: []api.Job{}}),
		held:       map[api.JobId]heldJob{},
	}
	announced := client.Job.Announce(u.alive)
	go func() {
		for one, refused := range announced {
			u.heard(one.Payload, refused)
		}
	}()
	go func() {
		// Each open given is an opening, though the state it opened from was
		// missed: a state given again has changed since.
		for state := range client.Transport.State().Changes(u.alive) {
			if state == api.ConnectionStateOpen {
				u.mu.Lock()
				u.list()
				u.mu.Unlock()
			}
		}
	}()
	return u
}

// State is the jobs, whether they have been listed yet, and why the last
// listing failed.
func (u *JobsStateUnit) State() xynolog.Watched[*api.JobsState] { return u.state.Reading() }

// heard takes one announcement, or lists again in place of one refused.
func (u *JobsStateUnit) heard(announced api.JobAnnouncement, refused error) {
	u.mu.Lock()
	defer u.mu.Unlock()
	if u.closed {
		return
	}
	var one heldJob
	if refused == nil && announced.Job != nil {
		one, refused = read(*announced.Job)
	}
	if refused != nil {
		u.list()
		return
	}
	if announced.Job != nil && u.resourceID != nil && one.about.Params.ResourceId != *u.resourceID {
		return
	}
	if u.listing != nil {
		u.listing.heardOf[announced.JobId] = true
	}
	if announced.Job != nil {
		if !u.take(one) {
			return
		}
	} else if _, held := u.held[announced.JobId]; held {
		delete(u.held, announced.JobId)
	} else {
		return
	}
	now := u.state.Value()
	u.show(now.IsListed, now.Failure)
}

// take holds a job unless the copy held is as late, and reports whether it
// did. Called with mu held.
func (u *JobsStateUnit) take(one heldJob) bool {
	metadata := one.about.Metadata
	if before, held := u.held[metadata.Id]; held && before.about.Metadata.Revision >= metadata.Revision {
		return false
	}
	u.held[metadata.Id] = one
	return true
}

// show shows the jobs held, oldest first and by id among equals: the queue's
// own order, which compares both as text. Called with mu held.
func (u *JobsStateUnit) show(isListed bool, failure error) {
	held := make([]heldJob, 0, len(u.held))
	for _, one := range u.held {
		held = append(held, one)
	}
	slices.SortFunc(held, func(a, b heldJob) int {
		return cmp.Or(
			cmp.Compare(a.about.Metadata.Created, b.about.Metadata.Created),
			cmp.Compare(a.about.Metadata.Id.String(), b.about.Metadata.Id.String()),
		)
	})
	jobs := make([]api.Job, len(held))
	for i, one := range held {
		jobs[i] = one.job
	}
	u.state.Set(&api.JobsState{Jobs: jobs, IsListed: isListed, Failure: failure})
}

// list begins a listing, in place of the one under way or the wait for one.
// Called with mu held.
func (u *JobsStateUnit) list() {
	u.giveUpListing()
	if u.closed {
		return
	}
	u.listing = &jobListing{heardOf: map[api.JobId]bool{}}
	go u.ask(u.listing, nil)
}

// giveUpListing gives up the listing under way, or the wait for one. Called
// with mu held.
func (u *JobsStateUnit) giveUpListing() {
	u.listing = nil
	if u.waiting != nil {
		u.waiting.Stop()
		u.waiting = nil
	}
}

// ask asks for the page of listing that begins after a place, or its first,
// and takes the answer, unless the listing has been given up since.
func (u *JobsStateUnit) ask(listing *jobListing, after *api.JobPosition) {
	page, err := u.client.Job.List(u.alive, api.JobListRequest{Limit: jobsPerPage, ResourceId: u.resourceID, After: after})
	u.mu.Lock()
	defer u.mu.Unlock()
	if u.closed || u.listing != listing {
		return
	}
	given := make([]heldJob, len(page.Jobs))
	for i, job := range page.Jobs {
		if err == nil {
			given[i], err = read(job)
		}
	}
	if err != nil {
		u.failed(err)
		return
	}
	for _, one := range given {
		id := one.about.Metadata.Id
		if _, held := u.held[id]; listing.heardOf[id] && !held {
			// The queue has let go of it since the page was read.
			continue
		}
		listing.heardOf[id] = true
		u.take(one)
	}
	if page.Next != nil {
		now := u.state.Value()
		u.show(now.IsListed, now.Failure)
		go u.ask(listing, page.Next)
		return
	}
	u.listing = nil
	for id := range u.held {
		if !listing.heardOf[id] {
			delete(u.held, id)
		}
	}
	u.show(true, nil)
}

// failed tells why the listing under way failed, and waits to list again when
// it may yet succeed. Called with mu held.
func (u *JobsStateUnit) failed(why error) {
	u.listing = nil
	u.show(u.state.Value().IsListed, why)
	failure, isRequests := why.(xynolog.RequestFailure)
	if !isRequests {
		return
	}
	code := failure.RequestFailureCode()
	if !xynolog.RetryRuleFollow.Retryable(xynolog.RetryFacts{Code: &code}) {
		return
	}
	var waiting *time.Timer
	waiting = time.AfterFunc(clienttiming.JobStatusPoll(u.client), func() {
		u.mu.Lock()
		defer u.mu.Unlock()
		// One that ran out as another listing began lists nothing.
		if u.waiting == waiting {
			u.list()
		}
	})
	u.waiting = waiting
}

// Close ends the unit: the listing under way is abandoned, and the state
// ends. Closing twice is closing once.
func (u *JobsStateUnit) Close() {
	u.mu.Lock()
	defer u.mu.Unlock()
	if !u.close() {
		return
	}
	u.giveUpListing()
	u.state.End()
}
