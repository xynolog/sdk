# xynolog

[![crates.io](https://img.shields.io/crates/v/xynolog.svg)](https://crates.io/crates/xynolog)
[![docs.rs](https://img.shields.io/docsrs/xynolog)](https://docs.rs/xynolog)
[![CI](https://github.com/xynolog/sdk/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/xynolog/sdk/actions/workflows/ci.yml?query=branch%3Amain)
[![License](https://img.shields.io/crates/l/xynolog.svg)](https://github.com/xynolog/sdk/blob/v0.8.5/LICENSE)
[![codecov](https://codecov.io/gh/xynolog/sdk/graph/badge.svg?component=rust-sdk)](https://app.codecov.io/gh/xynolog/sdk/components)

The Rust SDK for [Xynolog](https://github.com/xynolog/sdk/blob/v0.8.5/README.md), an open platform for building
trusted AI knowledge bases: a shared workspace where humans and AI agents
annotate, connect and govern a corpus of documents.

This crate is the client. With it a program reads and writes one knowledge
base: it adds resources, annotates and links them, searches them, gathers
context for a model, and hears what the other participants do as they do it.
A person's application and an AI agent use the same client. The SDK does not
tell them apart.

It has the same namespaces, methods and behaviour as the
[TypeScript SDK](https://github.com/xynolog/sdk/blob/v0.8.5/typescript/sdk/README.md), the [Python SDK](https://github.com/xynolog/sdk/blob/v0.8.5/python/sdk/README.md)
the [Go SDK](https://github.com/xynolog/sdk/blob/v0.8.5/go/README.md) and the [Kotlin SDK](https://github.com/xynolog/sdk/blob/v0.8.5/kotlin/sdk/README.md), and the five are held to the same
[conformance suite](https://github.com/xynolog/protocol/blob/main/conformance/sdk/README.md). New to Xynolog?
The [Introduction](https://github.com/xynolog/docs/blob/main/builder/INTRODUCTION.md) explains the domain
and the ideas the API falls out of. Its code is TypeScript, and the ideas
are this crate's too.

## Install

```bash
cargo add xynolog
cargo add xynolog-http-transport --features sign-in
```

Below 1.0 the minor number is the break, and the requirement `cargo add`
writes into `Cargo.toml` takes the releases up to the next minor and no
further.

Two crates, because the client does no networking of its own:

- **`xynolog`** is the client, the protocol's types, and what an application
  holds: sessions, state, storage. It links no HTTP library.
- **[`xynolog-http-transport`](https://github.com/xynolog/sdk/blob/v0.8.5/rust/http-transport/README.md)** carries
  it to a knowledge base's gateway and signs people and services in. Its
  README covers TLS and each way to sign in.

A client is built and used inside a [Tokio](https://tokio.rs) runtime, and
speaks to a running knowledge base. The
[Quick Start](https://github.com/xynolog/docs/blob/main/builder/QUICK-START.md) sets one up on your own
machine.

| Feature | What it adds |
|---|---|
| `charsets` | A resource's text in every encoding of the Encoding Standard that every reader decodes, read as a browser reads it: by [the rule every Xynolog reader keeps](https://github.com/xynolog/protocol/blob/main/contract/W3C-SELECTORS.md#the-text-of-a-resource), which refuses the standard's seven legacy multi-byte encodings by name. Without the feature, `browse.resource_content` reads UTF-8 alone, by the same rule, and refuses by name any other charset and bytes that begin with UTF-16's mark. With it or without, a resource whose text is not its bytes is refused by its media type: a PDF, whose text is `browse.resource_anchored_text`'s, and an image, which has none. `browse.resource_representation` gives the bytes either way. |
| `testing` | Doubles and harnesses for the tests of code built on the client. See [Testing your code](#testing-your-code). |

Every type and method is documented on [docs.rs](https://docs.rs/xynolog).

## A first program

From a signed-in client, this ingests a paper, has a model mark the concepts
it mentions, gathers the context around it, and generates a summary grounded
in that context. Those are the
[Quick Start](https://github.com/xynolog/docs/blob/main/builder/QUICK-START.md)'s last two steps, from code,
and the two that come next. [Connect](#connect) is how a client comes to be
signed in.

```rust
// Ingest: the paper's bytes become a resource.
let created = client
    .yield_
    .resource(PutBinaryRequest::new(
        "Attention Is All You Need",
        paper,
        "application/pdf",
        "file://papers/attention-is-all-you-need.pdf",
    ))
    .await?;
let paper_id = created.resource_id;

// Annotate: a model reads it and marks each mention of a concept.
client
    .mark
    .delegate(
        &paper_id,
        LinkingJobParams::new(vec!["Concept".to_owned()]).into(),
        None,
    )
    .await?;

// Gather: the paper, its annotations, and what the knowledge base holds
// around it.
let context = client.gather.resource(&paper_id, None).await?;

// Generate: a new resource, grounded in that context and linked to its
// source.
let done = client
    .yield_
    .delegate(
        GenerationJobParams {
            task: Some("summary".to_owned()),
            ..GenerationJobParams::new(
                "Attention Is All You Need: a summary",
                "file://generated/attention-summary.md",
                context,
            )
        },
        None,
    )
    .await?;
// The job says what was made for it, by the record: here, a resource.
let summary = match done.made {
    Some(JobMade::ResourceMade(made)) => Some(made.resource_id),
    _ => None,
};
```

A request that must state some things and may leave others out is made with
`new`, from what it must state: `PutBinaryRequest::new` here, and
`GenerationJobParams::new` with its `task` said beside it. Every such type of
the protocol has one.

`paper` is a `ByteSource`, the bytes the upload sends, of either of two
kinds. `ByteSource::Held(path)` is a file: the SDK opens it for each sending
of the upload and reads it from the first byte, so a file larger than memory
is sent as it is read. Its length is the size it has when the upload begins;
a sending that finds it another size fails the upload. `ByteSource::Produced
{ open, length }` is what opens the bytes afresh for each sending, stating
their length when it is known; one whose length nobody knows is sent with
none stated. `byte_source_of` makes a produced one of bytes held whole.

A resource can hold several files. The one uploaded as `file` is its display,
what a reader shows and annotations attach to. Each other is a
`PutRepresentationRequest`, whose `rel` says what it is for, such as the
drawing a picture was made from (`AddedRepresentationRole::Source`). Those in
`PutBinaryRequest`'s `representations` are sent with the display in one
upload, and `yield_.representation` adds one to a resource that is there.
`browse.resource_representation` reads the display when given `None`, and
any file of the resource when given the `checksum` its `Representation`
states.

The text of some files, such as a PDF, is not their bytes: it has to be read out
of them. It is kept with the place of each word as one of the resource's files,
its anchored text.
`browse.resource_anchored_text` finds that file, reads it and unpacks it. What
it gives is the text, a decline that says why there is none to read, or that
nobody has added one yet. It never waits for one:
`yield_.delegate_anchored_text` asks a worker to read the file, and its
follower says when the text is there. A program that has read a file itself adds
its text with `yield_.anchored_text`. A resource whose bytes are its text, such
as a Markdown file, has no anchored text and needs none.

An image, a media player or a download link is given an address and nothing
else, so it sends no credential. `auth.media_url(resource_id, checksum)` gives
a `MediaUrl` for it: its `url` opens that one file of the resource for
`expires_in_seconds`, counted from the call, to whoever has it. A player that
reads for longer is given a new one before the old one ends.

Both resources, and every annotation the model made, are in the knowledge
base for the next participant, person or agent, to read and build on.

Where to go from here:

- The [Developer Guide](https://github.com/xynolog/docs/blob/main/builder/DEVELOPER-GUIDE.md) has each of
  these steps as a recipe, and the ones after them: reading, searching,
  annotating by hand, reacting to what others do, and testing. Its code is
  TypeScript, and [the table below](#from-the-typescript-sdk) maps each shape
  to this crate's.
- The [agent skills](https://github.com/xynolog/docs/blob/main/builder/skills/README.md) are whole scripts,
  one per task, for an AI coding assistant to load: ingesting a corpus,
  annotating it, linking it, and the layers built on those. They are
  TypeScript as well.

## Connect

A client comes from signing in. A person signs in at the identity provider
the knowledge base trusts, never at the gateway, and their password never
passes through the process. How depends on what is signing in, and each way
is the transport crate's:

| Who | Signs in with | |
|---|---|---|
| A script, after `xynolog login` | `session_from_kept` | The launcher's sign-in, reused. |
| A script on its own | `sign_in_device`, then `session_from_kept` | The person approves a code in any browser. |
| An application | `begin_sign_in`, `complete_sign_in` | The person is sent to the issuer and back to this machine. |
| A daemon | `AgentToken::sign_in` | A service account. It needs no `sign-in` feature. |

Each is shown, compiled and run, in
[the transport's README](https://github.com/xynolog/sdk/blob/v0.8.5/rust/http-transport/README.md#signing-in).
A script's sign-in gives an `OpenedSession`: `opened.session()` is its
`XynologSession`, and `session.client()` is the `XynologClient` the examples
on this page start from. A daemon builds its client
directly, with `client(config, options)`.

## Eight verbs

Every operation belongs to one of eight flows: verbs for what a participant
does with a shared corpus. Four write, three read, and one directs
attention. Each is a namespace of the client.

| | Verb | What it does | Among its methods |
|---|---|---|---|
| Writing | `yield_` | Introduce a resource, uploaded or generated from gathered context, add a file to one, and add a turn to a conversation | `yield_.resource`, `yield_.representation`, `yield_.message`, `yield_.delegate`, `yield_.delegate_anchored_text` |
| | `mark` | Annotate a resource, and name a conversation | `mark.annotation`, `mark.delegate`, `mark.update_entity_types`, `mark.archive` |
| | `bind` | Resolve an ambiguous reference to a specific resource | `bind.body`, `bind.initiate` |
| | `frame` | Define and grow the schema vocabulary | `frame.add_entity_types`, `frame.add_tag_schema` |
| Reading | `browse` | Navigate, read and observe, including conversations and the knowledge base's engines | `browse.resource`, `browse.annotations`, `browse.conversations`, `browse.engines`, `browse.click` |
| | `match_` | Search the corpus: resources by text, and candidates for a reference | `match_.resources`, `match_.search` |
| | `gather` | Assemble grounding context around a resource or an annotation, and list what refers to a resource | `gather.resource`, `gather.annotation`, `gather.referenced_by` |
| Attention | `beckon` | Direct attention across participants | `beckon.hover`, `beckon.sparkle`, `beckon.open_resource` |

`yield` and `match` are Rust's own words, so those two namespaces take a
trailing underscore. Beside the eight are `job` and `conversation`, and `auth`
and `system` when the client has a gateway. A namespace's methods are its trait's
(`BrowseNamespace`, `MarkNamespace`, …), generated from Protocol's
`client/surface.json`, and a caller brings them all in with
`use xynolog::prelude::*;`. What each flow means is in
[protocol/contract/flows](https://github.com/xynolog/protocol/blob/main/contract/flows/README.md).

Each method of `frame`, `mark` and `bind` that records something takes an
`instrument`, last, `None` for none: what it was done with, such as a model, a
text extractor, an application or a pen. It is a list of `Instrument`s
(`xynolog::types`), each with a `name`, and maybe a `provider`, a `version` and
`settings`. An upload states one in its `PutBinaryRequest`, each further file
its own in its `PutRepresentationRequest`, and a clone in its
`CreateFromTokenOptions`. It is the caller's own word, which the knowledge base
records beside who acted, and never checks. Who acted is never sent: the
knowledge base names them, a person or software alike, from the account that
made the call.

## Conversations

A conversation is turns, each a message and the turn it comes after, so two
turns after one are two branches. A message is a resource, which people and
software annotate and refer to as any other. The caller makes the ids: a
conversation begins with its first turn, and a message sent again under one
turn's id is that turn. Given `question` and `answer`, each a `ByteSource`:

```rust
// A conversation begins with its first turn.
let first = PutMessageRequest::new("Where does it begin?", question, "text/markdown");
client
    .yield_
    .message(&conversation_id, &asked, first)
    .await?;

// What a model is given is recorded before the model is asked.
let given = client
    .yield_
    .given_text(PutGivenTextRequest {
        made_as: GivenTextKind::Instructions,
        file: byte_source_of("Answer in one sentence."),
    })
    .await?;
let model = Some(vec![Instrument::new("gemma3:27b")]);
client
    .conversation
    .start_run(
        &conversation_id,
        &run_id,
        &asked,
        &asked,
        vec![given.resource_id],
        None,
        model.clone(),
    )
    .await?;

// Its answer is a turn after the question, and ends the run.
let answered = PutMessageRequest {
    prior_turn_id: Some(asked),
    run_id: Some(run_id),
    instrument: model,
    ..PutMessageRequest::new("In the hills", answer, "text/markdown")
};
client
    .yield_
    .message(&conversation_id, &answer_id, answered)
    .await?;
```

A run is one time a model is asked. `conversation.start_run` records what it is
given and shown before it is asked, `conversation.call_tools` each tool it
calls before that is run, and `conversation.return_tool` what came of the call.
The turn that has its answer ends the run, and `conversation.end_run` ends one
that has none. `browse.conversations`, `browse.conversation` and
`browse.conversation_run` are live queries as the others are. No event says
that a run called a tool, so a run is read again when it ends.

## Three ways to use it

One client, `XynologClient`, serves all three. What differs is what its
caller waits on.

**A script** asks, awaits and uses `?`. A query is read once with `.fresh()`,
and a job another party does is awaited for its completion.

```rust
// Asked once, answered once.
let about = client.browse.kb().await?;
println!("{} at {}", about.name, about.domain);

// A query, read once.
let resource = client.browse.resource(&resource_id).fresh().await?;
println!("{}", resource.name);

// A job another party does, awaited for its completion.
let done = client
    .mark
    .delegate(&resource_id, HighlightingJobParams::new().into(), None)
    .await?;
```

**A daemon** reads streams. Each gives what happens from the moment it is
taken, and ends when the client closes.

```rust
// Every job that completes, from now on, until the client closes.
let mut announced = client.job.announce();
while let Some(event) = announced.next().await {
    match event {
        // An announcement has the job as it stands.
        Ok(said) => {
            if let Some(Job::JobComplete(job)) = said.payload.job {
                done(job);
            }
        }
        // A reader that fell behind is told how far, and reads on.
        Err(behind) => eprintln!("{behind}"),
    }
}
```

**An application** holds state. A `XynologBrowser` keeps the knowledge bases
a person has registered and the active one's session. A state unit holds one
flow over that session's client. Each is read through a
`tokio::sync::watch` receiver: the value now, and each value after it.

```rust
// What an application holds: its knowledge bases, which one is active,
// and the active one's session.
let browser = XynologBrowser::new(XynologBrowserConfig {
    storage,
    session_factory,
})?;
let mut live = browser.active_session();
let session = live.wait_for(Option::is_some).await?.clone();

// A flow, held as state over the session's client: here, the annotation
// being composed on a resource.
if let Some(session) = session {
    let marking = MarkStateUnit::new(session.client().clone(), &resource_id);
    let mut pending = marking.pending_annotation();
    while pending.changed().await.is_ok() {
        render(pending.borrow_and_update().as_ref());
    }
}
```

## A worker

A worker claims jobs from a knowledge base's queue, does each one, and says
what became of it. A program makes a `Worker` for each of its loops when it
starts. A `Worker` is what it accepts, each a `JobFilter`: the `mark` jobs of
one motivation, or the `yield` jobs of one kind. It has the engine it does them
with, where it has one, and that engine's limits once they are known.
`client.job.claim(&worker, None)` is its side of the queue. The `Claims` it
returns hand out the jobs the worker comes to hold, one at a time, and a held
job says how it goes and how it ends.

A `Worker` outlives the client it was given to. The job in hand is the
worker's, so a program that makes a new client, as after a new sign-in, gives
it the same `Worker`: an end that was not answered is said again before the
worker claims.

A worker signs in as an agent, which is the transport crate's to do, so a
whole worker is shown, compiled and run, in
[the transport's README](https://github.com/xynolog/sdk/blob/v0.8.5/rust/http-transport/README.md#a-daemon).

What a worker does with a job it holds is its own. One that marks a text
asks a model what to mark, and the model quotes the text. `annotations` turns
what it quoted into annotations, and the job commits them. Here `job` is a
`mark` job the worker holds, `text` the text of its resource, and `quoted`
what a model quoted of it.

```rust
// What the work is done with: the model, and who provides it.
let used = vec![Instrument {
    provider: Some("ollama".to_owned()),
    ..Instrument::new("gemma3:4b")
}];
let resource_id = job.resource_id().clone();

// The words a model quoted are found in the text, or they are not in it:
// only what is found is built. A span is the text's own, and its offsets
// count code points.
let mut highlights = Vec::new();
for quote in quoted {
    let Some(found) = reconcile(text, quote) else {
        continue;
    };
    highlights.push(annotation_of_span(
        text,
        &TextSpan::from(found),
        &resource_id,
        Motivation::Highlighting,
        None,
    )?);
}

// The job commits what was built, and says what became of the work. Each
// call says for itself what it was done with.
job.commit(&resource_id, highlights, Some(used.clone()))
    .await?;
let result = MarkJobDone::new(quoted.len() as u64);
job.complete(result.into(), Some(used)).await?;
```

| Function | What it does |
|---|---|
| `reconcile(text, &quoted)` | Finds the words a model quoted in a text. `quoted` is a `QuotedText`: the `exact` words, and maybe the `prefix` and `suffix` the model says stand around them. The answer is `Some(ReconciledSpan)`, or `None`. A `ReconciledSpan` is the span the words are (`start`, `end`, `exact`, and the text's own `prefix` and `suffix`), as the variant of how it was found: `UniqueMatch`, `ContextRecovered`, `FirstOfMany` or `FuzzyMatch`, and only a fuzzy match states the `match_quality` of the search that found it. `TextSpan::from` it is the span alone. Words the text does not have character for character are looked for without regard to white space and the forms of quotation marks and dashes, then without regard to letter case, then within a twentieth of their length in edits. |
| `annotation_of_span(text, &span, &resource_id, motivation, body)` | Builds the annotation of a span: its selectors, its id, and the body as given. `text` is the resource's text, or in its place a PDF's `&AnchoredText`, whose annotation states a rectangle for each line the span touches. A span that is not the text's is an `Err` of an `errors::SpanRefusal`, which displays as its code: `span-out-of-range`, `exact-mismatch`, `prefix-mismatch`, `suffix-mismatch`, `nothing-located`, `exact-not-covered`, `item-out-of-range`. The last is said of a PDF's anchored text and not of the span: one of its items is no stretch of its text, so no span of it is built. |
| `annotation_of_resource(&resource_id, motivation, body)` | Builds an annotation of a resource as a whole, with no selector: the link from a source to what was generated from it is one. |

`reconcile` is one way to find a model's words in a text, with its own
tolerance for a misquote. A worker that finds its spans another way gives
`annotation_of_span` a `TextSpan` of its own. The builders make nothing a
payload written by hand could not, so nothing a knowledge base relies on
rests on them. Neither says who made an annotation or what with: the knowledge
base sets both, from the account that commits it and the `instrument` of the
commit, and refuses an annotation that states a `creator`, a `generator`, a
`was_attributed_to` or an `instrument` of its own.

An annotation's id is derived from what the annotation is: its resource, its
motivation, its body and where it is. A worker that builds the same
annotation again, on a retry or after another worker's attempt, gives it the
same id, and committing it a second time changes nothing. An offset counts
Unicode code points from the start of the text, as the wire's do, and the
text is given as the `&str` it is. The tables under
[`protocol/definitions/tables/annotations`](https://github.com/xynolog/protocol/tree/main/definitions/tables/annotations) hold every SDK's
builders to the same answers.

- **Its stream names `JOB_CLAIM_CHANNELS`**, and the reply channels of
  whatever else it awaits. The announcements that wake an idle worker reach
  only a stream that names them, so a client whose stream does not is handed
  one refusal, `Unsubscribed`, and claims nothing.
- **It says who works here first.** Before any of its workers claims, a client
  tells the queue which workers its program runs: each by the id it was made
  with, what it accepts, and its engine and limits. It says so again when its
  stream opens again, when a worker is given to it or stopped, and when
  `worker.set_limits(..)` states a limit. The answer is what those workers hold.
  A job a killed run of the program left is ended then, as a failure that may
  be tried again.
- **It claims when it is idle**: once the queue has that list, each time the
  end of a job is answered, and when a job it accepts is announced as waiting. A
  claim answered with nothing pending is no refusal, and the worker waits.
  `claims.next().await` gives the next held job, or the next refusal: of a
  claim, of the list, or an answer that did not come.
- **A held job is its verb's**: `HeldJob::Mark` or `HeldJob::Yield`, matched
  before `complete`, since a completion carries what its verb reports.
  `progress` and `checkpoint` are said as often as there is something to say.
- **A job whose params are not its verb's is never held.** Its params are
  read as `MarkJobParams` or `YieldJobParams`, and one with a fault is failed
  at once as `Deterministic`, its fault as the error, and the worker claims
  again. A held job keeps what was read as its `description()`, so its params
  are never decoded again.
- **A held job commits for itself.**
  `job.commit(&resource_id, annotations, instrument)` sends the batch as
  `mark:commit`, citing the job and the attempt, and returns once the record
  says it has it. When no answer comes, it sends the same batch again, for up
  to two minutes: an annotation is recorded once, by its `id`. A commit that
  fails after that returns the failure of its last sending, and the record may
  hold the batch all the same. One still waiting when the worker stops fails as
  `bus.closed`. A batch of no annotations sends nothing. A worker that commits
  names `JOB_COMMIT_CHANNELS` in its stream as well.
- **Each act says what it was done with.** `commit`, `complete`, `fail` and
  `release` take an `instrument`, `None` for none. A worker states it on each
  `commit`, on the upload of what a `yield` job made, and on the end. The job
  keeps none from one call for the next, and an end the SDK says of itself
  carries none. A worker never says who did the work: the knowledge base names
  it, from the account it signed in with.
- **A held job ends once.** `complete`, `fail` and `release` each take the job
  by value and let it go, so ending it twice does not compile. `release` gives
  the job back: it waits for somebody again, with the units `reached`, and no
  try is spent.
- **An end is said until it is answered.** The call returns a `JobReply`:
  `accepted`, whether the attempt ended as was said, and the `job` as it
  stands. `accepted` is false when the job was no longer this worker's to end.
  An end the queue refuses for what it says, such as a result that is not the
  job's, is said once more as a failure, and the call fails with that refusal.
- **A job is never left.** One dropped with no end said is failed, and
  `claims.stop().await` gives back the job the worker still holds. An end that
  is being said when the worker stops is waited for.
- **`fail` says what went wrong, and the queue decides what follows.** It takes
  the error, the failure's class where it is known, and the units finished.
  `FailureClass::Deterministic` is a failure no second attempt can change, and
  `FailureClass::Withheld` an answer the model's provider withheld. The queue
  tries neither again. The `job` of the answer shows which it was: it waits
  again, or it has failed.
- **A stop is signalled.** `job.cancelled()` turns true when somebody asks for
  the held job to stop, and when the queue no longer has it held in this
  attempt. The work stops where it can, and says `job.release(..)`: the job is
  cancelled then, where that was asked. Work that is done already is completed.
- **Each job has a trace of its own.** A claim is made on the claiming's own
  task, in no trace, whatever span the job before it was ended in.
  `job.trace()` is the trace the job's reply arrived in, which is its
  claim's: a `TraceCarrier` (`traceparent`, and `tracestate` when there is
  one). A reply that arrived in none is given a trace of its own, begun as
  the SDK reads it, which is no claim's and no other job's. Over HTTP, and
  over the testing kit's `FaultyTransport`, the transport receives that reply
  in its `bus.recv:job:claimed` span, of no parent, and the job's trace is that span's, sampled as the installed
  OpenTelemetry sampler says; a reply received in no recorded span is given
  a fresh trace written unsampled (`-00`). A worker that exports telemetry
  runs the job in it with one call,
  `xynolog::trace::continuing(Some(job.trace()), work).await`, and the
  spans `work` opens, and what the job sends from inside it, continue that
  trace. What the job sends from code in no trace is sent in its trace too,
  and so is what `Claims` sends for the job itself: how it ends when its params
  are not its job type's, when the worker stops while holding it, or when it
  is dropped, and the question how it stands.
  The carrier is a value: it can be handed to whatever else the worker
  starts for the job.
- **`claims.vitals()`** is what the worker can say of itself: when it last
  heard of a job that waits, was last given one, was active and ended one, the
  job it holds, and how many it has completed. `claims.health()` is that with
  its engine and what it accepts, as a worker's health page gives it.
  **`claims.stalled()`** is a stream of each held job that has shown no
  activity for fifteen minutes: no progress, no checkpoint and no commit. Its
  first reader is given the latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT` stalls
  found before it came, in order; it ends when the claiming does.

A person can hold a job too, or a program that takes one by hand.
`client.job.take(job, instrument)` takes a job that waits, and
`complete` and `release` of `client.job` end it. Somebody who comes too late is
answered, not failed: `accepted` is false, and the `job` beside it says who has
it. What they make for the job names it: a `MarkAnnotationRequest` and an
upload each have a `job_id` and an `attempt`, the `id` in the job's `metadata`
and its `attempt`.

What a worker promises the dispatcher is the
[worker contract](https://github.com/xynolog/protocol/blob/main/contract/WORKER-CONTRACT.md), and
[its conformance suite](https://github.com/xynolog/protocol/blob/main/conformance/worker/README.md) holds this
crate to it.

## What a method returns

A method's return type says how to use it.

| A method that returns | is | used as |
|---|---|---|
| `async fn … -> Result<T, XynologError>` | asked once, answered once | `.await?` |
| `Running<T, E>` | a long-running operation that fails with an `E` | `.await` for its final value; `.next()` for each report and then the final value; `.run(f)` for both |
| `Delegation` | a job another party does | `.await` for the job once it is complete, a `JobComplete`: its `made` says what was made for it, by the record. `.next()` for the job at each change, a `Job`: as it was asked for first (its id is what `job.cancel` takes), as it completed last. A job that fails or is cancelled is given too, and then a `DelegationFailure` |
| `Upload<T>` | an upload in flight | `.await` for what it is answered with, a `T`: the resource created (`CreateResourceResponse`) or the representation added (`AddRepresentationResponse`); as a stream, each `UploadProgress`: `Started`, `Progress` as the bytes are sent, and `Finished`; dropped, cancelled |
| `Cached<T>` | a query, built without touching the wire | `.watch()` for its state now and as it changes; `.fresh().await?` for one read; `.invalidate()` to ask again |
| `Result<(), XynologError>`, from a plain `fn` | a signal to the client's own parts | called, `?` for a payload that cannot be written, which is neither published nor sent |
| `async fn … -> Result<Option<u64>, XynologError>` | a drive at the other participants | `.await?`: how many the gateway reached, `None` when it kept no count |
| `Typed<C, BusFrames>` | one channel's events, from now on | `.next()` |
| `Claims` | a worker's claims, from `job.claim` | `.next().await` for the next job the worker holds, or the next claim it was refused; a held job says how it goes, and `complete`, `fail` and `release` take it by value |

A `Running` and an `Upload` are consumed by value, so one operation is never
started twice. Nothing is sent until one is first polled, and dropping one
abandons it.

A watched query (`Observed<T>`) gives `types::CacheState<T>`: `Pending`,
`Ready { value }` or `Failed { error }`. `Failed` is a state, not the end of the
stream: the next watcher, or `invalidate`, tries again. Its `error`, and the
error of `.fresh()`, is what the query's fetch failed with, an
`Arc<dyn std::error::Error + Send + Sync>`: of a client's query, a
`XynologError`, which `downcast_ref` finds. While a query of one
resource is watched, the client holds that resource's scope, which is what
brings it that resource's events, and lets go of it when the watcher is
dropped. A watcher that falls behind is given the latest state, not each one
it missed. The rules a query keeps are
[Cache Semantics](https://github.com/xynolog/protocol/blob/main/contract/CACHE-SEMANTICS.md).

A stream of events never drops frames silently. A reader that falls behind
is given `Lagged(n)` in place of what it missed, and reads on.

A failure the client reports is a `XynologError`, or, where fewer of its kinds
can be met, just those: a request of the bus fails with a `RequestFailure`, a
`Bus` or `Transport` one, and a delegated job's follower with a
`DelegationFailure`, a `Job`, `Bus` or `Transport` one. Each becomes a
`XynologError` by `?`. Each of its kinds that has a code carries it as `code`,
the code every Xynolog SDK shares for it: a failed request's is
`request_failure_code()`, or a `RequestFailure`'s `code()`, and a delegated
job's a `DelegationFailure`'s `code()`. A registry's refusal of a knowledge
base it does not hold (`UnknownKb`) names the id, and has no code.

## Ids

A resource, an annotation, a job and whoever did something are each named by
an id of its own type: `ResourceId`, `AnnotationId`, `JobId`, `UserId`
(`xynolog::types`). The rule each is held to is the spec's
([`protocol/definitions/tables/identifiers/kinds.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/identifiers/kinds.ml)):
the first three are a name of 1 to 128 letters, digits, `_` and `-`, never a
URI or a path, and the last is a DID.

```rust
// An id is made from text by its kind's rule.
let resource_id: ResourceId = "5bcd259ab1464cf68a556bbad21f513f".parse()?;
// Text the rule refuses is refused here, before anything is sent.
assert!(ResourceId::new("../another").is_err());
// It reads as the text it is.
println!("{resource_id}, {} characters", resource_id.len());
```

Nothing makes one but its constructor, and decoding goes through it: an id
in an answer has passed the same rule as one a caller made, and an answer
carrying one that does not fails to decode. One kind is never taken for
another: `mark.delete(&annotation_id, &resource_id, None)` does not compile.

## Sessions

- **`XynologSession`** is one session with one knowledge base: the token its
  client's transport sends, and who is signed in. It renews its token
  before the token expires, and again when the gateway refuses it. A session
  whose issuer refuses to renew it clears its token and what it stored, and
  says so once; one whose renewal got no answer keeps what it stored, says
  why, and renews again on the reconnect backoff or at the next refusal. It
  says what went wrong once, on its one `errors` stream, which ends when the
  session ends. It is a state unit: it only uses its client, so `dispose`
  ends the session and leaves the client to whoever built it.
- **`OpenedSession`** is a session and the client it was built with, which
  end together: what a script's sign-in gives. `close` closes the client,
  waiting for the saves it owes, and then ends the session, so what those
  saves meet is said before the session's errors end.
- **`XynologBrowser`** is what an application holds: the knowledge bases a
  person has registered, which one is active, the active one's session, and
  what the person has open in each. One session is live at a time. It is the
  one reader of each session's errors: it says the session's own on its
  `errors`, and a refusal for lack of permission through the session's
  signals. A refusal of the session's token is renewed by the transport that
  met it, and the browser does nothing with it. A write its storage refuses
  changes nothing: the method that wrote returns the storage's own error, and
  `close` returns one made in the background.
- **`SessionSignals`** is what a host shows about a session: that it ended
  and why, that a request was refused for lack of permission, or that a
  different knowledge base is answering. A signal says what happened. The
  sentence a person reads is the host's.
- **`SessionFactory`** builds a knowledge base's session. A browser is given
  one, and so knows nothing of how a knowledge base is reached. A factory
  reads nothing of what its sessions say, so a factory of your own is read
  the same way. `xynolog-http-transport` has the one over a gateway.

What must outlive a client is kept in a `SessionStorage`
(`xynolog::storage`). A write it could not make is its own error, a
`Box<dyn std::error::Error + Send + Sync>`; a cache's save that fails is a
warning through the `log` facade, and the cache goes on as it was.
A session's sign-in is kept wherever a `SignInKept` keeps it: a session is
built from it, renews through it and forgets it. A registry keeps its
sign-ins in its storage (`kept_in`), and a script that keeps nothing past
its process keeps one in memory (`MemorySignIn`).
`xynolog::sign_in_store` is the sign-ins
`xynolog login` keeps ([sign-in store](https://github.com/xynolog/protocol/blob/main/definitions/schemas/sign_in_store/README.md)),
each an entry kept (`SignInStore::entry`), so one sign-in serves the
launcher and a script built on this SDK.

## State units

A state unit holds one flow as state, for an application to read and watch.
It is built over an `Arc<XynologClient>` it never closes, and is read through
`tokio::sync::watch` receivers. A new session has a new client, so a unit
lasts as long as the session it was built from. `dispose` ends a unit, and
so does dropping it.

| Unit | holds | hears, or is told |
|---|---|---|
| `MarkStateUnit` (one resource) | the annotation being composed; the motivation being delegated, the job it asked for as it stands, and why that ended without completing | `client.mark.request` and `submit`, which name its resource; `request_delegate`, `cancel_pending`, `dismiss_job` |
| `GatherStateUnit` (one resource) | an annotation's context, and a resource's, each with its loading and its failure | `gather_annotation`, `gather_resource` |
| `MatchStateUnit` | nothing: it answers on the bus, under the asker's correlation id | `client.match_.request_search` |
| `YieldStateUnit` | whether a generation runs, its job as it stands, and why it ended without completing | `generate`, `dismiss_job` |
| `JobsStateUnit` (a knowledge base, or one of its resources) | the jobs, whoever asked for them, the open ones and each that ended, for as long as the queue keeps it; whether they have been listed yet; and why the last listing failed | the dispatcher's word of each job, once it has listed them |
| `BeckonStateUnit` (one resource) | the annotation hovered | `client.beckon.hover`; an annotation opened, here or by another participant; `focus` |
| `HoverDwell` | nothing: it says an annotation is hovered once the pointer has rested on it for a delay, and none the moment the pointer leaves | `enter`, `leave` |
| `SearchPipeline<T>` | a query and the results of the query it settled on | `set_query` |

The ideas behind them are in [State Units](https://github.com/xynolog/docs/blob/main/builder/STATE-UNITS.md).

## Ending things: `close` and `Drop`

Everything the crate gives ends when it is dropped. `close` is for what
dropping cannot do: wait.

| | `close().await` | dropped |
|---|---|---|
| `XynologClient` | Its queries end, its transport closes so that every request still pending fails as closed, and its own bus ends. | Its queries and its own bus end. The transport is left to whoever else holds it. |
| `XynologSession` | It is a state unit: `dispose()`, which is not async, stops its renewal and ends what it holds. Its client is left open. | The same. |
| `OpenedSession` | Its client is closed, then its session ends. | Its session ends. The client is dropped with it, not closed. |
| `XynologBrowser` | The active session's client is closed, then the session ends, and everything it holds ends. The first failure of what it ran in the background is its error. | Everything it holds ends. The active session is dropped, and its client with it, not closed. |
| a state unit | `dispose()`, which is not async: it is inert and its readers have ended. | The same. |
| `Running<T, E>`, `Delegation`, `Upload<T>` | | The operation is abandoned; an upload is cancelled. |
| a watcher of a query | | The resource's scope it held is let go. |

A process that is ending calls `close` on what it built, so that what is in
flight ends by being told and not by the runtime stopping.

## Testing your code

The `testing` feature is what a consumer's tests are built on. A double
answers what a test told it to and refuses the rest by name. None answers
with a value of its own making.

```rust
// A real client over doubles: script the transport, observe the client.
let test = create_test_client(TestClientOptions::new(ClientTiming::default()));
test.transport.queue_reply(
    "browse:kb-requested",
    [Some(
        json!({ "name": "A knowledge base", "domain": "example.org" }),
    )],
);
assert_eq!(test.client.browse.kb().await?.name, "A knowledge base");

// What nobody scripted is refused, naming the operation.
let refused = test.client.browse.entity_types().fresh().await;
assert!(refused.is_err());
```

- `create_test_client` gives a real `XynologClient` over a `FaultyTransport`
  and an `InMemoryContent`. `create_test_session` gives a real
  `XynologSession` over one, ready at once.
- `FaultyTransport` fails as a test scripts it: what the wire does to each
  request, and what the gateway answers. It is given the global channels its
  stream names, as a wire transport is, and carries only those, and a
  resource's channels on each scope it holds. A full client's stream names
  `BRIDGED_CHANNELS`, and `create_test_client` and `ScriptedSessions` give
  theirs that. A reply that names what it answers for, as a gathered context
  names its resource, takes that from the request, so a test queues the
  response alone. `InMemoryContent` keeps what is uploaded, reads each of a
  resource's files by its checksum, and fails a read of what nobody stored. Its
  `representations` gives what a resource holds, for a test to answer the
  resource's description with.
  `StubGateway` answers only what it was told to.
- `ScriptedSessions` is a `SessionFactory` for a `XynologBrowser`: each
  session is real, over a transport of its own, and a test scripts what each
  knowledge base answers, who a token is and what a renewal gives.
  `SharedStorage` is a storage several contexts share, each hearing what the
  others write.
- `axioms` holds a state unit, a consumer's own too, to the rules every unit
  keeps. `liveness` holds a composition over the bus to the liveness rules,
  under generated schedules of faults. A transport's own tests run it too.
- `examples` holds a README's Rust blocks to source that compiles and runs.
  Every block on this page is held that way.

## From the TypeScript SDK

The two SDKs have the same namespaces, methods and behaviour: both are held
to [`protocol/definitions/tables/client/surface.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/client/surface.ml)
and the same case tables. What differs is how each language says "later".

| TypeScript | Rust | |
|---|---|---|
| `Promise<T>` | `async fn … -> Result<T, XynologError>` | `.await?` |
| an `Observable` of events | a `Stream` | A reader that falls behind is given `Lagged(n)` in place of what it missed. Nothing is dropped silently. |
| a `BehaviorSubject` of state | a `watch::Receiver` | The value now, and each value after it. A slow reader sees the latest value and not each one between: state is what is true now. What must be seen in sequence, such as a job's progress, is a stream. |
| `StreamObservable<T>` | `Running<T, E>` | `.await` for the final value, `.next()` for each report. It is consumed by value, so one operation is never started twice. |
| `UploadObservable<T>` | `Upload<T>` | `.await` for what it is answered with; as a stream, each `UploadProgress`; dropped, cancelled. |
| `CacheObservable<T>` | `Cached<T>` | `.watch()` for its state, `.fresh().await?` for one read. Neither is awaited itself. |
| a method returning `void` | a plain `fn … -> Result<(), XynologError>` | A signal. A payload that cannot be written is its error, in the caller's own call, and nothing is published or sent. A report over the wire that is not sent is said on the transport's failure stream. |
| `client.yield`, `client.match` | `client.yield_`, `client.match_` | `yield` and `match` are Rust's own words. |
| RxJS operators | `futures::StreamExt`, `tokio-stream` | The crate brings no operator library. |
| `@xynolog/sdk/testing` | `xynolog::testing`, behind the `testing` feature | |

## What is in the crate

Each module is documented on [docs.rs](https://docs.rs/xynolog).

| Module | What it holds |
|---|---|
| `client` | `XynologClient` and its options |
| `prelude`, `namespaces` | The trait of each namespace, its methods as Protocol states them, and what a delegated job's follower gives |
| `running`, `cached` | `Running<T, E>` and `Cached<T>`: what long-running operations and queries return |
| `types` | The protocol's types, generated from the spec when the crate is built: the ids, and every request, response and event |
| `channels` | The bus's channels, one type each, naming its payload. A channel the protocol does not have, or a payload that is not that channel's, does not compile. Each is `Scoped`, carried by a resource's scope, or `Unscoped`. `CHANNEL_FACTS` holds each channel's `ChannelFacts` by its name, and `facts` gives those of one: what its payload is and is validated against, its kind, audience and effect, whether it never crosses the wire, who may emit it and whether they may say what they did it with, how it is delivered, and the stamps its payload declares. `PERSISTED_EVENT_TYPES` names the channels of the events of the record, in the registry's order: each one a follower of the record subscribes to. |
| `errors`, `timing`, `retry` | The failure codes, the deadlines and the retry rules every Xynolog SDK shares |
| `annotations` | The readers of an annotation: the resource it is on and the one it links to, the text it quotes, its entity types, its tag, and what kind it is. Its target is an id or an object, its selector one or a list, its body absent, one item or a list, and these read each. [`reader_cases.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/annotations/reader_cases.ml) holds every SDK's readers to the same answers. The builders of one, which [a worker](#a-worker) uses: `reconcile`, `annotation_of_span` and `annotation_of_resource`, held by [`reconcile_cases.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/annotations/reconcile_cases.ml) and [`builder_cases.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/annotations/builder_cases.ml). And a rectangle on a page of a PDF as the `FragmentSelector` that holds it, and back: `pdf_fragment` and `pdf_rectangle` ([`pdf_fragment_cases.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/annotations/pdf_fragment_cases.ml)). |
| `claims`, `job_filter` | A worker's side of the job queue: the `Worker`, its claims, the jobs it holds, and whether a job is one a worker takes. What a worker promises is the [worker contract](https://github.com/xynolog/protocol/blob/main/contract/WORKER-CONTRACT.md) |
| `session` | `XynologSession`, `XynologBrowser`, `SessionFactory`, `SessionSignals`, and where a session's sign-in is kept: `SignInKept`, `MemorySignIn`, `kept_in` |
| `storage`, `sign_in_store` | Where a client keeps what must outlive it, and the sign-ins `xynolog login` keeps, each an entry (`SignInStore::entry`) |
| `state`, `state_unit` | The state units, and what every unit commits to |
| `cache`, `refresh`, `resume` | The cache queries answer from, what each event does to it, and where a stream resumes after a restart |
| `transport` | The contract a transport implements: `Transport`, `ContentTransport`, `GatewayOperations`; and `Upload<T>`, an upload in flight |
| `bus`, `event_bus` | The typed client of the bus over a transport, and a client's own in-process bus. A client hands out its bus over its transport as `client.wire()`. `bus.request::<R>(&payload, None)` waits the client's `bus_request_timeout`, and `Some(within)` waits `within`. `bus.frames::<C>()` reads a channel of no scope. A resource's channel is read for the resource, `bus.frames_of::<MarkAdded>(&resource)`, which holds that resource's scope until it is dropped; read with no resource, it does not compile. A service answers a request of the operation `R` it reads with `bus.answer::<R, _>(asked, handle)`, `asked` as `heard::<R>` gives it: `handle` is run in the request's trace, and what it answers with is sent on the result channel, what it fails with (a `HandlerError`: a `CommandError` as it is, any other error as its message) on the failure channel, under the request's correlation id. A refused request is never handled, and is answered with its fault when its asker can be told ([`answer_cases.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/bus/answer_cases.ml)). |
| `media_types` | The media types a knowledge base admits, and what the system can do with each. Of any media type: where its text comes from (`text_source_of`), whether that text has places on a page (`yields_geometry_of`), and whether it is derived by reading the bytes, where a decoded text is the bytes themselves (`derives_text_of`). [`cases.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/media_types/cases.ml) holds every SDK's rules to the same answers. |
| `locales` | The languages Xynolog supports, in the registry's order: `LOCALES`, each one's code, what it calls itself and its name in English |
| `anchored_text` | `unpack_anchored_text(bytes)`, the text and the place of each word that an anchored text's file holds, or its decline. A file is taken whole or refused whole. [`unpack_cases.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/text/unpack_cases.ml) holds every SDK to the same answers. And `text_under(&anchored, &rectangle)`, the text under a rectangle on a page, which the quote of an annotation drawn there is made of ([`text_under_cases.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/annotations/text_under_cases.ml)). |
| `resources` | The readers of a resource's description: its display (`primary_representation`), the representation whose `rel` says so, wherever it is among them, and `None` when none does; the display's media type (`primary_media_type`); and its entity types (`resource_entity_types`). Its representations are one or a list, and these read either. [`reader_cases.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/resources/reader_cases.ml) holds every SDK's readers to the same answers. And `decode_representation(bytes, media_type)`, a representation's bytes as the text they are, which `browse.resource_content` reads with. It refuses by name a media type whose text is not its bytes, and a charset it does not decode. |
| `knowledge_graph_views` | `derive_views`, the views of a knowledge graph's main resource: what it is connected to, what cites it and the entity types of the other annotations on it. [`derive_views_cases.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/librarian/derive_views_cases.ml) holds every implementation to the same views. |
| `text_offsets` | `Offsets`: where an offset into a text, which counts Unicode code points as the wire's do, meets the index of a `&str`, which counts bytes of UTF-8. Made once for a text (`Offsets::of`), it answers the text's length in code points, an offset's index and an index's offset, and the text between two offsets. [`offset_cases.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/text/offset_cases.ml) holds every SDK's count to the same answers. |
| `identity`, `roles` | How a knowledge base names its principals, persons and agents, and its engines, and the realm's roles |
| `bus_log` | With `XYNOLOG_BUS_LOG` set, one line on stderr per frame the process sends or receives, and per read or upload of content. A line shows the frame's payload, and never a credential in it: the value of a member whose name is one a credential goes by (`token`, `password`, `apiKey` and the rest of the list in [`protocol/definitions/tables/bus/log_cases.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/bus/log_cases.ml)) is written as `[withheld]` |
| `testing` | The doubles and harnesses, behind the `testing` feature |

`XYNOLOG_BUS_LOG` is the only environment variable the crate reads.
Everything else it needs, it is given: an application reads its own
environment and says what it found.

## The other crates

| Crate | |
|---|---|
| [`xynolog-http-transport`](https://github.com/xynolog/sdk/blob/v0.8.5/rust/http-transport/README.md) | The transport over a gateway, and signing in. A program that reaches a knowledge base uses it. |
| [`xynolog-telemetry`](https://github.com/xynolog/sdk/blob/v0.8.5/rust/telemetry/README.md) | The spans and counts the transport reports, to whatever OpenTelemetry an application installs. Its README says how to turn tracing on. |

## License

Apache-2.0. See [LICENSE](https://github.com/xynolog/sdk/blob/v0.8.5/LICENSE).

Working on the SDK itself? See [CONTRIBUTING.md](https://github.com/xynolog/sdk/blob/main/CONTRIBUTING.md).
