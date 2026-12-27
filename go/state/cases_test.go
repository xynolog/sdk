package state_test

// The state units against client/state-units.json.
//
// Each case is run as the table states it: its units are built over a
// scripted transport, driven step by step, and held to what the case says they
// hold and said. What the table may say is held by
// .github/scripts/checks/check-state-unit-cases.mjs; what a case cannot say, the axioms,
// each unit's own test holds.
//
// Each case runs in a testing/synctest bubble of its own: a settle is
// synctest.Wait, and a pass moves the bubble's clock. The bubble's goroutines
// run beside the one that performs the steps, so a request is answered only
// as a step settles: a check that lets nothing run first is then of what the
// step before it left.

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"iter"
	"maps"
	"reflect"
	"slices"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"testing/synctest"
	"time"
	"unicode"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/internal/timing"
	"github.com/xynolog/sdk/go/protocoldata"
	"github.com/xynolog/sdk/go/state"
	"github.com/xynolog/sdk/go/xynologtest"
)

// ── The tables ──────────────────────────────────────────────────────────

// casesToRun is every case of the table, and the table's fixtures, by name.
func casesToRun(t *testing.T) ([]protocoldata.ClientStateUnitsCasesItem, map[string]any) {
	t.Helper()
	table := protocoldata.LoadClientStateUnits(protocolroot.Root)
	if len(table.Cases) == 0 {
		t.Fatal("the table has no case")
	}
	fixtures, err := decoded[map[string]any](table.Fixtures)
	if err != nil {
		t.Fatal(err)
	}
	return table.Cases, fixtures
}

// ── What a case states ──────────────────────────────────────────────────

// resolved is value with each {"$fixture": name} replaced by the table's
// fixture.
func resolved(fixtures map[string]any, value any) (any, error) {
	switch value := value.(type) {
	case []any:
		items := make([]any, len(value))
		for i, item := range value {
			resolvedItem, err := resolved(fixtures, item)
			if err != nil {
				return nil, err
			}
			items[i] = resolvedItem
		}
		return items, nil
	case map[string]any:
		if name, ok := value["$fixture"].(string); ok && len(value) == 1 {
			fixture, ok := fixtures[name]
			if !ok {
				return nil, fmt.Errorf("the table has no fixture %s", name)
			}
			return resolved(fixtures, fixture)
		}
		members := map[string]any{}
		for key, item := range value {
			resolvedItem, err := resolved(fixtures, item)
			if err != nil {
				return nil, err
			}
			members[key] = resolvedItem
		}
		return members, nil
	default:
		return value, nil
	}
}

// resolvedOf is a value the table states as JSON, read, with each
// {"$fixture": name} replaced by the table's fixture.
func resolvedOf(fixtures map[string]any, stated json.RawMessage) (any, error) {
	var value any
	if err := json.Unmarshal(stated, &value); err != nil {
		return nil, err
	}
	return resolved(fixtures, value)
}

// decoded is a stated value read as T, as the wire reads it.
func decoded[T any](value any) (T, error) {
	var read T
	text, err := json.Marshal(value)
	if err != nil {
		return read, err
	}
	err = json.Unmarshal(text, &read)
	return read, err
}

// durationOf is a duration as the table states it: milliseconds, or a
// timing of client/timing.json, scaled by `times` and moved by `plusMs`.
func durationOf(stated protocoldata.ClientStateUnitsPass) (time.Duration, error) {
	switch {
	case stated.Integer != nil:
		return time.Duration(*stated.Integer) * time.Millisecond, nil
	case stated.Object != nil:
		base, err := timingNamed(stated.Object.Timing)
		if err != nil {
			return 0, err
		}
		times, plus := 1.0, 0.0
		if stated.Object.Times != nil {
			times = *stated.Object.Times
		}
		if stated.Object.PlusMs != nil {
			plus = float64(*stated.Object.PlusMs)
		}
		return time.Duration(float64(base)*times + plus*float64(time.Millisecond)), nil
	default:
		return 0, errors.New("a duration of no member the table's model states")
	}
}

// timingValues is each value client/timing.json states, by its row's name.
var timingValues = sync.OnceValue(func() map[string]protocoldata.ClientTimingItemValue {
	values := map[string]protocoldata.ClientTimingItemValue{}
	for _, row := range protocoldata.LoadClientTiming(protocolroot.Root).Timing {
		values[row.Name] = row.Value
	}
	return values
})

// timingNamed is the duration the timing table states under name.
func timingNamed(name string) (time.Duration, error) {
	value, stated := timingValues()[name]
	if !strings.HasSuffix(name, "Ms") || !stated || value.Integer == nil {
		return 0, fmt.Errorf("%s is no duration of the timing table", name)
	}
	return time.Duration(*value.Integer) * time.Millisecond, nil
}

// goName is a name as the table spells it, as Go spells it.
func goName(name string) string {
	runes := []rune(name)
	runes[0] = unicode.ToUpper(runes[0])
	return string(runes)
}

// tableName is a name as Go spells it, as the table spells it.
func tableName(name string) string {
	runes := []rune(name)
	runes[0] = unicode.ToLower(runes[0])
	return string(runes)
}

// ── The transport ───────────────────────────────────────────────────────

// never answers nothing: the reply it makes is dropped on its way, and a
// step answers instead.
func never(bus.Channel, json.RawMessage) (json.RawMessage, error) { return nil, nil }

// jobs answers a job's creation and its status, and refuses the rest by
// name.
func jobs(operation bus.Channel, payload json.RawMessage) (json.RawMessage, error) {
	switch operation {
	case "job:create":
		return json.RawMessage(`{"jobId":"job-1"}`), nil
	case "job:status-requested":
		return json.RawMessage(`{"status":"running","metadata":{"id":"job-1","type":"mark","userId":"did:web:example.org:users:alice","created":"2026-10-01T00:00:00.000Z","revision":2,"retryCount":0,"maxRetries":1},"params":{"resourceId":"res-1"},"startedAt":"2026-10-01T00:00:01.000Z","progress":{}}`), nil
	default:
		return xynologtest.RefuseUnscriptedOperation(operation, payload)
	}
}

// transportOf is the transport a case states. Its stream carries what a
// client's does: the replies and the broadcasts, never the requests.
func transportOf(fixtures map[string]any, stated protocoldata.ClientStateUnitsTransport) (*xynologtest.FaultyTransport, error) {
	config := xynologtest.FaultyConfig{Channels: bus.BridgedChannels}
	if stated.DelayMs != nil {
		config.Schedule = []xynologtest.FaultAction{xynologtest.Delay{For: time.Duration(*stated.DelayMs) * time.Millisecond}}
	}
	switch stated.Answers {
	case protocoldata.ClientStateUnitsAnswersNever:
		if stated.DelayMs != nil {
			return nil, errors.New("a transport that never answers holds no reply")
		}
		config.Schedule = []xynologtest.FaultAction{xynologtest.DropReply{}}
		config.MakeResponse = never
	case protocoldata.ClientStateUnitsAnswersRefuses:
	case protocoldata.ClientStateUnitsAnswersJobs:
		config.MakeResponse = jobs
	default:
		return nil, fmt.Errorf("no transport answers %q", stated.Answers)
	}
	transport := xynologtest.NewFaultyTransport(config)
	if stated.Replies == nil {
		return transport, nil
	}
	for operation, responses := range *stated.Replies {
		for _, response := range responses {
			text, err := jsonOf(fixtures, response)
			if err != nil {
				return nil, err
			}
			transport.QueueReply(bus.Channel(operation), text)
		}
	}
	return transport, nil
}

// unanswered is the requests that reached the gateway and wait for a step that
// settles to have their answer.
type unanswered struct {
	mu      sync.Mutex
	waiting []chan struct{}
	// passing is whether the clock is moving, and each request is answered as
	// it comes.
	passing bool
}

// wait is what the transport asks before it answers a request, whatever its
// answer is: it comes back once the request may be answered, and refuses none.
func (u *unanswered) wait(bus.Channel, json.RawMessage) json.RawMessage {
	u.mu.Lock()
	if u.passing {
		u.mu.Unlock()
		return nil
	}
	answered := make(chan struct{})
	u.waiting = append(u.waiting, answered)
	u.mu.Unlock()
	<-answered
	return nil
}

// next lets the request that has waited longest be answered; false when none
// waits.
func (u *unanswered) next() bool {
	u.mu.Lock()
	defer u.mu.Unlock()
	if len(u.waiting) == 0 {
		return false
	}
	close(u.waiting[0])
	u.waiting = u.waiting[1:]
	return true
}

func (u *unanswered) pass(passing bool) {
	u.mu.Lock()
	defer u.mu.Unlock()
	u.passing = passing
}

// settle lets what is ready run, and what that makes ready, until nothing
// more is: every request has had its answer.
func (u *unanswered) settle() {
	for synctest.Wait(); u.next(); synctest.Wait() {
	}
}

// jsonOf is a stated value, its fixtures resolved, as JSON.
func jsonOf(fixtures map[string]any, stated json.RawMessage) (json.RawMessage, error) {
	value, err := resolvedOf(fixtures, stated)
	if err != nil {
		return nil, err
	}
	return json.Marshal(value)
}

// ── The search a pipeline searches with ─────────────────────────────────

// searches is what a case's search pipeline searches with: it records each
// query it is asked, and gives each the answers a step gives it.
type searches struct {
	mu    sync.Mutex
	asked []asked
}

type asked struct {
	query   string
	answers chan searchAnswer
}

type searchAnswer struct {
	results []string
	known   bool
}

func (s *searches) search(ctx context.Context, query string) iter.Seq2[[]string, bool] {
	answers := make(chan searchAnswer, 16)
	s.mu.Lock()
	s.asked = append(s.asked, asked{query: query, answers: answers})
	s.mu.Unlock()
	return func(yield func([]string, bool) bool) {
		for {
			select {
			case <-ctx.Done():
				return
			case answer := <-answers:
				if !yield(answer.results, answer.known) {
					return
				}
			}
		}
	}
}

// answer gives the nth query an answer. One that was abandoned has nobody to
// give it to.
func (s *searches) answer(nth int, answer searchAnswer) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	if nth >= len(s.asked) {
		return fmt.Errorf("query #%d was not asked", nth)
	}
	s.asked[nth].answers <- answer
	return nil
}

func (s *searches) queries() []string {
	s.mu.Lock()
	defer s.mu.Unlock()
	queries := []string{}
	for _, one := range s.asked {
		queries = append(queries, one.query)
	}
	return queries
}

// ── How this SDK makes each unit, and calls its methods ─────────────────

// run is one case being played.
type run struct {
	fixtures  map[string]any
	client    *xynolog.Client
	transport *xynologtest.FaultyTransport
	requests  *unanswered
	searches  *searches
	kind      string
	units     map[string]xynolog.StateUnit

	mu    sync.Mutex
	heard []xynolog.Frame
	// told is how much of what was heard has been checked.
	told int
}

// madeResource is the resource a case makes a unit of.
func madeResource(made protocoldata.ClientStateUnitsMadeValue) (api.ResourceId, error) {
	if made.ResourceId == nil {
		return api.ResourceId{}, errors.New("the unit is made from no resourceId")
	}
	return api.ParseResourceId(*made.ResourceId)
}

// makers is how this SDK makes each unit it has, from the client and what the
// case makes it from.
var makers = map[string]func(r *run, made protocoldata.ClientStateUnitsMadeValue) (xynolog.StateUnit, error){
	"match": func(r *run, _ protocoldata.ClientStateUnitsMadeValue) (xynolog.StateUnit, error) {
		return state.NewMatchStateUnit(r.client), nil
	},
	"beckon": func(r *run, made protocoldata.ClientStateUnitsMadeValue) (xynolog.StateUnit, error) {
		resource, err := madeResource(made)
		if err != nil {
			return nil, err
		}
		return state.NewBeckonStateUnit(r.client, resource), nil
	},
	"hoverDwell": func(r *run, made protocoldata.ClientStateUnitsMadeValue) (xynolog.StateUnit, error) {
		if made.DelayMs == nil {
			return nil, errors.New("a hoverDwell unit is made from its delayMs")
		}
		delay, err := durationOf(*made.DelayMs)
		if err != nil {
			return nil, err
		}
		// A hover's payload is an annotation's id, which always writes: an error is this run broken.
		say := func(annotationID *api.AnnotationId) {
			if err := r.client.Beckon.Hover(annotationID); err != nil {
				panic(err)
			}
		}
		return state.NewHoverDwell(say, delay), nil
	},
	"gather": func(r *run, made protocoldata.ClientStateUnitsMadeValue) (xynolog.StateUnit, error) {
		resource, err := madeResource(made)
		if err != nil {
			return nil, err
		}
		return state.NewGatherStateUnit(r.client, resource), nil
	},
	"search": func(r *run, made protocoldata.ClientStateUnitsMadeValue) (xynolog.StateUnit, error) {
		debounce := timing.SearchDebounce
		if made.DebounceMs != nil {
			debounce = time.Duration(*made.DebounceMs) * time.Millisecond
		}
		initial := ""
		if made.InitialQuery != nil {
			initial = *made.InitialQuery
		}
		return state.NewSearchPipeline(r.searches.search, debounce, initial), nil
	},
	"yield": func(r *run, made protocoldata.ClientStateUnitsMadeValue) (xynolog.StateUnit, error) {
		if made.Locale == nil {
			return nil, errors.New("a yield unit is made from its locale")
		}
		return state.NewYieldStateUnit(r.client, *made.Locale), nil
	},
	"mark": func(r *run, made protocoldata.ClientStateUnitsMadeValue) (xynolog.StateUnit, error) {
		resource, err := madeResource(made)
		if err != nil {
			return nil, err
		}
		return state.NewMarkStateUnit(r.client, resource), nil
	},
	"jobs": func(r *run, made protocoldata.ClientStateUnitsMadeValue) (xynolog.StateUnit, error) {
		if made.ResourceId == nil {
			return state.NewJobsStateUnit(r.client, nil), nil
		}
		resource, err := madeResource(made)
		if err != nil {
			return nil, err
		}
		return state.NewJobsStateUnit(r.client, &resource), nil
	},
	"sessionSignals": func(*run, protocoldata.ClientStateUnitsMadeValue) (xynolog.StateUnit, error) {
		return xynolog.NewSessionSignals(), nil
	},
}

// invoker is a unit's method as a case calls it: the arguments it takes, by
// the names the table gives them, and the call.
type invoker struct {
	takes []string
	call  func(unit xynolog.StateUnit, args map[string]any) error
}

// takes is the argument named name, read as T.
func takes[T any](args map[string]any, name string) (T, error) {
	stated, ok := args[name]
	if !ok {
		var none T
		return none, fmt.Errorf("the call states no %s", name)
	}
	return decoded[T](stated)
}

// invokers is each method a case calls, by its unit and its name.
var invokers = map[string]invoker{
	"mark.requestDelegate": {[]string{"params"}, func(unit xynolog.StateUnit, args map[string]any) error {
		params, err := takes[api.MarkJobParams](args, "params")
		if err == nil {
			unit.(*state.MarkStateUnit).RequestDelegate(params)
		}
		return err
	}},
	"mark.cancelPending": {nil, func(unit xynolog.StateUnit, _ map[string]any) error {
		unit.(*state.MarkStateUnit).CancelPending()
		return nil
	}},
	"mark.dismissProgress": {nil, func(unit xynolog.StateUnit, _ map[string]any) error {
		unit.(*state.MarkStateUnit).DismissProgress()
		return nil
	}},
	"yield.generate": {[]string{"params", "stallDeadlineMs"}, func(unit xynolog.StateUnit, args map[string]any) error {
		params, err := takes[api.GenerationJobParams](args, "params")
		if err != nil {
			return err
		}
		var stallMs *int
		if stated, ok := args["stallDeadlineMs"]; ok {
			deadline, err := decoded[protocoldata.ClientStateUnitsPass](stated)
			if err != nil {
				return err
			}
			stall, err := durationOf(deadline)
			if err != nil {
				return err
			}
			stallMs = new(int(stall.Milliseconds()))
		}
		unit.(*state.YieldStateUnit).Generate(params, stallMs)
		return nil
	}},
	"yield.dismissProgress": {nil, func(unit xynolog.StateUnit, _ map[string]any) error {
		unit.(*state.YieldStateUnit).DismissProgress()
		return nil
	}},
	"gather.gatherAnnotation": {[]string{"annotationId", "options"}, func(unit xynolog.StateUnit, args map[string]any) error {
		annotation, err := takes[api.AnnotationId](args, "annotationId")
		if err != nil {
			return err
		}
		var options *api.GatherAnnotationOptions
		if stated, ok := args["options"]; ok {
			decodedOptions, err := decoded[api.GatherAnnotationOptions](stated)
			if err != nil {
				return err
			}
			options = &decodedOptions
		}
		unit.(*state.GatherStateUnit).GatherAnnotation(annotation, options)
		return nil
	}},
	"gather.gatherResource": {[]string{"resourceId"}, func(unit xynolog.StateUnit, args map[string]any) error {
		resource, err := takes[api.ResourceId](args, "resourceId")
		if err == nil {
			unit.(*state.GatherStateUnit).GatherResource(resource, nil)
		}
		return err
	}},
	"beckon.focus": {[]string{"annotationId"}, func(unit xynolog.StateUnit, args map[string]any) error {
		annotation, err := takes[api.AnnotationId](args, "annotationId")
		if err == nil {
			unit.(*state.BeckonStateUnit).Focus(annotation)
		}
		return err
	}},
	"hoverDwell.enter": {[]string{"annotationId"}, func(unit xynolog.StateUnit, args map[string]any) error {
		annotation, err := takes[api.AnnotationId](args, "annotationId")
		if err == nil {
			unit.(*state.HoverDwell).Enter(annotation)
		}
		return err
	}},
	"hoverDwell.leave": {nil, func(unit xynolog.StateUnit, _ map[string]any) error {
		unit.(*state.HoverDwell).Leave()
		return nil
	}},
	"search.setQuery": {[]string{"value"}, func(unit xynolog.StateUnit, args map[string]any) error {
		value, err := takes[string](args, "value")
		if err == nil {
			unit.(*state.SearchPipeline[string]).SetQuery(value)
		}
		return err
	}},
	"sessionSignals.notifySessionEnded": {[]string{"reason"}, func(unit xynolog.StateUnit, args map[string]any) error {
		reason, err := takes[api.SessionEndReason](args, "reason")
		if err == nil {
			unit.(*xynolog.SessionSignals).NotifySessionEnded(reason)
		}
		return err
	}},
	"sessionSignals.notifyPermissionDenied": {[]string{"detail"}, func(unit xynolog.StateUnit, args map[string]any) error {
		detail, err := takes[*string](args, "detail")
		if err == nil {
			unit.(*xynolog.SessionSignals).NotifyPermissionDenied(detail)
		}
		return err
	}},
	"sessionSignals.notifyKbIdentityConflict": {[]string{"conflict"}, func(unit xynolog.StateUnit, args map[string]any) error {
		conflict, err := takes[api.KbIdentityConflict](args, "conflict")
		if err == nil {
			unit.(*xynolog.SessionSignals).NotifyKbIdentityConflict(conflict)
		}
		return err
	}},
	"sessionSignals.acknowledgeSessionEnded": {nil, func(unit xynolog.StateUnit, _ map[string]any) error {
		unit.(*xynolog.SessionSignals).AcknowledgeSessionEnded()
		return nil
	}},
	"sessionSignals.acknowledgePermissionDenied": {nil, func(unit xynolog.StateUnit, _ map[string]any) error {
		unit.(*xynolog.SessionSignals).AcknowledgePermissionDenied()
		return nil
	}},
	"sessionSignals.acknowledgeKbIdentityConflict": {nil, func(unit xynolog.StateUnit, _ map[string]any) error {
		unit.(*xynolog.SessionSignals).AcknowledgeKbIdentityConflict()
		return nil
	}},
}

// ── What a unit holds, as the wire writes it ────────────────────────────

// watchedOf is the state a unit's member holds, read by the member's name.
func watchedOf(unit xynolog.StateUnit, member string) (reflect.Value, error) {
	method := reflect.ValueOf(unit).MethodByName(goName(member))
	if !method.IsValid() || method.Type().NumIn() != 0 || method.Type().NumOut() != 1 {
		return reflect.Value{}, fmt.Errorf("%T has no state %s", unit, member)
	}
	watched := method.Call(nil)[0]
	if !watched.MethodByName("Value").IsValid() || !watched.MethodByName("Changes").IsValid() {
		return reflect.Value{}, fmt.Errorf("%T's %s is no Watched", unit, member)
	}
	return watched, nil
}

// valueOf is what a state holds now.
func valueOf(watched reflect.Value) any {
	return watched.MethodByName("Value").Call(nil)[0].Interface()
}

// none reports whether a held value holds nothing: nil, or the zero value of
// an id or a motivation.
func none(held any) bool {
	if held == nil {
		return true
	}
	value := reflect.ValueOf(held)
	switch value.Kind() {
	case reflect.Pointer, reflect.Interface, reflect.Map, reflect.Slice:
		if value.IsNil() {
			return true
		}
	}
	if motivation, ok := held.(api.Motivation); ok {
		return motivation == ""
	}
	if id, ok := held.(interface{ IsZero() bool }); ok {
		return id.IsZero()
	}
	return false
}

// writtenError is an error as a case states one: its code and its message.
type writtenError map[string]any

func errorAsWritten(err error) writtenError {
	written := writtenError{"message": err.Error()}
	var coded xynolog.CodedError
	if errors.As(err, &coded) {
		written["code"] = coded.ErrorCode()
	}
	return written
}

// written is what a state holds, as the wire writes it, an error in it as a
// case states one.
func written(held any) (any, error) {
	if none(held) {
		return nil, nil
	}
	switch held := held.(type) {
	case error:
		return errorAsWritten(held), nil
	case api.Motivation:
		return string(held), nil
	case *api.JobsState:
		// It has no wire form, holding an error: it is written by its fields, one that holds nothing left out.
		members := map[string]any{}
		fields := reflect.ValueOf(*held)
		for i := range fields.NumField() {
			field := fields.Field(i).Interface()
			if none(field) {
				continue
			}
			value, err := written(field)
			if err != nil {
				return nil, err
			}
			members[tableName(fields.Type().Field(i).Name)] = value
		}
		return members, nil
	}
	text, err := json.Marshal(held)
	if err != nil {
		return nil, err
	}
	var value any
	err = json.Unmarshal(text, &value)
	return value, err
}

// matches reports whether actual is what expected states: exactly, but where
// $has asks only for some members, and an error only on what is stated of it.
func matches(expected, actual any) bool {
	switch expected := expected.(type) {
	case map[string]any:
		if failure, ok := actual.(writtenError); ok {
			for key, value := range expected {
				if failure[key] != value {
					return false
				}
			}
			return true
		}
		object, ok := actual.(map[string]any)
		if !ok {
			return false
		}
		if has, ok := expected["$has"].(map[string]any); ok && len(expected) == 1 {
			for key, value := range has {
				if got, present := object[key]; !present || !matches(value, got) {
					return false
				}
			}
			return true
		}
		if len(expected) != len(object) {
			return false
		}
		for key, value := range expected {
			if got, present := object[key]; !present || !matches(value, got) {
				return false
			}
		}
		return true
	case []any:
		items, ok := actual.([]any)
		if !ok || len(items) != len(expected) {
			return false
		}
		for i := range expected {
			if !matches(expected[i], items[i]) {
				return false
			}
		}
		return true
	default:
		return expected == actual
	}
}

// hasEnded reports whether a reader of watched is given what it holds and
// then ends.
func hasEnded(watched reflect.Value) bool {
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	changes := watched.MethodByName("Changes").Call([]reflect.Value{reflect.ValueOf(ctx)})[0]
	var given atomic.Int32
	yield := reflect.MakeFunc(changes.Type().In(0), func([]reflect.Value) []reflect.Value {
		given.Add(1)
		return []reflect.Value{reflect.ValueOf(true)}
	})
	done := make(chan struct{})
	go func() {
		defer close(done)
		changes.Call([]reflect.Value{yield})
	}()
	synctest.Wait()
	select {
	case <-done:
		return given.Load() == 1
	default:
		cancel()
		<-done
		return false
	}
}

// busEnded reports whether a bus has ended: a reader taken of it now ends at
// once.
func busEnded(b *xynolog.EventBus) bool {
	ctx, cancel := context.WithCancel(context.Background())
	frames := b.FramesAmong(ctx)
	ended := make(chan struct{})
	go func() {
		defer close(ended)
		for range frames {
		}
	}()
	synctest.Wait()
	select {
	case <-ended:
		cancel()
		return true
	default:
		cancel()
		<-ended
		return false
	}
}

// ── A case, played ──────────────────────────────────────────────────────

// play plays a case, inside the bubble its test runs in, and says what it
// found broken.
func play(c protocoldata.ClientStateUnitsCasesItem, fixtures map[string]any) (failure error) {
	transport, err := transportOf(fixtures, c.Transport)
	if err != nil {
		return err
	}
	requests := &unanswered{}
	transport.RefuseWhen(requests.wait)
	made := xynologtest.NewTestClient(xynologtest.TestClientConfig{Transport: transport, Timing: xynolog.DefaultClientTiming()})
	r := &run{fixtures: fixtures, client: made.Client, transport: transport, requests: requests, searches: &searches{}, kind: c.Unit, units: map[string]xynolog.StateUnit{}}
	listening, stopListening := context.WithCancel(context.Background())
	defer func() {
		for _, unit := range r.units {
			unit.Close()
		}
		stopListening()
		made.Client.Close()
		transport.Close()
		requests.settle()
	}()
	maker, ok := makers[c.Unit]
	if !ok {
		return fmt.Errorf("this SDK makes no %s unit", c.Unit)
	}
	for _, name := range slices.Sorted(maps.Keys(c.Made)) {
		unit, err := maker(r, c.Made[name])
		if err != nil {
			return fmt.Errorf("made.%s: %w", name, err)
		}
		r.units[name] = unit
	}
	if c.Listen != nil && len(*c.Listen) > 0 {
		channels := make([]bus.Channel, len(*c.Listen))
		for i, channel := range *c.Listen {
			channels[i] = bus.Channel(channel)
		}
		// Taken now, before anything runs, so what is said from the moment the units are made is heard.
		frames := r.client.Bus.FramesAmong(listening, channels...)
		go func() {
			for frame := range frames {
				r.mu.Lock()
				r.heard = append(r.heard, frame)
				r.mu.Unlock()
			}
		}()
	}
	for at, step := range c.Steps {
		if err := r.perform(step); err != nil {
			return fmt.Errorf("steps[%d] %s: %w", at, writtenStep(step), err)
		}
	}
	return nil
}

// writtenStep is a step as the table writes it: the one member it is.
func writtenStep(step protocoldata.ClientStateUnitsStepsItem) string {
	members := reflect.ValueOf(step)
	for i := range members.NumField() {
		if member := members.Field(i); !member.IsNil() {
			written, err := json.Marshal(member.Interface())
			if err != nil {
				return err.Error()
			}
			return string(written)
		}
	}
	return "a step of no member"
}

// requestID is the correlation id the nth request sent on channel carried.
func (r *run) requestID(channel string, nth int) (*string, error) {
	var sent []xynologtest.RequestLogEntry
	for _, entry := range r.transport.RequestLog() {
		if entry.Channel == bus.Channel(channel) {
			sent = append(sent, entry)
		}
	}
	if nth >= len(sent) {
		return nil, fmt.Errorf("request #%d on %s was not sent", nth, channel)
	}
	return sent[nth].CorrelationId, nil
}

func (r *run) unit(name string) (xynolog.StateUnit, error) {
	unit, ok := r.units[name]
	if !ok {
		return nil, fmt.Errorf("the case made no unit %v", name)
	}
	return unit, nil
}

// frame is a frame a step states.
func (r *run) frame(channel string, payload json.RawMessage, correlationID *string) (xynolog.Frame, error) {
	text, err := jsonOf(r.fixtures, payload)
	if err != nil {
		return xynolog.Frame{}, err
	}
	return xynolog.Frame{Channel: bus.Channel(channel), Envelope: api.Envelope{CorrelationId: correlationID}, Payload: text}, nil
}

// perform performs one step.
func (r *run) perform(step protocoldata.ClientStateUnitsStepsItem) error {
	switch {
	case step.String != nil:
		r.requests.settle()
	case step.Say != nil:
		frame, err := r.frame(step.Say.Say, step.Say.Payload, step.Say.CorrelationId)
		if err != nil {
			return err
		}
		r.client.Bus.Deliver(frame)
	case step.Deliver != nil:
		frame, err := r.frame(step.Deliver.Deliver, step.Deliver.Payload, step.Deliver.CorrelationId)
		if err != nil {
			return err
		}
		r.transport.Deliver(frame)
	case step.Answer != nil:
		id, err := r.requestID(step.Answer.Answer, step.Answer.Nth)
		if err != nil {
			return err
		}
		frame, err := r.frame(step.Answer.Reply, step.Answer.Payload, id)
		if err != nil {
			return err
		}
		r.transport.Deliver(frame)
	case step.Invoke != nil:
		return r.invoke(*step.Invoke)
	case step.Pass != nil:
		passing, err := durationOf(step.Pass.Pass)
		if err != nil {
			return err
		}
		// What is ready runs at the time it became ready, before the clock moves; what falls due runs to its end.
		r.requests.settle()
		r.requests.pass(true)
		time.Sleep(passing)
		synctest.Wait()
		r.requests.pass(false)
	case step.Dispose != nil:
		unit, err := r.unit(step.Dispose.Dispose)
		if err != nil {
			return err
		}
		unit.Close()
	case step.Reopen != nil:
		r.transport.SetState(api.ConnectionStateReconnecting)
		r.transport.SetState(api.ConnectionStateOpen)
	case step.AnswerSearch != nil:
		if step.AnswerSearch.Results == nil {
			return r.searches.answer(step.AnswerSearch.AnswerSearch, searchAnswer{})
		}
		return r.searches.answer(step.AnswerSearch.AnswerSearch, searchAnswer{results: *step.AnswerSearch.Results, known: true})
	case step.Searched != nil:
		if asked := r.searches.queries(); !slices.Equal(asked, step.Searched.Searched) {
			return fmt.Errorf("the search was asked %q", asked)
		}
	case step.Expect != nil:
		return r.expect(step.Expect.Expect)
	case step.SentPayloads != nil:
		return r.sentPayloads(step.SentPayloads.Sent, step.SentPayloads.Payloads)
	case step.SentCount != nil:
		sent, err := r.sentOn(step.SentCount.Sent)
		if err != nil {
			return err
		}
		if len(sent) != step.SentCount.Count {
			return fmt.Errorf("%d requests were sent on %s, not %v", len(sent), step.SentCount.Sent, step.SentCount.Count)
		}
	case step.NothingSent != nil:
		if sent := r.transport.RequestLog(); len(sent) != 0 {
			return fmt.Errorf("requests were sent: %v", sent)
		}
	case step.Heard != nil:
		return r.heardSince(step.Heard.Heard)
	case step.Ended != nil:
		return r.ended(step.Ended.Ended)
	case step.BusDestroyed != nil:
		r.requests.settle()
		if ended := busEnded(r.client.Bus); ended != step.BusDestroyed.BusDestroyed {
			return fmt.Errorf("the client's bus has ended: %v", ended)
		}
	default:
		return errors.New("no step this runner performs")
	}
	return nil
}

func (r *run) invoke(s protocoldata.ClientStateUnitsInvoke) error {
	call, ok := invokers[r.kind+"."+s.Invoke]
	if !ok {
		return fmt.Errorf("this runner calls no %s.%s", r.kind, s.Invoke)
	}
	unit, err := r.unit(s.Of)
	if err != nil {
		return err
	}
	args := map[string]any{}
	for name, stated := range s.Args {
		if !slices.Contains(call.takes, name) {
			return fmt.Errorf("%s.%s takes no %s", r.kind, s.Invoke, name)
		}
		if args[name], err = resolvedOf(r.fixtures, stated); err != nil {
			return err
		}
	}
	return call.call(unit, args)
}

func (r *run) expect(expected map[string]map[string]json.RawMessage) error {
	for _, name := range slices.Sorted(maps.Keys(expected)) {
		unit, err := r.unit(name)
		if err != nil {
			return err
		}
		members := expected[name]
		for _, member := range slices.Sorted(maps.Keys(members)) {
			watched, err := watchedOf(unit, member)
			if err != nil {
				return err
			}
			want, err := resolvedOf(r.fixtures, members[member])
			if err != nil {
				return err
			}
			got, err := written(valueOf(watched))
			if err != nil {
				return err
			}
			if !matches(want, got) {
				return fmt.Errorf("%s.%s holds %v, not %v", name, member, got, want)
			}
		}
	}
	return nil
}

// sentOn is the payload of each request sent on channel, in order.
func (r *run) sentOn(channel string) ([]any, error) {
	sent := []any{}
	for _, entry := range r.transport.RequestLog() {
		if entry.Channel != bus.Channel(channel) {
			continue
		}
		var payload any
		if err := json.Unmarshal(entry.Payload, &payload); err != nil {
			return nil, err
		}
		sent = append(sent, payload)
	}
	return sent, nil
}

func (r *run) sentPayloads(channel string, payloads []json.RawMessage) error {
	sent, err := r.sentOn(channel)
	if err != nil {
		return err
	}
	want := make([]any, len(payloads))
	for i, payload := range payloads {
		if want[i], err = resolvedOf(r.fixtures, payload); err != nil {
			return err
		}
	}
	if !matches(want, sent) {
		return fmt.Errorf("sent on %s: %v", channel, sent)
	}
	return nil
}

func (r *run) heardSince(wanted []protocoldata.ClientStateUnitsHeardItem) error {
	r.requests.settle()
	r.mu.Lock()
	frames := slices.Clone(r.heard[r.told:])
	r.told = len(r.heard)
	r.mu.Unlock()
	got := make([]string, len(frames))
	for i, frame := range frames {
		correlation := "none"
		if frame.CorrelationId != nil {
			correlation = fmt.Sprintf("%q", *frame.CorrelationId)
		}
		got[i] = fmt.Sprintf("%s %s %s", frame.Channel, frame.Payload, correlation)
	}
	if len(wanted) != len(frames) {
		return fmt.Errorf("heard %v", got)
	}
	for i, frame := range frames {
		want := wanted[i]
		var expectedID *string
		if correlation := want.CorrelationId; correlation != nil {
			switch {
			case correlation.String != nil:
				expectedID = correlation.String
			case correlation.Object != nil:
				var err error
				if expectedID, err = r.requestID(correlation.Object.Sent, correlation.Object.Nth); err != nil {
					return err
				}
			default:
				return errors.New("a correlation id of no member the table's model states")
			}
		}
		payload, err := resolvedOf(r.fixtures, want.Payload)
		if err != nil {
			return err
		}
		var heard any
		if err := json.Unmarshal(frame.Payload, &heard); err != nil {
			return err
		}
		if string(frame.Channel) != want.Channel || !matches(payload, heard) || !reflect.DeepEqual(frame.CorrelationId, expectedID) {
			return fmt.Errorf("heard %v", got)
		}
	}
	return nil
}

func (r *run) ended(units map[string][]string) error {
	r.requests.settle()
	for _, name := range slices.Sorted(maps.Keys(units)) {
		unit, err := r.unit(name)
		if err != nil {
			return err
		}
		for _, member := range units[name] {
			watched, err := watchedOf(unit, member)
			if err != nil {
				return err
			}
			if !hasEnded(watched) {
				return fmt.Errorf("%s.%s has not ended", name, member)
			}
		}
	}
	return nil
}

// ── The tests ───────────────────────────────────────────────────────────

func TestThisSDKMakesEachUnitItHasCasesOfAndNoOther(t *testing.T) {
	cases, _ := casesToRun(t)
	of := map[string]bool{}
	for _, c := range cases {
		of[c.Unit] = true
	}
	// A unit the table states no case of (the cache, whose behaviour its own tables hold) needs no maker here.
	if made := slices.Sorted(maps.Keys(makers)); !slices.Equal(made, slices.Sorted(maps.Keys(of))) {
		t.Fatalf("this runner makes %v; the cases are of %v", made, slices.Sorted(maps.Keys(of)))
	}
}

func TestEveryCaseIsOfAUnitTheNamesTableHas(t *testing.T) {
	units := protocoldata.LoadClientSurface(protocolroot.Root).StateUnits
	if len(units) == 0 {
		t.Fatal("the names table names no state unit")
	}
	named := map[string]bool{}
	for _, row := range units {
		named[row.Unit] = true
	}
	cases, _ := casesToRun(t)
	for _, c := range cases {
		if !named[c.Unit] {
			t.Errorf("%s: %s is of no unit the names table has", c.Unit, c.Case)
		}
	}
}

func TestAUnitDoesWhatItsCaseSays(t *testing.T) {
	cases, fixtures := casesToRun(t)
	for _, c := range cases {
		t.Run(c.Unit+": "+c.Case, func(t *testing.T) {
			synctest.Test(t, func(t *testing.T) {
				if err := play(c, fixtures); err != nil {
					t.Fatal(err)
				}
			})
		})
	}
}

func TestTheRunnerFailsACaseWhoseCheckIsWrong(t *testing.T) {
	cases, fixtures := casesToRun(t)
	index := slices.IndexFunc(cases, func(c protocoldata.ClientStateUnitsCasesItem) bool { return c.Unit == "match" })
	if index < 0 {
		t.Fatal("the table has no match case")
	}
	told := cases[index]
	told.Steps = slices.Clone(told.Steps)
	altered := false
	for i, step := range told.Steps {
		if step.Heard != nil {
			told.Steps[i] = protocoldata.ClientStateUnitsStepsItem{Heard: &protocoldata.ClientStateUnitsHeard{Heard: []protocoldata.ClientStateUnitsHeardItem{}}}
			altered = true
		}
	}
	if !altered {
		t.Fatal("the match case checks nothing it heard")
	}
	var failure error
	synctest.Test(t, func(t *testing.T) { failure = play(told, fixtures) })
	if failure == nil || !strings.Contains(failure.Error(), "heard") {
		t.Fatalf("the runner passed a case whose check is wrong: %v", failure)
	}
}
