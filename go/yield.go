package xynolog

// Yield: creating resources, by upload, by a generation delegated as a job,
// and by cloning.

import (
	"context"
	"fmt"
	"math"
	"time"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/timing"
	"github.com/xynolog/sdk/go/mediatypes"
)

// generationStallDeadline is how long a followed generation may say nothing
// before its follower gives up on it: a floor, and a wait that grows with
// the length asked for. A generation says nothing while its model writes, so
// the silence it is allowed depends on how much it was asked to write.
func generationStallDeadline(maxTokens *float64) time.Duration {
	tokens := float64(timing.GenerationStallAssumedTokensCount)
	if maxTokens != nil {
		tokens = math.Max(*maxTokens, 0)
	}
	// Rounded to the millisecond, as every SDK states the wait.
	grown := time.Duration(math.Round(float64(timing.GenerationStallPerToken.Milliseconds())*tokens)) * time.Millisecond
	return max(timing.GenerationStallFloor, grown)
}

// YieldNamespace is creating resources.
type YieldNamespace struct {
	links   *links
	content ContentTransport
}

// Resource uploads bytes as a new resource: the upload's progress, and the
// resource created.
func (n *YieldNamespace) Resource(ctx context.Context, data api.PutBinaryRequest) *Upload {
	return n.content.PutBinary(ctx, data)
}

// Delegate delegates the making of a resource from a gathered context, as a
// yield job: its progress and its completion. The context's focus says what
// the job is about, so the job names no resource. A follower that hears
// nothing for stallDeadline asks for that job to be cancelled and ends as
// stalled; when stallDeadline is zero, for a deadline that grows with
// params.MaxTokens, by the generationStall timings of
// protocol/specs/src/client/timing.json.
func (n *YieldNamespace) Delegate(params api.GenerationJobParams, stallDeadline time.Duration) *Delegation[api.YieldJobCompleteCommand] {
	about, unfocused := focusOf(params.Context)
	if unfocused != nil {
		return refused[api.YieldJobCompleteCommand](n.links, unfocused)
	}
	within := stallDeadline
	if within == 0 {
		within = generationStallDeadline(params.MaxTokens)
	}
	var create api.JobCreateCommand
	if err := create.From(api.YieldJobCreateCommand{JobType: api.YieldJobCreateCommandJobTypeYield, Params: params}); err != nil {
		return refused[api.YieldJobCompleteCommand](n.links, transportErrorWithoutResponse(fmt.Sprintf("a yield job whose parameters do not encode: %v", err), api.TransportErrorCodeError))
	}
	return follow[api.YieldJobCompleteCommand](n.links, create, api.JobTypeYield, about, &within)
}

// focusOf is the resource a gathered context is about: the resource it was
// gathered for, or the one holding the annotation it was gathered for.
func focusOf(gathered api.GatheredContext) (api.ResourceId, *TransportError) {
	var resource api.GatheredContextFocusResource
	if gathered.Focus.As(&resource) == nil && resource.Kind == api.GatheredContextFocusResourceKindResource && !resource.Resource.Id.IsZero() {
		return resource.Resource.Id, nil
	}
	var annotation api.GatheredContextFocusAnnotation
	if gathered.Focus.As(&annotation) == nil && annotation.Kind == api.GatheredContextFocusAnnotationKindAnnotation && !annotation.SourceResource.Id.IsZero() {
		return annotation.SourceResource.Id, nil
	}
	return api.ResourceId{}, transportErrorWithoutResponse("a gathered context whose focus names no resource", api.TransportErrorCodeError)
}

// CloneToken is a token another resource can be created from: a clone of
// this one.
func (n *YieldNamespace) CloneToken(ctx context.Context, resourceID api.ResourceId) (api.CloneResourceWithTokenResponse, error) {
	answer, err := Request(ctx, n.links.wire, bus.YieldCloneTokenRequested, api.YieldCloneTokenRequest{ResourceId: resourceID})
	return answer.Response, err
}

// FromToken is the resource a clone token was made from.
func (n *YieldNamespace) FromToken(ctx context.Context, token string) (api.ResourceDescriptor, error) {
	answer, err := Request(ctx, n.links.wire, bus.YieldCloneResourceRequested, api.YieldCloneResourceRequest{Token: token})
	return answer.Response.SourceResource, err
}

// CreateFromToken creates a resource as a clone of the one options.Token was
// made from. The source is read first. The clone's content then goes by the
// upload path, in the format its source's allows (mediatypes.CloneFormat)
// and under a name made from its own.
func (n *YieldNamespace) CreateFromToken(ctx context.Context, options api.CreateFromTokenOptions) (api.CreateResourceResponse, error) {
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
		StorageUri:      mediatypes.StorageURI(options.Name, format),
		CloneToken:      &options.Token,
		ArchiveOriginal: options.ArchiveOriginal,
	}).Wait(ctx)
}

// Clone signals that a clone of the open resource is wanted.
func (n *YieldNamespace) Clone() {
	signal(n.links, bus.YieldClone, bus.Empty{}, api.Envelope{})
}
