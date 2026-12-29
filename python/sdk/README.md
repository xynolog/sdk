# xynolog

[![codecov](https://codecov.io/gh/xynolog/sdk/graph/badge.svg?component=python-sdk)](https://app.codecov.io/gh/xynolog/sdk/components)

The Python SDK for [Xynolog][xynolog], an open platform for building trusted
AI knowledge bases: a shared workspace where humans and AI agents annotate,
connect and govern a corpus of documents.

This package is the client. With it a program reads and writes one knowledge
base: it adds resources, annotates and links them, searches them, gathers
context for a model, and hears what the other participants do as they do it.
A person's application and an AI agent use the same client. The SDK does not
tell them apart.

It has the same namespaces, methods and live queries as the
[TypeScript SDK][sdk-typescript], the [Rust SDK][sdk-rust], the
[Go SDK][sdk-go] and the [Kotlin SDK][sdk-kotlin], and is held to the same [conformance suite][conformance]. New to Xynolog? The
[Introduction][introduction] explains the domain and the ideas the API falls
out of. Its code is TypeScript, and the ideas are this package's too.

## Install

```bash
pip install xynolog
```

Below 1.0 the minor number is the break, so take releases up to the next
minor: `pip install "xynolog~=<version>"`, where `<version>` is a release's,
takes that release and the later ones of its minor.

It requires Python 3.12 or later, and runs on asyncio. It is checked by
`mypy --strict` and by `pyright` in strict mode, and ships its types
(`py.typed`): a wrong id, a wrong payload for a channel and an unhandled code
or state are errors a type checker reports.

One package holds all of it: the client, the transport that carries it over
HTTP to a knowledge base's gateway, signing in, and the doubles a test is
built on. Its dependencies are `httpx`, `pydantic` and `opentelemetry-api`.

A client speaks to a running knowledge base. The [Quick Start][quick-start]
sets one up on your own machine.

## A first program

From a signed-in client, this ingests a paper, has a model mark the concepts
it mentions, gathers the context around it, and generates a summary grounded
in that context. Those are the [Quick Start][quick-start]'s last two steps,
from code, and the two that come next. [Signing in](#signing-in) is how a
client comes to be signed in.

```python
from xynolog.client import XynologClient
from xynolog.identifiers import ResourceId
from xynolog.transport import Transport, byte_source_of
from xynolog.types import GenerationJobParams, LinkingJobParams, PutBinaryRequest, ResourceMade


async def summarize(client: XynologClient[Transport], paper: bytes) -> ResourceId | None:
    # Ingest: the paper's bytes become a resource.
    created = await client.yield_.resource(
        PutBinaryRequest(
            name="Attention Is All You Need",
            file=byte_source_of(paper),
            format="application/pdf",
            storage_uri="file://papers/attention-is-all-you-need.pdf",
        )
    )
    paper_id = created.resource_id

    # Annotate: a model reads it and marks each mention of a concept.
    await client.mark.delegate(paper_id, LinkingJobParams(motivation="linking", entity_types=["Concept"]))

    # Gather: the paper, its annotations, and what the knowledge base holds around it.
    context = await client.gather.resource(paper_id)

    # Generate: a new resource, grounded in that context and linked to its source.
    done = await client.yield_.delegate(
        GenerationJobParams(
            yields="resource",
            title="Attention Is All You Need: a summary",
            storage_uri="file://generated/attention-summary.md",
            context=context,
            task="summary",
        )
    )
    # The job says what was made for it, by the record: here, a resource. A job that was declined made nothing.
    return done.made.resource_id if isinstance(done.made, ResourceMade) else None
```

Both resources, and every annotation the model made, are in the knowledge base
for the next participant, person or agent, to read and build on.

Where to go from here:

- The [Developer Guide][developer-guide] has each of these steps as a recipe,
  and the ones after them: reading, searching, annotating by hand, reacting to
  what others do, and testing. Its code is TypeScript, and the calls are this
  package's too.
- The [agent skills][skills] are whole scripts, one per task, for an AI coding
  assistant to load: ingesting a corpus, annotating it, linking it, and the
  layers built on those. They are TypeScript as well.

## Signing in

A transport sends the token it is given. Where the token comes from is one of
three things, and each keeps it renewed: half its lifetime before it expires,
at most five minutes before, and at once when the gateway refuses it.

**An agent** is an account, as a person is: it signs in at its issuer, and the
token its issuer grants is its bearer at the gateway. It is what a service
holds: a transport, its agent's token, and the channels it awaits replies on.
The gateway names it by its account; that DID, which the gateway answers at
`GET /api/users/me`, is who its work is attributed to: `agent.did`, once it is
signed in. The model it runs is no part of it: each act says that, as its
`instrument`.

```python
from xynolog.bus import reply_channels_for
from xynolog.http import AgentToken, HttpTransport, SecretCredential, ServiceToken
from xynolog.operations import JOB_CLAIM
from xynolog.timing import TransportTiming
from xynolog.watched import reached


async def work(gateway: str, issuer: str, secret: str) -> None:
    service = ServiceToken(SecretCredential(issuer=issuer, client_id="xynolog-smelter", client_secret=secret), timing=TransportTiming())
    async with (
        AgentToken(gateway, service=service, timing=TransportTiming()) as agent,
        HttpTransport(
            gateway, token=agent.token, refresher=agent.refresh, channels=reply_channels_for(JOB_CLAIM), timing=TransportTiming()
        ) as transport,
    ):
        print(f"working as {agent.did}")  # who its work is attributed to: its account, as the gateway names it
        print(await reached(transport.state, lambda state: state == "open"))  # its stream is open, as the agent
```

A service account proves itself to its issuer with its client secret
(`SecretCredential`), or with a key (`KeyCredential`, whose `private_key` is an
RSA key from `cryptography`; `private_key_from_pem` reads one from its PKCS#8
PEM, as a worker is handed it in `XYNOLOG_OIDC_CLIENT_KEY`): each grant then
carries an assertion signed for it alone (RFC 7523, `private_key_jwt`), which
the issuer checks with the public half registered on the client, and no secret
is sent. A worker signs in by its key; Xynolog's own services by their secrets.

**A person** is signed in at the issuer the knowledge base trusts, and the
sign-in is kept. [`xynolog login`][launcher] keeps one for each stack, and a
session here is built over it; a script on a machine with no launcher makes
its own by the device grant, which shows a code to approve in any browser. No
password passes through this process. Both are given the knowledge base's
target (`xynolog.types.KbTarget`: its id, its label and its endpoint), as the
other SDKs' are, and reach the gateway its HTTP endpoint names. An
application a person uses signs them in by a page redirect instead
([Several knowledge bases](#several-knowledge-bases)).

```python
from pathlib import Path

from xynolog.channels import BRIDGED_CHANNELS
from xynolog.http import DeviceCode, session_from_kept, sign_in_device
from xynolog.sign_in_store import FILE_NAME, SignInStore, state_dir, this_system
from xynolog.timing import ClientTiming, TransportTiming
from xynolog.types import KbTarget


def show(code: DeviceCode) -> None:
    print(f"Open {code.verification_uri} and enter {code.user_code}")


async def as_me(kb: KbTarget, home: str) -> None:
    directory = state_dir(this_system(), home=home, xdg_state_home=None, local_app_data=None)
    if directory is None:
        return
    # The sign-in of the stack `xynolog login` keys as the knowledge base's id.
    kept = SignInStore(Path(directory) / FILE_NAME).entry(kb.id)
    if await kept.held() is None:
        await sign_in_device(kb, kept, show, timing=TransportTiming())
    async with session_from_kept(
        kb, kept=kept, channels=BRIDGED_CHANNELS, client_timing=ClientTiming(), transport_timing=TransportTiming()
    ) as session:
        print(session.user.value, (await session.client.system.status()).version)
```

- **An agent whose renewal fails keeps the token it has** and tries again: a
  process holding a token that still works does not stop over one bad round
  trip. Signing in is the one step that raises. Its token is renewed once at a
  time: a request refused while it is renewed, for another refusal or on its
  schedule, is given what that renewal brings.
- **An account has one token in a process.** A service that signs its agent
  in and asks another service as the same account makes both with one
  `ServiceToken`: the agent is made with it, and the other client asks it for
  the token (`token()`, or `authorization()` for the header). Whoever is
  refused the token names it to have it renewed (`renew(refused)`), and the
  agent renews it so too, on its schedule: a token renewed already gives the
  one held, so a token both are refused, or that falls due, is renewed by one
  grant.
- **A person's session ends once, and says why.** A token the issuer will not
  renew ends it as `expired`, and a token the issuer has just issued and the
  gateway refuses ends it as `refused` (`on_auth_failed`). The sign-in is
  then forgotten, so a dead credential is never sent again. A renewal that
  got no answer, whenever it is made, a sign-in that could not be read among
  them, ends nothing: the session holds no token, keeps the sign-in, says why
  (`session.auth-failed` at its start, `session.refresh-exhausted` after),
  and renews it on the reconnect backoff or when a request is refused, handed
  the token that renewal was for. What a session does at its start and when it is refused is
  [`protocol/definitions/tables/session/cases.ml`][session-cases], row for row.
- **What went wrong is said once, on `session.errors()`**: the session's own
  errors, each a `SessionError`, and its transport's failures, on one stream
  in the order they were met. It takes no callback for them. Its first reader
  is given the latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT` said before it
  came, in that order, the oldest beyond them dropped: what the session said
  as it started, before `session_from_kept` handed it over, among them. The
  stream ends when the session ends: `session_from_kept` closes the client
  first and writes what it still owed, so what that met is said before the
  stream ends, and what the client meets once the session has ended is said
  nowhere. What is still kept then is dropped: a reader that comes after the
  end is given nothing.
- **A renewal spends its refresh token once.** Renewals asked for together are
  one request of the issuer, a renewal the issuer did not refuse is tried
  again inside a bounded budget, and one under way runs to its end whoever
  stops waiting for it. A session's close waits for it, so what the issuer
  rotated is kept for the next session; a refusal waiting on it is given no
  token, and the closed session takes none.
- **The store is the launcher's** ([`protocol/specs/src/sign-in-store`][sign-in-store]):
  the same file and the same lock, on macOS, Linux and Windows. A sign-in made
  here serves the launcher's verbs, and one it renewed serves this session.
  A renewal another program made meanwhile stands, and a stack it signed out
  stays signed out, as the store's `renewals` say, row for row.
  `MemorySignIn` keeps one for the life of the process instead, and
  `sign_out` revokes one at its issuer and forgets it.
- **`XYNOLOG_BUS_LOG` is the only environment variable the package reads**
  ([Telemetry](#telemetry)). Everything else it needs, it is given: an
  application reads its own environment (`HOME`, a secret, an address) and
  says what it found.
- **Its timing is its caller's.** Every maker that makes a request takes the
  record that bounds it, and it is required: `HttpTransport`, `ServiceToken`,
  `AgentToken`, `sign_in_device`, `sign_out`, `begin_sign_in` and
  `xynolog.http.oauth`'s functions take a `TransportTiming`; `XynologClient`
  and `Bus` a `ClientTiming`; and `session_from_kept`, `HttpSessionFactory`,
  `describe_connection` and `complete_sign_in` take both, `client_timing` and
  `transport_timing`, and pass them to everything they make, the issuer's
  requests among them. `ClientTiming()` and `TransportTiming()` hold the
  protocol's table, and the package builds neither itself.
- **Its HTTP client can be the application's.** Everything that makes a
  request over HTTP takes `http=`, an `httpx.AsyncClient` the application
  builds: `HttpTransport`, `ServiceToken`, `AgentToken`, `session_from_kept`,
  `sign_in_device`, `sign_out`, `HttpSessionFactory`, `begin_sign_in` and
  `complete_sign_in`. The certificates trusted and the proxy gone through are
  then that client's, so
  `httpx.AsyncClient(verify=ssl.create_default_context(cafile=path))` trusts
  what `path` lists. The package never closes a client it is given. Given none,
  it makes its own, which trusts `certifi`'s certificates and reads no
  environment variable: no proxy and no certificate file it was not given.

## Eight verbs

Every operation belongs to one of eight flows: verbs for what a participant
does with a shared corpus. Four write, three read, and one directs
attention. Each is a namespace of the client.

| | Verb | What it does | Among its methods |
|---|---|---|---|
| Writing | `yield_` | Introduce a resource, uploaded or generated from gathered context, add a file to one, and add a turn to a conversation | `yield_.resource`, `yield_.representation`, `yield_.message`, `yield_.delegate` |
| | `mark` | Annotate a resource, and name a conversation | `mark.annotation`, `mark.delegate`, `mark.update_entity_types`, `mark.archive` |
| | `bind` | Resolve an ambiguous reference to a specific resource | `bind.body`, `bind.initiate` |
| | `frame` | Define and grow the schema vocabulary | `frame.add_entity_types`, `frame.add_tag_schema` |
| Reading | `browse` | Navigate, read and observe, including conversations and the knowledge base's engines | `browse.resource`, `browse.annotations`, `browse.conversations`, `browse.engines`, `browse.click` |
| | `match` | Search the corpus: resources by text, and candidates for a reference | `match.resources`, `match.search` |
| | `gather` | Assemble grounding context around a resource or an annotation, and list what refers to a resource | `gather.resource`, `gather.annotation`, `gather.referenced_by` |
| Attention | `beckon` | Direct attention across participants | `beckon.hover`, `beckon.sparkle`, `beckon.open_resource` |

`yield` is Python's own word, so its namespace is `yield_`. Beside the eight
are `job`, `conversation`, `auth` and `system`. What each flow means is in
[protocol/contract/flows][flows].

## The client

A client is twelve namespaces over one transport: the
[eight verbs](#eight-verbs), one per [flow of the protocol][protocol], and
`job`, `conversation`, `auth` and `system` beside them. Each method is a
row of [`protocol/definitions/tables/client/surface.ml`][surface], the table every Xynolog SDK
is held to. `HttpTransport` is the transport this package ships: it reaches a
knowledge base's gateway, and sends the token it is given.

```python
from xynolog.channels import BRIDGED_CHANNELS
from xynolog.client import XynologClient
from xynolog.http import HttpTransport
from xynolog.identifiers import AnnotationId, ResourceId
from xynolog.timing import ClientTiming, TransportTiming
from xynolog.transport import Transport
from xynolog.types import HighlightingJobParams, JobCancelled, JobComplete, JobFailed, JobPending, JobProgress, JobRunning
from xynolog.watched import Variable


async def annotate(client: XynologClient[Transport], resource: ResourceId, annotation: AnnotationId) -> None:
    described = await client.browse.resource(resource).fresh()  # a query, read once
    text = await client.browse.resource_content(resource)  # asked once, answered once
    print(described.name, len(text))

    async for job in client.mark.delegate(resource, HighlightingJobParams(motivation="highlighting")):  # a job, followed
        match job:
            case JobPending():
                print("waiting:", job.metadata.id)  # what client.job.cancel names
            case JobRunning(progress=JobProgress(percentage=percentage)):
                print("under way:", percentage)
            case JobRunning():
                print("taken by", job.holder)  # who has said nothing of it yet
            case JobComplete():
                print("made:", job.made)  # what the record has of it
            case JobFailed() | JobCancelled():
                print("ended:", job.status)  # and then a JobError is raised

    reached = await client.beckon.attention(resource, annotation)  # a drive: how many the gateway reached
    client.browse.click(annotation)  # a signal: this viewer's own, never sent
    print(reached)


async def over_http(origin: str, token: str, resource: ResourceId, annotation: AnnotationId) -> None:
    async with (
        HttpTransport(origin, token=Variable[str | None](token), channels=BRIDGED_CHANNELS, timing=TransportTiming()) as transport,
        XynologClient(transport, transport.content, transport, timing=ClientTiming()) as client,
    ):
        await annotate(client, resource, annotation)
```

Every method returns one of nine shapes, and the table says which:

| Shape | In Python | |
|---|---|---|
| asked once, answered once | `async def` | a failure is raised |
| a long-running operation | `Running[T]` | awaited for its final value, or read with `async for` for every report and then the final value; one or the other, once |
| a job another party does | `Delegation` | awaited for the job once it is complete, or read with `async for` for the job at each change, the complete one last; one or the other, once |
| an upload | `Upload[T]` | awaited for what the knowledge base answered it with, read for its progress |
| a query | `Cached[T]` | building it sends nothing; `await query.fresh()` reads it once, and held with `async with` it is watched |
| a worker's claims | `Claims` | read with `async for`: each job the worker comes to hold, or what it was refused; a held job says how it goes and commits its own annotations, and `complete`, `fail` and `release` each end it, once |
| a signal | `def`, returning nothing | published on the client's own bus, or sent and not awaited |
| a drive | `async def` giving `int \| None` | how many participants the gateway reached, or nothing when it kept no count |
| a channel's events | `Typed[P]` | `async for`, each a `Heard[P]`: the event, its payload decoded, or a `FrameRefusal` in place of one refused |

- **A delegated job** (`mark.delegate`, `yield_.delegate`) is described by
  its parameters, which are the protocol's own shapes: one for each motivation
  of a `mark` job (`HighlightingJobParams`, `CommentingJobParams`,
  `AssessingJobParams`, `LinkingJobParams`, `TaggingJobParams`), and
  `GenerationJobParams` for a `yield` job, or `AnchoredTextJobParams` for one
  that reads a file for its text (`yield_.delegate_anchored_text`). Each takes
  what its job takes and nothing else. The job is asked of anybody, or of
  somebody by name with `asked_of`, a DID that `client.browse.profiles()` gives:
  a person can do a job, as a program can.
- **What a delegation gives is the job**, as the queue has it. Awaited, it is
  the `JobComplete`: its `made` is what was made for it, by the record (how many
  annotations, or the resource, or the text), and its `result` is what whoever
  did it said of the work, or a `JobDeclined`. Read, it is a `Job` at each
  change of it: as it was asked for first, which gives the id that
  `client.job.cancel` takes; then who holds it and how far they are; and the
  complete one last. A job whose attempt failed and that waits again is a
  `JobPending` with its `last_attempt`. The dispatcher announces each change,
  and the job's status is asked for only when something may have been missed:
  the stream opened again after a drop, an announcement was refused, or the
  queue let go of the job. A delegation ends as a `JobError` when the job failed
  for good (its `failure_class` says which kind of failure, where the failure
  has one) or was cancelled, and the job as it ended is given before that. It
  gives up on no job by itself, however long nobody takes it: whoever has it may
  need days. To stop waiting, cancel the task that waits. The job goes on.
- **A job need not be followed.** `client.job.create(job, asked_of)` asks for
  one and answers with it, `client.job.list` gives those the queue has, and
  `client.job.announce()` each change of any. `job_description(job)`, of
  `xynolog.job_description`, is what a job asks for, whoever asked for it.
- **`client.bus`** is the client's own bus: every frame its transport
  delivered, and every signal its own parts gave each other.
  **`client.wire`** is the bus over the transport, typed by channel.
- **A client is held with `async with`**: inside, it listens for what keeps
  its queries true, and it ends what it started on the way out. It does not
  close its transport: whoever opened that closes it, after the client. A
  session (`session_from_kept`) holds one as `session.client`.
- **A client is generic in its transport.** Code that takes a
  `XynologClient[Transport]` runs over HTTP and over a test's doubles alike.
- **What it sends unasked is the table's**: a search's ten candidates, a
  resource's context two links deep and ten resources wide. An option given
  as `None` is an option not given, and is not sent: a list's page, a
  context's window and how a search scores are the service's when unstated.
- **A write says what it was done with**, when you do. Each method of
  `client.frame`, `client.mark`, `client.bind` and `client.conversation` that
  records something takes an `instrument`, last, and so does
  `client.yield_.turn`: a list of `Instrument`s, the things it was done with,
  such as a model, a text extractor, an application or a pen. Each has a
  `name`, and may have a `provider`, a `version` and `settings`. It is your own
  word, which the knowledge base records beside who acted, and never checks.
  Each call says its own, and none is kept for the next. Who acted is never
  sent: the knowledge base names them, a person or software alike, from the
  account that made the call.

Why the shapes are these eight, in every SDK, is
[the reactive model][reactive-model].

## Live queries

A query is one of thirteen reads
([`protocol/definitions/tables/client/refresh.ml`][refresh] names them) that answer from the
client's cache. Read once, it asks the knowledge base now. Held with
`async with`, it is watched: its state now, and each state after it, until
the client closes.

```python
from typing import assert_never

from xynolog.client import XynologClient
from xynolog.errors import BusRequestError, TransportError
from xynolog.identifiers import ResourceId
from xynolog.transport import Transport
from xynolog.types import CacheStateFailed, CacheStatePending, CacheStateReady


async def watch(client: XynologClient[Transport], resource: ResourceId) -> None:
    async with client.browse.annotations(resource) as live:  # holds the resource's scope
        async for state in live:
            match state:
                case CacheStatePending():
                    print("asking")
                case CacheStateReady(value=annotations):
                    print(len(annotations), "annotations")
                case CacheStateFailed(error=BusRequestError() | TransportError() as error):  # a state, not a raise: the query lives on
                    print("failed:", error.code)
                case CacheStateFailed(error=error):  # whatever else the request failed with
                    print("failed:", error)
                case _:
                    assert_never(state)
```

- **A state is one of three**, and a `match` that leaves one out does not
  type-check. `CacheStateFailed` is the state of a query with no value whose request
  failed and failed again, and holds what it failed with: the SDK's error,
  with its `code`, or any other. It is not the end: the next watcher, an event or
  `query.invalidate()` asks again, and every watcher is shown what comes.
- **Watching is what asks.** The first watcher of a query starts its request,
  and watchers that arrive together share it. A later one is given what is
  held. A request that fails is made once more; a query that has a value
  keeps showing it whatever its refetches do.
- **A watched query stays true.** While a query of one resource is held, the
  client holds that resource's scope, so its events reach the client; and each
  event asks again for exactly the queries the refresh table gives it, writes
  the value an event carries, or ends an annotation that is gone. What events
  ask of one query inside a second is one request. A stream that dropped and
  returned asks again for what its events could not replay.
- **A read** (`await query.fresh()`) asks now, raises the failure it meets,
  and gives every watcher of the query its answer.
- **A watcher that falls behind** is given the latest state, not each one it
  missed: a state is what is true now.
- **A query is watched inside its client's `async with`**, which is what
  listens for the events. After the client closes, a watcher is given
  nothing and a read is refused as `bus.closed`.
- **A client can keep what its small queries hold**
  (`XynologClient(..., persistence=CachePersistence(storage=..., kb_id=...,
  person_key=person_key(did)))`), in a `xynolog.storage.SessionStorage` the
  application supplies, for one person, one key per query: a resource's
  description, its annotations, one annotation, the entity types, the tag
  schemas. The next client of the same knowledge base and person shows them
  at once and asks for each anew the first time it is watched.
  `session_from_kept(..., storage=...)` does this for a session from the
  start when its kept sign-in names its person, asked or not (`validate`),
  and otherwise once the gateway names them and the sign-in records them; a
  session that does not ask keeps for nobody then. It keeps the
  stream's place in each resource's scope with it (`xynolog.resume`), so the
  next session is sent what was recorded since. Forgetting a registry's
  stored sign-in, however it is forgotten, signing in again included, deletes
  what was kept for its person. A session the SDK builds writes only while
  the sign-in it holds names its person, and says each write its storage
  refuses on its errors (`session.save-refused`): the write stays owed, and
  is made with the next, or at the close, which loses what it still cannot
  write. A client you construct with a cache persistence of your own writes
  unchecked.

The behaviours every SDK's live queries are held to are numbered in
[the cache's semantics][cache-semantics].

## Conversations

A conversation is turns, each a message and the turn it comes after, so two
turns after one are two branches. A message is a resource, which people and
software annotate and refer to as any other. The caller makes the ids: a
conversation begins with its first turn, and a message sent again under one
turn's id is that turn.

```python
from xynolog.client import XynologClient
from xynolog.identifiers import ConversationId, RunId, TurnId
from xynolog.transport import Transport, byte_source_of
from xynolog.types import Instrument, PutGivenTextRequest, PutMessageRequest


async def ask(client: XynologClient[Transport], conversation: ConversationId, question: bytes) -> TurnId:
    # A conversation begins with its first turn.
    asked = TurnId("t-1")
    await client.yield_.message(
        conversation, asked, PutMessageRequest(name="Where does it begin?", file=byte_source_of(question), format="text/markdown")
    )
    return asked


async def answer(client: XynologClient[Transport], conversation: ConversationId, asked: TurnId, reply: bytes) -> None:
    # What a model is given is recorded before the model is asked.
    given = await client.yield_.given_text(PutGivenTextRequest(made_as="instructions", file=byte_source_of(b"Answer in one sentence.")))
    run, model = RunId("run-1"), [Instrument(name="gemma3:27b", provider="ollama")]
    await client.conversation.start_run(conversation, run, asked, asked, [given.resource_id], instrument=model)

    # Its answer is a turn after the question, and ends the run.
    await client.yield_.message(
        conversation,
        TurnId("t-2"),
        PutMessageRequest(
            name="In the hills",
            file=byte_source_of(reply),
            format="text/markdown",
            prior_turn_id=asked,
            run_id=run,
            instrument=model,
        ),
    )
```

A run is one time a model is asked. `conversation.start_run` records what it is
given and shown before it is asked, `conversation.call_tools` each tool it
calls before that is run, and `conversation.return_tool` what came of the call.
The turn that has its answer ends the run, and `conversation.end_run` ends one
that has none. `browse.conversations`, `browse.conversation` and
`browse.conversation_run` are live queries as the others are. No event says
that a run called a tool, so a run is read again when it ends.

## State units

A state unit holds one flow as state, for an application to read and watch:
a terminal, a daemon and an agent read one alike. It is built over a client it
never closes, inside a running event loop, and it hears the client's own bus
from the moment it exists. Each thing it holds is a `Watched[T]`: its value
now is `.value`, and `async for` gives that value and then each change, until
the unit ends. A new session has a new client, so a unit lasts as long as the
session it was built from. `dispose()` ends a unit, and so does leaving
`async with`, by which time what it had running has ended.

| Unit | holds | hears, or is told |
|---|---|---|
| `MarkStateUnit` (one resource) | the annotation being composed; the motivation being delegated, the job it asked for as it stands, and why that ended without completing | `client.mark.request`, `submit`, which name its resource; `request_delegate`, `cancel_pending`, `dismiss_job` |
| `GatherStateUnit` (one resource) | an annotation's context, and a resource's, each with its loading and its failure | `gather_annotation`, `gather_resource` |
| `MatchStateUnit` | nothing: it answers on the bus, under the asker's correlation id | `client.match.request_search` |
| `YieldStateUnit` | whether a generation runs, its job as it stands, and why it ended without completing | `generate`, `dismiss_job` |
| `JobsStateUnit` (a knowledge base, or one of its resources) | the jobs, whoever asked for them, the open ones and each that ended, for as long as the queue keeps it; whether they have been listed yet; and why the last listing failed | the dispatcher's word of each job, once it has listed them |
| `BeckonStateUnit` (one resource) | the annotation hovered | `client.beckon.hover`; an annotation opened, here or by another participant; `focus` |
| `HoverDwell` | nothing: it says an annotation is hovered once the pointer has rested on it for a delay, and none the moment the pointer leaves | `enter`, `leave` |
| `SearchPipeline[T]` | a query and the results of the query it settled on | `set_query` |

This shows what is hovered as it changes:

```python
from xynolog.state import BeckonStateUnit


async def show_hover(beckon: BeckonStateUnit) -> None:
    # What it holds now, then each change, until the unit is disposed.
    async for hovered in beckon.hovered_annotation_id:
        match hovered:
            case None:
                print("nothing hovered")
            case annotation:
                print("hovering", annotation)
```

What every SDK's units do is one table,
[`protocol/definitions/tables/client/state_units.ml`][state-units-cases], which this
package's tests run. The ideas behind them are in [State Units][state-units].

## A worker

A worker claims jobs from a knowledge base's queue, does each one, and says
what became of it. A program makes a `Worker` for each of its loops when it
starts. A `Worker` is what it accepts, each a `JobFilter`: the `mark` jobs of
one motivation, or the `yield` jobs of one kind. It has the engine it does them
with, where it has one, and that engine's limits once they are known.
`client.job.claim(worker)` is its side of the queue. What it returns hands out
the jobs the worker comes to hold, one at a time, and a held job says how it
goes and how it ends.

A `Worker` outlives the client it was given to. The job in hand is the
worker's, so a program that makes a new client, as after a new sign-in, gives
it the same `Worker`: an end that was not answered is said again before the
worker claims.

```python
from xynolog.annotations import QuotedText, annotation_of_span, reconcile
from xynolog.claims import JOB_CLAIM_CHANNELS, JOB_COMMIT_CHANNELS, HeldMarkJob, HeldYieldJob, Worker
from xynolog.client import XynologClient
from xynolog.http import AgentToken, HttpTransport, KeyCredential, ServiceToken, private_key_from_pem
from xynolog.identifiers import AnnotationId
from xynolog.timing import ClientTiming, TransportTiming
from xynolog.types import (
    Annotation,
    ClaimRefusal,
    Engine,
    Instrument,
    JobFailure,
    JobProgress,
    MarkJobDone,
    MarkJobFilter,
    MarkJobFilterParams,
)

# What the work is done with: your model, and who provides it.
ENGINE = Engine(provider="ollama", model="gemma3:4b")
INSTRUMENT = [Instrument(name=ENGINE.model, provider=ENGINE.provider)]


async def passages(text: str) -> list[QuotedText]:
    """Your model: the passages of a text it would highlight, each as the words it quoted. This one quotes the first line."""
    return [QuotedText(exact=text.partition("\n")[0])]


async def highlight(client: XynologClient[HttpTransport], job: HeldMarkJob) -> MarkJobDone:
    """Your work: read the resource, have its passages quoted, and commit a highlight of each one the text has."""
    text = await client.browse.resource_content(job.resource_id)
    quoted = await passages(text)
    await job.progress(JobProgress(percentage=50))
    highlights: dict[AnnotationId, Annotation] = {}
    for quote in quoted:
        # What a model quotes is not trusted: it is found in the text, as the text has it, or it is dropped.
        span = reconcile(text, quote)
        if span is not None:
            built = annotation_of_span(text, span, resource_id=job.resource_id, motivation="highlighting")
            # An annotation's id is worked out from what it is, so a passage quoted twice is one annotation.
            highlights[built.id] = built
    await job.commit(job.resource_id, list(highlights.values()), INSTRUMENT)
    return MarkJobDone(found=len(quoted))


async def work(gateway: str, issuer: str, client_id: str, key: str) -> None:
    # The process signs in at its issuer as its account, by its key: the agent its work is attributed to.
    service = ServiceToken(
        KeyCredential(issuer=issuer, client_id=client_id, private_key=private_key_from_pem(key)), timing=TransportTiming()
    )
    # What it takes, the `mark` jobs of one motivation, and the engine it does them with. A program makes each of its workers
    # once, when it starts, and gives it to whatever client it has.
    highlighter = Worker([MarkJobFilter(job_type="mark", params=MarkJobFilterParams(motivation="highlighting"))], ENGINE)
    async with (
        AgentToken(gateway, service=service, timing=TransportTiming()) as agent,
        # Its stream names what claiming and committing read. This worker awaits nothing else, so it names nothing else.
        HttpTransport(
            gateway,
            token=agent.token,
            refresher=agent.refresh,
            channels=(*JOB_CLAIM_CHANNELS, *JOB_COMMIT_CHANNELS),
            timing=TransportTiming(),
        ) as transport,
        XynologClient(transport, transport.content, transport, timing=ClientTiming()) as client,
    ):
        print(f"working as {agent.did}")
        # Leaving this block stops the worker. It lets go of a job it still holds, which waits for somebody again.
        async with client.job.claim(highlighter) as claims:
            # Each job the worker comes to hold, one at a time. The next is claimed once the queue has this one's end.
            async for handed in claims:
                match handed:
                    case ClaimRefusal():
                        # The queue refused, or did not answer. The worker goes on.
                        print(f"refused: {handed.message}")
                    case HeldYieldJob():
                        # No work was done, so there is nothing it was done with.
                        await handed.fail("this worker runs no yield job", JobFailure(failure_class="deterministic"))
                    case HeldMarkJob():
                        # A job whose end was not said by the end of this block is failed.
                        async with handed as job:
                            try:
                                result = await highlight(client, job)
                            except Exception as error:
                                await job.fail(str(error), instrument=INSTRUMENT)
                            else:
                                await job.complete(result, INSTRUMENT)
```

- **A worker is an agent.** Its process signs in at its issuer as its account,
  and the gateway names it by that account: the agent its work is attributed
  to. Any account the knowledge base lets in may claim: the queue asks who a
  worker is, and for no role.
- **Its issuer says what it is called**, as it does of a person: the `name`
  claim of its token, by which readers name the agent.
- **Its stream names `JOB_CLAIM_CHANNELS`**, and the reply channels of
  whatever else it awaits. The announcements that wake an idle worker reach
  only a stream that names them, so reading the claims of a client whose stream
  does not raises, as `bus.unsubscribed`.
- **It says who works here first.** Before any of its workers claims, a client
  tells the queue which workers its program runs: each by the id it was made
  with, what it accepts, and its engine and limits. It says so again when its
  stream opens again, when a worker is given to it or stopped, and when
  `worker.set_limits(limits)` states a limit. The answer is what those workers
  hold. A job a killed run of the program left is ended then, as a failure that
  may be tried again. The list is the account's, and takes the place of the one
  before it, so all the workers of an account are in one program.
- **It builds what it commits** with `reconcile` and `annotation_of_span`:
  [Building annotations](#building-annotations) says what each does.
- **It says what it did a job with**, as the `instrument` of each `commit`, and
  of `complete`, `fail` or `release`: here its model, and who provides it. A
  `yield` job's worker gives one to the upload of what the job made as well.
  Each message says what its own call was given, and the job keeps none for the
  next. An end the SDK says of itself, as when the worker stops while it holds a
  job, says none. Who did the work is never sent: the knowledge base names the
  worker, from the account it signed in as.
- **A held job commits for itself**:
  `await job.commit(resource_id, annotations, instrument)` sends the batch as
  `mark:commit`, citing the job and the attempt, and returns once the record
  says it has it. When no answer comes, or one that cannot be read, it sends the
  same batch again, for up to two minutes: an annotation is recorded once, by
  its `id`. A commit the record refuses fails at once. One that fails for want
  of an answer raises the failure of its last sending, and the record may hold
  the batch all the same. One still waiting when the attempt is ended, or when
  the worker stops, fails as `bus.closed`. To abandon one, cancel the task that
  awaits it. A batch of no annotations sends nothing. A worker that commits
  names `JOB_COMMIT_CHANNELS` in its stream as well.
- **It claims when it is idle**: once the queue has the list of its client's
  workers, each time the end of a job is answered, and when a job it accepts is
  announced as waiting. A claim answered with nothing pending is no refusal, and
  the worker waits. A `ClaimRefusal` is what the queue refused or did not
  answer, a claim or the list, and the worker goes on: it asks again when that
  can help. A job whose params are not its job type's, `MarkJobParams` or
  `YieldJobParams`, is no refusal either: it is failed at once as
  deterministic, its first fault the error, handed to nobody, and the worker
  claims again. While nobody reads the claims, a job claimed waits for the next
  read, and of the refusals the latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT`
  wait before it, in order, the oldest dropped beyond them. A held job's
  `accepted` says whether its worker accepts it: the dispatcher hands out no
  other, so one it does not is a job the two disagree about.
- **A held job describes its params**: `job.description` is what it was
  given to do, as its verb's schema read it and without what the dispatcher
  adds: a `MarkJobParams` on a `HeldMarkJob`, and on a `HeldYieldJob` a
  `GenerationJobParams` or an `AnchoredTextJobParams`, told apart by what it
  `yields`. Read the params there, not from `job.params`.
- **A held job ends once**: `complete`, with what its verb reports, `fail`, or
  `release`, which gives the job back with the units it reached: it waits for
  somebody again, and no try is spent. A second end is refused. `progress` and
  `checkpoint` are said as often as there is something to say.
- **An end is said until it is answered.** The call returns a `JobReply`:
  `accepted`, whether the attempt ended as was said, and the `job` as it stands.
  `accepted` is false when the job was no longer this worker's to end. An end
  the queue refuses for what it says, such as a result that is not the job's, is
  said once more as a failure, and the call raises that refusal.
- **A job is never left.** `async with job` fails a job its block gave no end,
  and leaving the claims' block stops the worker, which gives back the job it
  still holds. An end that is being said when the worker stops is waited for. A
  job that neither was ended nor is held with `async with` stays its worker's
  until the worker stops.
- **`fail` says what went wrong, and the queue decides what follows.** It takes
  the error, and as a `JobFailure` the failure's class where it is known, and
  the units finished. `failure_class="deterministic"` is a failure no second
  attempt can change, and `"withheld"` an answer the model's provider withheld.
  The queue tries neither again. The `job` of the answer shows which it was: it
  waits again, or it has failed.
- **A stop is signalled.** `job.cancelled` becomes true when somebody asks for
  the held job to stop, and when the attempt is over at the queue. The work
  stops where it can, and says `await job.release()`: the job is cancelled then,
  where that was asked. Work that is done already is completed.
- **Each job has a trace of its own**, and a worker's author writes nothing
  for it. A claim is made in no trace, whatever span the job before it was
  ended in, and `async with job` runs its block in the trace the job's
  reply arrived in, which is its claim's: a span a worker that exports
  telemetry starts in the block continues that trace. `job.trace` is the
  same trace as a value, a `TraceCarrier` (`traceparent`, and `tracestate`
  when there is one): for what is done for the job where its block does not
  reach, such as another task, which enters it with
  `with xynolog.telemetry.continuing(job.trace):`. Every message the job
  sends, each sending of its commits among them, is in its trace
  wherever it is sent from: in the span current there when that span is of the
  job's trace, so a worker's spans for the job nest, and continuing the job's
  trace when a span of another trace is current, or none.
  A job whose reply arrived in no trace has one all the same, begun for it
  alone as its reply is read, and every message the SDK sends for it on its
  own, how it ends when its params are not its job type's or when the worker
  stops, and the question how it stands, is sent in the job's trace. That trace is the one the reply's arrival began: its
  `bus.recv:job:claimed` span, of no parent, begun through the tracer the
  process installed, so that tracer's sampler says whether it is sampled.
  With none installed, its ids come from a cryptographic random source and
  it is unsampled (`-00`).
- **`claims.vitals()`** is what the worker can say of itself: when it last
  heard of a job that waits, was last given one, was active and ended one, the
  job it holds, and how many it has completed, as a `WorkerVitals`: an engine's
  `WorkerEngineHealth` less the engine and its jobs.
  **`claims.stalled()`** tells of each held job that has shown no activity for
  fifteen minutes: no progress, no checkpoint and no commit. Its first reader is
  given the latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT` found before it came,
  in order; it ends when the claims are closed, once a job still held has
  been given back, and what is still kept then is dropped.

A person can hold a job too, or a program that takes one by hand.
`client.job.take(job, instrument)` takes a job that waits, and `complete` and
`release` of `client.job` end it. Somebody who comes too late is answered, and
nothing is raised: `accepted` is false, and the `job` beside it says who has it.
What they make for the job names it: a `MarkAnnotationRequest` and an upload each
have a `job_id` and an `attempt`, the `id` in the job's `metadata` and its
`attempt`.

What a worker promises the dispatcher is [the worker contract][worker-contract],
and [its conformance suite][worker-conformance] holds this package to it.

## Building annotations

What a worker commits is annotations, and `xynolog.annotations` builds them.
It has three builders, the same three in every Xynolog SDK, so that a
highlight recorded by a worker in Python is the annotation a worker in
TypeScript or in Rust records, with the same id.

| Function | What it does |
|---|---|
| `reconcile(text, quoted)` | Finds the words a model quoted in a text. `quoted` is a `QuotedText`: the words (`exact`) and, when the model gave them, the words just before and just after (`prefix`, `suffix`). It answers a `ReconciledSpan`, or `None` when the text does not have the words |
| `annotation_of_span(text, span, resource_id=…, motivation=…, body=…)` | Builds the annotation of a span of a text, or of a PDF's anchored text: its selectors and its id, with the body as given. A span that is not the text's raises `SpanRefusedError` |
| `annotation_of_resource(resource_id, motivation=…, body=…)` | Builds an annotation of a resource as a whole, which has no selector. The link from a resource to one generated from it is one |

```python
from xynolog.annotations import (
    QuotedText,
    annotation_exact_text,
    annotation_of_resource,
    annotation_of_span,
    body_source,
    is_highlight,
    reconcile,
    target_source,
)
from xynolog.identifiers import ResourceId
from xynolog.types import AnchoredText, Annotation, SpecificResource


def highlight(text: str, quoted: QuotedText, resource: ResourceId) -> Annotation | None:
    """A highlight of the words a model quoted, or nothing when the text does not have them."""
    span = reconcile(text, quoted)  # where the words are, as the text has them, with the text's own context
    if span is None:
        return None
    return annotation_of_span(text, span, resource_id=resource, motivation="highlighting")


def highlight_of_a_pdf(anchored: AnchoredText, quoted: QuotedText, resource: ResourceId) -> Annotation | None:
    """The same of a PDF: the words are found in its anchored text, and selected by rectangles on its pages."""
    span = reconcile(anchored.text, quoted)
    if span is None:
        return None
    return annotation_of_span(anchored, span, resource_id=resource, motivation="highlighting")


def link_to_what_was_generated(source: ResourceId, generated: ResourceId) -> Annotation:
    """The link from a resource to one generated from it: an annotation of the resource as a whole."""
    names_it = SpecificResource(type="SpecificResource", source=generated, purpose="linking")
    return annotation_of_resource(source, motivation="linking", body=names_it)


def describe(annotation: Annotation) -> str:
    """What an annotation says, read without narrowing its target, its selector or its body by hand."""
    on = target_source(annotation.target)
    if is_highlight(annotation):
        return f"{annotation.id}: a highlight of {annotation_exact_text(annotation)!r} in {on}"
    return f"{annotation.id}: {annotation.motivation}, from {on} to {body_source(annotation.body)}"
```

- **Nothing a model says is trusted.** `reconcile` looks for the quoted words
  as they are. When the text does not have them so, it looks without regard
  to white space and to the form of quotation marks and dashes, then without
  regard to letter case, then for the nearest stretch within one edit for
  each twenty characters of the quote. Where the text has the words in more
  than one place, the model's prefix and suffix choose among them.
- **A span is the text's own.** A `ReconciledSpan` has where the words are
  (`start`, `end`), the words as the text has them (`exact`), what the text
  has on either side (`prefix`, `suffix`), and how it was found
  (`anchor_method`, and `match_quality` for a looser search). It goes to
  `annotation_of_span` as it is.
- **`reconcile` is one way to find a model's words**, with its own tolerance
  for a misquote. A worker that finds its spans another way gives
  `annotation_of_span` a `TextSpan` it made itself.
- **The builders make nothing a hand-written annotation could not**, so
  nothing a knowledge base relies on rests on them.
- **An offset counts Unicode code points**, which is what a `str` is indexed
  by: `text[span.start:span.end]` is `span.exact`.
- **A rectangle on a page of a PDF** is held in a `FragmentSelector`.
  `pdf_fragment` writes the selector of a `PdfCoordinate`, for an annotation
  drawn on the page, and `pdf_rectangle` reads the rectangle back, or gives
  `None` where a selector finds none.
- **The text it is counted in is `client.browse.resource_content`'s**: the
  resource's bytes read as a browser reads them, by
  [the rule every Xynolog reader keeps][resource-text]. The charset is the one
  the content type states and a label of the Encoding Standard, a byte-order
  mark decides over it, and what the encoding does not have is U+FFFD. A
  charset that is not decoded raises `TransportError`, and
  `client.browse.resource_representation` gives the bytes. A media type
  whose text is not its bytes raises it too: a PDF's text is its anchored
  text, and an image has none.
  `xynolog.resources.decode_representation(data, media_type)` is the same
  reading, of bytes a program already holds.
- **A span is checked before anything is built.** One that is not the
  text's raises `SpanRefusedError`, and its `code` says which of seven
  refusals it is: `span-out-of-range`, `exact-mismatch`, `prefix-mismatch`,
  `suffix-mismatch`, and for a PDF `nothing-located`, `exact-not-covered` and
  `item-out-of-range`. The last is said of the PDF's anchored text and not of
  the span: one of its items is no stretch of its text, so no span of it is
  built. A span `reconcile` found in a text is not refused for that text.
- **A PDF is annotated through its anchored text**, its text with the place of
  each word, which is kept as one of the PDF's files.
  `client.browse.resource_anchored_text` asks for that file by its media type
  and unpacks it: which file it is, the knowledge base says. The words are found in its `text`, and the annotation selects them by a
  rectangle for each line they touch, and by their quote.
- **An anchored text may not be there yet**, and reading it never waits for
  one: the answer is the text, a decline that says why there is none to read,
  or that nobody has added one. `client.yield_.delegate_anchored_text` asks a
  worker to read the file, and its follower says when the text is there. A
  program that has read a file itself adds its text with
  `client.yield_.anchored_text`. A resource whose bytes are its text, such as a
  Markdown file, has no anchored text and needs none.
- **An annotation's id is worked out from what it is**: its resource, its
  motivation, its span and its body. Building the same annotation again gives
  the same id, and committing it again changes nothing, so a job that is run
  a second time writes no annotation twice.
- **What they build says neither who made it nor with what.** The knowledge
  base adds both: who, from the account that commits it, and with what, from
  the commit's `instrument`. It refuses an annotation that says either itself.
- **The readers read any annotation**, built here or answered by a knowledge
  base, whatever shape its target, its selector and its body take:
  `target_source`, `annotation_exact_text`, `body_source`, `is_highlight` and
  the rest.

The rules are case tables that every SDK runs:
[`reconcile_cases.ml`][reconcile-cases], [`builder_cases.ml`][builder-cases]
and [`id_cases.ml`][id-cases].

## Several knowledge bases

`xynolog.registry` is what an application a person uses holds beside its
knowledge bases: the list it has registered, which one is active and that
one's session, and what the person has open in each. It keeps all of it in a
`SessionStorage`, under the keys every SDK's registry uses
([`stored.ml`][stored-keys]), so a registry made again over the same storage
picks up where the last one was.

```python
from xynolog.identifiers import ResourceId
from xynolog.registry import SessionFactory, XynologBrowser, XynologBrowserConfig
from xynolog.storage import SessionStorage
from xynolog.watched import reached


async def pick_up_where_i_was(storage: SessionStorage, sessions: SessionFactory) -> None:
    config = XynologBrowserConfig(storage=storage, session_factory=sessions)
    async with XynologBrowser(config) as browser:
        for kb in browser.kbs.value:
            print(kb.label, kb.did, browser.kb_session_status(kb.id))
        # Held, the registry brings up the active knowledge base's session.
        await reached(browser.active_session, lambda session: session is not None)
        browser.add_open_resource(ResourceId("res-1"), "Notes")
        print([tab.name for tab in browser.open_resources.value])
```

- **One session is live at a time.** `set_active_kb` closes the active one's
  session and brings up the next: its readers see no session, then the new
  one. `session_activating` says a session is on its way. A session is built
  by the `SessionFactory` the registry is given;
  `xynolog.http.session.HttpSessionFactory` builds one over a knowledge base's
  gateway, renewing its token at the issuer its stored sign-in names, and
  keeping its caches in the registry's storage.
- **A sign-in lands on the knowledge base that answered.**
  `xynolog.http.session.begin_sign_in` remembers a pending sign-in and gives
  the address to send the person to; `complete_sign_in`, given the address the
  issuer sent them back to, exchanges the code, asks the knowledge base who it
  is, and registers it under what it says. Its did is what an entry is matched
  by, never the address a person typed or the row they clicked; what they
  believed is said back (`SignInOutcome.expected`) for the application to set
  against it. The grant itself is `xynolog.http.oauth`'s:
  `begin_authorization` and `complete_authorization`, the authorization-code
  grant with PKCE, and `describe_connection`, the question a completed sign-in
  asks.
- **What a session's arrival checks.** When a session comes up, the knowledge
  base is asked who it is, and each open resource is checked against it. A
  different knowledge base answering voids what was open and raises
  `kb_identity_conflict` on the session's signals; a resource the knowledge
  base says is gone is closed; no answer changes nothing.
- **The registry is the one reader of each session's errors**, from the
  first thing the session said until they end with it. Each of the session's
  own errors is said on `browser.errors()`, and a request refused for lack
  of permission raises `permission_denied`. Every other failure of the
  session's transport is left alone: a token the gateway refuses is renewed
  by the transport that sent it. A factory reads none of them, so a session
  your own `SessionFactory` builds is read the same way. The first reader of
  `browser.errors()` is given the latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT`
  said before it came, in order, and what is still kept when the registry
  closes is dropped.
- **Another context's writes are heard.** Each change to what is open is made
  against what the storage holds, as one step (`SessionStorage.update`), and
  a storage that hears what another window or process writes
  (`SessionStorage.subscribe`) has the registry follow it, save which
  knowledge base is active, which is each registry's own: it holds the
  knowledge bases the storage holds, activating the first left when the
  active one is removed; it ends the active session when its sign-in is
  deleted, and opens one when a sign-in is stored for it; and it shows what
  is open and was last viewed.

## Testing what is built on it

`xynolog.testing` gives a real client over doubles. Its namespaces, its cache
and its deadlines are the client's own; only what it speaks through is
scripted. A test says what the knowledge base answers, runs the code under
test, and reads what that code asked.

```python
from xynolog.client import XynologClient
from xynolog.identifiers import ResourceId
from xynolog.testing import create_test_client
from xynolog.timing import ClientTiming
from xynolog.transport import Transport


async def title_of(client: XynologClient[Transport], resource: ResourceId) -> str:
    return (await client.browse.resource(resource).fresh()).name.title()


async def a_title_is_its_resources_name_in_title_case() -> None:
    made = create_test_client(timing=ClientTiming())
    made.transport.queue_reply(
        "browse:resource-requested",
        [
            {
                "resource": {"@context": "https://schema.org", "@id": "res-1", "name": "a page of notes", "representations": []},
                "lastSequence": 1,
            }
        ],
    )

    async with made.client as client:
        assert await title_of(client, ResourceId("res-1")) == "A Page Of Notes"

    # What the code under test asked of the knowledge base, as it was sent.
    assert [(asked.channel, asked.payload) for asked in made.transport.request_log] == [
        ("browse:resource-requested", {"resourceId": "res-1"})
    ]
    await made.transport.close()
```

- **`FaultyTransport`** is a transport with no wire. `queue_reply` says what
  the gateway answers the next requests of an operation with, and
  `refuse_when` has it answer with a failure. A reply that names what it
  answers for, as a gathered context names its resource, takes that from the
  request, so a test queues the response alone. A schedule of `Deliver`,
  `DropReply`, `Delay`, `DuplicateReply` and `RejectEmit` says what the wire
  does to each request in turn, so a lost reply and the retry after it can be
  scripted. It is always given the `channels` its stream names, as an
  `HttpTransport` is, and carries only what such a stream carries: a frame on
  one of them, and a frame on a channel a resource's scope carries, on the
  scope of a resource it holds. `request_log` and `emitted` are what was sent,
  each frame of `emitted` in the trace it was sent in;
  `deliver` carries a frame in as the bus would; `set_state` drops the stream
  and brings it back.
- **`InMemoryContent`** keeps what is uploaded and what a test seeds, a
  resource's display and the files beside it, each read by its checksum, and
  gives a conversation and a run as a test seeded them.
  **`StubGateway`** answers the gateway's own operations as a test scripted
  them. Each records the calls made of it.
- **A double refuses what nobody scripted, by name.** A request with no
  answer scripted fails naming its operation, and a read of content nobody
  stored fails naming the resource. None answers with a value of its own
  making, so a test that forgot to say something fails where it forgot.
- **`create_test_client`** takes the doubles a test built, or makes ones
  nothing is scripted on, its transport given a full client's channels,
  `BRIDGED_CHANNELS`; and the client's own timing, which it requires as a
  real client does, and persistence.
- **`create_test_session`** gives a real `XynologSession` over the test
  client it is given, with the transport timing it is given, ready as soon as
  it is held, holding a token only if its sign-in was kept.
- **`xynolog.testing.axioms`** holds a state unit, a program's own too, to the
  rules every unit keeps. **`xynolog.testing.liveness`** holds a composition
  over the bus to the liveness rules: under generated fault schedules every
  output says something and every awaited path settles, within a bound
  (`assert_liveness_axioms`), and anything shaped like a connection delivers
  each event exactly once, wherever a transition lands among the writes
  (`assert_exactly_once_delivery`). This package's own transport and client
  are held to them. Both draw their cases with Hypothesis, which the extra
  `xynolog[axioms]` installs.
- **`ScriptedSessions`** is a `xynolog.registry.SessionFactory` of real
  sessions over scripted transports, one a knowledge base, for a test of a
  registry: a test says what each knowledge base answers, who a token is and
  what a renewal gives. It takes the client and transport timing each session
  keeps, as `HttpSessionFactory` does. **`SharedStorage`** is a storage several contexts
  share, each hearing what the others write, as two windows do.

## The bus

Under the namespaces is the bus, and a program can speak on it directly. A
transport is held with `async with`. Its stream opens inside, once there is
a token, and everything it started has ended on the way out.

```python
from xynolog.bus import Bus
from xynolog.channels import BRIDGED_CHANNELS, MARK_ADDED
from xynolog.errors import BusRequestError
from xynolog.http import HttpTransport
from xynolog.identifiers import ResourceId
from xynolog.operations import BROWSE_RESOURCE_REQUESTED
from xynolog.timing import ClientTiming, TransportTiming
from xynolog.types import BrowseResourceRequest, Delivered, FrameRefusal
from xynolog.watched import Variable


async def read(origin: str, token: str, resource: ResourceId) -> None:
    async with HttpTransport(origin, token=Variable[str | None](token), channels=BRIDGED_CHANNELS, timing=TransportTiming()) as transport:
        bus = Bus(transport, ClientTiming())
        try:
            reply = await bus.request(BROWSE_RESOURCE_REQUESTED, BrowseResourceRequest(resource_id=resource))
        except BusRequestError as error:
            print(error.code)  # "bus.not-found", "bus.timeout", …: a closed vocabulary
            return
        print(reply.response.resource.name)

        # A resource's channel is read for the resource: the read holds its scope, and lets go on the way out.
        async with bus.frames(MARK_ADDED, resource) as added:
            async for heard in added:
                match heard:
                    case Delivered():
                        print(heard.scope, heard.payload.type)
                    case FrameRefusal():
                        print(f"a frame on {heard.channel} refused at its `{heard.member}`: {heard.reason}")
```

- **The bus is typed by channel.** A channel is a constant that carries its
  payload's type: a request is refused another operation's payload, its reply
  is that operation's result, and a frame's payload is its channel's. By
  name, with JSON objects, it is `xynolog.bus.request` and the transport's
  own `emit` and `frames`.
- **A request** waits for the stream to be open before it is sent, is answered
  once, and is abandoned by cancelling the task that awaits it. It has the
  bus's `bus_request_timeout_ms` to be answered, unless it states a
  `timeout_ms` of its own; `xynolog.bus.request` states one always.
- **A request is answered** with `bus.answer(operation, heard, handle)`, for
  each `heard` that `bus.frames(operation.request)`, or `xynolog.bus.heard`,
  gives. `handle` is run in the trace the request was sent under, and what it
  answers goes back under the request's correlation id: a result on the
  operation's result channel, a `CommandError` it answers on the failure
  channel as it is, and an exception it raises there as a `CommandError`
  with the exception's message and nothing else. A failure states again the
  operation's `failure_names` (`MatchSearchFailed`'s `referenceId`) as the
  request states them. A `FrameRefusal` is never handed to `handle`: it is
  answered on the failure channel, `a frame on <channel> is not that
  channel's: ` and its first fault, when it has a correlation id and its
  payload states each of the failure's names as the failure allows it;
  otherwise it is not answered. What the emit raises, `answer` raises.
- **Frames** are a sequence: each reader is given every one, in order, however
  far behind it falls. Each is a `Heard`: a `Delivered`, its payload its
  channel's, or a `FrameRefusal` (`xynolog.types`) in place of a frame
  the transport refused or whose payload is not its channel's. It names the
  channel and the frame's first fault, as every SDK names it: `member`, the
  way to the member it is at from the frame (`payload` for the payload
  itself, `payload.resourceId` for a member of it), and `reason`, `"lacks"`
  for a member the frame does not carry or holds null where it may not,
  `"malformed"` for one of a kind its schema does not allow. It holds the
  payload as it came, and the scope it came on. The frames after a refusal
  follow it. A transport's own `frames` give a `Frame` or, in place of one
  it refused, its `FrameRefusal`; what it refuses that names no reader, by
  its channel or its scope, it tells its `failures`.
- **A resource's channel is read for the resource.** `mark:added` and the
  other events of the record are delivered on their resource's scope, and
  their constants are `ScopedChannel`s. `bus.frames(MARK_ADDED, resource)`
  holds that scope until the read ends, and gives that resource's frames and
  no other's. With no resource it does not type-check: such a read would be
  given nothing, and say nothing of it.
- **A recorded event's own payload is its channel's to give.** A frame of
  `mark:added` carries the stored event, which holds the event's own payload
  as JSON. `MARK_ADDED.event(stored)` is that payload as an
  `AnnotationAddedPayload`, for the stored event of a frame or of a history
  (`browse:events-requested`). A stored event of another type is refused.
- **The connection's state** (`transport.state`) is a value: what it is now,
  and each thing it becomes. A dropped stream is a state, never an error, and
  opens again by itself.
- **Failures** are `XynologError`s, each class of a vocabulary of
  [`protocol/definitions/tables/errors/codes.ml`][codes] carrying its code; a caller's
  mistake, such as `UnknownKbError`, carries none. What a server refused is also on
  `transport.failures()`, whose first reader is given the latest
  `ERRORS_KEPT_FOR_FIRST_READER_COUNT` met before it came, in the order met;
  what is still kept when the transport closes is dropped.
- **The token** is a value the transport watches: when it changes, the next
  request carries the new one. The gateway refuses a token with a `401`, or
  with a `429` whose `code` is `refusal-rate`, and either fails as
  `unauthorized`. A stream refused so asks its `refresher` for another token,
  once per outage, and with none waits, with no request, for a different one.
  A request or an emit refused so asks it once and is sent again at once with
  the token it gives; given no other, or refused again, it fails. The
  `refresher` is told the token refused: a session or an agent that holds
  another by then, renewed for an earlier refusal, gives it and renews
  nothing.

The protocol it keeps to is [the transport contract][transport-contract] and
[the HTTP transport][transport-http], and the [conformance suite][conformance]
holds it there, case by case, beside the TypeScript, Rust, Go and Kotlin SDKs.

## Content, and the gateway's own operations

Bytes never ride the bus. A transport's `content` uploads them and reads them
back, and the transport itself asks the gateway what a gateway answers for
itself.

```python
from contextlib import aclosing

from xynolog.http import HttpTransport
from xynolog.identifiers import ResourceId
from xynolog.transport import byte_source_of
from xynolog.types import PutBinaryRequest, UploadProgressFinished, UploadProgressProgress, UploadProgressStarted


async def store(transport: HttpTransport, page: bytes) -> ResourceId:
    upload = transport.content.put_binary(
        PutBinaryRequest(
            name="A page", file=byte_source_of(page), format="text/markdown", storage_uri="file://pages/a.md", entity_types=["Note"]
        )
    )
    async for progress in upload:
        match progress:
            case UploadProgressStarted(total_bytes=total):
                print("sending", total)
            case UploadProgressProgress(bytes_uploaded=sent, total_bytes=total):
                print(sent, "of", total)
            case UploadProgressFinished(resource_id=made):
                print("made", made)
    created = await upload

    stored = await transport.content.get_binary(created.resource_id)
    assert (stored.data, stored.content_type) == (page, "text/markdown")
    streamed = await transport.content.get_binary_stream(created.resource_id)
    async with aclosing(streamed.stream) as pieces:  # however the read ends, the stream is closed
        async for piece in pieces:
            print(len(piece))

    me = await transport.get_current_user()
    print(me.did, (await transport.health_check()).status)
    return created.resource_id
```

- **An upload's bytes are a `ByteSource`**: a file the host holds, by its
  path (an `os.PathLike[str]`, such as a `pathlib.Path`), or
  `ProducedBytes`. A file's length is its size when the upload begins, the
  one length of every sending, and each sending opens it afresh, reads it a
  piece at a time, and closes it: one that finds the file another size fails
  the upload.
  `ProducedBytes` is its `open`, which opens the bytes afresh for each
  sending, and its `length`, or `None` where it is not known.
  `byte_source_of` makes one of bytes held whole. Bytes of your own making
  give `open` an async generator of bytes, which the transport closes however
  the sending ends. An upload sent again, after no answer or with a renewed
  token, opens its source again. A source that cannot be opened, fails as it
  is read, or gives more or fewer bytes than the length it states ends the
  upload, unsent and not sent again, with a `TransportError` of code `error`
  caused by the source's own error. An opening that fails to close changes nothing of how the upload
  ends: that failure is reported on the failures stream, never raised.
- **An upload** is awaited for what the knowledge base answered it with and
  iterated for what it reports, each once: its size before any bytes are sent,
  how much is sent as it goes, and the resource it made or added to, once the
  knowledge base has answered. Its size is the length of its sources together,
  and it states none when one of them states none. An upload of no bytes
  reports that none are sent. An upload that fails reports no resource, and
  raises to its awaiter. Its caller abandons it by cancelling the task that
  does either: its connection closes, and nothing is reported.
- **A resource can hold several files**, and the `rel` of each says what it is
  for: its `display` is its content, and beside it may be a `source`, a
  `thumbnail`, a `preview` and others. An upload brings its further files as
  `representations`, each a `PutRepresentationRequest` with a source of its
  own, in one request that is stored whole or refused whole.
  `put_representation` adds a file to a resource that is there, and is awaited
  for an `AddRepresentationResponse`, whose `representation` is the one that
  holds the file's bytes, as the resource now has it. Bytes the resource held
  already add nothing: it is the representation that held them, whose `rel` and
  `storage_uri` need not be those the upload stated. `client.yield_.resource`
  and `client.yield_.representation` are these two.
- **A message and a text a model is given are uploads too**: `put_message`
  puts a turn of a conversation, and `put_given_text` keeps a model's
  instructions or the definitions of its tools. `client.yield_.message` and
  `client.yield_.given_text` are these two.
- **A file's anchored text is an upload too**: `put_anchored_text` adds the
  text of a file whose bytes are not its text, such as a PDF, to the resource
  that shows it. A `PutAnchoredTextRequest` says which bytes it was read from,
  its `content_checksum`, and, where those have a text already, which one it
  `replaces`. `client.yield_.anchored_text` is this one.
- **An upload says what its files were made with**: the `instrument` of a
  `PutBinaryRequest` is its display's, and that of each
  `PutRepresentationRequest` is that file's alone. The `instrument` of
  `CreateFromTokenOptions` is what a clone was made with.
- **A read is of the display's bytes**, or, given a `checksum`, of the file
  with that one: the `checksum` its `Representation` states.
- **What is read is what was stored**, byte for byte, with its media type. A
  time or a URI in an answer is the text the gateway sent, and a field it sent
  as null is `None`.
- **An address that opens one file** is for what is given an address and
  nothing else, such as an image, a media player or a download link: it can
  send no token of its own. The transport's `get_media_url`, which
  `client.auth.media_url` calls, takes a resource and the `checksum` of one of
  its files, and gives a `MediaUrl`: the `url`, and how many seconds it is good
  for, as the gateway says, counted from when it was asked for
  (`expires_in_seconds`). Each call asks the gateway for a new one, and a
  program that shows a file for longer asks again before then. Whoever holds
  the address can read the file until it ends.
- **A streamed read** is a `ResourceRepresentationStream`: its media type,
  and its `stream`, a `ByteStream`, the bytes as they arrive, read once. Its
  holder closes it, as `async with aclosing(streamed.stream)` does however the
  read ends, and a read left early takes nothing more from the gateway.
- **A resource's anchored text and its description are read here too**, by
  `get_anchored_text` and `get_resource_graph`, which are what
  `client.browse.resource_anchored_text` and `client.browse.resource_graph`
  call. Both are at the resource's own address, asked for by media type. A conversation and a run
  over one are read here as well, by `get_conversation` and
  `get_conversation_run`, which are what
  `client.browse.conversation` and `client.browse.conversation_run` ask.
- **A read is asked a second time** when the gateway says it will recover, or
  says nothing. A request that may already have had its effect is not. An
  upload is asked again as a read is: its key, or the turn it is put to, says
  that it is the same one. A text a model is given has neither, and is sent
  again only with a renewed token.

## Ids, and the protocol's shapes

The package holds what the protocol states, as Python types: the kinds of id,
the shapes the protocol sends and answers with, the channels of its bus and
the requests made over them. Each kind of id is a type of its own, made only
from text that is one, and a type checker refuses one kind where a shape
names another.

```python
from xynolog.identifiers import AnnotationId, InvalidIdentifier, ResourceId
from xynolog.types import MarkDeleteCommand

resource = ResourceId("5bcd259ab1464cf68a556bbad21f513f")
assert ResourceId.parse("not an id") is None  # where text that is not an id is an ordinary answer
try:
    ResourceId("https://kb.example/resources/x")
except InvalidIdentifier as refused:
    print(refused)  # 'https://kb.example/resources/x' is not a ResourceId: it does not match ^[A-Za-z0-9_-]{1,128}$

command = MarkDeleteCommand(annotation_id=AnnotationId("a-1"), resource_id=resource)
print(command.model_dump(mode="json", exclude_unset=True))
# {'annotationId': 'a-1', 'resourceId': '5bcd259ab1464cf68a556bbad21f513f'}

# MarkDeleteCommand(annotation_id=resource) is refused by a type checker: a ResourceId is not an AnnotationId.
```

## Telemetry

The SDK takes OpenTelemetry's API and installs nothing: it does nothing until
the application it runs in installs a provider. With one, it exports what
[`protocol/definitions/tables/sdk_telemetry/telemetry.ml`][telemetry] lists, as every Xynolog
SDK does: a span for each frame sent and each received, a span for each upload
and each read, and a count of the emits sent. A request carries the trace it
is made in, and a frame continues the trace it was sent under (`frame.trace`).
One sent under none is in the trace its arrival's span began when the
installed tracer records that span, and in none otherwise. A job a worker holds states the trace it is run in (`job.trace`), runs
the block that holds it in that trace, and sends every message of its own in
that trace wherever it is sent from. `xynolog.telemetry.continuing(trace)`
holds either for as long as its `with` block lasts.

With `XYNOLOG_BUS_LOG` set to any value that is not empty, a transport over
HTTP also writes the [bus log][bus-log], as every Xynolog SDK does: one line
on stderr for each frame it sends and each it receives, and for each read and
each upload of content. A line says the channel, the resource's scope, the
first eight characters of the correlation id and of the trace's id, and the
payload as JSON:

```
[bus EMIT] job:claim cid=a89a670a {"worker":"9b2f6c1e-5d3a-4f0b-8a57-2c1e7d94b6f3"}
[bus RECV] job:claim-failed cid=a89a670a {"code":"none-pending","message":"No pending job matches"}
```

The variable is read once, when the first line would be written. No line
holds a credential: the value of a payload's member whose name is one a
credential goes by (`token`, which is what a payload names the token a
resource is cloned by, `password`, `apiKey` and the rest of the
[short list][bus-log] every bus log keeps) is written as `[withheld]`.

## What is in the package

| Module | What it holds |
|---|---|
| `xynolog.client` | `XynologClient`, and the timing it keeps to |
| `xynolog.namespaces` | The methods of each namespace; and in `xynolog.namespaces.follow`, `Delegation`, what a delegated job returns |
| `xynolog.running`, `xynolog.cached` | `Running[T]` and `Cached[T]`: what long-running operations and queries return |
| `xynolog.annotations` | The readers of an annotation: the resource it is on and the one it links to, the text it quotes, its entity types, its tag, and what kind it is, whatever shape its target, its selector and its body take. The builders of one: `reconcile`, `annotation_of_span` and `annotation_of_resource`, with `QuotedText`, `TextSpan`, `ReconciledSpan` and `SpanRefusedError`. And a rectangle on a page of a PDF as the selector that holds it, and back: `pdf_fragment` and `pdf_rectangle` |
| `xynolog.knowledge_graph_views` | The views of a knowledge graph's main resource (`derive_views`): what it is connected to, what cites it and the entity types the other annotations on it carry, as the generated `KnowledgeGraphViews`, with `GraphConnection` and `GraphCiter` |
| `xynolog.claims`, `xynolog.job_filter`, `xynolog.job_description` | A worker's side of the queue: the `Worker`, the `Claims` that `job.claim` returns, the jobs it holds, and the channels its stream names; whether a job matches a filter; and what a job asks for, read from the job |
| `xynolog.cache`, `xynolog.refresh`, `xynolog.resume` | The cache queries answer from, which queries each event asks again, and where a stream resumes after a restart |
| `xynolog.storage` | Where a client keeps what must outlive it: `SessionStorage`, and `MemoryStorage` |
| `xynolog.session` | `XynologSession`, and `MemorySignIn` |
| `xynolog.http` | `HttpTransport`, and signing in: `ServiceToken`, `AgentToken`, `sign_in_device`, `session_from_kept`, `sign_out`; a gateway's origin from its endpoint, `gateway_url`. And in `xynolog.http.oauth`, the redirect sign-in (`begin_authorization`, `complete_authorization`, and `stored_session_of`, what is kept of one); in `xynolog.http.session`, a registry's sessions and sign-in over HTTP (`HttpSessionFactory`, `begin_sign_in`, `complete_sign_in`, `describe_connection`); in `xynolog.http.discovery`, a launcher's document over HTTP; in `xynolog.http.gateway_http`, the gateway's routes, the media types each sends and answers with, and the headers they name; in `xynolog.http.archivist_http`, the Archivist's routes |
| `xynolog.registry`, `xynolog.stored`, `xynolog.storage_keys` | A registry of knowledge bases, `XynologBrowser`: the ones registered, the active one's session, what is open in each; what it keeps in its storage, and the keys it keeps each under |
| `xynolog.sign_in_store` | The sign-ins `xynolog login` keeps, and where each system keeps them |
| `xynolog.identifiers`, `xynolog.types` | The kinds of id, and every request, response and event: a job as the queue has it (`Job`) and a query's states (`CacheState`) among them |
| `xynolog.required` | What each schema requires of a value, read as every SDK reads it: a value's first fault (`fault_of`), the value as read and decoded (`as_read`, `read_as`, and `reader_of` for what reads many), and the sizes and bounds a member's schema states (`bounds_of`) |
| `xynolog.channels`, `xynolog.operations` | The bus's channels and its operations, each a constant that carries its payload's type |
| `xynolog.control`, `xynolog.control_methods` | The launcher's control API: what a method and a notification are, and each one it has, with the models it is asked with and answers, as `control/methods.json` states them; `CONTROL_API_VERSION`, which every request states. Why one failed is `xynolog.error_codes.ControlErrorCode` |
| `xynolog.bus`, `xynolog.event_bus` | The typed client of the bus over a transport, and a client's own in-process bus |
| `xynolog.transport` | The contract a transport implements: `Transport`, `ContentTransport`, `GatewayOperations` |
| `xynolog.errors`, `xynolog.timing`, `xynolog.retry` | The failure codes, the deadlines and the retry rules every Xynolog SDK shares |
| `xynolog.watched`, `xynolog.events` | A value that changes and a sequence of events: what a state and a channel's frames are read as |
| `xynolog.state`, `xynolog.state_unit`, `xynolog.session_signals` | The state units, what every unit commits to, and the session's signals: that it ended, that a request was refused for lack of permission, that another knowledge base answers at a registered address |
| `xynolog.media_types` | The media types a knowledge base admits, with where the text of each comes from and whether it can be authored or generated, and the rules read from them: the format a clone takes and the file name a title makes, for whoever proposes where content goes; and, of any media type, where its text comes from (`text_source_of`), whether that text comes with where each run of it is on a page (`yields_geometry_of`), and whether it is derived from the bytes and not decoded from them (`derives_text_of`) |
| `xynolog.resources` | The readers of a resource, whether its representations are one or a list: `primary_representation`, the one whose `rel` is `display`, `primary_media_type` and `resource_entity_types`. And `decode_representation`, which makes a text of the bytes of a resource whose bytes are its text, and refuses any other |
| `xynolog.identity` | How a knowledge base is named, and the principals who act in it |
| `xynolog.service_tables` | The tables the services keep to, each read as its schema's model of `xynolog.types`: the variables a service reads and why it refuses to start, what it tells OpenTelemetry and logs, each service's messages, the jobs' budgets and storage, the bounds of the bus's replies, the embedding requests, which inference providers take a key and what each is called, the gateway's media token and response headers, and the Archivist's layout and default entity types. `SERVICE_TABLES` holds each by its file |
| `xynolog.service_texts` | Each text of those tables that is filled, a function whose keyword-only parameters are the text's placeholders: `archivist_messages_refusals_unassigned_job(channel=..., job_id=..., resource_id=...)`. An event file's number is written in the table's `digits` |
| `xynolog.schema_texts` | The texts a service or the launcher validates against, each JSON as Protocol states it: the gateway's and the Archivist's OpenAPI documents (`GATEWAY_OPENAPI`, `ARCHIVIST_OPENAPI`), the component schemas as JSON Schema draft 7 (`SERVICE_SCHEMAS`), and the schemas of the control API's messages and of the stack's documents by their `$id` (`CONTROL_SCHEMAS`, `STACK_SCHEMAS`, `STACK_KIND_SCHEMAS`) |
| `xynolog.mcp_tools` | The tools `xynolog mcp` serves, in the order `tools/list` gives them (`TOOLS`), each a `Tool`: its name, title and description, the client methods it calls, its read-only and destructive hints, and its input and output schema as JSON text |
| `xynolog.locales` | The languages Xynolog supports, in the registry's order: `LOCALES`, each one's code, what it calls itself and its name in English; `LOCALE_CODES` and `LocaleCode` |
| `xynolog.white_space` | White space as the protocol's tables count it, Unicode's White_Space and not `str.isspace`'s: `WHITE_SPACE`, `trimmed` and `collapsed` |
| `xynolog.telemetry` | What the transports tell OpenTelemetry, and `continuing`, which holds the trace a frame or a held job brought |
| `xynolog.testing` | The doubles: `FaultyTransport`, `InMemoryContent`, `StubGateway`, `create_test_client`, `create_test_session`; a registry's, `ScriptedSessions` and `SharedStorage`; and, in `axioms` and `liveness`, the harnesses that hold a state unit and a composition to their axioms |

Nothing here restates the protocol by hand. `identifiers`, `types`,
`channels`, `operations`, `control_methods`, `locales`, `service_tables`, `service_texts`, `schema_texts`, `mcp_tools`, `error_codes`, `timing`, `refresh`,
`telemetry_table`, `oauth_clients`, `sign_in`, `stored`, `media_types_table` and
`_encodings` (the Encoding Standard's labels and single-byte encodings, by
which a resource's text is read) are generated from the
[specification][specs], and a gate in CI fails when one of them differs from
what the specification generates.

## License

Apache-2.0. See [LICENSE][license].

Working on the SDK itself is in [CONTRIBUTING.md](https://github.com/xynolog/sdk/blob/main/CONTRIBUTING.md).

[xynolog]: https://github.com/xynolog/sdk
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
[sdk-typescript]: https://github.com/xynolog/sdk/blob/v0.8.6/typescript/sdk/README.md
[sdk-rust]: https://github.com/xynolog/sdk/blob/v0.8.6/rust/sdk/README.md
[sdk-go]: https://github.com/xynolog/sdk/blob/v0.8.6/go/README.md
[sdk-kotlin]: https://github.com/xynolog/sdk/blob/v0.8.6/kotlin/sdk/README.md
[launcher]: https://github.com/xynolog/cli/blob/main/README.md
[specs]: https://github.com/xynolog/protocol/blob/main/specs/README.md
[surface]: https://github.com/xynolog/protocol/blob/main/definitions/tables/client/surface.ml
[refresh]: https://github.com/xynolog/protocol/blob/main/definitions/tables/client/refresh.ml
[codes]: https://github.com/xynolog/protocol/blob/main/definitions/tables/errors/codes.ml
[session-cases]: https://github.com/xynolog/protocol/blob/main/definitions/tables/session/cases.ml
[reconcile-cases]: https://github.com/xynolog/protocol/blob/main/definitions/tables/annotations/reconcile_cases.ml
[builder-cases]: https://github.com/xynolog/protocol/blob/main/definitions/tables/annotations/builder_cases.ml
[id-cases]: https://github.com/xynolog/protocol/blob/main/definitions/tables/annotations/id_cases.ml
[resource-text]: https://github.com/xynolog/protocol/blob/main/contract/W3C-SELECTORS.md#the-text-of-a-resource
[sign-in-store]: https://github.com/xynolog/protocol/blob/main/definitions/schemas/sign_in_store/README.md
[stored-keys]: https://github.com/xynolog/protocol/blob/main/definitions/tables/session/stored.ml
[telemetry]: https://github.com/xynolog/protocol/blob/main/definitions/tables/sdk_telemetry/telemetry.ml
[bus-log]: https://github.com/xynolog/protocol/blob/main/contract/EVENT-BUS.md#wire-format-the-bus-log
[state-units]: https://github.com/xynolog/docs/blob/main/builder/STATE-UNITS.md
[state-units-cases]: https://github.com/xynolog/protocol/blob/main/definitions/tables/client/state_units.ml
[license]: https://github.com/xynolog/sdk/blob/v0.8.6/LICENSE
