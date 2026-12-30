# Xynolog Swift SDK

[![codecov](https://codecov.io/gh/xynolog/sdk/graph/badge.svg?component=swift-sdk)](https://app.codecov.io/gh/xynolog/sdk/components)

The Swift SDK for Apple apps and Linux services. Use it to read and write a
Xynolog knowledge base, observe changes as they happen, and delegate jobs to
workers. The SDK shares the other languages' [protocol][protocol] and
[conformance suite][conformance]. The [Developer Guide][guide] shows how
those capabilities fit together.

## Install

The package has no repository of its own to be added by yet. Take it from a
[release](https://github.com/xynolog/sdk/releases), where `<version>` is the
release's: the archive `xynolog-sdk-artifacts-v<version>.tar.gz` has it at
`swift/sdk-swift-<version>.zip`. Unzip that, and add the folder `sdk-swift` it
holds to your `Package.swift`:

```
.package(path: "/path/to/sdk-swift")
```

and add `.product(name: "Xynolog", package: "sdk-swift")` to your target's
dependencies. In Xcode, add that folder as a local package, and link the
`Xynolog` product to your target. Below 1.0 the minor number is the break. Add the
`AsyncHTTPClient` product from [AsyncHTTPClient][http-client] to targets
that create the HTTP client.

See [the pinned Swift toolchain][toolchain]
for the version used in CI. The SDK supports macOS 15 and iOS 18 or later,
and CI also runs on Linux.

You need a running knowledge base to connect to: the address of its gateway,
and a way to sign in to it.

## A first program

This program starts from a signed-in client, the `opened.client` of an
open session: [Connect](#connect) is how a program comes to one. Pass that
client and the ID of a source resource to this function. It gathers
context around the resource, asks for a summary to be generated, and waits
for the job to be complete: its `made` names the resource that was made.
Somebody has to take the job, such as a worker that generates.

```swift
func generate(
  from resource: ResourceId, using client: XynologClient
) async throws -> JobComplete {
  let context = try await client.gather.resource(resource)
  let run = try client.yield.delegate(
    GenerationJobParams(title: "Summary", storageUri: "file://summary.md", context: context))
  return try await run.completed()
}
```

## Connect

A script can sign a person in using the device grant. The issuer provides a
URL and code to show to the person. After they approve in a browser, the
session renews their tokens as needed. Pass a `KbTarget` for the gateway and
a `ResourceId` from that knowledge base to read a resource's metadata.
For a gateway at `http://localhost:4000`, build the target with
`.httpEndpoint(HttpEndpoint(host: "localhost", port: 4000, protocol: .http))`
and give it an ID and label. Your `showCode` callback can print the code's
`verificationUri` and `userCode`.

```swift
import AsyncHTTPClient
import Xynolog

func readFirstResource(
  _ resource: ResourceId, in kb: KbTarget,
  showCode: @Sendable (DeviceCode) -> Void
) async throws -> ResourceDescriptor {
  let http = HTTPClient(eventLoopGroupProvider: .singleton)
  let kept = MemorySignIn()
  let descriptor: ResourceDescriptor
  do {
    try await signInDevice(
      kb: kb, kept: kept, httpClient: http, timing: TransportTiming(), onCode: showCode)
    let opened = try await sessionFromKept(
      kb: kb, kept: kept, httpClient: http, clientTiming: ClientTiming(),
      transportTiming: TransportTiming())
    defer { opened.dispose() }
    try await opened.session.ready()
    descriptor = try await opened.client.browse.resource(resource).fresh()
  } catch {
    try? await http.shutdown()
    throw error
  }
  try await http.shutdown()
  return descriptor
}
```

`ClientTiming()` and `TransportTiming()` are the timing table's values
(`protocol/specs/src/client/timing.json`); state another member of either to
change what the client and its transport wait. Every request a sign-in or a
session makes, the issuer's included, waits what the record it is given says.
`MemorySignIn` holds the sign-in for the life of the program. To use an
existing launcher sign-in, open a `SignInStore(path:)` and pass its entry for
the knowledge base to `sessionFromKept`. A desktop or mobile app can sign in
with a browser redirect. See [Registry and state units](#registry-and-state-units).

## Signing in and managing a session

Sign-in uses the same caller-owned HTTP client. `ServiceToken` supports a client
secret or an RSA key (`CryptoExtras._RSA.Signing.PrivateKey`); `AgentToken` asks
the gateway for its DID once and keeps its last token when a renewal fails. An
account has one token in a process: the agent renews by naming the token it
holds to its `ServiceToken`, which grants another only while that token is the
one it holds, so the agent and anything else that asks that `ServiceToken` for
`authorization()` share one token, and one grant renews it for all of them.
`signInDevice` shows the issuer’s device code through its callback and keeps the
result in a `SignInKept`. `whoAmI` asks the gateway once without opening a stream.

`SignInStore(path:)` reads the launcher’s store, `signInFileName` in `stateDir`;
`entry` selects a stack. Writes hold `flock` on the sibling `signInLockName`, use
owner-only modes generated from the contract, and rename a sibling temporary file.
Unknown document members survive. `MemorySignIn` follows the same renewal rules.
`stateDir` computes the launcher’s directory from values the application supplies; it
reads no environment. Both names are generated from Protocol's
`sign-in-store/names` table.

`sessionFromKept` returns an `OpenedSession`, which owns the session and its HTTP
transport. Dispose that owner before shutting down the HTTP client. The session asks the
gateway who its token is unless it is opened with `validate: false`. Its `ready()` raises
startup task failures; `errors()` is its one stream of what went wrong: its own
`SessionError`s (a sign-in it could not check, renew, read or record, a write its storage
refused) and its transport’s failures, each said once, in the order they were met. A session
listens to its client’s transport, whatever the transport, from when it is made, and says each
failure as the transport tells it; taken first, its listener is told what the transport kept,
which is said ahead of everything the session says. Of what it
says before anyone reads `errors()`, the latest `errorsKeptForFirstReaderCount` are kept for
the first reader. The stream ends when the session ends. Disposing the
`OpenedSession` closes the client first and ends the session once the client’s closing flush
has written, so what that flush meets arrives first; what the client meets once its session has
ended is said nowhere. Startup is bounded, overlapping refusals share
one renewal, and a renewal that gets no answer, whatever failed, keeps the stored sign-in for
another attempt. The transport tells the session the token refused:
a refusal of a token the session has already replaced is given the token it holds, and renews nothing. Session token and
user state are read-only, and their sequences finish on disposal.

Use `XynologClient.fromHttp(baseUrl:httpClient:token:clientTiming:transportTiming:)`
for a short-lived program that already holds an access token. Use a session
when the program needs renewal. See [Signing in][sign-in] for the available flows.

## Eight verbs

The client's namespaces follow the [eight protocol verbs][flows].

| Verb | What it does | Example methods |
| --- | --- | --- |
| Browse | Navigate, read, and observe the knowledge base and its conversations | `browse.resource`, `browse.annotations`, `browse.conversations` |
| Frame | Define and extend the vocabulary | `frame.addEntityTypes`, `frame.addTagSchema` |
| Mark | Annotate a resource, and name a conversation | `mark.annotation`, `mark.delegate` |
| Bind | Resolve a reference | `bind.body`, `bind.initiate` |
| Gather | Assemble grounding context, and list what refers to a resource | `gather.resource`, `gather.annotation`, `gather.referencedBy` |
| Match | Search for resources and reference candidates | `match.resources`, `match.search` |
| Yield | Upload or generate a resource, add a file to one, or add a turn to a conversation | `yield.resource`, `yield.representation`, `yield.message`, `yield.delegate` |
| Beckon | Direct attention across participants | `beckon.hover`, `beckon.sparkle` |

The client also exposes `job` and `conversation`, plus `auth` and `system` when
it has gateway operations.

The calls of `frame`, `mark`, `bind` and `conversation` that record something,
and `yield.turn`, take an `instrument`, last and optional: what it was done with,
in the caller's own word.
It is a list of `Instrument`s, each with a `name`, and maybe a `provider`, a
`version` and `settings`. Who did it is never sent: the knowledge base names the
maker, a person or software alike, from the account that made the call. A file
that also imports `OpenTelemetrySdk`, which has an `Instrument` of its own, writes
`Xynolog.Instrument`.

## Conversations

A conversation is turns, each a message and the turn it comes after, so two
turns after one are two branches. A message is a resource, which people and
software annotate and refer to as any other. The caller makes the ids: a
conversation begins with its first turn, and a message sent again under one
turn's id is that turn.

```swift
func converse(
  in conversation: ConversationId, asked: TurnId, answered: TurnId, run: RunId,
  question: ByteSource, instructions: ByteSource, answer: ByteSource, using client: XynologClient
) async throws {
  // A conversation begins with its first turn.
  _ = try await client.yield.message(
    conversationId: conversation, turnId: asked,
    data: PutMessageRequest(name: "Where does it begin?", file: question, format: "text/markdown")
  ).completed()

  // What a model is given is recorded before the model is asked.
  let given = try await client.yield.givenText(
    PutGivenTextRequest(madeAs: .instructions, file: instructions)
  ).completed()
  let model = [Instrument(name: "gemma3:27b")]
  try await client.conversation.startRun(
    conversationId: conversation, runId: run, answersTurnId: asked, shownFromTurnId: asked,
    givenResourceIds: [given.resourceId], instrument: model)

  // Its answer is a turn after the question, and ends the run.
  _ = try await client.yield.message(
    conversationId: conversation, turnId: answered,
    data: PutMessageRequest(
      name: "In the hills", file: answer, format: "text/markdown", priorTurnId: asked, runId: run,
      instrument: model)
  ).completed()
}
```

A run is one time a model is asked. `conversation.startRun` records what it is
given and shown before it is asked, `conversation.callTools` each tool it calls
before that is run, and `conversation.returnTool` what came of the call. The turn
that has its answer ends the run, and `conversation.endRun` ends one that has
none. A call's `ToolArguments` are any JSON its tool takes, sent as they are.
`yield.turn` adds a turn whose message is a resource the knowledge base has
already, and `mark.nameConversation` names the conversation.
`browse.conversations`, `browse.conversation` and `browse.conversationRun` are
[live queries](#live-queries) as the others are. No event says that a run called
a tool, so a run is read again when it ends.

## Live queries

Use a live query to keep a view up to date while other participants write.
This example receives each state until the caller cancels or disposes the
client.

```swift
func watchResource(
  _ resource: ResourceId, using client: XynologClient,
  show: (CacheState<ResourceDescriptor>) -> Void
) async {
  for await state in client.browse.resource(resource) {
    switch state {
    case .pending: show(.pending)
    case .ready(let resource): show(.ready(value: resource))
    case .failed(let error): show(.failed(error: error))
    }
  }
}
```

Iterate a live query's `Cached` sequence for `CacheState.pending`,
`.ready(value:)`, and `.failed(error:)`. Iterating a resource-scoped query holds
the resource's event subscription until iteration ends. Call `fresh()` to ask
the service directly and share its answer with observers. Disposing the client
ends the sequences.

Pass `CachePersistence(storage:kbId:personKey:)` (the key from `personKey(_:)`)
as the client's `persistence` option to keep resource details, annotations, and
vocabulary in application-provided `SessionStorage` for one person. Each kept
query is one document under `xynolog.cache.<kbId>.<personKey>.<query>`, in the
form every Xynolog SDK reads, so a client in another language finds what this
one kept. The first observation shows the saved value while asking for a
current one. Where the stream was is kept under
`xynolog.lastEventId.<kbId>.<personKey>`, and the HTTP transport resumes each
resource scope from it; it is written beside a cache's document only while
nothing kept is still being fetched or saved. Disposal flushes pending settled
values. A registry's session keeps for the person once its stored sign-in names
them, and forgetting that sign-in, however it is forgotten, signing in again
included, deletes what was kept. A session the SDK builds, `sessionFromKept`
with a storage too, writes only while the sign-in it holds names its person; a
client you construct with a `CachePersistence` of your own writes unchecked.

## Delegated work and workers

`gather.annotation` and `match.search` return a lazy `Running<T>`. Await
`completed()` for its result, or use `for try await` for its reports and final
value. Each operation has one consumer; constructing it or its iterator sends
nothing. Cancellation, leaving a loop, or `dispose()` stops its owned work.
Closing the client ends an unfinished operation with `bus.closed`.

A job is something asked of anybody. Somebody takes it, a person or a worker,
and only whoever holds it ends it. `mark.delegate`, `yield.delegate` and
`yield.delegateAnchoredText`, which asks for a file to be read for its
[text](#a-pdfs-text), each ask for a job and follow it. Each takes the
`askedOf` whom the job is asked of, and asks anybody without one.

The `Delegation` they return gives the `Job` itself, as the queue has it: as it
was asked for first, then at each change, and as it ended last. `completed()`
returns just the `JobComplete`, whose `made` says what the record has for the
job. A job that waits again after a failure is given as that, with its
`lastAttempt`. One that failed or was cancelled is given, and then the follower
fails with a `DelegatedJobError`, which has the job's `jobId` and
`failureClass`. A follower waits for as long as its job does, for whoever has it
may be a person. Cancelling the follower stops observing and leaves the job as
it is: `job.cancel` asks for the job itself to stop.

The follower is told how its job goes by `job:announce`. It asks for the job's
status only where it may have missed something: the stream opened again after a
drop, an announcement was refused, or the queue let go of the job. It has one
request out at a time. An ask that fails is made again after `jobAskAgainMs`
only when `retryRules.follow` names its code. Any other failure ends the
follower with that error, a `DelegationFailure`, and leaves the job as it is.

`job.create` asks for a job, a `JobDescription`, and answers with it, for a
caller that need not follow it. `job.status` gives a job as the queue holds it,
whose case is its status, and `job.list` one page of the jobs the queue has, the
ended among them, oldest first: a page begins `after` the `next` of the one
before, and the last has none. `job.announce` is every announcement of a job, a
typed listener that starts when asked for. `jobDescription(_:)` reads from a job
what it asks for, a `JobRequest`.

`job.take` takes a job that waits, and `job.complete` and `job.release` end the
attempt of whoever holds it, so a person can hold a job too, or a program that
takes one by hand. Each is answered with whether it was `accepted` and the `job`
as it stands: somebody who comes too late is told who has it, and nothing fails.
What they make for a job names it: a `MarkAnnotationRequest` and an upload each
have a `jobId` and an `attempt`, the `id` in the job's `metadata` and its
`attempt`. `job.workers` gives the accounts whose programs take jobs, with what
each of their workers accepts, and `browse.profiles` everybody the knowledge
base knows by name, for whoever is to ask somebody.

### A worker

A program makes a `Worker` for each of its loops, once, when it starts. A
`Worker` is what it accepts, a list of `JobFilter`, each the `mark` jobs of one
motivation, or the `yield` jobs that yield a resource, or the text of a file of
one media type. It has the `engine` it does them with, where it has one, and
that engine's `limits` once they are known. Iterate `client.job.claim(worker)`
to be given the jobs it comes to hold, one at a time. A `Worker` outlives the
client it was given to: a program that makes a new client, as after a new
sign-in, gives it the same `Worker`, and an end that was not answered is said
again before the worker claims.

- **Its transport names `jobClaimChannels`**, and `jobCommitChannels` as well
  when it writes annotations. Over a transport that does not name the first, the
  worker is refused once, as `busUnsubscribed`, and claims nothing.
- **It says who works here first.** Before any of its workers claims, a client
  tells the queue which workers its program runs. It says so again when its
  stream opens again, when a worker is given to it or stopped, and when
  `setLimits(_:)` states a limit. The answer is what those workers hold. A job
  that a killed run of the program left is ended then, as a failure that may be
  tried again.
- **It claims when it is idle**: once the queue has that list, each time the end
  of a job is answered, and when a job it accepts is announced as waiting. An
  announcement its transport refused wakes it as a matching one does.
- **A job whose params are not its job type's is never handed out.** They are
  read as `MarkJobParams` for `mark` and `YieldJobParams` for `yield`, and a job
  with a fault in them is failed at once as deterministic, naming the first. The
  worker goes on claiming.
- **A held job is its verb's.** Cast it to `HeldMarkJob` or `HeldYieldJob` to
  read its params as the worker read them, its `description`, and to complete it
  with that verb's result. A held `yield` job that generates is anchored to the
  annotation its context is focused on.
- **An end is said until it is answered.** `complete`, `fail` and `release`
  return a `JobReply`: `accepted`, whether the attempt ended as was said, and
  the `job` as it stands. `accepted` is false when the job was not this worker's
  to end. An end the queue refuses for what it says, such as a result that is
  not the job's, is said once more as a failure, and the call throws that
  refusal.
- **`fail` says what went wrong, and the queue decides what follows.** It takes
  the error, and a `JobFailure`: the failure's class where it is known, and the
  units finished. The queue tries a `deterministic` failure and a `withheld` one
  no more. The `job` of the answer shows which it was: it waits again, or it has
  failed.
- **`release` gives the job back.** It waits for somebody again, with the units
  `reached`, and no try is spent.
- **A stop is signalled.** `cancelled` turns true when somebody asks for the
  held job to stop, and when the queue does not have it held in this attempt.
  The work stops where it can and calls `release`: the job is cancelled then,
  where that was asked. Work that is done already is completed.
- **A job is never left.** One whose last reference goes with no end said is
  failed. `await claims.stop()` gives back the job the worker still holds, and
  waits for an end that is being said. Call it before disposing the client.
- **Each act says what it was done with.** `commit`, `complete`, `fail` and
  `release` take an `instrument`, last and optional, such as
  `[Instrument(name: model, provider: provider)]`. A worker states it on each
  `commit`, on the upload of what a `yield` job made, and on the end. None is
  kept for the next call, and an end the SDK says of itself carries none. The
  worker signs nothing else about itself: the knowledge base names it.

`claims.refused()` says each claim, and each list of the workers, that was
refused for a reason other than nothing pending, and `claims.stalled()` each
held job that showed no activity for longer than `heldJobStallMs`, once for each
job: no progress, no checkpoint and no commit. Of what each says before anyone
reads it, the latest `errorsKeptForFirstReaderCount` are kept for its first
reader. Both end when the claims end. `claims.vitals` is what the worker can say
of itself: when it last heard of a job that waits, was given one, was active and
ended one, the job it holds, and how many it has completed.

A held job's `commit` sends its batch as `mark:commit`, citing the job
and the attempt, and returns once the record says it has it. When no answer comes, or one that cannot
be read, it sends the same batch again, for up to two minutes: an annotation is
recorded once, by its `id`. A commit the record refuses fails at once. One that
fails for want of an answer throws the failure of its last sending, and the
record may hold the batch all the same. One still waiting when the job is
ended, or when the worker stops, fails as `busClosed`: neither waits for it.
To abandon one, cancel the task that awaits it. A batch of no annotations sends
nothing.

## Registry and state units

Use `newXynologBrowser` with a `SessionStorage` and an `HttpSessionFactory`
to remember knowledge bases, activate a session, and keep open resources
for each knowledge base. `beginSignIn` returns the issuer URL for the
authorization-code flow with PKCE. Pass the redirect callback to
`completeSignIn` to exchange the code, confirm which knowledge base answered,
and activate it.

The registry is the one reader of each session's `errors()`, from the first
thing the session said. It says each of the session's own `SessionError`s on
its own `errors()`. A refusal for lack of permission is said through the
session's `SessionSignals.permissionDenied`, with the refusal's message. A
refusal for want of a valid token is renewed by the transport that met it, and
the registry does nothing with it. A `SessionFactory` reads none of them, so a
session from a factory you write is read the same way. Its `errors()` are
`SessionError`s: besides each session's own, a session it could not build or
whose sign-in it could not read as it activated (`session.construct-failed`),
and a change of its storage it could not read (`session.auth-failed`, with the
knowledge base whose sign-in changed, or none). What its own work otherwise
fails with, a write a session's arrival could not make among it, it says
nowhere; `close()` raises the first of what it said or its work failed with.

State units expose read-only `Watched` values for a viewer or application.
Use `MarkStateUnit` to compose annotations and follow the job delegated for them,
`YieldStateUnit` for the job of a generation, `GatherStateUnit` for annotation and resource
context, and `MatchStateUnit` for searches requested on the local bus.
`JobsStateUnit` follows every job of the knowledge base, or of one resource,
whoever asked for it. `BeckonStateUnit`, `HoverDwell`, and `SearchPipeline`
hold attention and search input. `SessionSignals` carries session notices.
`Cache` offers the same read-through queries for app data, with an optional
`StoragePersister`.

Call `dispose()` on a state unit to cancel its work and finish its streams.
The app owns the client it handed the unit. Await `XynologBrowser.close()`
to end the active session and wait for registry work before shutting down
the HTTP client.

## Building annotations

Annotation readers accept every generated body, target and selector variant.
`reconcile(text:quoted:)` finds a model's quote and returns the resource's own
words and context as a `ReconciledSpan`, whose case is how it was found; only
`fuzzyMatch` carries a `matchQuality`. Offsets count Unicode scalars.
`TextSpan(_:)` makes it the span an `OfSpan` carries. `annotationOfSpan` takes an
`OfSpan` whose `Spanned` text is either plain text or a PDF's `AnchoredText`.
It checks the span before building position/quote selectors or PDF rectangles.
`annotationOfResource` builds an annotation of the whole resource. Both builders
derive the same deterministic annotation ID as the other SDKs. Refused spans
throw `SpanRefusedError` with a generated error code. The knowledge base sets who
made an annotation and what with, and refuses one sent with a `creator`, a
`generator`, a `wasAttributedTo` or an `instrument` of its own.

## A PDF's text

A PDF is annotated through its anchored text, its text with the place of each word, which is kept as
one of the PDF's files. `browse.resourceAnchoredText(_:)` asks for that file by its media type and
unpacks it: which file it is, the knowledge base says.
The words are found in its `text`, and `textUnder(_:_:)` gives the ones under a rectangle a person
drew. `pdfFragment(_:)` writes the `FragmentSelector` that holds such a rectangle, and
`pdfRectangle(_:)` reads one back, or gives nil where a selector finds none.

An anchored text may not be there yet, and reading it never waits for one. The `AnchoredTextAnswer`
is `.extractedText`, `.extractionDeclined`, which says why there is no text to read, or
`.anchoredTextAbsent` when nobody has added one. `yield.delegateAnchoredText(resourceId:params:)`
asks for the file to be read, and its follower ends when the text is there. A program that has
read a file itself adds its text with `yield.anchoredText(resourceId:data:)`, an upload too: a
`PutAnchoredTextRequest` says which bytes it was read from, its `contentChecksum`, and, where those
have a text already, which one it `replaces`. A resource whose bytes are its text, such as a Markdown
file, has no anchored text and needs none.

A program that holds such a file already unpacks it itself, with `unpackAnchoredText(_:)`.

## A span of a recording

An annotation of audio or video is of a span of it, and its anchor is a `FragmentSelector`.
`mediaFragment(start:end:)` writes the one of a span in seconds, each rounded to the millisecond, or
gives nil where there is no span to write, such as one that ends where it starts. `mediaPart(_:)`
reads one, and gives nil where it finds nothing. A `MediaPart` has the `start` and the `end` of a
span, whose `end` is nil where the recording's end is its own, and the `region` of a video's picture
where the selector states one. A PDF's `FragmentSelector` has another syntax, so the `anchoring` of a
resource's media type says which reader its selectors take: `.mediaFragment` for this one, and
`.spatial` on a PDF for `pdfRectangle(_:)`.

## Media types

Media-type helpers read generated registry rows, including clone formats,
storage filenames, extension aliases, and whether a format's text is decoded
or derived. Shared annotation, offset and media-type cases run in the unit suite.

## Testing a consumer

Link `XynologTesting` in a test target. Use `ScriptedTransport` for typed
requests and frames, `createTestSession` for a real session over a scripted
transport, and `ScriptedSessions` with `SharedStorage` for registry tests.
Each takes the test's `ClientTiming` and `TransportTiming`, as the real
session factory does: the testing kit builds no timing of its own.
`assertLivenessAxioms` checks outputs, settlements, and retry budgets over
repeatable fault schedules. `assertExactlyOnceDelivery` checks event order
and count across interleaved writes and connection transitions.
`ScriptedTransport` is given its global channels as an HTTP transport is, and
delivers only those, and a resource-scoped frame only while its resource is held:
a test of a full client gives it `bridgedChannels`, and a worker's test
`jobClaimChannels`. As a gateway relays a frame, it delivers what is emitted
through it, and each request before its reply, in the trace it was sent under,
when its stream names the channel; a request its schedule rejects is not
delivered. Each frame it carries arrives as one the HTTP transport receives
does, its arrival marked in a `bus.recv:{channel}` span: a reply, sent under
no trace, is delivered in the trace its arrival began when the installed tracer
records that span, so a job held over it is in that trace. It keeps no
deadline: a dropped reply never comes, and the client's bus fails the request
at its own. `fail(_:)` tells a `TransportError` to each listener of its
failures, as a transport does of a request the gateway refused, so a session
made over it says it on its `errors()`; one reported before anyone listens is
kept for the first listener. A `LivenessSpec`'s `timeout` is the
time its composition gives a bus request, so its `setup` builds the client with
that many milliseconds as its `ClientTiming`'s `busRequestTimeoutMs`.

Every maker that waits takes a `clock:` (any `Clock` whose duration is
`Duration`, `ContinuousClock()` when none is given), and every maker that backs
off takes a `random:` generator (`SystemRandomNumberGenerator()` when none is
given). What a maker makes keeps its clock and generator: a client's namespaces,
caches and state units, a session's renewals, a registry's sign-ins. Hand the
SDK a `TestClock` and call `advance(by:)` to end its reconnect backoff,
deadlines, debounces, renewals and polls when a test says, and hand it a
generator whose draws are fixed to make each jitter the same on every run.
The sleepers an advance wakes wake earliest first and, at one instant, in the
order they slept.

## Transports, the bus, and telemetry

`XynologClient.fromHttp(baseUrl:httpClient:token:clientTiming:transportTiming:)`
constructs the HTTP client surface. `XynologClient(transport:gateway:content:timing:)`
takes another `Transport`, with
`auth` and `system` present only when a `GatewayOperations` is supplied. The client hands the
transport its own bus with `bridgeInto(_:)`, and the transport publishes there what it delivers, by
`EventBus.receive(_:)`: a request's reply before the request is answered. Browse
content and annotation list reads and Yield uploads use the supplied `ContentTransport` or the
client transport itself when it conforms. An upload's bytes are a `ByteSource`: `.held(url)`, a file
at a file URL, which each sending opens, reads from its first byte, and closes, its length the
size it has when the upload begins, which every sending states; or `.produced(open:length:)`,
opened afresh for each sending of them, with their length when it is known.
`byteSourceOf(data)` is produced bytes held whole in memory.

A resource can hold several files, its representations, and each one's `rel` says what it is for.
Its `.display` is its content: the file it is created with, and what a reader shows. Further files
come with it, as `PutBinaryRequest.representations`, or later, by
`yield.representation(resourceId:data:)`, each a `PutRepresentationRequest` whose `rel` is an
`AddedRepresentationRole`, such as `.source`, what the display was made from.
`PutBinaryRequest.instrument` says what the display was made with, and each
`PutRepresentationRequest.instrument` what its own file was.
`browse.resourceRepresentation(_:checksum:)` and `browse.resourceRepresentationStream(_:checksum:)`
read the display, or the representation whose `checksum` they are given.
What is given an address and nothing else, such as a media player or a download link, opens a file
by the `url` that `auth.mediaUrl(resourceId:checksum:)` gives. It opens the one file of the resource
that has the `checksum`, to whoever holds it, for its `expiresInSeconds` from when it was asked for:
give the player a new one before then.
`primaryRepresentation(_:)` gives a `ResourceDescriptor`'s display, and `primaryMediaType(_:)` that
display's media type: nil for a resource with no display, since no other representation stands in for
it. `resourceEntityTypes(_:)` gives the entity types it states, none when it states none.

An `Upload` is awaited with `completed()` for what the knowledge base answered, the resource
created or the representation added, and iterated for its `UploadProgress`: `started`, `progress`
as its files' bytes are sent, all in one count, each with their size when every source states its
length, and `finished` with the resource. An upload that fails throws to its awaiter and reports no
`finished`; one with a source that fails, or gives other than the length it states, is not sent
again and throws `TransportError` `.error` with the source's error as `cause`. An upload that got no
answer, or a status that promises recovery, is sent once more when sending it twice does no more
than sending it once: one of a resource or of a file carries an `Idempotency-Key`, and a message's
path names its turn. A text a model is given has neither, so it is not sent again: a program that
wants it sent again uploads it again, and the same text is one resource.

Custom content transports supply `getAnnotations(_:)` for the live annotation list, and
`getConversation(_:)` and `getConversationRun(conversation:run:)` for the live conversation and run.
The client implements every namespace method: vocabulary writes, binding,
attention, authentication/status, annotation writes, asking for, taking and
ending jobs, their status, lists and announcements, the workers and the
profiles, gather/search operations, delegation, uploads and cloning,
conversation turns and runs, and Browse history, directory, knowledge-base,
navigation, graph, decoded and anchored text, and binary reads. Browse also
offers live resource details, annotations, event history, resource lists,
conversations and their runs, engines with limits, entity types and tag schemas.
Match offers live resource search results, and Gather offers live incoming
references, each an annotation's or a conversation's.

`client.wire` sends typed generated `Channels` and `Operations`. A request has,
from the call, its emit included, `busRequestTimeoutMs` (of the `ClientTiming`
that `XynologClient(timing:)` takes, as a `Bus` made without a client takes one
too), or the `timeoutMs:` its caller gives, on the client's clock and over any
transport, to be answered; then it fails as `busTimeout`, and an emit still in
flight is given up, with no attempt after it. A worker's list, its claim and
each time it says an end wait its `ClaimOptions.jobClaimTimeoutMs` the same way,
and each sending of a held job's commit its `markCommitTimeoutMs`, or what is
left of the commit's time, which is twice that. `markCommitAgainMs` is how long
a commit waits after a sending that did not time out before the next. `frames`
on a `ScopedChannel` requires a resource and holds that resource only while the
read is alive. Breaking, cancellation, completion or disposal releases the hold.
A `Typed` sequence gives `Heard.delivered` with its original `ReceivedFrame`,
decoded payload and principal, or `Heard.refused` with a `FrameRefusal` in place
of a frame its transport refused or whose payload is not its channel's. A
refusal names the channel, the way from the frame to its first fault (such as
`payload.resourceId`) and why, holds the payload as it came, and leaves later
frames readable. A payload holding a number no double holds (`1e400`) is refused
by the transport at that number's member, and its refusal holds no payload,
since none can be given as it came. A request whose reply its transport refused
fails at once. A second iterator is refused. Channel construction and payload
mismatches are also checked by the compile-refusal suite.

A service answers each request of an operation it holds with
`wire.answer(operation, heard) { request in … }`, as Protocol's
bus/answer-cases.json states: what the handler returns goes on the result
channel, and a `CommandError` it throws, or any other error as a
`CommandError` with its message, on the failure channel, under the request's
correlation id. A refusal is answered with its first fault when someone can be
told, and is never handed to the handler.

`client.bus` is the client's own bus: local signals stay local, while received
wire frames are bridged into it. Every listener starts when asked for and keeps
every subsequent event. `dispose()` cancels the bridge, disposes the transport
once and finishes listeners. Custom transports can supply read-only state via
`Watched(initial, updates:)`, events via `Events`, and scoped release via
`ResourceHold` without a concurrency escape. A transport's
`request(operation:payload:)` keeps no deadline: the bus that asks keeps it, and
gives a request up by cancelling its task, which the transport ends.

The HTTP transport uses the caller's AsyncHTTPClient `HTTPClient` for every request. Its default proxy setting is `nil`; it does not read proxy environment variables. Callers configure trust and proxies on that client and shut it down after disposing the transport. The SDK reads only `XYNOLOG_BUS_LOG`.

`HttpTransport` is always given the global channels its stream names, and assumes none of its own: a full client's transport is given `bridgedChannels`, which `XynologClient.fromHttp` and `sessionFromKept` pass. A request whose reply channels it was not given fails at once as `bus.unsubscribed`. It exposes connection state, independent lossless `frames` sequences of `Carried` (several channels can share one ordered sequence), scoped holds, correlated requests, uploads and content reads. `dispose()` synchronously cancels owned work and finishes sequences. A second iterator on an events, upload or content stream throws `MultipleConsumers`. Each frame is held to `BusFrame`: one it allows is `Carried.frame`, one it does not that names its channel's readers is `Carried.refused`, and anything else is a failure. Each failure a transport meets (a refusal, a request the gateway never answered, a line no reader can read) is told to every listener taken with `tellFailures(to:)` before the call that met it returns, so in the order met; the first listener is told at once the latest `errorsKeptForFirstReaderCount` met before it came, and one taken after the transport is disposed is told nothing. A listener must not wait. Incoming trace carriers are lifted out of payloads into `ReceivedFrame.trace`; a frame sent under none states the trace of its `bus.recv` span when the installed tracer records it, and none otherwise. An application continues a trace it holds, a frame's `trace` or a held job's, with `continuing(_:_:)`: `try await continuing(job.trace) { … }` runs its body with that trace active, so a span begun in it is the trace's child. The trace is read as W3C trace context, whatever propagator the process installed, or none; with no trace, or one W3C does not read, the body runs in the context it was called in. OpenTelemetry's API is the library's only telemetry dependency; the application selects its provider and exporters.

Working on the SDK itself? See [CONTRIBUTING.md](https://github.com/xynolog/sdk/blob/main/CONTRIBUTING.md).

[protocol]: https://github.com/xynolog/protocol/blob/main/contract/README.md
[conformance]: https://github.com/xynolog/protocol/blob/main/conformance/sdk/README.md
[guide]: https://github.com/xynolog/docs/blob/main/builder/DEVELOPER-GUIDE.md
[http-client]: https://github.com/swift-server/async-http-client
[toolchain]: https://github.com/xynolog/sdk/blob/v0.8.6/swift/sdk/.swift-version
[flows]: https://github.com/xynolog/protocol/tree/main/contract/flows
[sign-in]: https://github.com/xynolog/docs/blob/main/builder/SIGN-IN.md
