package xynolog_test

// Following a job (protocol/contract/JOBS.md § Following a job), through the
// methods that delegate one: Mark.Delegate, Yield.Delegate and
// Yield.DelegateAnchoredText. And a client's end.

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"math"
	"slices"
	"testing"
	"testing/synctest"
	"time"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/xynologtest"
)

var (
	jobCreate   = bus.JobCreate.Request().Channel()
	jobStatus   = bus.JobStatusRequested.Request().Channel()
	jobAnnounce = bus.JobAnnounce.Channel()
)

// askedBy asked for the jobs followed, and anothers is who has them.
const (
	askedBy  = "did:web:kb.example.org:users:alice"
	anothers = "did:web:kb.example.org:users:bob"
)

func worldOver(t *testing.T, transport *xynologtest.FaultyTransport, timing xynolog.ClientTiming) (*xynolog.Client, *xynologtest.FaultyTransport) {
	t.Helper()
	made := xynologtest.NewTestClient(xynologtest.TestClientConfig{Transport: transport, Timing: timing})
	t.Cleanup(func() {
		made.Client.Close()
		transport.Close()
	})
	return made.Client, transport
}

func resourceOf(t *testing.T, text string) api.ResourceId {
	t.Helper()
	id, err := api.ParseResourceId(text)
	if err != nil {
		t.Fatal(err)
	}
	return id
}

// reopen is a drop of the stream that is over at once.
func reopen(fake *xynologtest.FaultyTransport) {
	fake.SetState(api.ConnectionStateReconnecting)
	fake.SetState(api.ConnectionStateOpen)
}

func requestsOn(transport *xynologtest.FaultyTransport, channel bus.Channel) []xynologtest.RequestLogEntry {
	var on []xynologtest.RequestLogEntry
	for _, request := range transport.RequestLog() {
		if request.Channel == channel {
			on = append(on, request)
		}
	}
	return on
}

// waitUntil waits, limit of the bubble's clock at most, for done.
func waitUntil(t *testing.T, what string, limit time.Duration, done func() bool) {
	t.Helper()
	synctest.Wait()
	for deadline := time.Now().Add(limit); !done(); synctest.Wait() {
		if time.Now().After(deadline) {
			t.Fatalf("%s did not happen within %s", what, limit)
		}
		time.Sleep(5 * time.Millisecond)
	}
}

// codeOf is an error's code, or its words when it has none.
func codeOf(err error) string {
	var coded xynolog.CodedError
	if errors.As(err, &coded) {
		return coded.ErrorCode()
	}
	return err.Error()
}

// jobAt is the job id as the queue has it in the state of at revision, with
// more of its members.
func jobAt(id, of string, revision int, more js) js {
	job := js{
		"status": of,
		"metadata": js{
			"id": id, "type": "mark", "userId": askedBy, "created": "2026-10-01T00:00:00.000Z",
			"revision": revision, "retryCount": 0, "maxRetries": 1,
		},
		"params": js{"resourceId": "res-1", "motivation": "highlighting"},
	}
	begun := js{"attempt": 1, "holder": anothers, "startedAt": "2026-10-01T00:00:01.000Z", "progress": js{}}
	ended := js{"completedAt": "2026-10-01T00:00:05.000Z"}
	switch of {
	case "running":
		job = merged(merged(job, begun), js{"heardAt": "2026-10-01T00:00:02.000Z"})
	case "complete":
		job = merged(merged(job, begun), ended)
	case "failed":
		job = merged(merged(merged(job, begun), ended), js{"error": "the model refused"})
	case "cancelled":
		job = merged(merged(job, ended), js{"cancelRequested": js{"by": askedBy, "at": "2026-10-01T00:00:04.000Z"}})
	}
	return merged(job, more)
}

// jobOne is job-1 as the queue has it.
func jobOne(of string, revision int) js { return jobAt("job-1", of, revision, nil) }

// followWorld is a client whose job:create is answered with job-1, and whose
// asks for its status with each of statuses.
type followWorld struct {
	t      *testing.T
	client *xynolog.Client
	fake   *xynologtest.FaultyTransport
}

func newFollowWorld(t *testing.T, schedule []xynologtest.FaultAction, statuses ...js) *followWorld {
	t.Helper()
	return followWorldOf(t, schedule, xynolog.DefaultClientTiming(), statuses...)
}

func followWorldOf(t *testing.T, schedule []xynologtest.FaultAction, timing xynolog.ClientTiming, statuses ...js) *followWorld {
	t.Helper()
	for range 100 {
		schedule = append(schedule, xynologtest.Deliver{})
	}
	fake := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: bus.BridgedChannels, Schedule: schedule})
	fake.QueueReply(jobCreate, readAs[json.RawMessage](t, jobOne("pending", 1)))
	for _, status := range statuses {
		fake.QueueReply(jobStatus, readAs[json.RawMessage](t, status))
	}
	client, _ := worldOver(t, fake, timing)
	return &followWorld{t, client, fake}
}

// inFollowWorld runs test in a world of its own, on a clock of its own.
func inFollowWorld(t *testing.T, test func(t *testing.T, w *followWorld), statuses ...js) {
	t.Helper()
	synctest.Test(t, func(t *testing.T) { test(t, newFollowWorld(t, nil, statuses...)) })
}

func highlighting(t *testing.T, c *xynolog.Client) *xynolog.Delegation {
	t.Helper()
	return c.Mark.Delegate(resourceOf(t, "res-1"), readAs[api.MarkJobParams](t, toHighlight), nil)
}

// announce has the queue say how job stands, on the client's own bus.
func (w *followWorld) announce(job js) { w.say(js{"jobId": idIn(job), "job": job}) }

func (w *followWorld) say(announcement js) {
	w.t.Helper()
	w.client.Bus.Deliver(xynolog.Frame{Channel: jobAnnounce, Payload: readAs[json.RawMessage](w.t, announcement)})
}

// refuseAnnouncement gives the client's own bus a refusal in place of an
// announcement that lacks its job's id.
func (w *followWorld) refuseAnnouncement() {
	w.client.Bus.DeliverRefusal(&api.FrameRefusal{Channel: string(jobAnnounce), Member: "payload.jobId", Reason: api.FrameRefusalReasonLacks})
}

// refuseFirstAsks has the gateway refuse the first ask for the job's status with
// each of failures.
func (w *followWorld) refuseFirstAsks(failures ...js) {
	w.fake.RefuseWhen(func(operation bus.Channel, _ json.RawMessage) json.RawMessage {
		if operation != jobStatus || len(failures) == 0 {
			return nil
		}
		refused, _ := json.Marshal(failures[0])
		failures = failures[1:]
		return refused
	})
}

// asked is how often a request was made on channel.
func (w *followWorld) asked(channel bus.Channel) int { return len(requestsOn(w.fake, channel)) }

// followedTo is everything a follower gave, once it has ended: the job at each
// change, and the failure in the place of its completion.
type followedTo struct {
	jobs    []api.Job
	failure xynolog.DelegationFailure
}

// said is each copy given, by its state and its revision, and the failure's code.
func (f followedTo) said(t *testing.T) []string {
	t.Helper()
	said := []string{}
	for _, job := range f.jobs {
		copied := readAs[js](t, job)
		said = append(said, fmt.Sprintf("%s %v", copied["status"], copied["metadata"].(js)["revision"]))
	}
	if f.failure != nil {
		said = append(said, codeOf(f.failure))
	}
	return said
}

// followed follows d on a goroutine of its own, and gives what it gave once it
// has ended. A follower that never ends is a failure, not a wait: an hour of the
// test's clock is longer than any of these takes.
func followed(t *testing.T, d *xynolog.Delegation) (ended func() followedTo) {
	t.Helper()
	done := make(chan followedTo, 1)
	go func() {
		var followed followedTo
		for job, failure := range d.Events(t.Context()) {
			if failure != nil {
				followed.failure = failure
			} else {
				followed.jobs = append(followed.jobs, job)
			}
		}
		done <- followed
	}()
	synctest.Wait()
	return func() followedTo {
		t.Helper()
		return arrived(t, "the follower's end", done)
	}
}

// awaited waits for d on a goroutine of its own.
func awaited(t *testing.T, d *xynolog.Delegation) (ended func() waitedFor) {
	t.Helper()
	done := make(chan waitedFor, 1)
	go func() {
		job, err := d.Wait(t.Context())
		done <- waitedFor{job, err}
	}()
	synctest.Wait()
	return func() waitedFor {
		t.Helper()
		return arrived(t, "the job's end", done)
	}
}

type waitedFor struct {
	job api.JobComplete
	err error
}

func arrived[T any](t *testing.T, what string, done <-chan T) T {
	t.Helper()
	select {
	case value := <-done:
		return value
	case <-time.After(time.Hour):
		t.Fatalf("%s did not come within an hour", what)
		panic("unreachable")
	}
}

func gave(t *testing.T, ended func() followedTo, want ...string) followedTo {
	t.Helper()
	followed := ended()
	if said := followed.said(t); !slices.Equal(said, want) {
		t.Errorf("the follower gave %q, want %q", said, want)
	}
	return followed
}

func TestAFollowerGivesTheJobAtEachChangeAndEndsWithIt(t *testing.T) {
	inFollowWorld(t, func(t *testing.T, w *followWorld) {
		ended := followed(t, highlighting(t, w.client))
		reached := jobAt("job-1", "running", 3, js{"progress": js{"percentage": 40}})
		w.announce(jobOne("running", 2))
		w.announce(reached)
		w.announce(jobAt("job-1", "complete", 4, js{"result": js{"found": 3}, "made": js{"annotations": 2}}))
		// Once it has ended, nothing more is given.
		w.announce(jobOne("running", 5))

		followed := gave(t, ended, "pending 1", "running 2", "running 3", "complete 4")
		sameOnTheWire(t, "the job as the queue announced it", followed.jobs[2], reached)
	})
}

func TestWaitedForADelegationGivesTheJobOnceItIsComplete(t *testing.T) {
	inFollowWorld(t, func(t *testing.T, w *followWorld) {
		ended := awaited(t, highlighting(t, w.client))
		complete := jobAt("job-1", "complete", 3, js{"result": js{"found": 3}, "made": js{"annotations": 2}})
		w.announce(jobOne("running", 2))
		w.announce(complete)
		done := ended()
		if done.err != nil {
			t.Fatal(done.err)
		}
		sameOnTheWire(t, "the job", done.job, complete)
	})
}

func TestADelegationIsWaitedForOrRangedOverAndOnce(t *testing.T) {
	inFollowWorld(t, func(t *testing.T, w *followWorld) {
		delegation := highlighting(t, w.client)
		synctest.Wait()
		if sent := w.fake.Emitted(); len(sent) != 0 {
			t.Fatalf("a delegation nobody consumed sent %d frames", len(sent))
		}
		ended := awaited(t, delegation)
		w.announce(jobOne("complete", 2))
		if done := ended(); done.err != nil {
			t.Fatal(done.err)
		}
		if _, err := delegation.Wait(t.Context()); err == nil {
			t.Error("it was waited for twice")
		}
		func() {
			defer func() {
				if recover() == nil {
					t.Error("it was ranged over after it was waited for")
				}
			}()
			for range delegation.Events(t.Context()) {
				t.Error("it gave its job twice")
			}
		}()
		if created := w.asked(jobCreate); created != 1 {
			t.Errorf("%d jobs were asked for", created)
		}
	})
}

// generated is the parameters of a generation from what is gathered of res-1.
// What its context holds deeper is sent as it came: a null that came is a null
// that goes.
var generated = js{
	"yields": "resource", "title": "A summary", "storageUri": "file://a-summary.md",
	"context": js{
		"focus": js{"kind": "resource", "resource": js{
			"@context": "https://schema.org", "@id": "res-1", "name": "A resource", "description": nil,
			"representations": []js{{"mediaType": "text/plain", "checksum": "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08", "rel": "display"}},
		}},
		"graph": js{"nodes": []any{}, "edges": []any{}}, "metadata": js{},
	},
}

func TestEachDelegationAsksForAJobOfItsOwnAndOfWhomItIsTold(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		fake := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: bus.BridgedChannels, Schedule: []xynologtest.FaultAction{xynologtest.DropReply{}}})
		client, _ := worldOver(t, fake, xynolog.DefaultClientTiming())
		linking := js{"motivation": "linking", "entityTypes": []string{"Person"}, "includeDescriptiveReferences": true}
		of := new(readAs[api.UserId](t, anothers))
		for _, delegation := range []*xynolog.Delegation{
			client.Mark.Delegate(resourceOf(t, "res-1"), readAs[api.MarkJobParams](t, linking), nil),
			client.Mark.Delegate(resourceOf(t, "res-1"), readAs[api.MarkJobParams](t, linking), nil),
			client.Mark.Delegate(resourceOf(t, "res-1"), readAs[api.MarkJobParams](t, linking), of),
			client.Yield.DelegateAnchoredText(resourceOf(t, "res-2"), api.AnchoredTextJobParams{Yields: api.AnchoredTextJobParamsYieldsAnchoredText, MediaType: api.DerivedTextMediaTypeApplicationPdf}, of),
			client.Yield.Delegate(readAs[api.GenerationJobParams](t, generated), nil),
		} {
			awaited(t, delegation)
		}

		var created []js
		keys := map[any]bool{}
		for _, request := range requestsOn(fake, jobCreate) {
			payload := readAs[js](t, request.Payload)
			keys[payload["key"]] = true
			delete(payload, "key")
			created = append(created, payload)
		}
		if len(keys) != 5 || keys[nil] {
			t.Errorf("the keys are %v: each names one of its own", keys)
		}
		asked := js{"jobType": "mark", "resourceId": "res-1", "params": linking}
		sameOnTheWire(t, "the jobs asked for", created, []js{
			{"job": asked}, {"job": asked}, {"job": asked, "askedOf": anothers},
			{"job": js{"jobType": "yield", "resourceId": "res-2", "params": js{"yields": "anchored-text", "mediaType": "application/pdf"}}, "askedOf": anothers},
			{"job": js{"jobType": "yield", "params": generated}},
		})
	})
}

func TestWhatIsAnnouncedBeforeTheReplyThatNamesTheJobIsGivenAfterIt(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		// The reply that names the job is a second behind what is said of it.
		w := newFollowWorld(t, []xynologtest.FaultAction{xynologtest.Delay{For: time.Second}})
		ended := followed(t, highlighting(t, w.client))
		w.announce(jobAt("job-2", "complete", 9, nil))
		w.announce(jobOne("running", 2))
		w.announce(jobOne("complete", 3))
		gave(t, ended, "pending 1", "running 2", "complete 3")
	})
}

func TestACopyNoLaterThanTheLastAndOneOfAnotherJobAreNotGiven(t *testing.T) {
	inFollowWorld(t, func(t *testing.T, w *followWorld) {
		ended := followed(t, highlighting(t, w.client))
		w.announce(jobOne("running", 3))
		w.announce(jobOne("running", 2))
		w.announce(jobOne("cancelled", 3))
		w.announce(jobAt("job-2", "failed", 9, nil))
		w.announce(jobOne("complete", 4))
		gave(t, ended, "pending 1", "running 3", "complete 4")
	})
}

func TestAJobThatFailedIsGivenAndThenItsFollowerFailsWithItsError(t *testing.T) {
	inFollowWorld(t, func(t *testing.T, w *followWorld) {
		ended := followed(t, highlighting(t, w.client))
		w.announce(jobAt("job-1", "failed", 3, js{"error": "the worker gave up", "failureClass": "transient"}))
		followed := gave(t, ended, "pending 1", "failed 3", "job.failed")
		failure, isJobs := followed.failure.(*xynolog.JobError)
		if !isJobs || failure.Message != "the worker gave up" || failure.JobID.String() != "job-1" || failure.FailureClass == nil || *failure.FailureClass != api.FailureClassTransient {
			t.Errorf("the follower failed with %+v", followed.failure)
		}
	})
}

func TestAJobThatWasCancelledIsGivenAndThenItsFollowerFails(t *testing.T) {
	inFollowWorld(t, func(t *testing.T, w *followWorld) {
		ended := followed(t, highlighting(t, w.client))
		w.announce(jobOne("cancelled", 2))
		gave(t, ended, "pending 1", "cancelled 2", "job.cancelled")
	})
}

func TestAnAttemptThatFailedAndIsTriedAgainIsNoEnd(t *testing.T) {
	inFollowWorld(t, func(t *testing.T, w *followWorld) {
		ended := followed(t, highlighting(t, w.client))
		w.announce(jobOne("running", 2))
		w.announce(jobAt("job-1", "pending", 3, js{"lastAttempt": js{
			"attempt": 1, "holder": anothers, "endedAt": "2026-10-01T00:00:20.000Z", "error": "busy", "failureClass": "transient",
		}}))
		w.announce(jobOne("running", 4))
		w.announce(jobOne("complete", 5))
		gave(t, ended, "pending 1", "running 2", "pending 3", "running 4", "complete 5")
	})
}

// Whoever has a job may need days for it, and one that waits may wait as long
// for somebody to take it.
func TestAFollowerWaitsForAsLongAsItsJobDoesAndAsksForNothing(t *testing.T) {
	inFollowWorld(t, func(t *testing.T, w *followWorld) {
		month := 30 * 24 * time.Hour
		ended := followed(t, highlighting(t, w.client))
		time.Sleep(month)
		w.announce(jobOne("running", 2))
		time.Sleep(month)
		if sent := w.fake.Emitted(); len(sent) != 1 || sent[0].Channel != jobCreate {
			t.Errorf("sent %v", sent)
		}
		w.announce(jobOne("complete", 3))
		gave(t, ended, "pending 1", "running 2", "complete 3")
	})
}

func TestARefusedAnnouncementHasTheStatusAskedForOnceTheJobIsNamed(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		// Each reply takes a second.
		late := xynologtest.Delay{For: time.Second}
		w := newFollowWorld(t, []xynologtest.FaultAction{late, late, late}, jobOne("running", 2), jobOne("complete", 3))
		ended := followed(t, highlighting(t, w.client))

		w.refuseAnnouncement()
		w.refuseAnnouncement()
		synctest.Wait()
		if asked := w.asked(jobStatus); asked != 0 {
			t.Errorf("a job without a name was asked for %d times", asked)
		}
		time.Sleep(5 * time.Second)
		if asked := w.asked(jobStatus); asked != 1 {
			t.Errorf("asked for %d times", asked)
		}

		w.refuseAnnouncement()
		gave(t, ended, "pending 1", "running 2", "complete 3")
		if asked := w.asked(jobStatus); asked != 2 {
			t.Errorf("asked for %d times", asked)
		}
	})
}

func TestAnAskThatFailsWithACodeTheFollowRuleNamesIsMadeAgainAfterTheClientsWait(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		timing := xynolog.DefaultClientTiming()
		timing.JobAskAgain = 17 * time.Second
		w := followWorldOf(t, nil, timing, jobOne("complete", 3))
		w.refuseFirstAsks(nobodyAnswers(jobStatus))
		ended := followed(t, highlighting(t, w.client))
		failed := time.Now()
		reopen(w.fake)

		gave(t, ended, "pending 1", "complete 3")
		if asked, waited := w.asked(jobStatus), time.Since(failed); asked != 2 || waited != timing.JobAskAgain {
			t.Errorf("asked %d times, over %s", asked, waited)
		}
	})
}

// noSuchJob is the queue's refusal of an ask for a job it does not have.
var noSuchJob = js{"code": "not-found", "message": "no such job: its record was deleted"}

func TestAnAskThatFailsWithAnyOtherCodeEndsTheFollowerWithItAndNotTheJob(t *testing.T) {
	inFollowWorld(t, func(t *testing.T, w *followWorld) {
		w.refuseFirstAsks(noSuchJob)
		ended := followed(t, highlighting(t, w.client))
		reopen(w.fake)

		gave(t, ended, "pending 1", "bus.not-found")
		synctest.Wait()
		if asked, sent := w.asked(jobStatus), len(w.fake.Emitted()); asked != 1 || sent != 2 {
			t.Errorf("asked %d times, and %d frames were sent", asked, sent)
		}
	})
}

func TestTheQueueLettingGoOfTheJobHasItsStatusAskedForWhichEndsTheFollower(t *testing.T) {
	inFollowWorld(t, func(t *testing.T, w *followWorld) {
		w.refuseFirstAsks(noSuchJob)
		ended := followed(t, highlighting(t, w.client))
		w.say(js{"jobId": "job-2"})
		synctest.Wait()
		if asked := w.asked(jobStatus); asked != 0 {
			t.Errorf("asked %d times for another job's sake", asked)
		}
		w.say(js{"jobId": "job-1"})
		gave(t, ended, "pending 1", "bus.not-found")
	})
}

// A drop is noticed though it was over before the follower could see it, when its
// stream was not open as it began as when it was: what was published meanwhile
// never comes. A stream's first opening follows no drop.
func TestADropThatIsOverAtOnceHasTheStatusAskedForAndTheFirstOpeningDoesNot(t *testing.T) {
	for _, began := range []api.ConnectionState{api.ConnectionStateOpen, api.ConnectionStateConnecting} {
		t.Run("a stream "+string(began), func(t *testing.T) {
			inFollowWorld(t, func(t *testing.T, w *followWorld) {
				w.fake.SetState(began)
				ended := followed(t, highlighting(t, w.client))
				if began != api.ConnectionStateOpen {
					if created := w.asked(jobCreate); created != 0 {
						t.Errorf("%d jobs were asked for before the stream opened", created)
					}
					w.fake.SetState(api.ConnectionStateOpen)
					synctest.Wait()
				}
				if created, asked := w.asked(jobCreate), w.asked(jobStatus); created != 1 || asked != 0 {
					t.Errorf("%d jobs were asked for, and a status %d times", created, asked)
				}

				reopen(w.fake)
				synctest.Wait()
				if asked := requestsOn(w.fake, jobStatus); len(asked) != 1 || string(asked[0].Payload) != `{"jobId":"job-1"}` {
					t.Errorf("the status was asked for %+v", asked)
				}

				reopen(w.fake)
				gave(t, ended, "pending 1", "running 2", "complete 3")
			}, jobOne("running", 2), jobOne("complete", 3))
		})
	}
}

// A follower its caller let go of asks nothing more, whatever comes, and awaits
// no reply.
func TestAFollowerLetGoAsksNothingMoreAndLeavesNoReplyAwaited(t *testing.T) {
	letsGo := map[string]struct {
		// atTheLast is whether the caller breaks at the copy that is given last, or else cancels its context.
		atTheLast bool
	}{"by its context": {false}, "by leaving its loop": {true}}
	for name, one := range letsGo {
		// The ask for the job's status is refused for now: the refusal is lost, or it arrives and the follower waits to ask again.
		for arrives, answered := range map[string]xynologtest.FaultAction{"lost": xynologtest.DropReply{}, "refused": xynologtest.Deliver{}} {
			t.Run(name+", its ask "+arrives, func(t *testing.T) {
				synctest.Test(t, func(t *testing.T) {
					w := newFollowWorld(t, []xynologtest.FaultAction{xynologtest.Deliver{}, answered})
					w.refuseFirstAsks(nobodyAnswers(jobStatus))
					ctx, letGo := context.WithCancel(t.Context())
					defer letGo()
					done := make(chan []error, 1)
					go func() {
						var failures []error
						given := 0
						for _, failure := range highlighting(t, w.client).Events(ctx) {
							if failure != nil {
								failures = append(failures, failure)
							}
							if given++; given == 2 && one.atTheLast {
								break
							}
						}
						done <- failures
					}()
					synctest.Wait()
					reopen(w.fake)
					synctest.Wait()
					if asked := w.asked(jobStatus); asked != 1 {
						t.Fatalf("asked %d times", asked)
					}

					if one.atTheLast {
						w.announce(jobOne("running", 2))
					} else {
						letGo()
					}
					if failures := arrived(t, "the loop's end", done); len(failures) != 0 {
						t.Errorf("let go of, it gave %v", failures)
					}
					synctest.Wait()
					if awaited := w.fake.PendingReplies(); len(awaited) != 0 {
						t.Errorf("it left %v awaited", awaited)
					}
					reopen(w.fake)
					time.Sleep(time.Hour)
					if asked, sent := w.asked(jobStatus), len(w.fake.Emitted()); asked != 1 || sent != 2 {
						t.Errorf("asked %d times, and %d frames were sent", asked, sent)
					}
				})
			})
		}
	}
}

func TestAWaitWhoseContextIsDoneFailsWithItsError(t *testing.T) {
	inFollowWorld(t, func(t *testing.T, w *followWorld) {
		hurried, stop := context.WithTimeout(t.Context(), time.Minute)
		defer stop()
		if _, err := highlighting(t, w.client).Wait(hurried); !errors.Is(err, context.DeadlineExceeded) {
			t.Errorf("the wait ended with %v", err)
		}
	})
}

func TestAJobWhoseCreationIsRefusedIsItsFollowersFailure(t *testing.T) {
	inFollowWorld(t, func(t *testing.T, w *followWorld) {
		w.fake.RefuseWhen(func(bus.Channel, json.RawMessage) json.RawMessage {
			return json.RawMessage(`{"message":"the queue refused it"}`)
		})
		gave(t, followed(t, highlighting(t, w.client)), "bus.rejected")
	})
}

// A job:created that lacks what its schema requires is refused as it is decoded:
// its follower ends with the refusal, where it would otherwise wait for a job it
// can never recognise.
func TestACreationThatNamesNoJobIsItsFollowersFailure(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		fake := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: bus.BridgedChannels})
		unnamed := jobOne("pending", 1)
		delete(unnamed["metadata"].(js), "id")
		fake.QueueReply(jobCreate, readAs[json.RawMessage](t, unnamed))
		client, _ := worldOver(t, fake, xynolog.DefaultClientTiming())
		gave(t, followed(t, highlighting(t, client)), "error")
	})
}

// A job whose parameters do not encode is never asked for: its follower ends with
// a transport error coded error, as a payload that does not encode is refused
// anywhere, and nothing is sent.
func TestAJobWhoseParametersDoNotEncodeIsItsFollowersFailureAndNothingIsSent(t *testing.T) {
	inFollowWorld(t, func(t *testing.T, w *followWorld) {
		writing := readAs[api.GenerationJobParams](t, generated)
		writing.Temperature = new(math.NaN())
		for name, delegation := range map[string]*xynolog.Delegation{
			"mark":  w.client.Mark.Delegate(resourceOf(t, "res-1"), api.MarkJobParams{}, nil),
			"yield": w.client.Yield.Delegate(writing, nil),
		} {
			var refused *xynolog.TransportError
			if done := awaited(t, delegation)(); !errors.As(done.err, &refused) || refused.Code != api.TransportErrorCodeError {
				t.Errorf("%s: the follower ended with %v", name, done.err)
			}
		}
		if sent := w.fake.Emitted(); len(sent) != 0 {
			t.Errorf("%d frames were sent", len(sent))
		}
	})
}

func TestAClientThatClosesEndsTheJobsItWasFollowing(t *testing.T) {
	inFollowWorld(t, func(t *testing.T, w *followWorld) {
		w.fake.QueueReply(jobCreate, readAs[json.RawMessage](t, jobAt("job-2", "pending", 1, nil)))
		ranged := followed(t, highlighting(t, w.client))
		waited := awaited(t, highlighting(t, w.client))
		w.client.Close()
		gave(t, ranged, "pending 1", "bus.closed")
		if done := waited(); done.err == nil || codeOf(done.err) != "bus.closed" {
			t.Errorf("the wait ended with %v", done.err)
		}
	})
}
