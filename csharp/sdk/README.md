# Xynolog SDK for .NET

[![codecov](https://codecov.io/gh/xynolog/sdk/graph/badge.svg?component=csharp-sdk)](https://app.codecov.io/gh/xynolog/sdk/components)

Use the SDK to read and write a Xynolog knowledge base, have a job done, do one,
or run a worker.

[Install](#install) · [A first program](#a-first-program) · [Signing in](#signing-in) ·
[Conversations](#conversations) · [Jobs](#jobs) ·
[Live queries](#live-queries) · [Running a worker](#running-a-worker)

## Install

The package is not on NuGet yet. Take it from a [release](https://github.com/xynolog/sdk/releases),
where `<version>` is the release's: the archive
`xynolog-sdk-artifacts-v<version>.tar.gz` has it at
`csharp/Xynolog.<version>.nupkg`. Name the folder you put it in as a package
source, and add the package to your project:

```sh
dotnet nuget add source /path/to/that/folder --name xynolog
dotnet add package Xynolog --version <version>
```

Below 1.0 the minor number is the break. NuGet restores the lowest version a
`PackageReference` accepts, so to take the releases up to the next minor, float
the patch number in your project file, where `<minor>` is a release's version
without its patch number:

```xml
<PackageReference Include="Xynolog" Version="<minor>.*" />
```

The SDK targets `net10.0` and `net11.0`.

## A first program

Connect to a knowledge base and ask its name. Call `RunAsync` from your program
with the gateway URL and a current access token; [Signing in](#signing-in) is how
a program comes to hold one, and [Connect](#connect) says what the client owns.
The example owns its client and passes the cancellation token to the request.

```csharp
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using Xynolog;

public static class NameKnowledgeBase
{
    public static async Task<string> RunAsync(string endpoint, string token,
        HttpClient? http = null, CancellationToken cancellation = default)
    {
        using var client = new XynologClient(endpoint, new ClientTiming(), new TransportTiming(), token, http);
        var kb = await client.Browse.KbAsync(cancellation);
        return kb.Name;
    }
}
```

## Signing in

Choose the method that fits your application. Use a [token you already hold](#connect)
for a short-lived client, a [kept session](#using-a-kept-sign-in) for a launcher
sign-in, the [device grant](#signing-in-with-a-device-code) for an interactive
script, a [browser redirect](#signing-in-with-a-browser-redirect) for an application,
or an [agent account](#signing-in-as-an-agent) for a worker.

### Using a kept sign-in

`Xynolog.SignIn.SignInStore` reads and updates the launcher's sign-ins. Give it an
explicit state directory; `StateDirectory` computes that path from values supplied by
the application and reads no environment variables. `Entry(stackKey)` returns the kept
sign-in for that stack; `MemorySignIn` keeps one in memory instead. Changes use the
launcher's native lock and atomic rename, preserve unknown entries and fields, and
keep the directory and credential files private to their owner.

`XynologSession.FromKeptAsync(kb, kept, clientTiming, transportTiming)` opens a session over a knowledge base's HTTP
endpoint and an `ISignInKept`, and gives it with the client it is made over as an
`OpenedSession`. A kept sign-in that cannot be read fails the call. Await the session's
`ReadyAsync()` for startup to settle, then read or enumerate `Token` and `User` for the
current token and gateway-validated user. An empty store or failed startup can leave
either value absent. The session asks the gateway who its token is unless it is given
`validate: false`. An expired credential is renewed before validation; a refused
credential is renewed once and validated once more. `RefreshAsync(refusedToken)`
handles a transport refusal; simultaneous callers share one renewal, and canceling a
caller's wait leaves that renewal running for the others. Transient renewal failure
retains the kept sign-in and retries on the backoff from its transport timing's `reconnectMs`. The session signs out
when the issuer refuses its renewal, a renewal gives no token, or the gateway refuses a
token the issuer has just issued: it forgets the kept sign-in and tells `onAuthFailed`
why, before it says so on `Errors()`.

`Errors()` is the session's one stream of what went wrong: its own errors, each a
`SessionError` with one of the generated session error codes, and its client's
transport's failures, each said once. Of what it says before anyone reads it, the
latest `errorsKeptForFirstReaderCount` (protocol/specs/src/client/timing.json) are
kept for the first reader, in the order said. Given a storage, the client keeps its
persisted queries there for the person the gateway names; a write the storage refuses
is said as `session.save-refused` and written again with the client's next change or
its closing. Disposing the `OpenedSession` disposes the client, waits for its closing
save, and then ends the session and its errors, without signing out the kept
credentials.

Use `HttpSessionFactory` with `XynologBrowser` to bind a registered knowledge base's
session to its client. Its session tells the knowledge base's signals why it ended, as
it signs out. A factory reads none of the session's errors: the registry is their one
reader, from the first thing the session said. It says each of the session's own errors
on its `Errors()`, and a transport refusal for lack of permission through the signals
as a permission denied, with its message. A refusal for want of a valid token is
renewed by the transport that met it, so the registry does nothing with it, nor with
any other failure of the transport. A session from a factory you write is read the
same way. Such a factory hands its options' `Signals.NotifySessionEnded` to
`XynologSession.FromKeptAsync` as `onAuthFailed`: the registry raises no session end
itself.

`Issuer.RenewAsync(kept, holding)` exchanges the stored refresh token at its stored
endpoint. It adopts another writer's usable renewal before spending a refresh token,
preserves a renewal made during its grant, and never resurrects an entry signed out
meanwhile. A missing refresh token in the issuer's answer preserves the one spent.
Issuer refusal produces `SignInError`; transient failures use the shared retry budget.
Each request to the issuer is bounded by the `httpRequestTimeoutMs` of the `TransportTiming`
it is made with. It accepts a caller-owned `HttpClient`, `TimeProvider`, and `Random`, and disposal
cancels its pending grants without disposing the caller's client. The session layer
will decide whether an issuer refusal ends a session; the issuer itself retains the
kept entry when a grant fails.

### Signing in with a device code

`Issuer.SignInDeviceAsync(endpoint, kept, onCode)` discovers the issuer the gateway
trusts and begins a device sign-in. The callback receives a `DeviceCode`: the user code and
verification address for the application to display, and how many seconds the code is good for. Polling follows the issuer's interval and
slow-down replies, expires on the supplied clock, and stops on cancellation or issuer
disposal. A successful grant saves the access and refresh tokens in `kept`.
Pass that same entry to `XynologSession.FromKeptAsync`.
`Issuer.SignOutAsync(kept)` attempts revocation and forgets the local credentials even
when the issuer cannot be reached. Discovery rejects an issuer document that describes
a different issuer or provides invalid endpoint addresses.

### Signing in with a browser redirect

`BrowserSignIn.BeginSignInAsync` gives the authorization URL with PKCE.
Pass the callback URL to `CompleteSignInAsync` once. It exchanges the code
and asks the gateway for its knowledge-base identity before storing credentials.
Both keep the browser's `TimeProvider` and `Random` for the issuer and transport
they build, and the timing records they are given. Without a browser, `RedirectSignIn.BeginAuthorizationAsync`,
`CompleteAuthorizationAsync` and `DescribeConnectionAsync` take them directly.

### Signing in as an agent

`ServiceToken` gives a service account's bearer header through
`AuthorizationAsync`. Supply its issuer, client ID, and either a client secret
or an RSA private key. The service discovers the endpoint once and shares an
in-flight grant among callers. The caller keeps any supplied key and HTTP client
usable for the service token's lifetime.

`AgentToken` uses a service token to sign in to a knowledge base and confirm
its DID. It renews the token when due or after a credential refusal, on its
service token's `TimeProvider`.
`RefreshAsync` can serve as a transport refresher, and `TokensChanged` exposes
updates to consumers. A transport tells its refresher the token refused: an
agent or a kept session that holds another by then gives it and renews
nothing. Dispose the agent before disposing its service token.

See the [builder sign-in guide](https://github.com/xynolog/docs/blob/main/builder/SIGN-IN.md) for the shared flows.

## Connect

Construct `XynologClient` with a gateway URL, a `ClientTiming`, a `TransportTiming` and a
current access token. The client disposes its transport, and a supplied HTTP client stays
caller-owned. The two records are the client's and the transport's rows of
protocol/specs/src/client/timing.json; `new ClientTiming()` and `new TransportTiming()` hold
the table's values, and `with` changes a row. Every maker that makes a request takes the
record its rows bound, and none has a default: the issuer, sign-in, service and agent
tokens, `Gateway.GetCurrentUserAsync`, a session and its factory each keep the records
they are given, so a row a caller sets bounds every request Protocol says it bounds. A
`Bus` is made with a `ClientTiming`: a request given no deadline waits its
`busRequestTimeoutMs`. `HttpTransport.RequestAsync` takes its deadline. Use a
[kept session](#using-a-kept-sign-in) if the client needs to renew credentials.

`Gateway.Origin(endpoint)` validates the host and preserves the explicit port.
`Gateway.IsValidHostname(host)` is that validation: whether a host is one a knowledge
base's HTTP endpoint may name.
`Gateway.GetCurrentUserAsync(origin, token, timing)` asks who a token is with exactly one
request, without opening a stream, retrying the request, or renewing the token.

## Eight verbs

The client's eight verb namespaces are
`Yield`, `Mark`, `Bind`, and `Frame` for writes, `Browse`, `Match`, and `Gather` for
reads, and `Beckon` for attention. The PascalCase property `Yield` can be used directly
in C# because the contextual keyword is spelled `yield`. Beside the eight are `Job`,
`Conversation`, `Auth` and `System`.

Frame mutations await their replies. A batch of entity types sends each mutation
after the preceding one settles.

The calls of `Frame`, `Mark`, `Bind` and `Conversation` that record something, and
`Yield.TurnAsync`, take an optional `instrument`, before their cancellation token: what
it was done with, such as a model, a text extractor, an application or a pen, each an
`Instrument` with a `Name`, and maybe a `Provider`, a `Version` and `Settings`. It is your
own word, which the knowledge base records beside who acted, and never checks. Each call
says its own, and none is kept for the next. Who acted is never sent: the knowledge base
names them, a person or software alike, from the account that made the call.

## Conversations

A conversation is turns, each a message and the turn it comes after, so two turns after
one are two branches. A message is a resource, which people and software annotate and
refer to as any other. The caller makes the ids: a conversation begins with its first
turn, and a message sent again under one turn's id is that turn. `ask` here is your own
call to a model, given its instructions and the question.

```csharp
using System;
using System.Collections.Generic;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using Xynolog;
using Xynolog.Identifiers;
using Xynolog.Types;

public static class RecordConversation
{
    public static async Task RunAsync(XynologClient client, ConversationId conversation, TurnId asked, RunId run, TurnId answered,
        string question, Func<string, string, CancellationToken, Task<string>> ask, CancellationToken cancellation = default)
    {
        // A conversation begins with its first turn.
        await client.Yield.Message(conversation, asked, new PutMessageRequest
        {
            Name = "Where does it begin?",
            File = BytesOf(question),
            Format = "text/markdown",
        }, cancellation);

        // What a model is given is recorded before the model is asked.
        const string instructions = "Answer in one sentence.";
        var given = await client.Yield.GivenText(new PutGivenTextRequest
        {
            MadeAs = GivenTextKind.Instructions,
            File = BytesOf(instructions),
        }, cancellation);
        IReadOnlyList<Instrument> model = [new Instrument { Name = "gemma3:27b" }];
        await client.Conversation.StartRunAsync(conversation, run, answersTurnId: asked, shownFromTurnId: asked,
            givenResourceIds: [given.ResourceId], instrument: model, cancellation: cancellation);

        // Its answer is a turn after the question, and ends the run.
        var answer = await ask(instructions, question, cancellation);
        await client.Yield.Message(conversation, answered, new PutMessageRequest
        {
            Name = "In the hills",
            File = BytesOf(answer),
            Format = "text/markdown",
            PriorTurnId = asked,
            RunId = run,
            Instrument = model,
        }, cancellation);
    }

    private static ByteSource BytesOf(string text) => ByteSources.ByteSourceOf(Encoding.UTF8.GetBytes(text));
}
```

A run is one time a model is asked. `Conversation.StartRunAsync` records what it is given
and shown before it is asked, `Conversation.CallToolsAsync` each tool it calls before that
is run, and `Conversation.ReturnToolAsync` what came of the call. The turn that has its
answer ends the run, and `Conversation.EndRunAsync` ends one that has none.
`Yield.TurnAsync` makes a resource the knowledge base has a turn, and
`Mark.NameConversationAsync` names a conversation. `Browse.Conversations`,
`Browse.Conversation` and `Browse.ConversationRun` are live queries as the others are. No
event says that a run called a tool, so a run is read again when it ends.

## Jobs

A job is for anyone: a person or a program asks for one, and a person or a program does
it. `client.Mark.Delegate(resourceId, parameters)` asks for an annotation job, and
`client.Yield.Delegate(parameters)` for a generation from a gathered context.
`client.Yield.DelegateAnchoredText(resourceId, parameters)` asks for a file to be read for
its [text](#a-pdfs-text). Each takes `askedOf`, the DID of whom alone the job is asked of,
null for anybody; `Browse.ProfilesAsync` lists who a knowledge base knows by name.

Each returns a `Delegation`, which asks for the job as it is first awaited or read, and
follows it once. Await it for the `JobComplete`, whose `Made` says what was made for the
job, by the record. Or read it with `await foreach` for the job at each change, a
`Xynolog.Types.Job`: as it was asked for first, and as it ended last. A `switch` reads the
state it is in, and each state has what there is to say of it then: who holds it, how far
they are, that an attempt is over and why, that a stop was asked for. A job that waits
again after a failed attempt is a `JobPending` with its `LastAttempt`, and goes on being
followed. One that failed or was cancelled is given to the reader, and then thrown as a
`Xynolog.Errors.JobError`, which has the shared error code, the job's id, and the failure's
class where that is known. Leaving the read stops following the job, and the job goes on.
A follower gives up on no job by itself: whoever has it may be a person.

The dispatcher announces each change of a job. The follower asks for the job's status only
when it may have missed something: its stream opened again after a drop, an announcement
was refused, or the queue let go of the job. When an ask fails, it asks again after
`ClientTiming.JobAskAgainMs` only if the failure's code is one Protocol's `follow`
rule names; any other failure ends the delegation with that `BusRequestError` or
`TransportError`, and the job goes on. Each of those three errors is an
`IDelegationFailure`, whose `DelegationFailureCode` is the code the follower ended
with.

`client.Job` is the queue itself:

- `CreateAsync` asks for a job, a `JobDescription`, which its caller need not follow, and
  gives the job.
- `TakeAsync` takes one that waits, for a person, or for a program that takes a job by
  hand. `CompleteAsync` and `ReleaseAsync` end the attempt: done, or given back for
  somebody else, with no try spent. Somebody who comes too late is answered, and nothing
  fails: `Accepted` is false, and the `Job` beside it says who has it.
- What is made for a job names it, by the `JobId` and the `Attempt` of the
  `MarkAnnotationRequest` that `Mark.AnnotationAsync` takes, or of an upload's request.
- `CancelAsync` asks for a stop. A job that waits is cancelled, and one somebody holds is
  theirs to let go of.
- `StatusAsync` gives one job, `ListAsync` a page of them, and `Announce` each job as the
  queue has it after a change.
- `WorkersAsync` says whose programs take jobs, and which jobs. `Claim` is the queue's side
  of a [worker](#running-a-worker).

`Xynolog.Jobs.JobDescriptions.JobDescription(job)` reads what any job asks for, a
`JobRequest`: the parameters of a mark job, or those of a yield job without its context.

Gather a resource's context, then delegate a generation grounded in that context.
Call `RunAsync` from your program with the gateway URL, a current access token,
and the source resource ID. The example owns its client and passes the cancellation
token to both operations.

```csharp
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using Xynolog;
using Xynolog.Identifiers;
using Xynolog.Types;

public static class GatherAndDelegate
{
    public static async Task<JobComplete> RunAsync(
        string endpoint, string token, ResourceId source, string storageUri,
        HttpClient? http = null, CancellationToken cancellation = default)
    {
        using var client = new XynologClient(endpoint, new ClientTiming(), new TransportTiming(), token, http);
        var context = await client.Gather.ResourceAsync(source, cancellation: cancellation);
        var generation = client.Yield.Delegate(new GenerationJobParams
        {
            Context = context,
            Title = "Notes",
            StorageUri = storageUri,
        });
        return await generation.CompleteAsync(cancellation);
    }
}
```

## Live queries

Live reads such as `Browse.Resource` share a cache by key. A resource observer
holds that resource's event subscription until the enumerator ends. Refreshes
keep the last value visible while the new request runs. Use `FreshAsync` on the
query when you need a new answer for a one-off read.

```csharp
using System.IO;
using System.Threading;
using System.Threading.Tasks;
using Xynolog;
using Xynolog.Identifiers;
using Xynolog.Types;

public static class WatchResource
{
    public static async Task RunAsync(XynologClient client, ResourceId resourceId,
        TextWriter output, CancellationToken cancellation = default)
    {
        await foreach (var state in client.Browse.Resource(resourceId).WithCancellation(cancellation))
        {
            var message = state switch
            {
                CacheState<ResourceDescriptor>.Pending => "Loading…",
                CacheState<ResourceDescriptor>.Ready { Value: var resource } => resource.Name,
                CacheState<ResourceDescriptor>.Failed { Error: var error } => error.Message,
            };
            await output.WriteLineAsync(message);
        }
    }
}
```

The switch covers the cases of the SDK's closed cache-state type. When the SDK
adds a case, recompiling the switch points out the missing branch.

The SDK uses `IAsyncEnumerable<T>` and has no Rx dependency. To consume a
stream as an observable, reference `System.Interactive.Async` in the host
project and import `System.Linq`. Then call
`client.Browse.Resource(resourceId).ToObservable()`.

Supply `CachePersistence(storage, kbId, RegistryStorage.PersonKey(did))` when
constructing a client to keep its persisted queries and where its stream was
across sessions for that person: one document per query, which a client in any
Xynolog SDK reads over the same storage. A registry's `HttpSessionFactory`
keeps for the person from when the knowledge base's stored sign-in names them,
and forgetting that sign-in, however it is forgotten, signing in again
included, deletes what was kept. Such a session writes only while the sign-in
it holds names its person; a client you construct with a `CachePersistence` of
your own writes unchecked, and keeps a write its storage refuses owed without saying so. A restored value is visible immediately and
revalidated when first read.

## State units

State units in `Xynolog.State` expose read-only `StateValue<T>` properties.
Read `Value` for a snapshot or enumerate the property to receive the current
value followed by updates. Dispose the unit to stop its work and end its streams.
A `MarkStateUnit` and a `YieldStateUnit` hold the job they asked for as it stands, as
`Job`, and, as `Failure`, why it ended without completing; `DismissJob` lets go of both.
Each asks for a job as it is told to, though one is under way, and holds the latest.
`JobsStateUnit` holds every job of a knowledge base, or of one of its resources,
whoever asked for it: the open ones, and each that ended, for as long as the queue
keeps it. Its `State` says too whether they have been listed yet, and why the last
listing failed.
`XynologSession` owns the kept-session lifecycle and leaves its client with its caller.
See the [state-unit contract](https://github.com/xynolog/docs/blob/main/builder/STATE-UNITS.md).

## Running a worker

Create a `ServiceToken` with your service account credentials and keep it alive
while the worker runs. `AgentToken.SignInAsync` confirms the agent's identity
with the gateway. Give the transport the initial token, use `TokensChanged` to
keep it current, and pass `RefreshAsync` to handle a gateway refusal.

A program makes a `Worker` for each of its loops, once, when it starts. A worker is what it
accepts, each a `JobFilter`: the `mark` jobs of one motivation, or the `yield` jobs that
yield a resource, or the text of a file of one media type. It has the `Engine` it does them
with, where it has one, and that engine's limits once they are known, which `SetLimits`
states. `client.Job.Claim(worker)` is its side of the queue. The job in hand is the
worker's, so it outlives the client: a program that makes a new client, as after a new
sign-in, gives it the same `Worker`, and an end that was not answered is said again before
the worker claims.

Before any of its workers claims, a client tells the queue which workers its program runs.
It says so again when its stream opens again, when a worker is given to it or stopped, and
when a limit is stated. The answer is what those workers hold: a job that a killed run of
the program left is ended then, as a failure that may be tried again.

`Claims.NextAsync` returns the next job, or `null` when claiming ends. The next is claimed
once the end of this one is answered. A held job is a `HeldMarkJob` or a `HeldYieldJob`,
since a completion carries what its verb reports, and its `Description` is what was asked:
of a `HeldYieldJob`, a `YieldJobParams`, which is one of the two. Its `Record` has the
attempt and the saved checkpoint, for work that is resumed, and its `Trace` is the parent of
the job's activity. A claim, or the list of workers, that was refused or not answered is a
`ClaimRefusal`, which `Claims.Refused` gives; the worker goes on waiting.

A held job ends once:

- `CompleteAsync` says what was done.
- `FailAsync` says what went wrong, with the failure's class where it is known, and the
  queue decides whether the job is tried again. A `FailureClass.Deterministic` failure and a
  `FailureClass.Withheld` one are not.
- `ReleaseAsync` gives the job back, with the units it reached. It waits for somebody
  again, and no try is spent. Where a stop was asked for, it is cancelled.

Each says the end until it is answered, and gives a `JobReply`: `Accepted`, whether the
attempt ended as was said, and the `Job` as it stands. An end the queue refuses for what it
says, such as a result that is not the job's, is said once more as a failure, and the call
throws that refusal. A call whose token is cancelled waits no longer, and the end is said
all the same. A job that has no end when it is disposed of is failed, so a worker holds each
in a `using`.

`Cancelled` is cancelled when somebody asks for the held job to stop, and when the queue no
longer has it held in this attempt. The work stops where it can, and releases the job; work
that is done already is completed. `StopAsync` stops the worker, and gives back a job it
still holds. The example awaits it before closing the client.

A worker says what it did a job with, as the `instrument` of each call that takes one. The
example hands your handler the same `instrument` for each `CommitAsync`, for the upload of
what a yield job made, for `CompleteAsync`, and for `FailAsync`. Each message carries what its
call was given, and the job keeps none for the next. An end the SDK says of itself, as when
the worker stops while it holds a job, carries none. The worker says nothing else about
itself: the knowledge base names it, from the account it signed in with. The account needs no
role.

`CommitAsync` returns once the record has answered that it holds the annotations. While
no answer comes, it sends the same batch again, for up to two minutes from the call. After
one that cannot be read, it sends it again once. The record holds an annotation once, by
its id, however often it is sent. The record's refusal fails the commit at once. Any other
failure is the last sending's own, and the record may hold the batch in spite of it.
Ending the job, or stopping the worker, does not wait for a commit: one still waiting
fails with `BusRequestErrorCode.Closed`. Cancel the token you gave it to abandon it, which
ends it as an `OperationCanceledException`. The replies to a commit arrive on
`WorkerRules.JobCommitChannels`, which the worker's stream names, as in the example.

`Claims.Vitals` is what the worker can say of itself: when it last heard of a job that waits,
was last given one, was active and ended one, the job it holds, and how many it has completed.
`Claims.Stalled` gives each held job that has shown no activity for fifteen minutes: no
progress, no checkpoint and no commit. What its host does then is the host's.

```csharp
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using Xynolog;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Jobs;
using Xynolog.SignIn;
using Xynolog.Types;

public static class RunWorker
{
    public static async Task RunAsync(HttpEndpoint endpoint, ServiceToken service,
        Worker worker, IReadOnlyList<Instrument> instrument,
        Func<IHeldJob, IReadOnlyList<Instrument>, CancellationToken, Task> settle,
        bool commitsAnnotations = false, HttpClient? http = null,
        CancellationToken cancellation = default)
    {
        var timing = new TransportTiming();
        using var agent = new AgentToken(endpoint, service, timing, http);
        await agent.SignInAsync(cancellation);

        var channels = commitsAnnotations
            ? WorkerRules.JobClaimChannels.Concat(WorkerRules.JobCommitChannels)
            : WorkerRules.JobClaimChannels;
        using var client = new XynologClient(new HttpTransport(agent.Gateway, agent.Token,
            channels, timing, refresher: agent.RefreshAsync, httpClient: http), new ClientTiming());
        using var updates = new CancellationTokenSource();
        var following = FollowTokensAsync(agent, client.Transport, updates.Token);
        var claims = client.Job.Claim(worker);
        try
        {
            while (await claims.NextAsync(cancellation) is { } job)
            {
                // A job that has no end when it is disposed of is failed.
                using (job)
                {
                    using var working = CancellationTokenSource.CreateLinkedTokenSource(cancellation, job.Cancelled);
                    try
                    {
                        await settle(job, instrument, working.Token);
                    }
                    catch (OperationCanceledException) when (cancellation.IsCancellationRequested)
                    {
                        // The worker stops, which gives back the job it holds.
                        await claims.StopAsync();
                        throw;
                    }
                    catch (OperationCanceledException) when (job.Cancelled.IsCancellationRequested && !job.Settled)
                    {
                        await job.ReleaseAsync(instrument: instrument, cancellation: cancellation);
                    }
                    catch (Exception error) when (!job.Settled)
                    {
                        await job.FailAsync(error.Message, instrument: instrument, cancellation: cancellation);
                    }
                    catch (XynologError refused)
                    {
                        Console.Error.WriteLine($"The end of {job.Record.JobId} was not taken: {refused.Message}");
                    }
                }
            }
        }
        finally
        {
            try { await claims.StopAsync(); }
            finally
            {
                updates.Cancel();
                await following;
            }
        }
    }

    private static async Task FollowTokensAsync(AgentToken agent, HttpTransport transport, CancellationToken cancellation)
    {
        try
        {
            await foreach (var _ in agent.TokensChanged(cancellation)) transport.SetToken(agent.Token);
        }
        catch (OperationCanceledException) when (cancellation.IsCancellationRequested) { return; }
    }
}
```

## Reading and writing resources

Browse reads resource text, bytes, streams, graphs, anchored text, history, and
knowledge base metadata. Dispose a representation stream when finished with it.
A resource can hold several files, each a `Representation` whose `Rel` says what it is for. The one whose
`Rel` is `RepresentationRel.Display` is its content, and what a read gives.
`ResourceReaders.PrimaryRepresentation`, in `Xynolog.Resources`, gives that one of a `ResourceDescriptor`, null where
it lists none, and `ResourceReaders.PrimaryMediaType` its media type.
`Browse.ResourceRepresentationAsync` and `Browse.ResourceRepresentationStreamAsync` also take a `checksum`,
the `Checksum` of another of its representations as its description lists it, and give that one's bytes.

An image, a media player or a download link is given an address and nothing else, so it sends no credential.
`Auth.MediaUrlAsync` takes a resource and the `Checksum` of one of its representations, and gives a `MediaUrl` for it:
its `Url` opens that one file for `ExpiresInSeconds`, counted from the call, to whoever has it. A player that reads for
longer is given a new one before the old one ends.

`Yield.Resource` starts an upload immediately. Its bytes are a `ByteSource` of either kind:
`ByteSource.Held`, a `FileInfo` the SDK opens and reads, whose length is the file's size when the
upload begins, one length for every sending of it; or `ByteSource.Produced`, a function that opens
them afresh as a `Stream`, and their length when it is known. `ByteSources.ByteSourceOf` makes a
produced one of bytes held whole.
Each sending of the upload, the one sent again included, opens the source once and disposes what it
opened. A source that states no length is sent with no `Content-Length`. A source that cannot be
opened or read, or that
gives other than the length it states, ends the upload with a `TransportError` of code `error`, its
`InnerException` the source's own, and it is not sent again. Read what the upload reports once, each an
`UploadProgress`: the length before any bytes are sent, where the source states one, the bytes sent as they go, and
the resource made once the knowledge base has answered. Await the upload for the
created resource. Dispose an upload to abandon its request.

The file a resource is created with is its display. Its further files, such as the drawing a picture was made from,
come with it as `PutBinaryRequest.Representations`, or later, by `Yield.Representation`, which is an upload too and
gives, awaited, the representation as the resource holds it. Each is a `PutRepresentationRequest`, whose `Rel` is an
`AddedRepresentationRole`: what the file is for, which is never the display. An upload of several files is refused whole
or recorded: a refused file leaves no resource without it, and where a stop falls between the resource and one of its
files, the same upload sent again adds the file, unless another has taken its place since. It reports their bytes as one
count, with a length only where every source states one.

What a file was made with is the `Instrument` of its own request: `PutBinaryRequest`'s is the display's, and each
`PutRepresentationRequest`'s is that file's alone. `CreateFromTokenOptions`' is what a clone was made with.

`Yield.CreateFromTokenAsync` reads the source first and uploads the copy to the
`StorageUri` its options name, in a format that can be authored, using plain text
for other formats. `MediaTypes.CloneFormat` is that rule, and
`MediaTypes.StorageFileName` makes a file name of a title in a format, for a
program that proposes a place.

## A PDF's text

A PDF is annotated through its anchored text, its text with the place of each word, which is kept as one of the
PDF's files. `Browse.ResourceAnchoredTextAsync` asks the knowledge base for it and unpacks it. The words are found in its
`Text`, and `AnnotationTools.TextUnder` gives the ones under a rectangle a person drew. `AnnotationTools.PdfFragment`
writes the `FragmentSelector` that holds such a rectangle, and `AnnotationTools.PdfRectangle` reads one back, or gives
null where a selector finds none.

An anchored text may not be there yet, and reading it never waits for one. The `AnchoredTextAnswer` is an
`ExtractedText`, an `ExtractionDeclined` that says why there is no text to read, or an `AnchoredTextAbsent` when nobody
has added one. `Yield.DelegateAnchoredText` asks for the file to be read, and its follower says when the text is there.
A program that has read a file itself adds its text with `Yield.AnchoredText`, an upload too: a
`PutAnchoredTextRequest` says which bytes it was read from, its `ContentChecksum`, and, where those have a text
already, which one it `Replaces`. A resource whose bytes are its text, such as a Markdown file, has no anchored text and
needs none.

For a program that holds such a file already, `Xynolog.Resources.AnchoredTexts.UnpackAnchoredText` gives what is in it.

## Several knowledge bases

`Xynolog.Registry.XynologBrowser` keeps registered knowledge bases, the active
session, and open resources. Give it an `ISessionStorage` and a session factory,
such as `HttpSessionFactory`, then hold it with `await using`. `XynologBrowserConfig`
and `HttpSessionFactory` take a `TimeProvider` and a `Random` for the sign-ins and
sessions they make. `MemoryStorage`
lasts for the process. A shared store implements atomic `Update` and sends
`Subscribe` notifications for writes from other contexts.
`SignOutAsync` and `RemoveKbAsync` forget a knowledge base the registry holds an entry of, or one
a sign-in is stored for though its entry is gone, so no credential stays stored for want of an
entry. Any other id fails with `UnknownKbError`, as `SetActiveKbAsync` does, and changes nothing.

Use [browser redirect sign-in](#signing-in-with-a-browser-redirect) to add a signed-in knowledge base.

## Annotations

`Xynolog.Annotations.AnnotationTools` reads annotation bodies and selectors,
reconciles a quote against its source, and builds annotations from a whole resource,
plain text, or PDF anchored text. Spans count Unicode code points. `Reconcile` gives a
`ReconciledSpan`, one case for each way the quote was found, and only a fuzzy match names
its `MatchQuality`. `OfSpan` takes that span as it is, or a `TextSpan` found another way.
The builders derive the same ID when they are given the same resource, motivation, span,
and body. They stamp `created` from the `TimeProvider` they are given. They set no
`Creator`, `Generator`, `WasAttributedTo` or `Instrument`: the knowledge base sets those,
from the account that commits the annotation and the `instrument` of the commit, and
refuses an annotation that arrives with any of them.

## Testing a composition

`Xynolog.Testing` is part of the SDK assembly. Use `TestSessions.CreateTestSessionAsync`
for a real client and offline session. Call `SetToken` to simulate a live sign-in.
`FaultyTransport` scripts the bus over HTTP and SSE, with a request log and faults
for drops, delays, duplicates, and emit refusal. Queue responses by operation or
provide a `Respond` delegate. Use its `Other` handler for content endpoints.

`Liveness.AssertLivenessAxiomsAsync` runs a fresh composition for each fault schedule
and checks that its output speaks and awaited paths settle within a bounded time, which
it waits out on the `LivenessSpec`'s `TimeProvider`.
`Liveness.AssertExactlyOnceDeliveryAsync` checks that writes survive connection
transitions exactly once. Use a seeded `Random` with `FaultSchedules` and
`DeliveryOps` to replay the generated cases. For registry tests, `ScriptedSessions`
supplies gateway answers, identity and renewal. `TestSessionOptions` and `ScriptedSessions`
take the `ClientTiming` and `TransportTiming` a real client and session take, which the caller
states, and a `TimeProvider` and a `Random`, and hand them to the sessions they make. `SharedStorage.Context()` creates
another view of the same storage that hears writes from other contexts.

## The bus and transport

`client.Wire` accepts generated `BusChannels` and `BusOperations` values.
An `HttpTransport` is always given its channels and assumes none of its own: a full
client's is given `BusRegistry.BridgedChannels`, every channel delivered to everyone and
every operation's replies, as `XynologClient` and the sessions give theirs.
`BusRegistry.ReplyChannelsFor(requests)` names the result and failure channels of the
given operations, each once: the channels of a transport that awaits only those.
`BusRegistry.Unsubscribed(channel)` is the refusal of a request whose replies cannot
arrive, and `BusRegistry.PersistedEventTypes` the channels whose events the record keeps.
A typed request returns the channel's declared reply model; a reply whose payload is not
its channel's fails it with a `TransportError` saying "a payload on `<channel>` is not that
channel's: " and the payload's first fault. A typed read gives a `Heard<T>` for each frame:
a `Heard<T>.Delivered`, whose `Frame` is the `Delivered` Protocol states: the frame's
payload decoded, its envelope, who emitted it and the trace its reader's work continues (the one it was
sent under, or, for one sent under none, its `bus.recv` span's when the installed tracer records it), or, in the place of a frame the transport refused or whose payload is not its
channel's, a `Heard<T>.Refused` holding its `FrameRefusal`, the type Protocol states. The
refusal names the channel, the `Member` the frame's first fault is at, its way from the
frame (`payload.resourceId`, or `payload` for the payload itself), and the `Reason`, `FrameRefusalReason.Lacks` or
`FrameRefusalReason.Malformed`; it holds the payload as it came, the scope, and the frame's
correlation id whenever that can be read. The read goes on to the frames after it. A scoped
read keeps its resource subscribed until the enumerator ends. A failure whose `code` is none
of the codes `CommandError` names is read with no code, its other members kept, by a typed
read and by the request it answers alike.

A service answers a request with `client.Wire.AnswerAsync(operation, asked, handle)`, `asked` being
what a typed read of the operation's request channel gave (`Frames`, or `Bus.Heard` for a stream
of several channels). `handle` runs in the request's trace, and what it answers with is sent on
the result channel under the request's correlation id. A `CommandFailure` it throws sends its
`CommandError` on the failure channel as it is; any other exception sends a `CommandError` with
the exception's message, except the caller's own cancellation, which is thrown again with nothing
sent. A failure states again what its schema requires beyond `CommandError`'s,
as the request states it. A refusal is never handed to `handle`: it is answered on the failure
channel, saying "a frame on `<channel>` is not that channel's: " and its first fault, when it
carries a correlation id and states what the failure names, and is otherwise not answered.
`AnswerAsync` throws what the emit of the answer throws.

`client.Bus` carries local signals and receives frames from the wire. A
local signal carries no trace, whatever activity it is emitted in; a frame
from the wire keeps the trace its transport delivered it in.
Read an existing resource scope through the local bus, or use
`client.Wire.Frames` to hold the scope during the read. Bind initiation and
Beckon hover and sparkle stay local. Beckon attention and its other remote
signals return the gateway's subscriber count when it can count observers.

`Xynolog.Http.HttpTransport` carries SSE frames, emits, and correlated requests. It
supports resource holds, reconnects with per-resource watermarks, event deduplication,
credential renewal, and cancellation. Each frame observer has its own queue; a view of
several channels preserves their delivery order. It holds every frame to `BusFrame` before
it delivers it. `Frames(channel)` and `On(channel, handler)` give each frame as a
`ReceivedBusFrame`, and, in the place of a frame `BusFrame` does not allow whose channel is a
text of at least one character and whose scope is absent or a resource's id, a
`RefusedBusFrame` holding its `FrameRefusal`: both are `Carried`. A request awaiting the reply such a refusal's correlation
id names fails at once with a `TransportError` saying "a frame on `<channel>` is not that
channel's: " and the fault. Any other line the stream carries that is not a frame is told to
`Errors()` as a `TransportError` with no status, saying "the stream carried what is not a
frame: " and its first fault. The stream goes on after either. `HttpContentTransport` uploads multipart
content and reads resource bytes, descriptions, and annotations, and
conversations and their runs.

The transport accepts a caller-owned `HttpClient`. Its own HTTP handler uses no proxy.
Deadlines and backoffs use the public `TimeProvider` and `Random` constructor arguments;
the defaults are `TimeProvider.System` and `Random.Shared`. Every deadline is the SDK's own
on that `TimeProvider`: an `HttpClient` the SDK makes keeps no `Timeout`, and a caller-owned
one should keep `Timeout.InfiniteTimeSpan`. A stream that fails is opened again after an equal
jitter of a cap that doubles from `reconnectMs` to `maxReconnectMs`, and never sooner than a
refusal's `Retry-After`; once it has been reconnecting for `degradedThresholdMs` its state is
`Degraded`. Disposing the transport ends
its observers and requests and leaves a caller-owned HTTP client usable. Errors share
`Xynolog.Errors.XynologError`, with distinct transport and bus-request families.

HTTP response retries follow the shared boot, transport, and refresh rules.
The transport rule calls a request repeatable when its method cannot cause a second
effect, as a message's `PUT` to its turn cannot, or when it carries an `Idempotency-Key`,
as a resource's upload does. The upload of a text a model is given is neither: it is sent
again only with a renewed credential.
A repeatable request that got no answer is sent once more after `requestRetryPauseMs`;
one the caller cancelled, or whose deadline passed, is not.
The transport honors a whole-seconds `Retry-After` header.

Every emit, and every upload of a resource or of a file added to one, carries an
`Idempotency-Key` the transport makes once, and sends unchanged on each of its attempts,
including the one after a renewed credential.

`Retry.RetryWithBackoffAsync` does work again until it succeeds, fails in a way its
`retryable` refuses, or the attempts of its `RetryBudget { Attempts, InitialDelayMs, MaxDelayMs }`
run out, and throws the last failure as it was. Each wait is an equal jitter of a cap that doubles from the initial delay to
the maximum, and never shorter than the wait the failure stated. Its optional
`TimeProvider` and `Random` default to `TimeProvider.System` and `Random.Shared`.

## IDs and protocol types

`make generate` writes the models from `protocol/specs/src` into `src/Xynolog/Generated`
(`codegen/lib/csharp_sdk`): sealed records, closed record unions, wire enums, and checked
identifier structs. A schema keyword the models do not read fails generation.

Use `Xynolog.Types` for models and `Xynolog.Identifiers` for identifier kinds. Optional
members are nullable and absent when null. Open objects
retain unknown members as `JsonElement`; dates and URIs retain their wire spelling.
Tests round-trip resolved payloads from the shared wire, live, and worker corpora.

`Xynolog.Session.Identity` derives a knowledge base's DID and token audience
from its domain. It also derives person and agent DIDs from issuer subjects,
encoding each subject as one DID segment.

## Telemetry

Telemetry uses BCL `ActivitySource` and `Meter`; the application chooses its exporter.
`XYNOLOG_BUS_LOG` writes a line to stderr for each frame sent or received and each upload
and read of content, in the form every Xynolog SDK writes (`service-telemetry/log-lines.json`),
with credentials withheld according to the shared bus-log table. See [the wire driver](https://github.com/xynolog/sdk/blob/v0.8.6/csharp/sdk/conformance/README.md) for self-contained
builds and black-box conformance.

Working on the SDK itself? See [CONTRIBUTING.md](https://github.com/xynolog/sdk/blob/main/CONTRIBUTING.md).
