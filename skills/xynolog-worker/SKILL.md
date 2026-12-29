---
name: xynolog-worker
description: Build a worker daemon — claim jobs from the queue, do them, and say how each one ended. In TypeScript on @xynolog/sdk and @xynolog/core, in Rust on the xynolog and xynolog-http-transport crates, or in Python on the xynolog package.
disable-model-invocation: false
user-invocable: true
allowed-tools: Bash, Read, Write, Glob, Grep
---

You are helping a user build a worker: a daemon that claims jobs from a Xynolog knowledge base's queue, does each one, and says how it goes and how it ended, so that whoever asked for it, and anyone watching, sees both.

It is the shape of Xynolog's own `xynolog-worker` service. A daemon that reacts to bus events instead of claiming queued work is a watcher, which is [`xynolog-session`](https://github.com/xynolog/docs/blob/main/builder/skills/xynolog-session/SKILL.md).

The worker is built up below in TypeScript. [The same worker in Rust](#the-same-worker-in-rust) and [in Python](#the-same-worker-in-python) follow it. The queue, who holds a job, who a worker is and what it promises are the same in all three.

## When to build one

- The work is a job the knowledge base queues: a `mark` job, which annotates a resource for one motivation (`highlighting`, `commenting`, `assessing`, `linking` or `tagging`), or a `yield` job, which makes a resource, or reads a file such as a PDF for its text and adds that to its resource. A worker of your own serves one or more of them with your own logic or your own model. Somebody asks for a job with `job.create`, which is what `mark.delegate`, `yield.delegate` and `yield.delegateAnchoredText` do.
- Each job is to be done once, however many workers are up. A claim is atomic: of any number of claims at the same moment, exactly one is given each job that waits.

A person, or a script that does one job, needs no worker. Anybody can take a job that waits with `client.job.take(job)`, do it, and end it with `client.job.complete(job, result)`.

The dispatcher holds the queue and answers the `job:*` channels. [JOBS.md](https://github.com/xynolog/protocol/blob/main/contract/JOBS.md) is what it does, and [WORKER-CONTRACT.md](https://github.com/xynolog/protocol/blob/main/contract/WORKER-CONTRACT.md) is what a worker promises it.

## A job and who holds it

A job has somebody who asked for it, and somebody who holds it once it was taken. Who takes a job holds it, in one **attempt**, until they end it. Only they can say how it goes, write for it and end it, and only while that attempt lasts. The dispatcher keeps all of this, and tells everybody of each change with `job:announce`, which has the whole job in it. What a worker says is this:

| Message | When | What becomes of it |
|---|---|---|
| `job:claim` | The worker is free | The dispatcher gives it one job that waits and that it takes, or says that none does. The resource's log says who holds the job |
| `job:report-progress` | As often as there is something to say | Everybody sees it on the job. It is not recorded |
| `job:checkpoint` | A unit of the work is done | A later attempt goes on from there instead of starting over |
| `job:settle` | The work is `completed` or `failed`, or the worker lets go of the job (`released`) | The dispatcher answers how the job stands, and the log says it. After a failure the job waits for another attempt, where its budget allows one. After a release it waits again, and the attempt is not counted |

A held job says all but the first itself, and each one names the job and the attempt. Anybody can ask for a job to be stopped (`client.job.cancel(jobId)`), and its holder is told.

## Who a worker is

A worker does not sign in as a person. It is an agent, and an agent has an account, as a person has: a service account at the knowledge base's issuer, proved with the OAuth client-credentials grant. It proves itself with a key, not a secret: its client id is `XYNOLOG_OIDC_CLIENT_ID`, and `XYNOLOG_OIDC_CLIENT_KEY` holds its RSA private key, PKCS#8 PEM. The issuer holds the key's public half, registered on the worker's client by the knowledge base's operator (`xynolog worker key --worker <name>` prints it on the machine that runs the worker, and `xynolog identity grant` registers it), and each grant carries an assertion signed with the key (OpenID Connect's `private_key_jwt`), so no secret is sent. Every SDK reads such a PEM in a line and signs the assertion itself.

The token the issuer grants is the worker's bearer at the gateway, and the gateway names the worker by that account: `did:web:<domain>:agents:<subject>`, an agent's DID, because the realm marks every agent's account as one (its tokens carry the claim `kind`, holding `agent`). That DID is what the work is attributed to. The model a worker runs is no part of who it is: [each act says that](#doing-a-job), as its `instrument`. A process signs in once, whatever models it runs.

What a worker is called is its issuer's to say too, as it is of a person: the `name` claim of the account's token, by which readers name the agent. One whose tokens carry no such claim goes unnamed, and is shown by its DID. A realm the launcher runs calls each worker by its client id. A worker says nothing of its own name, and the gateway refuses it if it tries.

The account needs no role. Whoever the knowledge base lets in may claim a job, and what tells them apart is who they are: an operator admits a worker by registering its key on an account at the issuer.

`startAgentSession` signs the worker in with its account's `ServiceToken`, asks the gateway its DID, and keeps its token fresh for as long as the process runs: it has the `ServiceToken` renew the token it holds as each comes due, and at once when the gateway refuses one. An account has one token in a process: anything else in the process that acts as the account asks the same `ServiceToken`. The client is built over what it holds. Each takes the timing it waits: `discoverIssuer`, `ServiceToken`, `startAgentSession` and the transport wait `DEFAULT_TRANSPORT_TIMING`, and the client waits `DEFAULT_CLIENT_TIMING`, the bounds Protocol gives (`client/timing.json`), from `@xynolog/core`. A worker that means other bounds builds its own record.

```typescript
import {
  HttpContentTransport, HttpTransport, JOB_CLAIM_CHANNELS, JOB_COMMIT_CHANNELS, XynologClient,
  ServiceToken, discoverIssuer, privateKeyFromPem, startAgentSession, type AgentSession,
  type HttpEndpoint,
} from '@xynolog/sdk';
import { DEFAULT_CLIENT_TIMING, DEFAULT_TRANSPORT_TIMING, baseUrl } from '@xynolog/core';

async function signIn(endpoint: HttpEndpoint, gatewayUrl: string): Promise<{ agent: AgentSession; client: XynologClient }> {
  const clientId = process.env.XYNOLOG_OIDC_CLIENT_ID;
  const clientKey = process.env.XYNOLOG_OIDC_CLIENT_KEY;
  if (!clientId || !clientKey) {
    throw new Error('XYNOLOG_OIDC_CLIENT_ID and XYNOLOG_OIDC_CLIENT_KEY are required');
  }

  // The knowledge base names its issuer. The worker signs in there as its
  // account, by its key, and the gateway names it by that account.
  const { issuer } = await discoverIssuer(endpoint, DEFAULT_TRANSPORT_TIMING);
  const agent = await startAgentSession({
    baseUrl: gatewayUrl,
    service: new ServiceToken(
      { issuer, clientId, privateKey: await privateKeyFromPem(clientKey) },
      DEFAULT_TRANSPORT_TIMING,
    ),
    logger: console,
    timing: DEFAULT_TRANSPORT_TIMING,
  });

  const transport = new HttpTransport({
    baseUrl: baseUrl(gatewayUrl),
    token$: agent.token$,
    tokenRefresher: agent.refresh,
    // What this worker's stream names: what claiming reads, and what a
    // commit of annotations awaits.
    channels: [...JOB_CLAIM_CHANNELS, ...JOB_COMMIT_CHANNELS],
    timing: DEFAULT_TRANSPORT_TIMING,
  });
  return { agent, client: new XynologClient(transport, new HttpContentTransport(transport), transport, { timing: DEFAULT_CLIENT_TIMING }) };
}
```

`agent.did` is the agent's DID, as the gateway names its account.

**The stream must name `JOB_CLAIM_CHANNELS`.** `job:announce` reaches only a stream that names it. A client whose stream leaves it out is refused by `job.claim` at once, with `bus.unsubscribed`: it would otherwise claim once and never be woken. A worker that commits annotations names `JOB_COMMIT_CHANNELS` as well. Beyond those it names the reply channels of each bus operation it awaits itself (`replyChannelsFor`, from `@xynolog/core`), and nothing else: every other client's replies are traffic it would only parse and drop.

## Claiming jobs

A **`Worker`** is what claims: `new Worker(accepts, engine, limits)`. A program makes each of its workers once, when it starts, and it has an id of its own from then on. A new client is given the same worker, and a job it held goes on in its hands.

- `accepts` says which jobs it takes. Each entry is a `JobFilter`, a part of a job's description: `{ jobType: 'mark', params: { motivation } }` for the `mark` jobs of one motivation, `{ jobType: 'yield', params: { yields: 'resource' } }` for those that make a resource, and `{ jobType: 'yield', params: { yields: 'anchored-text', mediaType } }` for those that read a file of one media type for its text. A job matches a filter when every field the filter states equals the job's, and the worker is given only jobs that match one of its filters.
- `engine` is the provider and the model it does them with, `{ provider, model }`, where it has one.
- `limits` is how much that engine takes and gives, where the worker knows. `worker.setLimits(limits)` says it anew once it does.

The client tells the dispatcher which workers its program has, when the stream opens and whenever that changes, and anybody can ask for the list with `client.job.workers()`. The list is an account's, and takes the place of the one before it, so all the workers of an account are in one program. Another program that works is given an account of its own.

`client.job.claim(worker)` runs the worker on the client's connection. It claims when the dispatcher has listed it, again each time a job has ended, and when it hears of a job that waits and that it takes. When nothing waits it is still until it hears of one. What `claim` returns is the worker's claims:

- Subscribing starts the claiming, and each value is a **held job**: the next one arrives when the dispatcher has the end of the one in hand. The claims are read once.
- `claims.refused$` emits what the dispatcher refused or did not answer: a claim, or the list of workers. The worker goes on: it asks again when that can help.
- `claims.stalled$` emits when the held job has shown no activity for fifteen minutes. Nobody takes a job from its holder, and no clock does, so a worker that hangs keeps it. The usual answer is to exit and be restarted: a program that starts says that the jobs its last run left have failed, and they are tried again.
- `claims.vitals()` is what the worker can say of itself: when it last heard of a job that waits, claimed, was active and ended one, the job it holds, and how many it has completed. It is what a health endpoint reports.
- `claims.stop()` stops the claiming, and lets go of a job it still holds. That job waits again at once.

## Doing a job

A held job says how it goes with `job.progress(...)` and `job.checkpoint(...)`, as often as there is something to say, and how it ended with exactly one of `job.complete(result)`, `job.fail(message)` and `job.release()`. Each of the three is said until the dispatcher answers, and resolves with that answer: `{ accepted, job }`, the job as it then stands. A second end is refused. Progress, checkpoints and commits count as activity.

`job.commit`, `job.complete`, `job.fail` and `job.release` each take an `instrument`, last: what the worker did that with, a list of `Instrument`s, each with a `name`, and maybe a `provider`, a `version` and `settings`. A worker states its model, and who provides it, on each `commit`, on the upload of what a `yield` job made and on `complete`, and on `fail` when its own work failed. Each message carries what its call was given, and the job keeps none for the next. It is the worker's own word, which the knowledge base records beside who acted, and never checks. An end the SDK says itself, as when the claims stop while a job is held, carries none.

A result is its verb's. A `mark` job's says how many passages the model `found`, whatever its motivation, and a `yield` job's what the text it made cites. Either may say that the job was declined, and why. What was written is not the worker's to say: the dispatcher puts it beside the result, as the record has it (`made`). So a held job is typed by its verb, and `job.jobType` is checked before `complete` is called.

```typescript
import type { HeldMarkJob, Instrument, XynologClient } from '@xynolog/sdk';

/** Your work, and what it is done with. A `mark` job reports how many passages the model proposed. */
type Work = (client: XynologClient, job: HeldMarkJob, instrument: Instrument[]) => Promise<{ found: number }>;

async function runJob(client: XynologClient, job: HeldMarkJob, instrument: Instrument[], work: Work): Promise<void> {
  // Nothing here says who the job is for. The gateway stamps this worker's
  // identity on every message, and the knowledge base derives who asked from the job.
  try {
    await job.progress({ percentage: 10, message: { code: 'analyzing' } });

    const { found } = await work(client, job, instrument);

    await job.complete({ found }, instrument);
  } catch (err) {
    // An end is said once: a completion that was refused has ended the job.
    if (job.settled) throw err;
    await job.fail(err instanceof Error ? err.message : String(err), {}, instrument);
  }
}
```

A progress message is a code, not a sentence: each client renders it in its reader's language. The codes are in [`JobProgressMessage`](https://github.com/xynolog/protocol/blob/main/definitions/schemas/components/schemas/job_progress_message.ml).

Whether a job that failed is tried again is the dispatcher's to say, by the job's budget and the failure's class, and the answer to `job.fail` shows it: the job is `pending` again, or `failed`. Tell it the class when you know it: `job.fail(message, { failureClass: 'deterministic' })` for a failure no second attempt can change, and `job.fail(message, { failureClass: 'withheld' })` for an answer the model's provider withheld, by a refusal or a content filter. Neither is tried again, and whoever reads the failure tells "the provider would not answer" from "the job broke" by the class. `'transient'` says nothing about the request was judged; with no class the failure is taken as a transient one is.

`job.cancelled` is an `AbortSignal`. It is aborted when somebody asks for the job to be stopped, and when the job is this worker's no more. A stop asked for before the claim has aborted it already, so read `aborted` before you listen for `abort`. Stop where the work can, and say `job.release()`.

## Writing what a job produces

A worker reads the resource through the same client as any script: `client.browse.resourceContent(job.resourceId)` for its text, `job.params` for what the caller asked.

It writes annotations by committing them for the job it holds: `job.commit(resourceId, annotations, instrument)`. That is `mark:commit`: one batch, answered only when every annotation is in the event log, and naming the job it is for and the attempt. The knowledge base derives who the annotations are for from that job, who made them from the account that sent them, and what they were made with from the `instrument` beside them, so an annotation says none of these. One that states a `creator`, a `generator`, a `wasAttributedTo` or an `instrument` of its own is refused, and so is one for a job that is not the sender's to write for, or no longer.

The SDK builds what a worker commits, with three functions:

- `reconcile(text, quoted)` finds the words a model quoted in the text. A model is asked for no offsets, and what it says of where its words stand is never trusted: `quoted` is its `exact` words, and maybe the `prefix` and `suffix` it says stand around them. The answer is a span of the text (`start`, `end`, the text's own `exact`, `prefix` and `suffix`, and `anchorMethod`, how it was found), or `null` when the words are nowhere in the text.
- `annotationOfSpan({ text, resourceId, motivation, span, body })` builds the annotation of a span: its selectors, the `body` if the motivation has one, and an `id` derived from what the annotation is, so that committing a batch again after a retry changes nothing. For a PDF, give it the resource's anchored text as `anchored` in place of `text` (the `text` and `items` of the `extracted` answer of `client.browse.resourceAnchoredText`), and the span is anchored by where it is on the page. A span that is not the text's is refused: it throws a `SpanRefusedError`, whose `code` names the refusal.
- `annotationOfResource({ resourceId, motivation, body })` builds an annotation of a resource as a whole, with no selector: a link from a source to what was made from it.

`reconcile` is one way to find a model's words in a text, with its own tolerance for a misquote: a worker that finds spans another way gives `annotationOfSpan` its own span (`start`, `end` and `exact`). The builders make nothing a hand-written payload could not, so nothing a knowledge base relies on rests on them.

```typescript
import { annotationOfSpan, reconcile, type Annotation, type HeldMarkJob, type Instrument, type QuotedText } from '@xynolog/sdk';

/**
 * Record the passages a model quoted of a text, as highlights made with
 * `instrument`. Resolves once the record has the batch, with how many
 * annotations it holds. A batch of none sends nothing.
 */
async function recordHighlights(
  job: HeldMarkJob,
  instrument: Instrument[],
  text: string,
  quoted: QuotedText[],
): Promise<number> {
  const annotations: Annotation[] = [];
  for (const words of quoted) {
    // Where the text has the words: a span of the text's own, or nothing.
    const span = reconcile(text, words);
    if (span) annotations.push(annotationOfSpan({ text, resourceId: job.resourceId, motivation: 'highlighting', span }));
  }
  await job.commit(job.resourceId, annotations, instrument);
  return annotations.length;
}
```

The commit waits for the record's acknowledgement. When the answer is lost it sends the same batch again, for up to two minutes, and the record appends each annotation once, by its id. The record's refusal fails it at once. A commit that fails may still have been recorded, so a worker that did not hear counts nothing of the batch as done. The worker's stream must name `JOB_COMMIT_CHANNELS`, as the sign-in above does.

Xynolog's own worker is the [Worker service](https://github.com/xynolog/images/blob/main/worker/README.md), in Rust. It is a service's code and exports nothing to build on. What it does with a text and with a model's reply is written rule by rule in [WORKER-SERVICE.md](https://github.com/xynolog/protocol/blob/main/contract/WORKER-SERVICE.md), and the parts a table can state exactly are case tables in [`protocol/definitions/tables/worker`](https://github.com/xynolog/protocol/tree/main/definitions/tables/worker), which a worker in any language can run against its own code.

## Complete worker

```typescript
import {
  HttpContentTransport, HttpTransport, JOB_CLAIM_CHANNELS, JOB_COMMIT_CHANNELS, XynologClient,
  ServiceToken, Worker, annotationOfSpan, discoverIssuer, privateKeyFromPem, reconcile, startAgentSession,
  type Annotation, type HeldMarkJob, type HttpEndpoint, type Instrument, type QuotedText,
} from '@xynolog/sdk';
import { DEFAULT_CLIENT_TIMING, DEFAULT_TRANSPORT_TIMING, baseUrl, type Engine } from '@xynolog/core';

const gatewayUrl = process.env.XYNOLOG_API_URL ?? 'http://localhost:4000';
const url = new URL(gatewayUrl);
const endpoint: HttpEndpoint = {
  kind: 'http',
  host: url.hostname,
  port: Number(url.port || 4000),
  protocol: url.protocol === 'https:' ? 'https' : 'http',
};

/**
 * Your model: the passages of a text worth a highlight, each as the words it
 * quotes. This stand-in quotes the first sentence; put your model's call here.
 */
async function passagesOf(text: string): Promise<QuotedText[]> {
  const sentence = /[^.!?]+[.!?]/.exec(text)?.[0].trim();
  return sentence ? [{ exact: sentence }] : [];
}

/** What the work is done with: your model, and who provides it. */
const engine: Engine = { provider: 'ollama', model: 'gemma3:4b' };
const instrument: Instrument[] = [{ name: engine.model, provider: engine.provider }];

/** Your work: read the resource, ask the model, and commit each passage where the text has it. */
async function highlight(client: XynologClient, job: HeldMarkJob): Promise<{ found: number }> {
  const text = await client.browse.resourceContent(job.resourceId);
  const quoted = await passagesOf(text);

  const annotations: Annotation[] = [];
  for (const words of quoted) {
    // Where the text has the words: a span of the text's own, or nothing.
    const span = reconcile(text, words);
    if (span) annotations.push(annotationOfSpan({ text, resourceId: job.resourceId, motivation: 'highlighting', span }));
  }
  // Resolves once the record has the batch.
  await job.commit(job.resourceId, annotations, instrument);
  return { found: quoted.length };
}

async function main(): Promise<void> {
  const clientId = process.env.XYNOLOG_OIDC_CLIENT_ID;
  const clientKey = process.env.XYNOLOG_OIDC_CLIENT_KEY;
  if (!clientId || !clientKey) {
    throw new Error('XYNOLOG_OIDC_CLIENT_ID and XYNOLOG_OIDC_CLIENT_KEY are required');
  }

  const { issuer } = await discoverIssuer(endpoint, DEFAULT_TRANSPORT_TIMING);
  const agent = await startAgentSession({
    baseUrl: gatewayUrl,
    service: new ServiceToken(
      { issuer, clientId, privateKey: await privateKeyFromPem(clientKey) },
      DEFAULT_TRANSPORT_TIMING,
    ),
    logger: console,
    timing: DEFAULT_TRANSPORT_TIMING,
  });
  console.log(`working as ${agent.did}`);

  // What this worker's stream names: what claiming reads, and what a commit
  // of annotations awaits. It awaits nothing else, so it names nothing else.
  const transport = new HttpTransport({
    baseUrl: baseUrl(gatewayUrl),
    token$: agent.token$,
    tokenRefresher: agent.refresh,
    channels: [...JOB_CLAIM_CHANNELS, ...JOB_COMMIT_CHANNELS],
    timing: DEFAULT_TRANSPORT_TIMING,
  });
  const client = new XynologClient(transport, new HttpContentTransport(transport), transport, { timing: DEFAULT_CLIENT_TIMING });

  // The worker: what it takes, the `mark` jobs of one motivation, and the
  // engine it does them with. A program makes each of its workers once, when
  // it starts, and gives it to whatever client it has.
  const highlighter = new Worker([{ jobType: 'mark', params: { motivation: 'highlighting' } }], engine);
  const claims = client.job.claim(highlighter);

  claims.refused$.subscribe((refusal) => {
    console.error(`refused (${refusal.code}): ${refusal.message}`);
  });
  claims.stalled$.subscribe((stall) => {
    console.error(`job ${stall.jobId} has been silent for ${stall.silentForMs} ms`);
    process.exit(1);
  });

  claims.subscribe({
    next: (job) => {
      (async () => {
        // The worker takes `mark` jobs only, and a completion is its verb's.
        if (job.jobType !== 'mark') {
          await job.fail(`this worker runs no ${job.jobType} job`, { failureClass: 'deterministic' });
          return;
        }
        try {
          await job.complete(await highlight(client, job), instrument);
        } catch (err) {
          if (job.settled) throw err;
          await job.fail(err instanceof Error ? err.message : String(err), {}, instrument);
        }
      })().catch((err) => console.error(`job ${job.jobId}: its end was refused:`, err));
    },
    error: (err) => {
      console.error('cannot claim:', err);
      process.exit(1);
    },
  });

  async function shutdown(): Promise<void> {
    // Stopping lets go of a job the worker still holds: it waits for somebody again.
    await claims.stop();
    agent.stop();
    client.dispose();
    process.exit(0);
  }
  process.on('SIGINT', shutdown);
  process.on('SIGTERM', shutdown);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
```

Let a job in hand finish before shutting down, or stop the claims, which lets go of it. A worker that is killed still holds its job until its program starts again: the client then ends the attempt as failed, and the job is tried again if its budget allows.

## The same worker in Rust

The Rust SDK is two crates: `xynolog`, whose client has `job.claim`, and `xynolog-http-transport`, which signs the worker in. `AgentToken::sign_in` signs the worker in as [its account](#who-a-worker-is), learns the DID the gateway names it by, and keeps its token fresh for as long as the process holds it.

```rust
// Its account at the issuer proves itself with the worker's key, the
// PKCS#8 PEM in `XYNOLOG_OIDC_CLIENT_KEY`: each grant carries an
// assertion signed with it, and no secret.
let credential = KeyCredential {
    issuer,
    client_id,
    private_key: private_key_from_pem(key)?,
};
// A worker signs in as a daemon does: as itself, the agent its work is
// attributed to.
let timing = TransportTiming::default();
let agent = AgentToken::sign_in(
    gateway,
    Arc::new(ServiceToken::new(
        Credential::Key(Box::new(credential)),
        http.clone(),
        &timing,
    )),
    http.clone(),
    &timing,
    None,
)
.await?;
println!("working as {}", agent.did());
// What it does its work with: the model, and who provides it. Each
// message about a job says so for itself. It never says who did the
// work: the knowledge base names the agent it signed in as.
let used = vec![Instrument {
    provider: Some("ollama".to_owned()),
    ..Instrument::new("gemma3:4b")
}];
// Its stream names what claiming and committing read. This worker awaits
// nothing else, so it names nothing else.
let mut channels = JOB_CLAIM_CHANNELS.map(str::to_owned).to_vec();
channels.extend(JOB_COMMIT_CHANNELS.map(str::to_owned));
let client = client(
    HttpTransportConfig {
        base_url: agent.gateway().to_owned(),
        token: agent.token(),
        refresher: Some(agent.clone()),
        channels,
        http,
        timing,
        random: None,
    },
    ClientOptions {
        timing: ClientTiming::default(),
        cache_persistence: None,
    },
);

// The worker: what it takes, the `mark` jobs of one motivation, and the
// engine it does them with. A program makes each of its workers once,
// when it starts, and gives it to whatever client it has.
let highlighting = MarkJobFilter::new(MarkJobFilterParams {
    motivation: Motivation::Highlighting,
});
let engine = Engine {
    provider: InferenceProvider::Ollama,
    model: "gemma3:4b".to_owned(),
};
let highlighter = Worker::new(vec![highlighting.into()], Some(engine), None);
let claims = client.job.claim(&highlighter, None);

// Each job the worker comes to hold, one at a time. The next is claimed
// once the queue has this one's end.
while let Some(handed) = claims.next().await {
    match handed {
        Ok(HeldJob::Mark(job)) => {
            // Your work: read the resource, have its passages quoted,
            // and commit a highlight of each one the text has.
            let resource_id = job.resource_id().clone();
            let text = client.browse.resource_content(&resource_id).await?;
            let quoted = passages(&text).await;
            job.progress(JobProgress::new(50.0)).await?;
            let mut highlights: Vec<Annotation> = Vec::new();
            for quote in &quoted {
                // What a model quotes is not trusted: it is found in
                // the text, as the text has it, or it is dropped.
                let Some(found) = reconcile(&text, quote) else {
                    continue;
                };
                let built = annotation_of_span(
                    &text,
                    &TextSpan::from(found),
                    &resource_id,
                    Motivation::Highlighting,
                    None,
                )?;
                // An annotation's id is worked out from what it is, so
                // a passage quoted twice is one annotation.
                if !highlights.iter().any(|kept| kept.id == built.id) {
                    highlights.push(built);
                }
            }
            job.commit(&resource_id, highlights, Some(used.clone()))
                .await?;
            // An end takes the job, so it cannot be ended twice. A job
            // dropped with no end said is failed.
            let result = MarkJobDone::new(quoted.len() as u64);
            job.complete(result.into(), Some(used.clone())).await?;
        }
        Ok(HeldJob::Yield(job)) => {
            let never = JobFailure {
                failure_class: Some(FailureClass::Deterministic),
                ..JobFailure::default()
            };
            // No work was done, so there is nothing it was done with.
            job.fail("this worker runs no yield job", never, None)
                .await?;
        }
        // The queue refused, or did not answer. The worker goes on.
        Err(refusal) => eprintln!("refused: {}", refusal.message),
    }
}
// Stopping lets go of a job the worker still holds: it waits for
// somebody again.
claims.stop().await;
```

`gateway` is the gateway's origin as text, `issuer` the issuer the knowledge base trusts, `client_id` the worker's client there (`XYNOLOG_OIDC_CLIENT_ID`), `key` the PKCS#8 PEM of its key (`XYNOLOG_OIDC_CLIENT_KEY`), and `http` the process's `reqwest::Client`. `passages` stands for your model: given the text, the passages it would highlight, each as the words it quoted (a `Vec<QuotedText>`). [The transport's README](../../rust/http-transport/README.md#a-daemon) has what surrounds this block, and [the SDK's](../../rust/sdk/README.md#a-worker) has the rules it keeps.

What differs from TypeScript is what the language gives:

- `Worker::new(accepts, engine, limits)` takes the engine and its limits as `Option`s, and `client.job.claim(&worker, None)` borrows the worker, which outlives any client.
- `claims.next().await` gives the next held job, or `Err` with what was refused. A stream that does not name `JOB_CLAIM_CHANNELS` is one refusal, `Unsubscribed`, and then the claims end.
- A held job is matched by its verb, `HeldJob::Mark` or `HeldJob::Yield`, before `complete` is called.
- `reconcile` gives `Some` of the span it found in the text, or `None`. `annotation_of_span` gives the annotation, or an `Err` that names why the span was refused (a `SpanRefusal`).
- What a call is done with is an `Option<Vec<Instrument>>`, which `commit`, `complete`, `fail` and `release` are each given: `None` where there is nothing to state.
- A held job commits its own annotations: `job.commit(&resource_id, annotations, instrument).await?` sends the batch as `mark:commit`, naming the job and the attempt, and returns once the record has it. A worker that commits gives its transport `JOB_COMMIT_CHANNELS` beside `JOB_CLAIM_CHANNELS`.
- `complete`, `fail` and `release` take the job by value, so ending it twice does not compile. A job dropped with no end said is failed.
- `job.cancelled()` is a `tokio::sync::watch` receiver that turns true when the work is to stop. `claims.stalled()` is a stream, read with `.next().await`: its first reader is given the stalls found before it came, the latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT`.

## The same worker in Python

The Python SDK is one package, `xynolog`. `AgentToken`, held with `async with`, signs the worker in as [its account](#who-a-worker-is), learns the DID the gateway names it by, and keeps its token fresh until its block is left.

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

`gateway` is the gateway's origin and `issuer` is the issuer the knowledge base trusts. Nothing in the package reads the environment: the process reads its own `XYNOLOG_OIDC_CLIENT_ID` and `XYNOLOG_OIDC_CLIENT_KEY`, and passes what it found; `private_key_from_pem` reads the key. [The package's README](../../python/sdk/README.md#a-worker) has the rules this program keeps.

What differs from TypeScript is what the language gives:

- `Worker(accepts, engine, limits)` takes the engine and its limits where the worker has them, each `None` otherwise, and `worker.set_limits(limits)` says a limit once it is known.
- `async for` over the claims gives each held job, or a `ClaimRefusal`, of a claim or of the list of workers, after which the worker goes on. While nobody reads them, a job claimed waits for the next read, and of the refusals the latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT` wait before it, in order. A stream that does not name `JOB_CLAIM_CHANNELS` raises at the first read, as `bus.unsubscribed`.
- A held job is a `HeldMarkJob` or a `HeldYieldJob`, told apart before `complete` is called.
- A held job commits its own annotations: `await job.commit(job.resource_id, annotations, instrument)` sends the batch as `mark:commit`, naming the job and the attempt, and returns once the record has it. A worker that commits gives its transport `JOB_COMMIT_CHANNELS` beside `JOB_CLAIM_CHANNELS`.
- `complete`, `fail` and `release` are each awaited for a `JobReply`, the dispatcher's answer: whether it was `accepted`, and the `job` as it stands.
- `async with job` fails a job its block gave no end. Leaving the claims' block, or `await claims.aclose()`, stops the worker and lets go of the job it still holds, which waits again.
- `job.cancelled` is a watched value, true when the work is to stop: `.value` now, and `async for` each value after it. `claims.stalled()` is a stream, read with `async for`: its first reader is given the stalls found before it came, the latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT`.
- A process is stopped by cancelling the task that runs `work`: the blocks it leaves on the way out stop the worker and close the client.

## When a worker does nothing

Set `XYNOLOG_BUS_LOG=1` in the worker's environment. Every emit, reply and stream frame is then logged as one line, and the claim protocol can be read off the log:

- **No `job:claim` at all**: the claims were never subscribed to, the connection never opened, or the dispatcher has not answered `job:register-workers`, which comes first. Watch the connection with `client.state$`, and what was refused with `claims.refused$`.
- **Claims answered with nothing pending**: the worker is healthy, and no job waits that it takes. A job asked of somebody by name waits for them alone.

```typescript
import type { XynologClient } from '@xynolog/sdk';

function watchConnection(client: XynologClient): void {
  client.state$.subscribe((state) => console.log(`connection: ${state}`));
}
```

`degraded` means the stream has been reconnecting for more than three seconds, which is the state worth reporting from a health endpoint.

## Guidance for the AI assistant

- **Write the worker in the language of the user's project.** Take the TypeScript, the Rust or the Python worker above as it stands. Each is a program its SDK's tests compile and run, so do not translate one into another by hand: the names differ where the languages do.
- **Worker or watcher.** A worker claims queued jobs. A watcher reacts to events and is [`xynolog-session`](https://github.com/xynolog/docs/blob/main/builder/skills/xynolog-session/SKILL.md). One process can be both.
- **Say everything about a job through the held job.** Never emit a `job:*` message on the transport yourself.
- **End every job, once.** Each held job ends in `job.complete(...)`, `job.fail(...)` or `job.release()`. The worker holds one job at a time and claims the next only when the dispatcher has the end of the one in hand.
- **Make each `Worker` once.** It has its own id, and the dispatcher knows it by that. One made anew for each client is a new worker each time, and what the one before it held is lost to it.
- **Give the transport its channels.** `JOB_CLAIM_CHANNELS`, `JOB_COMMIT_CHANNELS` when it commits annotations, and the reply channels of whatever else the worker awaits.
- **Never state who a job is for, or who made what the worker writes.** Not in a message about a job and not in an annotation. The knowledge base knows the first from the job, and the second from the account the worker signed in as.
- **State what the work was done with.** Each `job.commit`, `job.complete`, and `job.fail` when the work itself failed: each is given the `instrument`, and none is carried over from another.
- **The reference implementation** is Xynolog's own Worker service, written on the Rust SDK: [`main.rs`](https://github.com/xynolog/images/blob/main/worker/src/main.rs) for the process and an agent's sign-in, [`agent.rs`](https://github.com/xynolog/images/blob/main/packages/rust/worker-agent/src/agent.rs) for an agent's stream and its engines at work, [`engine.rs`](https://github.com/xynolog/images/blob/main/packages/rust/worker-agent/src/engine.rs) for its claiming, [`held_job.rs`](https://github.com/xynolog/images/blob/main/packages/rust/worker-agent/src/held_job.rs) for a held job from its claim to its end, and [`work.rs`](https://github.com/xynolog/images/blob/main/packages/rust/worker-jobs/src/work.rs) for what a job's work commits, checkpoints and reports.
- **Errors.** A call rejects with a `XynologError`: catch it and route on its `code`. See [Error Handling](https://github.com/xynolog/docs/blob/main/builder/Usage.md#error-handling).
