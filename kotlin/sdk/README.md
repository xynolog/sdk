# Xynolog Kotlin SDK

[![codecov](https://codecov.io/gh/xynolog/sdk/graph/badge.svg?component=kotlin-sdk)](https://app.codecov.io/gh/xynolog/sdk/components)

The Xynolog SDK for the JVM: one artifact, written in Kotlin, which Java programs call as first-class consumers. Every program below is a file the build compiles and runs (`src/test/kotlin/xynolog/readme`, `src/fromJava/java/xynolog/readme`), held to this page word for word.

## Install

The SDK is `org.xynolog:xynolog`. It is not on Maven Central yet. Take it from a [release](https://github.com/xynolog/sdk/releases): the archive `xynolog-sdk-artifacts-v<version>.tar.gz` has its files in `kotlin/`. Put them in the folder `org/xynolog/xynolog/<version>` of a folder of your own, and name that one as a repository, beside Maven Central for what the SDK depends on. With Gradle:

```kts
repositories {
    maven { url = uri("file:///path/to/that/folder") }
    mavenCentral()
}

dependencies {
    implementation("org.xynolog:xynolog:<version>")
}
```

With Maven:

```xml
<repository>
  <id>xynolog</id>
  <url>file:///path/to/that/folder</url>
</repository>

<dependency>
  <groupId>org.xynolog</groupId>
  <artifactId>xynolog</artifactId>
  <version><version></version>
</dependency>
```

`<version>` is a release's. Below 1.0 the minor number is the break, so take releases up to the next minor. Gradle says so with a prefix, where `<minor>` is a release's version without its patch number:

```kts
implementation("org.xynolog:xynolog:<minor>.+")
```

Maven says so with a version range in place of the version, `[<version>,<next minor>)`, where `<next minor>` is the first release of the minor after it: the bracket takes `<version>` in, and the parenthesis leaves `<next minor>` out.

It runs on Java 25 or later.

## A first program

Connect to a knowledge base and say its name. Run it with the gateway's URL and a current access token: [Signing in](#signing-in) is how a program comes to hold one, and [Connecting](#connecting) says what each part of the client is. The program closes the client, then the transport it made.

<!-- readme: a-first-program -->
```kotlin
import kotlinx.coroutines.flow.MutableStateFlow
import xynolog.ClientTiming
import xynolog.TransportTiming
import xynolog.XynologClient
import xynolog.channels.BRIDGED_CHANNELS
import xynolog.http.HttpContentTransport
import xynolog.http.HttpTransport

suspend fun main(args: Array<String>) {
    val (baseUrl, token) = args
    HttpTransport(baseUrl, MutableStateFlow(token), BRIDGED_CHANNELS, TransportTiming()).use { transport ->
        XynologClient(transport, HttpContentTransport(transport), transport, ClientTiming()).use { client ->
            println(client.browse.kb().name)
        }
    }
}
```

## Connecting

A client of a knowledge base, over HTTP, signed in with a token. A transport is always given the channels its stream names on no scope, and assumes none of its own: a full client gives it `BRIDGED_CHANNELS` (`xynolog.channels`; `ChannelsKt.getBRIDGED_CHANNELS()` from Java), the channels every client hears and every operation's replies. In Kotlin:

<!-- readme: connect -->
```kotlin
val transport = HttpTransport(baseUrl, MutableStateFlow(token), BRIDGED_CHANNELS, TransportTiming())
val client = XynologClient(transport, HttpContentTransport(transport), transport, ClientTiming())
```

In Java:

<!-- readme: connect-java -->
```java
HttpTransport transport = new HttpTransport(baseUrl, StateFlowKt.MutableStateFlow(token), ChannelsKt.getBRIDGED_CHANNELS(), new TransportTiming());
XynologClient client = new XynologClient(transport, new HttpContentTransport(transport), transport, new ClientTiming());
```

Closing the client ends what it runs and its own bus; whoever made the transport closes it.

A transport keeps a `TransportTiming` and a client a `ClientTiming`: the waits of client/timing.json that a caller may set, each the table's value unless the caller states another (`ClientTiming(busRequestTimeoutMs = 60_000)`). Each is required wherever it is taken, and the SDK makes neither, so what a caller states bounds every request the table says it bounds. Every part that makes a request takes the transport's: `HttpTransport`; `sessionFromKept` and `HttpSessionFactory`, with the client's; `signInDevice`, `signOut` and `renewKept`; `beginAuthorization`, `completeAuthorization` and `beginSignIn`; `completeSignIn` and `describeConnection`, with the client's; and `ServiceToken` and `AgentToken`. A bus takes the client's: a request of `client.wire`, or of a `Bus` made over a transport, waits its `busRequestTimeoutMs` unless the call states a deadline of its own.

## Signing in

- **The sign-in store** (`xynolog.signin`): `SignInStore` is the launcher's `tokens.json`, so a program and `xynolog login` share their sign-ins. `stateDir` says where it is from the directories the application hands in; the SDK reads no environment variable for it. `MemorySignIn` keeps a sign-in for the life of the process. `renewKept` renews a kept sign-in at its issuer against what is kept then, so another program's renewal or sign-out in between stands.
- **Its lock:** every writer of the store takes `flock` on `tokens.lock`, and on Windows `LockFileEx` on its one byte, as protocol/definitions/tables/sign_in_store/names.ml states them. The JDK's own file lock does not exclude `flock` on Linux, so the store calls `flock` through the foreign-function API. An application that uses the store enables native access for it, or the JVM warns when it is first taken:

  ```bash
  java --enable-native-access=ALL-UNNAMED -jar app.jar
  ```

- **A person** signs in from a process with no browser through the device grant: `signInDevice(kb, kept, timing) { code -> ... }` shows the code, and keeps the sign-in once it is approved. `signOut(kept, timing)` revokes it at the issuer and forgets it.
- **A service** signs in as itself with `ServiceToken(credential, timing)`, proving itself with its client secret (`SecretCredential`) or with a key (`KeyCredential`). With a key, each grant carries an assertion signed for it alone (RFC 7523, `private_key_jwt`), which the issuer checks with the public half registered on the client, and no secret is sent. A worker signs in by key: the launcher hands it its client id in `XYNOLOG_OIDC_CLIENT_ID` and its RSA key as PKCS#8 PEM in `XYNOLOG_OIDC_CLIENT_KEY`, and the worker reads them itself, into `ServiceToken(KeyCredential.fromPem(issuer, clientId, pem), timing)`. A PEM that is not an RSA key in PKCS#8 throws `IllegalArgumentException`, which never says the key.
- **An agent** is an account, as a person is: `AgentToken` signs it in with its account's token, learns the DID the gateway names it by from `GET /api/users/me`, and renews when the token is due and at once when the gateway refuses it, by naming the token it holds to its `ServiceToken`, which grants another only while that token is the one it holds. An account has one token in a process: an agent and anything else that asks its `ServiceToken` for the account's `authorization()` share it, and one grant renews it for all of them. A transport takes the agent as its token and its refresher. An agent whose renewal fails keeps the token it has and tries again.

## The verbs

A client's namespaces are the protocol's eight verbs, and four of its own:

| Namespace | What it does |
|---|---|
| `frame` | the vocabulary: what kinds of things exist |
| `browse` | reads, as live queries, conversations among them, and this viewer's own signals |
| `mark` | annotations, naming a conversation, and annotating a resource delegated as a job |
| `bind` | linking a reference to what it refers to |
| `gather` | the context a model is given, and what refers to a resource |
| `match` | searching, for what a reference could refer to and for resources |
| `yield` | creating resources, adding files to them and turns to a conversation, and, delegated as a job, generating a resource or reading a file for its text |
| `beckon` | attention: driving the other participants' viewers |
| `job` | jobs: asking for one, taking one, and completing, releasing or cancelling it; its status, the list of those the queue has, and each change of one; who works here, and claiming work |
| `conversation` | a model run over a conversation: what the model is given, each tool it calls, and a run that ends with no answer |
| `auth`, `system` | who is signed in, an address that opens one file by itself, and what the knowledge base says of itself |

Kotlin calls a `suspend` member and collects a `Flow`. Java calls the member's twin that returns a `CompletableFuture` (`awaitFuture`, `…Future`) and reads a stream as a `java.util.concurrent.Flow.Publisher` (`asPublisher()`). `yield` is no keyword in Kotlin; Java calls it as `getYield()`.

The calls of `frame`, `mark`, `bind` and `conversation` that record something, `yield.turn`, and `take`, `complete`, `release` and `cancel` of `job`, take an `instrument`, last and optional: what it was done with, such as a model, a text extractor, an application or a pen, each an `Instrument` with a `name`, and maybe a `provider`, a `version` and `settings`. It is your own word, which the knowledge base records beside who acted, and never checks. Each call says its own, and none is kept for the next. Who acted is never sent: the knowledge base names them, a person or software alike, from the account that made the call. Java, which sees no default, passes `null` for no instrument.

## Gathering, then delegating

Gather the context around an annotation, and hand it to a `yield` job that writes a summary, following the job as it goes. In Kotlin, collecting a delegation gives the job as it stands after each change, the complete job last. A job's `made` says what was made for it, by the record:

<!-- readme: gather-then-delegate -->
```kotlin
val context = client.gather.annotation(resource, annotation).await().response
val params = GenerationJobParams(title = "A summary", storageUri = "file://summary.md", context = context)
client.yield.delegate(params).collect { job ->
    when (job) {
        is JobRunning -> println("under way: ${job.progress}")
        is JobComplete -> println("made ${job.made}")
        else -> {}
    }
}
```

In Java, a model is made through its builder, and awaiting a delegation gives the job once it is complete; a job that does not complete fails the future:

<!-- readme: gather-then-delegate-java -->
```java
GatheredContext context = client.getGather().annotation(resource, annotation, null).awaitFuture().get().getResponse();
GenerationJobParams params = GenerationJobParams.builder("A summary", "file://summary.md", context).build();
JobComplete done = client.getYield().delegate(params, null).awaitFuture().get();
System.out.println("made " + done.getMade());
```

## A PDF's text

A PDF is annotated through its anchored text, its text with the place of each word, which is kept as one of the PDF's files. `client.browse.resourceAnchoredText(resourceId)` asks for that file by its media type and unpacks it: which file it is, the knowledge base says. The words are found in its `text`, and `xynolog.annotations.textUnder` gives the ones under a rectangle a person drew. `pdfFragment`, in the same package, writes the `FragmentSelector` that holds such a rectangle, and `pdfRectangle` reads one back, or gives null where a selector finds none.

An anchored text may not be there yet, and reading it never waits for one. The answer is an `ExtractedText`, an `ExtractionDeclined` that says why there is no text to read, or an `AnchoredTextAbsent` when nobody has added one. `client.yield.delegateAnchoredText` asks a worker to read the file, and its follower says when the text is there. A program that has read a file itself adds its text with `client.yield.anchoredText`: a `PutAnchoredTextRequest` says which bytes it was read from, its `contentChecksum`, and, where those have a text already, which one it `replaces`. A resource whose bytes are its text, such as a Markdown file, has no anchored text and needs none.

## Conversations

A conversation is turns, each a message and the turn it comes after, so two turns after one are two branches. A message is a resource, which people and software annotate and refer to as any other. The caller makes the ids: a conversation begins with its first turn, and a message sent again under one turn's id is that turn. Given `question` and `answer`, each a `ByteSource`:

<!-- readme: a-conversation -->
```kotlin
// A conversation begins with its first turn.
client.yield.message(conversation, asked, PutMessageRequest("Where does it begin?", question, "text/markdown")).await()

// What a model is given is recorded before the model is asked.
val instructions = byteSourceOf("Answer in one sentence.".toByteArray())
val given = client.yield.givenText(PutGivenTextRequest(GivenTextKind.Instructions, instructions)).await()
val model = listOf(Instrument(name = "gemma3:27b"))
client.conversation.startRun(
    conversation,
    run,
    answersTurnId = asked,
    shownFromTurnId = asked,
    givenResourceIds = listOf(given.resourceId),
    instrument = model,
)

// Its answer is a turn after the question, and ends the run.
val message = PutMessageRequest("In the hills", answer, "text/markdown", priorTurnId = asked, runId = run, instrument = model)
client.yield.message(conversation, answered, message).await()
```

A run is one time a model is asked. `conversation.startRun` records what it is given and shown before it is asked, `conversation.callTools` each tool it calls before that is run, and `conversation.returnTool` what came of the call. The turn that has its answer ends the run, and `conversation.endRun` ends one that has none. `browse.conversations`, `browse.conversation` and `browse.conversationRun` are live queries as the others are. No event says that a run called a tool, so a run is read again when it ends.

## Watching live

The client's reads of what changes are live queries (`Cached`): `client.browse.annotations(resource)`, `client.browse.entityTypes()` and the rest of protocol/specs/src/client/surface.json's `cache` rows. Collected, a query is its state now and each state after it, until the client is closed: `CacheState.Pending`, `CacheState.Ready` with its value, or `CacheState.Failed` with its error. A failure is a state, never a throw, and the next act on the query tries again. While a query of a resource is collected, the client holds that resource's scope, so the events that keep it true reach it. `fresh()` is the one-shot read, and `invalidate()` asks again while the value is shown.

<!-- readme: watching-live -->
```kotlin
client.browse.annotations(resource).collect { state ->
    when (state) {
        is CacheState.Pending -> {}
        is CacheState.Ready -> println("${state.value.size} annotations")
        is CacheState.Failed -> println("not read: ${state.error.message}")
    }
}
```

Java reads a query through `asPublisher()`, and a failure arrives as a value like any other state, never through `onError`. Java gets no exhaustiveness for `CacheState`: a chain that leaves one out compiles.

<!-- readme: watching-live-java -->
```java
client.getBrowse().annotations(resource).asPublisher().subscribe(new Flow.Subscriber<CacheState<List<Annotation>>>() {
    @Override
    public void onSubscribe(Flow.Subscription subscription) {
        subscription.request(Long.MAX_VALUE);
    }

    @Override
    public void onNext(CacheState<List<Annotation>> state) {
        if (state instanceof CacheState.Ready<List<Annotation>> ready) {
            System.out.println(ready.getValue().size() + " annotations");
        } else if (state instanceof CacheState.Failed failed) {
            System.out.println("not read: " + failed.getError().getMessage());
        }
    }

    @Override
    public void onError(Throwable error) {}

    @Override
    public void onComplete() {}
});
```

A client given a `CachePersistence(storage, kbId, personKey(did))` keeps its small queries in a `SessionStorage` for that person, one key per query, so the next client of the same knowledge base and person shows them at once and asks for them anew. `CoupledBookmarks` keeps the stream's place in each scope beside them, for an `HttpTransport` to resume from: coupled to the client (`coupleTo`), it is written only with the caches, never ahead of them. Java reads the places through `CoupledBookmarks.load`: `Bookmarks.load` gives the value class `LastEventIds`, so Java can neither call it through the interface nor implement it. Both are kept as `protocol/specs/src/session/stored.json` says, so a client in any SDK over the same storage reads what this one kept. A registry's session keeps for the person once its stored sign-in names them, and forgetting that sign-in, however it is forgotten, signing in again included, deletes what was kept. A session the SDK builds, `sessionFromKept` with a storage too, writes only while the sign-in it holds names its person; a client you construct with a `CachePersistence` of your own writes unchecked. Such a session says each write its storage refuses once, on its `errors()`, as `session.save-refused`, and the write stays owed for the client's next change or its closing; closing what `sessionFromKept` gives closes the client first, so what its closing flush meets is said before the session's errors end.

## Taking work

A worker claims jobs from a knowledge base's queue, does each one, and says what became of it. A program makes a `Worker` for each of its loops when it starts: what the worker accepts, each a `JobFilter`: the `mark` jobs of one motivation, or the `yield` jobs that yield a resource, or the text of a file of one media type. It has the engine it does them with, where it has one, and that engine's limits once they are known (`setLimits`). `client.job.claim(worker)` is its side of the queue, and takes the claim's waits as `ClaimOptions`, each client/timing.json's when left out. Its `Claims` hand out the jobs the worker comes to hold, one at a time: each `next()` the next, a `HeldMarkJob` or a `HeldYieldJob`. Its `description` is the job's params as its verb reads them: a `yield` job's is a `GenerationJobParams` or an `AnchoredTextJobParams`.

A `Worker` outlives the client it was given to. The job in hand is the worker's, so a program that makes a new client, as after a new sign-in, gives it the same `Worker`: an end that was not answered is said again before the worker claims.

- **A worker is an agent.** Its process signs in at its issuer as its account, `AgentToken(gateway, ServiceToken(SecretCredential(...), timing), timing)`, and the gateway names it by that account: `agent.did`, once `signIn()` has returned.
- **Its issuer says what it is called**, as it does of a person: the `name` claim of its token, by which readers name the agent.
- **Its stream names `JOB_CLAIM_CHANNELS`**, and `JOB_COMMIT_CHANNELS` when it commits, and the reply channels of whatever else it awaits: `HttpTransport(gateway, agent.token, JOB_CLAIM_CHANNELS + JOB_COMMIT_CHANNELS, timing, refresher = agent)`. The announcements that wake an idle worker reach only a stream that names them, so one whose stream does not is refused at its first claim, as `bus.unsubscribed`.
- **It says who works here first.** Before any of its workers claims, a client tells the queue which workers its program runs: each by the id it was made with, what it accepts, and its engine and limits. It says so again when its stream opens again, when a worker is given to it or stopped, and when `setLimits` states a limit. The answer is what those workers hold. A job a killed run of the program left is ended then, as a failure that may be tried again.
- **It claims when it is idle**: once the queue has that list, each time the end of a job is answered, and when a job it accepts is announced as waiting. A claim answered with nothing pending is no refusal, and the worker waits.
- **It says what it used**, as the `instrument` of each call that takes one: `listOf(Instrument(name = model, provider = provider))` on each `commit`, on the upload of what a `yield` job made, and on `complete`, `fail` or `release`. Each message carries what its call was given, and the job keeps none for the next. An end that is not the worker's to say, such as that of a job it holds when it is stopped, carries none.
- **It signs nothing else about itself**: the knowledge base names it, from the account it signed in as, and refuses an annotation that states a `creator`, a `generator`, a `wasAttributedTo` or an `instrument` of its own.
- **A held job is in a trace**, its `trace`: a worker opens its own span for the job inside `continuing(job.trace)`, so the span continues it (What an application enables, below).
- **A held job commits for itself.** `commit(resourceId, annotations, instrument)` sends the batch as `mark:commit`, citing the job and the attempt, and returns once the record says it has it. When no answer comes, or one that cannot be read, it sends the same batch again, for up to two minutes: an annotation is recorded once, by its `id`. The record's refusal fails the commit at once. A commit that fails otherwise throws the failure of its last sending, and the record may hold the batch all the same. One that still waits when the attempt is ended, or the worker stops, fails as `bus.closed`. A cancelled one is not sent again. A batch of no annotations sends nothing.
- **A held job ends once.** `progress` and `checkpoint` are said as often as there is something to say, and `complete`, `fail` or `release` ends the attempt: ending it twice throws `IllegalStateException`. `release` gives the job back: it waits for somebody again, with the units it `reached`, and no try is spent.
- **An end is said until it is answered.** The call returns a `JobReply`: `accepted`, whether the attempt ended as was said, and the `job` as it stands. `accepted` is false when the job was no longer this worker's to end. An end the queue refuses for what it says, such as a result that is not the job's, is said once more as a failure, and the call throws that refusal.
- **A job is never left.** Closing one that nobody ended fails it, so `use` lets go of a job whose work threw. `stop()` gives back the job the worker still holds, and waits for an end that is being said.
- **`fail` says what went wrong, and the queue decides what follows.** It takes the error, and in a `JobFailure` the failure's class where it is known and the units finished. `FailureClass.Deterministic` is a failure no second attempt can change, and `FailureClass.Withheld` an answer the model's provider withheld: the queue tries neither again. The `job` of the answer shows which it was: it waits again, or it has failed.
- **A stop is signalled.** `cancelled` turns true when somebody asks for the held job to stop, and when the queue no longer has it held in this attempt. The work stops where it can, and says `release`: the job is cancelled then, where that was asked. Work that is done already is completed.
- **A refused claim is told**, on `claims.refused()`, with its code, and so is a refused list of who works here. A job whose params are not its job type's is no refusal either: the claims fail it at once, as deterministic, saying its first fault, hand it to nobody, and claim again. A held job that has shown no progress, no checkpoint and no commit for `heldJobStallMs` is told once, on `claims.stalled()`. The first reader of each is also given the latest `errorsKeptForFirstReaderCount` told before it read.
- **`claims.vitals()`** is what the worker can say of itself: when it last heard of a job that waits, was last given one, was active and ended one, the job it holds, and how many it has completed.

A person can hold a job too, or a program that takes one by hand. `client.job.take(job)` takes a job that waits, and `complete` and `release` of `client.job` end it. What is made for the job names it and the attempt, as `jobId` and `attempt`: an upload in its request, and an annotation in the `MarkAnnotationRequest` that `client.mark.annotation` takes, which sends the two beside the annotation, never in it. Somebody who comes too late is answered, not failed: `accepted` is false, and the `job` beside it says who has it.

What a worker promises is protocol/contract/WORKER-CONTRACT.md, and the worker conformance suite holds this SDK to it through a driver written in Java.

## Testing

`xynolog.testing` is what a program's tests are built on: `FaultyTransport`, a transport with no wire, given its channels as a real one is (`BRIDGED_CHANNELS` for a full client) and carrying only what a gateway would give a stream that names them, whose gateway answers what a test queued and refuses the rest by name, and whose wire delivers, drops, delays or doubles each reply as a schedule says; `InMemoryContent` and `StubGateway`; `TestClient`, a real client over the three, whose own transport names `BRIDGED_CHANNELS`; `createTestSession`, a real session over one; `ScriptedSessions` and `SharedStorage`, for a registry (each of `TestClient`, `createTestSession` and `ScriptedSessions` takes the timing records its caller resolved, as the client and its sessions do); and the liveness axioms (`assertLivenessAxioms`, `assertExactlyOnceDelivery`), which hold a composition to saying something and to delivering each event once under any behaviour of the wire. Each is usable from Java as from Kotlin.

Every maker that waits takes the `context: CoroutineContext` its work runs on (`Dispatchers.Default` when none is given) and the `clock: TimeSource` its deadlines and intervals are measured by (`TimeSource.Monotonic`), and every maker that backs off takes the `random: Random` its jitter draws from (`Random.Default`). What a maker makes keeps them: a client's namespaces, caches and state units, a transport's stream and its content transport, a session's renewals, a registry's sessions and sign-ins. A suspending function waits on its caller's context. A Java future runs on its receiver's context, or, for a free function, on the `context` it takes. Under `runTest`, hand the SDK `StandardTestDispatcher(testScheduler)` and `testScheduler.timeSource`, and move the time with `advanceTimeBy`: its reconnect backoff, deadlines, debounces, renewals and polls end when the test says. Hand it a `Random` whose draws are fixed to make each jitter the same on every run.

## The protocol's types

Every component schema of the spec is a type of `xynolog.types`, and each kind of id a value class of `xynolog.identifiers`. The repository's generator (`codegen/`, `make generate`) writes them from `protocol/specs/src` into `src/generated/kotlin`, with the code of the spec's tables, and `make check-generated` fails when a committed one differs from what it writes.

- An id is made only through its kind's check: `ResourceId("res-1")` throws `InvalidIdentifier` for text the rule refuses, and `ResourceId.parse(text)` gives `null` instead. Decoding goes through the same check.
- A model is immutable, and written back as it was read: a property left out stays left out, and text the spec gives a format (a time, a URI) stays the text it was.
- A union is a sealed interface its members implement; a member that is text, a list or a bare object is a variant of the union's own (`Text`, `List`, `Object`).
- Kotlin makes a model by naming its arguments. Java makes one through its builder, which takes what must be stated, then a setter for each thing that may be:

  <!-- readme: a-builder-java -->
  ```java
  MarkDeleteCommand command = MarkDeleteCommand.builder(new AnnotationId("ann-1")).resourceId(new ResourceId("res-1")).build();
  ```

Java reaches the ids as their own types, not as text, through Kotlin's `@JvmExposeBoxed`, which is still experimental in Kotlin 2.4. The SDK opts in to it where it declares the ids and the models; a program that calls the SDK needs no opt-in of its own. Five functions that only return an id give Java its text, as Kotlin exposes no typed form of an id a function only returns: `bodySource` and `targetSource` of `xynolog.annotations`, and `kbDid`, `personDid` and `agentDid` of `xynolog.identity`.

## The wire

`xynolog.http.HttpTransport` is the bus over HTTP: emits to `POST /bus/emit` and one event stream from `POST /bus/subscribe` (protocol/contract/TRANSPORT-HTTP.md). It reads its token from a `StateFlow` its owner feeds, and asks a `TokenRefresher` for another when the gateway refuses it, telling it the token refused: a session or an agent that holds another by then gives it and renews nothing. `HttpContentTransport` carries what never rides the bus: uploads, a resource's bytes, description and annotations, and a conversation and a run over it. An upload's bytes are a `ByteSource`: a file the host holds, `ByteSource.Held(path)`, whose length is its size when the upload begins, or `ByteSource.Produced(open, length)`, which states its length or not. Either is opened afresh for each sending of them, and `byteSourceOf(bytes)` makes one of bytes held whole. A held file found another size as a sending begins fails the upload, and is not sent again. A resource's further files, such as the drawing its picture was made from, go up with it as `PutBinaryRequest.representations`, or later, each by `putRepresentation`, which `yield.representation` calls; each states in `rel` what it is for. The anchored text of what a resource shows goes up by `putAnchoredText`, which `yield.anchoredText` calls. What a file was made with is the `instrument` of its own request: `PutBinaryRequest`'s is the display's, and each `PutRepresentationRequest`'s that file's alone. `CreateFromTokenOptions`' is what a clone was made with. A read of a resource's bytes gives its display's, or, given a `checksum`, those of its representation that has it. What is given an address and nothing else, such as a media player or a download link, opens a file by the `url` that `client.auth.mediaUrl(resourceId, checksum)` gives (`mediaUrlFuture` from Java). It opens the one file of the resource that has the `checksum`, to whoever holds it, for its `expiresInSeconds` from when it was asked for: give the player a new one before then. `xynolog.resources.primaryRepresentation(resource)` reads the display from a resource's description, its `checksum`, size and place with it, and `primaryMediaType(resource)` its media type; each gives null for a resource with no display, and nothing stands in for it. Java calls both on the class `Resources`.

`xynolog.bus.Bus` is the bus typed by channel. A channel is a constant of `Channels`, typed by the payload its frames carry, and an operation a constant of `Operations`, typed by what it sends and what each reply carries: `emit`, `frames`, `request` and `answer` each take one, and the compiler refuses a payload that is not its channel's.

A service answers a request of an operation it holds with `answer(operation, asked, handle)`, each request as a read of the request channel gives it (`frames`, or `heard` for a stream of several channels), as bus/answer-cases.json states. A request is handed to `handle` in the trace it was delivered in, and what `handle` answers with is sent on the result channel, under the request's correlation id. `handle` fails with a `CommandError` by throwing `CommandFailure(error)`, which is sent on the failure channel as it is; any other exception is sent there as a `CommandError` with that exception's message. A refusal in place of a request is never handed to `handle`: it is answered on the failure channel with its first fault when it can be, and otherwise not at all. Cancelled, it sends nothing; it throws what its send throws. Java answers with `answerFuture`, whose `handle` returns a `CompletionStage`.

A read of a channel (`frames`, and `job.announce`) gives each frame as a `Heard`: a `Heard.Delivered`, whose `frame` is the `Delivered` Protocol states, its payload decoded, or, in place of a frame its transport refused or whose payload is not the channel's, a `Refused`, whose `refusal` is the `FrameRefusal` Protocol states. It names the channel and the frame's first fault, as every SDK names it: `member`, the way to the member it is at from the frame (`payload.` and the way within the payload, `payload` for the payload itself, or a member of the frame's own such as `correlationId`), and `reason`, `FrameRefusalReason.Lacks` for a member the frame does not carry or holds null where it may not, `Malformed` for one its schema does not allow (of another kind, a value it does not list, a form or a size it does not allow) or one a closed object does not name, or a number whose text rounds past the greatest finite double to an infinity, which the stream refuses wherever the payload holds it. It holds the payload as it came, but none of a payload holding such a number, and the frame's scope. The frames after a refusal follow it. Kotlin matches the two with `when`; Java tells them apart by `getStatus()`, `delivered` or `refused`, or with `instanceof`. A reply to `request`, and a payload read with `decoded`, is held to the same table before it is decoded: one that is not its channel's throws `TransportError` (`error`), saying `a payload on <channel> is not that channel's:` and its first fault.

Every suspending member a program calls has a twin for Java that returns a `CompletableFuture` (`requestFuture`), and every stream reads as a `java.util.concurrent.Flow.Publisher` (`asPublisher()`). Cancelling a future gives the work up: a request's connection is closed. A twin that takes an id is called on a class, not through an interface: Java calls `HttpTransport`'s `emitFuture`, as Kotlin exposes no typed form of an interface's member.

Four interfaces are implemented in Kotlin, not in Java, since their members suspend or take an id: `TokenRefresher`, `SignInKept`, `SessionFactory` and `Bookmarks`. A Java program uses the SDK's own: `AgentToken` and the sessions' refreshers; `SignInStore`, `MemorySignIn` and `keptIn`; `HttpSessionFactory`; `CoupledBookmarks`. One that signs in its own way feeds its transport the token and gives it no refresher. Its tests build on `xynolog.testing` rather than on a transport of their own.

- **The bus log:** with `XYNOLOG_BUS_LOG` set to anything but nothing, a line on standard error for each frame sent or received and each read and upload, in the form every Xynolog SDK writes, with every credential's value withheld.

## What an application enables

The SDK installs nothing and reads no setting of its own but `XYNOLOG_BUS_LOG`. What it can use, the application turns on:

- **Telemetry:** the SDK tells OpenTelemetry's API what protocol/specs/src/sdk-telemetry/telemetry.json lists. Until the application installs its own OpenTelemetry as the global one, every call does nothing, and one installed after the SDK has begun is still told.
  A trace travels as W3C trace context, whatever propagators the application's OpenTelemetry names, or none. The application continues a trace the SDK hands it, a frame's `trace` or a held job's, with `xynolog.telemetry.continuing`: `withContext(continuing(job.trace)) { ... }` runs a coroutine in it, and `continuing(job.trace) { ... }` (from Java, `TelemetryKt.continuing(job.getTrace(), () -> ...)`) runs work that does not suspend. A span started in either is a child of the carrier's span, and a request sent in it carries that trace. The carried span takes the place of the caller's in the caller's OpenTelemetry context, whose baggage and other values the work keeps. With no carrier (`null`, as a frame's `trace` may be), or one whose `traceparent` is not W3C's, the work runs in the caller's context unchanged.
- **The sign-in store's lock** needs native access: `java --enable-native-access=ALL-UNNAMED`.
- **The JVM's network settings**, below.

## The JVM's settings

Every part that makes requests takes the `okhttp3.OkHttpClient` it makes them with as `http`: `HttpTransport`, and with it `HttpContentTransport`; `sessionFromKept` and `HttpSessionFactory`; `signInDevice`, `signOut` and `renewKept`; `beginAuthorization`, `completeAuthorization`, `beginSignIn`, `completeSignIn` and `describeConnection`; and `ServiceToken` and `AgentToken`. An application that needs another trust store, a proxy of its own, or anything else a client is built with builds the client, `OkHttpClient.Builder().sslSocketFactory(sslSocketFactory, trustManager).build()`, and passes it, `sessionFromKept(kb, kept, clientTiming, transportTiming, http = http)`: what that client trusts, and the proxy it goes through, are the SDK's requests'.

The SDK makes its requests with `http.newBuilder()`, so they share the client's connections and threads, and it turns two things off there whatever the client says: retrying a request whose connection failed, and following a 503 that says to come back at once, so no request is sent again beneath the SDK (the SDK owns every attempt); and the client's own connect, read, write and call timeouts, since every deadline is the SDK's, kept on its caller's context and clock. A redirect is followed as the client says.

Given none, a part uses the SDK's own client: OkHttp's, with the JVM's default proxy selector and default SSL context, so it honours the system properties an application sets for them. It speaks HTTP/1.1, and its threads keep no process alive. It follows no redirect.

| For | Properties |
|---|---|
| A proxy | `https.proxyHost`, `https.proxyPort`, `http.proxyHost`, `http.proxyPort`, `http.nonProxyHosts`; or `java.net.useSystemProxies=true`, for the system's own |
| The certificates it trusts | `javax.net.ssl.trustStore`, `javax.net.ssl.trustStorePassword`, `javax.net.ssl.trustStoreType` |
| A certificate it presents | `javax.net.ssl.keyStore`, `javax.net.ssl.keyStorePassword`, `javax.net.ssl.keyStoreType` |

## Android

Untested. The SDK is a JVM library, and nothing in it was built or run on Android.

## License

Apache-2.0

Working on the SDK itself? See [CONTRIBUTING.md](https://github.com/xynolog/sdk/blob/main/CONTRIBUTING.md).
