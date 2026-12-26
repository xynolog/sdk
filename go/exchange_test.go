package xynolog_test

import (
	"bufio"
	"bytes"
	"context"
	"errors"
	"io"
	"io/fs"
	"net"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"reflect"
	"slices"
	"strings"
	"sync"
	"sync/atomic"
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

// addsARepresentation is what an upload of one more file of res-1 asks.
const addsARepresentation = "POST /resources/res-1/representations"

// uploads is what each upload asks: of a resource, of one more file of res-1,
// of a message as the turn t-1 of c-1, and of a text a model is given.
var uploads = []string{"POST /resources", addsARepresentation, "PUT /conversations/c-1/turns/t-1", "POST /given-texts"}

// uploadGateway answers the uploads it is sent, each one of uploads, with its
// answers, in turn, and keeps what each one asked, its headers, body and
// stated length (-1 for none). An upload past its answers is
// one too many. One whose body did not arrive whole is counted as broken, and
// answered nothing.
type uploadGateway struct {
	*httptest.Server
	mu      sync.Mutex
	answers []func(http.ResponseWriter, *http.Request)
	asked   []string
	headers []http.Header
	bodies  [][]byte
	lengths []int64
	broken  int
}

func newUploadGateway(t *testing.T, answers ...func(http.ResponseWriter, *http.Request)) *uploadGateway {
	g := &uploadGateway{answers: answers}
	g.Server = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		asked := r.Method + " " + r.RequestURI
		if !slices.Contains(uploads, asked) {
			t.Errorf("%s is not an upload", asked)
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
		g.asked = append(g.asked, asked)
		g.headers = append(g.headers, r.Header)
		g.bodies = append(g.bodies, body)
		g.lengths = append(g.lengths, r.ContentLength)
		made := len(g.bodies)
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
	return g.stating("Idempotency-Key"), g.whole()
}

// stating is what each upload stated in its header name, in the order they
// arrived.
func (g *uploadGateway) stating(name string) []string {
	g.mu.Lock()
	defer g.mu.Unlock()
	var stated []string
	for _, header := range g.headers {
		stated = append(stated, header.Get(name))
	}
	return stated
}

// whole is each upload's body, in the order they arrived.
func (g *uploadGateway) whole() [][]byte {
	g.mu.Lock()
	defer g.mu.Unlock()
	return slices.Clone(g.bodies)
}

// begun is how many uploads arrived, whole or broken.
func (g *uploadGateway) begun() int {
	g.mu.Lock()
	defer g.mu.Unlock()
	return len(g.bodies) + g.broken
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
func (c *countedSource) source(content []byte, sized bool) api.ProducedBytes {
	source := api.ProducedBytes{Open: func() (io.ReadCloser, error) {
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

// create answers an upload with the resource it is, or the representation it
// added to one.
func create(w http.ResponseWriter, r *http.Request) {
	answer := `{"resourceId":"res-1"}`
	if r.Method+" "+r.RequestURI == addsARepresentation {
		answer = `{"representation":` + anAddedRepresentation + `}`
	}
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusAccepted)
	_, _ = w.Write([]byte(answer))
}

// anAddedRepresentation is what the gateway says a resource holds once a file
// is added to it.
const anAddedRepresentation = `{"mediaType":"application/vnd.apple.drawing","storageUri":"file://uploads/sketch.drawing","byteSize":8,"checksum":"19e95faba16b7003dff32e73267061023ba8ab9b97ade4e0c1664c063a5448ac","rel":"source"}`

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
	return uploaderTo(t, gateway.URL)
}

// uploaderTo is content over a transport to the gateway at url.
func uploaderTo(t *testing.T, url string) *xynolog.HTTPContentTransport {
	transport := xynolog.NewHTTPTransport(xynolog.HTTPTransportConfig{BaseURL: url, Token: xynolog.NewVariable("a-token"), HTTP: &http.Client{Transport: &http.Transport{}}, Timing: xynolog.DefaultTransportTiming()})
	t.Cleanup(transport.Close)
	return xynolog.NewHTTPContentTransport(transport)
}

func anUpload() api.PutBinaryRequest {
	return api.PutBinaryRequest{Name: "notes.txt", File: api.ByteSourceOf([]byte("hello")), Format: "text/plain", StorageUri: "file://notes.txt"}
}

// waitFor is what upload is answered, within ten seconds.
func waitFor[T any](t *testing.T, upload *xynolog.Upload[T]) (T, error) {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	return upload.Wait(ctx)
}

// reported is each member an upload reports, until it ends.
func reported[T any](t *testing.T, upload *xynolog.Upload[T]) []any {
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

// aMessage is an answer a run of a model made, its bytes given by file.
func aMessage(t *testing.T, file api.ByteSource) api.PutMessageRequest {
	t.Helper()
	return api.PutMessageRequest{Name: "In the hills", File: file, Format: "text/markdown", RunId: new(runIdOf(t, "run-1"))}
}

func turnIdOf(t *testing.T, text string) api.TurnId {
	t.Helper()
	id, err := api.ParseTurnId(text)
	if err != nil {
		t.Fatal(err)
	}
	return id
}

// eachUpload is each upload the SDK makes, of file: a resource's, that of one
// more file of res-1, a message's, and a given text's. One path sends them
// all, so what holds of one is held of the others. keyed is whether it carries
// an Idempotency-Key, and repeated whether it is sent again when the client
// cannot tell that it arrived. send is what the upload reported, and its
// failure.
var eachUpload = []struct {
	name            string
	keyed, repeated bool
	send            func(ctx context.Context, t *testing.T, content *xynolog.HTTPContentTransport, file api.ByteSource) ([]any, error)
}{
	{"a resource", true, true, func(ctx context.Context, t *testing.T, content *xynolog.HTTPContentTransport, file api.ByteSource) ([]any, error) {
		request := anUpload()
		request.File = file
		return settled(t, content.PutBinary(ctx, request))
	}},
	{"a representation", true, true, func(ctx context.Context, t *testing.T, content *xynolog.HTTPContentTransport, file api.ByteSource) ([]any, error) {
		return settled(t, content.PutRepresentation(ctx, resourceOf(t, "res-1"), api.PutRepresentationRequest{
			File: file, Format: "application/vnd.apple.drawing", Rel: api.AddedRepresentationRoleSource, StorageUri: "file://uploads/sketch.drawing",
		}))
	}},
	{"a message", false, true, func(ctx context.Context, t *testing.T, content *xynolog.HTTPContentTransport, file api.ByteSource) ([]any, error) {
		return settled(t, content.PutMessage(ctx, conversationIdOf(t, "c-1"), turnIdOf(t, "t-1"), aMessage(t, file)))
	}},
	{"a given text", false, false, func(ctx context.Context, t *testing.T, content *xynolog.HTTPContentTransport, file api.ByteSource) ([]any, error) {
		return settled(t, content.PutGivenText(ctx, api.PutGivenTextRequest{MadeAs: api.GivenTextKindInstructions, File: file}))
	}},
}

// settled is each member upload reports, until it ends, and its failure.
func settled[T any](t *testing.T, upload *xynolog.Upload[T]) ([]any, error) {
	t.Helper()
	reports := reported(t, upload)
	_, err := waitFor(t, upload)
	return reports, err
}

// countsForward fails t unless reports are an upload's of total bytes, whole:
// that it began, how much is sent, each saying more than the one before and
// the last all of it, and the resource it is of, res-1. Each states size, nil
// for none.
func countsForward(t *testing.T, reports []any, total int, size *int) {
	t.Helper()
	if len(reports) < 3 {
		t.Fatalf("the upload reported %+v, want that it began, how much is sent and that it finished", reports)
	}
	if started, ok := reports[0].(api.UploadProgressStarted); !ok || !reflect.DeepEqual(started.TotalBytes, size) {
		t.Errorf("the upload began by reporting %+v, want its size, %v", reports[0], optionalCount(size))
	}
	last := -1
	for _, report := range reports[1 : len(reports)-1] {
		sent, ok := report.(api.UploadProgressProgress)
		if !ok || !reflect.DeepEqual(sent.TotalBytes, size) || sent.BytesUploaded <= last {
			t.Fatalf("after %d bytes of %v sent, the upload reported %+v", last, optionalCount(size), report)
		}
		last = sent.BytesUploaded
	}
	if last != total {
		t.Errorf("the upload last reported %d bytes sent, of %d", last, total)
	}
	if finished, ok := reports[len(reports)-1].(api.UploadProgressFinished); !ok || finished.ResourceId.String() != "res-1" {
		t.Errorf("the upload ended by reporting %+v, want the resource it is of, res-1", reports[len(reports)-1])
	}
}

// optionalCount is count as a failure words it.
func optionalCount(count *int) any {
	if count == nil {
		return "none"
	}
	return *count
}

// An upload reports its size first, its source's length; then how much of
// its source is sent, of that one total, never less than it last said, and
// all of it at the end; then the resource made.
func TestAnUploadReportsItsSizeWhatIsSentAndTheResourceMade(t *testing.T) {
	gateway := newUploadGateway(t, create)
	content := bytes.Repeat([]byte("every byte "), 20000)
	request := anUpload()
	request.File = api.ByteSourceOf(content)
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

// An upload's form carries the address its content came from, and how it was
// learned, as JSON text in one field.
func TestAnUploadSendsItsOriginAsJSONText(t *testing.T) {
	gateway := newUploadGateway(t, create)
	request := anUpload()
	request.OriginatedFrom = &api.ResourceOrigin{Address: "https://example.org/pictures?name=every", Learned: api.OriginLearnedGiven}
	if _, err := waitFor(t, uploader(t, gateway).PutBinary(context.Background(), request)); err != nil {
		t.Fatal(err)
	}
	_, bodies := gateway.sent()
	field := "name=\"originatedFrom\"\r\n\r\n" + `{"address":"https://example.org/pictures?name=every","learned":"given"}` + "\r\n"
	if !bytes.Contains(bodies[0], []byte(field)) {
		t.Errorf("the upload's body is %q, want it to carry %q", bodies[0], field)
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

// sentTwice fails t unless the gateway was sent the upload twice, asking one
// thing with one body, and with one Idempotency-Key when it is keyed, or none
// when it is not.
func sentTwice(t *testing.T, gateway *uploadGateway, keyed bool) {
	t.Helper()
	keys, bodies := gateway.sent()
	if len(keys) != 2 || (keys[0] != "") != keyed || keys[1] != keys[0] {
		t.Fatalf("the attempts carried the Idempotency-Keys %q, want two attempts, with one key: %v", keys, keyed)
	}
	if gateway.asked[1] != gateway.asked[0] {
		t.Errorf("the attempts asked %q", gateway.asked)
	}
	if !bytes.Equal(bodies[1], bodies[0]) {
		t.Errorf("the attempts' bodies differ:\n%s\n%s", bodies[0], bodies[1])
	}
}

// A repeated upload answered 503, or whose connection closed before any
// answer, is sent once more, with the same key, or none, and the same bytes
// and fields, its source opened again, and resolves with what that attempt is
// answered. Nothing is reported on the failure stream, and what the upload
// reports of its bytes goes only forward.
func TestAnUploadUnansweredOrAnsweredUnavailableIsSentOnceMore(t *testing.T) {
	for _, upload := range eachUpload {
		if !upload.repeated {
			continue
		}
		for _, first := range []struct {
			name   string
			answer func(http.ResponseWriter, *http.Request)
		}{{"answered 503", refuse(http.StatusServiceUnavailable)}, {"unanswered", hangUp(t)}} {
			t.Run(upload.name+", "+first.name, func(t *testing.T) {
				gateway := newUploadGateway(t, first.answer, create)
				content, failures := listening(t, gateway.URL, nil)
				file := bytes.Repeat([]byte("sent twice "), 20000)
				var counted countedSource
				reports, err := upload.send(context.Background(), t, content, counted.source(file, true))
				if err != nil {
					t.Fatalf("the upload sent once more failed: %v", err)
				}
				countsForward(t, reports, len(file), new(len(file)))
				sentTwice(t, gateway, upload.keyed)
				counted.releasedAll(t, 2)
				if said := failures(); len(said) != 0 {
					t.Errorf("the failure stream said %v of an upload that was made", said)
				}
			})
		}
	}
}

// renewing gives renewed in place of each token refused.
type renewing struct{ renewed string }

func (r renewing) Refresh(context.Context, string) (string, bool) { return r.renewed, true }

// listening is content over a transport to the gateway at url, which renews
// its token with refresher, nil for one that cannot, and what the transport's
// failure stream has said.
func listening(t *testing.T, url string, refresher xynolog.TokenRefresher) (*xynolog.HTTPContentTransport, func() []*xynolog.TransportError) {
	t.Helper()
	transport := xynolog.NewHTTPTransport(xynolog.HTTPTransportConfig{BaseURL: url, Token: xynolog.NewVariable("a-token"), Refresher: refresher, HTTP: &http.Client{Transport: &http.Transport{}}, Timing: xynolog.DefaultTransportTiming()})
	t.Cleanup(transport.Close)
	var mu sync.Mutex
	var said []*xynolog.TransportError
	t.Cleanup(transport.Failures(func(failure *xynolog.TransportError) {
		mu.Lock()
		defer mu.Unlock()
		said = append(said, failure)
	}))
	return xynolog.NewHTTPContentTransport(transport), func() []*xynolog.TransportError {
		mu.Lock()
		defer mu.Unlock()
		return slices.Clone(said)
	}
}

// An upload whose credential is refused is sent again once, with the key it
// was first sent with, or none, and the renewed token, its source opened again, and
// what it reports of its bytes goes only forward. One refused again with the
// renewed token fails, reported once.
func TestAnUploadWhoseCredentialIsRefusedIsSentAgainWithTheRenewedOne(t *testing.T) {
	for _, upload := range eachUpload {
		t.Run(upload.name, func(t *testing.T) {
			gateway := newUploadGateway(t, refuse(http.StatusUnauthorized), create)
			content, failures := listening(t, gateway.URL, renewing{"renewed"})
			file := bytes.Repeat([]byte("renewed "), 20000)
			var counted countedSource
			reports, err := upload.send(context.Background(), t, content, counted.source(file, true))
			if err != nil {
				t.Fatalf("the upload sent with a renewed credential failed: %v", err)
			}
			countsForward(t, reports, len(file), new(len(file)))
			sentTwice(t, gateway, upload.keyed)
			if tokens := gateway.stating("Authorization"); !slices.Equal(tokens, []string{"Bearer a-token", "Bearer renewed"}) {
				t.Errorf("the attempts carried %q, want the token, then the renewed one", tokens)
			}
			counted.releasedAll(t, 2)
			if said := failures(); len(said) != 0 {
				t.Errorf("the failure stream said %v of an upload that was made", said)
			}
		})
		t.Run(upload.name+", refused again", func(t *testing.T) {
			gateway := newUploadGateway(t, refuse(http.StatusUnauthorized), refuse(http.StatusUnauthorized))
			content, failures := listening(t, gateway.URL, renewing{"renewed"})
			_, err := upload.send(context.Background(), t, content, api.ByteSourceOf([]byte("refused twice")))
			var refused *xynolog.TransportError
			if !errors.As(err, &refused) || refused.Code != api.TransportErrorCodeUnauthorized {
				t.Errorf("the upload failed with %v, want the code %q", err, api.TransportErrorCodeUnauthorized)
			}
			sentTwice(t, gateway, upload.keyed)
			if said := failures(); len(said) != 1 || said[0] != refused {
				t.Errorf("the failure stream said %v, want the upload's own failure, once", said)
			}
		})
	}
}

// A message's path names it, so it carries no key and is sent again all the
// same: after a status that promises recovery, and with a renewed credential,
// the same fields and bytes to the same turn, its source opened for each.
func TestAMessageCarriesNoKeyAndIsSentAgainToItsTurn(t *testing.T) {
	gateway := newUploadGateway(t, refuse(http.StatusServiceUnavailable), refuse(http.StatusUnauthorized), create)
	content, failures := listening(t, gateway.URL, renewing{"renewed"})
	answer := []byte("It begins in the hills.")
	var counted countedSource
	upload := content.PutMessage(context.Background(), conversationIdOf(t, "c-1"), turnIdOf(t, "t-1"), aMessage(t, counted.source(answer, true)))
	reports := reported(t, upload)
	made, err := waitFor(t, upload)
	if err != nil {
		t.Fatalf("the message sent a third time failed: %v", err)
	}
	if made.ResourceId.String() != "res-1" {
		t.Errorf("the message is %q", made.ResourceId)
	}
	countsForward(t, reports, len(answer), new(len(answer)))
	keys, bodies := gateway.sent()
	if want := []string{"", "", ""}; !slices.Equal(keys, want) {
		t.Fatalf("the message was sent with the Idempotency-Keys %q, want three sendings with none", keys)
	}
	if to := "PUT /conversations/c-1/turns/t-1"; !slices.Equal(gateway.asked, []string{to, to, to}) {
		t.Errorf("the message was sent as %q", gateway.asked)
	}
	if !bytes.Contains(bodies[0], answer) || !bytes.Equal(bodies[1], bodies[0]) || !bytes.Equal(bodies[2], bodies[0]) {
		t.Errorf("the message was sent as\n%s\n%s\n%s", bodies[0], bodies[1], bodies[2])
	}
	if tokens := gateway.stating("Authorization"); !slices.Equal(tokens, []string{"Bearer a-token", "Bearer a-token", "Bearer renewed"}) {
		t.Errorf("the message was sent with %q", tokens)
	}
	counted.releasedAll(t, 3)
	if said := failures(); len(said) != 0 {
		t.Errorf("the failure stream said %v of a message that was made", said)
	}
}

// A text a model is given is neither keyed nor put, so the client does not
// send it again when it cannot tell whether it arrived. A refused credential
// says it did not (TestAnUploadWhoseCredentialIsRefusedIsSentAgainWithTheRenewedOne).
func TestAGivenTextIsNotSentAgainWhenItMayHaveArrived(t *testing.T) {
	for _, c := range []struct {
		name   string
		answer func(http.ResponseWriter, *http.Request)
		status int
	}{{"answered 503", refuse(http.StatusServiceUnavailable), http.StatusServiceUnavailable}, {"unanswered", hangUp(t), 0}} {
		t.Run(c.name, func(t *testing.T) {
			gateway := newUploadGateway(t, c.answer)
			content, failures := listening(t, gateway.URL, nil)
			var counted countedSource
			_, err := waitFor(t, content.PutGivenText(context.Background(), api.PutGivenTextRequest{MadeAs: api.GivenTextKindInstructions, File: counted.source([]byte("Answer in one sentence."), true)}))
			var failed *xynolog.TransportError
			if !errors.As(err, &failed) || failed.Code != api.TransportErrorCodeUnavailable {
				t.Fatalf("the given text failed with %v, want the code %q", err, api.TransportErrorCodeUnavailable)
			}
			if status, answered := failed.Status(); status != c.status || answered != (c.status != 0) {
				t.Errorf("the failure's status is %d (%v), want %d", status, answered, c.status)
			}
			if keys, _ := gateway.sent(); !slices.Equal(keys, []string{""}) {
				t.Errorf("the given text was sent with the Idempotency-Keys %q, want one sending with none", keys)
			}
			counted.releasedAll(t, 1)
			if said := failures(); len(said) != 1 || said[0] != failed {
				t.Errorf("the failure stream said %v, want the upload's own failure, once", said)
			}
		})
	}
}

// An upload refused 400 or 422 would be refused again, so it is not sent
// again, and fails under the code its status has.
func TestARefusedUploadIsNotSentAgain(t *testing.T) {
	for _, upload := range eachUpload {
		for _, refusal := range []struct {
			status int
			code   api.TransportErrorCode
		}{
			{http.StatusBadRequest, api.TransportErrorCodeBadRequest},
			{http.StatusUnprocessableEntity, api.TransportErrorCodeUnprocessable},
		} {
			t.Run(upload.name+", "+http.StatusText(refusal.status), func(t *testing.T) {
				gateway := newUploadGateway(t, refuse(refusal.status))
				_, err := upload.send(context.Background(), t, uploader(t, gateway), api.ByteSourceOf([]byte("refused")))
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
}

// An upload its caller abandons while the gateway holds it is not sent
// again, though its connection closed unanswered.
func TestAnAbandonedUploadIsNotSentAgain(t *testing.T) {
	for _, upload := range eachUpload {
		t.Run(upload.name, func(t *testing.T) {
			arrived := make(chan struct{}, 1)
			gateway := newUploadGateway(t, hold(arrived))
			content, failures := listening(t, gateway.URL, nil)
			ctx, abandon := context.WithTimeout(context.Background(), 10*time.Second)
			defer abandon()
			go func() {
				<-arrived
				abandon()
			}()
			var counted countedSource
			if _, err := upload.send(ctx, t, content, counted.source([]byte("abandoned"), true)); !errors.Is(err, context.Canceled) {
				t.Errorf("the abandoned upload failed with %v, want its caller's cancellation", err)
			}
			if keys, _ := gateway.sent(); len(keys) != 1 {
				t.Errorf("the abandoned upload was sent %d times, want once", len(keys))
			}
			counted.releasedAll(t, 1)
			if said := failures(); len(said) != 0 {
				t.Errorf("the failure stream said %v of an upload its caller abandoned", said)
			}
		})
	}
}

// An upload is sent once more at most. Answered 503, then closed unanswered
// on the connection the first attempt left open, it fails as unanswered after
// two attempts.
func TestAnUploadIsSentOnceMoreAtMost(t *testing.T) {
	gateway := newUploadGateway(t, refuse(http.StatusServiceUnavailable), hangUp(t))
	_, err := waitFor(t, uploader(t, gateway).PutBinary(context.Background(), anUpload()))
	var unanswered *xynolog.TransportError
	if !errors.As(err, &unanswered) || unanswered.Code != api.TransportErrorCodeUnavailable {
		t.Errorf("the upload failed with %v, want it unavailable", err)
	}
	sentTwice(t, gateway, true)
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
	sentTwice(t, gateway, true)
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
			source := counted.source(nil, sized)
			read := source.Open
			source.Open = func() (io.ReadCloser, error) {
				opened, err := read()
				if err != nil {
					return nil, err
				}
				return struct {
					io.Reader
					io.Closer
				}{failingSource{given: bytes.NewReader(bytes.Repeat([]byte("x"), 100000)), failure: gone}, opened}, nil
			}
			source.Length = map[bool]*int64{true: new(int64(200000)), false: nil}[sized]
			request.File = source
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
			source := counted.source(bytes.Repeat([]byte("y"), c.gives), true)
			source.Length = new(c.states)
			request.File = source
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
	request.File = api.ProducedBytes{Open: func() (io.ReadCloser, error) { return nil, gone }}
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
			source := counted.source(nil, sized)
			opening := source.Open
			source.Open = func() (io.ReadCloser, error) {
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
				source.Length = new(int64(size))
			}
			request.File = source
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
	request.File = api.ProducedBytes{Open: func() (io.ReadCloser, error) {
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

// heldFile is content in a file of t's own, opened for reading with its
// offset at offset and closed when t ends, and the file's path.
func heldFile(t *testing.T, content []byte, offset int64) (*os.File, string) {
	t.Helper()
	path := filepath.Join(t.TempDir(), "held")
	if err := os.WriteFile(path, content, 0o600); err != nil {
		t.Fatal(err)
	}
	file, err := os.Open(path)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = file.Close() })
	if _, err := file.Seek(offset, io.SeekStart); err != nil {
		t.Fatal(err)
	}
	return file, path
}

// leftAsItWas fails t unless the caller's file is still open, its offset
// still at.
func leftAsItWas(t *testing.T, file *os.File, at int64) {
	t.Helper()
	if _, err := file.Stat(); err != nil {
		t.Fatalf("the caller's file is no longer open: %v", err)
	}
	if now, err := file.Seek(0, io.SeekCurrent); err != nil || now != at {
		t.Errorf("the caller's file is at offset %d (%v), want %d, where its caller left it", now, err, at)
	}
}

// stallAfter is how much of an upload a stallingGateway takes before it
// stalls: far less than a large held file, and the buffers between it and
// the SDK, hold.
const stallAfter = 1 << 20

// largeHeld is more bytes than a stallingGateway and the buffers before it
// take before the SDK has to wait to send more.
func largeHeld() []byte { return bytes.Repeat([]byte("0123456789abcdef"), 2<<20) }

// stallingGateway takes the first stallAfter bytes of an upload, says on
// reading that it has, then does what its then does. It counts the uploads
// that arrive.
type stallingGateway struct {
	*httptest.Server
	reading chan struct{}
	arrived atomic.Int32
}

func newStallingGateway(t *testing.T, then func(http.ResponseWriter, *http.Request)) *stallingGateway {
	g := &stallingGateway{reading: make(chan struct{}, 1)}
	g.Server = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		g.arrived.Add(1)
		if _, err := io.ReadFull(r.Body, make([]byte, stallAfter)); err != nil {
			return
		}
		select {
		case g.reading <- struct{}{}:
		default:
		}
		then(w, r)
	}))
	t.Cleanup(g.Close)
	return g
}

// stalled waits until the gateway has taken the first of an upload.
func (g *stallingGateway) stalled(t *testing.T) {
	t.Helper()
	select {
	case <-g.reading:
	case <-time.After(10 * time.Second):
		t.Fatal("the upload never arrived")
	}
}

// A held file is sent whole, from its first byte wherever its caller left
// its offset, with its size as the length the upload states and reports.
// Sent once more, it is read again from its first byte.
func TestAHeldFileIsSentWholeWithItsSizeAndReadAgainWhenSentOnceMore(t *testing.T) {
	gateway := newUploadGateway(t, hangUp(t), create)
	content := bytes.Repeat([]byte("held whole "), 20000)
	file, _ := heldFile(t, content, 7)
	request := anUpload()
	request.File = api.HeldBytes{File: file}
	upload := uploader(t, gateway).PutBinary(context.Background(), request)
	reports := reported(t, upload)
	if _, err := waitFor(t, upload); err != nil {
		t.Fatalf("the held file's upload failed: %v", err)
	}
	sentTwice(t, gateway, true)
	_, bodies := gateway.sent()
	for i, body := range bodies {
		if !bytes.Contains(body, content) {
			t.Errorf("sending %d does not carry every byte of the file, from its first", i+1)
		}
	}
	for i, length := range gateway.stated() {
		if length == -1 {
			t.Errorf("sending %d stated no length, though the file has a size", i+1)
		}
	}
	total := len(content)
	if started, ok := reports[0].(api.UploadProgressStarted); !ok || started.TotalBytes == nil || *started.TotalBytes != total {
		t.Errorf("the upload began by reporting %+v, want the file's size, %d", reports[0], total)
	}
	if sent, ok := reports[len(reports)-2].(api.UploadProgressProgress); !ok || sent.BytesUploaded != total || sent.TotalBytes == nil || *sent.TotalBytes != total {
		t.Errorf("the upload last reported %+v, want all %d bytes of the file sent", reports[len(reports)-2], total)
	}
	leftAsItWas(t, file, 7)
}

// A held file whose size or bytes cannot be read ends the upload under the
// code error, not retried: one already closed cannot be sized, its own error
// the cause, and a directory is no regular file, so each begins stating no
// size and is never sent; one opened only for writing is sized, then cannot
// be read, its own error the cause.
func TestAHeldFileThatCannotBeReadEndsTheUploadUnretried(t *testing.T) {
	for _, c := range []struct {
		name   string
		held   func(t *testing.T) *os.File
		caused func(failed *xynolog.TransportError) bool
	}{
		{"closed", func(t *testing.T) *os.File {
			file, _ := heldFile(t, []byte("closed"), 0)
			if err := file.Close(); err != nil {
				t.Fatal(err)
			}
			return file
		}, func(failed *xynolog.TransportError) bool { return errors.Is(failed, os.ErrClosed) }},
		{"a directory", func(t *testing.T) *os.File {
			directory, err := os.Open(t.TempDir())
			if err != nil {
				t.Fatal(err)
			}
			t.Cleanup(func() { _ = directory.Close() })
			return directory
		}, func(failed *xynolog.TransportError) bool {
			return strings.HasSuffix(failed.Message, "its source failed: it is not a regular file") && errors.Unwrap(failed) == nil
		}},
	} {
		t.Run(c.name, func(t *testing.T) {
			gateway := newUploadGateway(t)
			request := anUpload()
			request.File = api.HeldBytes{File: c.held(t)}
			upload := uploader(t, gateway).PutBinary(context.Background(), request)
			reports := reported(t, upload)
			_, err := waitFor(t, upload)
			if failed := failedOnce(t, gateway, nil, err); !c.caused(failed) {
				t.Errorf("the failure %v is not the file's own", failed)
			}
			if len(reports) != 1 {
				t.Fatalf("the upload reported %+v, want that it began, and no more", reports)
			}
			if started, ok := reports[0].(api.UploadProgressStarted); !ok || started.TotalBytes != nil {
				t.Errorf("the upload began by reporting %+v, want no size", reports[0])
			}
			if begun := gateway.begun(); begun != 0 {
				t.Errorf("the upload was begun %d times, want never", begun)
			}
		})
	}
	t.Run("write-only", func(t *testing.T) {
		gateway := newUploadGateway(t)
		_, path := heldFile(t, []byte("written, never read"), 0)
		file, err := os.OpenFile(path, os.O_WRONLY, 0)
		if err != nil {
			t.Fatal(err)
		}
		t.Cleanup(func() { _ = file.Close() })
		if _, err := file.Seek(3, io.SeekStart); err != nil {
			t.Fatal(err)
		}
		request := anUpload()
		request.File = api.HeldBytes{File: file}
		_, err = waitFor(t, uploader(t, gateway).PutBinary(context.Background(), request))
		var unread *fs.PathError
		if failed := failedOnce(t, gateway, nil, err); !errors.As(failed, &unread) {
			t.Errorf("the failure %v does not carry the file's own error", failed)
		}
		leftAsItWas(t, file, 3)
	})
}

// A held file whose size changes while it is sent gives other than the size
// the upload states, and ends the upload under the code error, not retried.
func TestAHeldFileWhoseSizeChangesWhileItIsSentFailsAsALengthMismatch(t *testing.T) {
	for _, c := range []struct {
		name   string
		change func(path string) error
	}{
		{"grows", func(path string) error {
			file, err := os.OpenFile(path, os.O_WRONLY|os.O_APPEND, 0)
			if err != nil {
				return err
			}
			defer file.Close()
			_, err = file.Write([]byte("more"))
			return err
		}},
		{"shrinks", func(path string) error { return os.Truncate(path, stallAfter) }},
	} {
		t.Run(c.name, func(t *testing.T) {
			changed := make(chan struct{})
			gateway := newStallingGateway(t, func(w http.ResponseWriter, r *http.Request) {
				select {
				case <-changed:
				case <-r.Context().Done():
					return
				}
				_, _ = io.Copy(io.Discard, r.Body)
				create(w, r)
			})
			file, path := heldFile(t, largeHeld(), 7)
			request := anUpload()
			request.File = api.HeldBytes{File: file}
			upload := uploaderTo(t, gateway.URL).PutBinary(context.Background(), request)
			gateway.stalled(t)
			if err := c.change(path); err != nil {
				t.Fatal(err)
			}
			close(changed)
			_, err := waitFor(t, upload)
			var failed *xynolog.TransportError
			if !errors.As(err, &failed) || failed.Code != api.TransportErrorCodeError || !strings.Contains(failed.Message, "bytes it states") {
				t.Fatalf("the upload failed with %v, want the code %q, its source broke its length", err, api.TransportErrorCodeError)
			}
			if arrived := gateway.arrived.Load(); arrived != 1 {
				t.Errorf("the upload arrived %d times, want once: a source that fails is not retried", arrived)
			}
			leftAsItWas(t, file, 7)
		})
	}
}

// A held file whose size differs, as a sending opens it, from its size as
// the upload began gives other than the length the upload states: the upload
// ends under the code error, reported on the failure stream, and is not sent
// with the new size. One upload has one length: every total it reports is
// the file's size as it began.
func TestAHeldFileThatChangesSizeBeforeItIsSentOnceMoreEndsTheUpload(t *testing.T) {
	content := []byte("sent once")
	file, path := heldFile(t, content, 2)
	grow := func(w http.ResponseWriter, r *http.Request) {
		appended, err := os.OpenFile(path, os.O_WRONLY|os.O_APPEND, 0)
		if err != nil {
			t.Errorf("the file cannot be grown: %v", err)
		} else {
			_, _ = appended.Write([]byte(", then grown"))
			_ = appended.Close()
		}
		hangUp(t)(w, r)
	}
	gateway := newUploadGateway(t, grow)
	transport := xynolog.NewHTTPTransport(xynolog.HTTPTransportConfig{BaseURL: gateway.URL, Token: xynolog.NewVariable("a-token"), HTTP: &http.Client{Transport: &http.Transport{}}, Timing: xynolog.DefaultTransportTiming()})
	t.Cleanup(transport.Close)
	streamed := make(chan *xynolog.TransportError, 4)
	stop := transport.Failures(func(failure *xynolog.TransportError) { streamed <- failure })
	defer stop()
	request := anUpload()
	request.File = api.HeldBytes{File: file}
	upload := xynolog.NewHTTPContentTransport(transport).PutBinary(context.Background(), request)
	reports := reported(t, upload)
	_, err := waitFor(t, upload)
	failed := failedOnce(t, gateway, nil, err)
	if !strings.Contains(failed.Message, "bytes, not the") {
		t.Errorf("the upload failed with %q, want its source's size other than it states", failed.Message)
	}
	if arrived, _ := gateway.sent(); len(arrived) != 1 {
		t.Errorf("the upload arrived whole %d times, want once: the resized file is not sent again", len(arrived))
	}
	select {
	case failure := <-streamed:
		if failure.Code != failed.Code || failure.Message != failed.Message {
			t.Errorf("the failure stream said %v, want the upload's own failure, %v", failure, failed)
		}
	case <-time.After(5 * time.Second):
		t.Fatal("the upload's failure was never reported on the failure stream")
	}
	total := len(content)
	if len(reports) == 0 {
		t.Fatal("the upload reported nothing, want its size first")
	}
	if started, ok := reports[0].(api.UploadProgressStarted); !ok || started.TotalBytes == nil || *started.TotalBytes != total {
		t.Errorf("the upload began by reporting %+v, want the file's size as it began, %d", reports[0], total)
	}
	for _, report := range reports[1:] {
		sent, ok := report.(api.UploadProgressProgress)
		if !ok || sent.TotalBytes == nil || *sent.TotalBytes != total {
			t.Errorf("the upload reported %+v, want only how much of the file's first size, %d, is sent", report, total)
		}
	}
	leftAsItWas(t, file, 2)
}

// The SDK never closes a held file nor moves its offset: its caller's file
// is open, where its caller left it, after an upload that is made, refused,
// or abandoned while its body is sent.
func TestACallersHeldFileIsLeftOpenWhereItWas(t *testing.T) {
	for _, c := range []struct {
		name   string
		answer func(http.ResponseWriter, *http.Request)
		made   bool
	}{{"made", create, true}, {"refused", refuse(http.StatusBadRequest), false}} {
		t.Run(c.name, func(t *testing.T) {
			file, _ := heldFile(t, []byte("left where it was"), 5)
			request := anUpload()
			request.File = api.HeldBytes{File: file}
			if _, err := waitFor(t, uploader(t, newUploadGateway(t, c.answer)).PutBinary(context.Background(), request)); (err == nil) != c.made {
				t.Fatalf("the upload ended with %v", err)
			}
			leftAsItWas(t, file, 5)
		})
	}
	t.Run("abandoned mid-body", func(t *testing.T) {
		// A handler that has not read its whole body is never told its
		// connection closed: it reads the rest once the upload is abandoned,
		// and so finds the connection gone.
		abandoned := make(chan struct{})
		gateway := newStallingGateway(t, func(_ http.ResponseWriter, r *http.Request) {
			<-abandoned
			_, _ = io.Copy(io.Discard, r.Body)
		})
		file, _ := heldFile(t, largeHeld(), 5)
		request := anUpload()
		request.File = api.HeldBytes{File: file}
		ctx, abandon := context.WithCancel(context.Background())
		defer abandon()
		upload := uploaderTo(t, gateway.URL).PutBinary(ctx, request)
		gateway.stalled(t)
		abandon()
		_, err := waitFor(t, upload)
		close(abandoned)
		if !errors.Is(err, context.Canceled) {
			t.Errorf("the abandoned upload failed with %v, want its caller's cancellation", err)
		}
		leftAsItWas(t, file, 5)
	})
}

// An upload whose source is no source of either kind, or a held one with no
// file, ends under the code error, unsent.
func TestAnUploadOfNoSourceEndsUnsent(t *testing.T) {
	for _, c := range []struct {
		name   string
		source api.ByteSource
	}{{"none", nil}, {"held, no file", api.HeldBytes{}}, {"a pointer to held bytes", &api.HeldBytes{}}} {
		t.Run(c.name, func(t *testing.T) {
			gateway := newUploadGateway(t)
			request := anUpload()
			request.File = c.source
			_, err := waitFor(t, uploader(t, gateway).PutBinary(context.Background(), request))
			failedOnce(t, gateway, nil, err)
			if begun := gateway.begun(); begun != 0 {
				t.Errorf("the upload was begun %d times, want never", begun)
			}
		})
	}
}

// stalledFile is more bytes than a connection's buffers usually take while its
// gateway reads none of them, so a sending is reading its source as it stalls.
const stalledFile = 32 << 20

// stalledConnection is a gateway on a bare TCP listener that reads an
// upload's head and the first 64 KiB of its body, says so on began, then
// reads nothing more and answers nothing until t ends: the body it holds
// back stays where the client is writing it.
func stalledConnection(t *testing.T) (url string, began <-chan struct{}) {
	t.Helper()
	listener, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	ended := make(chan struct{})
	reading := make(chan struct{}, 1)
	go func() {
		connection, err := listener.Accept()
		if err != nil {
			return
		}
		defer connection.Close()
		// A receive buffer the kernel cannot grow, so the socket cannot take
		// the whole body while the gateway reads none of it.
		if err := connection.(*net.TCPConn).SetReadBuffer(64 << 10); err != nil {
			return
		}
		read := bufio.NewReader(connection)
		for {
			line, err := read.ReadString('\n')
			if err != nil {
				return
			}
			if line == "\r\n" {
				break
			}
		}
		if _, err := io.ReadFull(read, make([]byte, 64<<10)); err != nil {
			return
		}
		reading <- struct{}{}
		<-ended
	}()
	t.Cleanup(func() {
		close(ended)
		_ = listener.Close()
	})
	return "http://" + listener.Addr().String(), reading
}

// An upload cancelled while its connection is stalled mid-body, the gateway
// reading no more of it, releases its source's opening while the gateway
// still holds the connection.
func TestAnUploadCancelledWhileItsConnectionIsStalledReleasesItsOpening(t *testing.T) {
	url, began := stalledConnection(t)
	var counted countedSource
	request := anUpload()
	request.File = counted.source(make([]byte, stalledFile), true)
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	upload := uploaderTo(t, url).PutBinary(ctx, request)
	select {
	case <-began:
	case <-time.After(10 * time.Second):
		t.Fatal("the upload never arrived")
	}
	// Stalled, the sending holds its opening.
	counted.mu.Lock()
	opened, closed := counted.opened, counted.closed
	counted.mu.Unlock()
	if opened != 1 || closed != 0 {
		t.Fatalf("the stalled upload's source was opened %d times and closed %d times, want once and never", opened, closed)
	}
	cancel()
	if _, err := waitFor(t, upload); !errors.Is(err, context.Canceled) {
		t.Errorf("the cancelled upload failed with %v, want its caller's cancellation", err)
	}
	counted.releasedAll(t, 1)
}

// net/http sends a request again by itself when a connection it reused closes
// before any answer, if it may: a GET, or a request that carries an
// Idempotency-Key and can make its body again. The SDK's own resends are the
// only ones (TRANSPORT-CONTRACT § Failures). Over a connection a first answer
// left open, a read the gateway never answers reaches it twice, an emit as
// many times as its budget allows, an upload or a message twice, and a given
// text once.
func TestARequestTheGatewayNeverAnswersReachesItOnlyAsOftenAsTheSDKSendsIt(t *testing.T) {
	timing := xynolog.DefaultTransportTiming()
	timing.EmitRetry = api.RetryBudget{Attempts: 2, InitialDelayMs: 1, MaxDelayMs: 1}
	for _, row := range []struct {
		why  string
		sent string
		make func(context.Context, *xynolog.HTTPTransport) error
		want int
	}{
		{"a read", "GET /resources/r1/annotations", func(ctx context.Context, transport *xynolog.HTTPTransport) error {
			resource, err := api.ParseResourceId("r1")
			if err != nil {
				return err
			}
			_, err = xynolog.NewHTTPContentTransport(transport).GetAnnotations(ctx, resource)
			return err
		}, 2},
		{"an emit", "POST /bus/emit", func(ctx context.Context, transport *xynolog.HTTPTransport) error {
			_, _, err := transport.Emit(ctx, "beckon:focus", map[string]any{}, api.Envelope{})
			return err
		}, timing.EmitRetry.Attempts},
		{"an upload", "POST /resources", func(ctx context.Context, transport *xynolog.HTTPTransport) error {
			_, err := xynolog.NewHTTPContentTransport(transport).PutBinary(ctx, anUpload()).Wait(ctx)
			return err
		}, 2},
		{"a message", "PUT /conversations/c-1/turns/t-1", func(ctx context.Context, transport *xynolog.HTTPTransport) error {
			_, err := xynolog.NewHTTPContentTransport(transport).PutMessage(ctx, conversationIdOf(t, "c-1"), turnIdOf(t, "t-1"), aMessage(t, api.ByteSourceOf([]byte("It begins in the hills.")))).Wait(ctx)
			return err
		}, 2},
		{"a given text", "POST /given-texts", func(ctx context.Context, transport *xynolog.HTTPTransport) error {
			_, err := xynolog.NewHTTPContentTransport(transport).PutGivenText(ctx, api.PutGivenTextRequest{MadeAs: api.GivenTextKindInstructions, File: api.ByteSourceOf([]byte("Answer in one sentence."))}).Wait(ctx)
			return err
		}, 1},
	} {
		t.Run(row.why, func(t *testing.T) {
			var mu sync.Mutex
			sent := map[string]int{}
			gateway := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
				if r.URL.Path == "/warm" {
					w.WriteHeader(http.StatusOK)
					return
				}
				_, _ = io.Copy(io.Discard, r.Body)
				mu.Lock()
				sent[r.Method+" "+r.URL.Path]++
				mu.Unlock()
				hangUp(t)(w, r)
			}))
			defer gateway.Close()
			client := &http.Client{Transport: &http.Transport{}}
			warm, err := client.Get(gateway.URL + "/warm")
			if err != nil {
				t.Fatal(err)
			}
			_, _ = io.Copy(io.Discard, warm.Body)
			_ = warm.Body.Close()
			transport := xynolog.NewHTTPTransport(xynolog.HTTPTransportConfig{BaseURL: gateway.URL, Token: xynolog.NewVariable(""), HTTP: client, Timing: timing})
			defer transport.Close()
			ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
			defer cancel()
			if err := row.make(ctx, transport); err == nil {
				t.Fatal("a request the gateway never answered succeeded")
			}
			mu.Lock()
			defer mu.Unlock()
			if sent[row.sent] != row.want {
				t.Errorf("the gateway was sent %v, want %s %d times", sent, row.sent, row.want)
			}
		})
	}
}
