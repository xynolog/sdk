package xynologtest

// A xynolog.ContentTransport with no wire, for tests.
//
// It keeps what PutBinary receives and gives it back to a read, and records
// every call made of it. A read of a resource nobody stored fails as
// not-found, as a gateway's would, so a test that forgot to seed its content
// fails where it forgot rather than on bytes the double made up. A read of an
// anchored text nobody seeded fails the same way, though a gateway would
// answer `unknown`: an answer is a test's to give.

import (
	"bytes"
	"context"
	"fmt"
	"io"
	"slices"
	"sync"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/opening"
)

// ContentCall is one call made of the content transport: its operation, as
// the surface table names it (putBinary, getBinary, getBinaryStream,
// getResourceGraph, getAnnotations, getAnchoredText), and what it was given.
type ContentCall struct {
	Operation string
	// Resource is the resource a read names; the zero ResourceId for an
	// upload.
	Resource api.ResourceId
	// Put is what an upload was given; nil for a read.
	Put *api.PutBinaryRequest
}

// InMemoryContent is a content transport that keeps what it is given (see the
// file's documentation).
type InMemoryContent struct {
	mu          sync.Mutex
	stored      map[api.ResourceId]api.ResourceRepresentation
	graphs      map[api.ResourceId]api.GetResourceResponse
	annotations map[api.ResourceId]api.GetAnnotationsResponse
	anchored    map[api.ResourceId]api.AnchoredTextAnswer
	calls       []ContentCall
}

var _ xynolog.ContentTransport = (*InMemoryContent)(nil)

// NewInMemoryContent is an InMemoryContent holding nothing.
func NewInMemoryContent() *InMemoryContent {
	return &InMemoryContent{
		stored:      map[api.ResourceId]api.ResourceRepresentation{},
		graphs:      map[api.ResourceId]api.GetResourceResponse{},
		annotations: map[api.ResourceId]api.GetAnnotationsResponse{},
		anchored:    map[api.ResourceId]api.AnchoredTextAnswer{},
	}
}

// Seed stores content as the bytes of resource.
func (c *InMemoryContent) Seed(resource api.ResourceId, content api.ResourceRepresentation) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.stored[resource] = content
}

// SeedGraph stores graph as the description of resource.
func (c *InMemoryContent) SeedGraph(resource api.ResourceId, graph api.GetResourceResponse) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.graphs[resource] = graph
}

// SeedAnnotations stores annotations as the annotations of resource.
func (c *InMemoryContent) SeedAnnotations(resource api.ResourceId, annotations api.GetAnnotationsResponse) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.annotations[resource] = annotations
}

// SeedAnchoredText stores answer as what a read of resource's anchored text
// is answered.
func (c *InMemoryContent) SeedAnchoredText(resource api.ResourceId, answer api.AnchoredTextAnswer) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.anchored[resource] = answer
}

// Calls is every call made, in order.
func (c *InMemoryContent) Calls() []ContentCall {
	c.mu.Lock()
	defer c.mu.Unlock()
	return slices.Clone(c.calls)
}

func (c *InMemoryContent) record(call ContentCall) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.calls = append(c.calls, call)
}

// notFound is the refusal of a read of what nobody stored.
func notFound(what string, resource api.ResourceId) error {
	return &xynolog.TransportError{Code: api.TransportErrorCodeNotFound, Message: fmt.Sprintf("InMemoryContent: no %s stored for %s", what, resource)}
}

// read is what is stored in held for resource, or not found as what.
func read[T any](c *InMemoryContent, held map[api.ResourceId]T, what string, resource api.ResourceId) (T, error) {
	c.mu.Lock()
	defer c.mu.Unlock()
	value, ok := held[resource]
	if !ok {
		var none T
		return none, notFound(what, resource)
	}
	return value, nil
}

// PutBinary opens the upload's source once, as the SDK's transport does,
// stores its bytes under an id of this double's making, test-content-<n>, and
// reports their size when the source states it, that all of them were sent,
// and the resource made. A source that cannot be opened or read, or that
// gives other than the length it states, fails the upload as the transport
// fails it (xynolog.UploadSourceFailed), and what it opened is closed.
func (c *InMemoryContent) PutBinary(_ context.Context, request api.PutBinaryRequest) *xynolog.Upload {
	return xynolog.NewUpload(func(report func(api.UploadProgress)) (api.CreateResourceResponse, error) {
		source, failed := opening.Of(request.File)
		var total *int
		if source.Length != nil {
			total = new(int(*source.Length))
		}
		// A held file whose size cannot be read has none: the upload begins
		// stating none, and ends with its source's failure.
		var started api.UploadProgress
		if err := started.From(api.UploadProgressStarted{Phase: api.UploadProgressStartedPhaseStarted, TotalBytes: total}); err != nil {
			return api.CreateResourceResponse{}, err
		}
		report(started)
		if failed != nil {
			return api.CreateResourceResponse{}, xynolog.UploadSourceFailed(failed)
		}
		content, failed := readSource(source)
		if failed != nil {
			return api.CreateResourceResponse{}, xynolog.UploadSourceFailed(failed)
		}
		var sent api.UploadProgress
		if err := sent.From(api.UploadProgressProgress{Phase: api.UploadProgressProgressPhaseProgress, BytesUploaded: len(content), TotalBytes: total}); err != nil {
			return api.CreateResourceResponse{}, err
		}
		c.mu.Lock()
		resource, err := api.ParseResourceId(fmt.Sprintf("test-content-%d", len(c.stored)+1))
		if err != nil {
			c.mu.Unlock()
			return api.CreateResourceResponse{}, err
		}
		c.stored[resource] = api.ResourceRepresentation{Data: api.Binary(content), ContentType: request.Format}
		c.calls = append(c.calls, ContentCall{Operation: "putBinary", Put: &request})
		c.mu.Unlock()
		report(sent)
		return api.CreateResourceResponse{ResourceId: resource}, nil
	})
}

func (c *InMemoryContent) GetBinary(_ context.Context, resource api.ResourceId) (api.ResourceRepresentation, error) {
	c.record(ContentCall{Operation: "getBinary", Resource: resource})
	return read(c, c.stored, "content", resource)
}

func (c *InMemoryContent) GetBinaryStream(_ context.Context, resource api.ResourceId) (api.ResourceRepresentationStream, error) {
	c.record(ContentCall{Operation: "getBinaryStream", Resource: resource})
	content, err := read(c, c.stored, "content", resource)
	if err != nil {
		return api.ResourceRepresentationStream{}, err
	}
	return api.ResourceRepresentationStream{Stream: io.NopCloser(bytes.NewReader(content.Data)), ContentType: content.ContentType}, nil
}

func (c *InMemoryContent) GetResourceGraph(_ context.Context, resource api.ResourceId) (api.GetResourceResponse, error) {
	c.record(ContentCall{Operation: "getResourceGraph", Resource: resource})
	return read(c, c.graphs, "description", resource)
}

func (c *InMemoryContent) GetAnnotations(_ context.Context, resource api.ResourceId) (api.GetAnnotationsResponse, error) {
	c.record(ContentCall{Operation: "getAnnotations", Resource: resource})
	return read(c, c.annotations, "annotations", resource)
}

func (c *InMemoryContent) GetAnchoredText(_ context.Context, resource api.ResourceId) (api.AnchoredTextAnswer, error) {
	c.record(ContentCall{Operation: "getAnchoredText", Resource: resource})
	return read(c, c.anchored, "anchored text", resource)
}

// readSource is every byte one opening of source gives, held to the length
// it states, the opening closed.
func readSource(source opening.Source) ([]byte, *opening.Failure) {
	opened, failed := source.Open()
	if failed != nil {
		return nil, failed
	}
	defer opened.Close()
	reading := opening.HeldTo(opened, source.Length)
	var content bytes.Buffer
	buffer := make([]byte, 32<<10)
	for {
		n, ended, failed := reading.Next(buffer)
		if failed != nil {
			return nil, failed
		}
		content.Write(buffer[:n])
		if ended {
			return content.Bytes(), nil
		}
	}
}
