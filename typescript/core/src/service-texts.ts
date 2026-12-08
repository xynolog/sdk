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
 * `{members}` is one line of `members` for each way it is not, each on a line
 * of its own.
 *
 * protocol/specs/src/service-environment/boot-refusals.json,
 * /refusals/3/refusal.
 */
export function serviceEnvironmentBootRefusalsRefusalsInvalid(placeholders: {
  readonly path: string;
  readonly service: string;
  readonly schema: string;
  readonly members: string;
}): string {
  return `${placeholders.path} is not a ${placeholders.service} configuration document (${placeholders.schema}):
${placeholders.members}`;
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
 * An object without a member its schema requires: `{pointer}` is the object's
 * JSON pointer, `/` for the document itself, and `{member}` the member.
 *
 * protocol/specs/src/service-environment/boot-refusals.json, /members/0/line.
 */
export function serviceEnvironmentBootRefusalsMembersMissing(placeholders: {
  readonly pointer: string;
  readonly member: string;
}): string {
  return `  ${placeholders.pointer} is missing ${placeholders.member}`;
}

/**
 * An object with members its schema does not declare: `{pointer}` is the
 * object's JSON pointer, `/` for the document itself, and `{members}` the
 * members, joined by `, `.
 *
 * protocol/specs/src/service-environment/boot-refusals.json, /members/1/line.
 */
export function serviceEnvironmentBootRefusalsMembersUndeclared(placeholders: {
  readonly pointer: string;
  readonly members: string;
}): string {
  return `  ${placeholders.pointer} does not declare ${placeholders.members}`;
}

/**
 * Any other way a member is not its schema's: `{pointer}` is the member's JSON
 * pointer, and `{why}` the validator's words, which vary and never carry the
 * member's value.
 *
 * protocol/specs/src/service-environment/boot-refusals.json, /members/2/line.
 */
export function serviceEnvironmentBootRefusalsMembersOther(placeholders: {
  readonly pointer: string;
  readonly why: string;
}): string {
  return `  ${placeholders.pointer} ${placeholders.why}`;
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
 * The document is not a WorkerConfig: `{path}` is the path as it was given, and
 * `{reasons}` one line of `reasons`, for the first way it is not.
 *
 * protocol/specs/src/worker/messages.json, /boot/3/refusal.
 */
export function workerMessagesBootInvalid(placeholders: {
  readonly path: string;
  readonly reasons: string;
}): string {
  return `${placeholders.path} is not a worker configuration document (WorkerConfig):
${placeholders.reasons}`;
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
 * Two of `knowledgeBases` name one `domain`: `{later}` is the index of the
 * later, and `{earlier}` of the earlier, each in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /boot/8/refusal.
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
 * protocol/specs/src/worker/messages.json, /boot/9/refusal.
 */
export function workerMessagesBootNoneAdmits(): string {
  return 'No knowledge base admits this worker: each of its knowledgeBases refused it';
}

/**
 * The service cannot listen on its `port`: `{port}` is the port, in decimal
 * digits, and `{why}` the system's reason, which varies.
 *
 * protocol/specs/src/worker/messages.json, /boot/10/refusal.
 */
export function workerMessagesBootCannotListen(placeholders: {
  readonly port: string;
  readonly why: string;
}): string {
  return `Cannot listen on port ${placeholders.port}: ${placeholders.why}`;
}

/**
 * An object without a member its schema requires: `{member}` is the member's
 * name.
 *
 * protocol/specs/src/worker/messages.json, /reasons/0/line.
 */
export function workerMessagesReasonsMissing(placeholders: {
  readonly member: string;
}): string {
  return `  Missing required property: ${placeholders.member}`;
}

/**
 * Any other way the document is not its schema's: `{member}` is the names on
 * the way from the document to the member, joined by `.`, with no index of an
 * array.
 *
 * protocol/specs/src/worker/messages.json, /reasons/1/line.
 */
export function workerMessagesReasonsOther(placeholders: {
  readonly member: string;
}): string {
  return `  ${placeholders.member}: is not what the schema states`;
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
 * An Anthropic engine's request refused: `{said}` is what its client says of
 * the refusal, which varies, and carries the refusal's status and the words of
 * its body's `error.message`.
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
 * An answer the provider withheld: `{why}` is ` ({category})` where it states a
 * category and `: {explanation}` where it states an explanation, in that order,
 * each left out where it states none.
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
 * A yield job for a media type the worker does not generate: `{mediaType}` is
 * the job's `outputMediaType`, and `{generatable}` each media type
 * definitions/tables/media_types/registry.ml says is generatable, in its order,
 * joined by ` or `.
 *
 * protocol/specs/src/worker/messages.json, /errors/15/error.
 */
export function workerMessagesErrorsUnsupportedOutput(placeholders: {
  readonly mediaType: string;
  readonly generatable: string;
}): string {
  return `Unsupported outputMediaType for generation: ${placeholders.mediaType}. Generation produces ${placeholders.generatable}.`;
}

/**
 * A yield job whose prompt and length are together over its model's window:
 * `{promptTokens}` is the tokens of the prompt, `{maxTokens}` the job's
 * `maxTokens`, `{model}` the model, and `{contextTokens}` its window, each
 * number in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /errors/16/error.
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
