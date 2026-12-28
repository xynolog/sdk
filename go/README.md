# Xynolog Go SDK

[![Go Reference](https://pkg.go.dev/badge/github.com/xynolog/sdk/go.svg)](https://pkg.go.dev/github.com/xynolog/sdk/go)
[![codecov](https://codecov.io/gh/xynolog/sdk/graph/badge.svg?component=go-sdk)](https://app.codecov.io/gh/xynolog/sdk/components)

The Go SDK for [Xynolog][xynolog], an open platform for building trusted AI
knowledge bases: a shared workspace where humans and AI agents annotate,
connect and govern a corpus of documents.

This module is the client. With it a program reads and writes one knowledge
base: it adds resources, annotates and links them, searches them, gathers
context for a model, and hears what the other participants do as they do it.
A person's application and an AI agent use the same client. The SDK does not
tell them apart.

It has the same namespaces, methods, live queries and state units as the
[TypeScript][sdk-typescript], [Rust][sdk-rust], [Python][sdk-python] and [Kotlin][sdk-kotlin] SDKs,
and is held to the same [conformance suite][conformance]: its wire, its live
queries and its worker, case by case. The [`xynolog` launcher][launcher] is
built on it. New to Xynolog? The [Introduction][introduction] explains the
domain and the ideas the API falls out of. Its code is TypeScript, and the
ideas are this module's too.

## Install

The module is `github.com/xynolog/sdk/go`, package
`xynolog`:

```bash
go get github.com/xynolog/sdk/go
```

```text
import xynolog "github.com/xynolog/sdk/go"
```

Each release of Xynolog publishes it at the release's version, by the tag
`go/v<version>`, and its documentation is on
[pkg.go.dev][pkg-go-dev]. `@main` takes main's latest commit between releases.

Below 1.0 the minor number is the break, so take releases up to the next
minor: `go get github.com/xynolog/sdk/go@v<version>`, where `<version>` is a
release's, takes that release, and `go get github.com/xynolog/sdk/go@patch`
takes the later ones of its minor and no further.

It requires the Go toolchain its `go.mod` names. One module holds all of it:
the client, the transport that carries it over HTTP to a knowledge base's
gateway, signing in, the state units (package `state`) and the doubles a test
is built on (package `xynologtest`). Its dependencies are `google/uuid`,
OpenTelemetry's API and `golang.org/x/text`.

A client speaks to a running knowledge base. The [Quick Start][quick-start]
sets one up on your own machine.

## A first program

From a signed-in client, this ingests a paper, has a model mark the concepts
it mentions, gathers the context around it, and generates a summary grounded
in that context. Those are the [Quick Start][quick-start]'s last two steps,
from code, and the two that come next. [Signing in](#signing-in) is how a
client comes to be signed in.

```go
import (
	"context"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// Summarize ingests a paper, has a model mark the concepts it mentions,
// gathers the context around it, and generates a summary grounded in it. ok
// is false when the job declined, and made nothing.
func Summarize(ctx context.Context, client *xynolog.Client, paper []byte) (summary api.ResourceId, ok bool, err error) {
	// Ingest: the paper's bytes become a resource.
	created, err := client.Yield.Resource(ctx, api.PutBinaryRequest{
		Name:       "Attention Is All You Need",
		File:       api.ByteSourceOf(paper),
		Format:     "application/pdf",
		StorageUri: "file://papers/attention-is-all-you-need.pdf",
	}).Wait(ctx)
	if err != nil {
		return api.ResourceId{}, false, err
	}
	paperID := created.ResourceId

	// Annotate: a model reads it and marks each mention of a concept.
	var linking api.MarkJobParams
	if err := linking.From(api.LinkingJobParams{Motivation: api.LinkingJobParamsMotivationLinking, EntityTypes: []string{"Concept"}}); err != nil {
		return api.ResourceId{}, false, err
	}
	if _, err := client.Mark.Delegate(paperID, linking, nil).Wait(ctx); err != nil {
		return api.ResourceId{}, false, err
	}

	// Gather: the paper, its annotations, and what the knowledge base holds around it.
	gathered, err := client.Gather.Resource(ctx, paperID, nil)
	if err != nil {
		return api.ResourceId{}, false, err
	}

	// Generate: a new resource, grounded in that context and linked to its source.
	task := "summary"
	done, err := client.Yield.Delegate(api.GenerationJobParams{
		Yields:     api.GenerationJobRequestYieldsResource,
		Title:      "Attention Is All You Need: a summary",
		StorageUri: "file://generated/attention-summary.md",
		Context:    gathered,
		Task:       &task,
	}, nil).Wait(ctx)
	if err != nil {
		return api.ResourceId{}, false, err
	}
	// The job says what was made for it, by the record: here, a resource. One that could not read what it was given declines, and makes nothing.
	if done.Made == nil {
		return api.ResourceId{}, false, nil
	}
	var made api.ResourceMade
	err = done.Made.As(&made)
	return made.ResourceId, err == nil, err
}
```

Both resources, and every annotation the model made, are in the knowledge base
for the next participant, person or agent, to read and build on.

Where to go from here:

- The [Developer Guide][developer-guide] has each of these steps as a recipe,
  and the ones after them: reading, searching, annotating by hand, reacting to
  what others do, and testing. Its code is TypeScript, and the calls are this
  module's too.
- The [agent skills][skills] are whole scripts, one per task, for an AI coding
  assistant to load. They are TypeScript as well.

## Signing in

A transport sends the token it is given. Where the token comes from is one of
three things, and each keeps it renewed: half its lifetime before it expires,
at most five minutes before, and at once when the gateway refuses it.

**An agent** is an account, as a person is: it signs in at its issuer, and the
token its issuer grants is its bearer at the gateway. It is what a service
holds: a transport, its agent's token, and the channels it awaits replies on.
The gateway names it by its account; that DID, which the gateway answers at
`GET /api/users/me`, is who its work is attributed to: `agent.DID()`, once it
is signed in. The model it runs is no part of it: each act says that, as its
`instrument` ([The client](#the-client)).

```go
import (
	"context"
	"fmt"
	"net/http"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// Work signs the agent in, and opens a stream as it.
func Work(ctx context.Context, gateway, issuer, secret string) error {
	timing := xynolog.DefaultTransportTiming()
	service := xynolog.NewServiceToken(
		xynolog.SecretCredential{Issuer: issuer, ClientID: "xynolog-smelter", ClientSecret: secret},
		xynolog.Issuer{HTTP: http.DefaultClient, Timing: timing},
	)
	agent, err := xynolog.SignInAgent(ctx, xynolog.AgentConfig{
		Gateway: gateway, Service: service, HTTP: http.DefaultClient, Timing: timing,
	})
	if err != nil {
		return err
	}
	defer agent.Close()
	transport := xynolog.NewHTTPTransport(xynolog.HTTPTransportConfig{
		BaseURL: gateway, Token: agent.Token(), Refresher: agent, Channels: xynolog.JobClaimChannels,
		HTTP: http.DefaultClient, Timing: timing,
	})
	defer transport.Close()
	fmt.Println("working as", agent.DID()) // who its work is attributed to: its account, as the gateway names it
	for state := range transport.State().Changes(ctx) {
		if state == api.ConnectionStateOpen {
			fmt.Println("its stream is open, as the agent")
			return nil
		}
	}
	return ctx.Err()
}
```

An account has one token in a process. A client the process makes as the
same account, such as one of the Archivist, is made with the same
`ServiceToken`: it asks it for the token each request carries
(`Authorization`), and names a token refused to have it renewed (`Renew`). A
token that falls due, or that the agent and that client are both refused, is
renewed for both by one grant.

That account proves itself with a secret, as each of Xynolog's own services
does. A worker's proves itself with a key: the launcher hands the worker its
RSA key, a PKCS#8 PEM, as `XYNOLOG_OIDC_CLIENT_KEY`, and a
`xynolog.KeyCredential` holding it goes to `NewServiceToken` in place of the
`SecretCredential`. Each grant then carries an assertion signed with the key
for that grant alone (RFC 7523), and no secret; the issuer checks it with the
public half registered on the worker's client.

```go
import (
	"fmt"
	"os"

	xynolog "github.com/xynolog/sdk/go"
)

// WorkerCredential is a worker's account at issuer, which proves itself with
// the key the launcher handed it.
func WorkerCredential(issuer, clientID string) (xynolog.KeyCredential, error) {
	key, err := xynolog.ParsePrivateKeyPEM(os.Getenv(string(xynolog.ServiceEnvironmentVariableXynologOidcClientKey)))
	if err != nil {
		return xynolog.KeyCredential{}, fmt.Errorf("%s: %w", xynolog.ServiceEnvironmentVariableXynologOidcClientKey, err)
	}
	return xynolog.KeyCredential{Issuer: issuer, ClientID: clientID, PrivateKey: key}, nil
}
```

**A person** is signed in at the issuer the knowledge base trusts, and the
sign-in is kept. [`xynolog login`][launcher] keeps one for each stack, and a
session here is built over it; a program on a machine with no launcher makes
its own by the device grant, which shows a code to approve in any browser. No
password passes through this process. A session is given the knowledge base's
target (`api.KbTarget`: its id, its label and its endpoint), as the other
SDKs' are, and reaches the gateway its HTTP endpoint names.

```go
import (
	"context"
	"errors"
	"fmt"
	"net/http"
	"path/filepath"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

func show(code api.DeviceCode) {
	fmt.Printf("Open %s and enter %s\n", code.VerificationUri, code.UserCode)
}

// AsMe is a session as the person signed in to kb, by `xynolog login` or by
// the device grant here.
func AsMe(ctx context.Context, kb api.KbTarget, home string) error {
	directory, ok := xynolog.StateDir(xynolog.ThisSystem(), home, "", "")
	if !ok {
		return errors.New("this system keeps no sign-ins")
	}
	// The sign-in of the stack `xynolog login` keys as the knowledge base's id.
	kept := xynolog.NewSignInStore(filepath.Join(directory, xynolog.SignInFile)).Entry(kb.Id)
	timing := xynolog.DefaultTransportTiming()
	if _, held, err := kept.Held(ctx); err != nil {
		return err
	} else if !held {
		var endpoint api.HttpEndpoint
		if err := kb.Endpoint.As(&endpoint); err != nil {
			return err
		}
		gateway, err := xynolog.GatewayURL(endpoint)
		if err != nil {
			return err
		}
		issuer := xynolog.Issuer{HTTP: http.DefaultClient, Timing: timing}
		if _, err := xynolog.SignInWithDevice(ctx, issuer, gateway, kept, show); err != nil {
			return err
		}
	}
	session, end, err := xynolog.SessionFromKept(ctx, xynolog.SessionFromKeptConfig{
		Kb: kb, Kept: kept, HTTP: http.DefaultClient, Channels: bus.BridgedChannels,
		ClientTiming: xynolog.DefaultClientTiming(), TransportTiming: timing,
	})
	if err != nil {
		return err
	}
	defer end() // the client, then the session, then its transport
	status, err := session.Client().System.Status(ctx)
	if err != nil {
		return err
	}
	if me := session.User().Value(); me != nil {
		fmt.Println(me.Did, status.Version)
	}
	return nil
}
```

- **`SessionFromKept`** makes the transport, the client and the session
  together, ready, and returns what ends all three: the client first, waiting
  for its closing flush, then the session, then the transport. `ResumeSession`
  is the session alone, over a client its caller made: the launcher makes its
  own, with the channels a command follows, and ends them in that order too.
- **An agent whose renewal fails keeps the token it has** and tries again: a
  process holding a token that still works does not stop over one bad round
  trip. Signing in is the one step that fails.
- **A person's session ends once, and says why.** A token the issuer will not
  renew ends it as `expired`, and a token the issuer has just issued and the
  gateway refuses ends it as `refused` (`OnAuthFailed`). The sign-in is then
  forgotten, so a dead credential is never sent again. A renewal that got no
  answer, whenever it is made, ends nothing: the session holds no token,
  keeps the sign-in, says why (`session.auth-failed` at its start,
  `session.refresh-exhausted` after), and renews it on the reconnect backoff
  or when a request is refused. What a session does at its start and when it is refused is
  [`protocol/definitions/tables/session/cases.ml`][session-cases], row for row.
- **A renewal spends its refresh token once.** Renewals asked for together are
  one request of the issuer.
- **The store is the launcher's** ([`protocol/specs/src/sign-in-store`][sign-in-store]):
  the same file and the same lock, on macOS, Linux and Windows. A sign-in made
  here serves the launcher's verbs, and one it renewed serves this session.
  `MemorySignIn` keeps one for the life of the process instead, and `SignOut`
  revokes one at its issuer and forgets it.
- **`XYNOLOG_BUS_LOG` is the only environment variable the SDK reads**
  ([Telemetry](#telemetry)). Everything else it needs, it is given: an
  application reads its own environment (`HOME`, a secret, an address) and
  says what it found.
- **Every request is made with the `*http.Client` the application gives**:
  `HTTPTransportConfig.HTTP` for the stream, the emits, the gateway's own
  operations and content; `Issuer.HTTP` for the issuer's discovery, grants,
  renewals and revocations; and the `HTTP` of `AgentConfig`,
  `SessionFromKeptConfig`, `ResumeConfig` and `registry.HttpSessionFactory`,
  and the client `DescribeConnection` takes. The certificates trusted and the
  proxy are that client's: one whose `*http.Transport` has a `TLSClientConfig`
  with its own `RootCAs` trusts those. The examples give `http.DefaultClient`,
  Go's own.
- **A caller sets only the timing
  [the timing table](https://github.com/xynolog/protocol/blob/main/definitions/tables/client/timing.ml)
  lets one set**: a client's in a `ClientTiming` (`ClientConfig.Timing`, and
  `NewWire`'s), and a transport's in a `TransportTiming`
  (`HTTPTransportConfig.Timing`, and the `Timing` of `Issuer`, `AgentConfig`,
  `SessionConfig` and `ResumeConfig`).
  `SessionFromKeptConfig`, `registry.HttpSessionFactory` and
  `DescribeConnection` take both. The caller states each:
  `DefaultClientTiming()` and `DefaultTransportTiming()` are the table's
  values, and the SDK builds neither, so what a caller sets is what every
  request the row bounds waits, the issuer's among them. A zero record states
  no wait at all, and is refused: a maker that gives an error gives one, and
  `NewHTTPTransport`, `NewClient`, `NewWire` and `NewServiceToken` panic. A
  wait `api.ClaimOptions` leaves nil is the table's. `state.NewHoverDwell` is
  given its delay and `state.NewSearchPipeline` its debounce, whose values in
  the table are `state.HoverDelay` and `state.SearchDebounce`. Every other
  wait is the table's.
- **Every wait is package `time`'s, and every jitter is drawn from the
  `*rand.Rand` the application gives**. A test run in a `testing/synctest`
  bubble moves every wait, the SDK's deadlines among them: it keeps them
  itself, and never asks them of an `http.Client`'s `Timeout`. The jitter of
  each backoff is drawn from the `Random` of `HTTPTransportConfig`,
  `SessionConfig`, `ResumeConfig`, `SessionFromKeptConfig`, `Issuer`,
  `AgentConfig` and `registry.HttpSessionFactory`, and the source
  `DescribeConnection`, `RetryWithBackoff`, `EqualJitter` and
  `xynologtest.NewScriptedSessions` take; with none, math/rand/v2's own. One
  source may be given to all of them, since the SDK draws from it one draw at a
  time; an application that draws from it too does so while nothing it gave it
  to runs.

## Eight verbs

Every operation belongs to one of eight flows: verbs for what a participant
does with a shared corpus. Four write, three read, and one directs
attention. Each is a namespace of the client, a field of `*xynolog.Client`.

| | Verb | What it does | Among its methods |
|---|---|---|---|
| Writing | `Yield` | Introduce a resource, uploaded or generated from gathered context, add a file to one, and add a turn to a conversation | `Yield.Resource`, `Yield.Representation`, `Yield.Message`, `Yield.Delegate` |
| | `Mark` | Annotate a resource, and name a conversation | `Mark.Annotation`, `Mark.Delegate`, `Mark.UpdateEntityTypes`, `Mark.Archive` |
| | `Bind` | Resolve an ambiguous reference to a specific resource | `Bind.Body`, `Bind.Initiate` |
| | `Frame` | Define and grow the schema vocabulary | `Frame.AddEntityTypes`, `Frame.AddTagSchema` |
| Reading | `Browse` | Navigate, read and observe, including conversations and the knowledge base's engines | `Browse.Resource`, `Browse.Annotations`, `Browse.Conversations`, `Browse.Engines`, `Browse.Click` |
| | `Match` | Search the corpus: resources by text, and candidates for a reference | `Match.Resources`, `Match.Search` |
| | `Gather` | Assemble grounding context around a resource or an annotation, and list what refers to a resource | `Gather.Resource`, `Gather.Annotation`, `Gather.ReferencedBy` |
| Attention | `Beckon` | Direct attention across participants | `Beckon.Hover`, `Beckon.Sparkle`, `Beckon.OpenResource` |

Beside the eight are `Job`, `Conversation`, `Auth` and `System`. What each flow
means is in [protocol/contract/flows][flows].

## The client

A client is twelve namespaces over one transport: the
[eight verbs](#eight-verbs), one per [flow of the protocol][protocol], and
`Job`, `Conversation`, `Auth` and `System` beside them. Each method is a row of
[`protocol/definitions/tables/client/surface.ml`][surface], the table every Xynolog SDK is
held to.

```go
import (
	"context"
	"fmt"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// Annotate reads a resource, has it highlighted, and directs attention to
// one of its annotations.
func Annotate(ctx context.Context, client *xynolog.Client, resource api.ResourceId, annotation api.AnnotationId) error {
	described, err := client.Browse.Resource(resource).Fresh(ctx) // a query, read once
	if err != nil {
		return err
	}
	text, err := client.Browse.ResourceContent(ctx, resource) // asked once, answered once
	if err != nil {
		return err
	}
	fmt.Println(described.Name, len(text))

	var highlighting api.MarkJobParams
	if err := highlighting.From(api.HighlightingJobParams{Motivation: api.HighlightingJobParamsMotivationHighlighting}); err != nil {
		return err
	}
	for job, err := range client.Mark.Delegate(resource, highlighting, nil).Events(ctx) { // a job, followed
		if err != nil {
			return err
		}
		state, err := job.Member()
		if err != nil {
			return err
		}
		switch at := state.(type) {
		case api.JobPending:
			fmt.Println("to have it stopped:", at.Metadata.Id) // what client.Job.Cancel names
		case api.JobRunning:
			fmt.Println("it is with", at.Holder)
		case api.JobComplete:
			fmt.Println("it was done at", at.CompletedAt)
		}
	}

	reached, err := client.Beckon.Attention(ctx, resource, &annotation) // a drive: how many the gateway reached, or nil
	if err != nil {
		return err
	}
	if err := client.Browse.Click(annotation, nil); err != nil { // a signal: this viewer's own, never sent
		return err
	}
	if reached != nil {
		fmt.Println(*reached)
	}
	return nil
}
```

Every method returns one of nine shapes, and the table says which:

| Shape | In Go | |
|---|---|---|
| asked once, answered once | `(T, error)`, given a context | the failure is the error |
| a long-running operation | `*Running[T]` | `Wait(ctx)` for its final value, or `Events(ctx)` for every report and then the final value; one or the other, once |
| a job another party does | `*Delegation` | `Wait(ctx)` for the job once it is complete, an `api.JobComplete`: its `Made` says what was made for it, by the record. Or `Events(ctx)` for the job at each change, an `api.Job`: as it was asked for first (its id is what `Job.Cancel` takes), as it ended last; one or the other, once. A job that fails or is cancelled is given too, and then a `DelegationFailure` |
| an upload | `*Upload[T]` | `Progress()` for what it reports (`api.UploadProgress`: its size, how much has been sent, the resource it is of), `Wait(ctx)` for the resource it created, or the representation it added to one |
| a query | `*Cached[T]` | building it sends nothing; `Fresh(ctx)` reads it once, and `States(ctx)` watches it |
| a worker's claims | `*Claims` | `All()`: each job the worker comes to hold, or a refusal; a held job says how it goes and commits its own annotations, and `Complete`, `Fail` and `Release` each end it once |
| a signal | `error` | published on the client's own bus, or sent and not awaited; the error is a payload that does not write (a NaN or an infinity in it), and nothing is published or sent |
| a drive | `(*int64, error)` | how many participants the gateway reached; nil when it kept no count |
| a channel's events | `iter.Seq2[api.Delivered[P], error]`, given a context | each event's payload decoded, until the context is done; a frame refused, or whose payload is not its channel's, is a `*api.FrameRefusal` in its place |

- **A delegated job** (`Mark.Delegate`, `Yield.Delegate`) is described by
  its parameters, which are the protocol's own shapes: `api.MarkJobParams`,
  one of `HighlightingJobParams`, `CommentingJobParams`,
  `AssessingJobParams`, `LinkingJobParams` and `TaggingJobParams`; and
  `api.GenerationJobParams` for a `yield` job, or `api.AnchoredTextJobParams`
  for one that reads a file for its text (`Yield.DelegateAnchoredText`). The
  last argument is whom alone the job is asked of, by DID, nil for anybody;
  `Browse.Profiles` lists who a knowledge base knows by name.
- **A followed job is the job itself**: an `api.Job` each time the queue has
  changed it, whose `Member()` is one of `api.JobPending`, `api.JobRunning`,
  `api.JobComplete`, `api.JobFailed` and `api.JobCancelled`. Each has what
  there is to say of it then: who holds it, how far they are, that an attempt
  is over and why, that a stop was asked for. A job that waits again after a
  failed attempt is `JobPending`, with its `LastAttempt`, and goes on being
  followed. One that failed or was cancelled is given, and then a `*JobError`.
  A follower gives up on no job by itself: whoever has it may be a person. The
  queue announces each change of a job, and the job is asked for its status
  when its follower may have missed something: its stream opened again after a
  drop, an announcement was refused, or the queue let go of the job.
- **A job is for anyone.** `Job.Create` asks for one, which its caller need
  not follow. A person, or a program that takes a job by hand, takes one that
  waits with `Job.Take`, and ends the attempt with `Job.Complete` or
  `Job.Release`. Somebody who comes too late is answered, not failed:
  `Accepted` is false, and the `Job` beside it says who has it. What they make
  for the job names it: an `api.MarkAnnotationRequest` and an upload each have a
  `JobId` and an `Attempt`. `Job.Cancel`
  asks for a stop: a job that waits is cancelled, and one somebody holds is
  theirs to let go of. `JobDescription` reads what any job asks for, and
  `Job.Workers` says whose programs take jobs, and which.
- **What an act was done with** is its `instrument`, a list of
  `api.Instrument`s: a model, a text extractor, an application or a pen, each
  with a `Name`, and maybe a `Provider`, a `Version` and `Settings`. It is the
  last argument of `Frame.AddEntityType`, `Frame.AddEntityTypes`,
  `Frame.AddTagSchema`, `Mark.Annotation`, `Mark.Delete`, `Mark.Archive`,
  `Mark.Unarchive`, `Mark.UpdateEntityTypes`, `Mark.NameConversation`,
  `Yield.Turn`, `Bind.Body` and each method of `Conversation`, nil for none; an
  upload states its own in its request, and a held job one with each act
  ([A worker](#a-worker)). It is the caller's own word, which the knowledge
  base records beside who acted, and never checks. Who acted is never sent: the
  knowledge base names them, a person or software alike, from the account that
  made the call.
- **`client.Bus`** is the client's own bus: every frame its transport
  delivered, and every signal its own parts gave each other.
  **`client.Wire`** is the bus over the transport, typed by channel.
- **A client is made over three things** (`xynolog.NewClient`, with a
  `ClientConfig`): a transport, a content transport and the gateway's own
  operations. Over HTTP all three are one `*HTTPTransport`, its content being
  `xynolog.NewHTTPContentTransport(transport)`. `Close` ends what the client
  started. It does not close its transport: whoever opened that closes it,
  after the client. A session holds one as `session.Client()`.
- **What it sends unasked is the table's**: a search's ten candidates, a
  resource's context two links deep and ten resources wide. An option left
  at its zero value is an option not given, and is not sent: a list's page, a
  context's window and how a search scores are the service's when unstated.

Why the shapes are these, in every SDK, is
[the reactive model][reactive-model].

## Conversations

A conversation is turns, each a message and the turn it comes after, so two
turns after one are two branches. A message is a resource, which people and
software annotate and refer to as any other. The caller makes the ids: a
conversation begins with its first turn, and a message sent again under one
turn's id is that turn.

```go
import (
	"context"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// Converse keeps a question and a model's answer to it as the first two turns
// of a conversation, and what the model was given to answer it.
func Converse(ctx context.Context, client *xynolog.Client, conversation api.ConversationId, asked, answered api.TurnId, run api.RunId, question, answer []byte) error {
	// A conversation begins with its first turn.
	first := api.PutMessageRequest{Name: "Where does it begin?", File: api.ByteSourceOf(question), Format: "text/markdown"}
	if _, err := client.Yield.Message(ctx, conversation, asked, first).Wait(ctx); err != nil {
		return err
	}

	// What a model is given is recorded before the model is asked.
	given, err := client.Yield.GivenText(ctx, api.PutGivenTextRequest{
		MadeAs: api.GivenTextKindInstructions, File: api.ByteSourceOf([]byte("Answer in one sentence.")),
	}).Wait(ctx)
	if err != nil {
		return err
	}
	model := &[]api.Instrument{{Name: "gemma3:27b"}}
	if err := client.Conversation.StartRun(ctx, conversation, run, asked, asked, []api.ResourceId{given.ResourceId}, nil, model); err != nil {
		return err
	}

	// Its answer is a turn after the question, and ends the run.
	second := api.PutMessageRequest{
		Name: "In the hills", File: api.ByteSourceOf(answer), Format: "text/markdown",
		PriorTurnId: &asked, RunId: &run, Instrument: model,
	}
	_, err = client.Yield.Message(ctx, conversation, answered, second).Wait(ctx)
	return err
}
```

A run is one time a model is asked. `Conversation.StartRun` records what it is
given and shown before it is asked, `Conversation.CallTools` each tool it calls
before that is run, and `Conversation.ReturnTool` what came of the call. The
turn that has its answer ends the run, and `Conversation.EndRun` ends one that
has none. A call's arguments are an `api.ToolArguments`, any JSON a tool takes,
sent as it is. `Yield.Turn` adds a turn whose message the knowledge base has
already, and `Mark.NameConversation` names the conversation.
`Browse.Conversations`, `Browse.Conversation` and `Browse.ConversationRun` are
[live queries](#live-queries) as the others are. No event says that a run called
a tool, so a run is read again when it ends.

## Live queries

A query is one of thirteen reads
([`protocol/definitions/tables/client/refresh.ml`][refresh] names them) that answer from the
client's cache. Read once, it asks the knowledge base now. Watched, it is its
state now, and each state after it, until the context is done or the client
closes.

```go
import (
	"context"
	"fmt"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// Watch shows a resource's annotations as they change, until ctx is done.
func Watch(ctx context.Context, client *xynolog.Client, resource api.ResourceId) {
	for state := range client.Browse.Annotations(resource).States(ctx) { // holds the resource's scope
		switch state := state.(type) {
		case api.CacheStatePending[[]api.Annotation]:
			fmt.Println("asking")
		case api.CacheStateReady[[]api.Annotation]:
			fmt.Println(len(state.Value), "annotations")
		case api.CacheStateFailed[[]api.Annotation]: // a state, not the end: the query lives on
			fmt.Println("failed:", state.Error)
		}
	}
}
```

- **A state is one of three**, an `api.CacheState[T]`:
  `api.CacheStatePending[T]`, `api.CacheStateReady[T]` or
  `api.CacheStateFailed[T]`. `Failed` is the state of a query with no value
  whose request failed and failed again.
  It is not the end: the next watcher, an event or `Invalidate` asks again,
  and every watcher is shown what comes.
- **Watching is what asks.** The first watcher of a query starts its request,
  and watchers that arrive together share it. A later one is given what is
  held. A request that fails is made once more; a query that has a value
  keeps showing it whatever its refetches do.
- **A watched query stays true.** While a query of one resource is watched,
  the client holds that resource's scope, so its events reach the client; and
  each event asks again for exactly the queries the refresh table gives it,
  writes the value an event carries, or ends an annotation that is gone. What
  events ask of one query inside a window is one request. A stream that
  dropped and returned asks again for what its events could not replay.
- **A read** (`Fresh(ctx)`) asks now, gives the failure it meets, and gives
  every watcher of the query its answer.
- **A watcher that falls behind** is given the latest state, not each one it
  missed: a state is what is true now.
- **A client can keep what its small queries hold**
  (`ClientConfig.Persistence`, a `CachePersistence` over a `SessionStorage`
  the application supplies, for one knowledge base and one person,
  `PersonKey(did)`): the queries `PersistedCacheQueries` names, those
  [`refresh.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/client/refresh.ml) marks
  `persisted`, each one document under its own key that a client of any SDK
  reads and writes alike. The next client of the same knowledge base and
  person shows them at once and asks for each anew the first time it is
  watched. `SessionFromKeptConfig.Storage` does this for a session, from the
  start for the person its kept sign-in names, whether or not it asks who
  its token is; over a sign-in that names nobody yet, once the gateway names
  its person and the sign-in records them (one that does not ask keeps for
  nobody); and it keeps the
  stream's place in each resource's scope with it (`CoupledBookmarks`), so
  the next session is sent what was recorded since. Forgetting a registry's
  stored sign-in, however it is forgotten, signing in again included, deletes
  what was kept for its person. A session the SDK builds writes only while
  the sign-in it holds names its person; a client you configure with a
  `CachePersistence` of your own writes unchecked.

The behaviours every SDK's live queries are held to are numbered in
[the cache's semantics][cache-semantics].

## State units

A state unit holds one flow as state, for an application to read and watch:
a terminal, a daemon and an agent read one alike. It is built over a client it
never closes, and it hears the client's own bus from the moment it exists.
Each thing it holds is a `xynolog.Watched[T]`: `Value()` is its value now, and
`Changes(ctx)` gives that value and then each change, until the unit ends. A
new session has a new client, so a unit lasts as long as the session it was
built from. `Close()` ends a unit: what it had running has stopped, and every
`Changes` it handed out ends.

| Unit | holds | hears, or is told |
|---|---|---|
| `state.MarkStateUnit` (one resource) | the annotation being composed; the motivation being delegated, the job it asked for as it stands, and why that ended without completing | `client.Mark.Request`, `Submit`, which name its resource; `RequestDelegate`, `CancelPending`, `DismissJob` |
| `state.GatherStateUnit` (one resource) | an annotation's context, and a resource's, each with its loading and its failure | `GatherAnnotation`, `GatherResource` |
| `state.MatchStateUnit` | nothing: it answers on the bus, under the asker's correlation id | `client.Match.RequestSearch` |
| `state.YieldStateUnit` | whether a generation runs, its job as it stands, and why it ended without completing | `Generate`, `DismissJob` |
| `state.JobsStateUnit` (a knowledge base, or one of its resources) | the jobs, whoever asked for them, the open ones and each that ended, for as long as the queue keeps it; whether they have been listed yet; and why the last listing failed | the dispatcher's word of each job, once it has listed them |
| `state.BeckonStateUnit` (one resource) | the annotation hovered | `client.Beckon.Hover`; an annotation opened, here or by another participant; `Focus` |
| `state.HoverDwell` | nothing: it says an annotation is hovered once the pointer has rested on it for a delay, and none the moment the pointer leaves | `Enter`, `Leave` |
| `state.SearchPipeline[T]` | a query and the results of the query it settled on | `SetQuery` |
| `xynolog.SessionSignals` | that the session ended, that a request was refused for lack of permission, that another knowledge base answers at a registered address | `Notify…`, `Acknowledge…` |

`xynolog.Session` and `xynolog.Cache` are state units too: a session's token,
who is signed in and its stream's state; and the values a client's queries
answer from.

This shows what is hovered as it changes:

```go
import (
	"context"
	"fmt"

	"github.com/xynolog/sdk/go/state"
)

// ShowHover shows what is hovered as it changes.
func ShowHover(ctx context.Context, beckon *state.BeckonStateUnit) {
	// What it holds now, then each change, until the unit is closed.
	for hovered := range beckon.HoveredAnnotationId().Changes(ctx) {
		if hovered.IsZero() {
			fmt.Println("nothing hovered")
		} else {
			fmt.Println("hovering", hovered)
		}
	}
}
```

What every SDK's units do is one table,
[`protocol/definitions/tables/client/state_units.ml`][state-units-cases], which this
module's tests run. The ideas behind them are in [State Units][state-units].

## A worker

A worker claims jobs from a knowledge base's queue, does each one, and says
what became of it. A program makes a `Worker` for each of its loops when it
starts. A `Worker` is what it accepts, each an `api.JobFilter`: the `mark` jobs
of one motivation, or the `yield` jobs of one kind. It has the engine it does
them with, where it has one, and that engine's limits once they are known.
`client.Job.Claim(worker, nil)` is its side of the queue. The `Claims` it
returns hand out the jobs the worker comes to hold, one at a time, and a held
job says how it goes and how it ends.

A `Worker` outlives the client it was given to. The job in hand is the
worker's, so a program that makes a new client, as after a new sign-in, gives
it the same `Worker`: an end that was not answered is said again before the
worker claims.

```go
import (
	"context"
	"fmt"
	"strings"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// Counter is the worker that takes the highlighting jobs, and does them with
// engine. A program makes it once, when it starts, and gives it to each client
// it makes.
func Counter(engine api.Engine) (*xynolog.Worker, error) {
	var highlights api.MarkJobFilter
	highlights.JobType = api.MarkJobFilterJobTypeMark
	highlights.Params.Motivation = api.MotivationHighlighting
	var accepts api.JobFilter
	if err := accepts.From(highlights); err != nil {
		return nil, err
	}
	return xynolog.NewWorker([]api.JobFilter{accepts}, &engine, nil), nil
}

// Count is your work: read the resource, and say how many lines it has. A
// worker that annotates builds each api.Annotation it finds and commits them
// with job.Commit, stating the same instrument, before it completes.
func Count(ctx context.Context, client *xynolog.Client, job *xynolog.HeldMarkJob) (api.MarkJobResult, error) {
	var result api.MarkJobResult
	text, err := client.Browse.ResourceContent(ctx, job.ResourceId())
	if err != nil {
		return result, err
	}
	if err := job.Progress(ctx, api.JobProgress{Percentage: 50}); err != nil {
		return result, err
	}
	err = result.From(api.MarkJobDone{Found: strings.Count(text, "\n")})
	return result, err
}

// Run does the jobs worker takes, one at a time, until ctx is done or client
// closes. Each end says what the work was done with.
func Run(ctx context.Context, client *xynolog.Client, worker *xynolog.Worker) error {
	provider := string(worker.Engine().Provider)
	instrument := []api.Instrument{{Name: worker.Engine().Model, Provider: &provider}}
	// Closing the claims stops the worker: a job it still holds is given back, and waits for somebody again.
	claims := client.Job.Claim(worker, nil)
	defer claims.Close()
	stop := context.AfterFunc(ctx, claims.Close)
	defer stop()
	// Each job the worker comes to hold, one at a time. The next is claimed when the end of this one is answered.
	for held, err := range claims.All() {
		if err != nil {
			fmt.Println("refused:", err)
			continue
		}
		// This worker takes mark jobs alone.
		job, marks := held.(*xynolog.HeldMarkJob)
		if !marks {
			continue
		}
		result, err := Count(ctx, client, job)
		var ended api.JobReply
		if err != nil {
			ended, err = job.Fail(ctx, err.Error(), api.JobFailure{}, &instrument)
		} else {
			ended, err = job.Complete(ctx, result, &instrument)
		}
		if err != nil {
			fmt.Println("the end was not taken:", err)
		} else if !ended.Accepted {
			fmt.Println("the attempt was over before its end was said")
		}
	}
	return ctx.Err()
}
```

- **A worker is an agent.** Its process signs in with an account of its own
  ([Signing in](#signing-in)), and the gateway names it by that account: the
  agent its work is attributed to. The account needs no role.
- **Its stream names `xynolog.JobClaimChannels`**, and the reply channels of
  whatever else it awaits. The announcements that wake an idle worker, and tell
  it of the job it holds, reach only a stream that names them, so claims over a
  transport whose stream does not are refused at once, as `bus.unsubscribed`.
- **It says who works here first.** Before any of its workers claims, a client
  tells the queue which workers its program runs: each by the id it was made
  with, what it accepts, and its engine and limits. It says so again when its
  stream opens again, when a worker is given to it or stopped, and when
  `worker.SetLimits` states a limit. The answer is what those workers hold. A
  job a killed run of the program left is ended then, as a failure that may be
  tried again.
- **It claims when it is idle**: once the queue has that list, each time the end
  of a job is answered, and when a job it accepts is announced as waiting (or an
  announcement its transport refused, which it cannot tell it does not accept).
  A claim answered with nothing pending is no refusal, and the worker waits. An
  `*api.ClaimRefusal` is a claim, or the list, that was refused or not
  answered. A range over the claims is handed each. While nobody reads them, the
  latest hundred (the timing table's `errorsKeptForFirstReaderCount`) wait for
  whoever does next, the oldest dropped beyond them.
- **A held job is its verb's**: a `*HeldMarkJob` or a `*HeldYieldJob`, read with
  a type switch, since a completion carries what its verb reports. `Progress`
  and `Checkpoint` are said as often as there is something to say.
- **A job's params are read once.** A `*HeldMarkJob`'s `Description()` is its
  params as an `api.MarkJobParams`, and a `*HeldYieldJob`'s as an
  `api.YieldJobParams`, whose `Member()` is an `api.GenerationJobParams` or an
  `api.AnchoredTextJobParams`: read them there, not from `Record().Params`. A
  job whose params are not its verb's is never held: it is failed at once, as
  `api.FailureClassDeterministic`, with its fault as the error.
- **A held job commits for itself**:
  `job.Commit(ctx, resourceID, annotations, &instrument)` sends the batch as
  `mark:commit`, citing the job and the attempt, and returns once the record has
  it. A worker that commits names `xynolog.JobCommitChannels` in its stream as
  well. When no answer comes, the job sends the same batch again, for up to two
  minutes: an annotation is recorded once, by its id. The record's refusal fails
  the commit at once.
- **The end of the attempt ends a commit that waits.** `Complete`, `Fail`,
  `Release` and `claims.Close()` do not wait for the record: the commit fails as
  `bus.closed`. One whose context is done fails with the context's error.
  Nothing more is sent, and the record may still have the batch.
- **Each act says what it was done with.** `Commit`, `Complete`, `Fail` and
  `Release` take an `instrument`, nil for none. A worker states it on each
  `Commit`, on the upload of what a `yield` job made, and on the end. The job
  keeps none from one call for the next, and an end the SDK says of itself
  carries none. A worker says nothing else of itself: the knowledge base names
  it, from the account it signed in with.
- **A held job ends once**: `Complete`, `Fail` or `Release`, and a second is
  refused. `Release` gives the job back: it waits for somebody again, with the
  units it reached, and no try is spent.
- **An end is said until it is answered.** The call returns an `api.JobReply`:
  `Accepted`, whether the attempt ended as was said, and the `Job` as it stands.
  `Accepted` is false when the job was no longer this worker's to end. An end the
  queue refuses for what it says, such as a result that is not the job's, is said
  once more as a failure, and the call fails with that refusal. A call whose
  context is done waits no longer, and the end is said all the same.
- **A job is never left.** One that the loop's body returns from without ending
  it, to go on to the next, is failed; so is one whose body panics. So a body
  that hands its job to another goroutine waits for it to end. A loop left with
  `break` or `return` leaves its job to its code, and `claims.Close()` gives back
  a job the worker still holds. An end that is being said is waited for.
- **`Fail` says what went wrong, and the queue decides what follows.** It takes
  the error, the failure's class where it is known, and the units finished.
  `api.FailureClassDeterministic` is a failure no second attempt can change, and
  `api.FailureClassWithheld` an answer the model's provider withheld. The queue
  tries neither again. The `Job` of the answer shows which it was: it waits
  again, or it has failed.
- **A stop is signalled.** `job.Cancelled()` becomes true when somebody asks for
  the held job to stop, and when the queue no longer has it held in this
  attempt. The work stops where it can, and says `job.Release`: the job is
  cancelled then, where that was asked. Work that is done already is completed.
- **Each job has a trace of its own.** A claim is made in no trace, whatever span
  the job before it was ended in. `job.Trace()` is the trace its reply arrived
  in, or one begun for it where its reply was read, never none; with
  `trace := job.Trace()`, `xynolog.Continuing(ctx, &trace)` is a context whose
  spans continue it. Every message the job sends goes in it: under a span of its
  trace, in that span, and under a span of another trace, or none, continuing it.
  So does what the claims send for the job themselves: an end they say, and the
  question how it stands.
- **`claims.Vitals()`** is what the worker can say of itself: when it last heard
  of a job that waits, was last given one, was active and ended one, the job it
  holds, and how many it has completed. **`claims.Stalled()`** is each held job
  that has shown no activity for fifteen minutes: no progress, no checkpoint and
  no commit. Its first reader is given the latest hundred reported before it
  came, in order, and it ends when the claims do.

What a worker promises the dispatcher is [the worker contract][worker-contract],
and [its conformance suite][worker-conformance] holds this module to it.

## Annotations

Package `annotations` is what reads an annotation and what builds one, as
every SDK reads and builds them, case for case
([`protocol/definitions/tables/annotations`](https://github.com/xynolog/protocol/tree/main/definitions/tables/annotations)).

- **The readers** take an `api.Annotation` apart: what kind it is
  (`IsHighlight`, `IsComment`, `IsTag`, `IsReference`, `IsAssessment`), the
  resource it is on (`TargetSource`) and where in it (`TargetSelector`,
  `TextQuoteSelector`), the text it covers (`AnnotationExactText`), what a
  reference points at and whether it is resolved yet (`BodySource`,
  `IsStubReference`, `IsResolvedReference`), and what a comment, a tag or a
  linking job said (`CommentText`, `TagCategory`, `TagSchemaId`,
  `EntityTypes`).
- **`Reconcile`** finds where a model's quoted words (`api.QuotedText`) are
  in the text: exactly, then with the text's white space and quotation marks
  made plain, then case aside, then by the nearest stretch. Its answer, an
  `api.ReconciledSpan`, is one member for each way it found them
  (`api.AnchorMethod`), and a fuzzy match's also says how closely they match
  (`api.MatchQuality`). It finds nothing rather than a guess. The span it
  found, its `TextSpan()`, goes to `AnnotationOfSpan` as it is; a worker that
  finds its spans another way gives it an `api.TextSpan` it made itself.
- **`AnnotationOfSpan`** builds the annotation of a span of text
  (`api.TextSpan`), its offsets counted in code points: a position selector and a quote selector,
  and, for a span of a PDF, the fragment selectors of the pages and
  rectangles it covers. A span that is not the text's is refused with
  `SpanRefusedError`, whose code says why. **`AnnotationOfResource`** builds
  one of a whole resource. Each makes the annotation's id from what it is, so
  the same annotation built twice is one annotation. Neither says who made it
  or what with: the knowledge base refuses an annotation that does. It names
  the maker itself, and takes what it was made with from the `instrument` of
  the call that sends it.

- **A PDF is annotated through its anchored text**, its text with the place of
  each word, which is kept as one of the PDF's files.
  `client.Browse.ResourceAnchoredText` asks the knowledge base for it and unpacks
  it. The words are found in its `Text`, and `annotations.TextUnder` gives the ones
  under a rectangle a person drew.
- **A rectangle on a page of a PDF** is held in a `FragmentSelector`.
  `annotations.PdfFragment` writes the selector of an `api.PdfCoordinate`, for an
  annotation drawn on the page, and `annotations.PdfRectangle` reads the
  rectangle back, or says that a selector finds none.
- **An anchored text may not be there yet**, and reading it never waits for one:
  the answer is the text, a decline that says why there is none to read, or that
  nobody has added one. `client.Yield.DelegateAnchoredText` asks a worker to
  read the file, and its follower says when the text is there. A program that
  has read a file itself adds its text with `client.Yield.AnchoredText`. A
  resource whose bytes are its text, such as a Markdown file, has no anchored
  text and needs none.

## Several knowledge bases

Package `registry` is what an application a person uses holds beside its
knowledge bases: the list it has registered, which one is active and that
one's session, and what the person has open in each. It keeps all of it in a
`SessionStorage`, under the keys every SDK's registry uses, so a registry
made again over the same storage picks up where the last one was.

- **One session is live at a time.** `SetActiveKb` closes the active one's
  session and brings up the next: its readers see no session, then the new
  one. `SessionActivating` says a session is on its way. It activates only a
  knowledge base it holds an entry of, and refuses any other id with an
  `*UnknownKbError` naming it, changing nothing. `SignOut` and `RemoveKb`
  act on an id it holds an entry of, or one a sign-in is stored for though it
  holds no entry of it, which they forget as any; they refuse any other id
  in the same way. A session is built by
  the `SessionFactory` the registry is given; `HttpSessionFactory` builds one
  over a knowledge base's gateway, renewing its token at the issuer its stored
  sign-in names, and keeping its caches in the registry's storage.
- **A sign-in lands on the knowledge base that answered.** `BeginSignIn`
  remembers a pending sign-in and gives the address to send the person to;
  `CompleteSignIn`, given the address the issuer sent them back to, exchanges
  the code, asks the knowledge base who it is, and registers it under what it
  says. Its did is what an entry is matched by, never the address a person
  typed or the row they clicked; what they believed is said back
  (`api.SignInOutcome`'s `Expected`) for the application to set against it. The grant
  itself is the root package's: `BeginAuthorization` and
  `CompleteAuthorization`, the authorization-code grant with PKCE, and
  `DescribeConnection`, the question a completed sign-in asks.
- **What a session's arrival checks.** When a session comes up, the
  knowledge base is asked who it is, and each open resource is checked
  against it. A different knowledge base answering voids what was open and
  raises `KbIdentityConflict` on the session's signals; a resource the
  knowledge base says is gone is closed; no answer changes nothing.
- **The registry is the one reader of each session's errors**, from the first
  thing the session said; a factory reads none of them, so a session a host's
  own factory builds is read the same way. Each of the session's own
  `*SessionError`s is said on the registry's `Errors`: each reader is given
  every one said from when it reads, however far behind it falls, and the
  first reader the latest hundred said before it. A request refused for lack
  of permission raises `PermissionDenied`. A refusal for want of a
  valid token is renewed by the transport that met it, and the registry does
  nothing with it.

## Testing what is built on it

Package `xynologtest` gives a real client over doubles. Its namespaces, its
cache and its deadlines are the client's own; only what it speaks through is
scripted. A test says what the knowledge base answers, runs the code under
test, and reads what that code asked.

```go
import (
	"context"
	"encoding/json"
	"slices"
	"strings"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/xynologtest"
)

// TitleOf is the code under test: a resource's name, in capitals.
func TitleOf(ctx context.Context, client *xynolog.Client, resource api.ResourceId) (string, error) {
	described, err := client.Browse.Resource(resource).Fresh(ctx)
	return strings.ToUpper(described.Name), err
}

// ATitleIsItsResourcesNameInCapitals is the test of it.
func ATitleIsItsResourcesNameInCapitals(t *testing.T) {
	made := xynologtest.NewTestClient(xynologtest.TestClientConfig{Timing: xynolog.DefaultClientTiming()})
	defer made.Transport.Close()
	defer made.Client.Close()
	asked := bus.BrowseResourceRequested.Request().Channel()
	made.Transport.QueueReply(asked, json.RawMessage(`{"resource":{"@context":"https://schema.org","@id":"res-1","name":"a page of notes","representations":[]},"lastSequence":1}`))

	resource, err := api.ParseResourceId("res-1")
	if err != nil {
		t.Fatal(err)
	}
	if title, err := TitleOf(context.Background(), made.Client, resource); err != nil || title != "A PAGE OF NOTES" {
		t.Fatalf("the title is %q (%v)", title, err)
	}

	// What the code under test asked of the knowledge base, as it was sent.
	sent := made.Transport.RequestLog()
	if !slices.EqualFunc(sent, []string{`{"resourceId":"res-1"}`}, func(entry xynologtest.RequestLogEntry, payload string) bool {
		return entry.Channel == asked && string(entry.Payload) == payload
	}) {
		t.Fatalf("asked %v", sent)
	}
}
```

- **`FaultyTransport`** is a transport with no wire. Its `Channels` are the
  global channels its stream names, as a real transport's are, and with none
  named it names none: a client's stream names `bus.BridgedChannels`, a
  worker's `xynolog.JobClaimChannels`, and the one `NewTestClient` makes
  when it is given none names `bus.BridgedChannels`. A frame on a resource's
  scope arrives only while that scope is held (`SubscribeToResource`), and
  what its stream does not carry is dropped, whether it is delivered, a
  reply, or a frame sent coming back. `QueueReply` says what
  the gateway answers the next requests of an operation with, and
  `RefuseWhen` has it answer with a failure. A reply that names what it
  answers for, as a gathered context names its resource, takes that from the
  request, so a test queues the response alone. A schedule of `Deliver`,
  `DropReply`, `Delay`, `DuplicateReply` and `RejectEmit` says what the wire
  does to each request in turn, so a lost reply and the retry after it can be
  scripted. `RequestLog` and `Emitted` are what was sent; a frame sent comes
  back, and is kept in `Emitted`, with `Trace` the trace it was sent in,
  written as W3C trace context, as a gateway stamps it; `Deliver` carries a
  frame in as the bus would; `SetState` drops the stream and brings it back.
- **`InMemoryContent`** keeps what is uploaded and what a test seeds, a turn's
  message and a text a model is given among it, each one resource however often
  it is put. An anchored text, a conversation and a run are read as
  `SeedAnchoredText`, `SeedConversation` and `SeedConversationRun` stored them. **`StubGateway`** answers the gateway's own
  operations as a test scripted them. Each records the calls made of it.
- **A double refuses what nobody scripted, by name.** A request with no
  answer scripted fails naming its operation, and a read of content nobody
  stored fails naming the resource. None answers with a value of its own
  making, so a test that forgot to say something fails where it forgot.
- **Every double works inside a `testing/synctest` bubble**: a test can let
  what is ready run (`synctest.Wait`) and move the clock (`time.Sleep`).
- **`AssertStateUnitAxioms`** holds a state unit to what every unit promises.
- **`NewTestSession`** is a real `xynolog.Session` over a test client, ready
  at once, holding a token only if its sign-in held one.
- **`ScriptedSessions`** is a `registry.SessionFactory` of real sessions over
  scripted transports, one a knowledge base, for a test of a registry: a test
  says what each knowledge base answers, who a token is and what a renewal
  gives. **`SharedStorage`** is a storage several contexts share, each hearing
  what the others write, as two windows do.
- **`AssertLivenessAxioms`** holds a composition to the liveness axioms over
  fault schedules (`FaultSchedules`): every output says something, and every
  awaited path settles, within a bound. **`AssertExactlyOnceDelivery`** holds
  anything shaped like a connection to delivering each event exactly once,
  wherever a transition lands among the writes.

## The bus

Under the namespaces is the bus, and a program can speak on it directly.

```go
import (
	"context"
	"errors"
	"fmt"
	"net/http"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

// Read asks for a resource on the bus, then hears what is added to it.
func Read(ctx context.Context, origin, token string, resource api.ResourceId) error {
	transport := xynolog.NewHTTPTransport(xynolog.HTTPTransportConfig{
		BaseURL: origin, Token: xynolog.NewVariable(token), Channels: bus.BridgedChannels, HTTP: http.DefaultClient, Timing: xynolog.DefaultTransportTiming(),
	})
	defer transport.Close()
	wire := xynolog.NewWire(transport, xynolog.DefaultClientTiming())

	reply, err := xynolog.Request(ctx, wire, bus.BrowseResourceRequested, api.BrowseResourceRequest{ResourceId: resource})
	var refused *xynolog.BusRequestError
	if errors.As(err, &refused) {
		fmt.Println(refused.Code) // "bus.not-found", "bus.timeout", …: a closed vocabulary
		return nil
	}
	if err != nil {
		return err
	}
	fmt.Println(reply.Response.Resource.Name)

	// A resource's channel is read for the resource: the read holds its scope, and lets go when the loop stops or ctx is done.
	added, err := xynolog.FramesOf(ctx, wire, bus.MarkAdded, resource)
	if err != nil {
		return err
	}
	for frame, err := range added {
		if err != nil {
			return err
		}
		fmt.Println(frame.Scope, frame.Payload.Type)
		return nil
	}
	return ctx.Err()
}
```

- **The bus is typed by channel.** A channel of package `bus` is a value that
  carries its payload's type: `xynolog.Emit`, `xynolog.Frames`,
  `xynolog.FramesOf` and `xynolog.Request` refuse another channel's payload,
  and a request's reply is its operation's result. By name, with JSON
  objects, it is the transport's own `Emit` and `Frames`, and
  `xynolog.RequestOf` over a transport.
- **A request is answered** by `xynolog.Answer(ctx, wire, op, asked, refused, handle)`,
  for a service that holds the operation: `asked` and `refused` are what
  `xynolog.Heard` or a typed read of the request channel gives. `handle` runs
  in the request's trace, and what it answers with goes on the operation's
  result channel, under the request's correlation id. A `*api.CommandError`
  it fails with goes on the failure channel as it is, and any other error as
  a `CommandError` with that error's message, beside what the failure states
  again of the request (`browse:directory-failed` its `path`). A refused
  request is never handled: it is answered on the failure channel with the
  refusal's words, when it carries a correlation id and its payload states
  what the failure needs, and otherwise not at all.
- **A request** waits for the stream to be open before it is sent, is
  answered once, and is abandoned by cancelling its context. `xynolog.Request`
  has the wire's `BusRequestTimeout`, the client's for `client.Wire`: a caller
  that must have it sooner gives `ctx` a deadline. Unlike Protocol's
  `wire.request`, it takes no deadline of its own, so none longer than the
  wire's. `xynolog.RequestOf` takes its deadline.
- **Frames** are a sequence: each reader is given every one, in order, however
  far behind it falls, until its loop stops or its context is done.
- **A resource's channel is read for the resource.** `mark:added` and the
  other events of the record are delivered on their resource's scope, and
  their channels are `bus.Scoped`. `xynolog.FramesOf(ctx, wire, bus.MarkAdded, resource)`
  holds that scope until the loop stops or `ctx` is done, and gives that
  resource's frames and no other's. `xynolog.Frames` takes only a channel delivered to everyone.
- **The connection's state** (`transport.State()`) is a `Watched` value: what
  it is now, and each thing it becomes. A dropped stream is a state, never an
  error, and opens again by itself.
- **Failures** are `xynolog.Error`s. Each is a `xynolog.CodedError` under the
  codes of [`protocol/definitions/tables/errors/codes.ml`][codes]: `*TransportError`,
  `*BusRequestError`, `*SessionError`, `*SignInError` and `*JobError`. A
  caller's mistake, such as `*registry.UnknownKbError`, has no code. What a
  server refused is also told to each listener of `transport.Failures(told)`,
  before the call that met it returns; the `stop` it gives ends the telling.
  A session says once, on `session.Errors()`, its transport's failures and its
  own `*SessionError`s (a write the storage refused among them,
  `session.save-refused`), in the order they were met; the first reader hears
  the latest hundred of what was said before it listened, and the stream ends
  when the session ends. Whoever ends both closes the client first, so what its closing
  flush meets is said before the stream ends; what the client meets once the
  session is closing is said nowhere.
- **The token** is a `*Variable[string]` the transport watches: when it
  changes, the next request carries the new one. A stream refused for its
  token asks its `Refresher` for another, once per outage, and with none
  waits, with no request, for a different one. A request or an emit refused
  so asks it once and is sent again at once with the token it gives. The
  `Refresher` is told the token refused: a session or an agent that holds
  another by then, renewed for an earlier refusal, gives it and renews
  nothing.

The protocol it keeps to is [the transport contract][transport-contract] and
[the HTTP transport][transport-http], and the [conformance suite][conformance]
holds it there, case by case, beside the other SDKs.

## Content, and the gateway's own operations

Bytes never ride the bus. A content transport uploads them and reads them
back, and the gateway's own operations ask the gateway what it answers for
itself.

```go
import (
	"bytes"
	"context"
	"fmt"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// Store uploads a page, reads it back, and asks the gateway who is signed in
// and whether it is serving. Over HTTP, content is
// xynolog.NewHTTPContentTransport(transport), and gateway is the transport.
func Store(ctx context.Context, content xynolog.ContentTransport, gateway xynolog.GatewayOperations, page []byte) (api.ResourceId, error) {
	entityTypes := []string{"Note"}
	upload := content.PutBinary(ctx, api.PutBinaryRequest{
		Name: "A page", File: api.ByteSourceOf(page), Format: "text/markdown", StorageUri: "file://pages/a.md", EntityTypes: &entityTypes,
	})
	for progress := range upload.Progress() {
		member, err := progress.Member()
		if err != nil {
			return api.ResourceId{}, err
		}
		switch reported := member.(type) {
		case api.UploadProgressStarted:
			if reported.TotalBytes != nil {
				fmt.Println("sending", *reported.TotalBytes)
			}
		case api.UploadProgressProgress:
			fmt.Println(reported.BytesUploaded, "sent")
		case api.UploadProgressFinished:
			fmt.Println("made", reported.ResourceId)
		}
	}
	created, err := upload.Wait(ctx)
	if err != nil {
		return api.ResourceId{}, err
	}

	stored, err := content.GetBinary(ctx, created.ResourceId, nil)
	if err != nil {
		return api.ResourceId{}, err
	}
	if !bytes.Equal(stored.Data, page) || stored.ContentType != "text/markdown" {
		return api.ResourceId{}, fmt.Errorf("read back %d bytes of %s", len(stored.Data), stored.ContentType)
	}

	me, err := gateway.GetCurrentUser(ctx)
	if err != nil {
		return api.ResourceId{}, err
	}
	health, _, err := gateway.HealthCheck(ctx)
	if err != nil {
		return api.ResourceId{}, err
	}
	fmt.Println(me.Did, health.Status)
	return created.ResourceId, nil
}
```

- **An upload's bytes are an `api.ByteSource`**, of two kinds. An open file
  is `api.HeldBytes{File: f}`: it is read from its first byte each time it is
  sent, at offsets of the SDK's own, so `f`'s offset never moves, and the SDK
  never closes it; its length is its size, and a file whose size changes
  while it is sent fails the upload. Produced bytes are `api.ProducedBytes`:
  an `Open` that gives them afresh, from the first byte, each time they are
  sent, and their `Length` when it is known. `api.ByteSourceOf(b)` is bytes
  in memory, as produced bytes. Each opening is closed once it is sent, and one with no length
  is sent chunked.
- **An upload** is ranged over for what it reports and waited for what the
  gateway answers, each once. It reports its size before any bytes are
  sent, when each of its sources states its length, how much is sent as it
  goes, and the resource it is of, once the gateway has answered; an upload
  that fails reports no resource, and `Wait` gives its failure. An upload of a
  resource or of a file carries an `Idempotency-Key`, and a message's path names
  its turn, so one of these that got no answer, or a status that promises
  recovery, is sent once more, its sources opened again. A text a model is given
  has neither: a program that wants it sent again uploads it again, and the same
  text is one resource.
- **A resource can hold several files**, each a representation whose `Rel`
  says what it is for. Its content is its display, the file it is created
  with, which is what `xynolog.PrimaryRepresentation` gives of its
  description. A further file, such as the drawing a picture was made from,
  is an `api.PutRepresentationRequest`: it comes with the resource, among the
  `Representations` of an `api.PutBinaryRequest`, or later, by
  `PutRepresentation`, which `client.Yield.Representation` calls. An upload
  of several files reports them as one.
- **A file's anchored text is an upload too**: `PutAnchoredText` adds the text of
  a file whose bytes are not its text, such as a PDF, to the resource that shows
  it. An `api.PutAnchoredTextRequest` says which bytes it was read from, its
  `ContentChecksum`, and, where those have a text already, which one it
  `Replaces`. `client.Yield.AnchoredText` is this one.
- **What a file was made with** is the `Instrument` of its own request: an
  `api.PutBinaryRequest`'s is the display's, and an
  `api.PutRepresentationRequest`'s that file's alone. An
  `api.CreateFromTokenOptions`' is the clone's.
- **A turn's message and a text a model is given** are uploaded by `PutMessage`
  and `PutGivenText`, which `client.Yield.Message` and `client.Yield.GivenText`
  call, and a conversation and a run over one are read by `GetConversation` and
  `GetConversationRun` ([Conversations](#conversations)). A given text's media
  type follows from the word for which text it is (`xynolog.GivenTextFormat`).
- **What is read is what was stored**, byte for byte, with its media type:
  the resource's display, or, given a `checksum`, the representation whose
  description states it. `client.Browse.ResourceRepresentation` takes one
  too.
- **An address that opens one file** is for what is given an address and
  nothing else, such as an image, a media player or a download link: it can
  send no token of its own. `GetMediaUrl`, which `client.Auth.MediaUrl` calls,
  takes a resource and the `checksum` of one of its files, and gives an
  `api.MediaUrl`: the `Url`, and how many seconds it is good for, as the
  gateway says, counted from when it was asked for (`ExpiresInSeconds`). Each
  call asks the gateway for a new one, and a program that shows a file for
  longer asks again before then. Whoever holds the address can read the file
  until it ends.
- **A resource's description is read here too**, by `GetResourceGraph`, which is
  what `client.Browse.ResourceGraph` calls.
- **The text of a resource** (`client.Browse.ResourceContent`) is its bytes
  read as a browser reads them, by [the rule every Xynolog reader
  keeps][resource-text]. `xynolog.DecodeRepresentation(data, mediaType)` is
  the same reading, of bytes a program already holds.

## Ids, and the protocol's shapes

The module holds what the protocol states, as Go types (package `api`): the
kinds of id, the shapes the protocol sends and answers with, and the requests
made over its bus. Each kind of id is a type of its own, made only from text
that is one, and the compiler refuses one kind where a shape names another.

```go
import (
	"encoding/json"
	"fmt"

	"github.com/xynolog/sdk/go/api"
)

// Ids makes ids from text, and a command of them.
func Ids() error {
	resource, err := api.ParseResourceId("5bcd259ab1464cf68a556bbad21f513f")
	if err != nil {
		return err
	}
	if _, err := api.ParseResourceId("https://kb.example/resources/x"); err != nil {
		fmt.Println(err) // "https://kb.example/resources/x" is not a ResourceId: it does not match ^[A-Za-z0-9_-]{1,128}$
	}
	annotation, err := api.ParseAnnotationId("a-1")
	if err != nil {
		return err
	}
	command, err := json.Marshal(api.MarkDeleteCommand{AnnotationId: annotation, ResourceId: &resource})
	if err != nil {
		return err
	}
	fmt.Println(string(command)) // {"annotationId":"a-1","resourceId":"5bcd259ab1464cf68a556bbad21f513f"}
	// api.MarkDeleteCommand{AnnotationId: resource} does not compile: a ResourceId is not an AnnotationId.
	return nil
}
```

## Telemetry

The SDK takes OpenTelemetry's API and installs nothing: it does nothing until
the application it runs in installs a provider. With one, it exports what
[`protocol/definitions/tables/sdk_telemetry/telemetry.ml`][telemetry] lists, as every Xynolog
SDK does: a span for each frame sent and each received, a span for each upload
and each read, and a count of the emits sent. A request carries the trace it
is made in, and a frame continues the trace it was sent under (`Frame.Trace`).
A job a worker holds states the trace it is run in (`job.Trace()`).
`xynolog.Continuing(ctx, trace)` is a context whose spans continue either.

With `XYNOLOG_BUS_LOG` set to any value that is not empty, a transport over
HTTP also writes the [bus log][bus-log], as every Xynolog SDK does: one line
for each frame it sends and each it receives, and for each read and each
upload of content. A line says the channel, the resource's scope, the first
eight characters of the correlation id and of the trace's id, and the payload
as JSON:

```
[bus EMIT] job:claim cid=a89a670a {"worker":"5d0c5f0e-6a0b-4d8e-9a55-0f6c7e6f1f0b"}
[bus RECV] job:claim-failed cid=a89a670a {"code":"none-pending","message":"No pending job matches"}
```

The lines go to standard error, as the Rust SDK's do: a program's standard
output is its own, and a line there would be read as one of its answers. The
variable is read once, when the first line would be written. No line holds a
credential: the value of a payload's member whose name is one a credential
goes by (`token`, which is what a payload names the token a resource is cloned
by, `password`, `apiKey` and the rest of the [short list][bus-log] every bus
log keeps) is written as `[withheld]`.

## What is in the module

| Package | Holds | Generated from |
|---|---|---|
| `xynolog` | The client (`Client`, `NewClient`) and its twelve namespaces; `Cached`, `Running`, `Delegation` and `Upload`; the cache, its refresher and what it keeps (`Cache`, `CachePersistence`, `SessionStorage`, `MemoryStorage`, `CoupledBookmarks`); `Worker`, `Claims` and the held jobs; `JobDescription`; `HTTPTransport`, `HTTPContentTransport`, `Wire` and the client's own `EventBus`; signing in (`SessionFromKept`, `ResumeSession`, `SignInWithDevice`, `SignOut`, `SignInAgent`, `NewServiceToken`, with a `SecretCredential` or a `KeyCredential`) and `Session`; a person's sign-in by a page redirect (`BeginAuthorization`, `CompleteAuthorization`, `DescribeConnection`); the sign-in store (`SignInStore`, `StateDir`); `SessionSignals`, `StateUnit`, `Variable` and `Watched`; the readers of a resource (`PrimaryRepresentation`, `PrimaryMediaType`, `ResourceEntityTypes`, `DecodeRepresentation`); how a knowledge base and its principals are named (`KbDid`, `PersonDid`, `AgentDid` and the rest); `GatewayURL`; and the generated tables: the retry rules (`retry_gen.go`), the gateway's routes, headers and media-token query (`gatewayhttp_gen.go`), the environment variables a service reads (`serviceenvironment_gen.go`), the Archivist's routes and waits (`archivisthttp_gen.go`), what a caller may set of the timing (`timing_gen.go`; every row's value is `internal/timing`'s), the refresh table (`refresh_gen.go`), the telemetry names (`telemetry_gen.go`), the sign-in store's entry (`signin_gen.go`), the modes and the directory's and a file's access lists that keep the store and the launcher's state home to their owner (`owneronly_gen.go`: `OwnerOnlyDirMode`, `OwnerOnlyFileMode`, `OwnerOnlyDirAccessList`, `OwnerOnlyFileAccessList`), the OAuth clients (`oauthclients_gen.go`) and the Encoding Standard's labels (`encodings_gen.go`) | hand-written; [`protocol/definitions/tables/retry/rules.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/retry/rules.ml); [`protocol/definitions/gateway/openapi.ml`](https://github.com/xynolog/protocol/blob/main/definitions/gateway/openapi.ml)'s paths; [`protocol/definitions/tables/service_environment/variables.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/service_environment/variables.ml); [`protocol/definitions/archivist/openapi.ml`](https://github.com/xynolog/protocol/blob/main/definitions/archivist/openapi.ml)'s paths; [`protocol/definitions/tables/errors/codes.ml`][codes]; [`protocol/definitions/tables/client/timing.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/client/timing.ml); [`protocol/definitions/tables/client/refresh.ml`][refresh]; [`protocol/definitions/tables/sdk_telemetry/telemetry.ml`][telemetry]; [`protocol/definitions/schemas/sign_in_store/sign_in.ml`](https://github.com/xynolog/protocol/blob/main/definitions/schemas/sign_in_store/sign_in.ml); [`protocol/definitions/tables/sign_in_store/owner_only.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/sign_in_store/owner_only.ml); [`protocol/definitions/tables/session/oauth.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/session/oauth.ml) |
| `api` | `types_gen.go`: a Go type for every component schema of the spec, and for every record Protocol states in its tables: a registry's types (`SignedIn`, `SignInOutcome`, `KbReadVerdict`, `TabCheck`, `KbSessionStatus` and the rest), the state units' notices (`SessionEnded`, `PermissionDenied`, `KbIdentityConflict`), why a session ended (`SessionEndReason`) and the stored session (`StoredSession`); each type that holds a list its schema requires writes it as `[]` where Go holds it as nil, so a caller may leave an empty list nil. `errorcodes_gen.go`: the failure codes, from [`protocol/definitions/tables/errors/codes.ml`][codes]. `ids_gen.go`: the kinds of id, each a type made only through its kind's rule (`ParseResourceId` and the others). `union.go` and `written.go`: how a union and an object that keeps the members its schema does not name are read and written | [`protocol/definitions/gateway/openapi.ml`](https://github.com/xynolog/protocol/blob/main/definitions/gateway/openapi.ml), bundled; [`protocol/definitions/tables/identifiers/kinds.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/identifiers/kinds.ml); each component schema's `required`; the records of [`protocol/definitions/tables/client/registry.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/client/registry.ml), [`protocol/definitions/tables/client/state_units.ml`][state-units-cases], [`protocol/definitions/tables/session/cases.ml`][session-cases] and [`protocol/definitions/tables/session/stored.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/session/stored.ml) |
| `control` | The launcher's control API: each method a `Method[P, R]` and each notification a `Notification[P]`, typed by `api`'s types of their schemas, with whether a method is exclusive, what it may send, who sends a notification and the `$id` of each schema a message is read against; every row (`Methods`, `Notifications`) and the error data's schema (`ErrorDataSchema`) | [`protocol/definitions/tables/control/methods.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/control/methods.ml), through `api` |
| `schematexts` | The texts a service or the launcher validates against, each JSON as Protocol states it: the gateway's and the Archivist's OpenAPI documents (`GatewayOpenAPI`, `ArchivistOpenAPI`), the component schemas as JSON Schema draft 7 (`ServiceSchemas`), and the schemas of the control API's messages and of the stack's documents by their `$id` (`ControlSchemas`, `StackSchemas`, `StackKindSchemas`) | [`protocol/definitions/gateway/openapi.ml`](https://github.com/xynolog/protocol/blob/main/definitions/gateway/openapi.ml), [`archivist/openapi.ml`](https://github.com/xynolog/protocol/blob/main/definitions/archivist/openapi.ml), [`tables/control/methods.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/control/methods.ml) and [`schemas/stack`](https://github.com/xynolog/protocol/tree/main/definitions/schemas/stack), each with the schemas it reaches |
| `mcptools` | The tools `xynolog mcp` serves, in the order `tools/list` gives them (`Tools`), each a `Tool`: its name, title and description, the client methods it calls, its read-only and destructive hints, and its input and output schema as JSON text | [`protocol/definitions/tables/mcp/tools.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/mcp/tools.ml), with the components it names |
| `servicetables` | Every table the services keep to, each a value of `api`'s type of its own schema (`ArchivistLayout`, `JobsBudgets`, `BusReplyBounds`, `WorkerAnswerFormats`, …) | the services' tables in [`protocol/definitions/tables`](https://github.com/xynolog/protocol/tree/main/definitions/tables), through `api` |
| `bus` | The bus's channels, each typed by its payload, its request and reply operations, and the channels a transport delivers | [`protocol/definitions/tables/bus/registry.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/bus/registry.ml) |
| `state` | The state units a client's bus moves | hand-written |
| `annotations` | Reading an annotation, building one of a span or of a resource, and `Reconcile`; and the generated table of Unicode's Cased and Case_Ignorable properties (`unicodecase_gen.go`), which decide whether a capital sigma ends a word | hand-written; Unicode's [`DerivedCoreProperties.txt`](https://github.com/xynolog/sdk/blob/v0.8.5/codegen/ucd/DerivedCoreProperties.txt), by [`codegen/lib/unicode_case`](https://github.com/xynolog/sdk/tree/v0.8.5/codegen/lib/unicode_case) |
| `registry` | Several knowledge bases: `XynologBrowser`, its storage and its keys, `HttpSessionFactory`, and a person's sign-in landing on the knowledge base that answered | hand-written |
| `xynologtest` | What a consumer's tests are built on: `NewTestClient`, a real client over `FaultyTransport`, `InMemoryContent` and `StubGateway`; `NewTestSession`; `ScriptedSessions` and `SharedStorage`, for a registry; `AssertStateUnitAxioms`; and the liveness axioms | hand-written |
| `mediatypes` | The media types a knowledge base admits, and `ForExtension` | [`protocol/definitions/tables/media_types/registry.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/media_types/registry.ml) |
| `internal/readme` | The programs this page shows, each run by its tests. It is internal, so no program outside the module can import it | hand-written |

Everything generated is committed, as this repository's other generated
artifacts are. A consumer never needs a generator, and a change to the spec
shows up as a diff someone reviews. A gate in CI fails when a generated file
differs from what the spec generates.

## License

Apache-2.0. See [LICENSE](https://github.com/xynolog/sdk/blob/v0.8.5/LICENSE).

Working on the SDK itself is in [CONTRIBUTING.md](https://github.com/xynolog/sdk/blob/main/CONTRIBUTING.md).

[xynolog]: https://github.com/xynolog/sdk
[pkg-go-dev]: https://pkg.go.dev/github.com/xynolog/sdk/go
[introduction]: https://github.com/xynolog/docs/blob/main/builder/INTRODUCTION.md
[quick-start]: https://github.com/xynolog/docs/blob/main/builder/QUICK-START.md
[developer-guide]: https://github.com/xynolog/docs/blob/main/builder/DEVELOPER-GUIDE.md
[skills]: https://github.com/xynolog/docs/tree/main/builder/skills
[flows]: https://github.com/xynolog/protocol/blob/main/contract/flows/README.md
[reactive-model]: https://github.com/xynolog/docs/blob/main/builder/REACTIVE-MODEL.md
[protocol]: https://github.com/xynolog/protocol/blob/main/contract/README.md
[transport-contract]: https://github.com/xynolog/protocol/blob/main/contract/TRANSPORT-CONTRACT.md
[transport-http]: https://github.com/xynolog/protocol/blob/main/contract/TRANSPORT-HTTP.md
[cache-semantics]: https://github.com/xynolog/protocol/blob/main/contract/CACHE-SEMANTICS.md
[conformance]: https://github.com/xynolog/protocol/blob/main/conformance/sdk/README.md
[worker-contract]: https://github.com/xynolog/protocol/blob/main/contract/WORKER-CONTRACT.md
[worker-conformance]: https://github.com/xynolog/protocol/blob/main/conformance/worker/README.md
[sdk-typescript]: https://github.com/xynolog/sdk/blob/v0.8.5/typescript/sdk/README.md
[sdk-rust]: https://github.com/xynolog/sdk/blob/v0.8.5/rust/sdk/README.md
[sdk-python]: https://github.com/xynolog/sdk/blob/v0.8.5/python/sdk/README.md
[sdk-kotlin]: https://github.com/xynolog/sdk/blob/v0.8.5/kotlin/sdk/README.md
[launcher]: https://github.com/xynolog/cli/blob/main/README.md
[surface]: https://github.com/xynolog/protocol/blob/main/definitions/tables/client/surface.ml
[refresh]: https://github.com/xynolog/protocol/blob/main/definitions/tables/client/refresh.ml
[codes]: https://github.com/xynolog/protocol/blob/main/definitions/tables/errors/codes.ml
[session-cases]: https://github.com/xynolog/protocol/blob/main/definitions/tables/session/cases.ml
[resource-text]: https://github.com/xynolog/protocol/blob/main/contract/W3C-SELECTORS.md#the-text-of-a-resource
[sign-in-store]: https://github.com/xynolog/protocol/blob/main/definitions/schemas/sign_in_store/README.md
[telemetry]: https://github.com/xynolog/protocol/blob/main/definitions/tables/sdk_telemetry/telemetry.ml
[bus-log]: https://github.com/xynolog/protocol/blob/main/contract/EVENT-BUS.md#wire-format-the-bus-log
[state-units]: https://github.com/xynolog/docs/blob/main/builder/STATE-UNITS.md
[state-units-cases]: https://github.com/xynolog/protocol/blob/main/definitions/tables/client/state_units.ml
