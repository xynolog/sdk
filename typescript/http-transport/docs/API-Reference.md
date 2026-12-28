# `@xynolog/http-transport` Reference

`@xynolog/http-transport` ships the HTTP-specific implementations of the transport contracts in `@xynolog/core`. The developer-facing surface (`XynologClient`, the verb namespaces, sessions, state units) lives in `@xynolog/sdk`. This doc covers the HTTP adapters only.

For the namespace-level API tour, see [docs' `builder/Usage.md`](https://github.com/xynolog/docs/blob/main/builder/Usage.md).

## `HttpTransport`

`new HttpTransport(config)`. Implements `ITransport` and `IGatewayOperations` from `@xynolog/core`. Owns the SSE bus connection, HTTP `/bus/emit`, and the auth/health/status REST surface that crosses the remote boundary.

### `HttpTransportConfig`

Defined, field by field, in [`src/transport/http-transport.ts`](../src/transport/http-transport.ts). `baseUrl` and `channels` are required.

- **`token$`** is where the transport reads the current token. A new token pushed into it is used from the next request on.
- **`tokenRefresher`** is asked for a new token when the gateway refuses one (below).
- **`channels`** are the global channels the stream names; the transport assumes none of its own. A full client gives it `BRIDGED_CHANNELS`. A worker that awaits only some operations names their reply channels, and is sent nothing else.
- **`loadLastEventIds`** and **`saveLastEventId`** let a client resume its stream where its last life stopped.
- **`logger`** receives what the transport logs: see [Logging](./LOGGING.md).
- **`fetch`** is what every request is sent with: the stream's connects, the emits, the plain operations and the content transport's requests, but a browser page's upload with progress or a `signal`, which goes through `XMLHttpRequest`. Absent, the runtime's own. The certificates trusted and the proxy are the fetch's: see [The fetch it sends with](../README.md#the-fetch-it-sends-with).
- **`timing`** is the transport's `TransportTiming`, which `@xynolog/core` exports, required: every member is the entry of [`protocol/definitions/tables/client/timing.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/client/timing.ml) of its name, and `DEFAULT_TRANSPORT_TIMING` holds the table's values. A caller that changes one member spreads that record and names the member.
  - **`httpRequestTimeoutMs`** bounds a plain request, and the read of any refusal's body, the stream's among them: a body not read by then is a refusal with none of the gateway's words. One is made a second time at most once, after `REQUEST_RETRY_PAUSE_MS`, when `RETRY_RULES.transport` approves its status, its method and whether it carries an `Idempotency-Key`, with or without a `tokenRefresher`.
  - **`streamOpenTimeoutMs`** bounds the wait for the gateway to answer the request that opens the stream: its status and headers. An open unanswered by then has failed, and the stream is opened again on the backoff, as after any open that failed. An open the gateway refuses has its body read within `httpRequestTimeoutMs`. An open stream that carries nothing for a while has not failed.
  - **`emitRetry`**, **`reconnectMs`**, **`lingerMs`**, **`lazyRemoveMs`** and **`seenEventIdsCount`** are the retry budget of an emit and the stream's own waits and memory.

### `TokenRefresher`

```typescript
type TokenRefresher = (refused: string | null) => Promise<string | null>;
```

Called when the gateway refuses a request's credential: a 401, or a 429 whose body names the limit `refusal-rate` ([TRANSPORT-CONTRACT § A refused credential](https://github.com/xynolog/protocol/blob/main/contract/TRANSPORT-CONTRACT.md#a-refused-credential)). It is told `refused`, the token the refused request carried (no `Bearer ` prefix), or `null` when it carried none. A refresher that holds another token by then, because a renewal already answered an earlier refusal of that one, returns the token it holds and renews nothing. A REST call, a content read, an upload and an emit each ask it **once**, and are sent again at once with the token it returns, when that is not the token refused; accepted, they settle as if never refused and nothing is reported. Given no token, the same one, or a second refusal, they fail as `unauthorized` with the status the gateway answered, and are not sent a third time. The SSE connect path asks it **once per outage** before the actor parks `unauthenticated` (a successful open re-arms the once). A refused credential is never retried by a retry rule and never waits out a `Retry-After`; without a refresher it is final at once. Should return a new access token (no `Bearer ` prefix), or `null` to give up; a throw counts as `null`. The transport does **not** push the result into `token$` — rotating the token source is the refresher owner's job (`XynologSession.refresh(refused)` does exactly that), which is also how the SSE path reconnects: the actor re-reads its token getter rather than trusting the returned value.

For session-managed refresh (proactive refresh on a timer, terminal-auth-failure surface, cross-tab sync), use `XynologSession` from `@xynolog/sdk` rather than the raw `tokenRefresher` hook — `XynologSession.refresh(refused)` orchestrates the lifecycle and `tokenRefresher` is the lower-level escape hatch.

## `HttpContentTransport`

`new HttpContentTransport(transport)`, over an `HttpTransport`. Implements `IContentTransport` from `@xynolog/core`. Binary I/O — `putBinary`, `putRepresentation`, `putAnchoredText`, `putMessage`, `putGivenText`, `getBinary`, `getBinaryStream` — plus `getAnchoredText`, which asks `GET /resources/:id` for `application/vnd.xynolog.anchored-text+json` and returns the `AnchoredTextAnswer`: the resource's anchored text, unpacked, or why there is none; and four reads of JSON: `getResourceGraph`, which asks `GET /resources/:id` for `application/ld+json` and returns the parsed `GetResourceResponse` (the resource's JSON-LD metadata graph); `getAnnotations`, which asks `GET /resources/:id/annotations` and returns the `GetAnnotationsResponse` that is its body: the resource's annotations and how many there are; `getConversation`, which asks `GET /conversations/:conversationId` and returns the `Conversation`: its turns, and the runs over it; and `getConversationRun`, which asks `GET /conversations/:conversationId/runs/:runId` and returns the `ConversationRunDetail`: the run, with each tool it called. Shares the wrapped transport's `baseUrl`, `token$`, and request deadline, `httpRequestTimeoutMs` (an upload has no deadline); all requests piggyback on the same auth.

`getBinary` and `getBinaryStream` read the resource's display. Given a `checksum`, they read the representation of the resource that has it, asked for as `?checksum=`.

`putBinary` makes a resource, with the further files its `representations` give, and `putRepresentation` adds one file to a resource and returns the `AddRepresentationResponse`: the representation as the resource holds it. `putAnchoredText` adds the text of one of a resource's files, such as a PDF, with where each run of it is on a page. It says which bytes the text was read from and, where those have a text already, which one it replaces. It returns the same response. `putMessage` puts a message to its turn in a conversation, and `putGivenText` keeps a text a model is given; each returns the resource it is. All are sent the same way. An upload takes each file's bytes as a `ByteSource` and opens it afresh for each sending: the one sent again, where it is, after no answer or a status the transport rule retries, and the one sent with a renewed credential, each read it from its first byte, and each opening is released however its sending ends. A `format` that holds a line break, which would write a header of its own in its file's part, is refused with a `TransportError` coded `error` before any source is opened, and nothing is sent. A browser page sends through `XMLHttpRequest`: a `Blob` or `File` as it is, and a source the SDK opens (`{ open, length? }`) read into a `Blob` for each sending. Anywhere else (Node) the body is streamed through the transport's `fetch`, each file opened once those before it have been sent, with a `Content-Length` only where every source states its length, and sent chunked where one states none. `onProgress` is one count of all the files' bytes, never the form's around them, with the sum of their sources' lengths as `totalBytes`, or no `totalBytes` where one states none; it never says less than it last said, and has said every byte by the time the upload resolves, an upload of no bytes once, as none sent. A source that cannot be opened, fails as it is read, or gives other than the length it states ends the upload with a `TransportError` coded `error`, whose `cause` is the source's own failure: it is sent no more, and is put on `errors$`. An upload whose route takes an `Idempotency-Key` carries one, the same on each sending. A message carries none: its path, a `PUT` to its conversation and turn, names it. Either is sent once more after a network failure, and then fails `unavailable`. A text a model is given has neither, and fails at the first; it is sent again only with a renewed credential. Releasing an opening that fails never changes the outcome: an upload answered 2xx resolves with its answer, and a failed one fails as it failed; the release's failure is put on `errors$`, a `TransportError` coded `error` with it as its `cause`.

## `APIError`

A `TransportError` with the HTTP `status` and `statusText` it came from, a `code` from the shared transport vocabulary, and `retryAfterMs` when the gateway said how long to wait. Thrown for non-2xx HTTP responses from the REST methods on `HttpTransport`, and from `emit` when the gateway refuses it; a refused stream is reported as one too. A request the gateway never answered — the connection failed, or the deadline passed, on every attempt — is one as well, with the code `unavailable` and a `status` of 0. `status` and `statusText` are the HTTP-level fields; `code` is the `TransportErrorCode` classification derived from the status (a 429 is `rate-limited`), but for a refused credential, which is `unauthorized` whatever its status (a 429 whose body names `refusal-rate` among them); `details.body` is the parsed response body when available. `retryAfterMs` is the wait the response's `Retry-After` stated, as a limit's 429 or a capacity 503 does: an emit's retries, and a refused stream's reconnect, wait at least that long. `TransportError` and `TransportErrorCode` come from `@xynolog/core`.

## `errors$`

Every failure a server states is reported on `HttpTransport.errors$` before its caller hears it: a refused REST call and a refused emit as the `APIError` that is then thrown, and a refused stream as an `APIError` no caller awaits. Each carries the HTTP `status` and its `TransportErrorCode`, so a consumer routing on `unauthorized` hears a refused stream as it hears a refused request. A REST call or an emit the gateway never answered is reported the same way, as `unavailable`. A stream that drops is a connection state, not a failure, and is not reported here. Of the failures met before anyone reads `errors$`, the latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT` are kept for its first reader, in the order met, the oldest dropped beyond that; a later reader hears what is met from when it reads. What is still kept when the transport is disposed is dropped.

## After `dispose()`

A disposed transport is a closed bus: `state$` has completed, and a `Bus.request` made of it fails at once as `bus.closed` without sending anything.

## Composing with `XynologClient`

The intended consumption pattern is to import `XynologClient` from `@xynolog/sdk` and pass `HttpTransport` + `HttpContentTransport` instances to its constructor. `@xynolog/sdk` re-exports `HttpTransport` and `HttpContentTransport` for convenience, so a typical consumer needs only one import:

```typescript
import { XynologClient, HttpTransport, HttpContentTransport } from '@xynolog/sdk';
import {
  BRIDGED_CHANNELS,
  DEFAULT_CLIENT_TIMING,
  DEFAULT_TRANSPORT_TIMING,
  baseUrl,
  AccessToken,
} from '@xynolog/core';
import { BehaviorSubject } from 'rxjs';

const token$ = new BehaviorSubject<AccessToken | null>(AccessToken('...'));
const transport = new HttpTransport({
  baseUrl: baseUrl('https://kb.example.com'),
  channels: BRIDGED_CHANNELS,
  timing: DEFAULT_TRANSPORT_TIMING,
  token$,
});
// HttpTransport implements both ITransport and IGatewayOperations; passing it
// third enables the `auth` / `system` namespaces. Omit the third argument and
// `client.auth` / `client.system` are `undefined`.
const client = new XynologClient(transport, new HttpContentTransport(transport), transport, {
  timing: DEFAULT_CLIENT_TIMING,
});
```

The MCP server imports from `@xynolog/http-transport` itself, because it builds this stack by hand, with its own token source.

## Behavioral contract

The guarantees every `ITransport` implementation must honor — including `HttpTransport` — are documented in [`protocol/contract/TRANSPORT-CONTRACT.md`](https://github.com/xynolog/protocol/blob/main/contract/TRANSPORT-CONTRACT.md). HTTP-specific guarantees (the `/bus/emit` gateway, SSE reconnect, per-scope `lastEventId` replay, seven-state connection machine) live in [`protocol/contract/TRANSPORT-HTTP.md`](https://github.com/xynolog/protocol/blob/main/contract/TRANSPORT-HTTP.md).

## Other docs in this package

- [`LOGGING.md`](./LOGGING.md) — logger interface, what gets logged, integration examples.
- [`MEDIA-TOKENS.md`](./MEDIA-TOKENS.md) — the address `getMediaUrl` makes, which opens one file of a resource, for what sends no `Authorization` header.
