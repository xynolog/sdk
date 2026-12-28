# Core API Tour

What `@xynolog/core` exports, area by area, with an example of each. The small utilities have a guide of their own: [Utilities](Utilities.md).

## Schema Types (Generated)

A type for each of the spec's component schemas - the **source of truth** for all API schemas:

```typescript
import type { components } from '@xynolog/core';

type Annotation = components['schemas']['Annotation'];
type Resource = components['schemas']['ResourceDescriptor'];
type CreateAnnotationRequest = components['schemas']['CreateAnnotationRequest'];
```

`src/types.ts` is generated from the spec's component schemas and committed;
`make generate` writes it again after a change to the spec.

The spec's limits come from the same spec, on the `@xynolog/core/openapi`
subpath:

```typescript
import { operationLimits, itemLimits } from '@xynolog/core/openapi';

operationLimits['POST /bus/emit'].claimSeconds;           // an operation's x-xynolog-limits
itemLimits['BusSubscribeRequest.pendingReplies'];         // a property's maxItems
```

## Branded Types

Compile-time type safety for tokens and identifiers:

```typescript
import { AccessToken, entityType } from '@xynolog/core';

const token = AccessToken('eyJhbGc...');
const eType = entityType('Person');
```

Each schema that holds a text, a number, a list or a map is a type of its own, generated from the spec (`AccessToken`, `ArchivistStreamName`, `Binary`, `ContentFormat`, `CursorsPath`, `EnginesWithLimits`, `EphemeralEventId`, `HttpStatus`, `Image`, `LastEventIds`, `PersistedEventId`, `ReplyEventId`, `RunInstance`), made by its one constructor of the type's own name, as every SDK makes one. The constructor checks nothing: a value is held to its schema where it is read.

The kinds of id are types of their own, generated from the spec ([`protocol/definitions/tables/identifiers/kinds.ml`](https://github.com/xynolog/protocol/blob/main/definitions/tables/identifiers/kinds.ml) and each kind's schema): `ResourceId`, `AnnotationId`, `JobId`, `ConversationId`, `TurnId`, `RunId`, `CallId`, `UserId`, `PrincipalDid`, `KbDid`. The spec's types carry them, so a property that holds an id is of its kind and one kind is not assignable to another. Each is made by its constructor (`resourceId`, `annotationId`, `jobId`, `conversationId`, `turnId`, `runId`, `callId`, `userId`, `principalDid`, and `kbDid` of a knowledge base's domain), which holds text to the kind's rule and throws a `TypeError` for text the rule refuses:

```typescript
import { resourceId, annotationId } from '@xynolog/core';

const resource = resourceId('5bcd259ab1464cf68a556bbad21f513f');
resourceId('https://kb.example/resources/5bcd259ab1464cf68a556bbad21f513f'); // throws: a URI is not an id
const annotation = annotationId('a-1');
// client.mark.delete(annotation, resource) does not compile
```

Each kind also has a guard (`isResourceId`, `isAnnotationId`, `isJobId`, `isConversationId`, `isTurnId`, `isRunId`, `isCallId`, `isUserId`, `isPrincipalDid`, `isKbDid`) that asks the same rule without throwing and narrows the text to the kind. Use it where text that is not an id is an ordinary answer, such as an address typed into a browser:

```typescript
import { isResourceId } from '@xynolog/core';

if (!isResourceId(params.id)) return notFound();
const descriptor = await client.browse.resource(params.id).fresh();
```

A resource is named by its `ResourceId` wherever it is named: an annotation target's `source`, a reference body's `source`, a bus frame's `scope`, and a description's `wasDerivedFrom`.

## Event Sourcing Types

The persisted event catalog — every event type written to the JSONL event log, discriminated on `type`:

```typescript
import type {
  PersistedEvent,
  PersistedEventType,
  EventOfType,
  EventInput,
  StoredEvent,
  EventMetadata,
  BodyOperation,
} from '@xynolog/core';
import { PERSISTED_EVENT_TYPES } from '@xynolog/core';

function handle(event: PersistedEvent) {
  if (event.type === 'mark:added') {
    // payload is narrowed to the AnnotationAdded payload
  }
}
```

`PERSISTED_EVENT_TYPES` is the runtime list of every persisted event type, generated with the catalog from the bus registry's `storedEvent` channels.
`CHANNEL_FACTS` gives, as the `payload` of its channel's `shape`, the component schema of the payload each carries (`CHANNEL_FACTS['mark:added'].shape.payload` is `'AnnotationAddedPayload'`).

## EventBus

The RxJS-based event bus, with a typed channel protocol:

```typescript
import { EventBus, ScopedEventBus } from '@xynolog/core';
import type { EventMap, EventName } from '@xynolog/core';
```

- **`EventBus` / `ScopedEventBus`** — framework-agnostic pub/sub over the unified `EventMap`
- **`CHANNEL_FACTS`** — what the bus registry says of each channel, by its name: what its payload is, the schema an emit on it is validated against, who may emit it, who hears it, and how it is delivered
- **`busLog`** — cross-wire bus observability
- **`setActiveTraceProvider`** — what answers the trace work runs in, as a W3C `TraceCarrier`; `@xynolog/observability` registers it when it loads, and `FaultyTransport`'s frames read it
- **`sendingTrace`** — the trace a message given a held job's trace is sent in (WORKER-CONTRACT T1): the active span when it is of that trace, and the job's trace otherwise; every transport, `FaultyTransport` too, sends in it
- **`setArrivalMarker`** — what marks the arrival of a frame a transport receives, its `bus.recv:{channel}` span, and gives the trace the frame is delivered in; `@xynolog/observability` registers it when it loads, and `FaultyTransport` marks each frame it carries with it

## Transport Contract

The interfaces every concrete transport must satisfy, plus the channel set transports bridge into a client's bus:

```typescript
import type { ITransport, IContentTransport, IGatewayOperations, ConnectionState } from '@xynolog/core';
import { BRIDGED_CHANNELS } from '@xynolog/core';
```

`@xynolog/http-transport` implements these over HTTP + SSE.

## W3C Web Annotation Utilities

Pure functions for building and reading W3C Annotations:

```typescript
import {
  reconcile,
  annotationOfSpan,
  annotationOfResource,
  getBodySource,
  getTargetSelector,
  getExactText,
  isHighlight,
  isReference,
  isComment,
} from '@xynolog/core';
```

Selector helpers cover text position, text quote, SVG, and a rectangle on a page of a PDF (`getTextPositionSelector`, `getSvgSelector`, `parseSvgSelector`, `pdfFragment`, …).

## Anchoring

Re-anchor annotations after content edits — fuzzy text matching plus a render-time strategy that combines position and quote selectors with confidence scoring:

```typescript
import {
  anchorAnnotation,
  textOffsets,
} from '@xynolog/core';
```

Every position these take or answer is an **offset**: it counts Unicode code
points from the start of the text, as a `TextPositionSelector` does. A
JavaScript string is indexed in UTF-16 code units, where a character outside
the Basic Multilingual Plane is two, so a caller that slices a string or hands
a position to something that indexes one converts with `textOffsets(text)`:
`indexAt(offset)` going in, `offsetAt(index)` coming out.

## PDF anchoring

Text paired with the geometry that indexes it, and the inverse pair that reads
it in either direction. Pure arithmetic over plain data — this is what *reasons
over* a coordinate map; producing one (text layer, OCR) is the job of a
[worker](https://github.com/xynolog/protocol/blob/main/contract/WORKER-SERVICE.md).

```typescript
import { locate, textUnder, type AnchoredText } from '@xynolog/core';

// A model quoted text; find its geometry. One rect per line. The span is two
// offsets into anchored.text, in code points, as each item's start and end are.
const { rects } = locate(anchored, match.start, match.end);

// A person drew a box; find its text. '' when it covers no words.
const quote = textUnder(anchored, pdfCoordinate);
```

A rectangle is kept in an annotation as a `FragmentSelector`, which
`pdfFragment` writes and `pdfRectangle` reads:

```typescript
import { pdfFragment, pdfRectangle } from '@xynolog/core';

// { type: 'FragmentSelector', conformsTo: …, value: 'page=3&viewrect=72,700.5,240,12' }
const selector = pdfFragment({ page: 3, x: 72, y: 700.5, width: 240, height: 12 });

// The same rectangle, or null where a selector finds none on a page of a PDF.
const rectangle = pdfRectangle(selector);
```

`pdfFragment` throws a `RangeError` for a rectangle that no reader would find:
one on a page that is no whole number from 1, or with a number that is not
finite.

Coordinates are PDF points, origin bottom-left, Y increasing upward; the flip to
canvas pixels happens in the browser. `textUnder` counts a word as covered at
`RUN_COVERAGE_THRESHOLD` (50%) of its area rather than on any intersection —
with ~2pt of headroom between lines, a hand-drawn box that overshoots by less
than the height of a comma would otherwise pull in its neighbours.

The anchored text of a file such as a PDF is another of its resource's files.
`browse.resourceAnchoredText`, of `@xynolog/sdk`, asks the knowledge base for it.
`getAnchoredTextChecksum` finds it in the resource's description, for a program
that has to know which it is without reading it, and `unpackAnchoredText` reads
its bytes:

```typescript
import { getAnchoredTextChecksum, unpackAnchoredText } from '@xynolog/core';

// Its checksum, or why there is none: `not-yet` where nobody has added the text
// of what the resource now shows, `no-map` where its media type has no such text.
const checksum = getAnchoredTextChecksum(resource);

// The text with its items, or the decline of whoever read the file and found none.
const answer = unpackAnchoredText(bytes);
```

See **[ANCHORING.md](https://github.com/xynolog/docs/blob/main/architecture/ANCHORING.md)** for how a map is derived,
stored, served, and turned into a selector.

## DID Utilities

A knowledge base's own identity, from its committed `site.domain`:

```typescript
import { kbDid, kbResource } from '@xynolog/core';

kbDid('example.com:kb');       // => 'did:web:example.com:kb', a KbDid
kbResource('example.com:kb');  // => 'https://example.com/kb', the audience its tokens carry
```

`kbDid` throws a `TypeError` for a domain no did can hold, as the `KbDid` kind's rule refuses it.

A principal's DID is not made here: the gateway mints it from the token it verified, and the record
reads its kind (`protocol/specs/src/principals/cases.json`, `protocol/specs/src/principals/kind-cases.json`).

## Error Classes

`XynologError` is the base of every Xynolog error, with optional `details`: `BusRequestError` and `TransportError` here, `APIError` (a `TransportError`) in `@xynolog/http-transport`, `XynologSessionError` and `UnknownKbError` in `@xynolog/sdk`. An error that carries a code declares it, typed by its vocabulary; one that is a caller's mistake, such as `UnknownKbError`, carries none. `errorCodeOf(error)` reads the code of any that carries one, and `requestFailureCode(error)` a failed request's, a `RequestFailureCode`:

```typescript
import { XynologError, BusRequestError, errorCodeOf } from '@xynolog/core';

try {
  await request();
} catch (error) {
  if (error instanceof BusRequestError && error.code === 'bus.timeout') retry();
  else if (error instanceof XynologError) report(errorCodeOf(error), error.details);
}
```

## Type Guards & Validation

```typescript
import { isString, isObject, isArray, isNumber, validateData, isValidEmail } from '@xynolog/core';

if (isObject(value) && isString(value.name)) {
  // TypeScript knows value is a record, and value.name a string
}
```

## Resource & Misc Utilities

- **ResourceDescriptor accessors** — `getResourceId`, `getPrimaryRepresentation`, `getPrimaryMediaType`, `getResourceEntityTypes`, `isArchived`, `decodeRepresentation`, …
- **Locales** — `LOCALES`, `LOCALE_CODES`, `formatLocaleDisplay`
- **Media types** — `MEDIA_TYPES` capability registry keyed by the spec's `SupportedMediaType` enum (render / anchoring / text source / authorable per type), generated from `protocol/specs/src/media-types/registry.json`, with `capabilitiesOf`, `textSourceOf`, `yieldsGeometryOf`, `derivesTextOf`, `mediaTypeForExtension`, `baseMediaType`, …
- **Text encoding** — `decodeWithCharset`
- **Text context** — `extractContext`
- **SVG** — `createSvgSelector`, `parseSvgSelector`, `scaleSvgToNative`
- **IDs** — `uuidV4`
