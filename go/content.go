package xynolog

// Bytes over the gateway's HTTP transport, as ContentTransport: an upload
// (POST /resources), a resource's bytes whole or as a stream
// (GET /resources/{id}), its description as linked data
// (GET /resources/{id}/jsonld), its annotations
// (GET /resources/{id}/annotations), and its anchored text
// (GET /resources/{id}/anchored-text). Bytes never ride the bus. And the
// gateway's own operations, as GatewayOperations.

import (
	"bytes"
	"context"
	"fmt"
	"io"
	"iter"
	"mime/multipart"
	"net/http"
	"net/textproto"
	"net/url"
	"strings"
	"sync"

	"github.com/google/uuid"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/kept"
	"github.com/xynolog/sdk/go/internal/opening"
	"github.com/xynolog/sdk/go/internal/required"
	"github.com/xynolog/sdk/go/internal/wiretrace"
)

// ContentTransport carries bytes, which never ride the bus, a resource's
// description and annotations, and its anchored text.
type ContentTransport interface {
	// PutBinary uploads a resource's bytes and its fields.
	PutBinary(ctx context.Context, request api.PutBinaryRequest) *Upload
	// GetBinary reads a resource's bytes, whole, with their media type.
	GetBinary(ctx context.Context, resource api.ResourceId) (api.ResourceRepresentation, error)
	// GetBinaryStream reads a resource's bytes as a stream, with their media
	// type.
	GetBinaryStream(ctx context.Context, resource api.ResourceId) (api.ResourceRepresentationStream, error)
	// GetResourceGraph reads a resource's description as linked data.
	GetResourceGraph(ctx context.Context, resource api.ResourceId) (api.GetResourceResponse, error)
	// GetAnnotations reads a resource's annotations.
	GetAnnotations(ctx context.Context, resource api.ResourceId) (api.GetAnnotationsResponse, error)
	// GetAnchoredText reads a resource's anchored text, or why there is none.
	GetAnchoredText(ctx context.Context, resource api.ResourceId) (api.AnchoredTextAnswer, error)
}

// GatewayOperations is what a gateway answers for itself.
type GatewayOperations interface {
	// GetCurrentUser is who the gateway says this client's token is.
	GetCurrentUser(ctx context.Context) (api.UserResponse, error)
	// GetMediaToken is a token for reading a resource's media.
	GetMediaToken(ctx context.Context, resource api.ResourceId) (api.MediaTokenResponse, error)
	// GetProtectedResourceMetadata is the gateway's OAuth protected resource
	// metadata.
	GetProtectedResourceMetadata(ctx context.Context) (api.ProtectedResourceMetadata, error)
	// HealthCheck is the gateway reporting itself: alive when it answers a
	// success, with its report when the body is one.
	HealthCheck(ctx context.Context) (report api.HealthResponse, ok bool, err error)
	// GetStatus is the gateway's status.
	GetStatus(ctx context.Context) (api.StatusResponse, error)
}

var _ GatewayOperations = (*HTTPTransport)(nil)

// Upload is an upload under way: what it reports as it goes, and what the
// gateway answers. It is consumed once.
type Upload struct {
	progress *kept.Queue[api.UploadProgress]
	done     chan struct{}
	result   api.CreateResourceResponse
	err      error

	mu       sync.Mutex
	consumed bool
}

// NewUpload is the upload work carries out: work reports through report the
// upload's size, before any bytes are sent, and then how much has been sent,
// and returns what the gateway answered. The upload reports the resource made
// once work has returned it. What implements ContentTransport makes each
// upload it starts with it.
func NewUpload(work func(report func(api.UploadProgress)) (api.CreateResourceResponse, error)) *Upload {
	upload := &Upload{progress: kept.NewQueue[api.UploadProgress](), done: make(chan struct{})}
	go func() {
		defer close(upload.done)
		defer upload.progress.Close()
		upload.result, upload.err = work(func(progress api.UploadProgress) { upload.progress.Push(progress) })
		if upload.err != nil {
			return
		}
		var finished api.UploadProgress
		if upload.err = finished.From(api.UploadProgressFinished{Phase: api.UploadProgressFinishedPhaseFinished, ResourceId: upload.result.ResourceId}); upload.err == nil {
			upload.progress.Push(finished)
		}
	}()
	return upload
}

// Progress is what the upload reports, until it ends or the loop over it
// stops: started with its size before any bytes are sent, progress each time
// more has been sent, never less than it last said, and finished with the
// resource made, once the gateway has answered. What it counts is its
// source's bytes, never the request around them. An upload that fails
// reports no finished, and Wait gives its failure.
func (u *Upload) Progress() iter.Seq[api.UploadProgress] {
	return u.progress.All(nil, func() {})
}

// Wait is what the gateway answers: the new resource's id. A second Wait is
// refused.
func (u *Upload) Wait(ctx context.Context) (api.CreateResourceResponse, error) {
	u.mu.Lock()
	again := u.consumed
	u.consumed = true
	u.mu.Unlock()
	if again {
		return api.CreateResourceResponse{}, fmt.Errorf("an upload's answer is taken once")
	}
	select {
	case <-u.done:
		return u.result, u.err
	case <-ctx.Done():
		return api.CreateResourceResponse{}, ctx.Err()
	}
}

// HTTPContentTransport is ContentTransport over the gateway an HTTPTransport
// speaks to, with its token, its retry rule and its error stream.
type HTTPContentTransport struct {
	shared *transportShared
}

var _ ContentTransport = (*HTTPContentTransport)(nil)

// NewHTTPContentTransport is content over the gateway transport speaks to.
func NewHTTPContentTransport(transport *HTTPTransport) *HTTPContentTransport {
	return &HTTPContentTransport{shared: transport.shared}
}

// uploadChunk is how much of an upload's source is handed to the connection at
// a time: the grain its progress is reported in.
const uploadChunk = 64 * 1024

// form is an upload's body, as RouteUploadResource sends it, around its
// bytes: before them, its members every upload sends and the file member's
// header; after them, the others it sends. The bytes are its source's, opened
// for each sending.
func form(request api.PutBinaryRequest) (before, after []byte, contentType string, err error) {
	var buffer bytes.Buffer
	writer := multipart.NewWriter(&buffer)
	fields := func(required bool) error {
		for _, member := range uploadFields {
			if member.required != required || member.name == uploadFieldFile {
				continue
			}
			text, sent, err := uploadSent[member.name](request)
			if err != nil {
				return err
			}
			if sent {
				if err := writer.WriteField(member.name, text); err != nil {
					return err
				}
			}
		}
		return nil
	}
	if err := fields(true); err != nil {
		return nil, nil, "", err
	}
	header := make(textproto.MIMEHeader)
	escaped := strings.NewReplacer(`\`, `\\`, `"`, `\"`).Replace(request.Name)
	header.Set("Content-Disposition", fmt.Sprintf(`form-data; name="%s"; filename="%s"`, uploadFieldFile, escaped))
	header.Set("Content-Type", request.Format)
	if _, err := writer.CreatePart(header); err != nil {
		return nil, nil, "", err
	}
	before = bytes.Clone(buffer.Bytes())
	buffer.Reset()
	if err := fields(false); err != nil {
		return nil, nil, "", err
	}
	if err := writer.Close(); err != nil {
		return nil, nil, "", err
	}
	return before, buffer.Bytes(), routeUploadResourceSends + "; boundary=" + writer.Boundary(), nil
}

// uploadSent is each member of an upload but its file, as request sends it:
// its text, and whether it is sent.
var uploadSent = map[string]func(request api.PutBinaryRequest) (string, bool, error){
	uploadFieldName:       func(r api.PutBinaryRequest) (string, bool, error) { return r.Name, true, nil },
	uploadFieldFormat:     func(r api.PutBinaryRequest) (string, bool, error) { return r.Format, true, nil },
	uploadFieldStorageUri: func(r api.PutBinaryRequest) (string, bool, error) { return r.StorageUri, true, nil },
	uploadFieldLanguage:   func(r api.PutBinaryRequest) (string, bool, error) { return given(r.Language) },
	uploadFieldEntityTypes: func(r api.PutBinaryRequest) (string, bool, error) {
		return encoded(r.EntityTypes, r.EntityTypes != nil && len(*r.EntityTypes) > 0)
	},
	uploadFieldSourceAnnotationId: func(r api.PutBinaryRequest) (string, bool, error) { return identified(r.SourceAnnotationId) },
	uploadFieldSourceResourceId:   func(r api.PutBinaryRequest) (string, bool, error) { return identified(r.SourceResourceId) },
	uploadFieldGenerationPrompt:   func(r api.PutBinaryRequest) (string, bool, error) { return given(r.GenerationPrompt) },
	uploadFieldOriginatedFrom: func(r api.PutBinaryRequest) (string, bool, error) {
		return encoded(r.OriginatedFrom, r.OriginatedFrom != nil)
	},
	uploadFieldGenerator:       func(r api.PutBinaryRequest) (string, bool, error) { return encoded(r.Generator, r.Generator != nil) },
	uploadFieldJobId:           func(r api.PutBinaryRequest) (string, bool, error) { return identified(r.JobId) },
	uploadFieldIsDraft:         func(r api.PutBinaryRequest) (string, bool, error) { return flag(r.IsDraft) },
	uploadFieldCloneToken:      func(r api.PutBinaryRequest) (string, bool, error) { return given(r.CloneToken) },
	uploadFieldArchiveOriginal: func(r api.PutBinaryRequest) (string, bool, error) { return flag(r.ArchiveOriginal) },
}

// given is text, sent when it is stated and not empty.
func given(text *string) (string, bool, error) {
	if text == nil {
		return "", false, nil
	}
	return *text, *text != "", nil
}

// identified is id's text, sent when it is stated and not the zero id.
func identified[ID fmt.Stringer](id *ID) (string, bool, error) {
	if id == nil {
		return "", false, nil
	}
	text := (*id).String()
	return text, text != "", nil
}

// flag is value's text, sent when it is set.
func flag(value *bool) (string, bool, error) {
	if value == nil {
		return "", false, nil
	}
	return fmt.Sprint(*value), true, nil
}

// encoded is value as JSON, sent when sent is true.
func encoded(value any, sent bool) (string, bool, error) {
	if !sent {
		return "", false, nil
	}
	text, err := WireJSON(value)
	return string(text), true, err
}

// uploadProgress is what an upload has reported of its source's bytes, and
// how much there is, nil when its source states no length. reported is the
// most any sending has reported: a sending that repeats an earlier one, after
// a renewed token or as the upload's one resend, reports nothing until it has
// passed that. said is whether any bytes report was made, so an empty source
// reports its 0.
type uploadProgress struct {
	mu       sync.Mutex
	total    *int
	reported int
	said     bool
	report   func(api.UploadProgress)
}

// sent reports that read of the source's bytes are sent, ended once the
// source has given all of them.
func (p *uploadProgress) sent(read int, ended bool) error {
	p.mu.Lock()
	defer p.mu.Unlock()
	if read <= p.reported && !(ended && !p.said) {
		return nil
	}
	p.reported, p.said = max(p.reported, read), true
	var progress api.UploadProgress
	if err := progress.From(api.UploadProgressProgress{Phase: api.UploadProgressProgressPhaseProgress, BytesUploaded: p.reported, TotalBytes: p.total}); err != nil {
		return err
	}
	p.report(progress)
	return nil
}

// sending is one opening of an upload's source, held to the length it
// states, handed to the connection a chunk at a time, each reported to
// progress. The SDK holds the source to its length and does not leave that
// to net/http.
//
// The body it is part of is not one net/http can rewind, so net/http never
// sends an upload again by itself, as it would a keyed request it could
// rewind on a reused connection the server closed: the one resend is
// exchange's.
type sending struct {
	reading  *opening.Reading
	progress *uploadProgress
}

func (s *sending) Read(buffer []byte) (int, error) {
	n, ended, failed := s.reading.Next(buffer[:min(len(buffer), uploadChunk)])
	if failed != nil {
		return 0, failed
	}
	if failed := s.progress.sent(int(s.reading.Given()), ended); failed != nil {
		return 0, failed
	}
	if ended {
		return n, io.EOF
	}
	return n, nil
}

// release closes an opening of an upload's source, once. A close that fails
// changes nothing of the upload, which resolves as the gateway answered or
// fails with what ended its sending: it is reported on the failure stream,
// with its cause kept, and never returned.
type release struct {
	opened   io.Closer
	failures *kept.Telling[*TransportError]
	once     sync.Once
}

func (r *release) Close() error {
	r.once.Do(func() {
		if err := r.opened.Close(); err != nil {
			r.failures.Report(&TransportError{Code: api.TransportErrorCodeError, Message: fmt.Sprintf("%s %s: its source failed to be released: %v", RouteUploadResource.Method, RouteUploadResource.Path, err), cause: err})
		}
	})
	return nil
}

// reportStarted reports that an upload began, of total bytes, nil when its
// source states none.
func reportStarted(report func(api.UploadProgress), total *int) error {
	var started api.UploadProgress
	if err := started.From(api.UploadProgressStarted{Phase: api.UploadProgressStartedPhaseStarted, TotalBytes: total}); err != nil {
		return err
	}
	report(started)
	return nil
}

// UploadSourceFailed is the failure of an upload whose source failed: coded
// error, with the source's own error as its cause. The SDK's content
// transports, over HTTP and its test double, fail an upload's source with
// it.
func UploadSourceFailed(failed *opening.Failure) *TransportError {
	return &TransportError{Code: api.TransportErrorCodeError, Message: fmt.Sprintf("%s %s: its source failed: %s", RouteUploadResource.Method, RouteUploadResource.Path, failed.Why), cause: failed.Cause}
}

// PutBinary uploads a resource. Every attempt carries the upload's one
// Idempotency-Key, so an attempt answered with a status RetryRuleTransport
// retries, or not answered at all, is sent once more, with the same key, bytes
// and fields, after requestRetryPauseMs or the answer's Retry-After when
// that is longer. Each sending opens the upload's source afresh and closes
// what it opened, never a held file, which it reads at offsets of its own
// (opening.Of), and one whose source states no length is sent with none,
// chunked. Its progress counts the source's bytes. A source that fails ends
// the upload, unretried. Its context abandons it: the connection is closed,
// nothing is reported on the error stream, and it is not sent again.
func (c *HTTPContentTransport) PutBinary(ctx context.Context, putting api.PutBinaryRequest) *Upload {
	return NewUpload(func(report func(api.UploadProgress)) (api.CreateResourceResponse, error) {
		spec := request{method: RouteUploadResource.Method, path: RouteUploadResource.Path, authenticated: true, idempotencyKey: uuid.NewString()}
		source, failed := opening.Of(putting.File)
		ctx, span := uploading(ctx, putting.Format, source.Length)
		defer span.End()
		if failed != nil {
			// A held file whose size cannot be read has none: the upload
			// begins stating none, and ends with its source's failure.
			if err := reportStarted(report, nil); err != nil {
				return api.CreateResourceResponse{}, err
			}
			return api.CreateResourceResponse{}, c.shared.failures.Report(UploadSourceFailed(failed))
		}
		logged := map[string]any{"name": putting.Name, "format": putting.Format, "storageUri": putting.StorageUri}
		if source.Length != nil {
			logged["sizeBytes"] = *source.Length
		}
		busLog(api.ServiceTelemetryLogLinesBusOpsItemPUT, "content", logged, api.Envelope{}, wiretrace.Active(ctx))
		before, after, contentType, err := form(putting)
		if err != nil {
			return api.CreateResourceResponse{}, c.shared.failures.Report(transportErrorWithoutResponse(fmt.Sprintf("an upload that cannot be written: %v", err), api.TransportErrorCodeError))
		}
		spec.contentType = contentType
		progress := &uploadProgress{report: report}
		length := int64(-1)
		if source.Length != nil {
			progress.total = new(int(*source.Length))
			length = int64(len(before)) + *source.Length + int64(len(after))
		}
		if err := reportStarted(report, progress.total); err != nil {
			return api.CreateResourceResponse{}, err
		}
		spec.body = func() (io.ReadCloser, int64, *opening.Failure) {
			opened, failed := source.Open()
			if failed != nil {
				return nil, 0, failed
			}
			sent := &sending{reading: opening.HeldTo(opened, source.Length), progress: progress}
			return struct {
				io.Reader
				io.Closer
			}{io.MultiReader(bytes.NewReader(before), sent, bytes.NewReader(after)), &release{opened: opened, failures: c.shared.failures}}, length, nil
		}
		return answer[api.CreateResourceResponse](ctx, c.shared, spec)
	})
}

// resourcePath is route's path for resource. Its id is one segment of the path
// as it is: the rule a ResourceId is held to admits nothing a path reads as its
// own.
func resourcePath(route GatewayRoute, resource api.ResourceId) string {
	return strings.Replace(route.Path, "{id}", resource.String(), 1)
}

// read is the stored bytes, as they are: no Accept, so the gateway serves them
// with their own media type. The deadline is on their beginning to arrive:
// how long they take after that is how many there are.
func (c *HTTPContentTransport) read(ctx context.Context, resource api.ResourceId) (answered, error) {
	return c.shared.exchange(ctx, c.get(RouteGetResourceRepresentation, resource))
}

func contentType(response *http.Response) string {
	if stated := response.Header.Get("Content-Type"); stated != "" {
		return stated
	}
	return "application/octet-stream"
}

// interrupted is a read whose bytes stopped coming.
func interrupted(resource api.ResourceId, err error) *TransportError {
	return transportErrorWithoutResponse(fmt.Sprintf("%s %s ended before its bytes did: %v", RouteGetResourceRepresentation.Method, resourcePath(RouteGetResourceRepresentation, resource), err), api.TransportErrorCodeUnavailable)
}

// GetBinary reads a resource's bytes, whole.
func (c *HTTPContentTransport) GetBinary(ctx context.Context, resource api.ResourceId) (api.ResourceRepresentation, error) {
	ctx, span := getting(ctx, resource, false)
	defer span.End()
	busLog(api.ServiceTelemetryLogLinesBusOpsItemGET, "content", map[string]any{"resourceId": resource.String()}, api.Envelope{}, wiretrace.Active(ctx))
	got, err := c.read(ctx, resource)
	if err != nil {
		return api.ResourceRepresentation{}, err
	}
	defer got.done()
	read, err := io.ReadAll(got.response.Body)
	if err != nil {
		if ctx.Err() != nil {
			return api.ResourceRepresentation{}, ctx.Err()
		}
		return api.ResourceRepresentation{}, c.shared.failures.Report(interrupted(resource, err))
	}
	return api.ResourceRepresentation{Data: read, ContentType: contentType(got.response)}, nil
}

// streamed reports a read whose bytes stopped coming, and releases the
// request once its reader is closed.
type streamed struct {
	body     io.ReadCloser
	done     func()
	resource api.ResourceId
	shared   *transportShared
	once     sync.Once
}

func (s *streamed) Read(p []byte) (int, error) {
	n, err := s.body.Read(p)
	if err != nil && err != io.EOF {
		return n, s.shared.failures.Report(interrupted(s.resource, err))
	}
	return n, err
}

func (s *streamed) Close() error {
	s.once.Do(s.done)
	return nil
}

// GetBinaryStream reads a resource's bytes as a stream; its reader is closed
// by its caller.
func (c *HTTPContentTransport) GetBinaryStream(ctx context.Context, resource api.ResourceId) (api.ResourceRepresentationStream, error) {
	ctx, span := getting(ctx, resource, true)
	defer span.End()
	busLog(api.ServiceTelemetryLogLinesBusOpsItemGET, "content", map[string]any{"resourceId": resource.String(), "stream": true}, api.Envelope{}, wiretrace.Active(ctx))
	got, err := c.read(ctx, resource)
	if err != nil {
		return api.ResourceRepresentationStream{}, err
	}
	return api.ResourceRepresentationStream{
		Stream:      &streamed{body: got.response.Body, done: got.done, resource: resource, shared: c.shared},
		ContentType: contentType(got.response),
	}, nil
}

func (c *HTTPContentTransport) get(route GatewayRoute, resource api.ResourceId) request {
	return request{method: route.Method, path: resourcePath(route, resource), authenticated: true, deadline: c.shared.timing.HttpRequestTimeout}
}

// GetResourceGraph reads a resource's description as linked data.
func (c *HTTPContentTransport) GetResourceGraph(ctx context.Context, resource api.ResourceId) (api.GetResourceResponse, error) {
	ctx, span := reading(ctx, spanContentGetGraph, resource)
	defer span.End()
	busLog(api.ServiceTelemetryLogLinesBusOpsItemGET, "content", map[string]any{"resourceId": resource.String(), "graph": true}, api.Envelope{}, wiretrace.Active(ctx))
	return answer[api.GetResourceResponse](ctx, c.shared, c.get(RouteGetResourceJsonLd, resource))
}

// GetAnnotations reads a resource's annotations.
func (c *HTTPContentTransport) GetAnnotations(ctx context.Context, resource api.ResourceId) (api.GetAnnotationsResponse, error) {
	ctx, span := reading(ctx, spanContentGetAnnotations, resource)
	defer span.End()
	busLog(api.ServiceTelemetryLogLinesBusOpsItemGET, "content", map[string]any{"resourceId": resource.String(), "annotations": true}, api.Envelope{}, wiretrace.Active(ctx))
	return answer[api.GetAnnotationsResponse](ctx, c.shared, c.get(RouteGetResourceAnnotations, resource))
}

// GetAnchoredText reads a resource's anchored text. The Archivist may hold
// this read while the Smelter settles the content, and the gateway passes
// that wait through: the deadline (TransportTiming.HttpRequestTimeout) outlasts it.
func (c *HTTPContentTransport) GetAnchoredText(ctx context.Context, resource api.ResourceId) (api.AnchoredTextAnswer, error) {
	ctx, span := reading(ctx, spanContentGetAnchoredText, resource)
	defer span.End()
	busLog(api.ServiceTelemetryLogLinesBusOpsItemGET, "content", map[string]any{"resourceId": resource.String(), "anchoredText": true}, api.Envelope{}, wiretrace.Active(ctx))
	return answer[api.AnchoredTextAnswer](ctx, c.shared, c.get(RouteGetResourceAnchoredText, resource))
}

func (t *HTTPTransport) operation(route GatewayRoute, authenticated bool) request {
	return request{method: route.Method, path: route.Path, authenticated: authenticated, deadline: t.shared.timing.HttpRequestTimeout}
}

// GetCurrentUser is who the gateway says this client's token is.
func (t *HTTPTransport) GetCurrentUser(ctx context.Context) (api.UserResponse, error) {
	return answer[api.UserResponse](ctx, t.shared, t.operation(RouteGetCurrentUser, true))
}

// GetMediaToken is a token for reading a resource's media.
func (t *HTTPTransport) GetMediaToken(ctx context.Context, resource api.ResourceId) (api.MediaTokenResponse, error) {
	spec := t.operation(RouteCreateMediaToken, true)
	body, err := jsonBody(api.MediaTokenRequest{ResourceId: resource})
	if err != nil {
		return api.MediaTokenResponse{}, t.shared.failures.Report(transportErrorWithoutResponse(fmt.Sprintf("a media token request that does not serialize: %v", err), api.TransportErrorCodeError))
	}
	spec.body, spec.contentType = body, routeCreateMediaTokenSends
	return answer[api.MediaTokenResponse](ctx, t.shared, spec)
}

// MediaURL is where a reader that sends no bearer, such as a page's <img>,
// reads resource's representation: getResourceRepresentationWithMediaToken,
// with a token GetMediaToken gave for that resource.
func (t *HTTPTransport) MediaURL(resource api.ResourceId, token api.MediaTokenResponse) string {
	return t.shared.baseURL + resourcePath(RouteGetResourceRepresentationWithMediaToken, resource) + "?" + url.Values{MediaTokenQuery: {token.Token}}.Encode()
}

// GetProtectedResourceMetadata is the gateway's OAuth protected resource
// metadata, which any caller may read.
func (t *HTTPTransport) GetProtectedResourceMetadata(ctx context.Context) (api.ProtectedResourceMetadata, error) {
	return answer[api.ProtectedResourceMetadata](ctx, t.shared, t.operation(RouteGetProtectedResourceMetadata, false))
}

// HealthCheck asks the gateway to report itself. A nil error means it
// answered with a success status: it is alive. Its report is the body, when
// the body is one; ok is false for a success whose body does not read, or
// lacks a member its schema requires, a live gateway behind a schema this
// client does not know, since calling that down would take a gateway offline
// over a field renamed. Liveness is the status; the body is detail.
func (t *HTTPTransport) HealthCheck(ctx context.Context) (report api.HealthResponse, ok bool, err error) {
	spec := t.operation(RouteGetHealth, true)
	got, err := t.shared.exchange(ctx, spec)
	if err != nil {
		return api.HealthResponse{}, false, err
	}
	defer got.done()
	reading, cancel := context.WithTimeout(ctx, spec.deadline)
	defer cancel()
	body, err := io.ReadAll(readerWithContext(reading, got.response.Body))
	if err != nil {
		return api.HealthResponse{}, false, nil
	}
	report, ok = required.ReadAs[api.HealthResponse](body)
	return report, ok, nil
}

// GetStatus is the gateway's status.
func (t *HTTPTransport) GetStatus(ctx context.Context) (api.StatusResponse, error) {
	return answer[api.StatusResponse](ctx, t.shared, t.operation(RouteGetStatus, true))
}
