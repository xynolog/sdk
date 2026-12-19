// Generated from the services' tables of protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/service_texts/typescript.ml)

/**
 * A resource's event stream: a directory of event files. Its path in its tree,
 * `/`-separated.
 *
 * protocol/specs/src/archivist/layout.json, /eventStream/path.
 */
export function archivistLayoutEventStreamPath(placeholders: {
  readonly shard: string;
  readonly resourceId: string;
}): string {
  return `.xynolog/events/${placeholders.shard}/${placeholders.resourceId}`;
}

/**
 * The files of a stream. A file's name, `{number}` its number in `digits`
 * decimal digits.
 *
 * protocol/specs/src/archivist/layout.json, /eventFile/name.
 */
export function archivistLayoutEventFileName(placeholders: {
  readonly number: number;
}): string {
  return `events-${String(placeholders.number).padStart(6, '0')}.jsonl`;
}

/**
 * A resource's view, in the state directory. Its path in its tree,
 * `/`-separated.
 *
 * protocol/specs/src/archivist/layout.json, /view/path.
 */
export function archivistLayoutViewPath(placeholders: {
  readonly shard: string;
  readonly resourceId: string;
}): string {
  return `resources/${placeholders.shard}/${placeholders.resourceId}.json`;
}

/**
 * An entry of the storage-uri index, which names the resource whose content is
 * at a storage URI. Its path in its tree, `/`-separated.
 *
 * protocol/specs/src/archivist/layout.json, /storageUriIndex/path.
 */
export function archivistLayoutStorageUriIndexPath(placeholders: {
  readonly shard: string;
  readonly uriHash: string;
}): string {
  return `projections/storage-uri/${placeholders.shard}/${placeholders.uriHash}.json`;
}

/**
 * An entry of the anchored-text store, keyed by the checksum of the content it
 * was extracted from. Its path in its tree, `/`-separated.
 *
 * protocol/specs/src/archivist/layout.json, /anchoredTextEntry/path.
 */
export function archivistLayoutAnchoredTextEntryPath(placeholders: {
  readonly shard: string;
  readonly contentChecksum: string;
}): string {
  return `${placeholders.shard}/${placeholders.contentChecksum}.json`;
}

/**
 * The working tree commits no `.xynolog/config.yaml`, so it declares no
 * `site.domain` (step 3).
 *
 * protocol/specs/src/archivist/messages.json, /boot/0/refusal.
 */
export function archivistMessagesBootNoProjectFile(): string {
  return 'The knowledge base commits no .xynolog/config.yaml, so declares no site.domain: it is the identity this knowledge base acts under, and the audience it accepts tokens for';
}

/**
 * The project file says `git.sync` is true, and git cannot be run in the root
 * or says it is not inside a work tree (step 6): `{root}` is the document's
 * `root`, and `{why}` git's or the system's reason, which varies.
 *
 * protocol/specs/src/archivist/messages.json, /boot/1/refusal.
 */
export function archivistMessagesBootNotACheckout(placeholders: {
  readonly root: string;
  readonly why: string;
}): string {
  return `The knowledge base's project file says git.sync is true, and ${placeholders.root} is not a git checkout (${placeholders.why}). Make it one (git init), or set git.sync to false.`;
}

/**
 * The gateway does not answer its protected-resource metadata (step 5):
 * `{gateway}` is the document's `gatewayUrl`, and `{reason}` why, which varies.
 *
 * protocol/specs/src/archivist/messages.json, /boot/2/refusal.
 */
export function archivistMessagesBootGatewaySilent(placeholders: {
  readonly gateway: string;
  readonly reason: string;
}): string {
  return `The gateway at ${placeholders.gateway} did not say which knowledge base it serves (/.well-known/oauth-protected-resource): ${placeholders.reason}`;
}

/**
 * The gateway serves another knowledge base than the tree (step 5): `{gateway}`
 * is the document's `gatewayUrl`, `{served}` the `resource` its metadata names,
 * `{root}` the document's `root`, `{tree}` the tree's audience
 * (`https://<domain>`, each `:` written `/`), and `{did}` the tree's DID.
 *
 * protocol/specs/src/archivist/messages.json, /boot/3/refusal.
 */
export function archivistMessagesBootGatewayElsewhere(placeholders: {
  readonly gateway: string;
  readonly served: string;
  readonly root: string;
  readonly tree: string;
  readonly did: string;
}): string {
  return `The gateway at ${placeholders.gateway} serves ${placeholders.served}, and the tree at ${placeholders.root} is ${placeholders.tree} (${placeholders.did})`;
}

/**
 * A reply whose JSON is larger than a bus message may be: `{bytes}` is its size
 * in bytes, and `{maxBodyBytes}` `POST /bus/emit`'s
 * `x-xynolog-limits.maxBodyBytes` in the gateway's API.
 *
 * protocol/specs/src/archivist/messages.json, /unsent/0/message.
 */
export function archivistMessagesUnsentTooLarge(placeholders: {
  readonly bytes: string;
  readonly maxBodyBytes: string;
}): string {
  return `The answer could not be sent: it is ${placeholders.bytes} bytes, and a bus message may be ${placeholders.maxBodyBytes}`;
}

/**
 * Any other reply that cannot be sent, once the transport gives up: `{why}` is
 * why, which varies.
 *
 * protocol/specs/src/archivist/messages.json, /unsent/1/message.
 */
export function archivistMessagesUnsentNotSent(placeholders: {
  readonly why: string;
}): string {
  return `The answer could not be sent: ${placeholders.why}`;
}

/**
 * A sender holding the worker role whose command cites no `jobId`.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/0/message.
 */
export function archivistMessagesRefusalsUncitedWorker(placeholders: {
  readonly channel: string;
}): string {
  return `${placeholders.channel} refused: a worker-role emitter must cite the job it fulfils in \`jobId\``;
}

/**
 * A command citing a job that the log of the resource it is checked against
 * holds no `job:assigned` of, and that did not make the resource: `{jobId}` is
 * the cited job, and `{resourceId}` that resource.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/1/message.
 */
export function archivistMessagesRefusalsUnassignedJob(placeholders: {
  readonly channel: string;
  readonly jobId: string;
  readonly resourceId: string;
}): string {
  return `${placeholders.channel} refused: cites job ${placeholders.jobId}, but the log of ${placeholders.resourceId} holds no assignment of it, and the job did not make it`;
}

/**
 * A command citing a job whose recorded holder is not its sender: `{jobId}` is
 * the cited job, `{holder}` the assignment's `holder` or the sender of the
 * `yield:created` the job made, and `{writer}` the command's sender.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/2/message.
 */
export function archivistMessagesRefusalsNotTheHolder(placeholders: {
  readonly channel: string;
  readonly jobId: string;
  readonly holder: string;
  readonly writer: string;
}): string {
  return `${placeholders.channel} refused: job ${placeholders.jobId}'s recorded holder is ${placeholders.holder}, not the writer ${placeholders.writer}`;
}

/**
 * A `yield:create` that cites a job and names no `generatedFrom.resourceId`.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/3/message.
 */
export function archivistMessagesRefusalsSourcelessCreate(): string {
  return 'yield:create refused: a create citing a job must name the source resource its job was assigned on (generatedFrom.resourceId)';
}

/**
 * A `yield:create` whose `generator` is a list.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/4/message.
 */
export function archivistMessagesRefusalsMultiAgentCreate(): string {
  return 'yield:create refused: a multi-agent generator is not supported; derivation binds one generator to the executor';
}

/**
 * A supplied generator that is not the command's sender: `{generator}` is the
 * generator's `@id`, and `{executor}` the sender.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/5/message.
 */
export function archivistMessagesRefusalsGeneratorNotExecutor(placeholders: {
  readonly channel: string;
  readonly generator: string;
  readonly executor: string;
}): string {
  return `${placeholders.channel} refused: generator ${placeholders.generator} is not the executor ${placeholders.executor}`;
}

/**
 * A supplied generator from a sender that is not software: `{executor}` is the
 * sender.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/6/message.
 */
export function archivistMessagesRefusalsExecutorNotSoftware(placeholders: {
  readonly channel: string;
  readonly executor: string;
}): string {
  return `${placeholders.channel} refused: a generator was supplied, but the executor ${placeholders.executor} is not software`;
}

/**
 * An annotation that arrives with a `creator`: `{annotationId}` is its `id`.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/7/message.
 */
export function archivistMessagesRefusalsAnnotationWithCreator(placeholders: {
  readonly channel: string;
  readonly annotationId: string;
}): string {
  return `${placeholders.channel} refused: \`creator\` on annotation ${placeholders.annotationId} is derived by the knowledge base, never sent`;
}

/**
 * An annotation whose `generator` is a list: `{annotationId}` is its `id`.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/8/message.
 */
export function archivistMessagesRefusalsMultiAgentAnnotation(placeholders: {
  readonly channel: string;
  readonly annotationId: string;
}): string {
  return `${placeholders.channel} refused: annotation ${placeholders.annotationId} carries a multi-agent generator; derivation binds one generator to the executor`;
}

/**
 * A target whose resource's content cannot be annotated: `{mediaType}` is its
 * media type.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/9/message.
 */
export function archivistMessagesRefusalsNotAnnotatable(placeholders: {
  readonly mediaType: string;
}): string {
  return `"${placeholders.mediaType}" cannot be annotated`;
}

/**
 * A storage URI that does not begin `file://`: `{uri}` is the URI.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/10/message.
 */
export function archivistMessagesRefusalsStorageUriScheme(placeholders: {
  readonly uri: string;
}): string {
  return `Invalid storage URI (must start with file://): ${placeholders.uri}`;
}

/**
 * A storage URI naming a place outside the working tree: `{uri}` is the URI.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/11/message.
 */
export function archivistMessagesRefusalsStorageUriOutside(placeholders: {
  readonly uri: string;
}): string {
  return `Invalid storage URI (must name a file inside the working tree): ${placeholders.uri}`;
}

/**
 * Content registered whose file is not the checksum expected: `{uri}` is the
 * URI, `{expected}` the first 8 characters of the checksum expected, and
 * `{actual}` the first 8 of the file's.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/12/message.
 */
export function archivistMessagesRefusalsChecksumMismatch(placeholders: {
  readonly uri: string;
  readonly expected: string;
  readonly actual: string;
}): string {
  return `Checksum mismatch for ${placeholders.uri}: expected ${placeholders.expected}... but got ${placeholders.actual}...
The file on disk differs from the recorded checksum. Has it been modified since staging?`;
}

/**
 * A `mark:unarchive` naming a storage URI with no file at it: `{uri}` is the
 * URI.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/13/message.
 */
export function archivistMessagesRefusalsUnarchiveWithoutFile(placeholders: {
  readonly uri: string;
}): string {
  return `Cannot unarchive: file not found at ${placeholders.uri}`;
}

/**
 * Types to add that are not in the vocabulary: `{types}` is each that is not,
 * in the order the command names them, joined by `, `.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/14/message.
 */
export function archivistMessagesRefusalsEntityTypeNotRegistered(placeholders: {
  readonly types: string;
}): string {
  return `Entity type not registered: ${placeholders.types}`;
}

/**
 * A resource the Archivist holds no view of, one with no events; and, for
 * `mark:create-request`, a target whose resource's view holds no
 * representation, so names no media type to annotate.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/15/message.
 */
export function archivistMessagesRefusalsResourceNotFound(): string {
  return 'Resource not found';
}

/**
 * An annotation the resource's view does not hold.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/16/message.
 */
export function archivistMessagesRefusalsAnnotationNotFound(): string {
  return 'Annotation not found';
}

/**
 * A path outside the working tree.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/17/message.
 */
export function archivistMessagesRefusalsPathEscapes(): string {
  return 'path escapes project root';
}

/**
 * A path of the working tree that is not there.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/18/message.
 */
export function archivistMessagesRefusalsPathNotFound(): string {
  return 'path not found';
}

/**
 * A token asked for a resource with no view.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/19/message.
 */
export function archivistMessagesRefusalsCloneSourceNotFound(): string {
  return 'Resource not found';
}

/**
 * A token asked for a resource whose content is not in the working tree.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/20/message.
 */
export function archivistMessagesRefusalsCloneContentNotFound(): string {
  return 'Resource content not found';
}

/**
 * A token the Archivist did not issue, or has forgotten or spent.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/21/message.
 */
export function archivistMessagesRefusalsInvalidToken(): string {
  return 'Invalid or expired token';
}

/**
 * A token issued more than fifteen minutes before.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/22/message.
 */
export function archivistMessagesRefusalsTokenExpired(): string {
  return 'Token expired';
}

/**
 * A token whose resource is no longer held.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/23/message.
 */
export function archivistMessagesRefusalsTokenSourceNotFound(): string {
  return 'Source resource not found';
}

/**
 * A listing of the log's streams that failed.
 *
 * protocol/specs/src/archivist/messages.json, /http/0/error.
 */
export function archivistMessagesHttpStreamListingFailed(): string {
  return 'stream listing failed';
}

/**
 * A `fromSequence` that is not an integer of at least 1 in decimal digits, or
 * an id that is not one.
 *
 * protocol/specs/src/archivist/messages.json, /http/1/error.
 */
export function archivistMessagesHttpEventsBadRequest(): string {
  return 'resourceId path segment and integer fromSequence >= 1 are required';
}

/**
 * A read of the stream that failed.
 *
 * protocol/specs/src/archivist/messages.json, /http/2/error.
 */
export function archivistMessagesHttpEventReadFailed(): string {
  return 'event read failed';
}

/**
 * A file missing from the working tree.
 *
 * protocol/specs/src/archivist/messages.json, /http/3/error.
 */
export function archivistMessagesHttpContentReadFailed(): string {
  return 'content read failed';
}

/**
 * No view of the resource: `{id}` is the path's id.
 *
 * protocol/specs/src/archivist/messages.json, /http/4/error.
 */
export function archivistMessagesHttpContentNoResource(placeholders: {
  readonly id: string;
}): string {
  return `Resource not found: ${placeholders.id}`;
}

/**
 * A view with no storage URI: `{id}` is the path's id.
 *
 * protocol/specs/src/archivist/messages.json, /http/5/error.
 */
export function archivistMessagesHttpContentNoRepresentation(placeholders: {
  readonly id: string;
}): string {
  return `Resource representation not found: no storageUri for ${placeholders.id}`;
}

/**
 * A resource with no events.
 *
 * protocol/specs/src/archivist/messages.json, /http/6/error.
 */
export function archivistMessagesHttpJsonldNotFound(): string {
  return 'Resource not found';
}

/**
 * No view of the resource, or an id that is not one.
 *
 * protocol/specs/src/archivist/messages.json, /http/7/error.
 */
export function archivistMessagesHttpAnnotationsNotFound(): string {
  return 'Resource not found';
}

/**
 * A read of the store that failed.
 *
 * protocol/specs/src/archivist/messages.json, /http/8/error.
 */
export function archivistMessagesHttpAnchoredTextReadFailed(): string {
  return 'anchored-text read failed';
}

/**
 * A body that is not an AnchoredTextWrite: `{why}` is why, which varies.
 *
 * protocol/specs/src/archivist/messages.json, /http/9/error.
 */
export function archivistMessagesHttpAnchoredTextNotAWrite(placeholders: {
  readonly why: string;
}): string {
  return `The body is no AnchoredTextWrite: ${placeholders.why}`;
}

/**
 * No view of the resource, or an id that is not one.
 *
 * protocol/specs/src/archivist/messages.json, /http/10/error.
 */
export function archivistMessagesHttpAnchoredTextWriteNotFound(): string {
  return 'Resource not found';
}

/**
 * No view of the resource, or an id that is not one.
 *
 * protocol/specs/src/archivist/messages.json, /http/11/error.
 */
export function archivistMessagesHttpAnchoredTextStoredNotFound(): string {
  return 'Resource not found';
}

/**
 * No entry stored for the resource's content under the stamp stated.
 *
 * protocol/specs/src/archivist/messages.json, /http/12/error.
 */
export function archivistMessagesHttpAnchoredTextNoEntry(): string {
  return 'No entry is stored for this content';
}

/**
 * An upload without `Xynolog-Principal`.
 *
 * protocol/specs/src/archivist/messages.json, /http/13/error.
 */
export function archivistMessagesHttpUploadUnattributed(): string {
  return 'Xynolog-Principal is required: the record attributes every resource to someone';
}

/**
 * A body that is not `multipart/form-data`.
 *
 * protocol/specs/src/archivist/messages.json, /http/14/error.
 */
export function archivistMessagesHttpUploadNotMultipart(): string {
  return 'The body is not multipart/form-data';
}

/**
 * A `format` whose media type is not one Xynolog knows: `{type}` is the media
 * type.
 *
 * protocol/specs/src/archivist/messages.json, /http/15/error.
 */
export function archivistMessagesHttpUploadUnsupportedMedia(placeholders: {
  readonly type: string;
}): string {
  return `Unsupported media type: ${placeholders.type}`;
}

/**
 * An `Idempotency-Key` whose resource was recorded from other fields or other
 * bytes, a copy's key sent with no clone token, or a new resource's sent with
 * one.
 *
 * protocol/specs/src/archivist/messages.json, /http/16/error.
 */
export function archivistMessagesHttpUploadKeyReused(): string {
  return 'This Idempotency-Key names a resource recorded from other fields or other bytes';
}

/**
 * A record that is refused: `{refusal}` is the refusal's message, as `refusals`
 * states it for `yield:create`, or `yield:clone-create` with a clone token.
 *
 * protocol/specs/src/archivist/messages.json, /http/17/error.
 */
export function archivistMessagesHttpUploadRefused(placeholders: {
  readonly refusal: string;
}): string {
  return `${placeholders.refusal}`;
}

/**
 * A line of the log that is not an event, found when the views are rebuilt:
 * `{path}` is its event file's path, and `{line}` its line number, counted from
 * 1.
 *
 * protocol/specs/src/archivist/messages.json, /logged/0/fields/what.
 */
export function archivistMessagesLoggedNotAnEventFieldsWhat(placeholders: {
  readonly path: string;
  readonly line: string;
}): string {
  return `${placeholders.path} line ${placeholders.line} is not an event`;
}

/**
 * A `job:create` with no `_userId` (check 1). The gateway stamps `_userId` on
 * every frame it accepts, so only a frame that reached the bus around it is
 * refused so.
 *
 * protocol/specs/src/dispatcher/messages.json, /refusals/0/message.
 */
export function dispatcherMessagesRefusalsCreateWithoutUser(): string {
  return '_userId is required (injected by bus gateway)';
}

/**
 * A `mark` linking job, or a `yield` job, naming entity types that are not
 * registered (checks 2 and 5): `{types}` is each that is not, in the order the
 * job names them, joined by `, `.
 *
 * protocol/specs/src/dispatcher/messages.json, /refusals/1/message.
 */
export function dispatcherMessagesRefusalsEntityTypeNotRegistered(placeholders: {
  readonly types: string;
}): string {
  return `Entity type not registered: ${placeholders.types}`;
}

/**
 * A `mark` tagging job whose `schemaId` names no registered tag schema (check
 * 3): `{schemaId}` is the `schemaId`.
 *
 * protocol/specs/src/dispatcher/messages.json, /refusals/2/message.
 */
export function dispatcherMessagesRefusalsTagSchemaNotRegistered(placeholders: {
  readonly schemaId: string;
}): string {
  return `Tag schema not registered: ${placeholders.schemaId}`;
}

/**
 * A `yield` job given parameters GenerationJobParams does not name (check 4):
 * `{params}` is each, in the order the job gives them, joined by `, `.
 *
 * protocol/specs/src/dispatcher/messages.json, /refusals/3/message.
 */
export function dispatcherMessagesRefusalsYieldParameter(placeholders: {
  readonly params: string;
}): string {
  return `a yield job takes no parameter ${placeholders.params}`;
}

/**
 * A `job:claim` whose `_roles` does not hold the worker role, checked before
 * the queue is consulted.
 *
 * protocol/specs/src/dispatcher/messages.json, /refusals/4/message.
 */
export function dispatcherMessagesRefusalsNotAWorker(): string {
  return 'job:claim refused: the caller is not a worker for this knowledge base';
}

/**
 * A `job:claim` from a worker that no pending job matches: a decline, not an
 * error.
 *
 * protocol/specs/src/dispatcher/messages.json, /refusals/5/message.
 */
export function dispatcherMessagesRefusalsNonePending(): string {
  return 'No pending job matches the claim';
}

/**
 * A `job:claim` from a worker with no `_userId`, checked after the transition,
 * which leaves the job `running`. The gateway stamps `_userId` on every frame
 * it accepts, so only a frame that reached the bus around it is refused so.
 *
 * protocol/specs/src/dispatcher/messages.json, /refusals/6/message.
 */
export function dispatcherMessagesRefusalsClaimWithoutUser(): string {
  return 'job:claim missing _userId (gateway injection)';
}

/**
 * A `job:status-requested` naming a job the queue holds no record of: never
 * created, or deleted by retention.
 *
 * protocol/specs/src/dispatcher/messages.json, /refusals/7/message.
 */
export function dispatcherMessagesRefusalsJobNotFound(): string {
  return 'Job not found';
}

/**
 * The dead-worker sweep's, for a running job with no write for
 * `staleRunningMs`: `{minutes}` is `staleRunningMs` divided by 60000, as the
 * shortest decimal that reads back as that number, with no `.0` when it is
 * whole.
 *
 * protocol/specs/src/dispatcher/messages.json, /errors/0/error.
 */
export function dispatcherMessagesErrorsPresumedDead(placeholders: {
  readonly minutes: string;
}): string {
  return `worker presumed dead — no progress within ${placeholders.minutes} minutes`;
}

/**
 * Its claims beside `iat` and `exp`, each filled as the table says.
 *
 * protocol/specs/src/gateway/media-token.json, /claims/iss.
 */
export function gatewayMediaTokenClaimsIss(placeholders: {
  readonly domain: string;
}): string {
  return `${placeholders.domain}`;
}

/**
 * Its claims beside `iat` and `exp`, each filled as the table says.
 *
 * protocol/specs/src/gateway/media-token.json, /claims/sub.
 */
export function gatewayMediaTokenClaimsSub(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A protected operation, asked with no credential: no `Authorization` header, a
 * scheme that is not `Bearer`, a `Bearer` with no token, or a media token
 * anywhere it is not accepted.
 *
 * protocol/specs/src/gateway/messages.json, /messages/0/error.
 */
export function gatewayMessagesMessagesNoCredential(): string {
  return 'Unauthorized';
}

/**
 * A bearer token the gateway does not accept.
 *
 * protocol/specs/src/gateway/messages.json, /messages/1/error.
 */
export function gatewayMessagesMessagesRefusedToken(): string {
  return 'Invalid token';
}

/**
 * A media token `GET /api/resources/{id}` does not accept: expired, of another
 * knowledge base, of another resource, or not one.
 *
 * protocol/specs/src/gateway/messages.json, /messages/2/error.
 */
export function gatewayMessagesMessagesRefusedMediaToken(): string {
  return 'Invalid media token';
}

/**
 * Any of the 401s above, once the refusals its holder has had have used their
 * allowance.
 *
 * protocol/specs/src/gateway/messages.json, /messages/3/error.
 */
export function gatewayMessagesMessagesRefusalRate(): string {
  return "The credential was refused, and its holder's refused requests have used their allowance";
}

/**
 * An operation whose body is JSON, given one that is not.
 *
 * protocol/specs/src/gateway/messages.json, /messages/4/error.
 */
export function gatewayMessagesMessagesNotJson(): string {
  return 'The body is not JSON';
}

/**
 * An operation that requires an `Idempotency-Key`, asked without one.
 *
 * protocol/specs/src/gateway/messages.json, /messages/5/error.
 */
export function gatewayMessagesMessagesNoIdempotencyKey(): string {
  return 'The request carries no Idempotency-Key';
}

/**
 * An `Idempotency-Key` with a character that is not visible ASCII.
 *
 * protocol/specs/src/gateway/messages.json, /messages/6/error.
 */
export function gatewayMessagesMessagesIdempotencyKeyNotText(): string {
  return 'The Idempotency-Key is not text: only visible ASCII characters';
}

/**
 * An `Idempotency-Key` shorter or longer than its parameter allows:
 * `{minLength}` and `{maxLength}` are its schema's.
 *
 * protocol/specs/src/gateway/messages.json, /messages/7/error.
 */
export function gatewayMessagesMessagesIdempotencyKeyLength(placeholders: {
  readonly minLength: string;
  readonly maxLength: string;
}): string {
  return `The Idempotency-Key must be ${placeholders.minLength} to ${placeholders.maxLength} characters`;
}

/**
 * An emit on a channel the bus registry does not register: `{channel}` is the
 * one it named.
 *
 * protocol/specs/src/gateway/messages.json, /messages/8/error.
 */
export function gatewayMessagesMessagesUnknownChannel(placeholders: {
  readonly channel: string;
}): string {
  return `Unknown channel: ${placeholders.channel}`;
}

/**
 * An emit on a channel no principal may emit through the gateway: one that
 * never leaves a process, or one the gateway publishes itself (the bus
 * registry's `mayEmit`). `{channel}` is the one it named.
 *
 * protocol/specs/src/gateway/messages.json, /messages/9/error.
 */
export function gatewayMessagesMessagesNotEmitted(placeholders: {
  readonly channel: string;
}): string {
  return `${placeholders.channel} is not emitted through the gateway`;
}

/**
 * An emit on a channel only a principal holding a role may emit, by one whose
 * token does not carry it (the bus registry's `mayEmit`): `{channel}` is the
 * channel, and `{role}` the role.
 *
 * protocol/specs/src/gateway/messages.json, /messages/10/error.
 */
export function gatewayMessagesMessagesEmitForbidden(placeholders: {
  readonly role: string;
  readonly channel: string;
}): string {
  return `Only a principal holding ${placeholders.role} may emit ${placeholders.channel}`;
}

/**
 * An emit whose payload its channel's schema refuses: `{channel}` is the
 * channel, and `{problems}` each refusal, as `<the member's JSON Pointer, or
 * root>: <the refusal>`, joined by `; `.
 *
 * protocol/specs/src/gateway/messages.json, /messages/11/error.
 */
export function gatewayMessagesMessagesInvalidPayload(placeholders: {
  readonly channel: string;
  readonly problems: string;
}): string {
  return `Invalid payload for ${placeholders.channel}: ${placeholders.problems}`;
}

/**
 * An emit that carries a `correlationId` and no `clientId`: `{channel}` is its
 * channel.
 *
 * protocol/specs/src/gateway/messages.json, /messages/12/error.
 */
export function gatewayMessagesMessagesCorrelationWithoutClient(placeholders: {
  readonly channel: string;
}): string {
  return `clientId is required to emit ${placeholders.channel} with a correlationId`;
}

/**
 * A subscription with no global channel and no scoped entry.
 *
 * protocol/specs/src/gateway/messages.json, /messages/13/error.
 */
export function gatewayMessagesMessagesNoSubscription(): string {
  return 'At least one global channel or scoped entry is required';
}

/**
 * A subscription whose `scoped` names one scope twice: `{scope}` is that scope.
 *
 * protocol/specs/src/gateway/messages.json, /messages/14/error.
 */
export function gatewayMessagesMessagesDuplicateScope(placeholders: {
  readonly scope: string;
}): string {
  return `duplicate scope "${placeholders.scope}" in matrix`;
}

/**
 * A path the gateway does not serve, or a method a path it serves does not
 * take.
 *
 * protocol/specs/src/gateway/messages.json, /messages/15/error.
 */
export function gatewayMessagesMessagesNotFound(): string {
  return 'Not found';
}

/**
 * A resource the knowledge base does not hold: an `{id}` that is no ResourceId,
 * one the Archivist holds no view of, or one whose bytes the Archivist answers
 * it does not hold the resource of.
 *
 * protocol/specs/src/gateway/messages.json, /messages/16/error.
 */
export function gatewayMessagesMessagesResourceNotFound(): string {
  return 'Resource not found';
}

/**
 * A resource the knowledge base holds, whose bytes the Archivist answers it
 * does not hold.
 *
 * protocol/specs/src/gateway/messages.json, /messages/17/error.
 */
export function gatewayMessagesMessagesRepresentationNotFound(): string {
  return 'Resource representation not found';
}

/**
 * An emit whose `correlationId` another client has claimed: `{correlationId}`
 * is it.
 *
 * protocol/specs/src/gateway/messages.json, /messages/18/error.
 */
export function gatewayMessagesMessagesCorrelationClaimed(placeholders: {
  readonly correlationId: string;
}): string {
  return `correlationId ${placeholders.correlationId} is already claimed`;
}

/**
 * A body larger than its operation's `maxBodyBytes`, which `{maxBodyBytes}` is.
 *
 * protocol/specs/src/gateway/messages.json, /messages/19/error.
 */
export function gatewayMessagesMessagesTooLarge(placeholders: {
  readonly maxBodyBytes: string;
}): string {
  return `The body is larger than ${placeholders.maxBodyBytes} bytes, this operation's maxBodyBytes`;
}

/**
 * An emit sent again under its `Idempotency-Key` with another body.
 *
 * protocol/specs/src/gateway/messages.json, /messages/20/error.
 */
export function gatewayMessagesMessagesIdempotencyKeyReused(): string {
  return 'This Idempotency-Key was first sent with another body';
}

/**
 * An emit past its principal's emit-rate bucket.
 *
 * protocol/specs/src/gateway/messages.json, /messages/21/error.
 */
export function gatewayMessagesMessagesEmitRate(): string {
  return "This principal's emits have used its bucket";
}

/**
 * A request on the bus past its client's unanswered requests: `{max}` is the
 * most it may hold.
 *
 * protocol/specs/src/gateway/messages.json, /messages/22/error.
 */
export function gatewayMessagesMessagesUnansweredRequests(placeholders: {
  readonly max: string;
}): string {
  return `client has ${placeholders.max} unanswered requests; retry when one settles`;
}

/**
 * A subscription past the streams its principal may hold.
 *
 * protocol/specs/src/gateway/messages.json, /messages/23/error.
 */
export function gatewayMessagesMessagesStreams(): string {
  return 'This principal holds as many streams as it may';
}

/**
 * A fault of the gateway's own; its log says what.
 *
 * protocol/specs/src/gateway/messages.json, /messages/24/error.
 */
export function gatewayMessagesMessagesInternal(): string {
  return 'Internal server error';
}

/**
 * A read or an upload the Archivist did not answer as its API states: it could
 * not be reached, it did not answer in time, it refused the gateway, or it
 * answered what its API does not; or the gateway could not get its own service
 * token to ask it with.
 *
 * protocol/specs/src/gateway/messages.json, /messages/25/error.
 */
export function gatewayMessagesMessagesContentStoreUnavailable(): string {
  return 'Content store unavailable';
}

/**
 * An emit, or anything that reads or writes a table the replicas share, while
 * the signal plane's broker is not connected.
 *
 * protocol/specs/src/gateway/messages.json, /messages/26/error.
 */
export function gatewayMessagesMessagesPlaneUnavailable(): string {
  return 'The signal plane is unavailable: its broker is not connected';
}

/**
 * A subscription past the queued bytes the gateway can hold.
 *
 * protocol/specs/src/gateway/messages.json, /messages/27/error.
 */
export function gatewayMessagesMessagesCapacity(): string {
  return 'The gateway holds as many queued bytes as it can';
}

/**
 * A request on the bus that no subscriber answers: `{channel}` is the request's
 * channel. Its payload carries no stamp.
 *
 * protocol/specs/src/gateway/messages.json, /failures/0/message.
 */
export function gatewayMessagesFailuresPeerUnavailable(placeholders: {
  readonly channel: string;
}): string {
  return `No subscriber for ${placeholders.channel}: the service that answers it is not connected`;
}

/**
 * The `WWW-Authenticate` of a 401. For a request that presents no credential.
 * The challenge. `{origin}` is the origin the Unauthorized response names:
 * `http://` and the request's `Host`, or, for a request that names none, the
 * gateway's `publicUrl`.
 *
 * protocol/specs/src/gateway/messages.json, /challenges/noCredential.
 */
export function gatewayMessagesChallengesNoCredential(placeholders: {
  readonly origin: string;
}): string {
  return `Bearer resource_metadata="${placeholders.origin}/.well-known/oauth-protected-resource"`;
}

/**
 * The `WWW-Authenticate` of a 401. For a request whose credential, a bearer
 * token or a media token, is refused. The challenge. `{origin}` is the origin
 * the Unauthorized response names: `http://` and the request's `Host`, or, for
 * a request that names none, the gateway's `publicUrl`.
 *
 * protocol/specs/src/gateway/messages.json, /challenges/refused.
 */
export function gatewayMessagesChallengesRefused(placeholders: {
  readonly origin: string;
}): string {
  return `Bearer error="invalid_token", resource_metadata="${placeholders.origin}/.well-known/oauth-protected-resource"`;
}

/**
 * A graph whose `type` is `memory`.
 *
 * protocol/specs/src/librarian/messages.json, /boot/4/refusal.
 */
export function librarianMessagesBootGraphInMemory(): string {
  return "graph.type is memory: a graph held in the librarian's own memory is not the graph the Weaver writes";
}

/**
 * A vector index whose `type` is `memory`.
 *
 * protocol/specs/src/librarian/messages.json, /boot/5/refusal.
 */
export function librarianMessagesBootVectorsInMemory(): string {
  return "vectors.type is memory: an index held in the librarian's own memory is not the index the Smelter writes";
}

/**
 * A `gather.settleTimeoutMs` that, with the milliseconds a gather can wait for
 * the graph (LIBRARIAN.md § The knowledge graph), is not less than
 * `heldJobStallMs` of definitions/tables/client/timing.ml: `{heldJobStallMs}`
 * is that, `{graphWaitMs}` the wait for the graph, and `{bound}` the first less
 * the second, each in decimal digits.
 *
 * protocol/specs/src/librarian/messages.json, /boot/6/refusal.
 */
export function librarianMessagesBootSettleTooLong(placeholders: {
  readonly bound: string;
  readonly graphWaitMs: string;
  readonly heldJobStallMs: string;
}): string {
  return `gather.settleTimeoutMs must be less than ${placeholders.bound}: with the ${placeholders.graphWaitMs} milliseconds a gather can wait for the graph, it is to end before a held job is called stalled (heldJobStallMs, ${placeholders.heldJobStallMs})`;
}

/**
 * `XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is unset or empty:
 * `{variable}` is the first of the two that is, in that order.
 *
 * protocol/specs/src/librarian/messages.json, /boot/7/refusal.
 */
export function librarianMessagesBootServiceAccountUnset(placeholders: {
  readonly variable: string;
}): string {
  return `${placeholders.variable} is not set in the librarian's environment: a librarian signs in as a service account`;
}

/**
 * A member of the document names a variable that is unset or empty: `{member}`
 * is that member, `graph.passwordEnv`, `embedding.apiKeyEnv`,
 * `vectors.tokenEnv`, `matcher.apiKeyEnv` or `gatherer.apiKeyEnv`.
 *
 * protocol/specs/src/librarian/messages.json, /boot/8/refusal.
 */
export function librarianMessagesBootSecretUnset(placeholders: {
  readonly member: string;
}): string {
  return `${placeholders.member} names a variable that is not set in the librarian's environment`;
}

/**
 * An actor whose provider always takes a key
 * (definitions/tables/inference/provider_keys.ml) names no variable for one by
 * its `apiKeyEnv`: `{actor}` is the actor, `matcher` or `gatherer`,
 * `{provider}` its provider, and `{refused}`
 * definitions/tables/worker/messages.ml's `factory` row `key-required`.
 *
 * protocol/specs/src/librarian/messages.json, /boot/9/refusal.
 */
export function librarianMessagesBootApiKeyUnnamed(placeholders: {
  readonly actor: string;
  readonly provider: string;
  readonly refused: string;
}): string {
  return `${placeholders.actor}.apiKeyEnv is not stated, and ${placeholders.actor}.engine.provider is ${placeholders.provider}: ${placeholders.refused}`;
}

/**
 * An actor whose client is made with what the model catalogue says of its
 * model, where the file `modelCatalogue` names cannot be read or states nothing
 * of the model: `{catalogue}` is `modelCatalogue`, `{actor}` the actor,
 * `matcher` or `gatherer`, and `{refused}`
 * definitions/tables/worker/messages.ml's `factory` row `catalogue-unreadable`
 * or `catalogue-lacks-model`.
 *
 * protocol/specs/src/librarian/messages.json, /boot/10/refusal.
 */
export function librarianMessagesBootCatalogueRefused(placeholders: {
  readonly catalogue: string;
  readonly actor: string;
  readonly refused: string;
}): string {
  return `modelCatalogue names ${placeholders.catalogue}, which does not serve the ${placeholders.actor}: ${placeholders.refused}`;
}

/**
 * An actor of a provider the implementation makes no client of: `{actor}` is
 * the actor, `matcher` or `gatherer`, `{provider}` its provider, and
 * `{refused}` definitions/tables/worker/messages.ml's `factory` row `not-made`.
 *
 * protocol/specs/src/librarian/messages.json, /boot/11/refusal.
 */
export function librarianMessagesBootProviderUnmade(placeholders: {
  readonly actor: string;
  readonly provider: string;
  readonly refused: string;
}): string {
  return `${placeholders.actor}.engine.provider is ${placeholders.provider}: ${placeholders.refused}`;
}

/**
 * A request whose payload is not its channel's (LIBRARIAN.md § What it
 * answers), answered or not: `{channel}` is the channel, and `{fault}` the
 * frame's first fault, in the words of
 * definitions/tables/client/fault_words.ml.
 *
 * protocol/specs/src/librarian/messages.json, /logged/0/fields/channel.
 */
export function librarianMessagesLoggedRequestMalformedFieldsChannel(placeholders: {
  readonly channel: string;
}): string {
  return `${placeholders.channel}`;
}

/**
 * A request whose payload is not its channel's (LIBRARIAN.md § What it
 * answers), answered or not: `{channel}` is the channel, and `{fault}` the
 * frame's first fault, in the words of
 * definitions/tables/client/fault_words.ml.
 *
 * protocol/specs/src/librarian/messages.json, /logged/0/fields/fault.
 */
export function librarianMessagesLoggedRequestMalformedFieldsFault(placeholders: {
  readonly fault: string;
}): string {
  return `${placeholders.fault}`;
}

/**
 * A signal it follows (definitions/tables/librarian/followed.ml) whose payload
 * is not its channel's: `{channel}` is the channel, and `{fault}` the frame's
 * first fault, in the words of definitions/tables/client/fault_words.ml.
 *
 * protocol/specs/src/librarian/messages.json, /logged/1/fields/channel.
 */
export function librarianMessagesLoggedSignalMalformedFieldsChannel(placeholders: {
  readonly channel: string;
}): string {
  return `${placeholders.channel}`;
}

/**
 * A signal it follows (definitions/tables/librarian/followed.ml) whose payload
 * is not its channel's: `{channel}` is the channel, and `{fault}` the frame's
 * first fault, in the words of definitions/tables/client/fault_words.ml.
 *
 * protocol/specs/src/librarian/messages.json, /logged/1/fields/fault.
 */
export function librarianMessagesLoggedSignalMalformedFieldsFault(placeholders: {
  readonly fault: string;
}): string {
  return `${placeholders.fault}`;
}

/**
 * A view that only adds to an answer and cannot be read (LIBRARIAN.md § What a
 * failed read does): `{resourceId}` is the resource it is the view of. `error`
 * says why.
 *
 * protocol/specs/src/librarian/messages.json, /logged/2/fields/resourceId.
 */
export function librarianMessagesLoggedViewUnreadFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A reference search (LIBRARIAN.md § Reference search) that had neighbours the
 * graph does not hold, or could not read, and the views do, so that each is
 * described from its view: `{count}` is how many, in decimal digits.
 *
 * protocol/specs/src/librarian/messages.json, /logged/4/fields/count.
 */
export function librarianMessagesLoggedNeighboursFromViewsFieldsCount(placeholders: {
  readonly count: string;
}): string {
  return `${placeholders.count}`;
}

/**
 * A reference search (LIBRARIAN.md § Reference search) that had resources the
 * vector index answered the graph does not hold, or could not read, and the
 * views do, so that each is described from its view: `{count}` is how many, in
 * decimal digits.
 *
 * protocol/specs/src/librarian/messages.json, /logged/5/fields/count.
 */
export function librarianMessagesLoggedVectorHitsFromViewsFieldsCount(placeholders: {
  readonly count: string;
}): string {
  return `${placeholders.count}`;
}

/**
 * A text search answered by meaning (LIBRARIAN.md § Text search) that had
 * resources on its page the graph does not hold, or could not read, and the
 * views do, so that each is described from its view: `{count}` is how many, in
 * decimal digits.
 *
 * protocol/specs/src/librarian/messages.json, /logged/6/fields/count.
 */
export function librarianMessagesLoggedTextHitsFromViewsFieldsCount(placeholders: {
  readonly count: string;
}): string {
  return `${placeholders.count}`;
}

/**
 * A text search the vector index answered (LIBRARIAN.md § Text search):
 * `{chunkHits}` is how many chunks it answered, `{resources}` how many
 * resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of
 * those are kept and are not, each in decimal digits. `topScore` and
 * `bottomScore` are the highest and the lowest score of those resources, each
 * null where there are none, and `floor` the semantic floor: three numbers.
 *
 * protocol/specs/src/librarian/messages.json, /logged/7/fields/chunkHits.
 */
export function librarianMessagesLoggedTextScoresFieldsChunkHits(placeholders: {
  readonly chunkHits: string;
}): string {
  return `${placeholders.chunkHits}`;
}

/**
 * A text search the vector index answered (LIBRARIAN.md § Text search):
 * `{chunkHits}` is how many chunks it answered, `{resources}` how many
 * resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of
 * those are kept and are not, each in decimal digits. `topScore` and
 * `bottomScore` are the highest and the lowest score of those resources, each
 * null where there are none, and `floor` the semantic floor: three numbers.
 *
 * protocol/specs/src/librarian/messages.json, /logged/7/fields/resources.
 */
export function librarianMessagesLoggedTextScoresFieldsResources(placeholders: {
  readonly resources: string;
}): string {
  return `${placeholders.resources}`;
}

/**
 * A text search the vector index answered (LIBRARIAN.md § Text search):
 * `{chunkHits}` is how many chunks it answered, `{resources}` how many
 * resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of
 * those are kept and are not, each in decimal digits. `topScore` and
 * `bottomScore` are the highest and the lowest score of those resources, each
 * null where there are none, and `floor` the semantic floor: three numbers.
 *
 * protocol/specs/src/librarian/messages.json, /logged/7/fields/aboveFloor.
 */
export function librarianMessagesLoggedTextScoresFieldsAboveFloor(placeholders: {
  readonly aboveFloor: string;
}): string {
  return `${placeholders.aboveFloor}`;
}

/**
 * A text search the vector index answered (LIBRARIAN.md § Text search):
 * `{chunkHits}` is how many chunks it answered, `{resources}` how many
 * resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of
 * those are kept and are not, each in decimal digits. `topScore` and
 * `bottomScore` are the highest and the lowest score of those resources, each
 * null where there are none, and `floor` the semantic floor: three numbers.
 *
 * protocol/specs/src/librarian/messages.json, /logged/7/fields/belowFloor.
 */
export function librarianMessagesLoggedTextScoresFieldsBelowFloor(placeholders: {
  readonly belowFloor: string;
}): string {
  return `${placeholders.belowFloor}`;
}

/**
 * A gather of a resource the views hold, and the graph did not come to hold
 * within the wait for it (LIBRARIAN.md § The two waits): `{resourceId}` is the
 * resource, and `{lastSequence}` the sequence number its view states, in
 * decimal digits.
 *
 * protocol/specs/src/librarian/messages.json, /logged/9/fields/resourceId.
 */
export function librarianMessagesLoggedGraphBehindFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A gather of a resource the views hold, and the graph did not come to hold
 * within the wait for it (LIBRARIAN.md § The two waits): `{resourceId}` is the
 * resource, and `{lastSequence}` the sequence number its view states, in
 * decimal digits.
 *
 * protocol/specs/src/librarian/messages.json, /logged/9/fields/lastSequence.
 */
export function librarianMessagesLoggedGraphBehindFieldsLastSequence(placeholders: {
  readonly lastSequence: string;
}): string {
  return `${placeholders.lastSequence}`;
}

/**
 * A gather of a resource whose bytes the Smelter decided nothing of within the
 * settle bound (LIBRARIAN.md § The two waits): `{resourceId}` is the resource.
 *
 * protocol/specs/src/librarian/messages.json, /logged/10/fields/resourceId.
 */
export function librarianMessagesLoggedIndexUnsettledFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A request for what refers to a resource, before anything is read
 * (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource,
 * and `{motivation}` the motivation the request names, or `all` where it names
 * none.
 *
 * protocol/specs/src/librarian/messages.json, /logged/11/fields/resourceId.
 */
export function librarianMessagesLoggedCitationsSoughtFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A request for what refers to a resource, before anything is read
 * (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource,
 * and `{motivation}` the motivation the request names, or `all` where it names
 * none.
 *
 * protocol/specs/src/librarian/messages.json, /logged/11/fields/motivation.
 */
export function librarianMessagesLoggedCitationsSoughtFieldsMotivation(placeholders: {
  readonly motivation: string;
}): string {
  return `${placeholders.motivation}`;
}

/**
 * A resource a page's annotations are on (LIBRARIAN.md § What refers to a
 * resource) that the graph does not hold, or could not read, and the views do:
 * `{resourceId}` is the resource.
 *
 * protocol/specs/src/librarian/messages.json, /logged/12/fields/resourceId.
 */
export function librarianMessagesLoggedCitingFromViewFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A resource a page's annotations are on that neither the graph nor a view that
 * can be read describes, so that its entries state no name (LIBRARIAN.md § What
 * refers to a resource): `{resourceId}` is the resource. Where its view could
 * not be read, `view-unread` is logged too.
 *
 * protocol/specs/src/librarian/messages.json, /logged/13/fields/resourceId.
 */
export function librarianMessagesLoggedCitingUndescribedFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * The one line the service writes to stderr, its refusal in place of
 * `{refusal}`, before it exits.
 *
 * protocol/specs/src/service-environment/boot-refusals.json, /line.
 */
export function serviceEnvironmentBootRefusalsLine(placeholders: {
  readonly refusal: string;
}): string {
  return `[fatal] ${placeholders.refusal}`;
}

/**
 * Started without `--config <path>` or `--config=<path>` naming a path.
 *
 * protocol/specs/src/service-environment/boot-refusals.json,
 * /refusals/0/refusal.
 */
export function serviceEnvironmentBootRefusalsRefusalsUnnamed(placeholders: {
  readonly service: string;
}): string {
  return `The ${placeholders.service}'s configuration document is not named: start it with --config <path>`;
}

/**
 * The path names no file the service can read: `{path}` is the path as it was
 * given, and `{reason}` the system's reason, which varies.
 *
 * protocol/specs/src/service-environment/boot-refusals.json,
 * /refusals/1/refusal.
 */
export function serviceEnvironmentBootRefusalsRefusalsUnreadable(placeholders: {
  readonly service: string;
  readonly path: string;
  readonly reason: string;
  readonly schema: string;
}): string {
  return `Cannot read the ${placeholders.service}'s configuration document at ${placeholders.path} (${placeholders.reason}). The launcher writes it; a ${placeholders.service} started another way is given one (${placeholders.schema} in protocol/specs/).`;
}

/**
 * The file is not JSON: `{path}` is the path as it was given, and `{reason}`
 * the parser's reason, which varies.
 *
 * protocol/specs/src/service-environment/boot-refusals.json,
 * /refusals/2/refusal.
 */
export function serviceEnvironmentBootRefusalsRefusalsNotJson(placeholders: {
  readonly path: string;
  readonly reason: string;
}): string {
  return `${placeholders.path} is not JSON: ${placeholders.reason}`;
}

/**
 * The document is not its schema's: `{path}` is the path as it was given, and
 * `{fault}` the document's first fault, named as a payload's is
 * (TRANSPORT-CONTRACT.md § Identity), in the words
 * definitions/tables/client/fault_words.ml says one in. A Gateway's `signal` of
 * `nats` with no `servers`, which its schema does not refuse, `lacks`
 * `signal.servers`.
 *
 * protocol/specs/src/service-environment/boot-refusals.json,
 * /refusals/3/refusal.
 */
export function serviceEnvironmentBootRefusalsRefusalsInvalid(placeholders: {
  readonly path: string;
  readonly service: string;
  readonly schema: string;
  readonly fault: string;
}): string {
  return `${placeholders.path} is not a ${placeholders.service} configuration document (${placeholders.schema}): ${placeholders.fault}`;
}

/**
 * `XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is unset or empty:
 * `{missing}` is each that is, in that order, joined by ` and `.
 *
 * protocol/specs/src/service-environment/boot-refusals.json,
 * /refusals/4/refusal.
 */
export function serviceEnvironmentBootRefusalsRefusalsNoServiceAccount(placeholders: {
  readonly missing: string;
  readonly service: string;
}): string {
  return `${placeholders.missing} not set — this ${placeholders.service} has no service account to sign in with.
The launcher passes both for each service it starts; a ${placeholders.service} started another way needs the client its realm registers for it (XYNOLOG_OIDC_CLIENT_ID=xynolog-${placeholders.service}).`;
}

/**
 * A member of the document names an environment variable that is unset or
 * empty: `{field}` is the member's JSON pointer, and `{name}` the variable.
 *
 * protocol/specs/src/service-environment/boot-refusals.json,
 * /refusals/5/refusal.
 */
export function serviceEnvironmentBootRefusalsRefusalsUnset(placeholders: {
  readonly field: string;
  readonly name: string;
}): string {
  return `${placeholders.field} names the environment variable ${placeholders.name}, which is not set`;
}

/**
 * The lines of a service's logger. A line of the `simple` format.
 *
 * protocol/specs/src/service-telemetry/log-lines.json, /logger/simple.
 */
export function serviceTelemetryLogLinesLoggerSimple(placeholders: {
  readonly timestamp: string;
  readonly level: string;
  readonly message: string;
}): string {
  return `${placeholders.timestamp} [${placeholders.level}] ${placeholders.message}`;
}

/**
 * The line the supervisor writes when it starts a service. The line.
 *
 * protocol/specs/src/service-telemetry/log-lines.json, /supervisor/line.
 */
export function serviceTelemetryLogLinesSupervisorLine(placeholders: {
  readonly time: string;
  readonly name: string;
  readonly count: string;
}): string {
  return `[supervise ${placeholders.time}] starting ${placeholders.name} (rapid failures so far: ${placeholders.count})`;
}

/**
 * The line the supervisor writes when it starts a service. What a service
 * counts the lines that hold of, for each of its lives.
 *
 * protocol/specs/src/service-telemetry/log-lines.json, /supervisor/counted.
 */
export function serviceTelemetryLogLinesSupervisorCounted(placeholders: {
  readonly name: string;
}): string {
  return `starting ${placeholders.name}`;
}

/**
 * A knowledge base that answered `browse:kb-requested` with the domain the
 * service's document names for it, which the service then serves (LIBRARIAN.md
 * § Boot, SMELTER.md § Boot, WEAVER.md § Boot, WORKER-SERVICE.md R1):
 * `{domain}` is that domain, and `{did}` the DID the knowledge base names the
 * service's agent by.
 *
 * protocol/specs/src/service-telemetry/messages.json, /logged/0/fields/domain.
 */
export function serviceTelemetryMessagesLoggedConfirmedFieldsDomain(placeholders: {
  readonly domain: string;
}): string {
  return `${placeholders.domain}`;
}

/**
 * A knowledge base that answered `browse:kb-requested` with the domain the
 * service's document names for it, which the service then serves (LIBRARIAN.md
 * § Boot, SMELTER.md § Boot, WEAVER.md § Boot, WORKER-SERVICE.md R1):
 * `{domain}` is that domain, and `{did}` the DID the knowledge base names the
 * service's agent by.
 *
 * protocol/specs/src/service-telemetry/messages.json, /logged/0/fields/did.
 */
export function serviceTelemetryMessagesLoggedConfirmedFieldsDid(placeholders: {
  readonly did: string;
}): string {
  return `${placeholders.did}`;
}

/**
 * An attribute of the resource the services' spans and metrics are exported
 * under. Its value when nothing says another, with `{service}` the service's
 * name.
 *
 * protocol/specs/src/service-telemetry/telemetry.json, /resource/0/default.
 */
export function serviceTelemetryTelemetryResourceServiceName(placeholders: {
  readonly service: string;
}): string {
  return `xynolog-${placeholders.service}`;
}

/**
 * A rebuild of anchored text that could not do every resource it set out to
 * (SMELTER.md § Rebuild): `{failed}` is how many it could not do, and `{total}`
 * how many it set out to do, each in decimal digits.
 *
 * protocol/specs/src/smelter/messages.json, /refusals/0/message.
 */
export function smelterMessagesRefusalsRebuildIncomplete(placeholders: {
  readonly failed: string;
  readonly total: string;
}): string {
  return `${placeholders.failed} of ${placeholders.total} resources failed to re-anchor: see the Smelter's log`;
}

/**
 * A resource the Smelter decided not to index (SMELTER.md § What it decides):
 * `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled`
 * carries, `{mediaType}` the media type its bytes were read as, and
 * `{checksum}` the checksum of those bytes.
 *
 * protocol/specs/src/smelter/messages.json, /logged/0/fields/resourceId.
 */
export function smelterMessagesLoggedNotIndexedFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A resource the Smelter decided not to index (SMELTER.md § What it decides):
 * `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled`
 * carries, `{mediaType}` the media type its bytes were read as, and
 * `{checksum}` the checksum of those bytes.
 *
 * protocol/specs/src/smelter/messages.json, /logged/0/fields/reason.
 */
export function smelterMessagesLoggedNotIndexedFieldsReason(placeholders: {
  readonly reason: string;
}): string {
  return `${placeholders.reason}`;
}

/**
 * A resource the Smelter decided not to index (SMELTER.md § What it decides):
 * `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled`
 * carries, `{mediaType}` the media type its bytes were read as, and
 * `{checksum}` the checksum of those bytes.
 *
 * protocol/specs/src/smelter/messages.json, /logged/0/fields/contentType.
 */
export function smelterMessagesLoggedNotIndexedFieldsContentType(placeholders: {
  readonly mediaType: string;
}): string {
  return `${placeholders.mediaType}`;
}

/**
 * A resource the Smelter decided not to index (SMELTER.md § What it decides):
 * `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled`
 * carries, `{mediaType}` the media type its bytes were read as, and
 * `{checksum}` the checksum of those bytes.
 *
 * protocol/specs/src/smelter/messages.json, /logged/0/fields/contentChecksum.
 */
export function smelterMessagesLoggedNotIndexedFieldsContentChecksum(placeholders: {
  readonly checksum: string;
}): string {
  return `${placeholders.checksum}`;
}

/**
 * A resource whose bytes the Smelter could not read (SMELTER.md § What it
 * decides): `{resourceId}` is the resource. `error` says why.
 *
 * protocol/specs/src/smelter/messages.json, /logged/1/fields/resourceId.
 */
export function smelterMessagesLoggedContentUnreadFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * An event the Smelter could not apply because its embedding provider failed a
 * request (SMELTER.md § The embedding provider): `{resourceId}` is the event's
 * resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}` the
 * model it was asked for, and `{status}` the status it answered with. `slice`
 * is which request of the batch it was, and `error` says why.
 *
 * protocol/specs/src/smelter/messages.json, /logged/2/fields/resourceId.
 */
export function smelterMessagesLoggedEventFailedFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * An event the Smelter could not apply because its embedding provider failed a
 * request (SMELTER.md § The embedding provider): `{resourceId}` is the event's
 * resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}` the
 * model it was asked for, and `{status}` the status it answered with. `slice`
 * is which request of the batch it was, and `error` says why.
 *
 * protocol/specs/src/smelter/messages.json, /logged/2/fields/provider.
 */
export function smelterMessagesLoggedEventFailedFieldsProvider(placeholders: {
  readonly provider: string;
}): string {
  return `${placeholders.provider}`;
}

/**
 * An event the Smelter could not apply because its embedding provider failed a
 * request (SMELTER.md § The embedding provider): `{resourceId}` is the event's
 * resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}` the
 * model it was asked for, and `{status}` the status it answered with. `slice`
 * is which request of the batch it was, and `error` says why.
 *
 * protocol/specs/src/smelter/messages.json, /logged/2/fields/model.
 */
export function smelterMessagesLoggedEventFailedFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An event the Smelter could not apply because its embedding provider failed a
 * request (SMELTER.md § The embedding provider): `{resourceId}` is the event's
 * resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}` the
 * model it was asked for, and `{status}` the status it answered with. `slice`
 * is which request of the batch it was, and `error` says why.
 *
 * protocol/specs/src/smelter/messages.json, /logged/2/fields/status.
 */
export function smelterMessagesLoggedEventFailedFieldsStatus(placeholders: {
  readonly status: string;
}): string {
  return `${placeholders.status}`;
}

/**
 * A frame on a channel of the record that carries no recorded event (WEAVER.md
 * § What it follows): `{channel}` is the channel. `error` says why it carries
 * none.
 *
 * protocol/specs/src/weaver/messages.json, /logged/0/fields/channel.
 */
export function weaverMessagesLoggedFrameUnrecordedFieldsChannel(placeholders: {
  readonly channel: string;
}): string {
  return `${placeholders.channel}`;
}

/**
 * A resource of the catalog that the graph does not have (WEAVER.md §
 * Reconcile), before it is healed: `{resourceId}` is the resource.
 *
 * protocol/specs/src/weaver/messages.json, /logged/1/fields/resourceId.
 */
export function weaverMessagesLoggedDivergentMissingNodeFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A resource of the catalog whose archived flag in the graph is not the
 * record's (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the
 * resource.
 *
 * protocol/specs/src/weaver/messages.json, /logged/2/fields/resourceId.
 */
export function weaverMessagesLoggedDivergentArchivedMismatchFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A resource of the catalog whose entity types in the graph are not the
 * record's (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the
 * resource.
 *
 * protocol/specs/src/weaver/messages.json, /logged/3/fields/resourceId.
 */
export function weaverMessagesLoggedDivergentEntityTypesMismatchFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A resource of the catalog of which the graph and the record do not hold the
 * same annotations (WEAVER.md § Reconcile), before it is healed: `{resourceId}`
 * is the resource.
 *
 * protocol/specs/src/weaver/messages.json, /logged/4/fields/resourceId.
 */
export function weaverMessagesLoggedDivergentAnnotationSetMismatchFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A resource of the catalog with an annotation in the graph whose creator the
 * record does not state (WEAVER.md § Reconcile), before it is healed:
 * `{resourceId}` is the resource.
 *
 * protocol/specs/src/weaver/messages.json, /logged/5/fields/resourceId.
 */
export function weaverMessagesLoggedDivergentAnnotationCreatorUnrecordedFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A resource of the catalog with an annotation in the graph that is not what
 * the graph is to hold of the record's (WEAVER.md § Reconcile), before it is
 * healed: `{resourceId}` is the resource.
 *
 * protocol/specs/src/weaver/messages.json, /logged/6/fields/resourceId.
 */
export function weaverMessagesLoggedDivergentAnnotationContentMismatchFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A `weave:rebuild` whose payload is not its channel's (WEAVER.md § Rebuild):
 * `{fault}` is the payload's first fault, in the words TRANSPORT-CONTRACT.md §
 * Identity says a fault in.
 *
 * protocol/specs/src/weaver/messages.json, /logged/7/fields/error.
 */
export function weaverMessagesLoggedRebuildMalformedFieldsError(placeholders: {
  readonly fault: string;
}): string {
  return `${placeholders.fault}`;
}

/**
 * `XYNOLOG_OIDC_CLIENT_KEY` is unset or empty.
 *
 * protocol/specs/src/worker/messages.json, /boot/4/refusal.
 */
export function workerMessagesBootKeyUnset(): string {
  return "XYNOLOG_OIDC_CLIENT_KEY is not set in the worker's environment: a worker signs in as a service account";
}

/**
 * `XYNOLOG_OIDC_CLIENT_KEY` is not a PEM private key the service can read
 * without a passphrase.
 *
 * protocol/specs/src/worker/messages.json, /boot/5/refusal.
 */
export function workerMessagesBootKeyUnreadable(): string {
  return "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not an unencrypted PEM private key";
}

/**
 * `XYNOLOG_OIDC_CLIENT_KEY` is a private key that is not RSA.
 *
 * protocol/specs/src/worker/messages.json, /boot/6/refusal.
 */
export function workerMessagesBootKeyNotRsa(): string {
  return "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not an RSA key: a worker signs its assertions with RS256";
}

/**
 * An engine names, by its `apiKeyEnv`, a variable that is unset or empty:
 * `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and
 * `{engine}` its index in that one's `engines`, each in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /boot/7/refusal.
 */
export function workerMessagesBootApiKeyUnset(placeholders: {
  readonly knowledgeBase: string;
  readonly engine: string;
}): string {
  return `knowledgeBases[${placeholders.knowledgeBase}].engines[${placeholders.engine}].apiKeyEnv names a variable that is not set in the worker's environment`;
}

/**
 * An engine whose provider always takes a key
 * (definitions/tables/inference/provider_keys.ml) names no variable for one by
 * its `apiKeyEnv`: `{knowledgeBase}` is the index of its knowledge base in
 * `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in
 * decimal digits, `{provider}` its provider, and `{refused}` `factory`'s
 * `key-required`.
 *
 * protocol/specs/src/worker/messages.json, /boot/8/refusal.
 */
export function workerMessagesBootApiKeyUnnamed(placeholders: {
  readonly knowledgeBase: string;
  readonly engine: string;
  readonly provider: string;
  readonly refused: string;
}): string {
  return `knowledgeBases[${placeholders.knowledgeBase}].engines[${placeholders.engine}].apiKeyEnv is not stated, and knowledgeBases[${placeholders.knowledgeBase}].engines[${placeholders.engine}].engine.provider is ${placeholders.provider}: ${placeholders.refused}`;
}

/**
 * An engine whose client is made with what the model catalogue says of its
 * model, where the file `modelCatalogue` names cannot be read or states nothing
 * of the model: `{catalogue}` is `modelCatalogue`, `{knowledgeBase}` the index
 * of the engine's knowledge base in `knowledgeBases`, and `{engine}` its index
 * in that one's `engines`, each in decimal digits, and `{refused}` `factory`'s
 * `catalogue-unreadable` or `catalogue-lacks-model`.
 *
 * protocol/specs/src/worker/messages.json, /boot/9/refusal.
 */
export function workerMessagesBootCatalogueRefused(placeholders: {
  readonly catalogue: string;
  readonly knowledgeBase: string;
  readonly engine: string;
  readonly refused: string;
}): string {
  return `modelCatalogue names ${placeholders.catalogue}, which does not serve knowledgeBases[${placeholders.knowledgeBase}].engines[${placeholders.engine}]: ${placeholders.refused}`;
}

/**
 * An engine of a provider the implementation makes no client of:
 * `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and
 * `{engine}` its index in that one's `engines`, each in decimal digits,
 * `{provider}` its provider, and `{refused}` `factory`'s `not-made`.
 *
 * protocol/specs/src/worker/messages.json, /boot/10/refusal.
 */
export function workerMessagesBootProviderUnmade(placeholders: {
  readonly knowledgeBase: string;
  readonly engine: string;
  readonly provider: string;
  readonly refused: string;
}): string {
  return `knowledgeBases[${placeholders.knowledgeBase}].engines[${placeholders.engine}].engine.provider is ${placeholders.provider}: ${placeholders.refused}`;
}

/**
 * Two of `knowledgeBases` name one `domain`: `{later}` is the index of the
 * later, and `{earlier}` of the earlier, each in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /boot/11/refusal.
 */
export function workerMessagesBootDomainTwice(placeholders: {
  readonly later: string;
  readonly earlier: string;
}): string {
  return `knowledgeBases[${placeholders.later}].domain is the domain of knowledgeBases[${placeholders.earlier}]: a worker serves a knowledge base once`;
}

/**
 * Every knowledge base refused the service before any was confirmed.
 *
 * protocol/specs/src/worker/messages.json, /boot/12/refusal.
 */
export function workerMessagesBootNoneAdmits(): string {
  return 'No knowledge base admits this worker: each of its knowledgeBases refused it';
}

/**
 * The service cannot listen on its `port`: `{port}` is the port, in decimal
 * digits, and `{why}` the system's reason, which varies.
 *
 * protocol/specs/src/worker/messages.json, /boot/13/refusal.
 */
export function workerMessagesBootCannotListen(placeholders: {
  readonly port: string;
  readonly why: string;
}): string {
  return `Cannot listen on port ${placeholders.port}: ${placeholders.why}`;
}

/**
 * How an error names the job, by its type, as `{job}`: `{motivation}` is a mark
 * job's motivation.
 *
 * protocol/specs/src/worker/messages.json, /job/mark.
 */
export function workerMessagesJobMark(placeholders: {
  readonly motivation: string;
}): string {
  return `mark (${placeholders.motivation})`;
}

/**
 * A job on a resource whose media type has no text the worker can read:
 * `{resourceId}` is the resource, and `{mediaType}` its media type.
 *
 * protocol/specs/src/worker/messages.json, /errors/0/error.
 */
export function workerMessagesErrorsUnextractable(placeholders: {
  readonly job: string;
  readonly resourceId: string;
  readonly mediaType: string;
}): string {
  return `Cannot run ${placeholders.job} on resource ${placeholders.resourceId}: media type '${placeholders.mediaType}' has no extractable text to analyze`;
}

/**
 * A job on a resource whose anchored text the Smelter has not yet settled:
 * `{resourceId}` is the resource.
 *
 * protocol/specs/src/worker/messages.json, /errors/1/error.
 */
export function workerMessagesErrorsNotSettled(placeholders: {
  readonly resourceId: string;
}): string {
  return `Anchored text not yet derived for resource ${placeholders.resourceId} — Smelter has not settled; retrying`;
}

/**
 * A job on a resource the anchored-text consult declines: `{resourceId}` is the
 * resource, and `{declined}` what the consult answered, `no-map` or `unknown`.
 *
 * protocol/specs/src/worker/messages.json, /errors/2/error.
 */
export function workerMessagesErrorsAnchoredDeclined(placeholders: {
  readonly job: string;
  readonly resourceId: string;
  readonly declined: string;
}): string {
  return `Cannot run ${placeholders.job} on resource ${placeholders.resourceId}: anchored-text consult returned '${placeholders.declined}'`;
}

/**
 * A job of a motivation the engine that took it does not serve.
 *
 * protocol/specs/src/worker/messages.json, /errors/3/error.
 */
export function workerMessagesErrorsNotServed(placeholders: {
  readonly job: string;
}): string {
  return `Worker not configured for job: ${placeholders.job}`;
}

/**
 * A tagging job handed over without the schema it names.
 *
 * protocol/specs/src/worker/messages.json, /errors/4/error.
 */
export function workerMessagesErrorsNoProcessor(placeholders: {
  readonly job: string;
}): string {
  return `No processor for job: ${placeholders.job}`;
}

/**
 * A model whose window leaves a piece 64 tokens or fewer: `{contextTokens}` is
 * the window, `{scaffoldTokens}` the tokens of the prompt without its piece,
 * and `{inputBudget}` what is left, each in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /errors/5/error.
 */
export function workerMessagesErrorsWindowTooSmall(placeholders: {
  readonly contextTokens: string;
  readonly scaffoldTokens: string;
  readonly inputBudget: string;
}): string {
  return `Inference window too small for detection: context ${placeholders.contextTokens} tokens minus scaffold ${placeholders.scaffoldTokens} leaves an input budget of ${placeholders.inputBudget} (need > 64). Use a model with a larger context window or reduce the prompt scaffold.`;
}

/**
 * An Ollama engine's generation refused: `{status}` is the status, and `{body}`
 * the body, as it was sent.
 *
 * protocol/specs/src/worker/messages.json, /errors/6/error.
 */
export function workerMessagesErrorsOllamaRefused(placeholders: {
  readonly status: string;
  readonly body: string;
}): string {
  return `Ollama API error (${placeholders.status}): ${placeholders.body}`;
}

/**
 * An Anthropic engine's request refused: `{said}` is `said`'s `anthropic`.
 *
 * protocol/specs/src/worker/messages.json, /errors/7/error.
 */
export function workerMessagesErrorsAnthropicRefused(placeholders: {
  readonly said: string;
}): string {
  return `${placeholders.said}`;
}

/**
 * An answer that cannot be read: `{detail}` is one of `details`, and
 * `{stopReason}` why the model stopped, `end_turn` where an Ollama engine's
 * says `stop`.
 *
 * protocol/specs/src/worker/messages.json, /errors/8/error.
 */
export function workerMessagesErrorsUnreadable(placeholders: {
  readonly detail: string;
  readonly stopReason: string;
}): string {
  return `Structured response could not be read: ${placeholders.detail} (stop_reason: ${placeholders.stopReason})`;
}

/**
 * A refusal whose stated wait is over 120 seconds: `{failure}` is the refusal's
 * error, `anthropic-refused` or `anthropic-limits-refused`, and `{said}` one of
 * `waits`.
 *
 * protocol/specs/src/worker/messages.json, /errors/9/error.
 */
export function workerMessagesErrorsWaitStated(placeholders: {
  readonly failure: string;
  readonly said: string;
}): string {
  return `${placeholders.failure}; the provider said to wait (${placeholders.said}), which is longer than the 120 seconds this driver waits`;
}

/**
 * An answer the provider withheld, an Anthropic `stop_reason` of `refusal`:
 * `{why}` is made of `stopDetails`' parts, each where its situation holds. A
 * streamed answer states its `stop_details` on its `message_delta` event,
 * beside its `stop_reason`.
 *
 * protocol/specs/src/worker/messages.json, /errors/10/error.
 */
export function workerMessagesErrorsWithheld(placeholders: {
  readonly why: string;
}): string {
  return `The provider withheld its answer: refusal${placeholders.why}`;
}

/**
 * A mark job on an Anthropic model the Models API does not report strict
 * structured outputs for: `{model}` is the model.
 *
 * protocol/specs/src/worker/messages.json, /errors/11/error.
 */
export function workerMessagesErrorsNoStructuredOutputs(placeholders: {
  readonly model: string;
}): string {
  return `Model '${placeholders.model}' does not report support for strict structured outputs (Models API capabilities.structured_outputs). It is refused: a generation the provider does not hold to the schema can come back unreadable. Give the agent that does this work a model that reports supported: true.`;
}

/**
 * `/api/show` refused: `{model}` is the model, `{status}` the status, and
 * `{said}` the body, as it was sent.
 *
 * protocol/specs/src/worker/messages.json, /errors/12/error.
 */
export function workerMessagesErrorsOllamaLimitsRefused(placeholders: {
  readonly model: string;
  readonly status: string;
  readonly said: string;
}): string {
  return `Failed to discover model limits for '${placeholders.model}' from Ollama's /api/show: refused with status ${placeholders.status}: ${placeholders.said}`;
}

/**
 * The Models API refused: `{model}` is the model, `{status}` the status, and
 * `{said}` what `anthropic-refused` says of the refusal.
 *
 * protocol/specs/src/worker/messages.json, /errors/13/error.
 */
export function workerMessagesErrorsAnthropicLimitsRefused(placeholders: {
  readonly model: string;
  readonly status: string;
  readonly said: string;
}): string {
  return `Failed to discover model limits for '${placeholders.model}' from the Models API: refused with status ${placeholders.status}: ${placeholders.said}`;
}

/**
 * `/api/show` answered with no context length: `{model}` is the model.
 *
 * protocol/specs/src/worker/messages.json, /errors/14/error.
 */
export function workerMessagesErrorsNoContextLength(placeholders: {
  readonly model: string;
}): string {
  return `/api/show reports no context length for '${placeholders.model}'`;
}

/**
 * The Models API answered without a `max_input_tokens` or without a
 * `max_tokens`, or with either null: `{model}` is the model.
 *
 * protocol/specs/src/worker/messages.json, /errors/15/error.
 */
export function workerMessagesErrorsNoCeilings(placeholders: {
  readonly model: string;
}): string {
  return `Models API reports no context/output ceilings for '${placeholders.model}'`;
}

/**
 * A request that learns an Anthropic model's limits that ended with no answer
 * and no status on every asking, as a connection that ends unanswered does:
 * `{model}` is the model.
 *
 * protocol/specs/src/worker/messages.json, /errors/16/error.
 */
export function workerMessagesErrorsAnthropicLimitsUnanswered(placeholders: {
  readonly model: string;
}): string {
  return `Failed to discover model limits for '${placeholders.model}' from the Models API`;
}

/**
 * A yield job for a media type the worker does not generate: `{mediaType}` is
 * the job's `outputMediaType`, and `{generatable}` each media type
 * definitions/tables/media_types/registry.ml says is generatable, in its order,
 * joined by ` or `.
 *
 * protocol/specs/src/worker/messages.json, /errors/17/error.
 */
export function workerMessagesErrorsUnsupportedOutput(placeholders: {
  readonly mediaType: string;
  readonly generatable: string;
}): string {
  return `Unsupported outputMediaType for generation: ${placeholders.mediaType}. Generation produces ${placeholders.generatable}.`;
}

/**
 * A generation on an Ollama engine whose prompt and length are together over
 * its model's window, in tokens as WORKER-SERVICE.md D3 counts them, refused
 * before it is asked: a yield job's (Y2), and any other the engine's driver is
 * asked for, a Librarian's among them. `{promptTokens}` is the tokens of the
 * prompt, `{maxTokens}` the tokens asked for, a yield job's `maxTokens`,
 * `{model}` the model, and `{contextTokens}` its window, each number in decimal
 * digits.
 *
 * protocol/specs/src/worker/messages.json, /errors/18/error.
 */
export function workerMessagesErrorsOverWindow(placeholders: {
  readonly promptTokens: string;
  readonly maxTokens: string;
  readonly model: string;
  readonly contextTokens: string;
}): string {
  return `The prompt (~${placeholders.promptTokens} tokens) and the ${placeholders.maxTokens} tokens asked for are together over the context window of '${placeholders.model}' (${placeholders.contextTokens} tokens)`;
}

/**
 * A yield job to PDF whose model was cut off in a source that does not compile
 * (Y12): `{maxTokens}` is the tokens asked for, in decimal digits, and `{said}`
 * what the compiler said, which varies, or `said`'s `compile-timed-out`.
 *
 * protocol/specs/src/worker/messages.json, /errors/19/error.
 */
export function workerMessagesErrorsPdfCutOff(placeholders: {
  readonly maxTokens: string;
  readonly said: string;
}): string {
  return `Generation stopped at the maxTokens ceiling (${placeholders.maxTokens} tokens) and the cut-off Typst source does not compile — repair cannot help; raise maxTokens. Compile error: ${placeholders.said}`;
}

/**
 * A yield job to PDF whose source did not compile, and neither did either
 * repair of it (Y12): `{said}` is what the compiler said of the last, which
 * varies, or `said`'s `compile-timed-out`.
 *
 * protocol/specs/src/worker/messages.json, /errors/20/error.
 */
export function workerMessagesErrorsPdfUncompiled(placeholders: {
  readonly said: string;
}): string {
  return `Typst compilation failed after 2 repair attempts: ${placeholders.said}`;
}

/**
 * A yield job that made a document of more than 209715200 bytes (Y14):
 * `{bytes}` is how many it is, in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /errors/21/error.
 */
export function workerMessagesErrorsOutputTooLarge(placeholders: {
  readonly bytes: string;
}): string {
  return `Generated artifact exceeds the output byte budget: ${placeholders.bytes} bytes > 209715200. Refusing a runaway generation.`;
}

/**
 * A provider that always takes a key, given none: `{called}` is the provider's
 * `called` in definitions/tables/inference/provider_keys.ml.
 *
 * protocol/specs/src/worker/messages.json, /factory/0/refused.
 */
export function workerMessagesFactoryKeyRequired(placeholders: {
  readonly called: string;
}): string {
  return `api_key is required for the ${placeholders.called} inference client`;
}

/**
 * A provider whose client is made with what the model catalogue says of its
 * model, where the catalogue's file cannot be read as one: `{why}` is the
 * reader's reason, which varies.
 *
 * protocol/specs/src/worker/messages.json, /factory/1/refused.
 */
export function workerMessagesFactoryCatalogueUnreadable(placeholders: {
  readonly why: string;
}): string {
  return `the model catalogue cannot be read: ${placeholders.why}`;
}

/**
 * A provider whose client is made with what the model catalogue says of its
 * model, where the catalogue states nothing of that model: `{generatedAt}` is
 * when the catalogue says it was made, as it says it, `{model}` the model, and
 * `{provider}` the provider.
 *
 * protocol/specs/src/worker/messages.json, /factory/2/refused.
 */
export function workerMessagesFactoryCatalogueLacksModel(placeholders: {
  readonly generatedAt: string;
  readonly model: string;
  readonly provider: string;
}): string {
  return `the model catalogue (models.dev, ${placeholders.generatedAt}) states nothing of the model ${placeholders.model} of the provider ${placeholders.provider}`;
}

/**
 * A provider the implementation makes no client of: `{provider}` is the
 * provider.
 *
 * protocol/specs/src/worker/messages.json, /factory/3/refused.
 */
export function workerMessagesFactoryNotMade(placeholders: {
  readonly provider: string;
}): string {
  return `this implementation makes no client of the provider ${placeholders.provider}`;
}

/**
 * An answer that is not JSON.
 *
 * protocol/specs/src/worker/messages.json, /details/0/detail.
 */
export function workerMessagesDetailsNotJson(): string {
  return 'response is not valid JSON';
}

/**
 * An answer that is JSON and not an array: `{kind}` is what it is, `object`,
 * `string`, `number`, `boolean` or `null`.
 *
 * protocol/specs/src/worker/messages.json, /details/1/detail.
 */
export function workerMessagesDetailsNotArray(placeholders: {
  readonly kind: string;
}): string {
  return `parsed to ${placeholders.kind}, not an array`;
}

/**
 * An answer with no text.
 *
 * protocol/specs/src/worker/messages.json, /details/2/detail.
 */
export function workerMessagesDetailsEmpty(): string {
  return 'response is empty';
}

/**
 * An Ollama engine's answer whose body is not a JSON object, so that it states
 * no text and no reason the model stopped, which is then `unknown`.
 *
 * protocol/specs/src/worker/messages.json, /details/3/detail.
 */
export function workerMessagesDetailsNotAnObject(): string {
  return "the provider's answer is not a JSON object";
}

/**
 * A `retry-after` of `{seconds}`, as it was sent.
 *
 * protocol/specs/src/worker/messages.json, /waits/0/said.
 */
export function workerMessagesWaitsSeconds(placeholders: {
  readonly seconds: string;
}): string {
  return `retry-after: ${placeholders.seconds}`;
}

/**
 * A `retry-after-ms` of `{milliseconds}`, as it was sent.
 *
 * protocol/specs/src/worker/messages.json, /waits/1/said.
 */
export function workerMessagesWaitsMilliseconds(placeholders: {
  readonly milliseconds: string;
}): string {
  return `retry-after-ms: ${placeholders.milliseconds}`;
}

/**
 * An Anthropic engine's request refused: `{status}` is the refusal's status, in
 * decimal digits, and `{message}` the words of its body's `error.message`, or
 * the body as it was sent where it is not JSON whose `error` has a `message`
 * that is a text.
 *
 * protocol/specs/src/worker/messages.json, /said/0/said.
 */
export function workerMessagesSaidAnthropic(placeholders: {
  readonly status: string;
  readonly message: string;
}): string {
  return `Anthropic API error (${placeholders.status}): ${placeholders.message}`;
}

/**
 * A PDF's source whose compile was ended (Y19), in the place of what the
 * compiler says of one it refuses, wherever that is said: `{seconds}` is
 * `pdfCompileTimeoutMs` in definitions/tables/client/timing.ml, in seconds, in
 * decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /said/1/said.
 */
export function workerMessagesSaidCompileTimedOut(placeholders: {
  readonly seconds: string;
}): string {
  return `error: the source was still compiling after ${placeholders.seconds} seconds and was stopped. Look for a loop that runs too long`;
}

/**
 * The withheld answer's `stop_details.category` is a text that is not empty:
 * `{category}` is that text. It is null or absent where the refusal maps to no
 * category the provider names.
 *
 * protocol/specs/src/worker/messages.json, /stopDetails/0/said.
 */
export function workerMessagesStopDetailsCategory(placeholders: {
  readonly category: string;
}): string {
  return ` (${placeholders.category})`;
}

/**
 * The withheld answer's `stop_details.explanation` is a text that is not empty:
 * `{explanation}` is that text. It is null or absent where the refusal maps to
 * no category the provider names.
 *
 * protocol/specs/src/worker/messages.json, /stopDetails/1/said.
 */
export function workerMessagesStopDetailsExplanation(placeholders: {
  readonly explanation: string;
}): string {
  return `: ${placeholders.explanation}`;
}

/**
 * A knowledge base that refused the worker: `{domain}` is its domain. `reason`
 * says why.
 *
 * protocol/specs/src/worker/messages.json, /logged/0/fields/domain.
 */
export function workerMessagesLoggedRefusedFieldsDomain(placeholders: {
  readonly domain: string;
}): string {
  return `${placeholders.domain}`;
}

/**
 * A knowledge base in trouble, which the worker starts again: `{domain}` is its
 * domain. `error` says what the trouble was, and `waitMs` how long it waits, in
 * milliseconds.
 *
 * protocol/specs/src/worker/messages.json, /logged/1/fields/domain.
 */
export function workerMessagesLoggedTroubleFieldsDomain(placeholders: {
  readonly domain: string;
}): string {
  return `${placeholders.domain}`;
}

/**
 * An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1):
 * `{model}` is the model, `{promptLength}` the prompt's length in code points,
 * and `{maxTokens}` the tokens asked for, each number in decimal digits.
 * `temperature` is the temperature asked for, and `structured` whether the
 * answer is to be an array of objects.
 *
 * protocol/specs/src/worker/messages.json, /logged/2/fields/model.
 */
export function workerMessagesLoggedOllamaAskedFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1):
 * `{model}` is the model, `{promptLength}` the prompt's length in code points,
 * and `{maxTokens}` the tokens asked for, each number in decimal digits.
 * `temperature` is the temperature asked for, and `structured` whether the
 * answer is to be an array of objects.
 *
 * protocol/specs/src/worker/messages.json, /logged/2/fields/promptLength.
 */
export function workerMessagesLoggedOllamaAskedFieldsPromptLength(placeholders: {
  readonly promptLength: string;
}): string {
  return `${placeholders.promptLength}`;
}

/**
 * An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1):
 * `{model}` is the model, `{promptLength}` the prompt's length in code points,
 * and `{maxTokens}` the tokens asked for, each number in decimal digits.
 * `temperature` is the temperature asked for, and `structured` whether the
 * answer is to be an array of objects.
 *
 * protocol/specs/src/worker/messages.json, /logged/2/fields/maxTokens.
 */
export function workerMessagesLoggedOllamaAskedFieldsMaxTokens(placeholders: {
  readonly maxTokens: string;
}): string {
  return `${placeholders.maxTokens}`;
}

/**
 * An Ollama engine's answer that carries a `thinking` although it was asked
 * with `think: false`, said once for the answer: `{model}` is the model, and
 * `{thinkingChars}` the length of its `thinking` in code points, in decimal
 * digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/3/fields/model.
 */
export function workerMessagesLoggedOllamaThinkingFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An Ollama engine's answer that carries a `thinking` although it was asked
 * with `think: false`, said once for the answer: `{model}` is the model, and
 * `{thinkingChars}` the length of its `thinking` in code points, in decimal
 * digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/3/fields/thinkingChars.
 */
export function workerMessagesLoggedOllamaThinkingFieldsThinkingChars(placeholders: {
  readonly thinkingChars: string;
}): string {
  return `${placeholders.thinkingChars}`;
}

/**
 * An Ollama engine's generation refused (`ollama-refused`): `{model}` is the
 * model, `{status}` the status, in decimal digits, and `{body}` the body, as it
 * was sent.
 *
 * protocol/specs/src/worker/messages.json, /logged/4/fields/model.
 */
export function workerMessagesLoggedOllamaRefusedFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An Ollama engine's generation refused (`ollama-refused`): `{model}` is the
 * model, `{status}` the status, in decimal digits, and `{body}` the body, as it
 * was sent.
 *
 * protocol/specs/src/worker/messages.json, /logged/4/fields/status.
 */
export function workerMessagesLoggedOllamaRefusedFieldsStatus(placeholders: {
  readonly status: string;
}): string {
  return `${placeholders.status}`;
}

/**
 * An Ollama engine's generation refused (`ollama-refused`): `{model}` is the
 * model, `{status}` the status, in decimal digits, and `{body}` the body, as it
 * was sent.
 *
 * protocol/specs/src/worker/messages.json, /logged/4/fields/body.
 */
export function workerMessagesLoggedOllamaRefusedFieldsBody(placeholders: {
  readonly body: string;
}): string {
  return `${placeholders.body}`;
}

/**
 * An Ollama engine's answer with no text (`details`' `empty`): `{model}` is the
 * model, and `{stopReason}` why the model stopped, as `unreadable` says it.
 * `thinkingChars` is the length of its `thinking` in code points, or null where
 * it carries none.
 *
 * protocol/specs/src/worker/messages.json, /logged/5/fields/model.
 */
export function workerMessagesLoggedOllamaEmptyFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An Ollama engine's answer with no text (`details`' `empty`): `{model}` is the
 * model, and `{stopReason}` why the model stopped, as `unreadable` says it.
 * `thinkingChars` is the length of its `thinking` in code points, or null where
 * it carries none.
 *
 * protocol/specs/src/worker/messages.json, /logged/5/fields/stopReason.
 */
export function workerMessagesLoggedOllamaEmptyFieldsStopReason(placeholders: {
  readonly stopReason: string;
}): string {
  return `${placeholders.stopReason}`;
}

/**
 * An Ollama engine's generation answered with text: `{model}` is the model,
 * `{textLength}` the text's length in code points, in decimal digits, and
 * `{stopReason}` why the model stopped, as `unreadable` says it.
 *
 * protocol/specs/src/worker/messages.json, /logged/6/fields/model.
 */
export function workerMessagesLoggedOllamaAnsweredFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An Ollama engine's generation answered with text: `{model}` is the model,
 * `{textLength}` the text's length in code points, in decimal digits, and
 * `{stopReason}` why the model stopped, as `unreadable` says it.
 *
 * protocol/specs/src/worker/messages.json, /logged/6/fields/textLength.
 */
export function workerMessagesLoggedOllamaAnsweredFieldsTextLength(placeholders: {
  readonly textLength: string;
}): string {
  return `${placeholders.textLength}`;
}

/**
 * An Ollama engine's generation answered with text: `{model}` is the model,
 * `{textLength}` the text's length in code points, in decimal digits, and
 * `{stopReason}` why the model stopped, as `unreadable` says it.
 *
 * protocol/specs/src/worker/messages.json, /logged/6/fields/stopReason.
 */
export function workerMessagesLoggedOllamaAnsweredFieldsStopReason(placeholders: {
  readonly stopReason: string;
}): string {
  return `${placeholders.stopReason}`;
}

/**
 * An Anthropic engine's generation of text, before it is asked
 * (WORKER-SERVICE.md D20, Y9): `{model}` is the model, `{promptLength}` the
 * prompt's length in code points, and `{maxTokens}` the tokens asked for, each
 * number in decimal digits. `temperature` is the temperature the caller asked
 * for, which is not sent.
 *
 * protocol/specs/src/worker/messages.json, /logged/7/fields/model.
 */
export function workerMessagesLoggedAnthropicAskedFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An Anthropic engine's generation of text, before it is asked
 * (WORKER-SERVICE.md D20, Y9): `{model}` is the model, `{promptLength}` the
 * prompt's length in code points, and `{maxTokens}` the tokens asked for, each
 * number in decimal digits. `temperature` is the temperature the caller asked
 * for, which is not sent.
 *
 * protocol/specs/src/worker/messages.json, /logged/7/fields/promptLength.
 */
export function workerMessagesLoggedAnthropicAskedFieldsPromptLength(placeholders: {
  readonly promptLength: string;
}): string {
  return `${placeholders.promptLength}`;
}

/**
 * An Anthropic engine's generation of text, before it is asked
 * (WORKER-SERVICE.md D20, Y9): `{model}` is the model, `{promptLength}` the
 * prompt's length in code points, and `{maxTokens}` the tokens asked for, each
 * number in decimal digits. `temperature` is the temperature the caller asked
 * for, which is not sent.
 *
 * protocol/specs/src/worker/messages.json, /logged/7/fields/maxTokens.
 */
export function workerMessagesLoggedAnthropicAskedFieldsMaxTokens(placeholders: {
  readonly maxTokens: string;
}): string {
  return `${placeholders.maxTokens}`;
}

/**
 * An Anthropic engine's generation of an array of objects, once its model is
 * known to hold a reply to a schema (F13) and before it is asked (D20):
 * `{model}` is the model, `{promptLength}` the prompt's length in code points,
 * and `{maxTokens}` the tokens asked for, each number in decimal digits.
 * `temperature` is the temperature the caller asked for, which is not sent.
 *
 * protocol/specs/src/worker/messages.json, /logged/8/fields/model.
 */
export function workerMessagesLoggedAnthropicAskedStructuredFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An Anthropic engine's generation of an array of objects, once its model is
 * known to hold a reply to a schema (F13) and before it is asked (D20):
 * `{model}` is the model, `{promptLength}` the prompt's length in code points,
 * and `{maxTokens}` the tokens asked for, each number in decimal digits.
 * `temperature` is the temperature the caller asked for, which is not sent.
 *
 * protocol/specs/src/worker/messages.json, /logged/8/fields/promptLength.
 */
export function workerMessagesLoggedAnthropicAskedStructuredFieldsPromptLength(placeholders: {
  readonly promptLength: string;
}): string {
  return `${placeholders.promptLength}`;
}

/**
 * An Anthropic engine's generation of an array of objects, once its model is
 * known to hold a reply to a schema (F13) and before it is asked (D20):
 * `{model}` is the model, `{promptLength}` the prompt's length in code points,
 * and `{maxTokens}` the tokens asked for, each number in decimal digits.
 * `temperature` is the temperature the caller asked for, which is not sent.
 *
 * protocol/specs/src/worker/messages.json, /logged/8/fields/maxTokens.
 */
export function workerMessagesLoggedAnthropicAskedStructuredFieldsMaxTokens(placeholders: {
  readonly maxTokens: string;
}): string {
  return `${placeholders.maxTokens}`;
}

/**
 * An Anthropic engine's generation of text answered, whether asked with
 * `stream` or not: `{model}` is the model, `{textLength}` the text's length in
 * code points, in decimal digits, and `{stopReason}` its `stop_reason`.
 * `requestId` is the answer's `request-id` header, or null where it has none.
 *
 * protocol/specs/src/worker/messages.json, /logged/9/fields/model.
 */
export function workerMessagesLoggedAnthropicAnsweredFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An Anthropic engine's generation of text answered, whether asked with
 * `stream` or not: `{model}` is the model, `{textLength}` the text's length in
 * code points, in decimal digits, and `{stopReason}` its `stop_reason`.
 * `requestId` is the answer's `request-id` header, or null where it has none.
 *
 * protocol/specs/src/worker/messages.json, /logged/9/fields/textLength.
 */
export function workerMessagesLoggedAnthropicAnsweredFieldsTextLength(placeholders: {
  readonly textLength: string;
}): string {
  return `${placeholders.textLength}`;
}

/**
 * An Anthropic engine's generation of text answered, whether asked with
 * `stream` or not: `{model}` is the model, `{textLength}` the text's length in
 * code points, in decimal digits, and `{stopReason}` its `stop_reason`.
 * `requestId` is the answer's `request-id` header, or null where it has none.
 *
 * protocol/specs/src/worker/messages.json, /logged/9/fields/stopReason.
 */
export function workerMessagesLoggedAnthropicAnsweredFieldsStopReason(placeholders: {
  readonly stopReason: string;
}): string {
  return `${placeholders.stopReason}`;
}

/**
 * An Anthropic engine's generation of an array of objects answered with one:
 * `{model}` is the model, `{items}` how many objects it holds, in decimal
 * digits, and `{stopReason}` its `stop_reason`. `requestId` is the answer's
 * `request-id` header, or null where it has none.
 *
 * protocol/specs/src/worker/messages.json, /logged/10/fields/model.
 */
export function workerMessagesLoggedAnthropicAnsweredStructuredFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An Anthropic engine's generation of an array of objects answered with one:
 * `{model}` is the model, `{items}` how many objects it holds, in decimal
 * digits, and `{stopReason}` its `stop_reason`. `requestId` is the answer's
 * `request-id` header, or null where it has none.
 *
 * protocol/specs/src/worker/messages.json, /logged/10/fields/items.
 */
export function workerMessagesLoggedAnthropicAnsweredStructuredFieldsItems(placeholders: {
  readonly items: string;
}): string {
  return `${placeholders.items}`;
}

/**
 * An Anthropic engine's generation of an array of objects answered with one:
 * `{model}` is the model, `{items}` how many objects it holds, in decimal
 * digits, and `{stopReason}` its `stop_reason`. `requestId` is the answer's
 * `request-id` header, or null where it has none.
 *
 * protocol/specs/src/worker/messages.json, /logged/10/fields/stopReason.
 */
export function workerMessagesLoggedAnthropicAnsweredStructuredFieldsStopReason(placeholders: {
  readonly stopReason: string;
}): string {
  return `${placeholders.stopReason}`;
}

/**
 * An Anthropic engine's answer with no text block, or an empty one (`details`'
 * `empty`): `{model}` is the model, and `{stopReason}` its `stop_reason`.
 * `contentTypes` is the `type` of each block of its `content`, in order.
 *
 * protocol/specs/src/worker/messages.json, /logged/11/fields/model.
 */
export function workerMessagesLoggedAnthropicEmptyFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An Anthropic engine's answer with no text block, or an empty one (`details`'
 * `empty`): `{model}` is the model, and `{stopReason}` its `stop_reason`.
 * `contentTypes` is the `type` of each block of its `content`, in order.
 *
 * protocol/specs/src/worker/messages.json, /logged/11/fields/stopReason.
 */
export function workerMessagesLoggedAnthropicEmptyFieldsStopReason(placeholders: {
  readonly stopReason: string;
}): string {
  return `${placeholders.stopReason}`;
}

/**
 * An answer the provider withheld (`withheld`): `{model}` is the model.
 * `category` is its `stop_details.category`, or null where it states none.
 *
 * protocol/specs/src/worker/messages.json, /logged/12/fields/model.
 */
export function workerMessagesLoggedWithheldFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An answer the provider withheld (`withheld`): `{model}` is the model.
 * `category` is its `stop_details.category`, or null where it states none.
 *
 * protocol/specs/src/worker/messages.json, /logged/12/fields/stopReason.
 */
export function workerMessagesLoggedWithheldFieldsStopReason(): string {
  return 'refusal';
}

/**
 * An answer an Ollama or an Anthropic engine was asked for as an array of
 * objects that cannot be read as one (`unreadable`): `{model}` is the model,
 * `{textLength}` the length of its text in code points, in decimal digits, and
 * `{stopReason}` why the model stopped, as `unreadable` says it. `reason` is
 * the failure's words.
 *
 * protocol/specs/src/worker/messages.json, /logged/13/fields/model.
 */
export function workerMessagesLoggedUnreadableFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An answer an Ollama or an Anthropic engine was asked for as an array of
 * objects that cannot be read as one (`unreadable`): `{model}` is the model,
 * `{textLength}` the length of its text in code points, in decimal digits, and
 * `{stopReason}` why the model stopped, as `unreadable` says it. `reason` is
 * the failure's words.
 *
 * protocol/specs/src/worker/messages.json, /logged/13/fields/textLength.
 */
export function workerMessagesLoggedUnreadableFieldsTextLength(placeholders: {
  readonly textLength: string;
}): string {
  return `${placeholders.textLength}`;
}

/**
 * An answer an Ollama or an Anthropic engine was asked for as an array of
 * objects that cannot be read as one (`unreadable`): `{model}` is the model,
 * `{textLength}` the length of its text in code points, in decimal digits, and
 * `{stopReason}` why the model stopped, as `unreadable` says it. `reason` is
 * the failure's words.
 *
 * protocol/specs/src/worker/messages.json, /logged/13/fields/stopReason.
 */
export function workerMessagesLoggedUnreadableFieldsStopReason(placeholders: {
  readonly stopReason: string;
}): string {
  return `${placeholders.stopReason}`;
}

/**
 * An engine left out of a limits answer because its limits could not be learned
 * (WORKER-SERVICE.md M3, LIBRARIAN.md § Limits): `{provider}` is its provider
 * and `{model}` its model. `reason` is the failure's words.
 *
 * protocol/specs/src/worker/messages.json, /logged/14/fields/engine.
 */
export function workerMessagesLoggedLimitsUnlearnedFieldsEngine(placeholders: {
  readonly provider: string;
  readonly model: string;
}): string {
  return `${placeholders.provider} ${placeholders.model}`;
}

/**
 * An engine left out of a limits answer because its limits were not learned
 * within 1.5 seconds (WORKER-SERVICE.md M4, LIBRARIAN.md § Limits):
 * `{provider}` is its provider and `{model}` its model.
 *
 * protocol/specs/src/worker/messages.json, /logged/15/fields/engine.
 */
export function workerMessagesLoggedLimitsLateFieldsEngine(placeholders: {
  readonly provider: string;
  readonly model: string;
}): string {
  return `${placeholders.provider} ${placeholders.model}`;
}

/**
 * A limits answer the bus did not take, after which the service goes on
 * answering: `{operation}` is the request's channel, `job:limits-requested`,
 * `match:limits-requested` or `gather:limits-requested`. `error` is the
 * failure's words.
 *
 * protocol/specs/src/worker/messages.json, /logged/16/fields/operation.
 */
export function workerMessagesLoggedLimitsUnsentFieldsOperation(placeholders: {
  readonly operation: string;
}): string {
  return `${placeholders.operation}`;
}

/**
 * A PDF's source the compiler refused, handed back to the model (Y12):
 * `{attempt}` is which repair it is, `1` or `2`. `error` is what the compiler
 * said, or its first 500 code points.
 *
 * protocol/specs/src/worker/messages.json, /logged/17/fields/attempt.
 */
export function workerMessagesLoggedPdfRepairedFieldsAttempt(placeholders: {
  readonly attempt: string;
}): string {
  return `${placeholders.attempt}`;
}

/**
 * A PDF whose source compiles, and does not with each claim's end marked, so
 * that it is uploaded without its citations (Y13): `{citations}` is how many
 * there were, in decimal digits. `error` is what the compiler said, or its
 * first 500 code points.
 *
 * protocol/specs/src/worker/messages.json, /logged/18/fields/citations.
 */
export function workerMessagesLoggedCitationsUnmarkedFieldsCitations(placeholders: {
  readonly citations: string;
}): string {
  return `${placeholders.citations}`;
}

/**
 * A citation of a PDF the compiler gives no point for (Y13):
 * `{citedResourceId}` is the resource it cites. `exactPreview` is its claim, or
 * the claim's first 80 code points.
 *
 * protocol/specs/src/worker/messages.json, /logged/19/fields/citedResourceId.
 */
export function workerMessagesLoggedCitationUnlandedFieldsCitedResourceId(placeholders: {
  readonly citedResourceId: string;
}): string {
  return `${placeholders.citedResourceId}`;
}

/**
 * A PDF the job made whose text is not to be had, so that none of its citations
 * is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and
 * `{citations}` how many there were, in decimal digits. `reason` says why: the
 * answer's `declined`, or its `kind` where it states none, or the failure's
 * words where the asking failed.
 *
 * protocol/specs/src/worker/messages.json, /logged/20/fields/jobId.
 */
export function workerMessagesLoggedPdfTextAbsentFieldsJobId(placeholders: {
  readonly jobId: string;
}): string {
  return `${placeholders.jobId}`;
}

/**
 * A PDF the job made whose text is not to be had, so that none of its citations
 * is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and
 * `{citations}` how many there were, in decimal digits. `reason` says why: the
 * answer's `declined`, or its `kind` where it states none, or the failure's
 * words where the asking failed.
 *
 * protocol/specs/src/worker/messages.json, /logged/20/fields/resourceId.
 */
export function workerMessagesLoggedPdfTextAbsentFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A PDF the job made whose text is not to be had, so that none of its citations
 * is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and
 * `{citations}` how many there were, in decimal digits. `reason` says why: the
 * answer's `declined`, or its `kind` where it states none, or the failure's
 * words where the asking failed.
 *
 * protocol/specs/src/worker/messages.json, /logged/20/fields/citations.
 */
export function workerMessagesLoggedPdfTextAbsentFieldsCitations(placeholders: {
  readonly citations: string;
}): string {
  return `${placeholders.citations}`;
}

/**
 * A citation whose claim is not in the PDF's text where the compiler says it
 * ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource,
 * `{citedResourceId}` the resource it cites, and `{landedPage}` the page the
 * compiler says, in decimal digits. `exactPreview` is the claim, or its first
 * 80 code points.
 *
 * protocol/specs/src/worker/messages.json, /logged/21/fields/jobId.
 */
export function workerMessagesLoggedCitationUnfoundFieldsJobId(placeholders: {
  readonly jobId: string;
}): string {
  return `${placeholders.jobId}`;
}

/**
 * A citation whose claim is not in the PDF's text where the compiler says it
 * ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource,
 * `{citedResourceId}` the resource it cites, and `{landedPage}` the page the
 * compiler says, in decimal digits. `exactPreview` is the claim, or its first
 * 80 code points.
 *
 * protocol/specs/src/worker/messages.json, /logged/21/fields/resourceId.
 */
export function workerMessagesLoggedCitationUnfoundFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A citation whose claim is not in the PDF's text where the compiler says it
 * ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource,
 * `{citedResourceId}` the resource it cites, and `{landedPage}` the page the
 * compiler says, in decimal digits. `exactPreview` is the claim, or its first
 * 80 code points.
 *
 * protocol/specs/src/worker/messages.json, /logged/21/fields/citedResourceId.
 */
export function workerMessagesLoggedCitationUnfoundFieldsCitedResourceId(placeholders: {
  readonly citedResourceId: string;
}): string {
  return `${placeholders.citedResourceId}`;
}

/**
 * A citation whose claim is not in the PDF's text where the compiler says it
 * ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource,
 * `{citedResourceId}` the resource it cites, and `{landedPage}` the page the
 * compiler says, in decimal digits. `exactPreview` is the claim, or its first
 * 80 code points.
 *
 * protocol/specs/src/worker/messages.json, /logged/21/fields/landedPage.
 */
export function workerMessagesLoggedCitationUnfoundFieldsLandedPage(placeholders: {
  readonly landedPage: string;
}): string {
  return `${placeholders.landedPage}`;
}
