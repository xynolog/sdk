package xynologtest

// A xynolog.ContentTransport with no wire, for tests.
//
// It keeps the files its uploads receive and gives them back to a read, and
// records every call made of it. A turn's message and a text a model is given
// are each a resource like any other. A read of a resource or of a checksum
// nobody stored fails as not-found, and so does a file added to a resource
// nobody stored, as a gateway's would, so a test that forgot to seed its
// content fails where it forgot rather than on what the double made up. So
// does a read of a conversation or of a run nobody seeded: what a test puts is
// recorded, and makes neither.
//
// An anchored text is one of its resource's files, and is refused as a
// knowledge base refuses it. What a read of a resource's anchored text gives is
// what a test seeded, and not what was put. A resource's description goes over
// the bus and is a test's to answer: Representations gives what it says of the
// resource's files.
//
// No file replaces one, as in a knowledge base: bytes a resource does not hold
// yet, sent to a StorageUri where a file is already, of any resource or of the
// same upload, fail as conflict, and nothing of that upload is stored.

import (
	"bytes"
	"context"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"io"
	"net/http"
	"reflect"
	"slices"
	"sync"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/opening"
	"github.com/xynolog/sdk/go/internal/optional"
	"github.com/xynolog/sdk/go/internal/resourcepath"
	"github.com/xynolog/sdk/go/mediatypes"
	"github.com/xynolog/sdk/go/servicetexts"
)

// ContentCall is one call made of the content transport: its operation, as
// the surface table names it (putBinary, putRepresentation, putAnchoredText,
// putMessage, putGivenText, getBinary, getBinaryStream, getAnchoredText,
// getResourceGraph, getAnnotations, getConversation, getConversationRun), and
// what it was given.
type ContentCall struct {
	Operation string
	// Resource is the resource a read or an upload of one more file names; the
	// zero ResourceId for any other call.
	Resource api.ResourceId
	// Checksum is the one a read of a resource's bytes names; nil for a read of
	// its display, and for any other call.
	Checksum *string
	// Put is what an upload of a resource was given; nil for any other call.
	Put *api.PutBinaryRequest
	// Added is what an upload of one more file was given; nil for any other
	// call.
	Added *api.PutRepresentationRequest
	// AnchoredText is what an upload of an anchored text was given; nil for any
	// other call.
	AnchoredText *api.PutAnchoredTextRequest
	// Message is what an upload of a turn's message was given; nil for any
	// other call.
	Message *api.PutMessageRequest
	// GivenText is what an upload of a text a model is given was given; nil for
	// any other call.
	GivenText *api.PutGivenTextRequest
	// Conversation is the conversation a read or an upload of a message names;
	// the zero ConversationId for any other call.
	Conversation api.ConversationId
	// Turn is the turn an upload of a message names; the zero TurnId for any
	// other call.
	Turn api.TurnId
	// Run is the run a read names; the zero RunId for any other call.
	Run api.RunId
}

// storedFile is a file a resource holds: what a description would say of it,
// and its bytes.
type storedFile struct {
	representation api.Representation
	data           api.Binary
}

func (f storedFile) isDisplay() bool {
	return *f.representation.Rel == api.RepresentationRelDisplay
}

func (f storedFile) isAnchoredText() bool {
	return *f.representation.Rel == api.RepresentationRelAnchoredText
}

// fileOf is data as a file a resource holds, stated as stated says, with the
// checksum and the size of its bytes. An empty language is none, as an upload
// sends none.
func fileOf(stated api.Representation, data []byte) storedFile {
	sum := sha256.Sum256(data)
	stated.Checksum, stated.ByteSize, stated.Language = new(hex.EncodeToString(sum[:])), new(len(data)), optional.Text(optional.Said(stated.Language))
	return storedFile{representation: stated, data: data}
}

// addedFile is data as the file request adds to a resource.
func addedFile(request api.PutRepresentationRequest, data []byte) storedFile {
	return fileOf(api.Representation{
		MediaType: request.Format, Rel: new(api.RepresentationRel(request.Rel)), StorageUri: &request.StorageUri, Language: request.Language,
		Instrument: request.Instrument,
	}, data)
}

// InMemoryContent is a content transport that keeps what it is given (see the
// file's documentation).
type InMemoryContent struct {
	mu            sync.Mutex
	stored        map[api.ResourceId][]storedFile
	messages      map[turnOf]api.ResourceId
	givenTexts    map[string]api.ResourceId
	anchored      map[api.ResourceId]api.AnchoredTextAnswer
	graphs        map[api.ResourceId]api.GetResourceResponse
	annotations   map[api.ResourceId]api.GetAnnotationsResponse
	conversations map[api.ConversationId]api.Conversation
	runs          map[runOf]api.ConversationRunDetail
	calls         []ContentCall
}

// turnOf is a turn, and the conversation it is of.
type turnOf struct {
	conversation api.ConversationId
	turn         api.TurnId
}

// runOf is a run, and the conversation it is over.
type runOf struct {
	conversation api.ConversationId
	run          api.RunId
}

func (r runOf) String() string { return r.conversation.String() + "/" + r.run.String() }

var _ xynolog.ContentTransport = (*InMemoryContent)(nil)

// NewInMemoryContent is an InMemoryContent holding nothing.
func NewInMemoryContent() *InMemoryContent {
	return &InMemoryContent{
		stored:        map[api.ResourceId][]storedFile{},
		messages:      map[turnOf]api.ResourceId{},
		givenTexts:    map[string]api.ResourceId{},
		anchored:      map[api.ResourceId]api.AnchoredTextAnswer{},
		graphs:        map[api.ResourceId]api.GetResourceResponse{},
		annotations:   map[api.ResourceId]api.GetAnnotationsResponse{},
		conversations: map[api.ConversationId]api.Conversation{},
		runs:          map[runOf]api.ConversationRunDetail{},
	}
}

// Seed stores content as resource's display, in place of the one it had.
func (c *InMemoryContent) Seed(resource api.ResourceId, content api.ResourceRepresentation) {
	c.mu.Lock()
	defer c.mu.Unlock()
	display := fileOf(api.Representation{MediaType: content.ContentType, Rel: new(api.RepresentationRelDisplay)}, content.Data)
	c.stored[resource] = append(slices.DeleteFunc(c.stored[resource], storedFile.isDisplay), display)
}

// SeedAnchoredText stores answer as what a read of resource's anchored text
// gives.
func (c *InMemoryContent) SeedAnchoredText(resource api.ResourceId, answer api.AnchoredTextAnswer) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.anchored[resource] = answer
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

// SeedConversation stores conversation, as a read of it is given it.
func (c *InMemoryContent) SeedConversation(conversation api.Conversation) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.conversations[conversation.ConversationId] = conversation
}

// SeedConversationRun stores run, as a read of it is given it.
func (c *InMemoryContent) SeedConversationRun(run api.ConversationRunDetail) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.runs[runOf{conversation: run.ConversationId, run: run.Run.RunId}] = run
}

// Representations is what resource says of each file it holds, its display
// first: what its description has as its representations. None for a resource
// nobody stored.
func (c *InMemoryContent) Representations(resource api.ResourceId) []api.Representation {
	c.mu.Lock()
	defer c.mu.Unlock()
	said := []api.Representation{}
	for _, held := range c.stored[resource] {
		said = append(said, held.representation)
	}
	return said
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

// notFound is the refusal of a call that names what nobody stored.
func notFound(what string, of fmt.Stringer) error {
	return xynolog.TransportErrorOfStatus(fmt.Sprintf("InMemoryContent: no %s stored for %s", what, of), http.StatusNotFound, 0, false)
}

// badRequest is the refusal of an upload that no knowledge base takes, for why.
func badRequest(why string) error {
	return xynolog.TransportErrorOfStatus(why, http.StatusBadRequest, 0, false)
}

// read is what is stored in held for of, or not found as what.
func read[K interface {
	comparable
	fmt.Stringer
}, T any](c *InMemoryContent, held map[K]T, what string, of K) (T, error) {
	c.mu.Lock()
	defer c.mu.Unlock()
	value, ok := held[of]
	if !ok {
		var none T
		return none, notFound(what, of)
	}
	return value, nil
}

// made stores files as those of a resource of this double's making,
// test-content-<n>. The caller holds c.mu.
func (c *InMemoryContent) made(files ...storedFile) (api.ResourceId, error) {
	resource, err := api.ParseResourceId(fmt.Sprintf("test-content-%d", len(c.stored)+1))
	if err != nil {
		return api.ResourceId{}, err
	}
	c.stored[resource] = files
	return resource, nil
}

// madeOnce is the resource made for key, and one made of file where none has
// been. The caller holds c.mu.
func madeOnce[K comparable](c *InMemoryContent, resources map[K]api.ResourceId, key K, file storedFile) (api.ResourceId, error) {
	if resource, found := resources[key]; found {
		return resource, nil
	}
	resource, err := c.made(file)
	if err != nil {
		return api.ResourceId{}, err
	}
	resources[key] = resource
	return resource, nil
}

// hold is files, a resource's, with file among them, and what the resource then
// says of it. A resource holds the same bytes once: of bytes it holds already,
// that is what it said of them, and files are as they were. Where one of files
// or of any resource is at file's place, file is refused as conflict in
// placeTaken's words. The caller holds c.mu.
func (c *InMemoryContent) hold(files []storedFile, file storedFile, placeTaken func(uri string) string) ([]storedFile, api.Representation, error) {
	for _, held := range files {
		if *held.representation.Checksum == *file.representation.Checksum {
			return files, held.representation, nil
		}
	}
	place := *file.representation.StorageUri
	isThere := func(held storedFile) bool {
		return held.representation.StorageUri != nil && *held.representation.StorageUri == place
	}
	isTaken := slices.ContainsFunc(files, isThere)
	for _, others := range c.stored {
		isTaken = isTaken || slices.ContainsFunc(others, isThere)
	}
	if isTaken {
		return nil, api.Representation{}, xynolog.TransportErrorOfStatus(placeTaken(place), http.StatusConflict, 0, false)
	}
	return append(files, file), file.representation, nil
}

// holdText is files, a resource's, with data among them as the anchored text of
// its display, in place of the one it has, and what the resource then says of
// it. It is refused in the order and the words of the Archivist's refusals:
// bytes that are none, a display whose text is not derived, a text of other
// bytes, and one in place of another than they have.
func holdText(files []storedFile, request api.PutAnchoredTextRequest, data []byte) ([]storedFile, api.Representation, error) {
	var none api.Representation
	if _, err := xynolog.UnpackAnchoredText(data); err != nil {
		return nil, none, badRequest(err.Error())
	}
	display := files[slices.IndexFunc(files, storedFile.isDisplay)].representation
	if !mediatypes.DerivesTextOf(display.MediaType) {
		return nil, none, badRequest(servicetexts.ArchivistMessagesHttpRepresentationTextNotDerived(display.MediaType))
	}
	if *display.Checksum != request.ContentChecksum {
		return nil, none, badRequest(servicetexts.ArchivistMessagesHttpRepresentationTextOfOtherContent())
	}
	text := fileOf(api.Representation{
		MediaType: string(api.AnchoredTextFieldsFormatApplicationVndXynologAnchoredTextPlusJson), Rel: new(api.RepresentationRelAnchoredText),
		ContentChecksum: &request.ContentChecksum, Language: request.Language, Instrument: request.Instrument,
	}, data)
	had := slices.IndexFunc(files, storedFile.isAnchoredText)
	named := "none"
	if had >= 0 {
		// Sent again, it is the one they have, whatever it is in place of.
		if reflect.DeepEqual(files[had].representation, text.representation) {
			return files, text.representation, nil
		}
		named = *files[had].representation.Checksum
	}
	if (had >= 0) != (request.Replaces != nil) || request.Replaces != nil && *request.Replaces != named {
		return nil, none, xynolog.TransportErrorOfStatus(servicetexts.ArchivistMessagesHttpRepresentationTextReplaced(named), http.StatusConflict, 0, false)
	}
	return append(slices.DeleteFunc(slices.Clone(files), storedFile.isAnchoredText), text), text.representation, nil
}

// receive opens each source of an upload by method to path once, reads it as
// the SDK's transport does, and is their bytes. It reports their size when
// each source states its own, and that all of them were sent. A source that
// cannot be opened or read, or that gives other than the length it states,
// fails the upload as the transport fails it (xynolog.UploadSourceFailed), and
// what it opened is closed.
func receive(method, path string, report func(api.UploadProgress), files ...api.ByteSource) ([][]byte, error) {
	sources, size, failed := opening.Each(files)
	var total *int
	if size != nil {
		total = new(int(*size))
	}
	// A held file whose size cannot be read has none: the upload begins
	// stating none, and ends with its source's failure.
	var started, sent api.UploadProgress
	if err := started.From(api.UploadProgressStarted{Phase: api.UploadProgressStartedPhaseStarted, TotalBytes: total}); err != nil {
		return nil, err
	}
	report(started)
	if failed != nil {
		return nil, xynolog.UploadSourceFailed(method, path, failed)
	}
	var contents [][]byte
	received := 0
	for _, source := range sources {
		content, failed := readSource(source)
		if failed != nil {
			return nil, xynolog.UploadSourceFailed(method, path, failed)
		}
		contents = append(contents, content)
		received += len(content)
	}
	if err := sent.From(api.UploadProgressProgress{Phase: api.UploadProgressProgressPhaseProgress, BytesUploaded: received, TotalBytes: total}); err != nil {
		return nil, err
	}
	report(sent)
	return contents, nil
}

// PutBinary receives the upload's files (see receive), and stores them under
// an id of this double's making, test-content-<n>.
func (c *InMemoryContent) PutBinary(_ context.Context, request api.PutBinaryRequest) *xynolog.Upload[api.CreateResourceResponse] {
	return xynolog.NewUpload(func(created api.CreateResourceResponse) api.ResourceId { return created.ResourceId }, func(report func(api.UploadProgress)) (api.CreateResourceResponse, error) {
		var further []api.PutRepresentationRequest
		if request.Representations != nil {
			further = *request.Representations
		}
		files := []api.ByteSource{request.File}
		for _, added := range further {
			files = append(files, added.File)
		}
		contents, err := receive(xynolog.RouteUploadResource.Method, xynolog.RouteUploadResource.Path, report, files...)
		if err != nil {
			return api.CreateResourceResponse{}, err
		}
		c.mu.Lock()
		defer c.mu.Unlock()
		c.calls = append(c.calls, ContentCall{Operation: "putBinary", Put: &request})
		brought := []storedFile{fileOf(api.Representation{
			MediaType: request.Format, Rel: new(api.RepresentationRelDisplay), StorageUri: &request.StorageUri, Language: request.Language,
			Instrument: request.Instrument,
		}, contents[0])}
		for i, added := range further {
			brought = append(brought, addedFile(added, contents[i+1]))
		}
		var held []storedFile
		for _, file := range brought {
			if held, _, err = c.hold(held, file, servicetexts.ArchivistMessagesHttpUploadPlaceTaken); err != nil {
				return api.CreateResourceResponse{}, err
			}
		}
		resource, err := c.made(held...)
		if err != nil {
			return api.CreateResourceResponse{}, err
		}
		return api.CreateResourceResponse{ResourceId: resource}, nil
	})
}

// PutRepresentation receives the upload's file (see receive), stores it as
// one of resource's, and answers with what resource then says of it. A resource
// with nothing stored is not found.
func (c *InMemoryContent) PutRepresentation(_ context.Context, resource api.ResourceId, request api.PutRepresentationRequest) *xynolog.Upload[api.AddRepresentationResponse] {
	return xynolog.NewUpload(func(api.AddRepresentationResponse) api.ResourceId { return resource }, func(report func(api.UploadProgress)) (api.AddRepresentationResponse, error) {
		contents, err := receive(xynolog.RouteUploadRepresentation.Method, resourcepath.Of(xynolog.RouteUploadRepresentation.Path, resource), report, request.File)
		if err != nil {
			return api.AddRepresentationResponse{}, err
		}
		c.mu.Lock()
		defer c.mu.Unlock()
		c.calls = append(c.calls, ContentCall{Operation: "putRepresentation", Resource: resource, Added: &request})
		if len(c.stored[resource]) == 0 {
			return api.AddRepresentationResponse{}, notFound("content", resource)
		}
		held, representation, err := c.hold(c.stored[resource], addedFile(request, contents[0]), servicetexts.ArchivistMessagesHttpRepresentationPlaceTaken)
		if err != nil {
			return api.AddRepresentationResponse{}, err
		}
		c.stored[resource] = held
		return api.AddRepresentationResponse{Representation: representation}, nil
	})
}

// PutAnchoredText receives the upload's file (see receive), stores it as the
// anchored text of resource's display (see holdText), and answers with what
// resource then says of it. A resource with nothing stored is not found.
func (c *InMemoryContent) PutAnchoredText(_ context.Context, resource api.ResourceId, request api.PutAnchoredTextRequest) *xynolog.Upload[api.AddRepresentationResponse] {
	return xynolog.NewUpload(func(api.AddRepresentationResponse) api.ResourceId { return resource }, func(report func(api.UploadProgress)) (api.AddRepresentationResponse, error) {
		contents, err := receive(xynolog.RouteUploadRepresentation.Method, resourcepath.Of(xynolog.RouteUploadRepresentation.Path, resource), report, request.File)
		if err != nil {
			return api.AddRepresentationResponse{}, err
		}
		c.mu.Lock()
		defer c.mu.Unlock()
		c.calls = append(c.calls, ContentCall{Operation: "putAnchoredText", Resource: resource, AnchoredText: &request})
		if len(c.stored[resource]) == 0 {
			return api.AddRepresentationResponse{}, notFound("content", resource)
		}
		held, representation, err := holdText(c.stored[resource], request, contents[0])
		if err != nil {
			return api.AddRepresentationResponse{}, err
		}
		c.stored[resource] = held
		return api.AddRepresentationResponse{Representation: representation}, nil
	})
}

// PutMessage receives the upload's file (see receive), and stores it as the
// message of turn: a resource of this double's making, the same one however
// often the turn is put.
func (c *InMemoryContent) PutMessage(_ context.Context, conversation api.ConversationId, turn api.TurnId, request api.PutMessageRequest) *xynolog.Upload[api.CreateResourceResponse] {
	return xynolog.NewUpload(func(created api.CreateResourceResponse) api.ResourceId { return created.ResourceId }, func(report func(api.UploadProgress)) (api.CreateResourceResponse, error) {
		contents, err := receive(xynolog.RouteUploadMessage.Method, resourcepath.OfTurn(xynolog.RouteUploadMessage.Path, conversation, turn), report, request.File)
		if err != nil {
			return api.CreateResourceResponse{}, err
		}
		c.mu.Lock()
		defer c.mu.Unlock()
		c.calls = append(c.calls, ContentCall{Operation: "putMessage", Conversation: conversation, Turn: turn, Message: &request})
		resource, err := madeOnce(c, c.messages, turnOf{conversation: conversation, turn: turn}, fileOf(api.Representation{
			MediaType: request.Format, Rel: new(api.RepresentationRelDisplay), Instrument: request.Instrument,
		}, contents[0]))
		return api.CreateResourceResponse{ResourceId: resource}, err
	})
}

// PutGivenText receives the upload's file (see receive), and stores it as a
// resource of this double's making, the same one however often the text is
// put. A word a gateway takes no text for fails as the transport fails it.
func (c *InMemoryContent) PutGivenText(_ context.Context, request api.PutGivenTextRequest) *xynolog.Upload[api.CreateResourceResponse] {
	return xynolog.NewUpload(func(created api.CreateResourceResponse) api.ResourceId { return created.ResourceId }, func(report func(api.UploadProgress)) (api.CreateResourceResponse, error) {
		format, err := xynolog.GivenTextFormat(request.MadeAs)
		if err != nil {
			return api.CreateResourceResponse{}, &xynolog.TransportError{Code: api.TransportErrorCodeError, Message: fmt.Sprintf("an upload that cannot be written: %v", err)}
		}
		contents, err := receive(xynolog.RouteUploadGivenText.Method, xynolog.RouteUploadGivenText.Path, report, request.File)
		if err != nil {
			return api.CreateResourceResponse{}, err
		}
		c.mu.Lock()
		defer c.mu.Unlock()
		c.calls = append(c.calls, ContentCall{Operation: "putGivenText", GivenText: &request})
		resource, err := madeOnce(c, c.givenTexts, string(contents[0]), fileOf(api.Representation{
			MediaType: format, Rel: new(api.RepresentationRelDisplay),
		}, contents[0]))
		return api.CreateResourceResponse{ResourceId: resource}, err
	})
}

// content is the file of resource's that checksum names, its display where it
// is nil, or not found.
func (c *InMemoryContent) content(resource api.ResourceId, checksum *string) (api.ResourceRepresentation, error) {
	c.mu.Lock()
	defer c.mu.Unlock()
	named := storedFile.isDisplay
	if checksum != nil {
		named = func(file storedFile) bool { return *file.representation.Checksum == *checksum }
	}
	at := slices.IndexFunc(c.stored[resource], named)
	if at < 0 {
		return api.ResourceRepresentation{}, notFound("content", resource)
	}
	found := c.stored[resource][at]
	return api.ResourceRepresentation{Data: found.data, ContentType: found.representation.MediaType}, nil
}

func (c *InMemoryContent) GetBinary(_ context.Context, resource api.ResourceId, checksum *string) (api.ResourceRepresentation, error) {
	c.record(ContentCall{Operation: "getBinary", Resource: resource, Checksum: checksum})
	return c.content(resource, checksum)
}

func (c *InMemoryContent) GetBinaryStream(_ context.Context, resource api.ResourceId, checksum *string) (api.ResourceRepresentationStream, error) {
	c.record(ContentCall{Operation: "getBinaryStream", Resource: resource, Checksum: checksum})
	content, err := c.content(resource, checksum)
	if err != nil {
		return api.ResourceRepresentationStream{}, err
	}
	return api.ResourceRepresentationStream{Stream: io.NopCloser(bytes.NewReader(content.Data)), ContentType: content.ContentType}, nil
}

func (c *InMemoryContent) GetAnchoredText(_ context.Context, resource api.ResourceId) (api.AnchoredTextAnswer, error) {
	c.record(ContentCall{Operation: "getAnchoredText", Resource: resource})
	return read(c, c.anchored, "anchored text", resource)
}

func (c *InMemoryContent) GetResourceGraph(_ context.Context, resource api.ResourceId) (api.GetResourceResponse, error) {
	c.record(ContentCall{Operation: "getResourceGraph", Resource: resource})
	return read(c, c.graphs, "description", resource)
}

func (c *InMemoryContent) GetAnnotations(_ context.Context, resource api.ResourceId) (api.GetAnnotationsResponse, error) {
	c.record(ContentCall{Operation: "getAnnotations", Resource: resource})
	return read(c, c.annotations, "annotations", resource)
}

func (c *InMemoryContent) GetConversation(_ context.Context, conversation api.ConversationId) (api.Conversation, error) {
	c.record(ContentCall{Operation: "getConversation", Conversation: conversation})
	return read(c, c.conversations, "conversation", conversation)
}

func (c *InMemoryContent) GetConversationRun(_ context.Context, conversation api.ConversationId, run api.RunId) (api.ConversationRunDetail, error) {
	c.record(ContentCall{Operation: "getConversationRun", Conversation: conversation, Run: run})
	return read(c, c.runs, "run", runOf{conversation: conversation, run: run})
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
