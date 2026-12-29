// Command xynolog-go-wire-driver is the Go SDK's wire driver: the program the
// SDK conformance suite talks to in the Go SDK's place
// (protocol/conformance/sdk/README.md, § The driver protocol). It holds a
// transport, and reaches it only as an application does, through what the
// SDK exports, so what the suite observes is what a caller of the SDK gets.
package main

import (
	"bytes"
	"context"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"slices"
	"sync"
	"time"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/conformance/internal/protocol"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/trace"
)

// renewals is the refresher a case's renewals give the client: each time it
// is asked, the next of them, made the client's token as a session makes it;
// none once they run out.
type renewals struct {
	mu     sync.Mutex
	tokens []string
	token  *xynolog.Variable[string]
}

func (r *renewals) Refresh(context.Context, string) (string, bool) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if len(r.tokens) == 0 {
		return "", false
	}
	renewed := r.tokens[0]
	r.tokens = r.tokens[1:]
	r.token.Set(renewed)
	return renewed, true
}

type client struct {
	token     *xynolog.Variable[string]
	transport *xynolog.HTTPTransport
	content   *xynolog.HTTPContentTransport
}

type wire struct {
	abandoner protocol.Abandoner

	mu     sync.Mutex
	client *client
	// held is the holds subscribe-resource took, per resource, newest last.
	held map[string][]func()
	// reported is the state last reported.
	reported api.ConnectionState
	// heldIn is the directory the files an upload-held writes are kept in,
	// made by the first of them; heldFiles is each, open for reading, by the
	// name it was given.
	heldIn    string
	heldFiles map[string]*os.File
	// reporters is what reports what the client observes; stopReporting ends
	// the ones that do not end with the transport.
	reporters     sync.WaitGroup
	stopReporting context.CancelFunc
}

func (w *wire) Operations() []string {
	return []string{
		"open", "close", "set-token", "listen", "subscribe-resource", "release-resource", "emit", "request", "abandon",
		"put", "upload", "upload-unsized", "upload-held", "resize-held", "put-representation", "put-anchored-text", "get", "get-stream",
		"graph", "annotations",
		"put-message", "put-given-text", "conversation", "conversation-run",
		"health", "status", "current-user", "media-url", "protected-resource-metadata", "sync",
	}
}

func (w *wire) current() (*client, error) {
	w.mu.Lock()
	defer w.mu.Unlock()
	if w.client == nil {
		return nil, protocol.Misused("no transport is open")
	}
	return w.client, nil
}

// report reports the state the transport is in, unless it is the one last
// reported.
func (w *wire) report(state api.ConnectionState) {
	w.mu.Lock()
	defer w.mu.Unlock()
	if w.reported != state {
		w.reported = state
		protocol.Say(api.ConformanceDriverLineState{State: string(state)})
	}
}

func (w *wire) Run(ctx context.Context, id uint64, op string, args protocol.Arguments) (any, error) {
	switch op {
	case "open":
		return w.open(args)
	case "close":
		c, err := w.current()
		if err != nil {
			return nil, err
		}
		c.transport.Close()
		return nil, nil
	case "set-token":
		c, err := w.current()
		if err != nil {
			return nil, err
		}
		token, err := protocol.Text(args, "token")
		if err != nil {
			return nil, err
		}
		c.token.Set(token)
		return nil, nil
	case "listen":
		return w.listen(args)
	case "subscribe-resource":
		c, err := w.current()
		if err != nil {
			return nil, err
		}
		text, err := protocol.Text(args, "resource")
		if err != nil {
			return nil, err
		}
		resource, err := api.ParseResourceId(text)
		if err != nil {
			return nil, protocol.Misused("resource: %v", err)
		}
		release := c.transport.SubscribeToResource(resource)
		w.mu.Lock()
		w.held[text] = append(w.held[text], release)
		w.mu.Unlock()
		return nil, nil
	case "release-resource":
		text, err := protocol.Text(args, "resource")
		if err != nil {
			return nil, err
		}
		w.mu.Lock()
		holds := w.held[text]
		if len(holds) == 0 {
			w.mu.Unlock()
			return nil, protocol.Misused("nothing holds %s", text)
		}
		release := holds[len(holds)-1]
		w.held[text] = holds[:len(holds)-1]
		w.mu.Unlock()
		release()
		return nil, nil
	case "emit":
		return w.emit(ctx, args)
	case "request":
		return w.request(ctx, args)
	case "abandon":
		request, err := protocol.Count(args, "request")
		if err != nil {
			return nil, err
		}
		if !w.abandoner.Abandon(request) {
			return nil, protocol.Misused("no such request is unsettled")
		}
		return nil, nil
	case "put":
		return w.put(ctx, args, false, id, sized)
	case "upload":
		return w.put(ctx, args, true, id, sized)
	case "upload-unsized":
		return w.put(ctx, args, true, id, unsized)
	case "upload-held":
		return w.put(ctx, args, true, id, w.heldSource)
	case "resize-held":
		return w.resizeHeld(args)
	case "put-representation":
		return w.putRepresentation(ctx, args)
	case "put-anchored-text":
		return w.putAnchoredText(ctx, args)
	case "get":
		return w.get(ctx, args, false)
	case "get-stream":
		return w.get(ctx, args, true)
	case "graph", "annotations":
		return w.ofResource(ctx, op, args)
	case "media-url":
		return w.mediaUrl(ctx, args)
	case "put-message":
		return w.putMessage(ctx, args)
	case "put-given-text":
		return w.putGivenText(ctx, args)
	case "conversation", "conversation-run":
		return w.ofConversation(ctx, op, args)
	case "health", "status", "current-user", "protected-resource-metadata":
		return w.gateway(ctx, op)
	case "sync":
		// Answers after everything the transport reported before it: the
		// suite's way to know it has read every state the connection was in.
		if c, err := w.current(); err == nil {
			w.report(c.transport.State().Value())
		}
		return nil, nil
	}
	return nil, protocol.Misused("%s is not an operation of this driver", op)
}

func (w *wire) open(args protocol.Arguments) (any, error) {
	w.mu.Lock()
	opened := w.client != nil
	w.mu.Unlock()
	if opened {
		return nil, protocol.Misused("a transport is already open")
	}
	timing := xynolog.DefaultTransportTiming()
	if err := protocol.Timing(args, nil, &timing, nil); err != nil {
		return nil, err
	}
	baseURL, err := protocol.Text(args, "baseUrl")
	if err != nil {
		return nil, err
	}
	stated, err := protocol.Text(args, "token")
	if err != nil {
		return nil, err
	}
	names, err := protocol.Texts(args, "channels")
	if err != nil {
		return nil, err
	}
	channels := make([]bus.Channel, len(names))
	for i, name := range names {
		channels[i] = bus.Channel(name)
	}
	token := xynolog.NewVariable(stated)
	config := xynolog.HTTPTransportConfig{BaseURL: baseURL, Token: token, Channels: channels, HTTP: &http.Client{}, Timing: timing}
	if _, given := args["renewals"]; given {
		tokens, err := protocol.Texts(args, "renewals")
		if err != nil {
			return nil, err
		}
		config.Refresher = &renewals{tokens: tokens, token: token}
	}
	transport := xynolog.NewHTTPTransport(config)
	// Taken at once, so every failure from the first request on is said, each
	// before the call that met it returns, until the transport closes.
	transport.Failures(func(failure *xynolog.TransportError) {
		protocol.Say(api.ConformanceDriverLineErrorStream{Error: protocol.Failure(failure)})
	})
	reporting, stop := context.WithCancel(context.Background())
	w.mu.Lock()
	w.client = &client{token: token, transport: transport, content: xynolog.NewHTTPContentTransport(transport)}
	w.stopReporting = stop
	w.mu.Unlock()
	w.reporters.Add(1)
	go func() {
		defer w.reporters.Done()
		for state := range transport.State().Changes(reporting) {
			w.report(state)
		}
	}()
	return nil, nil
}

func (w *wire) listen(args protocol.Arguments) (any, error) {
	c, err := w.current()
	if err != nil {
		return nil, err
	}
	channel, err := protocol.Text(args, "channel")
	if err != nil {
		return nil, err
	}
	frames, err := c.transport.Frames(context.Background(), bus.Channel(channel))
	if err != nil {
		return nil, err
	}
	w.reporters.Add(1)
	go func() {
		defer w.reporters.Done()
		for frame, refused := range frames {
			// The suite's backend sends only frames BusFrame allows, and its protocol has no line for
			// a refusal: a frame the transport refused is its bug, which ends the driver.
			if refused != nil {
				refusal := refused.(*api.FrameRefusal)
				panic(fmt.Sprintf("the transport refused a frame on %s: %s, at its `%s`", channel, refusal.Reason, refusal.Member))
			}
			line := api.ConformanceDriverLineFrameFrame{Channel: string(channel), Payload: frame.Payload, CorrelationId: frame.CorrelationId, Scope: frame.Scope, Trace: frame.Trace}
			protocol.Say(api.ConformanceDriverLineFrame{Frame: line})
		}
	}()
	return nil, nil
}

func (w *wire) emit(ctx context.Context, args protocol.Arguments) (any, error) {
	c, err := w.current()
	if err != nil {
		return nil, err
	}
	channel, err := protocol.Text(args, "channel")
	if err != nil {
		return nil, err
	}
	payload, err := protocol.Object(args, "payload")
	if err != nil {
		return nil, err
	}
	var envelope api.Envelope
	if correlationID, ok, err := protocol.OptionalText(args, "correlationId"); err != nil {
		return nil, err
	} else if ok {
		envelope.CorrelationId = &correlationID
	}
	if scope, ok, err := protocol.OptionalText(args, "scope"); err != nil {
		return nil, err
	} else if ok {
		resource, err := api.ParseResourceId(scope)
		if err != nil {
			return nil, protocol.Misused("scope: %v", err)
		}
		envelope.Scope = &resource
	}
	ctx, done, given, err := protocol.Continued(ctx, args, "caller")
	if err != nil {
		return nil, err
	}
	defer done()
	if child, err := protocol.Flag(args, "child"); err != nil {
		return nil, err
	} else if child {
		if !given {
			return nil, protocol.Misused("child is a child of the span continuing opens, and the case gives no continuing")
		}
		var callee trace.Span
		ctx, callee = otel.Tracer(protocol.TracerName).Start(ctx, "callee")
		defer callee.End()
	}
	subscribers, counted, err := c.transport.Emit(ctx, bus.Channel(channel), payload, envelope)
	if err != nil {
		return nil, err
	}
	if !counted {
		return map[string]any{}, nil
	}
	return map[string]any{"subscribers": subscribers}, nil
}

func (w *wire) request(ctx context.Context, args protocol.Arguments) (any, error) {
	c, err := w.current()
	if err != nil {
		return nil, err
	}
	name, err := protocol.Text(args, "operation")
	if err != nil {
		return nil, err
	}
	if _, ok := bus.Operations[bus.Channel(name)]; !ok {
		return nil, protocol.Misused("%s is not an operation of the registry", name)
	}
	payload, err := protocol.Object(args, "payload")
	if err != nil {
		return nil, err
	}
	timeout, err := protocol.Count(args, "timeoutMs")
	if err != nil {
		return nil, err
	}
	response, err := xynolog.RequestOf(ctx, c.transport, bus.Channel(name), payload, time.Duration(timeout)*time.Millisecond)
	if err != nil {
		return nil, err
	}
	if response == nil {
		return map[string]any{}, nil
	}
	return map[string]any{"response": response}, nil
}

// origin is the argument name, a resource's origin, nil when it is not given.
func origin(args protocol.Arguments, name string) (*api.ResourceOrigin, error) {
	raw, given := args[name]
	if !given {
		return nil, nil
	}
	var stated api.ResourceOrigin
	decoder := json.NewDecoder(bytes.NewReader(raw))
	decoder.DisallowUnknownFields()
	if err := decoder.Decode(&stated); err != nil {
		return nil, protocol.Misused("%s: %v", name, err)
	}
	if stated.Address == "" {
		return nil, protocol.Misused("%s states no address", name)
	}
	if !stated.Learned.Valid() {
		return nil, protocol.Misused("%s: %q is no way an address is learned", name, stated.Learned)
	}
	return &stated, nil
}

// representations is args' representations, a resource's further files, each
// a source that states its length; nil when there are none given.
func representations(args protocol.Arguments) (*[]api.PutRepresentationRequest, error) {
	raw, given := args["representations"]
	if !given {
		return nil, nil
	}
	var listed []protocol.Arguments
	if json.Unmarshal(raw, &listed) != nil || listed == nil {
		return nil, protocol.Misused("representations must be a list of objects")
	}
	files := make([]api.PutRepresentationRequest, len(listed))
	for i, stated := range listed {
		for name := range stated {
			if !slices.Contains([]string{"bytes", "format", "rel", "storageUri", "language", "instrument"}, name) {
				return nil, protocol.Misused("a representation states no %q", name)
			}
		}
		file, err := representation(stated)
		if err != nil {
			return nil, err
		}
		files[i] = file
	}
	return &files, nil
}

// representation is the file beside a resource's display that args state, a
// source that states its length.
func representation(args protocol.Arguments) (api.PutRepresentationRequest, error) {
	var file api.PutRepresentationRequest
	content, err := base64Bytes(args)
	if err != nil {
		return file, err
	}
	file.File = api.ByteSourceOf(content)
	rel, err := protocol.Text(args, "rel")
	if err != nil {
		return file, err
	}
	if file.Rel = api.AddedRepresentationRole(rel); !file.Rel.Valid() {
		return file, protocol.Misused("rel: %q is nothing an added file is for", rel)
	}
	for name, field := range map[string]*string{"format": &file.Format, "storageUri": &file.StorageUri} {
		if *field, err = protocol.Text(args, name); err != nil {
			return file, err
		}
	}
	if file.Language, err = given(args, "language"); err != nil {
		return file, err
	}
	file.Instrument, err = protocol.Instrument(args)
	return file, err
}

// given is args' text name, nil when it is not given.
func given(args protocol.Arguments, name string) (*string, error) {
	text, ok, err := protocol.OptionalText(args, name)
	if err != nil || !ok {
		return nil, err
	}
	return &text, nil
}

// sourcing is how an upload gives the SDK its bytes, content, as a source.
type sourcing func(args protocol.Arguments, content []byte) (api.ByteSource, error)

// sized is content as produced bytes, opened afresh each time the SDK asks,
// which state their length.
func sized(_ protocol.Arguments, content []byte) (api.ByteSource, error) {
	return api.ByteSourceOf(content), nil
}

// unsized is content as produced bytes, opened afresh each time the SDK asks,
// which state no length.
func unsized(_ protocol.Arguments, content []byte) (api.ByteSource, error) {
	source := api.ByteSourceOf(content)
	source.Length = nil
	return source, nil
}

// heldSource writes content to a file under the name args' file gives it, in
// the driver's own directory, and keeps it open for reading: the SDK's held
// kind.
func (w *wire) heldSource(args protocol.Arguments, content []byte) (api.ByteSource, error) {
	name, err := protocol.Text(args, "file")
	if err != nil {
		return nil, err
	}
	if !filepath.IsLocal(name) || filepath.Base(name) != name {
		return nil, protocol.Misused("file %q is no name of a file in a directory", name)
	}
	w.mu.Lock()
	defer w.mu.Unlock()
	if _, taken := w.heldFiles[name]; taken {
		return nil, protocol.Misused("a file named %q is held already", name)
	}
	if w.heldIn == "" {
		if w.heldIn, err = os.MkdirTemp("", "xynolog-go-wire-driver-"); err != nil {
			return nil, err
		}
	}
	path := filepath.Join(w.heldIn, name)
	if err := os.WriteFile(path, content, 0o600); err != nil {
		return nil, err
	}
	file, err := os.Open(path)
	if err != nil {
		return nil, err
	}
	w.heldFiles[name] = file
	return api.HeldBytes{File: file}, nil
}

// resizeHeld writes args' bytes in place of what the held file args names
// holds: the same file, which the SDK holds open, now another size.
func (w *wire) resizeHeld(args protocol.Arguments) (any, error) {
	name, err := protocol.Text(args, "file")
	if err != nil {
		return nil, err
	}
	content, err := base64Bytes(args)
	if err != nil {
		return nil, err
	}
	w.mu.Lock()
	file, held := w.heldFiles[name]
	w.mu.Unlock()
	if !held {
		return nil, protocol.Misused("no file named %q is held", name)
	}
	return nil, os.WriteFile(file.Name(), content, 0o600)
}

// base64Bytes is args' bytes, which the suite gives in base64.
func base64Bytes(args protocol.Arguments) ([]byte, error) {
	encoded, err := protocol.Text(args, "bytes")
	if err != nil {
		return nil, err
	}
	content, err := base64.StdEncoding.DecodeString(encoded)
	if err != nil {
		return nil, protocol.Misused("bytes is not base64: %v", err)
	}
	return content, nil
}

// workingFor is the job an upload is made for, and the attempt it is made in,
// each nil when the suite states none.
func workingFor(args protocol.Arguments) (*api.JobId, *api.JobAttempt, error) {
	job, err := protocol.OptionalID(args, "jobId", api.ParseJobId)
	if err != nil {
		return nil, nil, err
	}
	raw, given := args["attempt"]
	if !given {
		return job, nil, nil
	}
	var attempt api.JobAttempt
	if json.Unmarshal(raw, &attempt) != nil {
		return nil, nil, protocol.Misused("attempt must be a whole number")
	}
	return job, &attempt, nil
}

// put is an upload, its bytes given the SDK as source makes them. reporting,
// it reports its progress as it is sent, under the id of its operation.
func (w *wire) put(ctx context.Context, args protocol.Arguments, reporting bool, id uint64, source sourcing) (any, error) {
	c, err := w.current()
	if err != nil {
		return nil, err
	}
	var request api.PutBinaryRequest
	for name, field := range map[string]*string{"name": &request.Name, "format": &request.Format, "storageUri": &request.StorageUri} {
		if *field, err = protocol.Text(args, name); err != nil {
			return nil, err
		}
	}
	content, err := base64Bytes(args)
	if err != nil {
		return nil, err
	}
	if request.File, err = source(args, content); err != nil {
		return nil, err
	}
	for name, field := range map[string]**string{"language": &request.Language, "generationPrompt": &request.GenerationPrompt} {
		if *field, err = given(args, name); err != nil {
			return nil, err
		}
	}
	if request.Representations, err = representations(args); err != nil {
		return nil, err
	}
	if request.OriginatedFrom, err = origin(args, "originatedFrom"); err != nil {
		return nil, err
	}
	if request.Instrument, err = protocol.Instrument(args); err != nil {
		return nil, err
	}
	if _, given := args["entityTypes"]; given {
		entityTypes, err := protocol.Texts(args, "entityTypes")
		if err != nil {
			return nil, err
		}
		request.EntityTypes = &entityTypes
	}
	if _, given := args["sourceResourceId"]; given {
		source, err := protocol.ID(args, "sourceResourceId", api.ParseResourceId)
		if err != nil {
			return nil, err
		}
		request.SourceResourceId = &source
	}
	if text, ok, err := protocol.OptionalText(args, "sourceAnnotationId"); err != nil {
		return nil, err
	} else if ok {
		annotation, err := api.ParseAnnotationId(text)
		if err != nil {
			return nil, protocol.Misused("sourceAnnotationId: %v", err)
		}
		request.SourceAnnotationId = &annotation
	}
	if request.JobId, request.Attempt, err = workingFor(args); err != nil {
		return nil, err
	}
	if raw, given := args["isDraft"]; given {
		var draft bool
		if json.Unmarshal(raw, &draft) != nil {
			return nil, protocol.Misused("isDraft must be a boolean")
		}
		request.IsDraft = &draft
	}
	upload := c.content.PutBinary(ctx, request)
	if reporting {
		for progress := range upload.Progress() {
			member, err := progress.Member()
			if err != nil {
				return nil, err
			}
			// The driver protocol reports the bytes sent: the upload's start and its end are its answer's.
			if sent, ok := member.(api.UploadProgressProgress); ok {
				protocol.Say(api.ConformanceDriverLineProgress{Progress: api.ConformanceDriverLineProgressProgress{Upload: int(id), BytesUploaded: sent.BytesUploaded, TotalBytes: sent.TotalBytes}})
			}
		}
	}
	return resourceMade(upload.Wait(ctx))
}

// putMessage is an upload of a turn of a conversation, its message with it.
func (w *wire) putMessage(ctx context.Context, args protocol.Arguments) (any, error) {
	c, err := w.current()
	if err != nil {
		return nil, err
	}
	conversation, err := protocol.ID(args, "conversation", api.ParseConversationId)
	if err != nil {
		return nil, err
	}
	turn, err := protocol.ID(args, "turn", api.ParseTurnId)
	if err != nil {
		return nil, err
	}
	content, err := base64Bytes(args)
	if err != nil {
		return nil, err
	}
	request := api.PutMessageRequest{File: api.ByteSourceOf(content)}
	for name, field := range map[string]*string{"name": &request.Name, "format": &request.Format} {
		if *field, err = protocol.Text(args, name); err != nil {
			return nil, err
		}
	}
	if request.PriorTurnId, err = protocol.OptionalID(args, "priorTurnId", api.ParseTurnId); err != nil {
		return nil, err
	}
	if request.RunId, err = protocol.OptionalID(args, "runId", api.ParseRunId); err != nil {
		return nil, err
	}
	if request.Instrument, err = protocol.Instrument(args); err != nil {
		return nil, err
	}
	return resourceMade(c.content.PutMessage(ctx, conversation, turn, request).Wait(ctx))
}

// putGivenText is an upload of a text a model is given.
func (w *wire) putGivenText(ctx context.Context, args protocol.Arguments) (any, error) {
	c, err := w.current()
	if err != nil {
		return nil, err
	}
	madeAs, err := protocol.Text(args, "madeAs")
	if err != nil {
		return nil, err
	}
	content, err := base64Bytes(args)
	if err != nil {
		return nil, err
	}
	return resourceMade(c.content.PutGivenText(ctx, api.PutGivenTextRequest{MadeAs: api.GivenTextKind(madeAs), File: api.ByteSourceOf(content)}).Wait(ctx))
}

// resourceMade is an upload's answer as the driver says it: the resource it
// made.
func resourceMade(created api.CreateResourceResponse, err error) (any, error) {
	if err != nil {
		return nil, err
	}
	return map[string]any{"resourceId": created.ResourceId.String()}, nil
}

// putRepresentation adds a file to a resource, beside its display: what the
// gateway answered.
func (w *wire) putRepresentation(ctx context.Context, args protocol.Arguments) (any, error) {
	c, err := w.current()
	if err != nil {
		return nil, err
	}
	id, err := protocol.ID(args, "resource", api.ParseResourceId)
	if err != nil {
		return nil, err
	}
	file, err := representation(args)
	if err != nil {
		return nil, err
	}
	return c.content.PutRepresentation(ctx, id, file).Wait(ctx)
}

// putAnchoredText adds the anchored text of what a resource shows, or showed:
// what the gateway answered.
func (w *wire) putAnchoredText(ctx context.Context, args protocol.Arguments) (any, error) {
	c, err := w.current()
	if err != nil {
		return nil, err
	}
	id, err := protocol.ID(args, "resource", api.ParseResourceId)
	if err != nil {
		return nil, err
	}
	content, err := base64Bytes(args)
	if err != nil {
		return nil, err
	}
	request := api.PutAnchoredTextRequest{File: api.ByteSourceOf(content)}
	if request.ContentChecksum, err = protocol.Text(args, "contentChecksum"); err != nil {
		return nil, err
	}
	for name, field := range map[string]**string{"replaces": &request.Replaces, "language": &request.Language} {
		if *field, err = given(args, name); err != nil {
			return nil, err
		}
	}
	if request.JobId, request.Attempt, err = workingFor(args); err != nil {
		return nil, err
	}
	if request.Instrument, err = protocol.Instrument(args); err != nil {
		return nil, err
	}
	return c.content.PutAnchoredText(ctx, id, request).Wait(ctx)
}

func (w *wire) get(ctx context.Context, args protocol.Arguments, asStream bool) (any, error) {
	c, err := w.current()
	if err != nil {
		return nil, err
	}
	id, err := protocol.ID(args, "resource", api.ParseResourceId)
	if err != nil {
		return nil, err
	}
	checksum, err := given(args, "checksum")
	if err != nil {
		return nil, err
	}
	var contentType string
	var bytes []byte
	if asStream {
		stream, err := c.content.GetBinaryStream(ctx, id, checksum)
		if err != nil {
			return nil, err
		}
		defer stream.Stream.Close()
		if bytes, err = io.ReadAll(stream.Stream); err != nil {
			return nil, err
		}
		contentType = stream.ContentType
	} else {
		content, err := c.content.GetBinary(ctx, id, checksum)
		if err != nil {
			return nil, err
		}
		contentType, bytes = content.ContentType, content.Data
	}
	return map[string]any{"contentType": contentType, "bytes": base64.StdEncoding.EncodeToString(bytes)}, nil
}

// ofResource is a read of one resource: what the gateway answered.
func (w *wire) ofResource(ctx context.Context, op string, args protocol.Arguments) (any, error) {
	c, err := w.current()
	if err != nil {
		return nil, err
	}
	id, err := protocol.ID(args, "resource", api.ParseResourceId)
	if err != nil {
		return nil, err
	}
	if op == "graph" {
		return c.content.GetResourceGraph(ctx, id)
	}
	return c.content.GetAnnotations(ctx, id)
}

// mediaUrl is the address that opens one file of a resource.
func (w *wire) mediaUrl(ctx context.Context, args protocol.Arguments) (any, error) {
	c, err := w.current()
	if err != nil {
		return nil, err
	}
	id, err := protocol.ID(args, "resource", api.ParseResourceId)
	if err != nil {
		return nil, err
	}
	checksum, err := protocol.Text(args, "checksum")
	if err != nil {
		return nil, err
	}
	return c.transport.GetMediaUrl(ctx, id, checksum)
}

// ofConversation is a read of one conversation, or of one run over it: what
// the gateway answered.
func (w *wire) ofConversation(ctx context.Context, op string, args protocol.Arguments) (any, error) {
	c, err := w.current()
	if err != nil {
		return nil, err
	}
	conversation, err := protocol.ID(args, "conversation", api.ParseConversationId)
	if err != nil {
		return nil, err
	}
	if op == "conversation" {
		return c.content.GetConversation(ctx, conversation)
	}
	run, err := protocol.ID(args, "run", api.ParseRunId)
	if err != nil {
		return nil, err
	}
	return c.content.GetConversationRun(ctx, conversation, run)
}

// gateway is one of the gateway's own operations: what it answered.
func (w *wire) gateway(ctx context.Context, op string) (any, error) {
	c, err := w.current()
	if err != nil {
		return nil, err
	}
	switch op {
	case "health":
		report, _, err := c.transport.HealthCheck(ctx)
		return report, err
	case "status":
		return c.transport.GetStatus(ctx)
	case "current-user":
		return c.transport.GetCurrentUser(ctx)
	}
	return c.transport.GetProtectedResourceMetadata(ctx)
}

func (w *wire) Finish() {
	w.mu.Lock()
	c, stop := w.client, w.stopReporting
	w.mu.Unlock()
	if c != nil {
		c.transport.Close()
		stop()
	}
	w.reporters.Wait()
	w.mu.Lock()
	defer w.mu.Unlock()
	for _, file := range w.heldFiles {
		_ = file.Close()
	}
	if w.heldIn != "" {
		_ = os.RemoveAll(w.heldIn)
	}
}

func main() {
	flush, exporting := protocol.Exporting()
	protocol.Serve(func(abandoner protocol.Abandoner) protocol.Driver {
		return &wire{abandoner: abandoner, held: map[string][]func(){}, heldFiles: map[string]*os.File{}}
	})
	if exporting {
		flush()
	}
}
