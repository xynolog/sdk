package xynolog_test

import (
	"bytes"
	"context"
	"errors"
	"io"
	"net/http"
	"net/http/httptest"
	"slices"
	"strings"
	"sync"
	"testing"
	"time"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// A refusal whose body is begun and never finished is reported once
// HttpRequestTimeout has passed, with none of the gateway's words.
func TestARefusalWhoseBodyNeverEndsIsReportedAtTheRequestDeadline(t *testing.T) {
	gateway := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		w.Header().Set("Content-Length", "100")
		w.WriteHeader(http.StatusNotFound)
		_, _ = w.Write([]byte(`{"error":"ne`))
		w.(http.Flusher).Flush()
		<-r.Context().Done()
	}))
	defer gateway.Close()
	ctx, abandon := context.WithCancel(context.Background())
	defer abandon()
	timing := xynolog.DefaultTransportTiming()
	timing.HttpRequestTimeout = 200 * time.Millisecond
	transport := xynolog.NewHTTPTransport(xynolog.HTTPTransportConfig{BaseURL: gateway.URL, Token: xynolog.NewVariable(""), HTTP: &http.Client{}, Timing: timing})
	defer transport.Close()

	answered := make(chan error, 1)
	go func() {
		_, err := transport.GetCurrentUser(ctx)
		answered <- err
	}()
	select {
	case err := <-answered:
		var refused *xynolog.TransportError
		if !errors.As(err, &refused) {
			t.Fatalf("the refusal is %v", err)
		}
		if status, ok := refused.Status(); refused.Message != "HTTP 404: Not Found" || !ok || status != http.StatusNotFound {
			t.Errorf("the refusal is heard as %q, %d (%v)", refused.Message, status, ok)
		}
	case <-time.After(5 * time.Second):
		t.Fatal("a refusal whose body never ends is waited on past the request deadline")
	}
}

// uploadGateway answers the uploads it is sent with its answers, in turn, and
// keeps each one's Idempotency-Key, body and stated length (-1 for none). An
// upload past its answers is one too many. One whose body did not arrive
// whole is counted as broken, and answered nothing.
type uploadGateway struct {
	*httptest.Server
	mu      sync.Mutex
	answers []func(http.ResponseWriter, *http.Request)
	keys    []string
	bodies  [][]byte
	lengths []int64
	broken  int
}

func newUploadGateway(t *testing.T, answers ...func(http.ResponseWriter, *http.Request)) *uploadGateway {
	g := &uploadGateway{answers: answers}
	g.Server = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodPost || r.URL.Path != "/resources" {
			t.Errorf("%s %s is not an upload", r.Method, r.URL.Path)
			http.NotFound(w, r)
			return
		}
		body, err := io.ReadAll(r.Body)
		g.mu.Lock()
		if err != nil {
			g.broken++
			g.mu.Unlock()
			return
		}
		g.keys = append(g.keys, r.Header.Get("Idempotency-Key"))
		g.bodies = append(g.bodies, body)
		g.lengths = append(g.lengths, r.ContentLength)
		made := len(g.keys)
		var answer func(http.ResponseWriter, *http.Request)
		if made <= len(g.answers) {
			answer = g.answers[made-1]
		}
		g.mu.Unlock()
		if answer == nil {
			t.Errorf("upload %d arrived; the gateway was to be sent %d", made, len(g.answers))
			refuse(http.StatusInternalServerError)(w, r)
			return
		}
		answer(w, r)
	}))
	t.Cleanup(g.Close)
	return g
}

// sent is each upload's Idempotency-Key and body, in the order they arrived.
func (g *uploadGateway) sent() (keys []string, bodies [][]byte) {
	g.mu.Lock()
	defer g.mu.Unlock()
	return slices.Clone(g.keys), slices.Clone(g.bodies)
}

// begun is how many uploads arrived, whole or broken.
func (g *uploadGateway) begun() int {
	g.mu.Lock()
	defer g.mu.Unlock()
	return len(g.keys) + g.broken
}

// stated is the length each upload stated, -1 for none, in the order they
// arrived.
func (g *uploadGateway) stated() []int64 {
	g.mu.Lock()
	defer g.mu.Unlock()
	return slices.Clone(g.lengths)
}

// countedSource is content as a source that counts its openings and their
// closings.
type countedSource struct {
	mu             sync.Mutex
	opened, closed int
}

// source is content, opened afresh each time it is asked, stating its length
// when sized.
func (c *countedSource) source(content []byte, sized bool) api.ByteSource {
	source := api.ByteSource{Open: func() (io.ReadCloser, error) {
		c.mu.Lock()
		defer c.mu.Unlock()
		c.opened++
		return countedOpening{Reader: bytes.NewReader(content), of: c}, nil
	}}
	if sized {
		source.Length = new(int64(len(content)))
	}
	return source
}

type countedOpening struct {
	io.Reader
	of *countedSource
}

func (o countedOpening) Close() error {
	o.of.mu.Lock()
	defer o.of.mu.Unlock()
	o.of.closed++
	return nil
}

// releasedAll fails t unless the source was opened opened times and each
// opening closed, within five seconds: net/http may close a request's body
// after its answer is given.
func (c *countedSource) releasedAll(t *testing.T, opened int) {
	t.Helper()
	deadline := time.Now().Add(5 * time.Second)
	for {
		c.mu.Lock()
		o, closed := c.opened, c.closed
		c.mu.Unlock()
		if o == opened && closed == opened {
			return
		}
		if time.Now().After(deadline) {
			t.Fatalf("the source was opened %d times and closed %d times, want %d of each", o, closed, opened)
		}
		time.Sleep(10 * time.Millisecond)
	}
}

// refuse answers an upload with status.
func refuse(status int) func(http.ResponseWriter, *http.Request) {
	return func(w http.ResponseWriter, _ *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		w.WriteHeader(status)
		_, _ = w.Write([]byte(`{"error":"refused"}`))
	}
}

// create answers an upload with the resource it made.
func create(w http.ResponseWriter, _ *http.Request) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusAccepted)
	_, _ = w.Write([]byte(`{"resourceId":"res-1"}`))
}

// hangUp closes an upload's connection, unanswered.
func hangUp(t *testing.T) func(http.ResponseWriter, *http.Request) {
	return func(w http.ResponseWriter, _ *http.Request) {
		conn, _, err := http.NewResponseController(w).Hijack()
		if err != nil {
			t.Errorf("the connection cannot be closed unanswered: %v", err)
			return
		}
		_ = conn.Close()
	}
}

// hold takes an upload and answers nothing until its sender goes, saying on
// arrived that it came.
func hold(arrived chan<- struct{}) func(http.ResponseWriter, *http.Request) {
	return func(_ http.ResponseWriter, r *http.Request) {
		arrived <- struct{}{}
		<-r.Context().Done()
	}
}

// uploader is content over a transport to gateway.
func uploader(t *testing.T, gateway *uploadGateway) *xynolog.HTTPContentTransport {
	transport := xynolog.NewHTTPTransport(xynolog.HTTPTransportConfig{BaseURL: gateway.URL, Token: xynolog.NewVariable("a-token"), HTTP: &http.Client{Transport: &http.Transport{}}, Timing: xynolog.DefaultTransportTiming()})
	t.Cleanup(transport.Close)
	return xynolog.NewHTTPContentTransport(transport)
}

func anUpload() api.PutBinaryRequest {
	return api.PutBinaryRequest{Name: "notes.txt", File: api.BytesSource([]byte("hello")), Format: "text/plain", StorageUri: "file://notes.txt"}
}

// waitFor is what upload is answered, within ten seconds.
func waitFor(t *testing.T, upload *xynolog.Upload) (api.CreateResourceResponse, error) {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	return upload.Wait(ctx)
}

// reported is each member an upload reports, until it ends.
func reported(t *testing.T, upload *xynolog.Upload) []any {
	t.Helper()
	var reports []any
	for progress := range upload.Progress() {
		member, err := progress.Member()
		if err != nil {
			t.Fatal(err)
		}
		reports = append(reports, member)
	}
	return reports
}

// An upload reports its size first, its source's length; then how much of
// its source is sent, of that one total, never less than it last said, and
// all of it at the end; then the resource made.
func TestAnUploadReportsItsSizeWhatIsSentAndTheResourceMade(t *testing.T) {
	gateway := newUploadGateway(t, create)
	content := bytes.Repeat([]byte("every byte "), 20000)
	request := anUpload()
	request.File = api.BytesSource(content)
	upload := uploader(t, gateway).PutBinary(context.Background(), request)
	reports := reported(t, upload)
	created, err := waitFor(t, upload)
	if err != nil {
		t.Fatal(err)
	}
	if _, bodies := gateway.sent(); !bytes.Contains(bodies[0], content) {
		t.Error("the upload's body does not carry every byte of its source")
	}
	total := len(content)
	if len(reports) < 4 {
		t.Fatalf("the upload reported %+v, want its size, how much is sent as it goes, and the resource made", reports)
	}
	if started, ok := reports[0].(api.UploadProgressStarted); !ok || started.TotalBytes == nil || *started.TotalBytes != total {
		t.Errorf("the upload began by reporting %+v, want its size, %d", reports[0], total)
	}
	if finished, ok := reports[len(reports)-1].(api.UploadProgressFinished); !ok || finished.ResourceId != created.ResourceId {
		t.Errorf("the upload ended by reporting %+v, want the resource made, %s", reports[len(reports)-1], created.ResourceId)
	}
	last := 0
	for _, report := range reports[1 : len(reports)-1] {
		sent, ok := report.(api.UploadProgressProgress)
		if !ok || sent.TotalBytes == nil || *sent.TotalBytes != total || sent.BytesUploaded < last {
			t.Fatalf("after %d bytes of %d sent, the upload reported %+v", last, total, report)
		}
		last = sent.BytesUploaded
	}
	if last != total {
		t.Errorf("the upload last reported %d bytes of %d sent", last, total)
	}
}

// An upload that fails reports no resource made.
func TestARefusedUploadReportsNoResourceMade(t *testing.T) {
	gateway := newUploadGateway(t, refuse(http.StatusBadRequest))
	upload := uploader(t, gateway).PutBinary(context.Background(), anUpload())
	reports := reported(t, upload)
	if _, err := waitFor(t, upload); err == nil {
		t.Fatal("a refused upload made a resource")
	}
	for _, report := range reports {
		if _, finished := report.(api.UploadProgressFinished); finished {
			t.Errorf("a refused upload reported %+v", report)
		}
	}
}

// sentTwiceWithOneKey fails t unless the gateway was sent the upload twice,
// with one Idempotency-Key and one body.
func sentTwiceWithOneKey(t *testing.T, gateway *uploadGateway) {
	t.Helper()
	keys, bodies := gateway.sent()
	if len(keys) != 2 || keys[0] == "" || keys[1] != keys[0] {
		t.Fatalf("the attempts carried the Idempotency-Keys %q, want one key on two attempts", keys)
	}
	if !bytes.Equal(bodies[1], bodies[0]) {
		t.Errorf("the attempts' bodies differ:\n%s\n%s", bodies[0], bodies[1])
	}
}

// A keyed upload answered 503 is sent once more, with the same key, bytes and
// fields, and resolves with what that attempt is answered.
func TestAnUploadAnsweredUnavailableIsSentOnceMore(t *testing.T) {
	gateway := newUploadGateway(t, refuse(http.StatusServiceUnavailable), create)
	created, err := waitFor(t, uploader(t, gateway).PutBinary(context.Background(), anUpload()))
	if err != nil {
		t.Fatalf("the upload sent once more failed: %v", err)
	}
	if created.ResourceId.String() != "res-1" {
		t.Errorf("the upload created %q", created.ResourceId)
	}
	sentTwiceWithOneKey(t, gateway)
}

// A keyed upload whose connection closed before any answer is sent once
// more, and resolves.
func TestAnUploadThatGotNoAnswerIsSentOnceMore(t *testing.T) {
	gateway := newUploadGateway(t, hangUp(t), create)
	created, err := waitFor(t, uploader(t, gateway).PutBinary(context.Background(), anUpload()))
	if err != nil {
		t.Fatalf("the upload sent once more failed: %v", err)
	}
	if created.ResourceId.String() != "res-1" {
		t.Errorf("the upload created %q", created.ResourceId)
	}
	sentTwiceWithOneKey(t, gateway)
}

// An upload refused 400 or 422 would be refused again, so it is not sent
// again, and fails under the code its status has.
func TestARefusedUploadIsNotSentAgain(t *testing.T) {
	for _, refusal := range []struct {
		status int
		code   api.TransportErrorCode
	}{
		{http.StatusBadRequest, api.TransportErrorCodeBadRequest},
		{http.StatusUnprocessableEntity, api.TransportErrorCodeUnprocessable},
	} {
		t.Run(http.StatusText(refusal.status), func(t *testing.T) {
			gateway := newUploadGateway(t, refuse(refusal.status))
			_, err := waitFor(t, uploader(t, gateway).PutBinary(context.Background(), anUpload()))
			var refused *xynolog.TransportError
			if !errors.As(err, &refused) || refused.Code != refusal.code {
				t.Errorf("the upload failed with %v, want the code %q", err, refusal.code)
			}
			if keys, _ := gateway.sent(); len(keys) != 1 {
				t.Errorf("the upload was sent %d times, want once", len(keys))
			}
		})
	}
}

// An upload its caller abandons while the gateway holds it is not sent
// again, though its connection closed unanswered.
func TestAnAbandonedUploadIsNotSentAgain(t *testing.T) {
	arrived := make(chan struct{}, 1)
	gateway := newUploadGateway(t, hold(arrived))
	ctx, abandon := context.WithCancel(context.Background())
	defer abandon()
	upload := uploader(t, gateway).PutBinary(ctx, anUpload())
	select {
	case <-arrived:
	case <-time.After(10 * time.Second):
		t.Fatal("the upload never arrived")
	}
	abandon()
	if _, err := waitFor(t, upload); !errors.Is(err, context.Canceled) {
		t.Errorf("the abandoned upload failed with %v, want its caller's cancellation", err)
	}
	if keys, _ := gateway.sent(); len(keys) != 1 {
		t.Errorf("the abandoned upload was sent %d times, want once", len(keys))
	}
}

// An upload is sent once more at most. Answered 503, then closed unanswered
// on the connection the first attempt left open, it fails as unanswered after
// two attempts. net/http sends a keyed request again by itself on a reused
// connection the server closed, when it can rewind the body; it makes no
// third attempt here.
func TestAnUploadIsSentOnceMoreAtMost(t *testing.T) {
	gateway := newUploadGateway(t, refuse(http.StatusServiceUnavailable), hangUp(t))
	_, err := waitFor(t, uploader(t, gateway).PutBinary(context.Background(), anUpload()))
	var unanswered *xynolog.TransportError
	if !errors.As(err, &unanswered) || unanswered.Code != api.TransportErrorCodeUnavailable {
		t.Errorf("the upload failed with %v, want it unavailable", err)
	}
	sentTwiceWithOneKey(t, gateway)
}

// An upload whose source states no length is sent with none, and says nothing
// of how much there is: how much has gone, never less than it last said, and
// all of it by the time it resolves (sdk/wire/upload-unsized-progress).
func TestAnUploadWhoseSourceStatesNoLengthSaysNothingOfHowMuchThereIs(t *testing.T) {
	gateway := newUploadGateway(t, create)
	content := bytes.Repeat([]byte("no length stated "), 20000)
	var counted countedSource
	request := anUpload()
	request.File = counted.source(content, false)
	upload := uploader(t, gateway).PutBinary(context.Background(), request)
	reports := reported(t, upload)
	if _, err := waitFor(t, upload); err != nil {
		t.Fatal(err)
	}
	if _, bodies := gateway.sent(); !bytes.Contains(bodies[0], content) {
		t.Error("the upload's body does not carry every byte of its source")
	}
	if lengths := gateway.stated(); lengths[0] != -1 {
		t.Errorf("the upload stated a length of %d, want none", lengths[0])
	}
	if started, ok := reports[0].(api.UploadProgressStarted); !ok || started.TotalBytes != nil {
		t.Errorf("the upload began by reporting %+v, want no size", reports[0])
	}
	last := 0
	for _, report := range reports[1 : len(reports)-1] {
		sent, ok := report.(api.UploadProgressProgress)
		if !ok || sent.TotalBytes != nil || sent.BytesUploaded < last {
			t.Fatalf("after %d bytes sent, the upload reported %+v", last, report)
		}
		last = sent.BytesUploaded
	}
	if last != len(content) {
		t.Errorf("the upload last reported %d bytes sent, of its source's %d", last, len(content))
	}
	counted.releasedAll(t, 1)
}

// An upload whose source states no length, and whose connection closed with
// no answer, opens its source again and sends it once more, whole, with the
// key it was first sent with (sdk/wire/upload-unsized-unanswered).
func TestAnUploadWhoseSourceStatesNoLengthOpensItAgainToBeSentOnceMore(t *testing.T) {
	gateway := newUploadGateway(t, hangUp(t), create)
	content := []byte("opened again, sent whole, recorded once")
	var counted countedSource
	request := anUpload()
	request.File = counted.source(content, false)
	created, err := waitFor(t, uploader(t, gateway).PutBinary(context.Background(), request))
	if err != nil {
		t.Fatalf("the upload sent once more failed: %v", err)
	}
	if created.ResourceId.String() != "res-1" {
		t.Errorf("the upload created %q", created.ResourceId)
	}
	sentTwiceWithOneKey(t, gateway)
	if _, bodies := gateway.sent(); !bytes.Contains(bodies[1], content) {
		t.Error("the upload sent once more does not carry every byte of its source")
	}
	counted.releasedAll(t, 2)
}

// Each opening of an upload's source is closed, whether the upload is made,
// refused or abandoned.
func TestEachOpeningOfAnUploadsSourceIsClosed(t *testing.T) {
	t.Run("made", func(t *testing.T) {
		var counted countedSource
		request := anUpload()
		request.File = counted.source([]byte("made"), true)
		if _, err := waitFor(t, uploader(t, newUploadGateway(t, create)).PutBinary(context.Background(), request)); err != nil {
			t.Fatal(err)
		}
		counted.releasedAll(t, 1)
	})
	t.Run("refused", func(t *testing.T) {
		var counted countedSource
		request := anUpload()
		request.File = counted.source([]byte("refused"), true)
		if _, err := waitFor(t, uploader(t, newUploadGateway(t, refuse(http.StatusBadRequest))).PutBinary(context.Background(), request)); err == nil {
			t.Fatal("a refused upload made a resource")
		}
		counted.releasedAll(t, 1)
	})
	t.Run("abandoned", func(t *testing.T) {
		arrived := make(chan struct{}, 1)
		var counted countedSource
		request := anUpload()
		request.File = counted.source([]byte("abandoned"), false)
		ctx, abandon := context.WithCancel(context.Background())
		defer abandon()
		upload := uploader(t, newUploadGateway(t, hold(arrived))).PutBinary(ctx, request)
		select {
		case <-arrived:
		case <-time.After(10 * time.Second):
			t.Fatal("the upload never arrived")
		}
		abandon()
		if _, err := waitFor(t, upload); !errors.Is(err, context.Canceled) {
			t.Errorf("the abandoned upload failed with %v, want its caller's cancellation", err)
		}
		counted.releasedAll(t, 1)
	})
}

// failingSource gives given, then fails with failure.
type failingSource struct {
	given   io.Reader
	failure error
}

func (f failingSource) Read(buffer []byte) (int, error) {
	if n, _ := f.given.Read(buffer); n > 0 {
		return n, nil
	}
	return 0, f.failure
}

// failedOnce fails t unless the upload failed with a TransportError coded
// error that says its source failed, was begun once at most, and released
// each opening of its source.
func failedOnce(t *testing.T, gateway *uploadGateway, counted *countedSource, err error) *xynolog.TransportError {
	t.Helper()
	var failed *xynolog.TransportError
	if !errors.As(err, &failed) || failed.Code != api.TransportErrorCodeError || !strings.Contains(failed.Message, "its source failed") {
		t.Fatalf("the upload failed with %v, want the code %q, its source failed", err, api.TransportErrorCodeError)
	}
	if begun := gateway.begun(); begun > 1 {
		t.Errorf("the upload was begun %d times, want once at most: a source that fails is not retried", begun)
	}
	if counted != nil {
		counted.releasedAll(t, 1)
	}
	return failed
}

// A source a read of which fails ends the upload under the code error, not
// retried, with the source's own error as its cause, and its opening is
// closed.
func TestAnUploadWhoseSourceFailsToReadEndsUnretried(t *testing.T) {
	for _, sized := range []bool{true, false} {
		t.Run(map[bool]string{true: "sized", false: "unsized"}[sized], func(t *testing.T) {
			gateway := newUploadGateway(t)
			gone := errors.New("the disk is gone")
			var counted countedSource
			request := anUpload()
			request.File = counted.source(nil, sized)
			read := request.File.Open
			request.File.Open = func() (io.ReadCloser, error) {
				opened, err := read()
				if err != nil {
					return nil, err
				}
				return struct {
					io.Reader
					io.Closer
				}{failingSource{given: bytes.NewReader(bytes.Repeat([]byte("x"), 100000)), failure: gone}, opened}, nil
			}
			request.File.Length = map[bool]*int64{true: new(int64(200000)), false: nil}[sized]
			_, err := waitFor(t, uploader(t, gateway).PutBinary(context.Background(), request))
			if failed := failedOnce(t, gateway, &counted, err); !errors.Is(failed, gone) {
				t.Errorf("the failure %v does not carry the source's own error", failed)
			}
		})
	}
}

// A source that gives more or fewer bytes than the length it states ends the
// upload under the code error, not retried: the SDK holds it to its length.
func TestAnUploadWhoseSourceBreaksItsLengthEndsUnretried(t *testing.T) {
	for _, c := range []struct {
		name   string
		gives  int
		states int64
	}{{"fewer", 5, 10}, {"more", 10, 5}, {"none", 0, 3}} {
		t.Run(c.name, func(t *testing.T) {
			gateway := newUploadGateway(t)
			var counted countedSource
			request := anUpload()
			request.File = counted.source(bytes.Repeat([]byte("y"), c.gives), true)
			request.File.Length = new(c.states)
			_, err := waitFor(t, uploader(t, gateway).PutBinary(context.Background(), request))
			failedOnce(t, gateway, &counted, err)
		})
	}
}

// A source that cannot be opened ends the upload under the code error,
// unsent, with its own error as the cause.
func TestAnUploadWhoseSourceCannotBeOpenedEndsUnsent(t *testing.T) {
	gateway := newUploadGateway(t)
	gone := errors.New("the file is gone")
	request := anUpload()
	request.File = api.ByteSource{Open: func() (io.ReadCloser, error) { return nil, gone }}
	_, err := waitFor(t, uploader(t, gateway).PutBinary(context.Background(), request))
	if failed := failedOnce(t, gateway, nil, err); !errors.Is(failed, gone) {
		t.Errorf("the failure %v does not carry the source's own error", failed)
	}
	if begun := gateway.begun(); begun != 0 {
		t.Errorf("the upload was begun %d times, want never", begun)
	}
}

// An empty source reports that it began, then a bytes report of 0, then the
// resource made.
func TestAnEmptySourceReportsItsZeroBytes(t *testing.T) {
	for _, sized := range []bool{true, false} {
		t.Run(map[bool]string{true: "sized", false: "unsized"}[sized], func(t *testing.T) {
			var counted countedSource
			request := anUpload()
			request.File = counted.source(nil, sized)
			upload := uploader(t, newUploadGateway(t, create)).PutBinary(context.Background(), request)
			reports := reported(t, upload)
			if _, err := waitFor(t, upload); err != nil {
				t.Fatal(err)
			}
			if len(reports) != 3 {
				t.Fatalf("the upload reported %+v, want started, 0 bytes and the resource made", reports)
			}
			if _, ok := reports[0].(api.UploadProgressStarted); !ok {
				t.Errorf("the upload began by reporting %+v", reports[0])
			}
			if sent, ok := reports[1].(api.UploadProgressProgress); !ok || sent.BytesUploaded != 0 {
				t.Errorf("the upload then reported %+v, want 0 bytes sent", reports[1])
			}
			if _, ok := reports[2].(api.UploadProgressFinished); !ok {
				t.Errorf("the upload ended by reporting %+v", reports[2])
			}
			counted.releasedAll(t, 1)
		})
	}
}

// slowSource gives a chunk of 1024 bytes at a time, pausing before each.
type slowSource struct{ left int }

func (s *slowSource) Read(buffer []byte) (int, error) {
	if s.left == 0 {
		return 0, io.EOF
	}
	time.Sleep(2 * time.Millisecond)
	n := min(len(buffer), 1024, s.left)
	s.left -= n
	return n, nil
}

// An upload abandoned while its body is being sent closes its source's
// opening.
func TestAnUploadAbandonedMidBodyClosesItsSource(t *testing.T) {
	for _, sized := range []bool{true, false} {
		t.Run(map[bool]string{true: "sized", false: "unsized"}[sized], func(t *testing.T) {
			const size = 4 << 20
			var counted countedSource
			request := anUpload()
			request.File = counted.source(nil, sized)
			opening := request.File.Open
			request.File.Open = func() (io.ReadCloser, error) {
				opened, err := opening()
				if err != nil {
					return nil, err
				}
				return struct {
					io.Reader
					io.Closer
				}{&slowSource{left: size}, opened}, nil
			}
			if sized {
				request.File.Length = new(int64(size))
			}
			ctx, abandon := context.WithCancel(context.Background())
			defer abandon()
			upload := uploader(t, newUploadGateway(t, create)).PutBinary(ctx, request)
			for progress := range upload.Progress() {
				if member, _ := progress.Member(); member != nil {
					if sent, ok := member.(api.UploadProgressProgress); ok && sent.BytesUploaded > 0 {
						abandon()
					}
				}
			}
			if _, err := waitFor(t, upload); !errors.Is(err, context.Canceled) {
				t.Errorf("the abandoned upload failed with %v, want its caller's cancellation", err)
			}
			counted.releasedAll(t, 1)
		})
	}
}

// unreleasable is an opening whose release fails with failure.
type unreleasable struct {
	io.Reader
	failure error
}

func (u unreleasable) Close() error { return u.failure }

// A release of a source that fails after the gateway made the resource
// changes nothing of the upload: it resolves with the resource, and the
// release's failure is reported on the failure stream, its cause kept.
func TestAReleaseThatFailsAfterTheResourceIsMadeIsReportedAndTheUploadResolves(t *testing.T) {
	gateway := newUploadGateway(t, create)
	transport := xynolog.NewHTTPTransport(xynolog.HTTPTransportConfig{BaseURL: gateway.URL, Token: xynolog.NewVariable("a-token"), HTTP: &http.Client{Transport: &http.Transport{}}, Timing: xynolog.DefaultTransportTiming()})
	t.Cleanup(transport.Close)
	reported := make(chan *xynolog.TransportError, 4)
	stop := transport.Failures(func(failure *xynolog.TransportError) { reported <- failure })
	defer stop()
	stuck := errors.New("the handle will not close")
	request := anUpload()
	request.File = api.ByteSource{Open: func() (io.ReadCloser, error) {
		return unreleasable{Reader: bytes.NewReader([]byte("made")), failure: stuck}, nil
	}, Length: new(int64(4))}
	created, err := waitFor(t, xynolog.NewHTTPContentTransport(transport).PutBinary(context.Background(), request))
	if err != nil || created.ResourceId.String() != "res-1" {
		t.Fatalf("the upload resolved with %+v, %v, want the resource made", created, err)
	}
	select {
	case failure := <-reported:
		if failure.Code != api.TransportErrorCodeError || !errors.Is(failure, stuck) {
			t.Errorf("the release's failure was reported as %v (%q), want the code %q with its cause", failure, failure.Code, api.TransportErrorCodeError)
		}
	case <-time.After(5 * time.Second):
		t.Fatal("the release's failure was never reported")
	}
}
