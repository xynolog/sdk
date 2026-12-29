package xynolog_test

// The client's surface against client/surface.json, read through
// protocoldata.
//
// Every method the table lists is called as each of its cases states, and
// what the call did first is held to the row. A row with no call here fails,
// and so does a call here with no row: the table and this SDK list the same
// methods.
//
// What a method does first is one of: a request of a bus operation, a frame
// sent over the wire, a frame published on the client's own bus, a call of
// the content transport, a call of the gateway, or reading a channel of the
// client's own bus. A call that waits is run on a goroutine of its own, and
// what it returns is not this test's to judge: a case holds what the call
// did, not what it was answered.

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"iter"
	"reflect"
	"slices"
	"strings"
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

// keyOf is a correlation id, quoted, or "none".
func keyOf(correlationID *string) string {
	if correlationID == nil {
		return "none"
	}
	return fmt.Sprintf("%q", *correlationID)
}

// fixtureNamed is the table's fixture of name.
func fixtureNamed(fixtures protocoldata.ClientSurfaceFixtures, name string) (json.RawMessage, bool) {
	switch name {
	case "context":
		return fixtures.Context, true
	case "selector":
		return fixtures.Selector, true
	}
	return nil, false
}

// resolved is value with each {"$fixture": name} replaced by the table's
// fixture of that name.
func resolved(t *testing.T, fixtures protocoldata.ClientSurfaceFixtures, value json.RawMessage) json.RawMessage {
	t.Helper()
	var decoded any
	if err := json.Unmarshal(value, &decoded); err != nil {
		t.Fatal(err)
	}
	var replace func(any) any
	replace = func(v any) any {
		switch v := v.(type) {
		case map[string]any:
			if name, ok := v["$fixture"].(string); ok && len(v) == 1 {
				fixture, found := fixtureNamed(fixtures, name)
				if !found {
					t.Fatalf("this runner reads no fixture %q", name)
				}
				var f any
				if err := json.Unmarshal(fixture, &f); err != nil {
					t.Fatal(err)
				}
				return f
			}
			out := map[string]any{}
			for k, item := range v {
				out[k] = replace(item)
			}
			return out
		case []any:
			out := make([]any, len(v))
			for i, item := range v {
				out[i] = replace(item)
			}
			return out
		}
		return v
	}
	out, err := json.Marshal(replace(decoded))
	if err != nil {
		t.Fatal(err)
	}
	return out
}

// normal is value as plain JSON values: every number the float it is, however
// it was written, so 200 and 200.0 are one JSON number.
func normal(t *testing.T, value any) any {
	t.Helper()
	encoded, err := json.Marshal(value)
	if err != nil {
		t.Fatal(err)
	}
	var out any
	if err := json.Unmarshal(encoded, &out); err != nil {
		t.Fatal(err)
	}
	return out
}

// args is what a case gives a method, read by name.
type args struct {
	t      *testing.T
	method string
	given  map[string]json.RawMessage
}

func (a args) has(name string) bool {
	raw, ok := a.given[name]
	return ok && string(raw) != "null"
}

func (a args) into(name string, target any) {
	a.t.Helper()
	raw, ok := a.given[name]
	if !ok {
		a.t.Fatalf("%s: the case states no %s", a.method, name)
	}
	if err := json.Unmarshal(raw, target); err != nil {
		a.t.Fatalf("%s: %s: %v", a.method, name, err)
	}
}

func (a args) text(name string) string {
	var s string
	a.into(name, &s)
	return s
}

func (a args) texts(name string) []string {
	var s []string
	a.into(name, &s)
	return s
}

func (a args) rid(name string) api.ResourceId {
	a.t.Helper()
	id, err := api.ParseResourceId(a.text(name))
	if err != nil {
		a.t.Fatal(err)
	}
	return id
}

func (a args) aid(name string) api.AnnotationId {
	a.t.Helper()
	id, err := api.ParseAnnotationId(a.text(name))
	if err != nil {
		a.t.Fatal(err)
	}
	return id
}

func (a args) jid(name string) api.JobId {
	a.t.Helper()
	id, err := api.ParseJobId(a.text(name))
	if err != nil {
		a.t.Fatal(err)
	}
	return id
}

func (a args) cid(name string) api.ConversationId {
	a.t.Helper()
	id, err := api.ParseConversationId(a.text(name))
	if err != nil {
		a.t.Fatal(err)
	}
	return id
}

func (a args) tid(name string) api.TurnId {
	a.t.Helper()
	id, err := api.ParseTurnId(a.text(name))
	if err != nil {
		a.t.Fatal(err)
	}
	return id
}

func (a args) runID(name string) api.RunId {
	a.t.Helper()
	id, err := api.ParseRunId(a.text(name))
	if err != nil {
		a.t.Fatal(err)
	}
	return id
}

// instrument is what the case does the act with, nil when it states none.
func (a args) instrument() *[]api.Instrument {
	a.t.Helper()
	return optional[[]api.Instrument](a, "instrument")
}

// askedOf is whom the case asks for a job by name, nil when it asks nobody.
func (a args) askedOf() *api.UserId {
	a.t.Helper()
	return optional[api.UserId](a, "askedOf")
}

func decodeInto[T any](a args, raw json.RawMessage) T {
	a.t.Helper()
	var value T
	if err := json.Unmarshal(raw, &value); err != nil {
		a.t.Fatalf("%s: %v", a.method, err)
	}
	return value
}

// optional is the value under name as T, nil when the case states none. A
// member T has no field for fails the case: left unsent, it would pass
// unseen.
func optional[T any](a args, name string) *T {
	a.t.Helper()
	if !a.has(name) {
		return nil
	}
	var value T
	decoder := json.NewDecoder(bytes.NewReader(a.given[name]))
	decoder.DisallowUnknownFields()
	if err := decoder.Decode(&value); err != nil {
		a.t.Fatalf("%s: %s: %v", a.method, name, err)
	}
	return &value
}

// statedFile is a file beside a resource's display as a case states it, its
// bytes as text.
type statedFile struct {
	File       string                      `json:"file"`
	Format     string                      `json:"format"`
	Rel        api.AddedRepresentationRole `json:"rel"`
	StorageURI string                      `json:"storageUri"`
	Instrument *[]api.Instrument           `json:"instrument"`
}

func (f statedFile) request() api.PutRepresentationRequest {
	return api.PutRepresentationRequest{File: api.ByteSourceOf([]byte(f.File)), Format: f.Format, Rel: f.Rel, StorageUri: f.StorageURI, Instrument: f.Instrument}
}

// statedAnchoredText is an anchored text as a case states it, its bytes as
// text.
type statedAnchoredText struct {
	File            string            `json:"file"`
	ContentChecksum string            `json:"contentChecksum"`
	Replaces        *string           `json:"replaces"`
	JobID           *api.JobId        `json:"jobId"`
	Attempt         *api.JobAttempt   `json:"attempt"`
	Language        *string           `json:"language"`
	Instrument      *[]api.Instrument `json:"instrument"`
}

// statedWorker is a worker as a case states it: what its program makes of one.
type statedWorker struct {
	Accepts []api.JobFilter      `json:"accepts"`
	Engine  *api.Engine          `json:"engine"`
	Limits  *api.InferenceLimits `json:"limits"`
}

// statedMessage is a turn's message as a case states it, its bytes as text.
type statedMessage struct {
	Name        string            `json:"name"`
	File        string            `json:"file"`
	Format      string            `json:"format"`
	PriorTurnID *api.TurnId       `json:"priorTurnId"`
	RunID       *api.RunId        `json:"runId"`
	Instrument  *[]api.Instrument `json:"instrument"`
}

// statedGivenText is a text a model is given as a case states it, its bytes
// as text.
type statedGivenText struct {
	MadeAs api.GivenTextKind `json:"madeAs"`
	File   string            `json:"file"`
}

// contentOf is the text an upload was given as source.
func contentOf(t *testing.T, why string, source api.ByteSource) string {
	t.Helper()
	produced, ok := source.(api.ProducedBytes)
	if !ok {
		t.Fatalf("%s: the upload's source is a %T, not the produced bytes it was given", why, source)
	}
	opened, err := produced.Open()
	if err != nil {
		t.Fatalf("%s: the upload's source does not open: %v", why, err)
	}
	defer opened.Close()
	content, err := io.ReadAll(opened)
	if err != nil {
		t.Fatalf("%s: the upload's source does not read: %v", why, err)
	}
	return string(content)
}

// givenFile is what an upload was given of a file beside a display, as a case
// states what is sent.
func givenFile(t *testing.T, why string, file api.PutRepresentationRequest) map[string]any {
	t.Helper()
	given := map[string]any{"content": contentOf(t, why, file.File), "format": file.Format, "rel": file.Rel, "storageUri": file.StorageUri}
	if file.Instrument != nil {
		given["instrument"] = *file.Instrument
	}
	return given
}

// call is one method called as a case states: what it does is the test's
// to hold; what it returns, nobody's.
type call func(ctx context.Context, c *xynolog.Client, a args)

func fresh[T any](ctx context.Context, q *xynolog.Cached[T]) { _, _ = q.Fresh(ctx) }

var calls = map[string]call{
	"frame.addEntityType": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Frame.AddEntityType(ctx, a.text("type"), a.instrument())
	},
	"frame.addEntityTypes": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Frame.AddEntityTypes(ctx, a.texts("types"), a.instrument())
	},
	"frame.addTagSchema": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Frame.AddTagSchema(ctx, decodeInto[api.TagSchema](a, a.given["schema"]), a.instrument())
	},
	"browse.resource": func(ctx context.Context, c *xynolog.Client, a args) {
		fresh(ctx, c.Browse.Resource(a.rid("resourceId")))
	},
	"browse.resources": func(ctx context.Context, c *xynolog.Client, a args) {
		fresh(ctx, c.Browse.Resources(optional[api.BrowseResourcesRequest](a, "filters")))
	},
	"browse.conversations": func(ctx context.Context, c *xynolog.Client, a args) {
		fresh(ctx, c.Browse.Conversations(optional[api.BrowseConversationsRequest](a, "filters")))
	},
	"browse.conversation": func(ctx context.Context, c *xynolog.Client, a args) {
		fresh(ctx, c.Browse.Conversation(a.cid("conversationId")))
	},
	"browse.conversationRun": func(ctx context.Context, c *xynolog.Client, a args) {
		fresh(ctx, c.Browse.ConversationRun(a.cid("conversationId"), a.runID("runId")))
	},
	"browse.annotations": func(ctx context.Context, c *xynolog.Client, a args) {
		fresh(ctx, c.Browse.Annotations(a.rid("resourceId")))
	},
	"browse.annotation": func(ctx context.Context, c *xynolog.Client, a args) {
		fresh(ctx, c.Browse.Annotation(a.rid("resourceId"), a.aid("annotationId")))
	},
	"browse.profiles": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Browse.Profiles(ctx, optional[[]api.UserId](a, "dids"))
	},
	"browse.entityTypes": func(ctx context.Context, c *xynolog.Client, a args) { fresh(ctx, c.Browse.EntityTypes()) },
	"browse.tagSchemas":  func(ctx context.Context, c *xynolog.Client, a args) { fresh(ctx, c.Browse.TagSchemas()) },
	"browse.engines":     func(ctx context.Context, c *xynolog.Client, a args) { fresh(ctx, c.Browse.Engines()) },
	"browse.events": func(ctx context.Context, c *xynolog.Client, a args) {
		fresh(ctx, c.Browse.Events(a.rid("resourceId")))
	},
	"browse.resourceContent": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Browse.ResourceContent(ctx, a.rid("resourceId"))
	},
	"browse.resourceGraph": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Browse.ResourceGraph(ctx, a.rid("resourceId"))
	},
	"browse.resourceAnchoredText": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Browse.ResourceAnchoredText(ctx, a.rid("resourceId"))
	},
	"browse.resourceRepresentation": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Browse.ResourceRepresentation(ctx, a.rid("resourceId"), optional[string](a, "checksum"))
	},
	"browse.resourceRepresentationStream": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Browse.ResourceRepresentationStream(ctx, a.rid("resourceId"), optional[string](a, "checksum"))
	},
	"browse.resourceEvents": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Browse.ResourceEvents(ctx, a.rid("resourceId"))
	},
	"browse.annotationHistory": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Browse.AnnotationHistory(ctx, a.rid("resourceId"), a.aid("annotationId"))
	},
	"browse.files": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Browse.Files(ctx, optional[string](a, "dirPath"), optional[api.BrowseDirectoryRequestSort](a, "sort"))
	},
	"browse.kb": func(ctx context.Context, c *xynolog.Client, a args) { _, _ = c.Browse.Kb(ctx) },
	"browse.click": func(_ context.Context, c *xynolog.Client, a args) {
		_ = c.Browse.Click(a.aid("annotationId"), optional[api.AnchorRect](a, "anchorRect"))
	},
	"browse.openResource":   func(_ context.Context, c *xynolog.Client, a args) { _ = c.Browse.OpenResource(a.rid("resourceId")) },
	"browse.resourceViewed": func(_ context.Context, c *xynolog.Client, a args) { _ = c.Browse.ResourceViewed(a.rid("resourceId")) },
	"mark.annotation": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Mark.Annotation(ctx, decodeInto[api.MarkAnnotationRequest](a, a.given["input"]), a.instrument())
	},
	"mark.delete": func(ctx context.Context, c *xynolog.Client, a args) {
		_ = c.Mark.Delete(ctx, a.rid("resourceId"), a.aid("annotationId"), a.instrument())
	},
	"mark.archive": func(ctx context.Context, c *xynolog.Client, a args) {
		_ = c.Mark.Archive(ctx, a.rid("resourceId"), a.instrument())
	},
	"mark.unarchive": func(ctx context.Context, c *xynolog.Client, a args) {
		_ = c.Mark.Unarchive(ctx, a.rid("resourceId"), a.instrument())
	},
	"mark.updateEntityTypes": func(ctx context.Context, c *xynolog.Client, a args) {
		_ = c.Mark.UpdateEntityTypes(ctx, a.rid("resourceId"), a.texts("current"), a.texts("updated"), a.instrument())
	},
	"mark.nameConversation": func(ctx context.Context, c *xynolog.Client, a args) {
		_ = c.Mark.NameConversation(ctx, a.cid("conversationId"), a.text("name"), a.instrument())
	},
	"mark.delegate": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Mark.Delegate(a.rid("resourceId"), decodeInto[api.MarkJobParams](a, a.given["params"]), a.askedOf()).Wait(ctx)
	},
	"mark.request": func(_ context.Context, c *xynolog.Client, a args) {
		_ = c.Mark.Request(a.rid("source"), decodeInto[api.AnnotationSelector](a, a.given["selector"]), api.Motivation(a.text("motivation")))
	},
	"mark.submit": func(_ context.Context, c *xynolog.Client, a args) {
		_ = c.Mark.Submit(decodeInto[api.MarkSubmitEvent](a, a.given["input"]))
	},
	"mark.reportDeleteError": func(_ context.Context, c *xynolog.Client, a args) {
		_ = c.Mark.ReportDeleteError(decodeInto[api.ResourceErrorEvent](a, a.given["input"]))
	},
	"bind.body": func(ctx context.Context, c *xynolog.Client, a args) {
		_ = c.Bind.Body(ctx, a.rid("resourceId"), a.aid("annotationId"), decodeInto[[]api.BindBodyOperation](a, a.given["operations"]), a.instrument())
	},
	"bind.initiate": func(_ context.Context, c *xynolog.Client, a args) {
		_ = c.Bind.Initiate(decodeInto[api.BindInitiateCommand](a, a.given["input"]))
	},
	"bind.reportBodyError": func(_ context.Context, c *xynolog.Client, a args) {
		_ = c.Bind.ReportBodyError(decodeInto[api.ResourceErrorEvent](a, a.given["input"]))
	},
	"gather.annotation": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Gather.Annotation(a.rid("resourceId"), a.aid("annotationId"), optional[api.GatherAnnotationOptions](a, "options")).Wait(ctx)
	},
	"gather.resource": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Gather.Resource(ctx, a.rid("resourceId"), optional[api.GatherResourceOptions](a, "options"))
	},
	"gather.referencedBy": func(ctx context.Context, c *xynolog.Client, a args) {
		fresh(ctx, c.Gather.ReferencedBy(a.rid("resourceId"), optional[api.ReferencedByFilters](a, "filters")))
	},
	"match.search": func(ctx context.Context, c *xynolog.Client, a args) {
		gathered := decodeInto[api.GatheredContext](a, a.given["context"])
		_, _ = c.Match.Search(a.rid("resourceId"), a.aid("referenceId"), gathered, optional[api.MatchSearchOptions](a, "options")).Wait(ctx)
	},
	"match.requestSearch": func(_ context.Context, c *xynolog.Client, a args) {
		_ = c.Match.RequestSearch(decodeInto[api.MatchSearchRequest](a, a.given["input"]), a.text("correlationId"))
	},
	"match.resources": func(ctx context.Context, c *xynolog.Client, a args) {
		fresh(ctx, c.Match.Resources(a.text("search"), optional[api.ResourceSearchFilters](a, "filters")))
	},
	"yield.resource": func(ctx context.Context, c *xynolog.Client, a args) {
		var data struct {
			Name            string            `json:"name"`
			File            string            `json:"file"`
			Format          string            `json:"format"`
			StorageURI      string            `json:"storageUri"`
			Instrument      *[]api.Instrument `json:"instrument"`
			Representations *[]statedFile     `json:"representations"`
		}
		a.into("data", &data)
		request := api.PutBinaryRequest{Name: data.Name, File: api.ByteSourceOf([]byte(data.File)), Format: data.Format, StorageUri: data.StorageURI, Instrument: data.Instrument}
		if data.Representations != nil {
			further := []api.PutRepresentationRequest{}
			for _, stated := range *data.Representations {
				further = append(further, stated.request())
			}
			request.Representations = &further
		}
		_, _ = c.Yield.Resource(ctx, request).Wait(ctx)
	},
	"yield.representation": func(ctx context.Context, c *xynolog.Client, a args) {
		var data statedFile
		a.into("data", &data)
		_, _ = c.Yield.Representation(ctx, a.rid("resourceId"), data.request()).Wait(ctx)
	},
	"yield.anchoredText": func(ctx context.Context, c *xynolog.Client, a args) {
		data := *optional[statedAnchoredText](a, "data")
		_, _ = c.Yield.AnchoredText(ctx, a.rid("resourceId"), api.PutAnchoredTextRequest{
			File: api.ByteSourceOf([]byte(data.File)), ContentChecksum: data.ContentChecksum, Replaces: data.Replaces,
			JobId: data.JobID, Attempt: data.Attempt, Language: data.Language, Instrument: data.Instrument,
		}).Wait(ctx)
	},
	"yield.delegateAnchoredText": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Yield.DelegateAnchoredText(a.rid("resourceId"), decodeInto[api.AnchoredTextJobParams](a, a.given["params"]), a.askedOf()).Wait(ctx)
	},
	"yield.message": func(ctx context.Context, c *xynolog.Client, a args) {
		data := *optional[statedMessage](a, "data")
		_, _ = c.Yield.Message(ctx, a.cid("conversationId"), a.tid("turnId"), api.PutMessageRequest{
			Name: data.Name, File: api.ByteSourceOf([]byte(data.File)), Format: data.Format, PriorTurnId: data.PriorTurnID, RunId: data.RunID, Instrument: data.Instrument,
		}).Wait(ctx)
	},
	"yield.turn": func(ctx context.Context, c *xynolog.Client, a args) {
		_ = c.Yield.Turn(ctx, a.cid("conversationId"), a.tid("turnId"), a.rid("resourceId"), optional[api.TurnId](a, "priorTurnId"), optional[api.RunId](a, "runId"), a.instrument())
	},
	"yield.givenText": func(ctx context.Context, c *xynolog.Client, a args) {
		data := *optional[statedGivenText](a, "data")
		_, _ = c.Yield.GivenText(ctx, api.PutGivenTextRequest{MadeAs: data.MadeAs, File: api.ByteSourceOf([]byte(data.File))}).Wait(ctx)
	},
	"yield.delegate": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Yield.Delegate(decodeInto[api.GenerationJobParams](a, a.given["params"]), a.askedOf()).Wait(ctx)
	},
	"yield.cloneToken": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Yield.CloneToken(ctx, a.rid("resourceId"))
	},
	"yield.fromToken": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Yield.FromToken(ctx, a.text("token"))
	},
	"yield.createFromToken": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Yield.CreateFromToken(ctx, *optional[api.CreateFromTokenOptions](a, "options"))
	},
	"yield.clone": func(_ context.Context, c *xynolog.Client, a args) { _ = c.Yield.Clone() },
	"beckon.attention": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Beckon.Attention(ctx, a.rid("resourceId"), optional[api.AnnotationId](a, "annotationId"))
	},
	"beckon.click": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Beckon.Click(ctx, a.aid("annotationId"))
	},
	"beckon.openResource": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Beckon.OpenResource(ctx, a.rid("resourceId"))
	},
	"beckon.sparkleAll": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Beckon.SparkleAll(ctx, a.aid("annotationId"))
	},
	"beckon.hover": func(_ context.Context, c *xynolog.Client, a args) {
		_ = c.Beckon.Hover(optional[api.AnnotationId](a, "annotationId"))
	},
	"beckon.sparkle": func(_ context.Context, c *xynolog.Client, a args) { _ = c.Beckon.Sparkle(a.aid("annotationId")) },
	"job.status": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Job.Status(ctx, a.jid("jobId"))
	},
	"job.list": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Job.List(ctx, *optional[api.JobListRequest](a, "page"))
	},
	"job.cancel": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Job.Cancel(ctx, a.jid("jobId"), a.instrument())
	},
	"job.create": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Job.Create(ctx, decodeInto[api.JobDescription](a, a.given["job"]), a.askedOf())
	},
	"job.take": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Job.Take(ctx, decodeInto[api.Job](a, a.given["job"]), a.instrument())
	},
	"job.complete": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Job.Complete(ctx, decodeInto[api.JobRunning](a, a.given["job"]), optional[api.JobResult](a, "result"), a.instrument())
	},
	"job.release": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Job.Release(ctx, decodeInto[api.JobRunning](a, a.given["job"]), optional[api.JobReached](a, "reached"), a.instrument())
	},
	"job.workers": func(ctx context.Context, c *xynolog.Client, a args) { _, _ = c.Job.Workers(ctx) },
	// The first thing a worker's claims hand out: claiming begins when they are first ranged over.
	"job.claim": func(ctx context.Context, c *xynolog.Client, a args) {
		worker := *optional[statedWorker](a, "worker")
		claims := c.Job.Claim(xynolog.NewWorker(worker.Accepts, worker.Engine, worker.Limits), optional[api.ClaimOptions](a, "options"))
		defer claims.Close()
		for range claims.All() {
			return
		}
	},
	"conversation.startRun": func(ctx context.Context, c *xynolog.Client, a args) {
		_ = c.Conversation.StartRun(ctx, a.cid("conversationId"), a.runID("runId"), a.tid("answersTurnId"), a.tid("shownFromTurnId"),
			*optional[[]api.ResourceId](a, "givenResourceIds"), optional[api.TurnId](a, "callsShownFromTurnId"), a.instrument())
	},
	"conversation.callTools": func(ctx context.Context, c *xynolog.Client, a args) {
		_ = c.Conversation.CallTools(ctx, a.cid("conversationId"), a.runID("runId"), *optional[[]api.ToolCall](a, "calls"), optional[string](a, "said"), a.instrument())
	},
	"conversation.returnTool": func(ctx context.Context, c *xynolog.Client, a args) {
		_ = c.Conversation.ReturnTool(ctx, a.cid("conversationId"), a.runID("runId"), *optional[api.CallId](a, "callId"), api.ToolCallOutcome(a.text("outcome")), a.text("told"), a.instrument())
	},
	"conversation.endRun": func(ctx context.Context, c *xynolog.Client, a args) {
		_ = c.Conversation.EndRun(ctx, a.cid("conversationId"), a.runID("runId"), api.RunEnd(a.text("outcome")), optional[string](a, "reason"), a.instrument())
	},
	"auth.me": func(ctx context.Context, c *xynolog.Client, a args) { _, _ = c.Auth.Me(ctx) },
	"auth.mediaUrl": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Auth.MediaUrl(ctx, a.rid("resourceId"), a.text("checksum"))
	},
	"auth.protectedResourceMetadata": func(ctx context.Context, c *xynolog.Client, a args) {
		_, _ = c.Auth.ProtectedResourceMetadata(ctx)
	},
	"system.healthCheck": func(ctx context.Context, c *xynolog.Client, a args) { _, _ = c.System.HealthCheck(ctx) },
	"system.status":      func(ctx context.Context, c *xynolog.Client, a args) { _, _ = c.System.Status(ctx) },
}

// firstPayload is the payload of the first event events gives.
func firstPayload[P any](events iter.Seq2[api.Delivered[P], error]) (P, error) {
	for event, err := range events {
		return event.Payload, err
	}
	var none P
	return none, fmt.Errorf("the events ended with none")
}

// events is every method that gives the events of a channel: what the next
// one carried. The reader is taken when the method is called, before the
// frame is published.
var events = map[string]func(c *xynolog.Client) func() (any, error){
	"job.announce": func(c *xynolog.Client) func() (any, error) {
		e := c.Job.Announce(context.Background())
		return func() (any, error) { return firstPayload(e) }
	},
}

// everMade is every value the client made for itself in any case, which no two
// cases, nor two names of a case, are given the same.
var everMade sync.Map

// surfaceWorld is a client over doubles nothing is scripted to answer but what a
// case states, which record what was asked of each.
type surfaceWorld struct {
	// made is what each name of the case stands for, where it states
	// {"$fresh": name}: a value the client makes for itself.
	made      map[string]string
	transport *xynologtest.FaultyTransport
	content   *xynologtest.InMemoryContent
	gateway   *xynologtest.StubGateway
	client    *xynolog.Client
	ctx       context.Context
	cancel    context.CancelFunc
	calls     sync.WaitGroup
}

// newSurfaceWorld is a world whose gateway answers as answers says; nil
// answers nothing. Its stream names what a client's does and what a worker's
// claims need, as the surface is both.
func newSurfaceWorld(answers xynologtest.MakeResponse) *surfaceWorld {
	made := xynologtest.NewTestClient(xynologtest.TestClientConfig{
		Transport: xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: slices.Concat(bus.BridgedChannels, xynolog.JobClaimChannels), MakeResponse: answers}),
		Timing:    xynolog.DefaultClientTiming(),
	})
	w := &surfaceWorld{made: map[string]string{}, transport: made.Transport, content: made.Content, gateway: made.Gateway, client: made.Client}
	w.ctx, w.cancel = context.WithCancel(context.Background())
	return w
}

// readIn is stated with each {"$fresh": name} replaced by what sent has in its
// place, once that is held to be a value made for this name of this case.
func (w *surfaceWorld) readIn(t *testing.T, stated, sent any, why string) any {
	t.Helper()
	switch stated := stated.(type) {
	case map[string]any:
		if name, isFresh := stated["$fresh"].(string); isFresh && len(stated) == 1 {
			made, _ := sent.(string)
			if made == "" {
				t.Fatalf("%s: no %s was made: %v", why, name, sent)
			}
			if _, named := w.made[name]; !named {
				if _, before := everMade.LoadOrStore(made, true); before {
					t.Fatalf("%s: the %s %s was made before", why, name, made)
				}
				w.made[name] = made
			}
			return w.made[name]
		}
		has, _ := sent.(map[string]any)
		read := map[string]any{}
		for name, member := range stated {
			read[name] = w.readIn(t, member, has[name], why)
		}
		return read
	case []any:
		has, _ := sent.([]any)
		read := make([]any, len(stated))
		for i, item := range stated {
			var one any
			if i < len(has) {
				one = has[i]
			}
			read[i] = w.readIn(t, item, one, why)
		}
		return read
	}
	return stated
}

// same fails t unless what was sent is what the case states.
func (w *surfaceWorld) same(t *testing.T, sent, stated any, why string) {
	t.Helper()
	got := normal(t, sent)
	if want := w.readIn(t, stated, got, why); !reflect.DeepEqual(got, want) {
		t.Fatalf("%s: what was sent\n got: %v\nwant: %v", why, got, want)
	}
}

// signals is every frame emitted that is no request, in order.
func (w *surfaceWorld) signals() []xynolog.Frame {
	var sent []xynolog.Frame
	for _, frame := range w.transport.Emitted() {
		if _, request := bus.Operations[frame.Channel]; !request {
			sent = append(sent, frame)
		}
	}
	return sent
}

// start runs a call on a goroutine of its own.
func (w *surfaceWorld) start(work func(ctx context.Context)) {
	w.calls.Add(1)
	go func() {
		defer w.calls.Done()
		work(w.ctx)
	}()
}

// over ends the client and every call still waiting.
func (w *surfaceWorld) over() {
	w.cancel()
	w.client.Close()
	w.transport.Close()
	w.calls.Wait()
}

// onceSettled is what seen gives once the bubble has settled, which is to be
// something.
func onceSettled[T any](t *testing.T, what string, seen func() (T, bool)) T {
	t.Helper()
	synctest.Wait()
	found, ok := seen()
	if !ok {
		t.Fatalf("%s did not happen", what)
	}
	return found
}

// came is what next gives, by when the bubble has settled.
func came[T any](t *testing.T, what string, next func() T) T {
	t.Helper()
	got := make(chan T, 1)
	go func() { got <- next() }()
	return onceSettled(t, what, func() (value T, ok bool) {
		select {
		case value = <-got:
			return value, true
		default:
			return value, false
		}
	})
}

// step is what a row's call goes through: the kind, and what it names.
func step(t *testing.T, via protocoldata.ClientSurfaceItemVia) (kind, named string) {
	t.Helper()
	switch {
	case via.Request != nil:
		return "request", via.Request.Request
	case via.Emit != nil:
		return "emit", via.Emit.Emit
	case via.Local != nil:
		return "local", via.Local.Local
	case via.Content != nil:
		return "content", via.Content.Content
	case via.Gateway != nil:
		return "gateway", via.Gateway.Gateway
	case via.Observes != nil:
		return "observes", via.Observes.Observes
	}
	t.Fatal("a row goes through nothing the table's model states")
	return "", ""
}

// furtherStep is what a further step of a case goes through: the kind, what
// it names, and what it is given.
func furtherStep(t *testing.T, further protocoldata.ClientSurfaceThenItem) (kind, named string, sends json.RawMessage) {
	t.Helper()
	switch {
	case further.Request != nil:
		return "request", further.Request.Request, further.Request.Sends
	case further.Content != nil:
		return "content", further.Content.Content, further.Content.Sends
	}
	t.Fatal("a further step goes through nothing the table's model states")
	return "", "", nil
}

// heldTo holds one step of a case to what was done: the kind's at-th call,
// and what it was given.
func heldTo(t *testing.T, w *surfaceWorld, kind, named string, at int, sends any, why string) {
	t.Helper()
	switch kind {
	case "request":
		sent := onceSettled(t, why+": a request on "+named, func() (xynologtest.RequestLogEntry, bool) {
			requests := w.transport.RequestLog()
			if len(requests) > at {
				return requests[at], true
			}
			return xynologtest.RequestLogEntry{}, false
		})
		if string(sent.Channel) != named {
			t.Fatalf("%s: requested on %s, the row says %s", why, sent.Channel, named)
		}
		w.same(t, sent.Payload, sends, why)
		if sent.Scope != nil {
			t.Fatalf("%s: it is sent globally, and went on %s's scope", why, *sent.Scope)
		}
	case "emit":
		sent := onceSettled(t, why+": a frame on "+named, func() (xynolog.Frame, bool) {
			emits := w.signals()
			if len(emits) > at {
				return emits[at], true
			}
			return xynolog.Frame{}, false
		})
		if string(sent.Channel) != named {
			t.Fatalf("%s: emitted on %s, the row says %s", why, sent.Channel, named)
		}
		w.same(t, sent.Payload, sends, why)
		if sent.Scope != nil {
			t.Fatalf("%s: it is sent globally, and went on %s's scope", why, *sent.Scope)
		}
	case "content":
		made := onceSettled(t, why+": a call of the content transport", func() (xynologtest.ContentCall, bool) {
			calls := w.content.Calls()
			if len(calls) > at {
				return calls[at], true
			}
			return xynologtest.ContentCall{}, false
		})
		var given map[string]any
		switch {
		case made.Put != nil:
			given = map[string]any{"name": made.Put.Name, "content": contentOf(t, why, made.Put.File), "format": made.Put.Format, "storageUri": made.Put.StorageUri}
			if made.Put.CloneToken != nil {
				given["cloneToken"] = *made.Put.CloneToken
			}
			if made.Put.Instrument != nil {
				given["instrument"] = *made.Put.Instrument
			}
			if made.Put.Representations != nil {
				var further []any
				for _, file := range *made.Put.Representations {
					further = append(further, givenFile(t, why, file))
				}
				given["representations"] = further
			}
		case made.Added != nil:
			given = givenFile(t, why, *made.Added)
			given["resourceId"] = made.Resource.String()
		case made.AnchoredText != nil:
			given = map[string]any{
				"resourceId": made.Resource.String(), "content": contentOf(t, why, made.AnchoredText.File), "contentChecksum": made.AnchoredText.ContentChecksum,
			}
			if made.AnchoredText.Replaces != nil {
				given["replaces"] = *made.AnchoredText.Replaces
			}
			if made.AnchoredText.JobId != nil {
				given["jobId"] = made.AnchoredText.JobId.String()
			}
			if made.AnchoredText.Attempt != nil {
				given["attempt"] = *made.AnchoredText.Attempt
			}
			if made.AnchoredText.Language != nil {
				given["language"] = *made.AnchoredText.Language
			}
			if made.AnchoredText.Instrument != nil {
				given["instrument"] = *made.AnchoredText.Instrument
			}
		case made.Message != nil:
			given = map[string]any{
				"conversationId": made.Conversation.String(), "turnId": made.Turn.String(),
				"name": made.Message.Name, "content": contentOf(t, why, made.Message.File), "format": made.Message.Format,
			}
			if made.Message.PriorTurnId != nil {
				given["priorTurnId"] = made.Message.PriorTurnId.String()
			}
			if made.Message.RunId != nil {
				given["runId"] = made.Message.RunId.String()
			}
			if made.Message.Instrument != nil {
				given["instrument"] = *made.Message.Instrument
			}
		case made.GivenText != nil:
			given = map[string]any{"madeAs": made.GivenText.MadeAs, "content": contentOf(t, why, made.GivenText.File)}
		case !made.Conversation.IsZero():
			given = map[string]any{"conversationId": made.Conversation.String()}
			if !made.Run.IsZero() {
				given["runId"] = made.Run.String()
			}
		default:
			given = map[string]any{"resourceId": made.Resource.String()}
			if made.Checksum != nil {
				given["checksum"] = *made.Checksum
			}
		}
		if made.Operation != named {
			t.Fatalf("%s: called %s of the content transport, the row says %s", why, made.Operation, named)
		}
		if !reflect.DeepEqual(normal(t, given), sends) {
			t.Fatalf("%s: what it was given\n got: %v\nwant: %v", why, normal(t, given), sends)
		}
	case "gateway":
		made := onceSettled(t, why+": a call of the gateway", func() (xynologtest.GatewayCall, bool) {
			calls := w.gateway.Calls()
			if len(calls) > at {
				return calls[at], true
			}
			return xynologtest.GatewayCall{}, false
		})
		given := map[string]any{}
		if !made.Resource.IsZero() {
			given["resourceId"] = made.Resource.String()
			given["checksum"] = made.Checksum
		}
		if made.Operation != named {
			t.Fatalf("%s: called %s of the gateway, the row says %s", why, made.Operation, named)
		}
		if !reflect.DeepEqual(normal(t, given), sends) {
			t.Fatalf("%s: what it was given\n got: %v\nwant: %v", why, normal(t, given), sends)
		}
	default:
		t.Fatalf("%s: a step through %s is not one this runner holds", why, kind)
	}
}

// rowCase is one case of one row this SDK has.
type rowCase struct {
	name string
	row  protocoldata.ClientSurfaceMethodsItem
	c    protocoldata.ClientSurfaceCasesItem
}

func surfaceCases(t *testing.T, table protocoldata.ClientSurface) []rowCase {
	t.Helper()
	var found []rowCase
	for _, namespace := range table.Namespaces {
		for _, row := range namespace.Methods {
			for _, c := range row.Cases {
				found = append(found, rowCase{name: namespace.Namespace + "." + row.Method, row: row, c: c})
			}
		}
	}
	if len(found) == 0 {
		t.Fatal("the table states no case: every test below would pass for the wrong reason")
	}
	return found
}

// An instrument given as an empty list is sent as one, by each method that
// takes it: the gateway refuses it, in its own words.
func TestAnEmptyInstrumentIsSentAsItIsGiven(t *testing.T) {
	given := 0
	for _, rc := range surfaceCases(t, protocoldata.LoadClientSurface(protocolroot.Root)) {
		var stated, sends map[string]json.RawMessage
		if err := json.Unmarshal(rc.c.Args, &stated); err != nil {
			t.Fatal(err)
		}
		if _, states := stated["instrument"]; !states {
			continue
		}
		if err := json.Unmarshal(rc.c.Sends, &sends); err != nil {
			t.Fatal(err)
		}
		given++
		stated["instrument"], sends["instrument"] = json.RawMessage(`[]`), json.RawMessage(`[]`)
		t.Run(rc.name, func(t *testing.T) {
			synctest.Test(t, func(t *testing.T) {
				w := newSurfaceWorld(nil)
				defer w.over()
				w.start(func(ctx context.Context) { calls[rc.name](ctx, w.client, args{t: t, method: rc.name, given: stated}) })
				kind, channel := step(t, rc.row.Via)
				heldTo(t, w, kind, channel, 0, normal(t, sends), rc.name)
			})
		})
	}
	if given == 0 {
		t.Fatal("no case of the table states an instrument")
	}
}

func TestAMethodDoesWhatItsRowSays(t *testing.T) {
	table := protocoldata.LoadClientSurface(protocolroot.Root)
	for _, rc := range surfaceCases(t, table) {
		why := "as stated"
		if rc.c.Why != nil {
			why = *rc.c.Why
		}
		t.Run(rc.name+" ("+why+")", func(t *testing.T) {
			t.Parallel()
			synctest.Test(t, func(t *testing.T) {
				why := rc.name + " (" + why + ")"
				kind, channel := step(t, rc.row.Via)
				var given map[string]json.RawMessage
				if err := json.Unmarshal(rc.c.Args, &given); err != nil {
					t.Fatalf("%s: the args %s are no object: %v", why, rc.c.Args, err)
				}
				for name, raw := range given {
					given[name] = resolved(t, table.Fixtures, raw)
				}
				a := args{t: t, method: rc.name, given: given}
				var sends any
				if err := json.Unmarshal(resolved(t, table.Fixtures, rc.c.Sends), &sends); err != nil {
					t.Fatal(err)
				}

				var answers xynologtest.MakeResponse
				// A case that states no answers has none scripted.
				if rc.c.Answers != nil {
					// A case that answers null is answered with a reply that carries no response.
					var response json.RawMessage
					if string(rc.c.Answers) != "null" {
						response = resolved(t, table.Fixtures, rc.c.Answers)
					}
					answers = func(operation bus.Channel, payload json.RawMessage) (json.RawMessage, error) {
						if operation != bus.Channel(channel) {
							return xynologtest.RefuseUnscriptedOperation(operation, payload)
						}
						return response, nil
					}
				}
				w := newSurfaceWorld(answers)
				defer w.over()

				switch kind {
				case "local":
					run, ok := calls[rc.name]
					if !ok {
						t.Fatalf("this runner has no call of %s", rc.name)
					}
					published := w.client.Bus.FramesOn(context.Background(), bus.Channel(channel), nil)
					w.start(func(ctx context.Context) { run(ctx, w.client, a) })
					frame := came(t, why+": a frame published on "+channel, func() xynolog.Frame {
						for frame := range published {
							return frame
						}
						return xynolog.Frame{}
					})
					if !reflect.DeepEqual(normal(t, frame.Payload), sends) {
						t.Fatalf("%s: what was published\n got: %v\nwant: %v", why, normal(t, frame.Payload), sends)
					}
					if !reflect.DeepEqual(frame.CorrelationId, rc.c.CorrelationId) {
						t.Fatalf("%s: the key on its envelope is %s, the case says %s", why, keyOf(frame.CorrelationId), keyOf(rc.c.CorrelationId))
					}
					time.Sleep(time.Minute)
					synctest.Wait()
					if sent := w.transport.Emitted(); len(sent) > 0 {
						t.Fatalf("%s: a signal never reaches the wire, and %d frames did", why, len(sent))
					}
				case "observes":
					hear, ok := events[rc.name]
					if !ok {
						t.Fatalf("this runner has no reading of %s", rc.name)
					}
					next := hear(w.client)
					payload, err := json.Marshal(sends)
					if err != nil {
						t.Fatal(err)
					}
					w.client.Bus.Deliver(xynolog.Frame{Channel: bus.Channel(channel), Payload: payload})
					type heard struct {
						payload any
						err     error
					}
					got := came(t, why+": an event of "+channel, func() heard {
						payload, err := next()
						return heard{payload, err}
					})
					if got.err != nil {
						t.Fatalf("%s: %v", why, got.err)
					}
					if !reflect.DeepEqual(normal(t, got.payload), sends) {
						t.Fatalf("%s: what was heard\n got: %v\nwant: %v", why, normal(t, got.payload), sends)
					}
				default:
					run, ok := calls[rc.name]
					if !ok {
						t.Fatalf("this runner has no call of %s", rc.name)
					}
					w.start(func(ctx context.Context) { run(ctx, w.client, a) })
					made := map[string]int{}
					heldTo(t, w, kind, channel, made[kind], sends, why)
					made[kind]++
					if rc.c.Then != nil {
						for _, further := range *rc.c.Then {
							furtherKind, furtherNamed, stated := furtherStep(t, further)
							var furtherSends any
							if err := json.Unmarshal(resolved(t, table.Fixtures, stated), &furtherSends); err != nil {
								t.Fatal(err)
							}
							heldTo(t, w, furtherKind, furtherNamed, made[furtherKind], furtherSends, why)
							made[furtherKind]++
						}
					}
				}
			})
		})
	}
}

// The arguments a model gives a tool reach the wire as they are: a null is
// sent, and an integer has no fraction. The table's comparison reads every
// number as a double, so this one is of the text.
func TestAToolCallsArgumentsReachTheWireAsTheyAre(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		w := newSurfaceWorld(nil)
		defer w.over()
		const arguments = `"arguments":{"exact":false,"limit":5,"query":"the river","types":["Place"],"within":{"shelf":null}}`
		a := args{t: t, method: "conversation.callTools", given: map[string]json.RawMessage{
			"conversationId": json.RawMessage(`"c-1"`), "runId": json.RawMessage(`"run-1"`),
			"calls": json.RawMessage(`[{"callId":"call-1","tool":"match_search",` + arguments + `}]`),
		}}
		w.start(func(ctx context.Context) { calls["conversation.callTools"](ctx, w.client, a) })
		sent := onceSettled(t, "the calls recorded", func() (xynologtest.RequestLogEntry, bool) {
			requests := w.transport.RequestLog()
			if len(requests) == 0 {
				return xynologtest.RequestLogEntry{}, false
			}
			return requests[0], true
		})
		if !strings.Contains(string(sent.Payload), arguments) {
			t.Errorf("what was sent is\n%s, want it to hold\n%s", sent.Payload, arguments)
		}
	})
}
