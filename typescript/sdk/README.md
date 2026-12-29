# @xynolog/sdk

[![Tests](https://github.com/xynolog/sdk/actions/workflows/ci.yml/badge.svg)](https://github.com/xynolog/sdk/actions/workflows/ci.yml?query=branch%3Amain+is%3Asuccess+job%3A%22Test+sdk%22)
[![codecov](https://codecov.io/gh/xynolog/sdk/graph/badge.svg?component=typescript-sdk)](https://app.codecov.io/gh/xynolog/sdk/components)
[![npm version](https://img.shields.io/npm/v/@xynolog/sdk.svg)](https://www.npmjs.com/package/@xynolog/sdk)
[![npm downloads](https://img.shields.io/npm/dm/@xynolog/sdk.svg)](https://www.npmjs.com/package/@xynolog/sdk)
[![License](https://img.shields.io/npm/l/@xynolog/sdk.svg)](https://github.com/xynolog/sdk/blob/v0.8.6/LICENSE)

The TypeScript SDK for [Xynolog](https://github.com/xynolog/sdk), an open platform for building
trusted AI knowledge bases: a shared workspace where humans and AI agents
annotate, connect and govern a corpus of documents.

This package is the client. With it a program reads and writes one knowledge
base: it adds resources, annotates and links them, searches them, gathers
context for a model, and hears what the other participants do as they do it.
A person's application and an AI agent use the same client. The SDK does not
tell them apart.

It has the same namespaces, methods and behaviour as the
[Rust SDK](https://github.com/xynolog/sdk/tree/v0.8.6/rust/sdk) ([`xynolog`](https://crates.io/crates/xynolog) on crates.io)
the [Python SDK](https://github.com/xynolog/sdk/tree/v0.8.6/python/sdk) ([`xynolog`](https://pypi.org/project/xynolog/) on PyPI)
the [Go SDK](https://github.com/xynolog/sdk/tree/v0.8.6/go) ([`github.com/xynolog/sdk/go`](https://pkg.go.dev/github.com/xynolog/sdk/go) on pkg.go.dev)
and the [Kotlin SDK](https://github.com/xynolog/sdk/tree/v0.8.6/kotlin/sdk), for Kotlin and Java programs,
and the five are held to the same [conformance suite](https://github.com/xynolog/protocol/tree/main/conformance/sdk).
New to Xynolog? The [Introduction](https://github.com/xynolog/docs/blob/main/builder/INTRODUCTION.md)
explains the domain and the ideas the API falls out of.

## Install

```bash
npm install @xynolog/sdk
```

Below 1.0 the minor number is the break, and the caret range npm writes into `package.json`
takes the releases up to the next minor and no further.

It runs in a browser and in Node. In a browser it needs Chrome 116, Firefox 124 or Safari 17.4,
or later: its transport joins abort signals with `AbortSignal.any`, which each of those was the
first version to have. A client speaks to a running knowledge base.
The [Quick Start](https://github.com/xynolog/docs/blob/main/builder/QUICK-START.md) sets one up on
your own machine.

## A first program

From a signed-in session, and the paper's bytes as `file`, a `ByteSource`, this ingests the
paper, has a model mark the concepts it mentions, gathers the context around
it, and generates a summary grounded in that context. Those are the [Quick Start](https://github.com/xynolog/docs/blob/main/builder/QUICK-START.md)'s
last two steps, from code, and the two that come next. [Connect](#connect) is
how a session comes to be signed in.

A `ByteSource` is opened afresh each time the upload is sent, so one sent
again after no answer reads it from its first byte. A `Blob` or `File` is one
the browser sends itself; anything else is `{ open, length? }`: `open` gives a
`ReadableStream` of the bytes, and `length` says how many there are, when that
is known. `byteSourceOf(bytes)` is one of bytes held whole.

```ts
// Ingest: the paper's bytes become a resource.
const { resourceId } = await session.client.yield.resource({
  name: 'Attention Is All You Need',
  file,                                   // a browser File, or byteSourceOf(bytes)
  format: 'application/pdf',
  storageUri: 'file://papers/attention-is-all-you-need.pdf',
});

// Annotate: a model reads it and marks each mention of a concept.
await session.client.mark.delegate(resourceId, { motivation: 'linking', entityTypes: ['Concept'] });

// Gather: the paper, its annotations, and what the knowledge base holds around it.
const context = await session.client.gather.resource(resourceId);

// Generate: a new resource, grounded in that context and linked to its source.
const done = await session.client.yield.delegate({
  yields: 'resource',
  title: 'Attention Is All You Need: a summary',
  storageUri: 'file://generated/attention-summary.md',
  context,
  task: 'summary',
});
// The job says what was made for it, by the record: here, a resource.
if (done.made && 'resourceId' in done.made) {
  console.log('The summary is', done.made.resourceId);
}

opened.dispose(); // what the sign-in gave (Connect): its client, then the session
```

Both resources, and every annotation the model made, are in the knowledge base
for the next participant, person or agent, to read and build on.

Where to go from here:

- The [Developer Guide](https://github.com/xynolog/docs/blob/main/builder/DEVELOPER-GUIDE.md) has
  each of these steps as a recipe, and the ones after them: reading, searching,
  annotating by hand, reacting to what others do, and testing.
- The [agent skills](https://github.com/xynolog/docs/tree/main/builder/skills) are whole scripts on
  this SDK, one per task, for an AI coding assistant to load: ingesting a
  corpus, annotating it, linking it, and the layers built on those.

## Connect

Sign-in happens at the knowledge base's identity provider, never at the gateway. A script uses
the device grant: it prints a URL, the person approves in any browser, and the sign-in is kept
where the script says, in a `SignInKept`. `XynologSession.fromKept` then opens a session over
it, which owns the token lifecycle (proactive refresh at the issuer, each renewal kept where the
sign-in is, disposal). There is no client-level signIn: the issuer decides how long an access
token lives and it is short — minutes, not hours — so anything that outlives one token needs a
session to renew it.

```ts
import { MemorySignIn, XynologSession, httpKb } from '@xynolog/sdk';
import { DEFAULT_CLIENT_TIMING, DEFAULT_TRANSPORT_TIMING } from '@xynolog/core';

const kb = httpKb({ id: 'my-watcher', label: 'My Watcher',
                    host: 'localhost', port: 4000, protocol: 'http' });
const kept = new MemorySignIn();
const clientTiming = DEFAULT_CLIENT_TIMING;
const transportTiming = DEFAULT_TRANSPORT_TIMING;
await XynologSession.signInDevice({
  kb,
  kept,
  transportTiming,
  onCode: ({ verificationUri, userCode }) => console.log(`Open ${verificationUri} and enter ${userCode}`),
});
const opened = await XynologSession.fromKept({ kb, kept, clientTiming, transportTiming });
const { resources } = await opened.session.client.browse.resources({ limit: 10 }).fresh();
opened.dispose(); // the client it was built with, then the session
```

`fromKept` gives an `OpenedSession`: the session, and the client it was built with. The session
only uses its client, so the two end together. The session asks the gateway who its token is,
and so learns who is signed in, unless it is given `validate: false`. What goes wrong, it says
on `session.errors$`, its one stream of it: its own errors (a `XynologSessionError`, such as
`session.refresh-exhausted`, or `session.save-refused` for a write its storage refused) and its
client's transport failures, each once, until it ends.

Where the sign-in is kept decides what a restart does. A `MemorySignIn` lives as long as the
process. `keptIn(storage, kb.id)` keeps it in a `SessionStorage` under `kb.id`, so distinct
scripts sharing one storage use distinct ids. An entry of the `SignInStore` is the sign-in
`xynolog login` keeps (below).

Already hold tokens? Keep the access and refresh pair in a `MemorySignIn` and open it with
`XynologSession.fromKept(...)`. `XynologSession.fromHttp(...)` takes a bare access token and the
`refresh` that renews it, which is given the token it renews, and gives an
`OpenedSession` too. A holder of tokens that builds no session over them renews a kept
sign-in with `renewKept(kept, holding, transportTiming)`.
`XynologClient.fromHttp({ baseUrl, token, clientTiming, transportTiming })` takes a bare token and never renews it, which suits
a one-shot script that finishes inside one token's life.

### The sign-in `xynolog login` keeps

A person who has run `xynolog login` has a sign-in the launcher keeps for each stack, in
`tokens.json` in the launcher's state home
([the sign-in store](https://github.com/xynolog/protocol/tree/main/definitions/schemas/sign_in_store)).
A `SignInStore` is that file, and `entry(key)` is where the sign-in of the stack `key` is kept.
`XynologSession.fromKept` builds a session over an entry; with nothing kept there, the session is
signed out. The session renews the sign-in by the contract's rules and keeps each renewal in the
file, so one sign-in serves the launcher and the script. An entry keeps only what the launcher's
script client was issued, and records no person, so a session over it keeps no caches.

```ts
import { XynologSession, SignInStore, httpKb } from '@xynolog/sdk';

const opened = await XynologSession.fromKept({
  kb: httpKb({ id: 'local:example.org-my-kb', label: 'My KB',
               host: 'localhost', port: 4000, protocol: 'http' }),
  kept: new SignInStore(signInFiles).entry('local:example.org-my-kb'),
  clientTiming,
  transportTiming,
});
```

The SDK reaches no file and takes no lock. The program gives the store a `SignInFiles` over
the state home's directory. `stateDir` computes that directory from the system and from what
HOME (USERPROFILE on Windows), XDG_STATE_HOME and LOCALAPPDATA say. The store tells each member
which file to use, and gives it the mode, the access list and the Windows offset. To share the
file with the launcher and the other SDKs, each member must do the following:

- **`lock`** takes an exclusive lock and waits until it holds it. On Unix that is `flock(2)`,
  never `fcntl` or `lockf`, whose locks do not exclude a `flock` on Linux. On Windows it is
  `LockFileEx` on the one byte at the offset given, or on the whole file. It opens the lock
  file for reading and writing, makes it with the mode given when it is not there, and never
  renames or removes it. It returns the function that lets the lock go.
- **`keepToOwner`** gives the directory the mode given. On Windows it gives the directory the
  access list for the SID of the user the process runs as.
- **`read`** returns null for a file that is not there, and throws on any other failure.
- **`replace`** writes a temporary file beside the document with the mode given, and renames it
  over the document. It removes the temporary file when that fails.

Each member is synchronous, as a `SignInKept` is. The store holds the lock from before its read
until after its rename, and never asks for it while it holds it.

To sign out, `signOut(kept, transportTiming)` revokes the refresh token at the issuer, when the issuer says where,
and forgets the sign-in whatever the issuer answers.

Every request these make, of the gateway and of the issuer, is sent with the `fetch` they are
given, or with the runtime's own when they are given none. `signInDevice`, `fromKept`,
`fromHttp`, `startAgentSession` and `XynologBrowser` take it in their options as `fetch`
(`startAgentSession` for the gateway: the issuer is asked with the one its `ServiceToken` was
made with); `ServiceToken` and `signOut` take it as their last argument, and
`createHttpSessionFactory` in its options as `fetch`. The certificates a request trusts, and the proxy it goes through, are that fetch's:
the SDK reads no setting of its own for either. In Node, a gateway whose certificate another
authority signed is reached with undici's `fetch` sent through an `Agent` that trusts that
authority; in a browser page, the browser decides.
[`@xynolog/http-transport`](https://github.com/xynolog/sdk/tree/v0.8.6/typescript/http-transport#the-fetch-it-sends-with)
says which requests that covers.

Every request these make waits the timing its caller gives them. A client's `ClientTiming`
bounds what it asks over the bus, and a transport's `TransportTiming` bounds each request it
sends over HTTP: of the gateway and of the issuer. Both are required wherever
something makes a request: `XynologClient`, `HttpTransport`, `XynologSession.fromKept` and
`fromHttp`, `XynologClient.fromHttp`, `createHttpSessionFactory`, `XynologBrowser` and
`getBrowser` take both, and `signInDevice`, `startAgentSession`, `ServiceToken`, `signOut`
and `renewKept` take the transport's. `DEFAULT_CLIENT_TIMING` and
`DEFAULT_TRANSPORT_TIMING`, from `@xynolog/core`, hold the values
[`timing.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/client/timing.ml)
gives; a caller that changes one spreads the record and names it:
`{ ...DEFAULT_TRANSPORT_TIMING, httpRequestTimeoutMs: 5_000 }`. The SDK fills in none of it.

## Eight verbs

Every operation belongs to one of eight flows: verbs for what a participant
does with a shared corpus. Four write, three read, and one directs
attention. Each is a namespace of the client.

| | Verb | What it does | Among its methods |
|---|---|---|---|
| Writing | `yield` | Introduce a resource, uploaded or generated from gathered context, add a file to one, and add a turn to a conversation | `yield.resource`, `yield.representation`, `yield.anchoredText`, `yield.message`, `yield.delegate` |
| | `mark` | Annotate a resource, and name a conversation | `mark.annotation`, `mark.delegate`, `mark.updateEntityTypes`, `mark.archive` |
| | `bind` | Resolve an ambiguous reference to a specific resource | `bind.body`, `bind.initiate` |
| | `frame` | Define and grow the schema vocabulary | `frame.addEntityTypes`, `frame.addTagSchema` |
| Reading | `browse` | Navigate, read and observe, including conversations and the knowledge base's engines | `browse.resource`, `browse.annotations`, `browse.conversations`, `browse.engines`, `browse.click` |
| | `match` | Search the corpus: resources by text, and candidates for a reference | `match.resources`, `match.search` |
| | `gather` | Assemble grounding context around a resource or an annotation, and list what refers to a resource | `gather.resource`, `gather.annotation`, `gather.referencedBy` |
| Attention | `beckon` | Direct attention across participants | `beckon.hover`, `beckon.sparkle`, `beckon.openResource` |

Beside the eight are `job` and `conversation`, and `auth` and `system` when the
client has a gateway. `auth.mediaUrl` gives the address of one file of a resource, for an
image, a player or a download link, which send no `Authorization` header. What each flow means is in
[protocol/contract/flows](https://github.com/xynolog/protocol/tree/main/contract/flows).

A job has whoever asked for it and, once it was taken, whoever holds it: a worker, or a person.
`mark.delegate`, `yield.delegate` and `yield.delegateAnchoredText` ask for one and follow it to
its end, and `job.create` asks and follows nothing. Each asks anybody, or the one its `askedOf`
names: `browse.profiles` gives everybody the knowledge base knows by name, and `job.workers` who
takes which jobs. `job.cancel` asks for a job to be stopped, and `jobDescription` reads from a
job what it asks for.

The calls of `frame`, `mark`, `bind` and `conversation` that record something, and `yield.turn`,
take an `instrument`, last and optional: what it was done with, such as a model, a text extractor, an application or a pen, each
an `Instrument` with a `name`, and maybe a `provider`, a `version` and `settings`. An upload
states its own in its request, and so does each further file it holds. It is your own word, which
the knowledge base records beside who acted, and never checks. Each call says its own, and none
is kept for the next. Who acted is never sent: the knowledge base names them, a person or
software alike, from the account that made the call.

## Conversations

A conversation is turns, each a message and the turn it comes after, so two
turns after one are two branches. A message is a resource, which people and
software annotate and refer to as any other. The caller makes the ids: a
conversation begins with its first turn, and a message sent again under one
turn's id is that turn. Given `question` and `answer`, each a `ByteSource`:

```ts
// A conversation begins with its first turn.
await client.yield.message(talk, asked, {
  name: 'Where does it begin?',
  file: question,
  format: 'text/markdown',
});

// What a model is given is recorded before the model is asked.
const given = await client.yield.givenText({
  madeAs: 'instructions',
  file: new Blob(['Answer in one sentence.']),
});
const instrument = [{ name: 'gemma3:27b' }];
await client.conversation.startRun(talk, run, asked, asked, [given.resourceId], undefined, instrument);

// Its answer is a turn after the question, and ends the run.
await client.yield.message(talk, answered, {
  name: 'In the hills',
  file: answer,
  format: 'text/markdown',
  priorTurnId: asked,
  runId: run,
  instrument,
});
```

`talk`, `run`, `asked` and `answered` are ids, made by `conversationId`, `runId` and `turnId`.

A run is one time a model is asked. `conversation.startRun` records what it is
given and shown before it is asked, `conversation.callTools` each tool it
calls before that is run, and `conversation.returnTool` what came of the call.
The turn that has its answer ends the run, and `conversation.endRun` ends one
that has none. `browse.conversations`, `browse.conversation` and
`browse.conversationRun` are live queries as the others are. No event says
that a run called a tool, so a run is read again when it ends.

## One call, two ways to consume

Every long-lived value is an `Observable` with an explicit one-shot path — from the same
call, take the value once or keep it live:

```ts
const resource = await client.browse.resource(rId).fresh();   // one-shot fresh read — no rxjs import
client.browse.resource(rId).subscribe((st) => {               // live — same call, typed states
  if (st.status === 'ready') render(st.value);                // pending | ready | failed
});
const found = await client.match.search(rId, refId, ctx);     // bounded streams ARE awaitable
```

Methods return one of: `Promise<T>` (atomic gateway ops),
`StreamObservable` (bounded progress — thenable, `await` resolves the final value),
`UploadObservable` (an upload — thenable, `await` resolves to what it was answered with),
`DelegationObservable` (a delegated job, given as it stands at each change — thenable, `await` resolves the job once it is complete),
`CacheObservable` (live queries — `.subscribe(...)` for `CacheState` emissions,
`.fresh()` for the explicit network read; deliberately NOT thenable, so a cache read can
never silently become a round trip), `ClaimsObservable` (a worker's claims — below), a count
(wire drives — below), or `void` (local signals). The
per-method table and the `.run()` rule for progress-plus-result live in
[docs' `builder/REACTIVE-MODEL.md`](https://github.com/xynolog/docs/blob/main/builder/REACTIVE-MODEL.md).

## Directing attention

Directing attention is protocol-level coordination, not browser-app fluff. An agent calls
`beckon.attention(resourceId, annotationId)` and every connected person's viewer scrolls to
the passage; `beckon.sparkleAll` lights it up; `beckon.openResource` opens a resource on
their screens. With no annotation, `beckon.attention(resourceId)` attends to the resource as a
whole. Each of these wire drives resolves with how many clients it reached.

The `void` signals (`beckon.hover`, `bind.initiate`, `mark.request`) are different: they stay
on one client's own bus, where its interface coordinates itself.

## A worker

A worker claims jobs from a knowledge base's queue, does each one, and says what became of
it. A program makes a `Worker` for each of its loops when it starts. A `Worker` is what it
accepts, each a `JobFilter`: the `mark` jobs of one motivation, or the `yield` jobs of one
kind. It has the engine it does them with, where it has one, and that engine's limits once
they are known. `client.job.claim(worker)` is its side of the queue. The `ClaimsObservable`
it returns hands out the jobs the worker comes to hold, one at a time, and a held job says
how it goes and how it ends.

A `Worker` outlives the client it was given to. The job in hand is the worker's, so a program
that makes a new client, as after a new sign-in, gives it the same `Worker`: an end that was
not answered is said again before the worker claims. The DOM has a global of the same name,
so import this one.

```ts
import { Worker, annotationOfSpan, reconcile, type Annotation, type Instrument, type QuotedText } from '@xynolog/sdk';

/** Your model: the passages of a text worth a highlight, each as the words it quotes. */
declare function passagesOf(text: string): Promise<QuotedText[]>;

const instrument: Instrument[] = [{ name: 'gemma3', provider: 'ollama' }];   // what it works with: the model it runs
const highlighter = new Worker(
  [{ jobType: 'mark', params: { motivation: 'highlighting' } }],
  { provider: 'ollama', model: 'gemma3' },
);
const claims = client.job.claim(highlighter);
claims.refused$.subscribe((refusal) => console.error(`refused: ${refusal.message}`));
claims.subscribe(async (job) => {
  // A completion is its verb's, so the verb is checked before `complete` is called.
  if (job.jobType !== 'mark') return job.fail(`this worker runs no ${job.jobType} job`);
  const text = await client.browse.resourceContent(job.resourceId);
  const quoted = await passagesOf(text);

  const annotations: Annotation[] = [];
  for (const words of quoted) {
    const span = reconcile(text, words);                      // where the text has the words, or null
    if (span) annotations.push(annotationOfSpan({ text, resourceId: job.resourceId, motivation: 'highlighting', span }));
  }
  await job.commit(job.resourceId, annotations, instrument);  // resolves once the record has them
  await job.complete({ found: quoted.length }, instrument);   // ends the attempt: the next job is claimed
});
```

- **A worker is an agent, and an agent is an account.** It signs in with its service account,
  whose token is its bearer, and the gateway names it by that account: `startAgentSession`,
  given the `ServiceToken` of its account as `service`, signs it in, learns its DID, and keeps
  the token fresh. The model it runs is no part of who it is: each act says that, as its
  `instrument`.
- **A worker signs in with a key.** Its credential is a `KeyCredential`: its issuer, its
  client id, and the RSA key the launcher hands it as `XYNOLOG_OIDC_CLIENT_KEY`, a PKCS#8
  PEM that `privateKeyFromPem` reads. Each grant carries an assertion signed for it alone,
  which the issuer checks with the public half registered on the client, and no secret is
  sent. A service account that holds a secret signs in with a `SecretCredential` instead.
- **A service reaches another as itself** with a `ServiceToken` made for its account: its
  `authorization()` is the `Authorization` header's value, the token held until it is due
  and one grant at a time.
- **An account has one token in a process.** A service that signs its agent in and asks
  another service as the same account makes both with one `ServiceToken`: the agent session
  is given it as `service`, and the other client asks it for the token (`token()`, or
  `authorization()` for the header). Whoever is refused the token names it to have it renewed
  (`renew(refused)`), and the agent session renews it so too, on its schedule: a token renewed
  already gives the one held, so a token both are refused, or that falls due, is renewed by
  one grant.
- **Its issuer says what it is called**, as it does of a person: the `name` claim of its
  token, by which readers name the agent.
- **It says what it used**, as the `instrument` of each call that takes one: each
  `job.commit`, the upload of what a `yield` job made, `job.complete`, and `job.fail` when its
  own work failed. Each message carries what its call was given, and the job keeps none for the
  next. An end the SDK says of itself, as when the claims stop while a job is held, carries
  none. The worker says nothing else about itself: the knowledge base names it, from the account
  it signed in as.
- **Its stream names `JOB_CLAIM_CHANNELS`**, and the reply channels of whatever else it
  awaits. A client whose stream does not is refused at once, as `bus.unsubscribed`.
- **It says who works here first.** Before any of its workers claims, a client tells the queue
  which workers its program runs: each by the id it was made with, what it accepts, and its
  engine and limits. It says so again when its stream opens again, when a worker is given to
  it or stopped, and when `worker.setLimits(limits)` states a limit. The answer is what the
  account's workers hold. A job a killed run of the program left is ended then, as a failure
  that may be tried again.
- **It claims when it is idle**: once the queue has that list, each time the end of a job is
  answered, and when a job it accepts is announced as waiting. A claim answered with nothing
  pending is no refusal, and the worker waits. `claims.refused$` gives each refusal: of a
  claim, of the list, or an answer that did not come.
- **The SDK builds what a worker commits.** `reconcile(text, quoted)` finds the words a model
  quoted in a text: a span of the text's own, with its offsets, or `null` when they are
  nowhere in it. `annotationOfSpan` builds the annotation of a span (its selectors, and its
  `body` if it has one), with an id derived from what the annotation is, so that committing it
  again after a retry writes nothing new; given a PDF's `anchored` text in place of `text`, it
  anchors the span by where it is on the page. That text is one of the PDF's files:
  `browse.resourceAnchoredText` reads it, or says that nobody has added one, and never waits
  for one. `yield.delegateAnchoredText` asks a worker to make it. A span that is not the text's throws a
  `SpanRefusedError`, whose `code` names the refusal. `annotationOfResource` builds an
  annotation of a resource as a whole, with no selector. Neither says who made the annotation
  or what with: the knowledge base sets both, and refuses an annotation that arrives with
  either.
  `reconcile` is one way to find a model's words in a text, with its own tolerance for a
  misquote: a worker that finds spans another way gives `annotationOfSpan` its own span. The
  builders make nothing a hand-written payload could not, so nothing a knowledge base relies
  on rests on them.
- **A held job describes its job**: `job.description` is its params as its verb reads
  them, a `MarkJobParams` for a `mark` job and a `YieldJobParams` for a `yield` job: a
  `GenerationJobParams` or an `AnchoredTextJobParams`, told apart by what it `yields`. It is
  without the members of `JobParams` the dispatcher adds. A job whose params are not its verb's is
  failed at once and never handed out.
- **A held job commits for itself**: `job.commit(resourceId, annotations, instrument, signal)`
  sends the batch as `mark:commit`, citing the job and the attempt, and resolves once the
  record says it has it. When no answer comes, or one that cannot be read, it sends the same
  batch again, for up to two minutes: an annotation is recorded once, by its `id`. The
  record's refusal rejects at once. A commit that fails otherwise rejects with the failure of its last sending, and the
  record may hold the batch all the same. One still waiting when the attempt is ended or the
  worker stops rejects as `bus.closed`. `signal`, an `AbortSignal`, lets the worker abandon
  one. A batch of no annotations sends nothing. A worker that commits names
  `JOB_COMMIT_CHANNELS` in its stream as well.
- **A held job ends once**: `complete`, `fail` or `release`. Each says the end and lets the
  job go, and the worker claims the next. `release` gives the job back: it waits for somebody
  again, with the units reached, and no try is spent. `claims.stop()` gives back a job still
  held.
- **An end is said until it is answered.** The call resolves with a `JobReply`: `accepted`,
  whether the attempt ended as was said, and the `job` as it stands. `accepted` is false when
  the job was no longer this worker's to end. An end the queue refuses for what it says, such
  as a result that is not the job's, is said once more as a failure, and the call rejects with
  that refusal.
- **`fail` says what went wrong, and the queue decides what follows.** It takes the error, the
  failure's class where it is known, and the units finished. `deterministic` is a failure no
  second attempt can change, and `withheld` an answer the model's provider withheld. The queue
  tries neither again. The `job` of the answer shows which it was: it waits again, or it has
  failed.
- **A stop is signalled.** `job.cancelled`, an `AbortSignal`, is aborted when somebody asks
  for the held job to stop, and when the queue no longer has it held in this attempt. The work
  stops where it can, and says `job.release()`: the job is cancelled then, where that was
  asked. Work that is done already is completed.
- **Each job has a trace of its own**, and a worker's author writes nothing for it. A claim
  is made in no trace, whatever span the job before it was ended in, and a job is handed
  over in the trace its reply arrived in, which is its claim's: the span a worker that
  exports telemetry opens around a job, and what the job sends from inside it, continue
  that trace. A reply that arrived in none is received in the transport's own
  `bus.recv:job:claimed` span, begun with no parent, and its job takes that span's trace
  when the installed tracer records it, or else a fresh one, unsampled, of random ids.
  `job.trace` is the same trace as a value, always a W3C carrier (`traceparent`, and
  `tracestate` when there is one): for what is done for the job where the hand-over does
  not reach, such as work passed to another process. OpenTelemetry's W3C trace-context
  propagator (`W3CTraceContextPropagator`) takes it as it is. The SDK reads and writes every
  trace as W3C trace context, whatever propagator the program installed, or none.
- **`claims.vitals()`** is what the worker can say of itself: when it last heard of a job that
  waits, was last given one, was active and ended one, the job it holds, and how many it has
  completed. **`claims.stalled$`** gives each held job that has shown no activity for fifteen
  minutes: no progress, no checkpoint and no commit. Its first reader is given the latest
  `ERRORS_KEPT_FOR_FIRST_READER_COUNT` stalls found before it came, in order.

A person can hold a job too, or a program that takes one by hand. `client.job.take(job)` takes
a job that waits, and `client.job.complete(job, result)` and `client.job.release(job)` end
it. Somebody who comes too late is answered, and nothing rejects: `accepted` is false, and the
`job` beside it says who has it. What they make for the job names it: `mark.annotation` and
`yield.resource` each take a `jobId` and an `attempt`, which are `job.metadata.id` and
`job.attempt`.

The [`xynolog-worker` skill](https://github.com/xynolog/sdk/blob/v0.8.6/skills/xynolog-worker/SKILL.md)
is a whole worker, sign-in to shutdown, and
[`protocol/contract/WORKER-CONTRACT.md`](https://github.com/xynolog/protocol/blob/main/contract/WORKER-CONTRACT.md)
is what a worker promises the dispatcher.

## Any transport

`XynologClient` is built against the `ITransport` / `IContentTransport` contracts from
`@xynolog/core`, not any particular wire. The HTTP adapter is re-exported here for convenience.

## What is in the package

- **`XynologClient`** — the verb-oriented coordinator: the eight flow namespaces, plus `job`
  and `conversation` (always present) and `auth`/`system` (present when constructed with gateway operations).
- **Annotation readers** — `getAnnotationExactText`, `getBodySource`, `getTargetSource`,
  `getEntityTypes`, `isStubReference`, `getTagCategory` and their siblings read an
  annotation whose target is an id or an object, whose selector is one or a list, and whose
  body is absent, one item or a list, so a script checks none of that itself. One table,
  `protocol/specs/src/annotations/reader-cases.json`, holds every SDK's readers to the same answers.
- **Annotation builders** — `reconcile`, `annotationOfSpan` and `annotationOfResource` turn
  the words a model quoted into annotations to commit: where the text has the words, the
  selectors of the span, and an id derived from what the annotation is. Every SDK has the
  three, and `protocol/specs/src/annotations/builder-cases.json` and `reconcile-cases.json` hold them
  to the same answers.
- **A worker's side of the job queue** — `Worker`, `job.claim`, the held jobs it hands out,
  `startAgentSession` and `privateKeyFromPem` for a worker's sign-in, and
  `JOB_CLAIM_CHANNELS` and `JOB_COMMIT_CHANNELS` for its stream.
- **Session layer** — `XynologSession` (per-KB auth, proactive token refresh, lifecycle),
  `XynologBrowser` (multi-KB orchestration), `SessionStorage` adapters, `SignInKept` and
  where a sign-in is kept (`MemorySignIn`, `keptIn`), `signOut`, the `httpKb` helper for
  endpoint shapes, and `SignInStore` and `stateDir` for the sign-in `xynolog login` keeps.
- **Flow state machines** — closure-based factories (`createMarkStateUnit`, `…Gather…`,
  `…Match…`, `…Yield…`, `…Beckon…`) holding each long-running flow as observables: what was
  gathered, with its `loading$` and `error$`, or the delegated `job$` as it stands, with its
  `failure$`; and `createJobsStateUnit`, every job of a knowledge base or of one
  of its resources as one `state$`, whoever asked for it; UI-shape-agnostic ([docs' `builder/STATE-UNITS.md`](https://github.com/xynolog/docs/blob/main/builder/STATE-UNITS.md)).
- **Helpers & types** — the cache primitive behind live queries
  ([`protocol/contract/CACHE-SEMANTICS.md`](https://github.com/xynolog/protocol/blob/main/contract/CACHE-SEMANTICS.md)),
  `createSearchPipeline`, branded ids, and the unified error hierarchy (`XynologError`,
  `BusRequestError`) re-exported so you catch every SDK error from one package. (The
  typed bus over a transport, `Bus`, lives in `@xynolog/core`; a client hands its own out as
  `client.wire`.)

This is everything a non-web consumer (TUI, mobile, daemon, agent) needs — nothing
page-shaped. Page-level state machines and components, including the **embeddable
`ResourceViewer`**, live in [`@xynolog/react-ui`](https://github.com/xynolog/sdk/tree/v0.8.6/typescript/react-ui).

## Documentation

The builder docs start at [docs' `builder/README.md`](https://github.com/xynolog/docs/blob/main/builder/README.md):
who the SDK is for, where it goes, and the docs in reading order.

- **[docs' `builder/DEVELOPER-GUIDE.md`](https://github.com/xynolog/docs/blob/main/builder/DEVELOPER-GUIDE.md) — start here to build.** Task-ordered recipes, connect through teardown.
- [docs' `builder/Usage.md`](https://github.com/xynolog/docs/blob/main/builder/Usage.md) — per-namespace API tour with concrete examples, plus SSE and error handling.
- [docs' `builder/REACTIVE-MODEL.md`](https://github.com/xynolog/docs/blob/main/builder/REACTIVE-MODEL.md) — the Promise-shape-over-Observable design.
- [docs' `builder/STATE-UNITS.md`](https://github.com/xynolog/docs/blob/main/builder/STATE-UNITS.md) — the state-unit pattern and its enforced axioms.
- [`protocol/contract/CACHE-SEMANTICS.md`](https://github.com/xynolog/protocol/blob/main/contract/CACHE-SEMANTICS.md) — the cache primitive's numbered behavioral contract.
- [`protocol/contract/TRANSPORT-CONTRACT.md`](https://github.com/xynolog/protocol/blob/main/contract/TRANSPORT-CONTRACT.md) — what every `ITransport` must honor; HTTP specifics in [TRANSPORT-HTTP.md](https://github.com/xynolog/protocol/blob/main/contract/TRANSPORT-HTTP.md). New transports implement the `@xynolog/core` interfaces directly — no inheritance from `HttpTransport`.

## Related packages

- [`xynolog`](https://github.com/xynolog/sdk/tree/v0.8.6/rust/sdk) — the Rust SDK, a full peer of this one, on [crates.io](https://crates.io/crates/xynolog)
- [`xynolog`](https://github.com/xynolog/sdk/tree/v0.8.6/python/sdk) — the Python SDK, on [PyPI](https://pypi.org/project/xynolog/)
- [`github.com/xynolog/sdk/go`](https://github.com/xynolog/sdk/tree/v0.8.6/go) — the Go SDK, on [pkg.go.dev](https://pkg.go.dev/github.com/xynolog/sdk/go), which the `xynolog` launcher is built on
- [`@xynolog/core`](https://github.com/xynolog/sdk/tree/v0.8.6/typescript/core) — domain types, `ITransport` contract, `Bus`, OpenAPI-derived schemas
- [`@xynolog/http-transport`](https://github.com/xynolog/sdk/tree/v0.8.6/typescript/http-transport) — HTTP transport (`HttpTransport`, `HttpContentTransport`)
- [`@xynolog/observability`](https://github.com/xynolog/sdk/tree/v0.8.6/typescript/observability) — OpenTelemetry tracing the SDK propagates across the bus
- [`@xynolog/react-ui`](https://github.com/xynolog/sdk/tree/v0.8.6/typescript/react-ui) — the embeddable `ResourceViewer` (bring-your-own-session) plus React hooks (`useResourceLoader`, `useMediaUrl`, `useObservable`) and the web `SessionStorage`; its docs cross-link the [Developer Guide](https://github.com/xynolog/docs/blob/main/builder/DEVELOPER-GUIDE.md)

## License

Apache-2.0 — see [LICENSE](https://github.com/xynolog/sdk/blob/v0.8.6/LICENSE).

Working on the SDK itself? See [CONTRIBUTING.md](https://github.com/xynolog/sdk/blob/main/CONTRIBUTING.md).
