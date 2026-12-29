package xynolog

// Bytes over the gateway's HTTP transport, as ContentTransport: an upload of
// a resource (POST /resources), of one more file of one
// (POST /resources/{id}/representations), of a turn of a conversation
// (PUT /conversations/{conversationId}/turns/{turnId}) or of a text a model is
// given (POST /given-texts), a resource's bytes whole or as a stream
// (GET /resources/{id}), its anchored text or its description as linked data
// (the same, asked for by its media type), its annotations
// (GET /resources/{id}/annotations), a conversation
// (GET /conversations/{conversationId}), and a run over one
// (GET /conversations/{conversationId}/runs/{runId}). Bytes never ride the bus.
// And the gateway's own operations, as GatewayOperations.

import (
	"bytes"
	"context"
	"errors"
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
	"github.com/xynolog/sdk/go/internal/optional"
	"github.com/xynolog/sdk/go/internal/required"
	"github.com/xynolog/sdk/go/internal/resourcepath"
	"github.com/xynolog/sdk/go/internal/wiretrace"
)

// ContentTransport carries bytes, which never ride the bus, a resource's
// description and annotations, and conversations.
type ContentTransport interface {
	// PutBinary uploads a resource: its display's bytes, its further files,
	// and its fields.
	PutBinary(ctx context.Context, request api.PutBinaryRequest) *Upload[api.CreateResourceResponse]
	// PutRepresentation uploads one more file of a resource, beside its
	// display.
	PutRepresentation(ctx context.Context, resource api.ResourceId, request api.PutRepresentationRequest) *Upload[api.AddRepresentationResponse]
	// PutAnchoredText uploads the anchored text of what a resource shows, or
	// showed: one more file of it, whose place no upload names.
	PutAnchoredText(ctx context.Context, resource api.ResourceId, request api.PutAnchoredTextRequest) *Upload[api.AddRepresentationResponse]
	// PutMessage uploads a turn of a conversation, its message with it: the
	// resource the message is.
	PutMessage(ctx context.Context, conversation api.ConversationId, turn api.TurnId, request api.PutMessageRequest) *Upload[api.CreateResourceResponse]
	// PutGivenText uploads a text a model is given: the resource it is. The
	// same text is one resource, however often it is put.
	PutGivenText(ctx context.Context, request api.PutGivenTextRequest) *Upload[api.CreateResourceResponse]
	// GetBinary reads a resource's bytes, whole, with their media type: its
	// display's, or, where checksum is not nil, those of its representation
	// that has it.
	GetBinary(ctx context.Context, resource api.ResourceId, checksum *string) (api.ResourceRepresentation, error)
	// GetBinaryStream reads the bytes GetBinary does as a stream, with their
	// media type.
	GetBinaryStream(ctx context.Context, resource api.ResourceId, checksum *string) (api.ResourceRepresentationStream, error)
	// GetAnchoredText reads a resource's anchored text, unpacked: the one read
	// from the bytes its display has now, or why there is none.
	GetAnchoredText(ctx context.Context, resource api.ResourceId) (api.AnchoredTextAnswer, error)
	// GetResourceGraph reads a resource's description as linked data.
	GetResourceGraph(ctx context.Context, resource api.ResourceId) (api.GetResourceResponse, error)
	// GetAnnotations reads a resource's annotations.
	GetAnnotations(ctx context.Context, resource api.ResourceId) (api.GetAnnotationsResponse, error)
	// GetConversation reads a conversation: its turns, and the runs over it.
	GetConversation(ctx context.Context, conversation api.ConversationId) (api.Conversation, error)
	// GetConversationRun reads one run over a conversation, step by step.
	GetConversationRun(ctx context.Context, conversation api.ConversationId, run api.RunId) (api.ConversationRunDetail, error)
}

// GatewayOperations is what a gateway answers for itself.
type GatewayOperations interface {
	// GetCurrentUser is who the gateway says this client's token is.
	GetCurrentUser(ctx context.Context) (api.UserResponse, error)
	// GetMediaUrl is an address that opens one file of resource by itself, the
	// one that has checksum, and how long it is good for.
	GetMediaUrl(ctx context.Context, resource api.ResourceId, checksum string) (api.MediaUrl, error)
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

// Upload is an upload under way: what it reports as it goes, and the T the
// gateway answers. It is consumed once.
type Upload[T any] struct {
	progress *kept.Queue[api.UploadProgress]
	done     chan struct{}
	result   T
	err      error

	mu       sync.Mutex
	consumed bool
}

// NewUpload is the upload work carries out: work reports through report the
// upload's size, before any bytes are sent, and then how much has been sent,
// and returns what the gateway answered. Once it has, the upload reports that
// it finished, with the resource resourceOf says the answer is of. What
// implements ContentTransport makes each upload it starts with it.
func NewUpload[T any](resourceOf func(answered T) api.ResourceId, work func(report func(api.UploadProgress)) (T, error)) *Upload[T] {
	upload := &Upload[T]{progress: kept.NewQueue[api.UploadProgress](), done: make(chan struct{})}
	go func() {
		defer close(upload.done)
		defer upload.progress.Close()
		upload.result, upload.err = work(func(progress api.UploadProgress) { upload.progress.Push(progress) })
		if upload.err != nil {
			return
		}
		var finished api.UploadProgress
		if upload.err = finished.From(api.UploadProgressFinished{Phase: api.UploadProgressFinishedPhaseFinished, ResourceId: resourceOf(upload.result)}); upload.err == nil {
			upload.progress.Push(finished)
		}
	}()
	return upload
}

// Progress is what the upload reports, until it ends or the loop over it
// stops: started with its size before any bytes are sent, progress each time
// more has been sent, never less than it last said, and finished with the
// resource it is of, once the gateway has answered. What it counts is the
// bytes of all its files, never the request around them. An upload that fails
// reports no finished, and Wait gives its failure.
func (u *Upload[T]) Progress() iter.Seq[api.UploadProgress] {
	return u.progress.All(nil, func() {})
}

// Wait is what the gateway answers: the new resource's id, or the
// representation as its resource holds it. A second Wait is refused.
func (u *Upload[T]) Wait(ctx context.Context) (T, error) {
	var none T
	u.mu.Lock()
	again := u.consumed
	u.consumed = true
	u.mu.Unlock()
	if again {
		return none, fmt.Errorf("an upload's answer is taken once")
	}
	select {
	case <-u.done:
		return u.result, u.err
	case <-ctx.Done():
		return none, ctx.Err()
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

// formPart is one part of an upload's form: a text, or a file.
type formPart struct {
	text string
	file *formFile
}

// formFile is a file as its part of the form sends it: the name and the media
// type its header states, and its bytes.
type formFile struct {
	name, format string
	source       api.ByteSource
}

// uploadForm is an upload's multipart body, but for its files' bytes, which
// each sending reads afresh from their sources.
type uploadForm struct {
	contentType string
	// files is the source of each file, in the order their parts are sent.
	files []api.ByteSource
	// around is what is sent before each file's bytes, and, last, after them
	// all.
	around [][]byte
}

// formOf is the form that sends request: each member of fields in the parts
// sent makes of it, as mediaType. The texts go first, so what reads the form
// as it arrives knows what each file is before its bytes come. A file whose
// format holds a line break has no form: the rest of its format would head its
// part as a line of its own.
func formOf[R any](request R, mediaType string, fields []uploadField, sent map[string]func(R) ([]formPart, error)) (uploadForm, error) {
	var buffer bytes.Buffer
	writer := multipart.NewWriter(&buffer)
	form := uploadForm{contentType: mediaType + "; boundary=" + writer.Boundary()}
	var headers []textproto.MIMEHeader
	for _, member := range fields {
		parts, err := sent[member.name](request)
		if err != nil {
			return uploadForm{}, err
		}
		for _, part := range parts {
			if part.file == nil {
				if err := writer.WriteField(member.name, part.text); err != nil {
					return uploadForm{}, err
				}
				continue
			}
			if strings.ContainsAny(part.file.format, "\r\n") {
				return uploadForm{}, fmt.Errorf("the format %q holds a line break", part.file.format)
			}
			header := make(textproto.MIMEHeader)
			header.Set("Content-Disposition", multipart.FileContentDisposition(member.name, part.file.name))
			header.Set("Content-Type", part.file.format)
			headers = append(headers, header)
			form.files = append(form.files, part.file.source)
		}
	}
	for _, header := range headers {
		if _, err := writer.CreatePart(header); err != nil {
			return uploadForm{}, err
		}
		form.around = append(form.around, bytes.Clone(buffer.Bytes()))
		buffer.Reset()
	}
	if err := writer.Close(); err != nil {
		return uploadForm{}, err
	}
	form.around = append(form.around, buffer.Bytes())
	return form, nil
}

// resourceUploadSent is each member of a ResourceUpload as a request sends
// it: the parts it is sent in, none for one the request does not state.
var resourceUploadSent = map[string]func(r api.PutBinaryRequest) ([]formPart, error){
	resourceUploadFieldName: func(r api.PutBinaryRequest) ([]formPart, error) { return textPart(r.Name) },
	resourceUploadFieldFile: func(r api.PutBinaryRequest) ([]formPart, error) {
		return []formPart{{file: &formFile{name: r.Name, format: r.Format, source: r.File}}}, nil
	},
	resourceUploadFieldRepresentation: func(r api.PutBinaryRequest) ([]formPart, error) {
		var parts []formPart
		for _, further := range valueOr(r.Representations, nil) {
			parts = append(parts, representationPart(further))
		}
		return parts, nil
	},
	resourceUploadFieldRepresentationFields: func(r api.PutBinaryRequest) ([]formPart, error) {
		var stated []api.RepresentationFields
		for _, further := range valueOr(r.Representations, nil) {
			fields, err := representationFieldsOf(further)
			if err != nil {
				return nil, err
			}
			stated = append(stated, fields)
		}
		return encoded(stated, len(stated) > 0)
	},
	resourceUploadFieldFormat:     func(r api.PutBinaryRequest) ([]formPart, error) { return textPart(r.Format) },
	resourceUploadFieldStorageUri: func(r api.PutBinaryRequest) ([]formPart, error) { return textPart(r.StorageUri) },
	resourceUploadFieldLanguage:   func(r api.PutBinaryRequest) ([]formPart, error) { return given(r.Language) },
	resourceUploadFieldEntityTypes: func(r api.PutBinaryRequest) ([]formPart, error) {
		return encoded(r.EntityTypes, r.EntityTypes != nil && len(*r.EntityTypes) > 0)
	},
	resourceUploadFieldSourceAnnotationId: func(r api.PutBinaryRequest) ([]formPart, error) { return identified(r.SourceAnnotationId) },
	resourceUploadFieldSourceResourceId:   func(r api.PutBinaryRequest) ([]formPart, error) { return identified(r.SourceResourceId) },
	resourceUploadFieldGenerationPrompt:   func(r api.PutBinaryRequest) ([]formPart, error) { return given(r.GenerationPrompt) },
	resourceUploadFieldOriginatedFrom: func(r api.PutBinaryRequest) ([]formPart, error) {
		return encoded(r.OriginatedFrom, r.OriginatedFrom != nil)
	},
	resourceUploadFieldInstrument:      func(r api.PutBinaryRequest) ([]formPart, error) { return encoded(r.Instrument, r.Instrument != nil) },
	resourceUploadFieldJobId:           func(r api.PutBinaryRequest) ([]formPart, error) { return identified(r.JobId) },
	resourceUploadFieldAttempt:         func(r api.PutBinaryRequest) ([]formPart, error) { return spelled(r.Attempt) },
	resourceUploadFieldIsDraft:         func(r api.PutBinaryRequest) ([]formPart, error) { return spelled(r.IsDraft) },
	resourceUploadFieldCloneToken:      func(r api.PutBinaryRequest) ([]formPart, error) { return given(r.CloneToken) },
	resourceUploadFieldArchiveOriginal: func(r api.PutBinaryRequest) ([]formPart, error) { return spelled(r.ArchiveOriginal) },
}

// representationUploadSent is each member of a RepresentationUpload as a
// request sends it, as resourceUploadSent is a ResourceUpload's.
var representationUploadSent = map[string]func(r api.PutRepresentationRequest) ([]formPart, error){
	representationUploadFieldFormat:     func(r api.PutRepresentationRequest) ([]formPart, error) { return textPart(r.Format) },
	representationUploadFieldRel:        func(r api.PutRepresentationRequest) ([]formPart, error) { return textPart(string(r.Rel)) },
	representationUploadFieldStorageUri: func(r api.PutRepresentationRequest) ([]formPart, error) { return textPart(r.StorageUri) },
	representationUploadFieldLanguage:   func(r api.PutRepresentationRequest) ([]formPart, error) { return given(r.Language) },
	representationUploadFieldInstrument: func(r api.PutRepresentationRequest) ([]formPart, error) {
		return encoded(r.Instrument, r.Instrument != nil)
	},
	representationUploadFieldFile: func(r api.PutRepresentationRequest) ([]formPart, error) {
		return []formPart{representationPart(r)}, nil
	},
}

// anchoredTextFormat and anchoredTextRel are what every upload of an anchored
// text says its file is.
const (
	anchoredTextFormat = string(api.AnchoredTextFieldsFormatApplicationVndXynologAnchoredTextPlusJson)
	anchoredTextRel    = string(api.AnchoredTextFieldsRelAnchoredText)
)

// anchoredTextUploadSent is each member of an AnchoredTextUpload as a request
// sends it, as resourceUploadSent is a ResourceUpload's. An anchored text has no
// name of its own: its file is under the word for its role.
var anchoredTextUploadSent = map[string]func(r api.PutAnchoredTextRequest) ([]formPart, error){
	anchoredTextUploadFieldFormat:          func(api.PutAnchoredTextRequest) ([]formPart, error) { return textPart(anchoredTextFormat) },
	anchoredTextUploadFieldRel:             func(api.PutAnchoredTextRequest) ([]formPart, error) { return textPart(anchoredTextRel) },
	anchoredTextUploadFieldContentChecksum: func(r api.PutAnchoredTextRequest) ([]formPart, error) { return textPart(r.ContentChecksum) },
	anchoredTextUploadFieldReplaces: func(r api.PutAnchoredTextRequest) ([]formPart, error) {
		if r.Replaces == nil {
			return nil, nil
		}
		return textPart(*r.Replaces)
	},
	anchoredTextUploadFieldJobId:    func(r api.PutAnchoredTextRequest) ([]formPart, error) { return identified(r.JobId) },
	anchoredTextUploadFieldAttempt:  func(r api.PutAnchoredTextRequest) ([]formPart, error) { return spelled(r.Attempt) },
	anchoredTextUploadFieldLanguage: func(r api.PutAnchoredTextRequest) ([]formPart, error) { return given(r.Language) },
	anchoredTextUploadFieldInstrument: func(r api.PutAnchoredTextRequest) ([]formPart, error) {
		return encoded(r.Instrument, r.Instrument != nil)
	},
	anchoredTextUploadFieldFile: func(r api.PutAnchoredTextRequest) ([]formPart, error) {
		return []formPart{{file: &formFile{name: anchoredTextRel, format: anchoredTextFormat, source: r.File}}}, nil
	},
}

// messageUploadSent is each member of a MessageUpload as a request sends it,
// as resourceUploadSent is a ResourceUpload's. The message's file is under the
// message's name.
var messageUploadSent = map[string]func(r api.PutMessageRequest) ([]formPart, error){
	messageUploadFieldName: func(r api.PutMessageRequest) ([]formPart, error) { return textPart(r.Name) },
	messageUploadFieldFile: func(r api.PutMessageRequest) ([]formPart, error) {
		return []formPart{{file: &formFile{name: r.Name, format: r.Format, source: r.File}}}, nil
	},
	messageUploadFieldFormat:      func(r api.PutMessageRequest) ([]formPart, error) { return textPart(r.Format) },
	messageUploadFieldPriorTurnId: func(r api.PutMessageRequest) ([]formPart, error) { return identified(r.PriorTurnId) },
	messageUploadFieldRunId:       func(r api.PutMessageRequest) ([]formPart, error) { return identified(r.RunId) },
	messageUploadFieldInstrument: func(r api.PutMessageRequest) ([]formPart, error) {
		return encoded(r.Instrument, r.Instrument != nil)
	},
}

// givenTextUploadSent is each member of a GivenTextUpload as a request sends
// it, as resourceUploadSent is a ResourceUpload's. A given text has no name of
// its own: its file is under the word for which text it is.
var givenTextUploadSent = map[string]func(r api.PutGivenTextRequest) ([]formPart, error){
	givenTextUploadFieldMadeAs: func(r api.PutGivenTextRequest) ([]formPart, error) { return textPart(string(r.MadeAs)) },
	givenTextUploadFieldFile: func(r api.PutGivenTextRequest) ([]formPart, error) {
		format, err := GivenTextFormat(r.MadeAs)
		if err != nil {
			return nil, err
		}
		return []formPart{{file: &formFile{name: string(r.MadeAs), format: format, source: r.File}}}, nil
	},
}

// GivenTextFormat is the media type a text a model is given is kept as, by the
// word for which text it is. A word the gateway takes no text for has none.
func GivenTextFormat(madeAs api.GivenTextKind) (string, error) {
	format, taken := givenTextFormats[madeAs]
	if !taken {
		return "", fmt.Errorf("%q is no text a model is given", madeAs)
	}
	return format, nil
}

// representationPart is the part that sends the file of r, under the last
// segment of the path it is to be stored at: it has no name of its own.
func representationPart(r api.PutRepresentationRequest) formPart {
	return formPart{file: &formFile{name: r.StorageUri[strings.LastIndexByte(r.StorageUri, '/')+1:], format: r.Format, source: r.File}}
}

// representationFieldsOf is what an upload of a resource states of r, one of
// its further files.
func representationFieldsOf(r api.PutRepresentationRequest) (api.RepresentationFields, error) {
	fields := api.RepresentationFields{Format: r.Format, Rel: r.Rel, StorageUri: r.StorageUri, Language: optional.Text(optional.Said(r.Language))}
	if r.Instrument != nil {
		text, err := WireJSON(r.Instrument)
		if err != nil {
			return api.RepresentationFields{}, err
		}
		fields.Instrument = new(string(text))
	}
	return fields, nil
}

// textPart is text, sent whatever it is.
func textPart(text string) ([]formPart, error) { return []formPart{{text: text}}, nil }

// given is text, sent when it is stated and not empty.
func given(text *string) ([]formPart, error) {
	if optional.Said(text) == "" {
		return nil, nil
	}
	return textPart(*text)
}

// identified is id's text, sent when it is stated and not the zero id.
func identified[ID fmt.Stringer](id *ID) ([]formPart, error) {
	if id == nil {
		return nil, nil
	}
	return given(new((*id).String()))
}

// spelled is value's text, sent when it is set.
func spelled[T bool | api.JobAttempt](value *T) ([]formPart, error) {
	if value == nil {
		return nil, nil
	}
	return textPart(fmt.Sprint(*value))
}

// encoded is value as JSON, sent when sent is true.
func encoded(value any, sent bool) ([]formPart, error) {
	if !sent {
		return nil, nil
	}
	text, err := WireJSON(value)
	return []formPart{{text: string(text)}}, err
}

// uploadProgress is what an upload has reported of its files' bytes, and how
// many there are in all, nil when one of its sources states no length.
// reported is the most any sending has reported: a sending that repeats an
// earlier one, after a renewed token or as the upload's one resend, reports
// nothing until it has passed that. said is whether any bytes report was
// made, so an upload of no bytes reports its 0.
type uploadProgress struct {
	mu       sync.Mutex
	total    *int
	reported int
	said     bool
	report   func(api.UploadProgress)
}

// sent reports that read of the files' bytes are sent, ended once the last
// source has given all of its own.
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

// sending is one opening of one of an upload's sources, held to the length it
// states, handed to the connection a chunk at a time, each reported to
// progress. The SDK holds the source to its length and does not leave that
// to net/http.
//
// The body it is part of is not one net/http can rewind, so net/http never
// sends an upload again by itself, as it would a keyed request it could
// rewind on a reused connection the server closed: the one resend is
// exchange's.
type sending struct {
	reading *opening.Reading
	// given is how many bytes the upload's sources have given this time it is
	// sent, one count for them all: they are read one after another.
	given *int
	// last is whether no source is read after this one.
	last     bool
	progress *uploadProgress
}

func (s *sending) Read(buffer []byte) (int, error) {
	n, ended, failed := s.reading.Next(buffer[:min(len(buffer), uploadChunk)])
	if failed != nil {
		return 0, failed
	}
	*s.given += n
	if failed := s.progress.sent(*s.given, ended && s.last); failed != nil {
		return 0, failed
	}
	if ended {
		return n, io.EOF
	}
	return n, nil
}

// release closes what one sending opened of an upload's sources, once. A
// close that fails changes nothing of the upload, which resolves as the
// gateway answered or fails with what ended its sending: it is reported on
// the failure stream, with its cause kept, and never returned.
type release struct {
	method, path string
	opened       []io.Closer
	failures     *kept.Telling[*TransportError]
	once         sync.Once
}

func (r *release) Close() error {
	r.once.Do(func() {
		for _, opened := range r.opened {
			if err := opened.Close(); err != nil {
				r.failures.Report(&TransportError{Code: api.TransportErrorCodeError, Message: fmt.Sprintf("%s %s: its source failed to be released: %v", r.method, r.path, err), cause: err})
			}
		}
	})
	return nil
}

// reportStarted reports that an upload began, of total bytes, nil when one of
// its sources states none.
func reportStarted(report func(api.UploadProgress), total *int) error {
	var started api.UploadProgress
	if err := started.From(api.UploadProgressStarted{Phase: api.UploadProgressStartedPhaseStarted, TotalBytes: total}); err != nil {
		return err
	}
	report(started)
	return nil
}

// UploadSourceFailed is the failure of an upload by method to path one of
// whose sources failed: coded error, with the source's own error as its
// cause. The SDK's content transports, over HTTP and its test double, fail an
// upload's source with it.
func UploadSourceFailed(method, path string, failed *opening.Failure) *TransportError {
	return &TransportError{Code: api.TransportErrorCodeError, Message: fmt.Sprintf("%s %s: its source failed: %s", method, path, failed.Why), cause: failed.Cause}
}

// outgoing is an upload to make: its route and where that is for what it
// names, the form it sends, and what its span and its line of the bus log say
// of it, its size aside.
type outgoing struct {
	route  GatewayRoute
	path   string
	form   func() (uploadForm, error)
	format string
	logged map[string]any
}

// upload makes an upload. Where its route takes an Idempotency-Key, every
// attempt carries the upload's one. An attempt answered with a status
// RetryRuleTransport retries, or not answered at all, is sent once more, when
// that rule lets a request of its method and key be repeated: with the same
// key, bytes and fields, after requestRetryPauseMs or the answer's Retry-After
// when that is longer. Each sending opens every source of the upload afresh
// before any of it is sent, and closes what it opened, never a held file,
// which it reads at offsets of its own. An upload one of whose sources states
// no length is sent with none, chunked. Its progress is one count of its
// sources' bytes. A source that fails ends the upload, unretried. Its context
// abandons it: the connection is closed, nothing is reported on the error
// stream, and it is not sent again.
func upload[T any](ctx context.Context, shared *transportShared, out outgoing, resourceOf func(answered T) api.ResourceId) *Upload[T] {
	return NewUpload(resourceOf, func(report func(api.UploadProgress)) (T, error) {
		var none T
		form, err := out.form()
		if err != nil {
			return none, shared.failures.Report(transportErrorWithoutResponse(fmt.Sprintf("an upload that cannot be written: %v", err), api.TransportErrorCodeError))
		}
		sources, size, failed := opening.Each(form.files)
		ctx, span := uploading(ctx, out.format, size)
		defer span.End()
		progress := &uploadProgress{report: report}
		length := int64(-1)
		if size != nil {
			progress.total = new(int(*size))
			out.logged["sizeBytes"] = *size
			length = *size
			for _, around := range form.around {
				length += int64(len(around))
			}
		}
		if err := reportStarted(report, progress.total); err != nil {
			return none, err
		}
		if failed != nil {
			return none, shared.failures.Report(UploadSourceFailed(out.route.Method, out.path, failed))
		}
		busLog(api.ServiceTelemetryLogLinesBusOpsItemPUT, "content", out.logged, api.Envelope{}, wiretrace.Active(ctx))
		sent := func() (io.ReadCloser, int64, *opening.Failure) {
			openings := &release{method: out.route.Method, path: out.path, failures: shared.failures}
			body := []io.Reader{bytes.NewReader(form.around[0])}
			var given int
			for i, source := range sources {
				opened, failed := source.Open()
				if failed != nil {
					openings.Close()
					return nil, 0, failed
				}
				openings.opened = append(openings.opened, opened)
				body = append(body,
					&sending{reading: opening.HeldTo(opened, source.Length), given: &given, last: i == len(sources)-1, progress: progress},
					bytes.NewReader(form.around[i+1]))
			}
			return struct {
				io.Reader
				io.Closer
			}{io.MultiReader(body...), openings}, length, nil
		}
		spec := request{method: out.route.Method, path: out.path, authenticated: true, body: sent, contentType: form.contentType}
		if out.route.Keyed {
			spec.idempotencyKey = uuid.NewString()
		}
		return answer[T](ctx, shared, spec)
	})
}

// PutBinary uploads a resource, its further files with it, as upload does.
func (c *HTTPContentTransport) PutBinary(ctx context.Context, putting api.PutBinaryRequest) *Upload[api.CreateResourceResponse] {
	return upload(ctx, c.shared, outgoing{
		route: RouteUploadResource,
		path:  RouteUploadResource.Path,
		form: func() (uploadForm, error) {
			return formOf(putting, routeUploadResourceSends, resourceUploadFields, resourceUploadSent)
		},
		format: putting.Format,
		logged: map[string]any{"name": putting.Name, "format": putting.Format, "storageUri": putting.StorageUri},
	}, func(created api.CreateResourceResponse) api.ResourceId { return created.ResourceId })
}

// PutRepresentation uploads one more file of resource, as upload does.
func (c *HTTPContentTransport) PutRepresentation(ctx context.Context, resource api.ResourceId, putting api.PutRepresentationRequest) *Upload[api.AddRepresentationResponse] {
	return upload(ctx, c.shared, outgoing{
		route: RouteUploadRepresentation,
		path:  resourcepath.Of(RouteUploadRepresentation.Path, resource),
		form: func() (uploadForm, error) {
			return formOf(putting, routeUploadRepresentationSends, representationUploadFields, representationUploadSent)
		},
		format: putting.Format,
		logged: map[string]any{"resourceId": resource.String(), "format": putting.Format, "rel": string(putting.Rel), "storageUri": putting.StorageUri},
	}, func(api.AddRepresentationResponse) api.ResourceId { return resource })
}

// PutAnchoredText uploads the anchored text of what resource shows, or showed,
// as upload does.
func (c *HTTPContentTransport) PutAnchoredText(ctx context.Context, resource api.ResourceId, putting api.PutAnchoredTextRequest) *Upload[api.AddRepresentationResponse] {
	return upload(ctx, c.shared, outgoing{
		route: RouteUploadRepresentation,
		path:  resourcepath.Of(RouteUploadRepresentation.Path, resource),
		form: func() (uploadForm, error) {
			return formOf(putting, routeUploadRepresentationSends, anchoredTextUploadFields, anchoredTextUploadSent)
		},
		format: anchoredTextFormat,
		logged: map[string]any{"resourceId": resource.String(), "format": anchoredTextFormat, "rel": anchoredTextRel, "contentChecksum": putting.ContentChecksum},
	}, func(api.AddRepresentationResponse) api.ResourceId { return resource })
}

// PutMessage uploads turn of conversation, its message with it, as upload
// does.
func (c *HTTPContentTransport) PutMessage(ctx context.Context, conversation api.ConversationId, turn api.TurnId, putting api.PutMessageRequest) *Upload[api.CreateResourceResponse] {
	return upload(ctx, c.shared, outgoing{
		route: RouteUploadMessage,
		path:  resourcepath.OfTurn(RouteUploadMessage.Path, conversation, turn),
		form: func() (uploadForm, error) {
			return formOf(putting, routeUploadMessageSends, messageUploadFields, messageUploadSent)
		},
		format: putting.Format,
		logged: map[string]any{"conversationId": conversation.String(), "turnId": turn.String(), "name": putting.Name, "format": putting.Format},
	}, func(created api.CreateResourceResponse) api.ResourceId { return created.ResourceId })
}

// PutGivenText uploads a text a model is given, as upload does. One the
// gateway takes no text for fails before it begins.
func (c *HTTPContentTransport) PutGivenText(ctx context.Context, putting api.PutGivenTextRequest) *Upload[api.CreateResourceResponse] {
	format, err := GivenTextFormat(putting.MadeAs)
	return upload(ctx, c.shared, outgoing{
		route: RouteUploadGivenText,
		path:  RouteUploadGivenText.Path,
		form: func() (uploadForm, error) {
			if err != nil {
				return uploadForm{}, err
			}
			return formOf(putting, routeUploadGivenTextSends, givenTextUploadFields, givenTextUploadSent)
		},
		format: format,
		logged: map[string]any{"madeAs": string(putting.MadeAs), "format": format},
	}, func(created api.CreateResourceResponse) api.ResourceId { return created.ResourceId })
}

// stored asks for the stored bytes of resource's display, or, where checksum
// is not nil, of its representation that has it, as they are: with no Accept,
// so the gateway serves them with their own media type. The deadline is on their
// beginning to arrive: how long they take after that is how many there are.
func (c *HTTPContentTransport) stored(resource api.ResourceId, checksum *string) request {
	spec := c.get(RouteGetResourceRepresentation, resource)
	if checksum != nil {
		spec.path += "?" + url.Values{queryChecksum: {*checksum}}.Encode()
	}
	return spec
}

// bytesRead is what a read of the stored bytes of resource writes in the bus
// log: the resource, and the checksum it names, when it names one.
func bytesRead(resource api.ResourceId, checksum *string) map[string]any {
	logged := map[string]any{"resourceId": resource.String()}
	if checksum != nil {
		logged["checksum"] = *checksum
	}
	return logged
}

func contentType(response *http.Response) string {
	if stated := response.Header.Get("Content-Type"); stated != "" {
		return stated
	}
	return "application/octet-stream"
}

// interrupted is the failure of asked, a read whose bytes stopped coming.
func interrupted(asked request, err error) *TransportError {
	return transportErrorWithoutResponse(fmt.Sprintf("%s %s ended before its bytes did: %v", asked.method, asked.path, err), api.TransportErrorCodeUnavailable)
}

// GetBinary reads a resource's bytes, whole: its display's, or, where checksum
// is not nil, those of its representation that has it.
func (c *HTTPContentTransport) GetBinary(ctx context.Context, resource api.ResourceId, checksum *string) (api.ResourceRepresentation, error) {
	ctx, span := getting(ctx, resource, false)
	defer span.End()
	busLog(api.ServiceTelemetryLogLinesBusOpsItemGET, "content", bytesRead(resource, checksum), api.Envelope{}, wiretrace.Active(ctx))
	asked := c.stored(resource, checksum)
	got, err := c.shared.exchange(ctx, asked)
	if err != nil {
		return api.ResourceRepresentation{}, err
	}
	defer got.done()
	read, err := io.ReadAll(got.response.Body)
	if err != nil {
		if ctx.Err() != nil {
			return api.ResourceRepresentation{}, ctx.Err()
		}
		return api.ResourceRepresentation{}, c.shared.failures.Report(interrupted(asked, err))
	}
	return api.ResourceRepresentation{Data: read, ContentType: contentType(got.response)}, nil
}

// streamed reports a read whose bytes stopped coming, and releases the
// request once its reader is closed.
type streamed struct {
	asked  request
	body   io.ReadCloser
	done   func()
	shared *transportShared
	once   sync.Once
}

func (s *streamed) Read(p []byte) (int, error) {
	n, err := s.body.Read(p)
	if err != nil && err != io.EOF {
		return n, s.shared.failures.Report(interrupted(s.asked, err))
	}
	return n, err
}

func (s *streamed) Close() error {
	s.once.Do(s.done)
	return nil
}

// GetBinaryStream reads the bytes GetBinary does as a stream; its reader is
// closed by its caller.
func (c *HTTPContentTransport) GetBinaryStream(ctx context.Context, resource api.ResourceId, checksum *string) (api.ResourceRepresentationStream, error) {
	ctx, span := getting(ctx, resource, true)
	defer span.End()
	logged := bytesRead(resource, checksum)
	logged["stream"] = true
	busLog(api.ServiceTelemetryLogLinesBusOpsItemGET, "content", logged, api.Envelope{}, wiretrace.Active(ctx))
	asked := c.stored(resource, checksum)
	got, err := c.shared.exchange(ctx, asked)
	if err != nil {
		return api.ResourceRepresentationStream{}, err
	}
	return api.ResourceRepresentationStream{
		Stream:      &streamed{asked: asked, body: got.response.Body, done: got.done, shared: c.shared},
		ContentType: contentType(got.response),
	}, nil
}

// GetAnchoredText reads a resource's anchored text, asked for by its media
// type: which of the resource's files that is, the knowledge base says. A
// refusal that says why there is none is an answer, and is not reported on the
// error stream; bytes that are no anchored text are a failure, and are.
func (c *HTTPContentTransport) GetAnchoredText(ctx context.Context, resource api.ResourceId) (api.AnchoredTextAnswer, error) {
	ctx, span := getting(ctx, resource, false)
	defer span.End()
	busLog(api.ServiceTelemetryLogLinesBusOpsItemGET, "content", map[string]any{"resourceId": resource.String(), "accept": anchoredTextFormat}, api.Envelope{}, wiretrace.Active(ctx))
	asked := c.get(RouteGetResourceRepresentation, resource)
	asked.accept = anchoredTextFormat
	var answer api.AnchoredTextAnswer
	got, refused, err := c.shared.exchanged(ctx, asked)
	if err != nil {
		return answer, err
	}
	if refused != nil {
		if why, ok := whyAbsent(refused); ok {
			return answer, answer.From(api.AnchoredTextAbsent{Kind: why})
		}
		return answer, c.shared.failures.Report(refused.failure)
	}
	defer got.done()
	packed, err := io.ReadAll(got.response.Body)
	if err != nil {
		if ctx.Err() != nil {
			return answer, ctx.Err()
		}
		return answer, c.shared.failures.Report(interrupted(asked, err))
	}
	unpacked, err := UnpackAnchoredText(packed)
	var broken *TransportError
	if errors.As(err, &broken) {
		return answer, c.shared.failures.Report(broken)
	}
	if err != nil {
		return answer, err
	}
	encoded, err := unpacked.MarshalJSON()
	if err != nil {
		return answer, err
	}
	return answer, answer.UnmarshalJSON(encoded)
}

// whyAbsent is why a resource has no anchored text to give, where refused says
// so; false where it says something else.
func whyAbsent(refused *refusedWith) (api.AnchoredTextAbsentKind, bool) {
	switch status, _ := refused.failure.Status(); status {
	case http.StatusNotAcceptable:
		if said, ok := required.ReadAs[api.RepresentationNotAcceptable](refused.said); ok {
			if said.Code == api.RepresentationNotAcceptableCodeNotYet {
				return api.AnchoredTextAbsentKindNotYet, true
			}
			return api.AnchoredTextAbsentKindNoMap, true
		}
	case http.StatusNotFound:
		if said, ok := required.ReadAs[api.RepresentationNotFound](refused.said); ok && said.Code == api.RepresentationNotFoundCodeRepresentation {
			return api.AnchoredTextAbsentKindNoMap, true
		}
	}
	return "", false
}

// getAt is a read by route of path, which is where it is for what it names.
func (c *HTTPContentTransport) getAt(route GatewayRoute, path string) request {
	return request{method: route.Method, path: path, authenticated: true, deadline: c.shared.timing.HttpRequestTimeout}
}

func (c *HTTPContentTransport) get(route GatewayRoute, resource api.ResourceId) request {
	return c.getAt(route, resourcepath.Of(route.Path, resource))
}

// GetResourceGraph reads a resource's description as linked data.
func (c *HTTPContentTransport) GetResourceGraph(ctx context.Context, resource api.ResourceId) (api.GetResourceResponse, error) {
	ctx, span := reading(ctx, spanContentGetGraph, resource)
	defer span.End()
	busLog(api.ServiceTelemetryLogLinesBusOpsItemGET, "content", map[string]any{"resourceId": resource.String(), "graph": true}, api.Envelope{}, wiretrace.Active(ctx))
	asked := c.get(RouteGetResourceRepresentationAsLdJson, resource)
	asked.accept = routeGetResourceRepresentationAsLdJsonAnswers
	return answer[api.GetResourceResponse](ctx, c.shared, asked)
}

// GetAnnotations reads a resource's annotations.
func (c *HTTPContentTransport) GetAnnotations(ctx context.Context, resource api.ResourceId) (api.GetAnnotationsResponse, error) {
	ctx, span := reading(ctx, spanContentGetAnnotations, resource)
	defer span.End()
	busLog(api.ServiceTelemetryLogLinesBusOpsItemGET, "content", map[string]any{"resourceId": resource.String(), "annotations": true}, api.Envelope{}, wiretrace.Active(ctx))
	return answer[api.GetAnnotationsResponse](ctx, c.shared, c.get(RouteGetResourceAnnotations, resource))
}

// GetConversation reads a conversation: its turns, and the runs over it.
func (c *HTTPContentTransport) GetConversation(ctx context.Context, conversation api.ConversationId) (api.Conversation, error) {
	busLog(api.ServiceTelemetryLogLinesBusOpsItemGET, "content", map[string]any{"conversationId": conversation.String()}, api.Envelope{}, wiretrace.Active(ctx))
	return answer[api.Conversation](ctx, c.shared, c.getAt(RouteGetConversation, resourcepath.OfConversation(RouteGetConversation.Path, conversation)))
}

// GetConversationRun reads one run over a conversation, step by step.
func (c *HTTPContentTransport) GetConversationRun(ctx context.Context, conversation api.ConversationId, run api.RunId) (api.ConversationRunDetail, error) {
	busLog(api.ServiceTelemetryLogLinesBusOpsItemGET, "content", map[string]any{"conversationId": conversation.String(), "runId": run.String()}, api.Envelope{}, wiretrace.Active(ctx))
	return answer[api.ConversationRunDetail](ctx, c.shared, c.getAt(RouteGetConversationRun, resourcepath.OfRun(RouteGetConversationRun.Path, conversation, run)))
}

func (t *HTTPTransport) operation(route GatewayRoute, authenticated bool) request {
	return request{method: route.Method, path: route.Path, authenticated: authenticated, deadline: t.shared.timing.HttpRequestTimeout}
}

// GetCurrentUser is who the gateway says this client's token is.
func (t *HTTPTransport) GetCurrentUser(ctx context.Context) (api.UserResponse, error) {
	return answer[api.UserResponse](ctx, t.shared, t.operation(RouteGetCurrentUser, true))
}

// GetMediaUrl is where a reader that sends no bearer, such as a page's <img>,
// reads the file of resource that has checksum
// (getResourceRepresentationWithMediaToken): an address under this transport's
// base URL, with the token the gateway mints for that file.
func (t *HTTPTransport) GetMediaUrl(ctx context.Context, resource api.ResourceId, checksum string) (api.MediaUrl, error) {
	spec := t.operation(RouteCreateMediaToken, true)
	body, err := jsonBody(api.MediaTokenRequest{ResourceId: resource, Checksum: checksum})
	if err != nil {
		return api.MediaUrl{}, t.shared.failures.Report(transportErrorWithoutResponse(fmt.Sprintf("a media token request that does not serialize: %v", err), api.TransportErrorCodeError))
	}
	spec.body, spec.contentType = body, routeCreateMediaTokenSends
	minted, err := answer[api.MediaTokenResponse](ctx, t.shared, spec)
	if err != nil {
		return api.MediaUrl{}, err
	}
	path := resourcepath.Of(RouteGetResourceRepresentationWithMediaToken.Path, resource)
	query := url.Values{queryChecksum: {checksum}, MediaTokenQuery: {minted.Token}}
	return api.MediaUrl{Url: t.shared.baseURL + path + "?" + query.Encode(), ExpiresInSeconds: minted.ExpiresInSeconds}, nil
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
