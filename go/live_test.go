package xynolog_test

// A client's live queries: what watching one holds, what a read gives its
// watchers, and what a client keeps of them.
//
// What each query asks is surface_test.go's, the cache's own rules are
// cache_test.go's, and what an event does to a query is refresher_test.go's.
// This file also holds the knowledge base both of these files script.

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"iter"
	"maps"
	"slices"
	"sync"
	"testing"
	"testing/synctest"
	"time"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
	"github.com/xynolog/sdk/go/xynologtest"
)

// settling is long enough for what a test waits not to happen.
const settling = 50 * time.Millisecond

// The reads of the content transport a live query makes, as surface.json
// names them.
const (
	annotationsRead     = "getAnnotations"
	conversationRead    = "getConversation"
	conversationRunRead = "getConversationRun"
)

// asks is what each live query asks: the requests it makes, by channel, or the
// read of the content transport it makes.
var asks = func() map[xynolog.CacheQuery][]string {
	engines := []string{string(bus.BrowseEnginesRequested.Request().Channel())}
	for _, holder := range bus.LimitsOperations {
		engines = append(engines, string(holder.Request().Channel()))
	}
	return map[xynolog.CacheQuery][]string{
		xynolog.CacheQueryResource:         {string(bus.BrowseResourceRequested.Request().Channel())},
		xynolog.CacheQueryAnnotations:      {annotationsRead},
		xynolog.CacheQueryAnnotation:       {string(bus.BrowseAnnotationRequested.Request().Channel())},
		xynolog.CacheQueryEvents:           {string(bus.BrowseEventsRequested.Request().Channel())},
		xynolog.CacheQueryReferencedBy:     {string(bus.GatherReferencedByRequested.Request().Channel())},
		xynolog.CacheQueryConversations:    {string(bus.BrowseConversationsRequested.Request().Channel())},
		xynolog.CacheQueryConversation:     {conversationRead},
		xynolog.CacheQueryConversationRun:  {conversationRunRead},
		xynolog.CacheQueryResources:        {string(bus.BrowseResourcesRequested.Request().Channel())},
		xynolog.CacheQueryMatchedResources: {string(bus.MatchResourcesRequested.Request().Channel())},
		xynolog.CacheQueryEntityTypes:      {string(bus.BrowseEntityTypesRequested.Request().Channel())},
		xynolog.CacheQueryTagSchemas:       {string(bus.BrowseTagSchemasRequested.Request().Channel())},
		xynolog.CacheQueryEngines:          engines,
	}
}()

func describing(id, name string) string {
	return `{"@context":"https://schema.org","@id":"` + id + `","name":"` + name + `","representations":[]}`
}

// annotating is an annotation of resource; modified is empty for one never
// modified.
func annotating(id, resource, modified string) string {
	stated := `{"@context":"http://www.w3.org/ns/anno.jsonld","type":"Annotation","id":"` + id + `","motivation":"highlighting","target":"` + resource + `","created":"2026-10-06T00:00:00.000Z"`
	if modified != "" {
		stated += `,"modified":"` + modified + `"`
	}
	return stated + "}"
}

func annotationIdOf(t *testing.T, text string) api.AnnotationId {
	t.Helper()
	id, err := api.ParseAnnotationId(text)
	if err != nil {
		t.Fatal(err)
	}
	return id
}

func conversationIdOf(t *testing.T, text string) api.ConversationId {
	t.Helper()
	id, err := api.ParseConversationId(text)
	if err != nil {
		t.Fatal(err)
	}
	return id
}

func runIdOf(t *testing.T, text string) api.RunId {
	t.Helper()
	id, err := api.ParseRunId(text)
	if err != nil {
		t.Fatal(err)
	}
	return id
}

func resourceAnswer(name string) json.RawMessage {
	return json.RawMessage(`{"resource":` + describing("res-1", name) + `,"lastSequence":1}`)
}

// knowing is how a small knowledge base answers each request a live query
// makes, as often as it is asked: a resource or an annotation is res-1's.
func knowing() xynologtest.MakeResponse {
	page := `"resources":[],"total":0,"offset":0,"limit":100`
	answers := map[bus.Channel]string{
		bus.BrowseResourceRequested.Request().Channel():      `{"resource":` + describing("res-1", "A resource") + `,"lastSequence":1}`,
		bus.BrowseAnnotationRequested.Request().Channel():    `{"annotation":` + annotating("ann-1", "res-1", "") + `,"resource":null,"resolvedResource":null}`,
		bus.BrowseEventsRequested.Request().Channel():        `{"events":[],"total":0,"resourceId":"res-1"}`,
		bus.GatherReferencedByRequested.Request().Channel():  `{"referencedBy":[],"total":0,"offset":0,"limit":50}`,
		bus.BrowseConversationsRequested.Request().Channel(): `{"conversations":[],"total":0,"offset":0,"limit":50}`,
		bus.BrowseResourcesRequested.Request().Channel():     `{` + page + `}`,
		bus.MatchResourcesRequested.Request().Channel():      `{` + page + `,"matchKind":"lexical"}`,
		bus.BrowseEntityTypesRequested.Request().Channel():   `{"entityTypes":["Person"]}`,
		bus.BrowseTagSchemasRequested.Request().Channel():    `{"tagSchemas":[]}`,
		bus.BrowseEnginesRequested.Request().Channel():       `{"engines":[]}`,
	}
	for _, holder := range bus.LimitsOperations {
		answers[holder.Request().Channel()] = `{"limits":[]}`
	}
	return func(operation bus.Channel, payload json.RawMessage) (json.RawMessage, error) {
		answer, known := answers[operation]
		if !known {
			return xynologtest.RefuseUnscriptedOperation(operation, payload)
		}
		return json.RawMessage(answer), nil
	}
}

// refusal is the failure a gateway answers a request of channel with.
func refusal(channel bus.Channel) json.RawMessage {
	return json.RawMessage(`{"code":"rejected","message":"the scripted gateway refuses ` + string(channel) + `"}`)
}

// knownContent is a content transport that answers each read a live query
// makes, as often as it is asked: a resource's annotations with ann-1, as
// res-1's, a conversation with one that has one turn, and a run with one that
// is open; or, silent, answers none, the read waiting until it is let go. A
// live query makes no other call of it.
type knownContent struct {
	*xynologtest.InMemoryContent
	silent bool

	mu sync.Mutex
	// reads is how often each read was made, by its name.
	reads map[string]int
}

// known is what c answers read with.
func known[T any](ctx context.Context, c *knownContent, read, answer string) (T, error) {
	c.mu.Lock()
	c.reads[read]++
	c.mu.Unlock()
	var value T
	if c.silent {
		<-ctx.Done()
		return value, ctx.Err()
	}
	err := json.Unmarshal([]byte(answer), &value)
	return value, err
}

func (c *knownContent) GetAnnotations(ctx context.Context, _ api.ResourceId) (api.GetAnnotationsResponse, error) {
	return known[api.GetAnnotationsResponse](ctx, c, annotationsRead, `{"annotations":[`+annotating("ann-1", "res-1", "")+`],"total":1}`)
}

func (c *knownContent) GetConversation(ctx context.Context, conversation api.ConversationId) (api.Conversation, error) {
	return known[api.Conversation](ctx, c, conversationRead, `{"conversationId":"`+conversation.String()+`","title":"A conversation","turns":[{"turnId":"t-1","message":{"resourceId":"res-1","contentChecksum":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"},"by":{"@type":"Person","@id":"did:web:example.org:users:alice"},"added":"2026-10-06T00:00:00.000Z"}],"runs":[]}`)
}

func (c *knownContent) GetConversationRun(ctx context.Context, conversation api.ConversationId, run api.RunId) (api.ConversationRunDetail, error) {
	return known[api.ConversationRunDetail](ctx, c, conversationRunRead, `{"conversationId":"`+conversation.String()+`","run":{"runId":"`+run.String()+`","answersTurnId":"t-1","given":[],"shownFromTurnId":"t-1","by":{"@type":"Person","@id":"did:web:example.org:users:alice"},"started":"2026-10-06T00:00:00.000Z","state":"open"},"steps":[]}`)
}

// liveSetup is how a live world's knowledge base answers, and the waits its
// client keeps.
type liveSetup struct {
	// window is the B19 window. Every test states it; a millisecond, the
	// shortest Protocol's timing table allows, runs a refetch it owes at once.
	window time.Duration
	// persistence is where the client keeps its queries; nil for a client
	// that keeps nothing.
	persistence *xynolog.CachePersistence
	// silent is a knowledge base that answers no request and no read: the
	// test answers each one itself.
	silent bool
	// opening is a stream that has not opened yet: it begins initial, where
	// the transport otherwise begins open.
	opening bool
}

// liveWorld is a client over a scripted knowledge base.
type liveWorld struct {
	transport *xynologtest.FaultyTransport
	content   *knownContent
	client    *xynolog.Client

	mu sync.Mutex
	// refused is the requests the knowledge base refuses, by channel.
	refused map[bus.Channel]bool
}

func newLiveWorld(t *testing.T, setup liveSetup) *liveWorld {
	t.Helper()
	config := xynologtest.FaultyConfig{Channels: bus.BridgedChannels, MakeResponse: knowing()}
	if setup.silent {
		// Every reply is lost on its way: the test answers each request itself.
		config = xynologtest.FaultyConfig{
			Channels:     bus.BridgedChannels,
			Schedule:     []xynologtest.FaultAction{xynologtest.DropReply{}},
			MakeResponse: func(bus.Channel, json.RawMessage) (json.RawMessage, error) { return nil, nil },
		}
	}
	transport := xynologtest.NewFaultyTransport(config)
	if setup.opening {
		transport.SetState(api.ConnectionStateInitial)
	}
	content := &knownContent{InMemoryContent: xynologtest.NewInMemoryContent(), silent: setup.silent, reads: map[string]int{}}
	timing := xynolog.DefaultClientTiming()
	timing.InvalidationWindow = setup.window
	client := xynolog.NewClient(xynolog.ClientConfig{Transport: transport, Content: content, Gateway: &xynologtest.StubGateway{}, Timing: timing, Persistence: setup.persistence})
	w := &liveWorld{transport: transport, content: content, client: client, refused: map[bus.Channel]bool{}}
	transport.RefuseWhen(func(operation bus.Channel, _ json.RawMessage) json.RawMessage {
		w.mu.Lock()
		defer w.mu.Unlock()
		if w.refused[operation] {
			return refusal(operation)
		}
		return nil
	})
	t.Cleanup(func() {
		client.Close()
		transport.Close()
	})
	return w
}

// refuse has the knowledge base refuse every request on channel from now on.
func (w *liveWorld) refuse(channel bus.Channel) {
	w.mu.Lock()
	defer w.mu.Unlock()
	w.refused[channel] = true
}

// askedMark is how much had been asked at a moment: the requests made, and
// the reads of the content transport, by name.
type askedMark struct {
	requests int
	reads    map[string]int
}

func (w *liveWorld) mark() askedMark {
	requests := w.transport.RequestLog()
	w.content.mu.Lock()
	defer w.content.mu.Unlock()
	return askedMark{requests: len(requests), reads: maps.Clone(w.content.reads)}
}

// askedSince is how often each request has been made since m, by channel, and
// each read of the content transport, by name.
func (w *liveWorld) askedSince(m askedMark) map[string]int {
	requests := w.transport.RequestLog()
	asked := map[string]int{}
	for _, request := range requests[m.requests:] {
		asked[string(request.Channel)]++
	}
	w.content.mu.Lock()
	defer w.content.mu.Unlock()
	for read, made := range w.content.reads {
		if since := made - m.reads[read]; since > 0 {
			asked[read] = since
		}
	}
	return asked
}

// asksCome waits, on the bubble's clock, for what has been asked since m to be
// want, and then a while for anything more.
func (w *liveWorld) asksCome(t *testing.T, m askedMark, want map[string]int) {
	t.Helper()
	for deadline := time.Now().Add(2 * time.Second); !maps.Equal(w.askedSince(m), want) && time.Now().Before(deadline); {
		time.Sleep(5 * time.Millisecond)
	}
	time.Sleep(settling)
	synctest.Wait()
	if got := w.askedSince(m); !maps.Equal(got, want) {
		t.Fatalf("asked %v, want %v", got, want)
	}
}

// everyHolderAsked waits until each key holder has been asked for its
// engines' limits. The engines are ready as soon as their request is
// answered, and the holders' requests may still be on their way.
func (w *liveWorld) everyHolderAsked(t *testing.T) {
	t.Helper()
	for deadline := time.Now().Add(2 * time.Second); time.Now().Before(deadline); time.Sleep(5 * time.Millisecond) {
		asked := w.askedSince(askedMark{})
		unasked := 0
		for _, operation := range bus.LimitsOperations {
			if asked[string(operation.Request().Channel())] == 0 {
				unasked++
			}
		}
		if unasked == 0 {
			return
		}
	}
	t.Fatal("not every key holder was asked for its models' limits")
}

// reopen drops the stream and opens it again. The refresher reads only the
// latest state, so the bubble settles between the two, and it sees the drop.
func (w *liveWorld) reopen() {
	w.transport.SetState(api.ConnectionStateReconnecting)
	synctest.Wait()
	w.transport.SetState(api.ConnectionStateOpen)
}

// answerRequest answers request as the service that answers its operation
// would.
func answerRequest(fake *xynologtest.FaultyTransport, request xynologtest.RequestLogEntry, response string) {
	replies := bus.Operations[request.Channel]
	fake.Deliver(xynolog.Frame{Channel: replies.Result, Envelope: api.Envelope{CorrelationId: request.CorrelationId}, Payload: json.RawMessage(`{"response":` + response + `}`)})
}

// refuseRequest answers request with a failure.
func refuseRequest(fake *xynologtest.FaultyTransport, request xynologtest.RequestLogEntry) {
	replies := bus.Operations[request.Channel]
	fake.Deliver(xynolog.Frame{Channel: replies.Failure, Envelope: api.Envelope{CorrelationId: request.CorrelationId}, Payload: refusal(request.Channel)})
}

// aState is a state of a live query, whatever it shows.
type aState interface {
	Discriminator() string
}

// liveQuery is a live query's states, whatever it shows.
type liveQuery func(ctx context.Context) iter.Seq[aState]

// statesOf is q's states, as a live query's, whatever it shows.
func statesOf[T any](q *xynolog.Cached[T]) liveQuery {
	return func(ctx context.Context) iter.Seq[aState] {
		return func(yield func(aState) bool) {
			for state := range q.States(ctx) {
				if !yield(state) {
					return
				}
			}
		}
	}
}

// aQuery is a live query, whatever it shows, and a read of it.
type aQuery struct {
	name  string
	query liveQuery
	read  func(ctx context.Context) error
}

func queryOf[T any](name string, q *xynolog.Cached[T]) aQuery {
	return aQuery{name: name, query: statesOf(q), read: func(ctx context.Context) error {
		_, err := q.Fresh(ctx)
		return err
	}}
}

// everything is every live query: of both resources and an annotation of
// each, of both conversations, two runs of one and one of the other, and of
// the knowledge base.
func everything(t *testing.T, c *xynolog.Client) []aQuery {
	t.Helper()
	var all []aQuery
	for _, resource := range []string{"res-1", "res-2"} {
		id := resourceOf(t, resource)
		all = append(all,
			queryOf("resource "+resource, c.Browse.Resource(id)),
			queryOf("annotations of "+resource, c.Browse.Annotations(id)),
			queryOf("events of "+resource, c.Browse.Events(id)),
			queryOf("references to "+resource, c.Gather.ReferencedBy(id, nil)),
		)
	}
	return append(all,
		queryOf("annotation ann-1", c.Browse.Annotation(resourceOf(t, "res-1"), annotationIdOf(t, "ann-1"))),
		queryOf("annotation ann-2", c.Browse.Annotation(resourceOf(t, "res-2"), annotationIdOf(t, "ann-2"))),
		queryOf("conversation c-1", c.Browse.Conversation(conversationIdOf(t, "c-1"))),
		queryOf("conversation c-2", c.Browse.Conversation(conversationIdOf(t, "c-2"))),
		queryOf("run-1 of c-1", c.Browse.ConversationRun(conversationIdOf(t, "c-1"), runIdOf(t, "run-1"))),
		queryOf("run-2 of c-1", c.Browse.ConversationRun(conversationIdOf(t, "c-1"), runIdOf(t, "run-2"))),
		queryOf("run-1 of c-2", c.Browse.ConversationRun(conversationIdOf(t, "c-2"), runIdOf(t, "run-1"))),
		queryOf("conversations", c.Browse.Conversations(nil)),
		queryOf("resources", c.Browse.Resources(nil)),
		queryOf("a search", c.Match.Resources("a search", nil)),
		queryOf("entity types", c.Browse.EntityTypes()),
		queryOf("tag schemas", c.Browse.TagSchemas()),
		queryOf("engines", c.Browse.Engines()),
	)
}

// eachQuery is one query of each live query the table names, of res-1 and
// its annotation ann-1, and of c-1 and its run run-1.
func eachQuery(t *testing.T, c *xynolog.Client) map[xynolog.CacheQuery]aQuery {
	t.Helper()
	resource, annotation := resourceOf(t, "res-1"), annotationIdOf(t, "ann-1")
	conversation, run := conversationIdOf(t, "c-1"), runIdOf(t, "run-1")
	return map[xynolog.CacheQuery]aQuery{
		xynolog.CacheQueryResource:         queryOf("resource", c.Browse.Resource(resource)),
		xynolog.CacheQueryAnnotations:      queryOf("annotations", c.Browse.Annotations(resource)),
		xynolog.CacheQueryAnnotation:       queryOf("annotation", c.Browse.Annotation(resource, annotation)),
		xynolog.CacheQueryEvents:           queryOf("events", c.Browse.Events(resource)),
		xynolog.CacheQueryReferencedBy:     queryOf("references", c.Gather.ReferencedBy(resource, nil)),
		xynolog.CacheQueryConversations:    queryOf("conversations", c.Browse.Conversations(nil)),
		xynolog.CacheQueryConversation:     queryOf("conversation", c.Browse.Conversation(conversation)),
		xynolog.CacheQueryConversationRun:  queryOf("run", c.Browse.ConversationRun(conversation, run)),
		xynolog.CacheQueryResources:        queryOf("resources", c.Browse.Resources(nil)),
		xynolog.CacheQueryMatchedResources: queryOf("a search", c.Match.Resources("text", nil)),
		xynolog.CacheQueryEntityTypes:      queryOf("entity types", c.Browse.EntityTypes()),
		xynolog.CacheQueryTagSchemas:       queryOf("tag schemas", c.Browse.TagSchemas()),
		xynolog.CacheQueryEngines:          queryOf("engines", c.Browse.Engines()),
	}
}

// stateOrEnd is what one pull of a watcher gave.
type stateOrEnd struct {
	state aState
	ok    bool
}

// watcher is one watcher of a live query: its states, pulled one at a time.
type watcher struct {
	next    func() (aState, bool)
	stop    func()
	cancel  context.CancelFunc
	pending chan stateOrEnd
}

// watch is a watcher of query. Its first pull is what asks, and what takes
// the scope the query holds.
func watch[T any](t *testing.T, query *xynolog.Cached[T]) *watcher {
	t.Helper()
	return watchStates(t, statesOf(query))
}

// watchStates is watch, of a live query whatever it shows.
func watchStates(t *testing.T, query liveQuery) *watcher {
	t.Helper()
	ctx, cancel := context.WithCancel(context.Background())
	next, stop := iter.Pull(query(ctx))
	w := &watcher{next: next, stop: stop, cancel: cancel}
	t.Cleanup(w.close)
	return w
}

func (w *watcher) pull() chan stateOrEnd {
	if w.pending == nil {
		w.pending = make(chan stateOrEnd, 1)
		pending := w.pending
		go func() {
			state, ok := w.next()
			pending <- stateOrEnd{state, ok}
		}()
	}
	return w.pending
}

// now is the state the watcher is given next, which is to be there already or
// soon.
func (w *watcher) now(t *testing.T) aState {
	t.Helper()
	select {
	case got := <-w.pull():
		w.pending = nil
		if !got.ok {
			t.Fatal("the watcher's states ended")
		}
		return got.state
	case <-time.After(2 * time.Second):
		t.Fatal("the watcher was given no state")
		return nil
	}
}

// nothingMore says the watcher is given nothing more now; what it is given
// later is the next now.
func (w *watcher) nothingMore(t *testing.T) {
	t.Helper()
	select {
	case got := <-w.pull():
		w.pending = nil
		t.Fatalf("the watcher was given %#v", got.state)
	case <-time.After(settling):
	}
}

// ended says the watcher's states have ended.
func (w *watcher) ended(t *testing.T) {
	t.Helper()
	select {
	case got := <-w.pull():
		w.pending = nil
		if got.ok {
			t.Fatalf("the watcher was given %#v, after its end", got.state)
		}
	case <-time.After(2 * time.Second):
		t.Fatal("the watcher's states did not end")
	}
}

// close lets go of the watcher, and of the scope it held.
func (w *watcher) close() {
	w.cancel()
	if w.pending != nil {
		<-w.pending
		w.pending = nil
	}
	w.stop()
}

// untilReady is the watcher's next value: Pending states before it are passed
// over, and a failure fails the test.
func untilReady(t *testing.T, w *watcher) aState {
	t.Helper()
	for {
		switch state := w.now(t); api.CacheStatus(state.Discriminator()) {
		case api.CacheStatusPending:
		case api.CacheStatusFailed:
			t.Fatalf("the query failed: %#v", state)
		default:
			return state
		}
	}
}

// untilFailed is the watcher's next failure: Pending states before it are
// passed over, and a value fails the test.
func untilFailed(t *testing.T, w *watcher) aState {
	t.Helper()
	for {
		switch state := w.now(t); api.CacheStatus(state.Discriminator()) {
		case api.CacheStatusPending:
		case api.CacheStatusFailed:
			return state
		default:
			t.Fatalf("the query has a value, %#v, where a failure was to be", state)
		}
	}
}

func isPending(t *testing.T, state aState) {
	t.Helper()
	if api.CacheStatus(state.Discriminator()) != api.CacheStatusPending {
		t.Fatalf("the state is %#v, not pending", state)
	}
}

func valueIn[T any](t *testing.T, state aState) T {
	t.Helper()
	ready, ok := state.(api.CacheStateReady[T])
	if !ok {
		t.Fatalf("the state is %#v, not a value of %T", state, ready.Value)
	}
	return ready.Value
}

// failureIn is the error a failed state of a query of T holds.
func failureIn[T any](t *testing.T, state aState) error {
	t.Helper()
	failed, ok := state.(api.CacheStateFailed[T])
	if !ok {
		t.Fatalf("the state is %#v, not a failure of a query of %T", state, *new(T))
	}
	return failed.Error
}

// modifiedOf is when an annotation was last modified; "never" when it was not.
func modifiedOf(annotation api.Annotation) string {
	if annotation.Modified == nil {
		return "never"
	}
	return *annotation.Modified
}

// payloadsOn is the payload of each request of channel, as JSON, in order.
func payloadsOn(fake *xynologtest.FaultyTransport, channel bus.Channel) []string {
	var payloads []string
	for _, request := range requestsOn(fake, channel) {
		payloads = append(payloads, string(request.Payload))
	}
	return payloads
}

func TestWatchingAQueryOfAResourceHoldsItsScopeUntilTheWatcherLeaves(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newLiveWorld(t, liveSetup{window: time.Millisecond, silent: true})
		c := w.client
		res1, res2 := resourceOf(t, "res-1"), resourceOf(t, "res-2")
		query := c.Browse.Events(res1)
		// Naming a query touches nothing.
		time.Sleep(settling)
		if w.transport.Holds(res1) != 0 || len(w.askedSince(askedMark{})) != 0 {
			t.Fatal("naming a query held a scope or asked something")
		}
		live := watch(t, query)
		isPending(t, live.now(t))
		if holds := w.transport.Holds(res1); holds != 1 {
			t.Fatalf("a watcher holds the scope %d times", holds)
		}
		w.asksCome(t, askedMark{}, map[string]int{asks[xynolog.CacheQueryEvents][0]: 1})

		// A second watcher, of the same query or of another of the resource, is a second hold.
		more := []*watcher{watch(t, query), watch(t, c.Browse.Annotation(res1, annotationIdOf(t, "ann-1"))), watch(t, c.Gather.ReferencedBy(res2, nil))}
		for _, each := range more {
			each.now(t)
		}
		if one, other := w.transport.Holds(res1), w.transport.Holds(res2); one != 3 || other != 1 {
			t.Fatalf("the scopes are held %d and %d times, want 3 and 1", one, other)
		}
		for _, each := range more {
			each.close()
		}
		if one, other := w.transport.Holds(res1), w.transport.Holds(res2); one != 1 || other != 0 {
			t.Fatalf("the scopes are held %d and %d times, want 1 and 0", one, other)
		}
		live.close()
		if holds := w.transport.Holds(res1); holds != 0 {
			t.Fatalf("the scope is held %d times after its watchers left", holds)
		}

		// Every query of a resource holds its scope while it is watched.
		for _, of := range []aQuery{
			queryOf("resource", c.Browse.Resource(res2)),
			queryOf("annotations", c.Browse.Annotations(res2)),
			queryOf("annotation", c.Browse.Annotation(res2, annotationIdOf(t, "ann-1"))),
			queryOf("events", c.Browse.Events(res2)),
			queryOf("references", c.Gather.ReferencedBy(res2, nil)),
		} {
			watching := watchStates(t, of.query)
			watching.now(t)
			if holds := w.transport.Holds(res2); holds != 1 {
				t.Fatalf("watching the %s holds its resource's scope %d times", of.name, holds)
			}
			watching.close()
			if holds := w.transport.Holds(res2); holds != 0 {
				t.Fatalf("the %s left holding its resource's scope %d times", of.name, holds)
			}
		}

		// A query of the knowledge base or of a conversation holds no scope, and neither does a read of any query.
		for _, of := range []aQuery{
			queryOf("conversations", c.Browse.Conversations(nil)),
			queryOf("conversation", c.Browse.Conversation(conversationIdOf(t, "c-1"))),
			queryOf("run", c.Browse.ConversationRun(conversationIdOf(t, "c-1"), runIdOf(t, "run-1"))),
			queryOf("resources", c.Browse.Resources(nil)),
			queryOf("a search", c.Match.Resources("text", nil)),
			queryOf("entity types", c.Browse.EntityTypes()),
			queryOf("tag schemas", c.Browse.TagSchemas()),
			queryOf("engines", c.Browse.Engines()),
		} {
			watchStates(t, of.query).now(t)
			if holds := w.transport.Holds(res1) + w.transport.Holds(res2); holds != 0 {
				t.Fatalf("watching the %s holds a scope", of.name)
			}
		}
		ctx, cancel := context.WithCancel(context.Background())
		defer cancel()
		res3 := resourceOf(t, "res-3")
		go func() { _, _ = c.Browse.Resource(res3).Fresh(ctx) }()
		waitUntil(t, "the read asked", 2*time.Second, func() bool {
			return slices.Contains(payloadsOn(w.transport, bus.BrowseResourceRequested.Request().Channel()), `{"resourceId":"res-3"}`)
		})
		if holds := w.transport.Holds(res3); holds != 0 {
			t.Fatalf("a read holds the scope %d times", holds)
		}
	})
}

func TestAWatcherThatLeavesEarlyIsNotLeftHoldingAnything(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newLiveWorld(t, liveSetup{window: time.Millisecond})
		res1 := resourceOf(t, "res-1")
		query := w.client.Browse.Resource(res1)
		outer := watch(t, query)
		outer.now(t)
		for range query.States(context.Background()) {
			if holds := w.transport.Holds(res1); holds != 2 {
				t.Fatalf("two watchers hold the scope %d times", holds)
			}
			break
		}
		if holds := w.transport.Holds(res1); holds != 1 {
			t.Fatalf("a watcher that left early still holds: the scope is held %d times", holds)
		}
		outer.close()
		if holds := w.transport.Holds(res1); holds != 0 {
			t.Fatalf("the scope is held %d times after its watchers left", holds)
		}
	})
}

func TestAReadGivesWhatTheServiceAnswersNowAndEveryWatcherIsGivenItToo(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newLiveWorld(t, liveSetup{window: time.Millisecond})
		channel := bus.BrowseResourceRequested.Request().Channel()
		w.transport.QueueReply(channel, resourceAnswer("first"), resourceAnswer("second"))
		res1 := resourceOf(t, "res-1")
		live := watch(t, w.client.Browse.Resource(res1))
		if first := valueIn[api.ResourceDescriptor](t, untilReady(t, live)); first.Name != "first" {
			t.Fatalf("the watcher was shown %q, want first", first.Name)
		}
		// A read asks, whatever is held.
		read, err := w.client.Browse.Resource(res1).Fresh(context.Background())
		if err != nil || read.Name != "second" {
			t.Fatalf("the read gave %q, %v", read.Name, err)
		}
		if second := valueIn[api.ResourceDescriptor](t, live.now(t)); second.Name != "second" {
			t.Fatalf("the watcher was shown %q, want second", second.Name)
		}
		// And fails with the failure it meets, which no watcher is shown: the value stays.
		w.refuse(channel)
		var refused *xynolog.BusRequestError
		if _, err := w.client.Browse.Resource(res1).Fresh(context.Background()); !errors.As(err, &refused) {
			t.Fatalf("the read failed with %v, want the service's refusal", err)
		}
		live.nothingMore(t)
		if asked := len(requestsOn(w.transport, channel)); asked != 3 {
			t.Fatalf("asked %d times, want 3", asked)
		}
	})
}

func TestInvalidatingAQueryAsksAgainAndShowsItsValueMeanwhile(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newLiveWorld(t, liveSetup{window: time.Millisecond})
		live := watch(t, w.client.Browse.EntityTypes())
		if types := valueIn[[]string](t, untilReady(t, live)); !slices.Equal(types, []string{"Person"}) {
			t.Fatalf("the watcher was shown %v", types)
		}
		channel := bus.BrowseEntityTypesRequested.Request().Channel()
		w.transport.QueueReply(channel, json.RawMessage(`{"entityTypes":["Person","Place"]}`))
		w.client.Browse.EntityTypes().Invalidate()
		if types := valueIn[[]string](t, live.now(t)); !slices.Equal(types, []string{"Person", "Place"}) {
			t.Fatalf("the watcher was shown %v", types)
		}
		if asked := len(requestsOn(w.transport, channel)); asked != 2 {
			t.Fatalf("asked %d times, want 2", asked)
		}
	})
}

func TestAResourcesAnnotationsAreTheListAndAListOrASearchIsOneQueryPerSetOfFilters(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newLiveWorld(t, liveSetup{window: time.Millisecond})
		c := w.client
		listed, err := c.Browse.Annotations(resourceOf(t, "res-1")).Fresh(context.Background())
		if err != nil || len(listed) != 1 || listed[0].Id.String() != "ann-1" {
			t.Fatalf("the annotations are %v, %v", listed, err)
		}

		archived, person := true, "Person"
		for _, filters := range []api.BrowseResourcesRequest{{}, {Limit: new(100)}, {Archived: &archived}, {EntityType: &person}, {Limit: new(5)}} {
			watch(t, c.Browse.Resources(&filters)).now(t)
		}
		lists := bus.BrowseResourcesRequested.Request().Channel()
		waitUntil(t, "the lists asked for", 2*time.Second, func() bool { return len(requestsOn(w.transport, lists)) >= 5 })
		time.Sleep(settling)
		// What is not stated is not sent: stating a limit is another list than
		// stating none.
		asked := payloadsOn(w.transport, lists)
		slices.Sort(asked)
		want := []string{`{"archived":true}`, `{"entityType":"Person"}`, `{"limit":100}`, `{"limit":5}`, `{}`}
		if !slices.Equal(asked, want) {
			t.Fatalf("the lists asked for are %v, want %v", asked, want)
		}

		searches := bus.MatchResourcesRequested.Request().Channel()
		notArchived := false
		watch(t, c.Match.Resources("a", nil)).now(t)
		waitUntil(t, "the first search", 2*time.Second, func() bool { return len(requestsOn(w.transport, searches)) == 1 })
		watch(t, c.Match.Resources("a", nil)).now(t)
		watch(t, c.Match.Resources("b", &api.ResourceSearchFilters{Archived: &notArchived})).now(t)
		waitUntil(t, "the second search", 2*time.Second, func() bool { return len(requestsOn(w.transport, searches)) >= 2 })
		time.Sleep(settling)
		searched := payloadsOn(w.transport, searches)
		if want := []string{`{"search":"a"}`, `{"archived":false,"search":"b"}`}; !slices.Equal(searched, want) {
			t.Fatalf("the searches are %v, want %v", searched, want)
		}
	})
}

// namesOf is each engine as "<provider> <model>".
func namesOf(t *testing.T, engines api.EnginesWithLimits) []string {
	t.Helper()
	var names []string
	for _, each := range engines {
		names = append(names, string(each.Engine.Provider)+" "+each.Engine.Model)
	}
	return names
}

// limitsOf is the context each engine was reported to hold; "none" for one
// with no report.
func limitsOf(engines api.EnginesWithLimits) []string {
	var limits []string
	for _, each := range engines {
		if each.Limits == nil {
			limits = append(limits, "none")
			continue
		}
		limits = append(limits, fmt.Sprint(each.Limits.ContextTokens))
	}
	return limits
}

func TestTheEnginesAreShownAsTheirRequestIsAnsweredAndEachHoldersLimitsAsItReportsThem(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		gemma := `{"provider":"ollama","model":"gemma2:27b"}`
		claude := `{"provider":"anthropic","model":"claude-opus-5-5"}`
		w := newLiveWorld(t, liveSetup{window: time.Millisecond, silent: true})
		live := watch(t, w.client.Browse.Engines())
		isPending(t, live.now(t))
		// The engines are asked for, and each key holder. The holders are asked as the engines' request is sent, so which reaches the transport first is not stated.
		once := map[string]int{}
		for _, channel := range asks[xynolog.CacheQueryEngines] {
			once[channel] = 1
		}
		w.asksCome(t, askedMark{}, once)
		byChannel := map[bus.Channel]xynologtest.RequestLogEntry{}
		for _, request := range w.transport.RequestLog() {
			byChannel[request.Channel] = request
		}
		engines := byChannel[bus.BrowseEnginesRequested.Request().Channel()]
		gather := byChannel[bus.GatherLimitsRequested.Request().Channel()]
		match := byChannel[bus.MatchLimitsRequested.Request().Channel()]

		// A holder that answers before the engines have nothing to be shown on yet.
		answerRequest(w.transport, gather, `{"limits":[{"engine":`+gemma+`,"limits":{"contextTokens":8192,"maxOutputTokens":1}}]}`)
		live.nothingMore(t)

		// The engines are shown when their request is answered, with what has been reported so far: they wait for no holder.
		answerRequest(w.transport, engines, `{"engines":[{"engine":`+gemma+`},{"engine":`+claude+`}]}`)
		shown := valueIn[api.EnginesWithLimits](t, live.now(t))
		if names, limits := namesOf(t, shown), limitsOf(shown); !slices.Equal(names, []string{"ollama gemma2:27b", "anthropic claude-opus-5-5"}) || !slices.Equal(limits, []string{"8192", "none"}) {
			t.Fatalf("shown %v with limits %v", names, limits)
		}

		// A holder that reports later delays only its own engines' limits.
		answerRequest(w.transport, match, `{"limits":[{"engine":`+claude+`,"limits":{"contextTokens":9,"maxOutputTokens":1}}]}`)
		if limits := limitsOf(valueIn[api.EnginesWithLimits](t, live.now(t))); !slices.Equal(limits, []string{"8192", "9"}) {
			t.Fatalf("shown limits %v", limits)
		}

		// Asking again asks for the engines and every holder again, and shows what there is meanwhile.
		again := w.mark()
		w.client.Browse.Engines().Invalidate()
		w.asksCome(t, again, once)
		live.nothingMore(t)
		reasked := map[bus.Channel]xynologtest.RequestLogEntry{}
		for _, request := range w.transport.RequestLog()[again.requests:] {
			reasked[request.Channel] = request
		}

		// A holder that fails reports none: its engines have no limits, and nothing is failed.
		refuseRequest(w.transport, reasked[match.Channel])
		if limits := limitsOf(valueIn[api.EnginesWithLimits](t, live.now(t))); !slices.Equal(limits, []string{"8192", "none"}) {
			t.Fatalf("shown limits %v", limits)
		}
		w.asksCome(t, again, once)

		answerRequest(w.transport, reasked[engines.Channel], `{"engines":[{"engine":`+claude+`}]}`)
		shown = valueIn[api.EnginesWithLimits](t, live.now(t))
		if names, limits := namesOf(t, shown), limitsOf(shown); !slices.Equal(names, []string{"anthropic claude-opus-5-5"}) || !slices.Equal(limits, []string{"none"}) {
			t.Fatalf("shown %v with limits %v", names, limits)
		}
	})
}

func TestEnginesThatFailAreAFailedStateWhateverTheirHoldersReportAndAReadOfThemFails(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newLiveWorld(t, liveSetup{window: time.Millisecond})
		engines := bus.BrowseEnginesRequested.Request().Channel()
		w.refuse(engines)
		if _, err := w.client.Browse.Engines().Fresh(context.Background()); err == nil || codeOf(err) != string(api.BusRequestErrorCodeRejected) {
			t.Fatalf("the read failed with %v, want the engines' refusal", err)
		}
		live := watch(t, w.client.Browse.Engines())
		if failed := failureIn[api.EnginesWithLimits](t, untilFailed(t, live)); codeOf(failed) != string(api.BusRequestErrorCodeRejected) {
			t.Fatalf("the engines failed with %v, want their refusal", failed)
		}
		live.close()
		// A closed client's engines are nobody's to watch.
		w.client.Close()
		watch(t, w.client.Browse.Engines()).ended(t)
	})
}

// keptForAlice is the key of the person a live world's client keeps its
// queries for.
var keptForAlice = xynolog.PersonKey("did:web:example.org:users:alice")

// wholeKeyOf is the key session/stored.json says a kept query of one value
// keeps its entry under, as JSON.
func wholeKeyOf(t *testing.T) json.RawMessage {
	t.Helper()
	stated := protocoldata.LoadSessionStored(protocolroot.Root).WholeKey.Key
	if stated == "" {
		t.Fatal("the table states an empty whole key")
	}
	key, err := json.Marshal(stated)
	if err != nil {
		t.Fatal(err)
	}
	return key
}

// keptOf is the one entry of the document a client keeps of query for Alice
// on kb: its key, and its value.
func keptOf(t *testing.T, storage xynolog.SessionStorage, query xynolog.CacheQuery) (key, value json.RawMessage) {
	t.Helper()
	text, ok := storage.Get(xynolog.CacheKey("kb", keptForAlice, query))
	if !ok {
		t.Fatalf("nothing is kept of %s", query)
	}
	var document struct {
		Version int                 `json:"version"`
		Entries [][]json.RawMessage `json:"entries"`
	}
	if err := json.Unmarshal([]byte(text), &document); err != nil {
		t.Fatal(err)
	}
	if document.Version != 1 || len(document.Entries) != 1 || len(document.Entries[0]) != 3 {
		t.Fatalf("what is kept of %s is %s", query, text)
	}
	return document.Entries[0][0], document.Entries[0][1]
}

// On the test's own clock, which stands still until the test waits: every read
// below is made before the first save is.
func TestAClientKeepsItsSmallQueriesAndTheNextClientShowsThemAtOnceAndAsksForThemAnew(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		storage := xynolog.NewMemoryStorage()
		persistence := &xynolog.CachePersistence{Storage: storage, KbID: "kb", PersonKey: keptForAlice}
		first := newLiveWorld(t, liveSetup{window: time.Millisecond, persistence: persistence})
		c := first.client
		if !c.PersistenceSettled() {
			t.Fatal("a client that has done nothing is not settled")
		}
		for query, each := range eachQuery(t, c) {
			if err := each.read(context.Background()); err != nil {
				t.Fatalf("the read of %s failed: %v", query, err)
			}
		}
		// What it knows is owed to storage until it has stopped changing.
		if c.PersistenceSettled() {
			t.Fatal("a client that owes a save is settled")
		}
		if _, ok := storage.Get(xynolog.CacheKey("kb", keptForAlice, xynolog.CacheQueryResource)); ok {
			t.Fatal("a save was made before the values stopped changing")
		}
		waitUntil(t, "the client settled", 2*time.Second, c.PersistenceSettled)

		// An event about an annotation nobody holds changes nothing the client keeps: nothing is owed.
		first.transport.Deliver(eventOf(t, xynolog.CacheRefreshMarkDeleteOk, "", "res-1", "ann-nobody-holds"))
		synctest.Wait()
		if !c.PersistenceSettled() {
			t.Fatal("an event about an annotation nobody holds owes a save")
		}
		c.Close()

		// Each query the refresh table persists, a document under its own key for the person; no other query is kept.
		for _, query := range xynolog.CacheQueries {
			_, kept := storage.Get(xynolog.CacheKey("kb", keptForAlice, query))
			if persisted := slices.Contains(xynolog.PersistedCacheQueries, query); kept != persisted {
				t.Fatalf("%s is kept: %v; the refresh table persists it: %v", query, kept, persisted)
			}
			if kept {
				keptOf(t, storage, query)
			}
		}
		// As the wire had it: by the wire's names, and without what the knowledge base never said.
		if key, value := keptOf(t, storage, xynolog.CacheQueryResource); !sameJSON(t, key, []byte(`"res-1"`)) || !sameJSON(t, value, []byte(describing("res-1", "A resource"))) {
			t.Fatalf("the resource is kept as %s: %s", key, value)
		}
		listed := `{"annotations":[` + annotating("ann-1", "res-1", "") + `],"total":1}`
		if key, value := keptOf(t, storage, xynolog.CacheQueryAnnotations); !sameJSON(t, key, []byte(`"res-1"`)) || !sameJSON(t, value, []byte(listed)) {
			t.Fatalf("the annotations are kept as %s: %s", key, value)
		}
		wholeKey := wholeKeyOf(t)
		if key, _ := keptOf(t, storage, xynolog.CacheQueryEntityTypes); !sameJSON(t, key, wholeKey) {
			t.Fatalf("the entity types are kept under %s; the table's key is %s", key, wholeKey)
		}

		// The next client of the same knowledge base, over the same storage.
		again := newLiveWorld(t, liveSetup{window: time.Millisecond, persistence: persistence})
		res1 := resourceOf(t, "res-1")
		// Shown at once: no pending before it. And asked for anew, once.
		live := watch(t, again.client.Browse.Resource(res1))
		if shown := valueIn[api.ResourceDescriptor](t, live.now(t)); shown.Name != "A resource" {
			t.Fatalf("the kept resource is shown as %q", shown.Name)
		}
		resource, entityTypes, annotation := asks[xynolog.CacheQueryResource][0], asks[xynolog.CacheQueryEntityTypes][0], asks[xynolog.CacheQueryAnnotation][0]
		again.asksCome(t, askedMark{}, map[string]int{resource: 1})
		types := watch(t, again.client.Browse.EntityTypes())
		if shown := valueIn[[]string](t, types.now(t)); !slices.Equal(shown, []string{"Person"}) {
			t.Fatalf("the kept entity types are shown as %v", shown)
		}
		again.asksCome(t, askedMark{}, map[string]int{resource: 1, entityTypes: 1})
		// An annotation that was kept is asked for anew too, by a request that names its resource.
		one := watch(t, again.client.Browse.Annotation(res1, annotationIdOf(t, "ann-1")))
		valueIn[api.Annotation](t, one.now(t))
		again.asksCome(t, askedMark{}, map[string]int{resource: 1, entityTypes: 1, annotation: 1})
		if asked := payloadsOn(again.transport, bus.Channel(annotation)); asked[0] != `{"annotationId":"ann-1","resourceId":"res-1"}` {
			t.Fatalf("the kept annotation was asked for as %s", asked[0])
		}

		// A client of another knowledge base, or for another person, over the same storage, begins with nothing of this one's.
		other := newLiveWorld(t, liveSetup{window: time.Millisecond, persistence: &xynolog.CachePersistence{Storage: storage, KbID: "another", PersonKey: keptForAlice}, silent: true})
		isPending(t, watch(t, other.client.Browse.Resource(res1)).now(t))
		someoneElse := newLiveWorld(t, liveSetup{window: time.Millisecond, persistence: &xynolog.CachePersistence{Storage: storage, KbID: "kb", PersonKey: xynolog.PersonKey("did:web:example.org:users:bob")}, silent: true})
		isPending(t, watch(t, someoneElse.client.Browse.Resource(res1)).now(t))
	})
}

func TestAClientThatKeepsNothingIsAlwaysSettled(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newLiveWorld(t, liveSetup{window: time.Millisecond})
		read := make(chan error, 1)
		go func() {
			_, err := w.client.Browse.Resource(resourceOf(t, "res-1")).Fresh(context.Background())
			read <- err
		}()
		if !w.client.PersistenceSettled() {
			t.Fatal("a client that keeps nothing is not settled while it reads")
		}
		select {
		case err := <-read:
			if err != nil {
				t.Fatal(err)
			}
		case <-time.After(2 * time.Second):
			t.Fatal("the read did not end")
		}
		if !w.client.PersistenceSettled() {
			t.Fatal("a client that keeps nothing is not settled")
		}
	})
}

func TestAClientIsSettledUnlessAQueryItKeepsIsBeingFetchedOrIsOwedToStorage(t *testing.T) {
	census := newLiveWorld(t, liveSetup{window: time.Millisecond, silent: true})
	if named := slices.Sorted(maps.Keys(eachQuery(t, census.client))); !slices.Equal(named, slices.Sorted(slices.Values(xynolog.CacheQueries))) {
		t.Fatalf("this test names %v, the table %v", named, xynolog.CacheQueries)
	}
	for _, query := range xynolog.CacheQueries {
		t.Run(string(query), func(t *testing.T) {
			synctest.Test(t, func(t *testing.T) {
				w := newLiveWorld(t, liveSetup{window: time.Millisecond, persistence: &xynolog.CachePersistence{Storage: xynolog.NewMemoryStorage(), KbID: "kb", PersonKey: keptForAlice}, silent: true})
				ctx, cancel := context.WithCancel(context.Background())
				defer cancel()
				reading := eachQuery(t, w.client)[query]
				go func() { _ = reading.read(ctx) }()
				waitUntil(t, "the read asked", 2*time.Second, func() bool { return w.askedSince(askedMark{})[asks[query][0]] > 0 })
				// Fetching what it keeps, it is not at rest; fetching what it does not keep, it is.
				if settled, want := w.client.PersistenceSettled(), !slices.Contains(xynolog.PersistedCacheQueries, query); settled != want {
					t.Fatalf("settled is %v while %s is fetched, want %v", settled, query, want)
				}
			})
		})
	}
}

// An event a B19 window owes has not been taken in: while the refresher owes
// a refetch, the client is not settled, though no cache is fetching or owes a
// save.
func TestAClientIsNotSettledWhileItsRefresherOwesARefetch(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		const window = time.Second
		w := newLiveWorld(t, liveSetup{window: window, persistence: &xynolog.CachePersistence{Storage: xynolog.NewMemoryStorage(), KbID: "kb", PersonKey: keptForAlice}})
		c := w.client
		resources := bus.BrowseResourceRequested.Request().Channel()
		asked := func() int { return len(requestsOn(w.transport, resources)) }
		updated := func() { w.transport.Deliver(eventOf(t, xynolog.CacheRefreshYieldUpdated, "", "res-1", "ann-1")) }
		untilReady(t, watch(t, c.Browse.Resource(resourceOf(t, "res-1"))))
		waitUntil(t, "the client settled", 2*time.Second, c.PersistenceSettled)

		// The first refetch runs at once, and opens the window.
		updated()
		waitUntil(t, "the first refetch", time.Second, func() bool { return asked() == 2 })
		waitUntil(t, "the first refetch kept", time.Second, c.PersistenceSettled)
		// The next is owed to the window.
		updated()
		time.Sleep(settling)
		if asked() != 2 {
			t.Fatalf("asked %d resources inside the window, want 2", asked())
		}
		if c.PersistenceSettled() {
			t.Fatal("a client whose refresher owes a refetch is settled")
		}
		// The window closed: what it owed ran, and was kept.
		waitUntil(t, "what the window owed", 2*window, func() bool { return asked() == 3 })
		waitUntil(t, "the client settled", time.Second, c.PersistenceSettled)
	})
}

// notingStorage is storage where a write under key first calls note.
type notingStorage struct {
	xynolog.SessionStorage
	key  string
	note func()
}

func (s *notingStorage) Set(key, value string) error {
	if key == s.key {
		s.note()
	}
	return s.SessionStorage.Set(key, value)
}

// Close reads once, before it disposes anything, whether what is kept is at
// rest (B17). A refetch then owed holds the places back from the saves Close
// makes; a save then owed does not, since Close makes it. The places those
// saves may write are those noted before the reading.
func TestCloseReadsWhetherWhatIsKeptIsAtRestBeforeItDisposesAnything(t *testing.T) {
	const placesKey = "places"
	// Long enough that Close comes before it ends. Each row is on the test's own
	// clock, which nothing moves before Close: no save falls due before it.
	const window = 5 * time.Second
	closed := func(t *testing.T, owing bool) xynolog.SessionStorage {
		storage := xynolog.NewMemoryStorage()
		underneath := &notingStorage{SessionStorage: storage, key: xynolog.CacheKey("kb", keptForAlice, xynolog.CacheQueryResource)}
		places := xynolog.NewCoupledBookmarks(underneath, placesKey)
		// A place noted after Close read the gate: as Close saves the resources.
		noted := false
		underneath.note = func() {
			places.Save(resourceOf(t, "res-2"), "p-res-2-3")
			noted = true
		}
		w := newLiveWorld(t, liveSetup{window: window, persistence: &xynolog.CachePersistence{Storage: places.Storage(), KbID: "kb", PersonKey: keptForAlice}})
		places.CoupleTo(w.client)
		resources := bus.BrowseResourceRequested.Request().Channel()
		updated := func() { w.transport.Deliver(eventOf(t, xynolog.CacheRefreshYieldUpdated, "", "res-1", "ann-1")) }
		watched := watch(t, w.client.Browse.Resource(resourceOf(t, "res-1")))
		untilReady(t, watched)
		if owing {
			// The first refetch runs at once, and opens the window; its answer is
			// the watcher's next value, so nothing is in flight after it.
			updated()
			untilReady(t, watched)
			// The next is owed to the window.
			updated()
			synctest.Wait()
			if asked := len(requestsOn(w.transport, resources)); asked != 2 {
				t.Fatalf("asked %d resources, want 2: the second refetch is not owed", asked)
			}
		}
		places.Save(resourceOf(t, "res-1"), "p-res-1-7")
		w.client.Close()
		if !noted {
			t.Fatal("Close saved no resource")
		}
		return storage
	}

	t.Run("a refetch owed holds the places back", func(t *testing.T) {
		synctest.Test(t, func(t *testing.T) {
			storage := closed(t, true)
			keptOf(t, storage, xynolog.CacheQueryResource)
			if kept, ok := storage.Get(placesKey); ok {
				t.Fatalf("the places were written while a refetch was owed: %s", kept)
			}
		})
	})
	t.Run("with nothing in flight or owed the places noted before are written", func(t *testing.T) {
		synctest.Test(t, func(t *testing.T) {
			storage := closed(t, false)
			keptOf(t, storage, xynolog.CacheQueryResource)
			kept, ok := storage.Get(placesKey)
			if !ok || !sameJSON(t, []byte(kept), []byte(`{"res-1":"p-res-1-7"}`)) {
				t.Fatalf("the places kept are %q, %v: only res-1's was noted before Close read the gate", kept, ok)
			}
		})
	})
}
