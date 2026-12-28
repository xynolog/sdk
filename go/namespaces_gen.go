// Code generated from protocol/specs/src/client/surface.json — DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/surface/go.ml)

package xynolog

import (
	"context"
	"iter"

	"github.com/xynolog/sdk/go/api"
)

// FrameNamespace: The knowledge base's vocabulary: what kinds of things
// exist.
type FrameNamespace interface {
	AddEntityType(ctx context.Context, type_ string, instrument *[]api.Instrument) (bool, error)
	AddEntityTypes(ctx context.Context, types []string, instrument *[]api.Instrument) ([]string, error)
	AddTagSchema(ctx context.Context, schema api.TagSchema, instrument *[]api.Instrument) (bool, error)
}

// BrowseNamespace: Reads: live queries, one-shot reads, and this viewer's own
// signals.
type BrowseNamespace interface {
	Resource(resourceId api.ResourceId) *Cached[api.ResourceDescriptor]
	Resources(filters *api.BrowseResourcesRequest) *Cached[api.ListResourcesResponse]
	Annotations(resourceId api.ResourceId) *Cached[[]api.Annotation]
	Annotation(resourceId api.ResourceId, annotationId api.AnnotationId) *Cached[api.Annotation]
	Conversations(filters *api.BrowseConversationsRequest) *Cached[api.ListConversationsResponse]
	Conversation(conversationId api.ConversationId) *Cached[api.Conversation]
	ConversationRun(conversationId api.ConversationId, runId api.RunId) *Cached[api.ConversationRunDetail]
	EntityTypes() *Cached[[]string]
	TagSchemas() *Cached[[]api.TagSchema]
	Engines() *Cached[api.EnginesWithLimits]
	Profiles(ctx context.Context, dids *[]api.UserId) ([]api.Agent, error)
	Events(resourceId api.ResourceId) *Cached[[]api.AttributedEvent]
	ResourceContent(ctx context.Context, resourceId api.ResourceId) (string, error)
	ResourceGraph(ctx context.Context, resourceId api.ResourceId) (api.GetResourceResponse, error)
	ResourceAnchoredText(ctx context.Context, resourceId api.ResourceId) (api.AnchoredTextAnswer, error)
	ResourceRepresentation(ctx context.Context, resourceId api.ResourceId, checksum *string) (api.ResourceRepresentation, error)
	ResourceRepresentationStream(ctx context.Context, resourceId api.ResourceId, checksum *string) (api.ResourceRepresentationStream, error)
	ResourceEvents(ctx context.Context, resourceId api.ResourceId) ([]api.AttributedEvent, error)
	AnnotationHistory(ctx context.Context, resourceId api.ResourceId, annotationId api.AnnotationId) (api.GetAnnotationHistoryResponse, error)
	Files(ctx context.Context, dirPath *string, sort *api.BrowseDirectoryRequestSort) (api.BrowseDirectoryResultResponse, error)
	Kb(ctx context.Context) (api.KbDescription, error)
	Click(annotationId api.AnnotationId, anchorRect *api.AnchorRect) error
	OpenResource(resourceId api.ResourceId) error
	ResourceViewed(resourceId api.ResourceId) error
}

// MarkNamespace: Annotations: their creation and removal, a resource's own
// metadata, and the annotating of a resource delegated as a job.
type MarkNamespace interface {
	Annotation(ctx context.Context, input api.MarkAnnotationRequest, instrument *[]api.Instrument) (api.MarkCreateOkResponse, error)
	Delete(ctx context.Context, resourceId api.ResourceId, annotationId api.AnnotationId, instrument *[]api.Instrument) error
	Archive(ctx context.Context, resourceId api.ResourceId, instrument *[]api.Instrument) error
	Unarchive(ctx context.Context, resourceId api.ResourceId, instrument *[]api.Instrument) error
	UpdateEntityTypes(ctx context.Context, resourceId api.ResourceId, current []string, updated []string, instrument *[]api.Instrument) error
	NameConversation(ctx context.Context, conversationId api.ConversationId, name string, instrument *[]api.Instrument) error
	Delegate(resourceId api.ResourceId, params api.MarkJobParams, askedOf *api.UserId) *Delegation
	Request(source api.ResourceId, selector api.AnnotationSelector, motivation api.Motivation) error
	Submit(input api.MarkSubmitEvent) error
	ReportDeleteError(input api.ResourceErrorEvent) error
}

// BindNamespace: Linking a reference to what it refers to.
type BindNamespace interface {
	Body(ctx context.Context, resourceId api.ResourceId, annotationId api.AnnotationId, operations []api.BindBodyOperation, instrument *[]api.Instrument) error
	Initiate(input api.BindInitiateCommand) error
	ReportBodyError(input api.ResourceErrorEvent) error
}

// GatherNamespace: Assembling the context a model is given, and what refers
// to a resource.
type GatherNamespace interface {
	Annotation(resourceId api.ResourceId, annotationId api.AnnotationId, options *api.GatherAnnotationOptions) *Running[api.GatherAnnotationComplete]
	Resource(ctx context.Context, resourceId api.ResourceId, options *api.GatherResourceOptions) (api.GatheredContext, error)
	ReferencedBy(resourceId api.ResourceId, filters *api.ReferencedByFilters) *Cached[api.GetReferencedByResponse]
}

// MatchNamespace: Searching: for what a reference could refer to, and for
// resources by text.
type MatchNamespace interface {
	Search(resourceId api.ResourceId, referenceId api.AnnotationId, context_ api.GatheredContext, options *api.MatchSearchOptions) *Running[api.MatchSearchResult]
	RequestSearch(input api.MatchSearchRequest, correlationId string) error
	Resources(search string, filters *api.ResourceSearchFilters) *Cached[api.MatchResourcesResponse]
}

// YieldNamespace: Creating resources: by upload, by a generation delegated as
// a job, by cloning; and adding to a conversation, whose messages are
// resources.
type YieldNamespace interface {
	Resource(ctx context.Context, data api.PutBinaryRequest) *Upload[api.CreateResourceResponse]
	Representation(ctx context.Context, resourceId api.ResourceId, data api.PutRepresentationRequest) *Upload[api.AddRepresentationResponse]
	AnchoredText(ctx context.Context, resourceId api.ResourceId, data api.PutAnchoredTextRequest) *Upload[api.AddRepresentationResponse]
	Message(ctx context.Context, conversationId api.ConversationId, turnId api.TurnId, data api.PutMessageRequest) *Upload[api.CreateResourceResponse]
	Turn(ctx context.Context, conversationId api.ConversationId, turnId api.TurnId, resourceId api.ResourceId, priorTurnId *api.TurnId, runId *api.RunId, instrument *[]api.Instrument) error
	GivenText(ctx context.Context, data api.PutGivenTextRequest) *Upload[api.CreateResourceResponse]
	Delegate(params api.GenerationJobParams, askedOf *api.UserId) *Delegation
	DelegateAnchoredText(resourceId api.ResourceId, params api.AnchoredTextJobParams, askedOf *api.UserId) *Delegation
	CloneToken(ctx context.Context, resourceId api.ResourceId) (api.CloneResourceWithTokenResponse, error)
	FromToken(ctx context.Context, token string) (api.ResourceDescriptor, error)
	CreateFromToken(ctx context.Context, options api.CreateFromTokenOptions) (api.CreateResourceResponse, error)
	Clone() error
}

// BeckonNamespace: Attention: driving the other participants' viewers, and
// this viewer's own signals.
type BeckonNamespace interface {
	Attention(ctx context.Context, resourceId api.ResourceId, annotationId *api.AnnotationId) (*int64, error)
	Click(ctx context.Context, annotationId api.AnnotationId) (*int64, error)
	OpenResource(ctx context.Context, resourceId api.ResourceId) (*int64, error)
	SparkleAll(ctx context.Context, annotationId api.AnnotationId) (*int64, error)
	Hover(annotationId *api.AnnotationId) error
	Sparkle(annotationId api.AnnotationId) error
}

// JobNamespace: Jobs: asking for one, taking one and ending one's attempt at
// it, asking for one to be stopped, how each stands, by itself, in a list and
// as it is announced, who takes which, and, for a worker, the claiming of
// them.
type JobNamespace interface {
	Announce(ctx context.Context) iter.Seq2[api.Delivered[api.JobAnnouncement], error]
	Status(ctx context.Context, jobId api.JobId) (api.Job, error)
	List(ctx context.Context, page api.JobListRequest) (api.JobListResponse, error)
	Create(ctx context.Context, job api.JobDescription, askedOf *api.UserId) (api.Job, error)
	Take(ctx context.Context, job api.Job, instrument *[]api.Instrument) (api.JobTakeReply, error)
	Complete(ctx context.Context, job api.JobRunning, result *api.JobResult, instrument *[]api.Instrument) (api.JobReply, error)
	Release(ctx context.Context, job api.JobRunning, reached *api.JobReached, instrument *[]api.Instrument) (api.JobReply, error)
	Cancel(ctx context.Context, jobId api.JobId, instrument *[]api.Instrument) (api.JobReply, error)
	Workers(ctx context.Context) ([]api.JobWorkersOfAccount, error)
	Claim(worker *Worker, options *api.ClaimOptions) *Claims
}

// ConversationNamespace: Running a model over a conversation: what is
// recorded of a run before the model is asked, of each tool it calls before
// that is run, and of a run that ends with no answer. A run that answers is
// ended by its turn (`yield.message`).
type ConversationNamespace interface {
	StartRun(ctx context.Context, conversationId api.ConversationId, runId api.RunId, answersTurnId api.TurnId, shownFromTurnId api.TurnId, givenResourceIds []api.ResourceId, callsShownFromTurnId *api.TurnId, instrument *[]api.Instrument) error
	CallTools(ctx context.Context, conversationId api.ConversationId, runId api.RunId, calls []api.ToolCall, said *string, instrument *[]api.Instrument) error
	ReturnTool(ctx context.Context, conversationId api.ConversationId, runId api.RunId, callId api.CallId, outcome api.ToolCallOutcome, told string, instrument *[]api.Instrument) error
	EndRun(ctx context.Context, conversationId api.ConversationId, runId api.RunId, outcome api.RunEnd, reason *string, instrument *[]api.Instrument) error
}

// AuthNamespace: The gateway's view of who is signed in. Present when the
// client was given a gateway.
type AuthNamespace interface {
	Me(ctx context.Context) (api.UserResponse, error)
	MediaUrl(ctx context.Context, resourceId api.ResourceId, checksum string) (api.MediaUrl, error)
	ProtectedResourceMetadata(ctx context.Context) (api.ProtectedResourceMetadata, error)
}

// SystemNamespace: What the knowledge base says about itself. Present when
// the client was given a gateway.
type SystemNamespace interface {
	HealthCheck(ctx context.Context) (api.HealthResponse, error)
	Status(ctx context.Context) (api.StatusResponse, error)
}
