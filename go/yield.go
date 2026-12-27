package xynolog

// Yield: creating resources, by upload, by a generation delegated as a job,
// and by cloning, adding a file or its anchored text to one, and adding a turn
// to a conversation.

import (
	"context"
	"fmt"
	"time"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/timing"
	"github.com/xynolog/sdk/go/mediatypes"
)

// generationStallDeadline is how long a followed generation may run and say
// nothing before its follower gives up on it: a floor, and a wait that grows
// with the length asked for. A generation says nothing while its model writes, so
// the silence it is allowed depends on how much it was asked to write.
func generationStallDeadline(maxTokens *int) time.Duration {
	tokens := timing.GenerationStallAssumedTokensCount
	if maxTokens != nil {
		tokens = max(*maxTokens, 0)
	}
	return max(timing.GenerationStallFloor, time.Duration(tokens)*timing.GenerationStallPerToken)
}

// yieldNamespace is creating resources, and adding a turn to a conversation.
type yieldNamespace struct {
	links   *links
	content ContentTransport
}

// Resource uploads bytes as a new resource, any further files of it with
// them: the upload's progress, and the resource created.
func (n *yieldNamespace) Resource(ctx context.Context, data api.PutBinaryRequest) *Upload[api.CreateResourceResponse] {
	return n.content.PutBinary(ctx, data)
}

// Representation uploads one more file of a resource, beside its display: the
// upload's progress, and the representation as the resource now holds it.
func (n *yieldNamespace) Representation(ctx context.Context, resourceID api.ResourceId, data api.PutRepresentationRequest) *Upload[api.AddRepresentationResponse] {
	return n.content.PutRepresentation(ctx, resourceID, data)
}

// AnchoredText uploads the text of a file whose bytes are not its text, such as
// a PDF, with where each word is, as one of its resource's files: the upload's
// progress, and the representation as the resource now holds it. data says
// which bytes it was read from, and, where those have a text already, which one
// it replaces.
func (n *yieldNamespace) AnchoredText(ctx context.Context, resourceID api.ResourceId, data api.PutAnchoredTextRequest) *Upload[api.AddRepresentationResponse] {
	return n.content.PutAnchoredText(ctx, resourceID, data)
}

// Message uploads a turn of a conversation, its message with it: the upload's
// progress, and the resource the message is. A conversation begins with its
// first turn. The two ids name the turn, so an upload made again under them is
// the same one.
func (n *yieldNamespace) Message(ctx context.Context, conversationID api.ConversationId, turnID api.TurnId, data api.PutMessageRequest) *Upload[api.CreateResourceResponse] {
	return n.content.PutMessage(ctx, conversationID, turnID, data)
}

// Turn adds a turn to a conversation, its message a resource the knowledge
// base has. priorTurnID is the turn it comes after, nil for one that comes
// after none, and runID the model run whose answer it is, which it ends, nil
// when it is no run's. It is confirmed: it returns when the knowledge base
// says it is recorded.
func (n *yieldNamespace) Turn(ctx context.Context, conversationID api.ConversationId, turnID api.TurnId, resourceID api.ResourceId, priorTurnID *api.TurnId, runID *api.RunId, instrument *[]api.Instrument) error {
	_, err := Request(ctx, n.links.wire, bus.YieldAddTurn, api.YieldAddTurnCommand{
		ConversationId: conversationID, TurnId: turnID, ResourceId: resourceID, PriorTurnId: priorTurnID, RunId: runID, Instrument: instrument,
	})
	return err
}

// GivenText uploads a text a model is given beside a conversation, its
// instructions or the definitions of its tools: the upload's progress, and the
// resource it is. The same text is one resource, however often it is uploaded.
func (n *yieldNamespace) GivenText(ctx context.Context, data api.PutGivenTextRequest) *Upload[api.CreateResourceResponse] {
	return n.content.PutGivenText(ctx, data)
}

// Delegate delegates the making of a resource from a gathered context, as a
// yield job: its progress and its completion. The context's focus says what
// the job is about, so the job names no resource. A follower whose job runs and
// says nothing for stallDeadlineMs milliseconds asks for that job to be
// cancelled and ends as stalled; when stallDeadlineMs is nil, for a deadline
// that grows with params.MaxTokens, by the generationStall timings of
// protocol/specs/src/client/timing.json. A job that waits for a worker, the
// first time or to be tried again, is not given up on.
func (n *yieldNamespace) Delegate(params api.GenerationJobParams, stallDeadlineMs *int) *Delegation[api.YieldJobCompleteCommand] {
	if unfocused := focused(params.Context); unfocused != nil {
		return refused[api.YieldJobCompleteCommand](n.links, unfocused)
	}
	within := waitStated(stallDeadlineMs, generationStallDeadline(params.MaxTokens))
	return n.delegated(nil, params, &within)
}

// DelegateAnchoredText delegates the reading of a resource's file for its text,
// as a yield job: its progress and its completion, whose result says what
// became of the text. It says nothing while it reads a page, and a scan's page
// may take minutes, so it is followed for as long as it runs.
func (n *yieldNamespace) DelegateAnchoredText(resourceID api.ResourceId, params api.AnchoredTextJobParams) *Delegation[api.YieldJobCompleteCommand] {
	return n.delegated(&resourceID, params, nil)
}

// delegated is a yield job of params, followed: stall is how long it may run
// and say nothing, or nil for as long as it does.
func (n *yieldNamespace) delegated(resource *api.ResourceId, params api.YieldJobParamsMember, stall *time.Duration) *Delegation[api.YieldJobCompleteCommand] {
	var asked api.YieldJobParams
	err := asked.From(params)
	var create api.JobCreateCommand
	if err == nil {
		err = create.From(api.YieldJobCreateCommand{JobType: api.YieldJobCreateCommandJobTypeYield, ResourceId: resource, Params: asked})
	}
	if err != nil {
		return refused[api.YieldJobCompleteCommand](n.links, transportErrorWithoutResponse(fmt.Sprintf("a yield job whose parameters do not encode: %v", err), api.TransportErrorCodeError))
	}
	return follow[api.YieldJobCompleteCommand](n.links, create, api.JobTypeYield, stall)
}

// focused is the refusal of a gathered context whose focus names no resource,
// neither the one it was gathered for nor the one holding the annotation it was
// gathered for: a job of it would be about nothing. Nil for one that does.
func focused(gathered api.GatheredContext) *TransportError {
	var resource api.GatheredContextFocusResource
	if gathered.Focus.As(&resource) == nil && resource.Kind == api.GatheredContextFocusResourceKindResource && !resource.Resource.Id.IsZero() {
		return nil
	}
	var annotation api.GatheredContextFocusAnnotation
	if gathered.Focus.As(&annotation) == nil && annotation.Kind == api.GatheredContextFocusAnnotationKindAnnotation && !annotation.SourceResource.Id.IsZero() {
		return nil
	}
	return transportErrorWithoutResponse("a gathered context whose focus names no resource", api.TransportErrorCodeError)
}

// CloneToken is a token another resource can be created from: a clone of
// this one.
func (n *yieldNamespace) CloneToken(ctx context.Context, resourceID api.ResourceId) (api.CloneResourceWithTokenResponse, error) {
	answer, err := Request(ctx, n.links.wire, bus.YieldCloneTokenRequested, api.YieldCloneTokenRequest{ResourceId: resourceID})
	return answer.Response, err
}

// FromToken is the resource a clone token was made from.
func (n *yieldNamespace) FromToken(ctx context.Context, token string) (api.ResourceDescriptor, error) {
	answer, err := Request(ctx, n.links.wire, bus.YieldCloneResourceRequested, api.YieldCloneResourceRequest{Token: token})
	return answer.Response.SourceResource, err
}

// CreateFromToken creates a resource as a clone of the one options.Token was
// made from. The source is read first. The clone's content then goes by the
// upload path to options.StorageUri, in the format its source's allows
// (mediatypes.CloneFormat), stating the options' instrument.
func (n *yieldNamespace) CreateFromToken(ctx context.Context, options api.CreateFromTokenOptions) (api.CreateResourceResponse, error) {
	source, err := n.FromToken(ctx, options.Token)
	if err != nil {
		return api.CreateResourceResponse{}, err
	}
	primary, ok, err := PrimaryMediaType(source)
	if err != nil {
		return api.CreateResourceResponse{}, err
	}
	format := mediatypes.CloneFormat("")
	if ok {
		format = mediatypes.CloneFormat(primary)
	}
	return n.content.PutBinary(ctx, api.PutBinaryRequest{
		Name:            options.Name,
		File:            api.ByteSourceOf([]byte(options.Content)),
		Format:          format.MediaType,
		StorageUri:      options.StorageUri,
		CloneToken:      &options.Token,
		ArchiveOriginal: options.ArchiveOriginal,
		Instrument:      options.Instrument,
	}).Wait(ctx)
}

// Clone signals that a clone of the open resource is wanted.
func (n *yieldNamespace) Clone() error {
	return signal(n.links, bus.YieldClone, bus.Empty{}, api.Envelope{})
}
