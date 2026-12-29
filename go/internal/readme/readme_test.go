package readme_test

// The README's programs: each Go block go/README.md shows is one
// file of this package, word for word below its package clause, and each is
// run here. What takes a client runs over xynologtest's doubles; what needs a
// gateway or an issuer runs against a stand-in one, on this machine.

import (
	"context"
	"crypto/rand"
	"crypto/rsa"
	"crypto/x509"
	"encoding/base64"
	"encoding/json"
	"encoding/pem"
	"errors"
	"fmt"
	"net/http"
	"net/http/httptest"
	"net/url"
	"os"
	"path/filepath"
	"reflect"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"sync"
	"testing"
	"testing/synctest"
	"time"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/readme"
	"github.com/xynolog/sdk/go/state"
	"github.com/xynolog/sdk/go/xynologtest"
)

// goBlock is a Go block of a Markdown text: what is between its fences.
var goBlock = regexp.MustCompile("(?ms)^```go\n(.*?)^```$")

func TestEachGoBlockOfTheREADMEIsAProgramOfThisPackageWordForWord(t *testing.T) {
	shown, err := os.ReadFile("../../README.md")
	if err != nil {
		t.Fatal(err)
	}
	files, err := filepath.Glob("*.go")
	if err != nil {
		t.Fatal(err)
	}
	programs := map[string]string{}
	for _, file := range files {
		if strings.HasSuffix(file, "_test.go") || file == "doc.go" {
			continue
		}
		text, err := os.ReadFile(file)
		if err != nil {
			t.Fatal(err)
		}
		program, ok := strings.CutPrefix(string(text), "package readme\n\n")
		if !ok {
			t.Errorf("%s does not begin with its package clause and a blank line", file)
			continue
		}
		programs[file] = program
	}
	blocks := goBlock.FindAllStringSubmatch(string(shown), -1)
	if len(blocks) == 0 {
		t.Fatal("the README shows no Go block")
	}
	seen := map[string]bool{}
	for _, block := range blocks {
		file := ""
		for name, program := range programs {
			if program == block[1] {
				file = name
			}
		}
		if file == "" {
			first, _, _ := strings.Cut(strings.TrimPrefix(block[1], "import ("), "\n\n")
			t.Errorf("a Go block of the README is no program of go/internal/readme, word for word: the one whose imports are %s", strings.TrimSpace(first))
			continue
		}
		if seen[file] {
			t.Errorf("the README shows %s twice", file)
		}
		seen[file] = true
	}
	for name := range programs {
		if !seen[name] {
			t.Errorf("%s is a program the README does not show", name)
		}
	}
}

// ── Stand-ins ───────────────────────────────────────────────────────────

// signedToken is a JWT an issuer signed for alice, which expires in an hour,
// n telling one from another.
func signedToken(n int) string {
	claims, err := json.Marshal(map[string]any{"iss": "https://kb.example/realms/xynolog", "email": "alice@example.org", "exp": time.Now().Add(time.Hour).Unix(), "n": n})
	if err != nil {
		panic(err)
	}
	return "eyJhbGciOiJub25lIn0." + base64.RawURLEncoding.EncodeToString(claims) + ".c2lnbmF0dXJl"
}

func writeJSON(w http.ResponseWriter, status int, body string) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_, _ = w.Write([]byte(body))
}

const (
	alice       = `{"did":"did:web:kb.example:users:alice","domain":"kb.example","email":"alice@example.org","name":"Alice","image":null}`
	statusOK    = `{"status":"ok","version":"0.7.0","message":"Xynolog is running","features":{"collaboration":"enabled","semanticContent":"enabled"}}`
	aResource   = `{"@context":"https://schema.org","@id":"res-1","name":"A page of notes","representations":[]}`
	markAddedOn = `{"id":"e-1","type":"mark:added","userId":"did:web:kb.example:users:alice","version":1,"timestamp":"2026-10-26T00:00:00.000Z","payload":{},"metadata":{"sequenceNumber":1}}`
)

// newIssuer is an issuer that grants a service account whose secret is
// s3cret a token, at <origin>/realms/xynolog.
func newIssuer(t *testing.T) *httptest.Server {
	t.Helper()
	var issuer *httptest.Server
	issuer = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch r.URL.Path {
		case "/realms/xynolog/.well-known/openid-configuration":
			writeJSON(w, http.StatusOK, fmt.Sprintf(`{"token_endpoint":%q}`, issuer.URL+"/realms/xynolog/token"))
		case "/realms/xynolog/token":
			if r.FormValue("grant_type") != "client_credentials" || r.FormValue("client_secret") != "s3cret" {
				writeJSON(w, http.StatusUnauthorized, `{"error":"invalid_client"}`)
				return
			}
			writeJSON(w, http.StatusOK, fmt.Sprintf(`{"access_token":%q,"expires_in":3600}`, signedToken(1)))
		default:
			http.NotFound(w, r)
		}
	}))
	t.Cleanup(issuer.Close)
	return issuer
}

// gateway is a stand-in gateway: it says who a token is and how it is, holds streams, answers a resource's request on the
// newest one, and gives a stream that holds res-1's scope an annotation
// added to it.
type gateway struct {
	*httptest.Server
	mu      sync.Mutex
	streams []chan string
}

func newGateway(t *testing.T) *gateway {
	t.Helper()
	g := &gateway{}
	g.Server = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch r.URL.Path {
		case "/api/users/me":
			writeJSON(w, http.StatusOK, alice)
		case "/api/status":
			writeJSON(w, http.StatusOK, statusOK)
		case "/bus/subscribe":
			g.stream(w, r)
		case "/bus/emit":
			var emitted api.BusEmitRequest
			if err := json.NewDecoder(r.Body).Decode(&emitted); err != nil {
				writeJSON(w, http.StatusBadRequest, `{"error":"not an emit"}`)
				return
			}
			if emitted.Channel == string(bus.BrowseResourceRequested.Request().Channel()) && emitted.CorrelationId != nil {
				g.send("", fmt.Sprintf(`{"channel":%q,"correlationId":%q,"payload":{"response":{"resource":%s,"lastSequence":1}}}`,
					bus.BrowseResourceRequested.Result().Channel(), *emitted.CorrelationId, aResource))
			}
			writeJSON(w, http.StatusAccepted, `{"subscribers":1}`)
		default:
			http.NotFound(w, r)
		}
	}))
	t.Cleanup(g.Close)
	return g
}

func (g *gateway) stream(w http.ResponseWriter, r *http.Request) {
	var subscription api.BusSubscribeRequest
	if err := json.NewDecoder(r.Body).Decode(&subscription); err != nil {
		writeJSON(w, http.StatusBadRequest, `{"error":"not a subscription"}`)
		return
	}
	sent := make(chan string, 8)
	g.mu.Lock()
	g.streams = append(g.streams, sent)
	g.mu.Unlock()
	w.Header().Set("Content-Type", "text/event-stream")
	w.WriteHeader(http.StatusOK)
	w.(http.Flusher).Flush()
	if subscription.Scoped != nil {
		for _, scoped := range *subscription.Scoped {
			if scoped.Scope.String() == "res-1" {
				sent <- event("p-res-1-1", fmt.Sprintf(`{"channel":"mark:added","scope":"res-1","payload":%s}`, markAddedOn))
			}
		}
	}
	for {
		select {
		case <-r.Context().Done():
			return
		case data := <-sent:
			_, _ = fmt.Fprint(w, data)
			w.(http.Flusher).Flush()
		}
	}
}

// event is a bus event of the stream, with id when it is not "".
func event(id, data string) string {
	if id == "" {
		return fmt.Sprintf("event: bus-event\ndata: %s\n\n", data)
	}
	return fmt.Sprintf("event: bus-event\nid: %s\ndata: %s\n\n", id, data)
}

// send gives the newest stream a frame.
func (g *gateway) send(id, data string) {
	g.mu.Lock()
	newest := g.streams[len(g.streams)-1]
	g.mu.Unlock()
	newest <- event(id, data)
}

// target is the knowledge base id at g.
func (g *gateway) target(t *testing.T, id string) api.KbTarget {
	t.Helper()
	at, err := url.Parse(g.URL)
	if err != nil {
		t.Fatal(err)
	}
	port, err := strconv.Atoi(at.Port())
	if err != nil {
		t.Fatal(err)
	}
	var endpoint api.KbEndpoint
	if err := endpoint.From(api.HttpEndpoint{Kind: api.HttpEndpointKindHttp, Protocol: api.HttpEndpointProtocol(at.Scheme), Host: at.Hostname(), Port: port}); err != nil {
		t.Fatal(err)
	}
	return api.KbTarget{Id: id, Label: id, Endpoint: endpoint}
}

func within(t *testing.T) context.Context {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 20*time.Second)
	t.Cleanup(cancel)
	return ctx
}

func idOf(t *testing.T, text string) api.ResourceId {
	t.Helper()
	id, err := api.ParseResourceId(text)
	if err != nil {
		t.Fatal(err)
	}
	return id
}

// testClient is a client over doubles, closed when the test ends.
func testClient(t *testing.T) xynologtest.TestClient {
	t.Helper()
	made := xynologtest.NewTestClient(xynologtest.TestClientConfig{Timing: xynolog.DefaultClientTiming()})
	t.Cleanup(func() {
		made.Client.Close()
		made.Transport.Close()
	})
	return made
}

// jobOf is the job jobID, of type of, as it was just asked for: what the queue
// answers its creation with.
func jobOf(jobID, of string) json.RawMessage {
	return json.RawMessage(fmt.Sprintf(`{"status":"pending","metadata":{"id":%q,"type":%q,"userId":"did:web:kb.example:users:alice","created":"2026-10-26T00:00:00.000Z","revision":1,"retryCount":0,"maxRetries":1},"params":{"resourceId":"res-1"}}`, jobID, of))
}

// completed announces the job, of type of, as complete, with what was made for
// it, once all that can be done before its end is done.
func completed(transport *xynologtest.FaultyTransport, jobID, of, made string) {
	synctest.Wait()
	transport.Deliver(xynolog.Frame{Channel: bus.JobAnnounce.Channel(), Payload: json.RawMessage(fmt.Sprintf(`{"jobId":%q,"job":{"status":"complete","metadata":{"id":%q,"type":%q,"userId":"did:web:kb.example:users:alice","created":"2026-10-26T00:00:00.000Z","revision":3,"retryCount":0,"maxRetries":1},"params":{"resourceId":"res-1"},"attempt":1,"holder":"did:web:kb.example:agents:worker","startedAt":"2026-10-26T00:00:01.000Z","progress":{},"completedAt":"2026-10-26T00:00:05.000Z","made":%s}}`, jobID, jobID, of, made))})
}

var jobCreate = bus.JobCreate.Request().Channel()

// ── The programs ────────────────────────────────────────────────────────

func TestAnAgent(t *testing.T) {
	issuer, kb := newIssuer(t), newGateway(t)
	if err := readme.Work(within(t), kb.URL, issuer.URL+"/realms/xynolog", "s3cret"); err != nil {
		t.Fatal(err)
	}
}

// A worker's key, as the launcher hands it on: its PKCS#8 PEM in the
// worker's environment.
func TestAWorkerKey(t *testing.T) {
	key, err := rsa.GenerateKey(rand.Reader, 2048)
	if err != nil {
		t.Fatal(err)
	}
	der, err := x509.MarshalPKCS8PrivateKey(key)
	if err != nil {
		t.Fatal(err)
	}
	t.Setenv("XYNOLOG_OIDC_CLIENT_KEY", string(pem.EncodeToMemory(&pem.Block{Type: "PRIVATE KEY", Bytes: der})))
	credential, err := readme.WorkerCredential("https://kb.example/realms/xynolog", "xynolog-worker-local")
	if err != nil {
		t.Fatal(err)
	}
	if !credential.PrivateKey.Equal(key) || credential.ClientID != "xynolog-worker-local" || credential.Issuer != "https://kb.example/realms/xynolog" {
		t.Errorf("the credential is not the worker's: %v", credential)
	}
	t.Setenv("XYNOLOG_OIDC_CLIENT_KEY", "")
	if _, err := readme.WorkerCredential("https://kb.example/realms/xynolog", "xynolog-worker-local"); err == nil || !strings.Contains(err.Error(), "XYNOLOG_OIDC_CLIENT_KEY") {
		t.Errorf("a worker handed no key made a credential, or did not say which variable lacks it: %v", err)
	}
}

func TestAPerson(t *testing.T) {
	kb := newGateway(t)
	home := t.TempDir()
	directory, ok := xynolog.StateDir(xynolog.ThisSystem(), home, "", "")
	if !ok {
		t.Fatal("this system keeps no sign-ins")
	}
	// What `xynolog login` would have kept for the stack.
	kept := xynolog.NewSignInStore(filepath.Join(directory, xynolog.SignInFile)).Entry("kb-test")
	if err := kept.Keep(context.Background(), api.StoredSession{Access: api.AccessToken(signedToken(1)), Refresh: "refresh-1", ClientId: xynolog.ScriptClientID, TokenEndpoint: kb.URL + "/token"}); err != nil {
		t.Fatal(err)
	}
	if err := readme.AsMe(within(t), kb.target(t, "kb-test"), home); err != nil {
		t.Fatal(err)
	}
}

func TestAFirstProgram(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		made := testClient(t)
		made.Transport.QueueReply(jobCreate, jobOf("job-1", "mark"), jobOf("job-2", "yield"))
		made.Transport.QueueReply(bus.GatherResourceRequested.Request().Channel(), json.RawMessage(
			`{"focus":{"kind":"resource","resource":{"@context":"https://schema.org","@id":"test-content-1","name":"Attention Is All You Need","representations":[]}},"graph":{"nodes":[],"edges":[]},"metadata":{}}`))

		done := make(chan struct{})
		go func() {
			defer close(done)
			summary, ok, err := readme.Summarize(within(t), made.Client, []byte("%PDF-1.7"))
			if err != nil || !ok || summary.String() != "res-summary" {
				t.Errorf("the summary is %q (%v, %v)", summary, ok, err)
			}
		}()
		completed(made.Transport, "job-1", "mark", `{"annotations":3}`)
		completed(made.Transport, "job-2", "yield", `{"resourceId":"res-summary","resourceName":"A summary"}`)
		<-done
	})
}

func TestAConversation(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		// Every reply is lost on its way: the test answers the run's start itself.
		made := xynologtest.NewTestClient(xynologtest.TestClientConfig{
			Transport: xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{
				Channels: bus.BridgedChannels, Schedule: []xynologtest.FaultAction{xynologtest.DropReply{}},
				MakeResponse: func(bus.Channel, json.RawMessage) (json.RawMessage, error) { return nil, nil },
			}),
			Timing: xynolog.DefaultClientTiming(),
		})
		t.Cleanup(func() {
			made.Client.Close()
			made.Transport.Close()
		})
		conversation, err := api.ParseConversationId("c-1")
		if err != nil {
			t.Fatal(err)
		}
		asked, err := api.ParseTurnId("t-1")
		if err != nil {
			t.Fatal(err)
		}
		answered, err := api.ParseTurnId("t-2")
		if err != nil {
			t.Fatal(err)
		}
		run, err := api.ParseRunId("run-1")
		if err != nil {
			t.Fatal(err)
		}
		ended := make(chan error, 1)
		go func() {
			ended <- readme.Converse(within(t), made.Client, conversation, asked, answered, run, []byte("Where does it begin?"), []byte("In the hills."))
		}()
		synctest.Wait()

		// The answer is not sent until the record has the run it is of.
		if calls := made.Content.Calls(); len(calls) != 2 {
			t.Fatalf("before the run was recorded, the content transport was asked %+v, want the question and the instructions", calls)
		}
		requests := made.Transport.RequestLog()
		if len(requests) != 1 || requests[0].Channel != bus.ConversationStartRun.Request().Channel() {
			t.Fatalf("the knowledge base was asked %+v, want the run's start", requests)
		}
		var started api.ConversationStartRunCommand
		if err := json.Unmarshal(requests[0].Payload, &started); err != nil {
			t.Fatal(err)
		}
		if want := (api.ConversationStartRunCommand{
			ConversationId: conversation, RunId: run, AnswersTurnId: asked, ShownFromTurnId: asked,
			GivenResourceIds: []api.ResourceId{idOf(t, "test-content-2")}, Instrument: &[]api.Instrument{{Name: "gemma3:27b"}},
		}); !reflect.DeepEqual(started, want) {
			t.Errorf("the run's start is %+v, want %+v", started, want)
		}
		made.Transport.Deliver(xynolog.Frame{Channel: bus.ConversationStartRun.Result().Channel(), Envelope: api.Envelope{CorrelationId: requests[0].CorrelationId}, Payload: json.RawMessage(`{}`)})
		if err := <-ended; err != nil {
			t.Fatal(err)
		}

		calls := made.Content.Calls()
		if len(calls) != 3 || calls[0].Message == nil || calls[1].GivenText == nil || calls[2].Message == nil {
			t.Fatalf("the content transport was asked %+v, want a question, its instructions and its answer", calls)
		}
		if calls[0].Turn != asked || calls[2].Turn != answered {
			t.Errorf("the turns are %s and %s", calls[0].Turn, calls[2].Turn)
		}
		if said := calls[2].Message; said.PriorTurnId == nil || *said.PriorTurnId != asked || said.RunId == nil || *said.RunId != run {
			t.Errorf("the answer is put as %+v, want it after the question and of the run", said)
		}
	})
}

func TestTheClient(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		made := testClient(t)
		made.Transport.QueueReply(bus.BrowseResourceRequested.Request().Channel(), json.RawMessage(`{"resource":`+aResource+`,"lastSequence":1}`))
		made.Transport.QueueReply(jobCreate, jobOf("job-1", "mark"))
		made.Transport.Counted(2)
		resource := idOf(t, "res-1")
		made.Content.Seed(resource, api.ResourceRepresentation{Data: []byte("Some notes.\n"), ContentType: "text/plain; charset=utf-8"})
		annotation, err := api.ParseAnnotationId("ann-1")
		if err != nil {
			t.Fatal(err)
		}
		ended := make(chan error, 1)
		go func() { ended <- readme.Annotate(within(t), made.Client, resource, annotation) }()
		completed(made.Transport, "job-1", "mark", `{"annotations":1}`)
		if err := <-ended; err != nil {
			t.Fatal(err)
		}
	})
}

func TestLiveQueries(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		made := testClient(t)
		resource := idOf(t, "res-1")
		made.Content.SeedAnnotations(resource, api.GetAnnotationsResponse{Annotations: []api.Annotation{}, Total: 0})
		watching, stop := context.WithTimeout(context.Background(), 300*time.Millisecond)
		defer stop()
		readme.Watch(watching, made.Client, resource)
		if !slices.ContainsFunc(made.Content.Calls(), func(call xynologtest.ContentCall) bool { return call.Operation == "getAnnotations" }) {
			t.Fatalf("the annotations were never asked for: %v", made.Content.Calls())
		}
		if holds := made.Transport.Holds(resource); holds != 0 {
			t.Fatalf("the watch left %d holds on the resource's scope", holds)
		}
	})
}

func TestStateUnits(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		made := testClient(t)
		beckon := state.NewBeckonStateUnit(made.Client, idOf(t, "res-1"))
		done := make(chan struct{})
		go func() {
			defer close(done)
			readme.ShowHover(context.Background(), beckon)
		}()
		annotation, err := api.ParseAnnotationId("ann-1")
		if err != nil {
			t.Fatal(err)
		}
		if err := made.Client.Beckon.Hover(&annotation); err != nil {
			t.Fatal(err)
		}
		beckon.Close()
		select {
		case <-done:
		case <-time.After(10 * time.Second):
			t.Fatal("closing the unit did not end what it handed out")
		}
	})
}

func TestAWorker(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		// A worker's stream names what its claims need, as the agent's does.
		made := xynologtest.NewTestClient(xynologtest.TestClientConfig{
			Transport: xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: xynolog.JobClaimChannels}),
			Timing:    xynolog.DefaultClientTiming(),
		})
		t.Cleanup(func() {
			made.Client.Close()
			made.Transport.Close()
		})
		made.Content.Seed(idOf(t, "res-1"), api.ResourceRepresentation{Data: []byte("one\ntwo\n"), ContentType: "text/plain; charset=utf-8"})
		member := func(state, more string) string {
			return fmt.Sprintf(`{"status":%q,"metadata":{"id":"job-1","type":"mark","userId":"did:web:kb.example:users:alice","created":"2026-10-26T00:00:00.000Z","revision":2,"retryCount":0,"maxRetries":1},`+
				`"params":{"resourceId":"res-1","motivation":"highlighting"},"attempt":1,"holder":"did:web:kb.example:agents:worker","startedAt":"2026-10-26T00:00:01.000Z","progress":{},%s}`, state, more)
		}
		settle := bus.JobSettle.Request().Channel()
		made.Transport.QueueReply(bus.JobRegisterWorkers.Request().Channel(), json.RawMessage(`{"held":[]}`), json.RawMessage(`{"held":[]}`))
		made.Transport.QueueReply(bus.JobClaim.Request().Channel(), json.RawMessage(`{"job":`+member("running", `"heardAt":"2026-10-26T00:00:01.000Z"`)+`}`))
		made.Transport.QueueReply(settle, json.RawMessage(`{"accepted":true,"job":`+member("complete", `"completedAt":"2026-10-26T00:00:05.000Z"`)+`}`))
		claims := 0
		made.Transport.RefuseWhen(func(operation bus.Channel, _ json.RawMessage) json.RawMessage {
			if operation == bus.JobClaim.Request().Channel() {
				if claims++; claims > 1 {
					return json.RawMessage(`{"code":"none-pending","message":"No pending job matches"}`)
				}
			}
			return nil
		})
		worker, err := readme.Counter(api.Engine{Provider: api.InferenceProviderOllama, Model: "gemma3:27b"})
		if err != nil {
			t.Fatal(err)
		}
		ctx, stop := context.WithCancel(within(t))
		stopped := make(chan error, 1)
		go func() { stopped <- readme.Run(ctx, made.Client, worker) }()
		synctest.Wait()
		stop()
		if err := <-stopped; !errors.Is(err, context.Canceled) {
			t.Errorf("the worker stopped with %v", err)
		}
		ends := slices.DeleteFunc(made.Transport.Emitted(), func(frame xynolog.Frame) bool { return frame.Channel != settle })
		want := `{"attempt":1,"instrument":[{"name":"gemma3:27b","provider":"ollama"}],"jobId":"job-1","outcome":"completed","result":{"found":2}}`
		if len(ends) != 1 || string(ends[0].Payload) != want {
			t.Errorf("%d ends were said, %+v, want %s", len(ends), ends, want)
		}
	})
}

func TestTesting(t *testing.T) {
	readme.ATitleIsItsResourcesNameInCapitals(t)
}

func TestTheBus(t *testing.T) {
	kb := newGateway(t)
	if err := readme.Read(within(t), kb.URL, signedToken(1), idOf(t, "res-1")); err != nil {
		t.Fatal(err)
	}
}

func TestContent(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		gateway := &xynologtest.StubGateway{}
		var user api.UserResponse
		if err := json.Unmarshal([]byte(alice), &user); err != nil {
			t.Fatal(err)
		}
		gateway.CurrentUser(user)
		gateway.Health(api.HealthResponse{Status: "operational", Message: "Xynolog is running", Version: "0.7.0", Timestamp: "2026-10-26T00:00:00.000Z"})
		created, err := readme.Store(within(t), xynologtest.NewInMemoryContent(), gateway, []byte("# A page\n"))
		if err != nil || created.IsZero() {
			t.Fatalf("stored as %q (%v)", created, err)
		}
	})
}

func TestIds(t *testing.T) {
	if err := readme.Ids(); err != nil {
		t.Fatal(err)
	}
}
