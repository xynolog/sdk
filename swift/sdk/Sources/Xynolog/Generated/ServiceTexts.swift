// Generated from the services' tables of protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/service_texts/swift.ml)
import Foundation

/// A resource's event stream: a directory of event files. Its path in its tree, `/`-separated.
///
/// protocol/specs/src/archivist/layout.json, /eventStream/path.
public func archivistLayoutEventStreamPath(shard: String, resourceId: String) -> String {
  return [".xynolog/events/", shard, "/", resourceId].joined()
}

/// The files of a stream. A file's name, `{number}` its number in `digits` decimal digits.
///
/// protocol/specs/src/archivist/layout.json, /eventFile/name.
public func archivistLayoutEventFileName(number: UInt) -> String {
  return ["events-", String(format: "%06lu", number), ".jsonl"].joined()
}

/// A resource's view, in the state directory. Its path in its tree, `/`-separated.
///
/// protocol/specs/src/archivist/layout.json, /view/path.
public func archivistLayoutViewPath(shard: String, resourceId: String) -> String {
  return ["resources/", shard, "/", resourceId, ".json"].joined()
}

/// An entry of the storage-uri index, which names the resource whose content is at a storage URI. Its path in its tree, `/`-separated.
///
/// protocol/specs/src/archivist/layout.json, /storageUriIndex/path.
public func archivistLayoutStorageUriIndexPath(shard: String, uriHash: String) -> String {
  return ["projections/storage-uri/", shard, "/", uriHash, ".json"].joined()
}

/// An entry of the anchored-text store, keyed by the checksum of the content it was extracted from. Its path in its tree, `/`-separated.
///
/// protocol/specs/src/archivist/layout.json, /anchoredTextEntry/path.
public func archivistLayoutAnchoredTextEntryPath(shard: String, contentChecksum: String) -> String {
  return [shard, "/", contentChecksum, ".json"].joined()
}

/// The working tree commits no `.xynolog/config.yaml`, so it declares no `site.domain` (step 3).
///
/// protocol/specs/src/archivist/messages.json, /boot/0/refusal.
public func archivistMessagesBootNoProjectFile() -> String {
  return
    "The knowledge base commits no .xynolog/config.yaml, so declares no site.domain: it is the identity this knowledge base acts under, and the audience it accepts tokens for"
}

/// The project file says `git.sync` is true, and git cannot be run in the root or says it is not inside a work tree (step 6): `{root}` is the document's `root`, and `{why}` git's or the system's reason, which varies.
///
/// protocol/specs/src/archivist/messages.json, /boot/1/refusal.
public func archivistMessagesBootNotACheckout(root: String, why: String) -> String {
  return [
    "The knowledge base's project file says git.sync is true, and ", root,
    " is not a git checkout (", why, "). Make it one (git init), or set git.sync to false.",
  ].joined()
}

/// The gateway does not answer its protected-resource metadata (step 5): `{gateway}` is the document's `gatewayUrl`, and `{reason}` why, which varies.
///
/// protocol/specs/src/archivist/messages.json, /boot/2/refusal.
public func archivistMessagesBootGatewaySilent(gateway: String, reason: String) -> String {
  return [
    "The gateway at ", gateway,
    " did not say which knowledge base it serves (/.well-known/oauth-protected-resource): ", reason,
  ].joined()
}

/// The gateway serves another knowledge base than the tree (step 5): `{gateway}` is the document's `gatewayUrl`, `{served}` the `resource` its metadata names, `{root}` the document's `root`, `{tree}` the tree's audience (`https://<domain>`, each `:` written `/`), and `{did}` the tree's DID.
///
/// protocol/specs/src/archivist/messages.json, /boot/3/refusal.
public func archivistMessagesBootGatewayElsewhere(
  gateway: String, served: String, root: String, tree: String, did: String
) -> String {
  return [
    "The gateway at ", gateway, " serves ", served, ", and the tree at ", root, " is ", tree, " (",
    did, ")",
  ].joined()
}

/// A reply whose JSON is larger than a bus message may be: `{bytes}` is its size in bytes, and `{maxBodyBytes}` `POST /bus/emit`'s `x-xynolog-limits.maxBodyBytes` in the gateway's API.
///
/// protocol/specs/src/archivist/messages.json, /unsent/0/message.
public func archivistMessagesUnsentTooLarge(bytes: String, maxBodyBytes: String) -> String {
  return [
    "The answer could not be sent: it is ", bytes, " bytes, and a bus message may be ",
    maxBodyBytes,
  ].joined()
}

/// Any other reply that cannot be sent, once the transport gives up: `{why}` is why, which varies.
///
/// protocol/specs/src/archivist/messages.json, /unsent/1/message.
public func archivistMessagesUnsentNotSent(why: String) -> String {
  return ["The answer could not be sent: ", why].joined()
}

/// A sender holding the worker role whose command cites no `jobId`.
///
/// protocol/specs/src/archivist/messages.json, /refusals/0/message.
public func archivistMessagesRefusalsUncitedWorker(channel: String) -> String {
  return [channel, " refused: a worker-role emitter must cite the job it fulfils in `jobId`"]
    .joined()
}

/// A command citing a job that the log of the resource it is checked against holds no `job:assigned` of, and that did not make the resource: `{jobId}` is the cited job, and `{resourceId}` that resource.
///
/// protocol/specs/src/archivist/messages.json, /refusals/1/message.
public func archivistMessagesRefusalsUnassignedJob(
  channel: String, jobId: String, resourceId: String
) -> String {
  return [
    channel, " refused: cites job ", jobId, ", but the log of ", resourceId,
    " holds no assignment of it, and the job did not make it",
  ].joined()
}

/// A command citing a job whose recorded holder is not its sender: `{jobId}` is the cited job, `{holder}` the assignment's `holder` or the sender of the `yield:created` the job made, and `{writer}` the command's sender.
///
/// protocol/specs/src/archivist/messages.json, /refusals/2/message.
public func archivistMessagesRefusalsNotTheHolder(
  channel: String, jobId: String, holder: String, writer: String
) -> String {
  return [
    channel, " refused: job ", jobId, "'s recorded holder is ", holder, ", not the writer ", writer,
  ].joined()
}

/// A `yield:create` that cites a job and names no `generatedFrom.resourceId`.
///
/// protocol/specs/src/archivist/messages.json, /refusals/3/message.
public func archivistMessagesRefusalsSourcelessCreate() -> String {
  return
    "yield:create refused: a create citing a job must name the source resource its job was assigned on (generatedFrom.resourceId)"
}

/// A `yield:create` whose `generator` is a list.
///
/// protocol/specs/src/archivist/messages.json, /refusals/4/message.
public func archivistMessagesRefusalsMultiAgentCreate() -> String {
  return
    "yield:create refused: a multi-agent generator is not supported; derivation binds one generator to the executor"
}

/// A supplied generator that is not the command's sender: `{generator}` is the generator's `@id`, and `{executor}` the sender.
///
/// protocol/specs/src/archivist/messages.json, /refusals/5/message.
public func archivistMessagesRefusalsGeneratorNotExecutor(
  channel: String, generator: String, executor: String
) -> String {
  return [channel, " refused: generator ", generator, " is not the executor ", executor].joined()
}

/// A supplied generator from a sender that is not software: `{executor}` is the sender.
///
/// protocol/specs/src/archivist/messages.json, /refusals/6/message.
public func archivistMessagesRefusalsExecutorNotSoftware(channel: String, executor: String)
  -> String
{
  return [
    channel, " refused: a generator was supplied, but the executor ", executor, " is not software",
  ].joined()
}

/// An annotation that arrives with a `creator`: `{annotationId}` is its `id`.
///
/// protocol/specs/src/archivist/messages.json, /refusals/7/message.
public func archivistMessagesRefusalsAnnotationWithCreator(channel: String, annotationId: String)
  -> String
{
  return [
    channel, " refused: `creator` on annotation ", annotationId,
    " is derived by the knowledge base, never sent",
  ].joined()
}

/// An annotation whose `generator` is a list: `{annotationId}` is its `id`.
///
/// protocol/specs/src/archivist/messages.json, /refusals/8/message.
public func archivistMessagesRefusalsMultiAgentAnnotation(channel: String, annotationId: String)
  -> String
{
  return [
    channel, " refused: annotation ", annotationId,
    " carries a multi-agent generator; derivation binds one generator to the executor",
  ].joined()
}

/// A target whose resource's content cannot be annotated: `{mediaType}` is its media type.
///
/// protocol/specs/src/archivist/messages.json, /refusals/9/message.
public func archivistMessagesRefusalsNotAnnotatable(mediaType: String) -> String {
  return ["\"", mediaType, "\" cannot be annotated"].joined()
}

/// A storage URI that does not begin `file://`: `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /refusals/10/message.
public func archivistMessagesRefusalsStorageUriScheme(uri: String) -> String {
  return ["Invalid storage URI (must start with file://): ", uri].joined()
}

/// A storage URI naming a place outside the working tree: `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /refusals/11/message.
public func archivistMessagesRefusalsStorageUriOutside(uri: String) -> String {
  return ["Invalid storage URI (must name a file inside the working tree): ", uri].joined()
}

/// Content registered whose file is not the checksum expected: `{uri}` is the URI, `{expected}` the first 8 characters of the checksum expected, and `{actual}` the first 8 of the file's.
///
/// protocol/specs/src/archivist/messages.json, /refusals/12/message.
public func archivistMessagesRefusalsChecksumMismatch(uri: String, expected: String, actual: String)
  -> String
{
  return [
    "Checksum mismatch for ", uri, ": expected ", expected, "... but got ", actual,
    "...\u{a}The file on disk differs from the recorded checksum. Has it been modified since staging?",
  ].joined()
}

/// A `mark:unarchive` naming a storage URI with no file at it: `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /refusals/13/message.
public func archivistMessagesRefusalsUnarchiveWithoutFile(uri: String) -> String {
  return ["Cannot unarchive: file not found at ", uri].joined()
}

/// Types to add that are not in the vocabulary: `{types}` is each that is not, in the order the command names them, joined by `, `.
///
/// protocol/specs/src/archivist/messages.json, /refusals/14/message.
public func archivistMessagesRefusalsEntityTypeNotRegistered(types: String) -> String {
  return ["Entity type not registered: ", types].joined()
}

/// A resource the Archivist holds no view of, one with no events; and, for `mark:create-request`, a target whose resource's view holds no representation, so names no media type to annotate.
///
/// protocol/specs/src/archivist/messages.json, /refusals/15/message.
public func archivistMessagesRefusalsResourceNotFound() -> String {
  return "Resource not found"
}

/// An annotation the resource's view does not hold.
///
/// protocol/specs/src/archivist/messages.json, /refusals/16/message.
public func archivistMessagesRefusalsAnnotationNotFound() -> String {
  return "Annotation not found"
}

/// A path outside the working tree.
///
/// protocol/specs/src/archivist/messages.json, /refusals/17/message.
public func archivistMessagesRefusalsPathEscapes() -> String {
  return "path escapes project root"
}

/// A path of the working tree that is not there.
///
/// protocol/specs/src/archivist/messages.json, /refusals/18/message.
public func archivistMessagesRefusalsPathNotFound() -> String {
  return "path not found"
}

/// A token asked for a resource with no view.
///
/// protocol/specs/src/archivist/messages.json, /refusals/19/message.
public func archivistMessagesRefusalsCloneSourceNotFound() -> String {
  return "Resource not found"
}

/// A token asked for a resource whose content is not in the working tree.
///
/// protocol/specs/src/archivist/messages.json, /refusals/20/message.
public func archivistMessagesRefusalsCloneContentNotFound() -> String {
  return "Resource content not found"
}

/// A token the Archivist did not issue, or has forgotten or spent.
///
/// protocol/specs/src/archivist/messages.json, /refusals/21/message.
public func archivistMessagesRefusalsInvalidToken() -> String {
  return "Invalid or expired token"
}

/// A token issued more than fifteen minutes before.
///
/// protocol/specs/src/archivist/messages.json, /refusals/22/message.
public func archivistMessagesRefusalsTokenExpired() -> String {
  return "Token expired"
}

/// A token whose resource is no longer held.
///
/// protocol/specs/src/archivist/messages.json, /refusals/23/message.
public func archivistMessagesRefusalsTokenSourceNotFound() -> String {
  return "Source resource not found"
}

/// A listing of the log's streams that failed.
///
/// protocol/specs/src/archivist/messages.json, /http/0/error.
public func archivistMessagesHttpStreamListingFailed() -> String {
  return "stream listing failed"
}

/// A `fromSequence` that is not an integer of at least 1 in decimal digits, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/1/error.
public func archivistMessagesHttpEventsBadRequest() -> String {
  return "resourceId path segment and integer fromSequence >= 1 are required"
}

/// A read of the stream that failed.
///
/// protocol/specs/src/archivist/messages.json, /http/2/error.
public func archivistMessagesHttpEventReadFailed() -> String {
  return "event read failed"
}

/// A file missing from the working tree.
///
/// protocol/specs/src/archivist/messages.json, /http/3/error.
public func archivistMessagesHttpContentReadFailed() -> String {
  return "content read failed"
}

/// No view of the resource: `{id}` is the path's id.
///
/// protocol/specs/src/archivist/messages.json, /http/4/error.
public func archivistMessagesHttpContentNoResource(id: String) -> String {
  return ["Resource not found: ", id].joined()
}

/// A view with no storage URI: `{id}` is the path's id.
///
/// protocol/specs/src/archivist/messages.json, /http/5/error.
public func archivistMessagesHttpContentNoRepresentation(id: String) -> String {
  return ["Resource representation not found: no storageUri for ", id].joined()
}

/// A resource with no events.
///
/// protocol/specs/src/archivist/messages.json, /http/6/error.
public func archivistMessagesHttpJsonldNotFound() -> String {
  return "Resource not found"
}

/// No view of the resource, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/7/error.
public func archivistMessagesHttpAnnotationsNotFound() -> String {
  return "Resource not found"
}

/// A read of the store that failed.
///
/// protocol/specs/src/archivist/messages.json, /http/8/error.
public func archivistMessagesHttpAnchoredTextReadFailed() -> String {
  return "anchored-text read failed"
}

/// A body that is not an AnchoredTextWrite: `{why}` is why, which varies.
///
/// protocol/specs/src/archivist/messages.json, /http/9/error.
public func archivistMessagesHttpAnchoredTextNotAWrite(why: String) -> String {
  return ["The body is no AnchoredTextWrite: ", why].joined()
}

/// No view of the resource, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/10/error.
public func archivistMessagesHttpAnchoredTextWriteNotFound() -> String {
  return "Resource not found"
}

/// No view of the resource, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/11/error.
public func archivistMessagesHttpAnchoredTextStoredNotFound() -> String {
  return "Resource not found"
}

/// No entry stored for the resource's content under the stamp stated.
///
/// protocol/specs/src/archivist/messages.json, /http/12/error.
public func archivistMessagesHttpAnchoredTextNoEntry() -> String {
  return "No entry is stored for this content"
}

/// An upload without `Xynolog-Principal`.
///
/// protocol/specs/src/archivist/messages.json, /http/13/error.
public func archivistMessagesHttpUploadUnattributed() -> String {
  return "Xynolog-Principal is required: the record attributes every resource to someone"
}

/// A body that is not `multipart/form-data`.
///
/// protocol/specs/src/archivist/messages.json, /http/14/error.
public func archivistMessagesHttpUploadNotMultipart() -> String {
  return "The body is not multipart/form-data"
}

/// A `format` whose media type is not one Xynolog knows: `{type}` is the media type.
///
/// protocol/specs/src/archivist/messages.json, /http/15/error.
public func archivistMessagesHttpUploadUnsupportedMedia(type: String) -> String {
  return ["Unsupported media type: ", type].joined()
}

/// An `Idempotency-Key` whose resource was recorded from other fields or other bytes, a copy's key sent with no clone token, or a new resource's sent with one.
///
/// protocol/specs/src/archivist/messages.json, /http/16/error.
public func archivistMessagesHttpUploadKeyReused() -> String {
  return "This Idempotency-Key names a resource recorded from other fields or other bytes"
}

/// A record that is refused: `{refusal}` is the refusal's message, as `refusals` states it for `yield:create`, or `yield:clone-create` with a clone token.
///
/// protocol/specs/src/archivist/messages.json, /http/17/error.
public func archivistMessagesHttpUploadRefused(refusal: String) -> String {
  return [refusal].joined()
}

/// A line of the log that is not an event, found when the views are rebuilt: `{path}` is its event file's path, and `{line}` its line number, counted from 1.
///
/// protocol/specs/src/archivist/messages.json, /logged/0/fields/what.
public func archivistMessagesLoggedNotAnEventFieldsWhat(path: String, line: String) -> String {
  return [path, " line ", line, " is not an event"].joined()
}

/// A `job:create` with no `_userId` (check 1). The gateway stamps `_userId` on every frame it accepts, so only a frame that reached the bus around it is refused so.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/0/message.
public func dispatcherMessagesRefusalsCreateWithoutUser() -> String {
  return "_userId is required (injected by bus gateway)"
}

/// A `mark` linking job, or a `yield` job, naming entity types that are not registered (checks 2 and 5): `{types}` is each that is not, in the order the job names them, joined by `, `.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/1/message.
public func dispatcherMessagesRefusalsEntityTypeNotRegistered(types: String) -> String {
  return ["Entity type not registered: ", types].joined()
}

/// A `mark` tagging job whose `schemaId` names no registered tag schema (check 3): `{schemaId}` is the `schemaId`.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/2/message.
public func dispatcherMessagesRefusalsTagSchemaNotRegistered(schemaId: String) -> String {
  return ["Tag schema not registered: ", schemaId].joined()
}

/// A `yield` job given parameters GenerationJobParams does not name (check 4): `{params}` is each, in the order the job gives them, joined by `, `.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/3/message.
public func dispatcherMessagesRefusalsYieldParameter(params: String) -> String {
  return ["a yield job takes no parameter ", params].joined()
}

/// A `job:claim` whose `_roles` does not hold the worker role, checked before the queue is consulted.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/4/message.
public func dispatcherMessagesRefusalsNotAWorker() -> String {
  return "job:claim refused: the caller is not a worker for this knowledge base"
}

/// A `job:claim` from a worker that no pending job matches: a decline, not an error.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/5/message.
public func dispatcherMessagesRefusalsNonePending() -> String {
  return "No pending job matches the claim"
}

/// A `job:claim` from a worker with no `_userId`, checked after the transition, which leaves the job `running`. The gateway stamps `_userId` on every frame it accepts, so only a frame that reached the bus around it is refused so.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/6/message.
public func dispatcherMessagesRefusalsClaimWithoutUser() -> String {
  return "job:claim missing _userId (gateway injection)"
}

/// A `job:status-requested` naming a job the queue holds no record of: never created, or deleted by retention.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/7/message.
public func dispatcherMessagesRefusalsJobNotFound() -> String {
  return "Job not found"
}

/// The dead-worker sweep's, for a running job with no write for `staleRunningMs`: `{minutes}` is `staleRunningMs` divided by 60000, as the shortest decimal that reads back as that number, with no `.0` when it is whole.
///
/// protocol/specs/src/dispatcher/messages.json, /errors/0/error.
public func dispatcherMessagesErrorsPresumedDead(minutes: String) -> String {
  return ["worker presumed dead — no progress within ", minutes, " minutes"].joined()
}

/// Its claims beside `iat` and `exp`, each filled as the table says.
///
/// protocol/specs/src/gateway/media-token.json, /claims/iss.
public func gatewayMediaTokenClaimsIss(domain: String) -> String {
  return [domain].joined()
}

/// Its claims beside `iat` and `exp`, each filled as the table says.
///
/// protocol/specs/src/gateway/media-token.json, /claims/sub.
public func gatewayMediaTokenClaimsSub(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A protected operation, asked with no credential: no `Authorization` header, a scheme that is not `Bearer`, a `Bearer` with no token, or a media token anywhere it is not accepted.
///
/// protocol/specs/src/gateway/messages.json, /messages/0/error.
public func gatewayMessagesMessagesNoCredential() -> String {
  return "Unauthorized"
}

/// A bearer token the gateway does not accept.
///
/// protocol/specs/src/gateway/messages.json, /messages/1/error.
public func gatewayMessagesMessagesRefusedToken() -> String {
  return "Invalid token"
}

/// A media token `GET /api/resources/{id}` does not accept: expired, of another knowledge base, of another resource, or not one.
///
/// protocol/specs/src/gateway/messages.json, /messages/2/error.
public func gatewayMessagesMessagesRefusedMediaToken() -> String {
  return "Invalid media token"
}

/// Any of the 401s above, once the refusals its holder has had have used their allowance.
///
/// protocol/specs/src/gateway/messages.json, /messages/3/error.
public func gatewayMessagesMessagesRefusalRate() -> String {
  return "The credential was refused, and its holder's refused requests have used their allowance"
}

/// An operation whose body is JSON, given one that is not.
///
/// protocol/specs/src/gateway/messages.json, /messages/4/error.
public func gatewayMessagesMessagesNotJson() -> String {
  return "The body is not JSON"
}

/// An operation that requires an `Idempotency-Key`, asked without one.
///
/// protocol/specs/src/gateway/messages.json, /messages/5/error.
public func gatewayMessagesMessagesNoIdempotencyKey() -> String {
  return "The request carries no Idempotency-Key"
}

/// An `Idempotency-Key` with a character that is not visible ASCII.
///
/// protocol/specs/src/gateway/messages.json, /messages/6/error.
public func gatewayMessagesMessagesIdempotencyKeyNotText() -> String {
  return "The Idempotency-Key is not text: only visible ASCII characters"
}

/// An `Idempotency-Key` shorter or longer than its parameter allows: `{minLength}` and `{maxLength}` are its schema's.
///
/// protocol/specs/src/gateway/messages.json, /messages/7/error.
public func gatewayMessagesMessagesIdempotencyKeyLength(minLength: String, maxLength: String)
  -> String
{
  return ["The Idempotency-Key must be ", minLength, " to ", maxLength, " characters"].joined()
}

/// An emit on a channel the bus registry does not register: `{channel}` is the one it named.
///
/// protocol/specs/src/gateway/messages.json, /messages/8/error.
public func gatewayMessagesMessagesUnknownChannel(channel: String) -> String {
  return ["Unknown channel: ", channel].joined()
}

/// An emit on a channel no principal may emit through the gateway: one that never leaves a process, or one the gateway publishes itself (the bus registry's `mayEmit`). `{channel}` is the one it named.
///
/// protocol/specs/src/gateway/messages.json, /messages/9/error.
public func gatewayMessagesMessagesNotEmitted(channel: String) -> String {
  return [channel, " is not emitted through the gateway"].joined()
}

/// An emit on a channel only a principal holding a role may emit, by one whose token does not carry it (the bus registry's `mayEmit`): `{channel}` is the channel, and `{role}` the role.
///
/// protocol/specs/src/gateway/messages.json, /messages/10/error.
public func gatewayMessagesMessagesEmitForbidden(role: String, channel: String) -> String {
  return ["Only a principal holding ", role, " may emit ", channel].joined()
}

/// An emit whose payload its channel's schema refuses: `{channel}` is the channel, and `{problems}` each refusal, as `<the member's JSON Pointer, or root>: <the refusal>`, joined by `; `.
///
/// protocol/specs/src/gateway/messages.json, /messages/11/error.
public func gatewayMessagesMessagesInvalidPayload(channel: String, problems: String) -> String {
  return ["Invalid payload for ", channel, ": ", problems].joined()
}

/// An emit that carries a `correlationId` and no `clientId`: `{channel}` is its channel.
///
/// protocol/specs/src/gateway/messages.json, /messages/12/error.
public func gatewayMessagesMessagesCorrelationWithoutClient(channel: String) -> String {
  return ["clientId is required to emit ", channel, " with a correlationId"].joined()
}

/// A subscription with no global channel and no scoped entry.
///
/// protocol/specs/src/gateway/messages.json, /messages/13/error.
public func gatewayMessagesMessagesNoSubscription() -> String {
  return "At least one global channel or scoped entry is required"
}

/// A subscription whose `scoped` names one scope twice: `{scope}` is that scope.
///
/// protocol/specs/src/gateway/messages.json, /messages/14/error.
public func gatewayMessagesMessagesDuplicateScope(scope: String) -> String {
  return ["duplicate scope \"", scope, "\" in matrix"].joined()
}

/// A path the gateway does not serve, or a method a path it serves does not take.
///
/// protocol/specs/src/gateway/messages.json, /messages/15/error.
public func gatewayMessagesMessagesNotFound() -> String {
  return "Not found"
}

/// A resource the knowledge base does not hold: an `{id}` that is no ResourceId, one the Archivist holds no view of, or one whose bytes the Archivist answers it does not hold the resource of.
///
/// protocol/specs/src/gateway/messages.json, /messages/16/error.
public func gatewayMessagesMessagesResourceNotFound() -> String {
  return "Resource not found"
}

/// A resource the knowledge base holds, whose bytes the Archivist answers it does not hold.
///
/// protocol/specs/src/gateway/messages.json, /messages/17/error.
public func gatewayMessagesMessagesRepresentationNotFound() -> String {
  return "Resource representation not found"
}

/// An emit whose `correlationId` another client has claimed: `{correlationId}` is it.
///
/// protocol/specs/src/gateway/messages.json, /messages/18/error.
public func gatewayMessagesMessagesCorrelationClaimed(correlationId: String) -> String {
  return ["correlationId ", correlationId, " is already claimed"].joined()
}

/// A body larger than its operation's `maxBodyBytes`, which `{maxBodyBytes}` is.
///
/// protocol/specs/src/gateway/messages.json, /messages/19/error.
public func gatewayMessagesMessagesTooLarge(maxBodyBytes: String) -> String {
  return ["The body is larger than ", maxBodyBytes, " bytes, this operation's maxBodyBytes"]
    .joined()
}

/// An emit sent again under its `Idempotency-Key` with another body.
///
/// protocol/specs/src/gateway/messages.json, /messages/20/error.
public func gatewayMessagesMessagesIdempotencyKeyReused() -> String {
  return "This Idempotency-Key was first sent with another body"
}

/// An emit past its principal's emit-rate bucket.
///
/// protocol/specs/src/gateway/messages.json, /messages/21/error.
public func gatewayMessagesMessagesEmitRate() -> String {
  return "This principal's emits have used its bucket"
}

/// A request on the bus past its client's unanswered requests: `{max}` is the most it may hold.
///
/// protocol/specs/src/gateway/messages.json, /messages/22/error.
public func gatewayMessagesMessagesUnansweredRequests(max: String) -> String {
  return ["client has ", max, " unanswered requests; retry when one settles"].joined()
}

/// A subscription past the streams its principal may hold.
///
/// protocol/specs/src/gateway/messages.json, /messages/23/error.
public func gatewayMessagesMessagesStreams() -> String {
  return "This principal holds as many streams as it may"
}

/// A fault of the gateway's own; its log says what.
///
/// protocol/specs/src/gateway/messages.json, /messages/24/error.
public func gatewayMessagesMessagesInternal() -> String {
  return "Internal server error"
}

/// A read or an upload the Archivist did not answer as its API states: it could not be reached, it did not answer in time, it refused the gateway, or it answered what its API does not; or the gateway could not get its own service token to ask it with.
///
/// protocol/specs/src/gateway/messages.json, /messages/25/error.
public func gatewayMessagesMessagesContentStoreUnavailable() -> String {
  return "Content store unavailable"
}

/// An emit, or anything that reads or writes a table the replicas share, while the signal plane's broker is not connected.
///
/// protocol/specs/src/gateway/messages.json, /messages/26/error.
public func gatewayMessagesMessagesPlaneUnavailable() -> String {
  return "The signal plane is unavailable: its broker is not connected"
}

/// A subscription past the queued bytes the gateway can hold.
///
/// protocol/specs/src/gateway/messages.json, /messages/27/error.
public func gatewayMessagesMessagesCapacity() -> String {
  return "The gateway holds as many queued bytes as it can"
}

/// A request on the bus that no subscriber answers: `{channel}` is the request's channel. Its payload carries no stamp.
///
/// protocol/specs/src/gateway/messages.json, /failures/0/message.
public func gatewayMessagesFailuresPeerUnavailable(channel: String) -> String {
  return ["No subscriber for ", channel, ": the service that answers it is not connected"].joined()
}

/// The `WWW-Authenticate` of a 401. For a request that presents no credential. The challenge. `{origin}` is the origin the Unauthorized response names: `http://` and the request's `Host`, or, for a request that names none, the gateway's `publicUrl`.
///
/// protocol/specs/src/gateway/messages.json, /challenges/noCredential.
public func gatewayMessagesChallengesNoCredential(origin: String) -> String {
  return ["Bearer resource_metadata=\"", origin, "/.well-known/oauth-protected-resource\""].joined()
}

/// The `WWW-Authenticate` of a 401. For a request whose credential, a bearer token or a media token, is refused. The challenge. `{origin}` is the origin the Unauthorized response names: `http://` and the request's `Host`, or, for a request that names none, the gateway's `publicUrl`.
///
/// protocol/specs/src/gateway/messages.json, /challenges/refused.
public func gatewayMessagesChallengesRefused(origin: String) -> String {
  return [
    "Bearer error=\"invalid_token\", resource_metadata=\"", origin,
    "/.well-known/oauth-protected-resource\"",
  ].joined()
}

/// A graph whose `type` is `memory`.
///
/// protocol/specs/src/librarian/messages.json, /boot/4/refusal.
public func librarianMessagesBootGraphInMemory() -> String {
  return
    "graph.type is memory: a graph held in the librarian's own memory is not the graph the Weaver writes"
}

/// A vector index whose `type` is `memory`.
///
/// protocol/specs/src/librarian/messages.json, /boot/5/refusal.
public func librarianMessagesBootVectorsInMemory() -> String {
  return
    "vectors.type is memory: an index held in the librarian's own memory is not the index the Smelter writes"
}

/// A `gather.settleTimeoutMs` that, with the milliseconds a gather can wait for the graph (LIBRARIAN.md § The knowledge graph), is not less than `heldJobStallMs` of definitions/tables/client/timing.ml: `{heldJobStallMs}` is that, `{graphWaitMs}` the wait for the graph, and `{bound}` the first less the second, each in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /boot/6/refusal.
public func librarianMessagesBootSettleTooLong(
  bound: String, graphWaitMs: String, heldJobStallMs: String
) -> String {
  return [
    "gather.settleTimeoutMs must be less than ", bound, ": with the ", graphWaitMs,
    " milliseconds a gather can wait for the graph, it is to end before a held job is called stalled (heldJobStallMs, ",
    heldJobStallMs, ")",
  ].joined()
}

/// `XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is unset or empty: `{variable}` is the first of the two that is, in that order.
///
/// protocol/specs/src/librarian/messages.json, /boot/7/refusal.
public func librarianMessagesBootServiceAccountUnset(variable: String) -> String {
  return [
    variable,
    " is not set in the librarian's environment: a librarian signs in as a service account",
  ].joined()
}

/// A member of the document names a variable that is unset or empty: `{member}` is that member, `graph.passwordEnv`, `embedding.apiKeyEnv`, `vectors.tokenEnv`, `matcher.apiKeyEnv` or `gatherer.apiKeyEnv`.
///
/// protocol/specs/src/librarian/messages.json, /boot/8/refusal.
public func librarianMessagesBootSecretUnset(member: String) -> String {
  return [member, " names a variable that is not set in the librarian's environment"].joined()
}

/// An actor whose provider always takes a key (definitions/tables/inference/provider_keys.ml) names no variable for one by its `apiKeyEnv`: `{actor}` is the actor, `matcher` or `gatherer`, `{provider}` its provider, and `{refused}` definitions/tables/worker/messages.ml's `factory` row `key-required`.
///
/// protocol/specs/src/librarian/messages.json, /boot/9/refusal.
public func librarianMessagesBootApiKeyUnnamed(actor: String, provider: String, refused: String)
  -> String
{
  return [
    actor, ".apiKeyEnv is not stated, and ", actor, ".engine.provider is ", provider, ": ", refused,
  ].joined()
}

/// An actor whose client is made with what the model catalogue says of its model, where the file `modelCatalogue` names cannot be read or states nothing of the model: `{catalogue}` is `modelCatalogue`, `{actor}` the actor, `matcher` or `gatherer`, and `{refused}` definitions/tables/worker/messages.ml's `factory` row `catalogue-unreadable` or `catalogue-lacks-model`.
///
/// protocol/specs/src/librarian/messages.json, /boot/10/refusal.
public func librarianMessagesBootCatalogueRefused(catalogue: String, actor: String, refused: String)
  -> String
{
  return ["modelCatalogue names ", catalogue, ", which does not serve the ", actor, ": ", refused]
    .joined()
}

/// An actor of a provider the implementation makes no client of: `{actor}` is the actor, `matcher` or `gatherer`, `{provider}` its provider, and `{refused}` definitions/tables/worker/messages.ml's `factory` row `not-made`.
///
/// protocol/specs/src/librarian/messages.json, /boot/11/refusal.
public func librarianMessagesBootProviderUnmade(actor: String, provider: String, refused: String)
  -> String
{
  return [actor, ".engine.provider is ", provider, ": ", refused].joined()
}

/// A request whose payload is not its channel's (LIBRARIAN.md § What it answers), answered or not: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml.
///
/// protocol/specs/src/librarian/messages.json, /logged/0/fields/channel.
public func librarianMessagesLoggedRequestMalformedFieldsChannel(channel: String) -> String {
  return [channel].joined()
}

/// A request whose payload is not its channel's (LIBRARIAN.md § What it answers), answered or not: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml.
///
/// protocol/specs/src/librarian/messages.json, /logged/0/fields/fault.
public func librarianMessagesLoggedRequestMalformedFieldsFault(fault: String) -> String {
  return [fault].joined()
}

/// A signal it follows (definitions/tables/librarian/followed.ml) whose payload is not its channel's: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml.
///
/// protocol/specs/src/librarian/messages.json, /logged/1/fields/channel.
public func librarianMessagesLoggedSignalMalformedFieldsChannel(channel: String) -> String {
  return [channel].joined()
}

/// A signal it follows (definitions/tables/librarian/followed.ml) whose payload is not its channel's: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml.
///
/// protocol/specs/src/librarian/messages.json, /logged/1/fields/fault.
public func librarianMessagesLoggedSignalMalformedFieldsFault(fault: String) -> String {
  return [fault].joined()
}

/// A view that only adds to an answer and cannot be read (LIBRARIAN.md § What a failed read does): `{resourceId}` is the resource it is the view of. `error` says why.
///
/// protocol/specs/src/librarian/messages.json, /logged/2/fields/resourceId.
public func librarianMessagesLoggedViewUnreadFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A reference search (LIBRARIAN.md § Reference search) that had neighbours the graph does not hold, or could not read, and the views do, so that each is described from its view: `{count}` is how many, in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /logged/4/fields/count.
public func librarianMessagesLoggedNeighboursFromViewsFieldsCount(count: String) -> String {
  return [count].joined()
}

/// A reference search (LIBRARIAN.md § Reference search) that had resources the vector index answered the graph does not hold, or could not read, and the views do, so that each is described from its view: `{count}` is how many, in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /logged/5/fields/count.
public func librarianMessagesLoggedVectorHitsFromViewsFieldsCount(count: String) -> String {
  return [count].joined()
}

/// A text search answered by meaning (LIBRARIAN.md § Text search) that had resources on its page the graph does not hold, or could not read, and the views do, so that each is described from its view: `{count}` is how many, in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /logged/6/fields/count.
public func librarianMessagesLoggedTextHitsFromViewsFieldsCount(count: String) -> String {
  return [count].joined()
}

/// A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of those are kept and are not, each in decimal digits. `topScore` and `bottomScore` are the highest and the lowest score of those resources, each null where there are none, and `floor` the semantic floor: three numbers.
///
/// protocol/specs/src/librarian/messages.json, /logged/7/fields/chunkHits.
public func librarianMessagesLoggedTextScoresFieldsChunkHits(chunkHits: String) -> String {
  return [chunkHits].joined()
}

/// A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of those are kept and are not, each in decimal digits. `topScore` and `bottomScore` are the highest and the lowest score of those resources, each null where there are none, and `floor` the semantic floor: three numbers.
///
/// protocol/specs/src/librarian/messages.json, /logged/7/fields/resources.
public func librarianMessagesLoggedTextScoresFieldsResources(resources: String) -> String {
  return [resources].joined()
}

/// A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of those are kept and are not, each in decimal digits. `topScore` and `bottomScore` are the highest and the lowest score of those resources, each null where there are none, and `floor` the semantic floor: three numbers.
///
/// protocol/specs/src/librarian/messages.json, /logged/7/fields/aboveFloor.
public func librarianMessagesLoggedTextScoresFieldsAboveFloor(aboveFloor: String) -> String {
  return [aboveFloor].joined()
}

/// A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of those are kept and are not, each in decimal digits. `topScore` and `bottomScore` are the highest and the lowest score of those resources, each null where there are none, and `floor` the semantic floor: three numbers.
///
/// protocol/specs/src/librarian/messages.json, /logged/7/fields/belowFloor.
public func librarianMessagesLoggedTextScoresFieldsBelowFloor(belowFloor: String) -> String {
  return [belowFloor].joined()
}

/// A gather of a resource the views hold, and the graph did not come to hold within the wait for it (LIBRARIAN.md § The two waits): `{resourceId}` is the resource, and `{lastSequence}` the sequence number its view states, in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /logged/9/fields/resourceId.
public func librarianMessagesLoggedGraphBehindFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A gather of a resource the views hold, and the graph did not come to hold within the wait for it (LIBRARIAN.md § The two waits): `{resourceId}` is the resource, and `{lastSequence}` the sequence number its view states, in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /logged/9/fields/lastSequence.
public func librarianMessagesLoggedGraphBehindFieldsLastSequence(lastSequence: String) -> String {
  return [lastSequence].joined()
}

/// A gather of a resource whose bytes the Smelter decided nothing of within the settle bound (LIBRARIAN.md § The two waits): `{resourceId}` is the resource.
///
/// protocol/specs/src/librarian/messages.json, /logged/10/fields/resourceId.
public func librarianMessagesLoggedIndexUnsettledFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A request for what refers to a resource, before anything is read (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource, and `{motivation}` the motivation the request names, or `all` where it names none.
///
/// protocol/specs/src/librarian/messages.json, /logged/11/fields/resourceId.
public func librarianMessagesLoggedCitationsSoughtFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A request for what refers to a resource, before anything is read (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource, and `{motivation}` the motivation the request names, or `all` where it names none.
///
/// protocol/specs/src/librarian/messages.json, /logged/11/fields/motivation.
public func librarianMessagesLoggedCitationsSoughtFieldsMotivation(motivation: String) -> String {
  return [motivation].joined()
}

/// A resource a page's annotations are on (LIBRARIAN.md § What refers to a resource) that the graph does not hold, or could not read, and the views do: `{resourceId}` is the resource.
///
/// protocol/specs/src/librarian/messages.json, /logged/12/fields/resourceId.
public func librarianMessagesLoggedCitingFromViewFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A resource a page's annotations are on that neither the graph nor a view that can be read describes, so that its entries state no name (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource. Where its view could not be read, `view-unread` is logged too.
///
/// protocol/specs/src/librarian/messages.json, /logged/13/fields/resourceId.
public func librarianMessagesLoggedCitingUndescribedFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// The one line the service writes to stderr, its refusal in place of `{refusal}`, before it exits.
///
/// protocol/specs/src/service-environment/boot-refusals.json, /line.
public func serviceEnvironmentBootRefusalsLine(refusal: String) -> String {
  return ["[fatal] ", refusal].joined()
}

/// Started without `--config <path>` or `--config=<path>` naming a path.
///
/// protocol/specs/src/service-environment/boot-refusals.json, /refusals/0/refusal.
public func serviceEnvironmentBootRefusalsRefusalsUnnamed(service: String) -> String {
  return ["The ", service, "'s configuration document is not named: start it with --config <path>"]
    .joined()
}

/// The path names no file the service can read: `{path}` is the path as it was given, and `{reason}` the system's reason, which varies.
///
/// protocol/specs/src/service-environment/boot-refusals.json, /refusals/1/refusal.
public func serviceEnvironmentBootRefusalsRefusalsUnreadable(
  service: String, path: String, reason: String, schema: String
) -> String {
  return [
    "Cannot read the ", service, "'s configuration document at ", path, " (", reason,
    "). The launcher writes it; a ", service, " started another way is given one (", schema,
    " in protocol/specs/).",
  ].joined()
}

/// The file is not JSON: `{path}` is the path as it was given, and `{reason}` the parser's reason, which varies.
///
/// protocol/specs/src/service-environment/boot-refusals.json, /refusals/2/refusal.
public func serviceEnvironmentBootRefusalsRefusalsNotJson(path: String, reason: String) -> String {
  return [path, " is not JSON: ", reason].joined()
}

/// The document is not its schema's: `{path}` is the path as it was given, and `{fault}` the document's first fault, named as a payload's is (TRANSPORT-CONTRACT.md § Identity), in the words definitions/tables/client/fault_words.ml says one in. A Gateway's `signal` of `nats` with no `servers`, which its schema does not refuse, `lacks` `signal.servers`.
///
/// protocol/specs/src/service-environment/boot-refusals.json, /refusals/3/refusal.
public func serviceEnvironmentBootRefusalsRefusalsInvalid(
  path: String, service: String, schema: String, fault: String
) -> String {
  return [path, " is not a ", service, " configuration document (", schema, "): ", fault].joined()
}

/// `XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is unset or empty: `{missing}` is each that is, in that order, joined by ` and `.
///
/// protocol/specs/src/service-environment/boot-refusals.json, /refusals/4/refusal.
public func serviceEnvironmentBootRefusalsRefusalsNoServiceAccount(missing: String, service: String)
  -> String
{
  return [
    missing, " not set — this ", service,
    " has no service account to sign in with.\u{a}The launcher passes both for each service it starts; a ",
    service,
    " started another way needs the client its realm registers for it (XYNOLOG_OIDC_CLIENT_ID=xynolog-",
    service, ").",
  ].joined()
}

/// A member of the document names an environment variable that is unset or empty: `{field}` is the member's JSON pointer, and `{name}` the variable.
///
/// protocol/specs/src/service-environment/boot-refusals.json, /refusals/5/refusal.
public func serviceEnvironmentBootRefusalsRefusalsUnset(field: String, name: String) -> String {
  return [field, " names the environment variable ", name, ", which is not set"].joined()
}

/// The lines of a service's logger. A line of the `simple` format.
///
/// protocol/specs/src/service-telemetry/log-lines.json, /logger/simple.
public func serviceTelemetryLogLinesLoggerSimple(timestamp: String, level: String, message: String)
  -> String
{
  return [timestamp, " [", level, "] ", message].joined()
}

/// The line the supervisor writes when it starts a service. The line.
///
/// protocol/specs/src/service-telemetry/log-lines.json, /supervisor/line.
public func serviceTelemetryLogLinesSupervisorLine(time: String, name: String, count: String)
  -> String
{
  return ["[supervise ", time, "] starting ", name, " (rapid failures so far: ", count, ")"]
    .joined()
}

/// The line the supervisor writes when it starts a service. What a service counts the lines that hold of, for each of its lives.
///
/// protocol/specs/src/service-telemetry/log-lines.json, /supervisor/counted.
public func serviceTelemetryLogLinesSupervisorCounted(name: String) -> String {
  return ["starting ", name].joined()
}

/// A knowledge base that answered `browse:kb-requested` with the domain the service's document names for it, which the service then serves (LIBRARIAN.md § Boot, SMELTER.md § Boot, WEAVER.md § Boot, WORKER-SERVICE.md R1): `{domain}` is that domain, and `{did}` the DID the knowledge base names the service's agent by.
///
/// protocol/specs/src/service-telemetry/messages.json, /logged/0/fields/domain.
public func serviceTelemetryMessagesLoggedConfirmedFieldsDomain(domain: String) -> String {
  return [domain].joined()
}

/// A knowledge base that answered `browse:kb-requested` with the domain the service's document names for it, which the service then serves (LIBRARIAN.md § Boot, SMELTER.md § Boot, WEAVER.md § Boot, WORKER-SERVICE.md R1): `{domain}` is that domain, and `{did}` the DID the knowledge base names the service's agent by.
///
/// protocol/specs/src/service-telemetry/messages.json, /logged/0/fields/did.
public func serviceTelemetryMessagesLoggedConfirmedFieldsDid(did: String) -> String {
  return [did].joined()
}

/// An attribute of the resource the services' spans and metrics are exported under. Its value when nothing says another, with `{service}` the service's name.
///
/// protocol/specs/src/service-telemetry/telemetry.json, /resource/0/default.
public func serviceTelemetryTelemetryResourceServiceName(service: String) -> String {
  return ["xynolog-", service].joined()
}

/// A rebuild of anchored text that could not do every resource it set out to (SMELTER.md § Rebuild): `{failed}` is how many it could not do, and `{total}` how many it set out to do, each in decimal digits.
///
/// protocol/specs/src/smelter/messages.json, /refusals/0/message.
public func smelterMessagesRefusalsRebuildIncomplete(failed: String, total: String) -> String {
  return [failed, " of ", total, " resources failed to re-anchor: see the Smelter's log"].joined()
}

/// A resource the Smelter decided not to index (SMELTER.md § What it decides): `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled` carries, `{mediaType}` the media type its bytes were read as, and `{checksum}` the checksum of those bytes.
///
/// protocol/specs/src/smelter/messages.json, /logged/0/fields/resourceId.
public func smelterMessagesLoggedNotIndexedFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A resource the Smelter decided not to index (SMELTER.md § What it decides): `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled` carries, `{mediaType}` the media type its bytes were read as, and `{checksum}` the checksum of those bytes.
///
/// protocol/specs/src/smelter/messages.json, /logged/0/fields/reason.
public func smelterMessagesLoggedNotIndexedFieldsReason(reason: String) -> String {
  return [reason].joined()
}

/// A resource the Smelter decided not to index (SMELTER.md § What it decides): `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled` carries, `{mediaType}` the media type its bytes were read as, and `{checksum}` the checksum of those bytes.
///
/// protocol/specs/src/smelter/messages.json, /logged/0/fields/contentType.
public func smelterMessagesLoggedNotIndexedFieldsContentType(mediaType: String) -> String {
  return [mediaType].joined()
}

/// A resource the Smelter decided not to index (SMELTER.md § What it decides): `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled` carries, `{mediaType}` the media type its bytes were read as, and `{checksum}` the checksum of those bytes.
///
/// protocol/specs/src/smelter/messages.json, /logged/0/fields/contentChecksum.
public func smelterMessagesLoggedNotIndexedFieldsContentChecksum(checksum: String) -> String {
  return [checksum].joined()
}

/// A resource whose bytes the Smelter could not read (SMELTER.md § What it decides): `{resourceId}` is the resource. `error` says why.
///
/// protocol/specs/src/smelter/messages.json, /logged/1/fields/resourceId.
public func smelterMessagesLoggedContentUnreadFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// An event the Smelter could not apply because its embedding provider failed a request (SMELTER.md § The embedding provider): `{resourceId}` is the event's resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}` the model it was asked for, and `{status}` the status it answered with. `slice` is which request of the batch it was, and `error` says why.
///
/// protocol/specs/src/smelter/messages.json, /logged/2/fields/resourceId.
public func smelterMessagesLoggedEventFailedFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// An event the Smelter could not apply because its embedding provider failed a request (SMELTER.md § The embedding provider): `{resourceId}` is the event's resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}` the model it was asked for, and `{status}` the status it answered with. `slice` is which request of the batch it was, and `error` says why.
///
/// protocol/specs/src/smelter/messages.json, /logged/2/fields/provider.
public func smelterMessagesLoggedEventFailedFieldsProvider(provider: String) -> String {
  return [provider].joined()
}

/// An event the Smelter could not apply because its embedding provider failed a request (SMELTER.md § The embedding provider): `{resourceId}` is the event's resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}` the model it was asked for, and `{status}` the status it answered with. `slice` is which request of the batch it was, and `error` says why.
///
/// protocol/specs/src/smelter/messages.json, /logged/2/fields/model.
public func smelterMessagesLoggedEventFailedFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An event the Smelter could not apply because its embedding provider failed a request (SMELTER.md § The embedding provider): `{resourceId}` is the event's resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}` the model it was asked for, and `{status}` the status it answered with. `slice` is which request of the batch it was, and `error` says why.
///
/// protocol/specs/src/smelter/messages.json, /logged/2/fields/status.
public func smelterMessagesLoggedEventFailedFieldsStatus(status: String) -> String {
  return [status].joined()
}

/// A frame on a channel of the record that carries no recorded event (WEAVER.md § What it follows): `{channel}` is the channel. `error` says why it carries none.
///
/// protocol/specs/src/weaver/messages.json, /logged/0/fields/channel.
public func weaverMessagesLoggedFrameUnrecordedFieldsChannel(channel: String) -> String {
  return [channel].joined()
}

/// A resource of the catalog that the graph does not have (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.
///
/// protocol/specs/src/weaver/messages.json, /logged/1/fields/resourceId.
public func weaverMessagesLoggedDivergentMissingNodeFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A resource of the catalog whose archived flag in the graph is not the record's (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.
///
/// protocol/specs/src/weaver/messages.json, /logged/2/fields/resourceId.
public func weaverMessagesLoggedDivergentArchivedMismatchFieldsResourceId(resourceId: String)
  -> String
{
  return [resourceId].joined()
}

/// A resource of the catalog whose entity types in the graph are not the record's (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.
///
/// protocol/specs/src/weaver/messages.json, /logged/3/fields/resourceId.
public func weaverMessagesLoggedDivergentEntityTypesMismatchFieldsResourceId(resourceId: String)
  -> String
{
  return [resourceId].joined()
}

/// A resource of the catalog of which the graph and the record do not hold the same annotations (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.
///
/// protocol/specs/src/weaver/messages.json, /logged/4/fields/resourceId.
public func weaverMessagesLoggedDivergentAnnotationSetMismatchFieldsResourceId(resourceId: String)
  -> String
{
  return [resourceId].joined()
}

/// A resource of the catalog with an annotation in the graph whose creator the record does not state (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.
///
/// protocol/specs/src/weaver/messages.json, /logged/5/fields/resourceId.
public func weaverMessagesLoggedDivergentAnnotationCreatorUnrecordedFieldsResourceId(
  resourceId: String
) -> String {
  return [resourceId].joined()
}

/// A resource of the catalog with an annotation in the graph that is not what the graph is to hold of the record's (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.
///
/// protocol/specs/src/weaver/messages.json, /logged/6/fields/resourceId.
public func weaverMessagesLoggedDivergentAnnotationContentMismatchFieldsResourceId(
  resourceId: String
) -> String {
  return [resourceId].joined()
}

/// A `weave:rebuild` whose payload is not its channel's (WEAVER.md § Rebuild): `{fault}` is the payload's first fault, in the words TRANSPORT-CONTRACT.md § Identity says a fault in.
///
/// protocol/specs/src/weaver/messages.json, /logged/7/fields/error.
public func weaverMessagesLoggedRebuildMalformedFieldsError(fault: String) -> String {
  return [fault].joined()
}

/// `XYNOLOG_OIDC_CLIENT_KEY` is unset or empty.
///
/// protocol/specs/src/worker/messages.json, /boot/4/refusal.
public func workerMessagesBootKeyUnset() -> String {
  return
    "XYNOLOG_OIDC_CLIENT_KEY is not set in the worker's environment: a worker signs in as a service account"
}

/// `XYNOLOG_OIDC_CLIENT_KEY` is not a PEM private key the service can read without a passphrase.
///
/// protocol/specs/src/worker/messages.json, /boot/5/refusal.
public func workerMessagesBootKeyUnreadable() -> String {
  return "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not an unencrypted PEM private key"
}

/// `XYNOLOG_OIDC_CLIENT_KEY` is a private key that is not RSA.
///
/// protocol/specs/src/worker/messages.json, /boot/6/refusal.
public func workerMessagesBootKeyNotRsa() -> String {
  return
    "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not an RSA key: a worker signs its assertions with RS256"
}

/// An engine names, by its `apiKeyEnv`, a variable that is unset or empty: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /boot/7/refusal.
public func workerMessagesBootApiKeyUnset(knowledgeBase: String, engine: String) -> String {
  return [
    "knowledgeBases[", knowledgeBase, "].engines[", engine,
    "].apiKeyEnv names a variable that is not set in the worker's environment",
  ].joined()
}

/// An engine whose provider always takes a key (definitions/tables/inference/provider_keys.ml) names no variable for one by its `apiKeyEnv`: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, `{provider}` its provider, and `{refused}` `factory`'s `key-required`.
///
/// protocol/specs/src/worker/messages.json, /boot/8/refusal.
public func workerMessagesBootApiKeyUnnamed(
  knowledgeBase: String, engine: String, provider: String, refused: String
) -> String {
  return [
    "knowledgeBases[", knowledgeBase, "].engines[", engine,
    "].apiKeyEnv is not stated, and knowledgeBases[", knowledgeBase, "].engines[", engine,
    "].engine.provider is ", provider, ": ", refused,
  ].joined()
}

/// An engine whose client is made with what the model catalogue says of its model, where the file `modelCatalogue` names cannot be read or states nothing of the model: `{catalogue}` is `modelCatalogue`, `{knowledgeBase}` the index of the engine's knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, and `{refused}` `factory`'s `catalogue-unreadable` or `catalogue-lacks-model`.
///
/// protocol/specs/src/worker/messages.json, /boot/9/refusal.
public func workerMessagesBootCatalogueRefused(
  catalogue: String, knowledgeBase: String, engine: String, refused: String
) -> String {
  return [
    "modelCatalogue names ", catalogue, ", which does not serve knowledgeBases[", knowledgeBase,
    "].engines[", engine, "]: ", refused,
  ].joined()
}

/// An engine of a provider the implementation makes no client of: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, `{provider}` its provider, and `{refused}` `factory`'s `not-made`.
///
/// protocol/specs/src/worker/messages.json, /boot/10/refusal.
public func workerMessagesBootProviderUnmade(
  knowledgeBase: String, engine: String, provider: String, refused: String
) -> String {
  return [
    "knowledgeBases[", knowledgeBase, "].engines[", engine, "].engine.provider is ", provider, ": ",
    refused,
  ].joined()
}

/// Two of `knowledgeBases` name one `domain`: `{later}` is the index of the later, and `{earlier}` of the earlier, each in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /boot/11/refusal.
public func workerMessagesBootDomainTwice(later: String, earlier: String) -> String {
  return [
    "knowledgeBases[", later, "].domain is the domain of knowledgeBases[", earlier,
    "]: a worker serves a knowledge base once",
  ].joined()
}

/// Every knowledge base refused the service before any was confirmed.
///
/// protocol/specs/src/worker/messages.json, /boot/12/refusal.
public func workerMessagesBootNoneAdmits() -> String {
  return "No knowledge base admits this worker: each of its knowledgeBases refused it"
}

/// The service cannot listen on its `port`: `{port}` is the port, in decimal digits, and `{why}` the system's reason, which varies.
///
/// protocol/specs/src/worker/messages.json, /boot/13/refusal.
public func workerMessagesBootCannotListen(port: String, why: String) -> String {
  return ["Cannot listen on port ", port, ": ", why].joined()
}

/// How an error names the job, by its type, as `{job}`: `{motivation}` is a mark job's motivation.
///
/// protocol/specs/src/worker/messages.json, /job/mark.
public func workerMessagesJobMark(motivation: String) -> String {
  return ["mark (", motivation, ")"].joined()
}

/// A job on a resource whose media type has no text the worker can read: `{resourceId}` is the resource, and `{mediaType}` its media type.
///
/// protocol/specs/src/worker/messages.json, /errors/0/error.
public func workerMessagesErrorsUnextractable(job: String, resourceId: String, mediaType: String)
  -> String
{
  return [
    "Cannot run ", job, " on resource ", resourceId, ": media type '", mediaType,
    "' has no extractable text to analyze",
  ].joined()
}

/// A job on a resource whose anchored text the Smelter has not yet settled: `{resourceId}` is the resource.
///
/// protocol/specs/src/worker/messages.json, /errors/1/error.
public func workerMessagesErrorsNotSettled(resourceId: String) -> String {
  return [
    "Anchored text not yet derived for resource ", resourceId,
    " — Smelter has not settled; retrying",
  ].joined()
}

/// A job on a resource the anchored-text consult declines: `{resourceId}` is the resource, and `{declined}` what the consult answered, `no-map` or `unknown`.
///
/// protocol/specs/src/worker/messages.json, /errors/2/error.
public func workerMessagesErrorsAnchoredDeclined(job: String, resourceId: String, declined: String)
  -> String
{
  return [
    "Cannot run ", job, " on resource ", resourceId, ": anchored-text consult returned '", declined,
    "'",
  ].joined()
}

/// A job of a motivation the engine that took it does not serve.
///
/// protocol/specs/src/worker/messages.json, /errors/3/error.
public func workerMessagesErrorsNotServed(job: String) -> String {
  return ["Worker not configured for job: ", job].joined()
}

/// A tagging job handed over without the schema it names.
///
/// protocol/specs/src/worker/messages.json, /errors/4/error.
public func workerMessagesErrorsNoProcessor(job: String) -> String {
  return ["No processor for job: ", job].joined()
}

/// A model whose window leaves a piece 64 tokens or fewer: `{contextTokens}` is the window, `{scaffoldTokens}` the tokens of the prompt without its piece, and `{inputBudget}` what is left, each in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /errors/5/error.
public func workerMessagesErrorsWindowTooSmall(
  contextTokens: String, scaffoldTokens: String, inputBudget: String
) -> String {
  return [
    "Inference window too small for detection: context ", contextTokens, " tokens minus scaffold ",
    scaffoldTokens, " leaves an input budget of ", inputBudget,
    " (need > 64). Use a model with a larger context window or reduce the prompt scaffold.",
  ].joined()
}

/// An Ollama engine's generation refused: `{status}` is the status, and `{body}` the body, as it was sent.
///
/// protocol/specs/src/worker/messages.json, /errors/6/error.
public func workerMessagesErrorsOllamaRefused(status: String, body: String) -> String {
  return ["Ollama API error (", status, "): ", body].joined()
}

/// An Anthropic engine's request refused: `{said}` is `said`'s `anthropic`.
///
/// protocol/specs/src/worker/messages.json, /errors/7/error.
public func workerMessagesErrorsAnthropicRefused(said: String) -> String {
  return [said].joined()
}

/// An answer that cannot be read: `{detail}` is one of `details`, and `{stopReason}` why the model stopped, `end_turn` where an Ollama engine's says `stop`.
///
/// protocol/specs/src/worker/messages.json, /errors/8/error.
public func workerMessagesErrorsUnreadable(detail: String, stopReason: String) -> String {
  return ["Structured response could not be read: ", detail, " (stop_reason: ", stopReason, ")"]
    .joined()
}

/// A refusal whose stated wait is over 120 seconds: `{failure}` is the refusal's error, `anthropic-refused` or `anthropic-limits-refused`, and `{said}` one of `waits`.
///
/// protocol/specs/src/worker/messages.json, /errors/9/error.
public func workerMessagesErrorsWaitStated(failure: String, said: String) -> String {
  return [
    failure, "; the provider said to wait (", said,
    "), which is longer than the 120 seconds this driver waits",
  ].joined()
}

/// An answer the provider withheld, an Anthropic `stop_reason` of `refusal`: `{why}` is made of `stopDetails`' parts, each where its situation holds. A streamed answer states its `stop_details` on its `message_delta` event, beside its `stop_reason`.
///
/// protocol/specs/src/worker/messages.json, /errors/10/error.
public func workerMessagesErrorsWithheld(why: String) -> String {
  return ["The provider withheld its answer: refusal", why].joined()
}

/// A mark job on an Anthropic model the Models API does not report strict structured outputs for: `{model}` is the model.
///
/// protocol/specs/src/worker/messages.json, /errors/11/error.
public func workerMessagesErrorsNoStructuredOutputs(model: String) -> String {
  return [
    "Model '", model,
    "' does not report support for strict structured outputs (Models API capabilities.structured_outputs). It is refused: a generation the provider does not hold to the schema can come back unreadable. Give the agent that does this work a model that reports supported: true.",
  ].joined()
}

/// `/api/show` refused: `{model}` is the model, `{status}` the status, and `{said}` the body, as it was sent.
///
/// protocol/specs/src/worker/messages.json, /errors/12/error.
public func workerMessagesErrorsOllamaLimitsRefused(model: String, status: String, said: String)
  -> String
{
  return [
    "Failed to discover model limits for '", model,
    "' from Ollama's /api/show: refused with status ", status, ": ", said,
  ].joined()
}

/// The Models API refused: `{model}` is the model, `{status}` the status, and `{said}` what `anthropic-refused` says of the refusal.
///
/// protocol/specs/src/worker/messages.json, /errors/13/error.
public func workerMessagesErrorsAnthropicLimitsRefused(model: String, status: String, said: String)
  -> String
{
  return [
    "Failed to discover model limits for '", model, "' from the Models API: refused with status ",
    status, ": ", said,
  ].joined()
}

/// `/api/show` answered with no context length: `{model}` is the model.
///
/// protocol/specs/src/worker/messages.json, /errors/14/error.
public func workerMessagesErrorsNoContextLength(model: String) -> String {
  return ["/api/show reports no context length for '", model, "'"].joined()
}

/// The Models API answered without a `max_input_tokens` or without a `max_tokens`, or with either null: `{model}` is the model.
///
/// protocol/specs/src/worker/messages.json, /errors/15/error.
public func workerMessagesErrorsNoCeilings(model: String) -> String {
  return ["Models API reports no context/output ceilings for '", model, "'"].joined()
}

/// A request that learns an Anthropic model's limits that ended with no answer and no status on every asking, as a connection that ends unanswered does: `{model}` is the model.
///
/// protocol/specs/src/worker/messages.json, /errors/16/error.
public func workerMessagesErrorsAnthropicLimitsUnanswered(model: String) -> String {
  return ["Failed to discover model limits for '", model, "' from the Models API"].joined()
}

/// A yield job for a media type the worker does not generate: `{mediaType}` is the job's `outputMediaType`, and `{generatable}` each media type definitions/tables/media_types/registry.ml says is generatable, in its order, joined by ` or `.
///
/// protocol/specs/src/worker/messages.json, /errors/17/error.
public func workerMessagesErrorsUnsupportedOutput(mediaType: String, generatable: String) -> String
{
  return [
    "Unsupported outputMediaType for generation: ", mediaType, ". Generation produces ",
    generatable, ".",
  ].joined()
}

/// A generation on an Ollama engine whose prompt and length are together over its model's window, in tokens as WORKER-SERVICE.md D3 counts them, refused before it is asked: a yield job's (Y2), and any other the engine's driver is asked for, a Librarian's among them. `{promptTokens}` is the tokens of the prompt, `{maxTokens}` the tokens asked for, a yield job's `maxTokens`, `{model}` the model, and `{contextTokens}` its window, each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /errors/18/error.
public func workerMessagesErrorsOverWindow(
  promptTokens: String, maxTokens: String, model: String, contextTokens: String
) -> String {
  return [
    "The prompt (~", promptTokens, " tokens) and the ", maxTokens,
    " tokens asked for are together over the context window of '", model, "' (", contextTokens,
    " tokens)",
  ].joined()
}

/// A yield job to PDF whose model was cut off in a source that does not compile (Y12): `{maxTokens}` is the tokens asked for, in decimal digits, and `{said}` what the compiler said, which varies, or `said`'s `compile-timed-out`.
///
/// protocol/specs/src/worker/messages.json, /errors/19/error.
public func workerMessagesErrorsPdfCutOff(maxTokens: String, said: String) -> String {
  return [
    "Generation stopped at the maxTokens ceiling (", maxTokens,
    " tokens) and the cut-off Typst source does not compile — repair cannot help; raise maxTokens. Compile error: ",
    said,
  ].joined()
}

/// A yield job to PDF whose source did not compile, and neither did either repair of it (Y12): `{said}` is what the compiler said of the last, which varies, or `said`'s `compile-timed-out`.
///
/// protocol/specs/src/worker/messages.json, /errors/20/error.
public func workerMessagesErrorsPdfUncompiled(said: String) -> String {
  return ["Typst compilation failed after 2 repair attempts: ", said].joined()
}

/// A yield job that made a document of more than 209715200 bytes (Y14): `{bytes}` is how many it is, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /errors/21/error.
public func workerMessagesErrorsOutputTooLarge(bytes: String) -> String {
  return [
    "Generated artifact exceeds the output byte budget: ", bytes,
    " bytes > 209715200. Refusing a runaway generation.",
  ].joined()
}

/// A provider that always takes a key, given none: `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml.
///
/// protocol/specs/src/worker/messages.json, /factory/0/refused.
public func workerMessagesFactoryKeyRequired(called: String) -> String {
  return ["api_key is required for the ", called, " inference client"].joined()
}

/// A provider whose client is made with what the model catalogue says of its model, where the catalogue's file cannot be read as one: `{why}` is the reader's reason, which varies.
///
/// protocol/specs/src/worker/messages.json, /factory/1/refused.
public func workerMessagesFactoryCatalogueUnreadable(why: String) -> String {
  return ["the model catalogue cannot be read: ", why].joined()
}

/// A provider whose client is made with what the model catalogue says of its model, where the catalogue states nothing of that model: `{generatedAt}` is when the catalogue says it was made, as it says it, `{model}` the model, and `{provider}` the provider.
///
/// protocol/specs/src/worker/messages.json, /factory/2/refused.
public func workerMessagesFactoryCatalogueLacksModel(
  generatedAt: String, model: String, provider: String
) -> String {
  return [
    "the model catalogue (models.dev, ", generatedAt, ") states nothing of the model ", model,
    " of the provider ", provider,
  ].joined()
}

/// A provider the implementation makes no client of: `{provider}` is the provider.
///
/// protocol/specs/src/worker/messages.json, /factory/3/refused.
public func workerMessagesFactoryNotMade(provider: String) -> String {
  return ["this implementation makes no client of the provider ", provider].joined()
}

/// An answer that is not JSON.
///
/// protocol/specs/src/worker/messages.json, /details/0/detail.
public func workerMessagesDetailsNotJson() -> String {
  return "response is not valid JSON"
}

/// An answer that is JSON and not an array: `{kind}` is what it is, `object`, `string`, `number`, `boolean` or `null`.
///
/// protocol/specs/src/worker/messages.json, /details/1/detail.
public func workerMessagesDetailsNotArray(kind: String) -> String {
  return ["parsed to ", kind, ", not an array"].joined()
}

/// An answer with no text.
///
/// protocol/specs/src/worker/messages.json, /details/2/detail.
public func workerMessagesDetailsEmpty() -> String {
  return "response is empty"
}

/// An Ollama engine's answer whose body is not a JSON object, so that it states no text and no reason the model stopped, which is then `unknown`.
///
/// protocol/specs/src/worker/messages.json, /details/3/detail.
public func workerMessagesDetailsNotAnObject() -> String {
  return "the provider's answer is not a JSON object"
}

/// A `retry-after` of `{seconds}`, as it was sent.
///
/// protocol/specs/src/worker/messages.json, /waits/0/said.
public func workerMessagesWaitsSeconds(seconds: String) -> String {
  return ["retry-after: ", seconds].joined()
}

/// A `retry-after-ms` of `{milliseconds}`, as it was sent.
///
/// protocol/specs/src/worker/messages.json, /waits/1/said.
public func workerMessagesWaitsMilliseconds(milliseconds: String) -> String {
  return ["retry-after-ms: ", milliseconds].joined()
}

/// An Anthropic engine's request refused: `{status}` is the refusal's status, in decimal digits, and `{message}` the words of its body's `error.message`, or the body as it was sent where it is not JSON whose `error` has a `message` that is a text.
///
/// protocol/specs/src/worker/messages.json, /said/0/said.
public func workerMessagesSaidAnthropic(status: String, message: String) -> String {
  return ["Anthropic API error (", status, "): ", message].joined()
}

/// A PDF's source whose compile was ended (Y19), in the place of what the compiler says of one it refuses, wherever that is said: `{seconds}` is `pdfCompileTimeoutMs` in definitions/tables/client/timing.ml, in seconds, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /said/1/said.
public func workerMessagesSaidCompileTimedOut(seconds: String) -> String {
  return [
    "error: the source was still compiling after ", seconds,
    " seconds and was stopped. Look for a loop that runs too long",
  ].joined()
}

/// The withheld answer's `stop_details.category` is a text that is not empty: `{category}` is that text. It is null or absent where the refusal maps to no category the provider names.
///
/// protocol/specs/src/worker/messages.json, /stopDetails/0/said.
public func workerMessagesStopDetailsCategory(category: String) -> String {
  return [" (", category, ")"].joined()
}

/// The withheld answer's `stop_details.explanation` is a text that is not empty: `{explanation}` is that text. It is null or absent where the refusal maps to no category the provider names.
///
/// protocol/specs/src/worker/messages.json, /stopDetails/1/said.
public func workerMessagesStopDetailsExplanation(explanation: String) -> String {
  return [": ", explanation].joined()
}

/// A knowledge base that refused the worker: `{domain}` is its domain. `reason` says why.
///
/// protocol/specs/src/worker/messages.json, /logged/0/fields/domain.
public func workerMessagesLoggedRefusedFieldsDomain(domain: String) -> String {
  return [domain].joined()
}

/// A knowledge base in trouble, which the worker starts again: `{domain}` is its domain. `error` says what the trouble was, and `waitMs` how long it waits, in milliseconds.
///
/// protocol/specs/src/worker/messages.json, /logged/1/fields/domain.
public func workerMessagesLoggedTroubleFieldsDomain(domain: String) -> String {
  return [domain].joined()
}

/// An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature asked for, and `structured` whether the answer is to be an array of objects.
///
/// protocol/specs/src/worker/messages.json, /logged/2/fields/model.
public func workerMessagesLoggedOllamaAskedFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature asked for, and `structured` whether the answer is to be an array of objects.
///
/// protocol/specs/src/worker/messages.json, /logged/2/fields/promptLength.
public func workerMessagesLoggedOllamaAskedFieldsPromptLength(promptLength: String) -> String {
  return [promptLength].joined()
}

/// An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature asked for, and `structured` whether the answer is to be an array of objects.
///
/// protocol/specs/src/worker/messages.json, /logged/2/fields/maxTokens.
public func workerMessagesLoggedOllamaAskedFieldsMaxTokens(maxTokens: String) -> String {
  return [maxTokens].joined()
}

/// An Ollama engine's answer that carries a `thinking` although it was asked with `think: false`, said once for the answer: `{model}` is the model, and `{thinkingChars}` the length of its `thinking` in code points, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/3/fields/model.
public func workerMessagesLoggedOllamaThinkingFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An Ollama engine's answer that carries a `thinking` although it was asked with `think: false`, said once for the answer: `{model}` is the model, and `{thinkingChars}` the length of its `thinking` in code points, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/3/fields/thinkingChars.
public func workerMessagesLoggedOllamaThinkingFieldsThinkingChars(thinkingChars: String) -> String {
  return [thinkingChars].joined()
}

/// An Ollama engine's generation refused (`ollama-refused`): `{model}` is the model, `{status}` the status, in decimal digits, and `{body}` the body, as it was sent.
///
/// protocol/specs/src/worker/messages.json, /logged/4/fields/model.
public func workerMessagesLoggedOllamaRefusedFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An Ollama engine's generation refused (`ollama-refused`): `{model}` is the model, `{status}` the status, in decimal digits, and `{body}` the body, as it was sent.
///
/// protocol/specs/src/worker/messages.json, /logged/4/fields/status.
public func workerMessagesLoggedOllamaRefusedFieldsStatus(status: String) -> String {
  return [status].joined()
}

/// An Ollama engine's generation refused (`ollama-refused`): `{model}` is the model, `{status}` the status, in decimal digits, and `{body}` the body, as it was sent.
///
/// protocol/specs/src/worker/messages.json, /logged/4/fields/body.
public func workerMessagesLoggedOllamaRefusedFieldsBody(body: String) -> String {
  return [body].joined()
}

/// An Ollama engine's answer with no text (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length of its `thinking` in code points, or null where it carries none.
///
/// protocol/specs/src/worker/messages.json, /logged/5/fields/model.
public func workerMessagesLoggedOllamaEmptyFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An Ollama engine's answer with no text (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length of its `thinking` in code points, or null where it carries none.
///
/// protocol/specs/src/worker/messages.json, /logged/5/fields/stopReason.
public func workerMessagesLoggedOllamaEmptyFieldsStopReason(stopReason: String) -> String {
  return [stopReason].joined()
}

/// An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
///
/// protocol/specs/src/worker/messages.json, /logged/6/fields/model.
public func workerMessagesLoggedOllamaAnsweredFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
///
/// protocol/specs/src/worker/messages.json, /logged/6/fields/textLength.
public func workerMessagesLoggedOllamaAnsweredFieldsTextLength(textLength: String) -> String {
  return [textLength].joined()
}

/// An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
///
/// protocol/specs/src/worker/messages.json, /logged/6/fields/stopReason.
public func workerMessagesLoggedOllamaAnsweredFieldsStopReason(stopReason: String) -> String {
  return [stopReason].joined()
}

/// An Anthropic engine's generation of text, before it is asked (WORKER-SERVICE.md D20, Y9): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, which is not sent.
///
/// protocol/specs/src/worker/messages.json, /logged/7/fields/model.
public func workerMessagesLoggedAnthropicAskedFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An Anthropic engine's generation of text, before it is asked (WORKER-SERVICE.md D20, Y9): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, which is not sent.
///
/// protocol/specs/src/worker/messages.json, /logged/7/fields/promptLength.
public func workerMessagesLoggedAnthropicAskedFieldsPromptLength(promptLength: String) -> String {
  return [promptLength].joined()
}

/// An Anthropic engine's generation of text, before it is asked (WORKER-SERVICE.md D20, Y9): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, which is not sent.
///
/// protocol/specs/src/worker/messages.json, /logged/7/fields/maxTokens.
public func workerMessagesLoggedAnthropicAskedFieldsMaxTokens(maxTokens: String) -> String {
  return [maxTokens].joined()
}

/// An Anthropic engine's generation of an array of objects, once its model is known to hold a reply to a schema (F13) and before it is asked (D20): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, which is not sent.
///
/// protocol/specs/src/worker/messages.json, /logged/8/fields/model.
public func workerMessagesLoggedAnthropicAskedStructuredFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An Anthropic engine's generation of an array of objects, once its model is known to hold a reply to a schema (F13) and before it is asked (D20): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, which is not sent.
///
/// protocol/specs/src/worker/messages.json, /logged/8/fields/promptLength.
public func workerMessagesLoggedAnthropicAskedStructuredFieldsPromptLength(promptLength: String)
  -> String
{
  return [promptLength].joined()
}

/// An Anthropic engine's generation of an array of objects, once its model is known to hold a reply to a schema (F13) and before it is asked (D20): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, which is not sent.
///
/// protocol/specs/src/worker/messages.json, /logged/8/fields/maxTokens.
public func workerMessagesLoggedAnthropicAskedStructuredFieldsMaxTokens(maxTokens: String) -> String
{
  return [maxTokens].joined()
}

/// An Anthropic engine's generation of text answered, whether asked with `stream` or not: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` its `stop_reason`. `requestId` is the answer's `request-id` header, or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/9/fields/model.
public func workerMessagesLoggedAnthropicAnsweredFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An Anthropic engine's generation of text answered, whether asked with `stream` or not: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` its `stop_reason`. `requestId` is the answer's `request-id` header, or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/9/fields/textLength.
public func workerMessagesLoggedAnthropicAnsweredFieldsTextLength(textLength: String) -> String {
  return [textLength].joined()
}

/// An Anthropic engine's generation of text answered, whether asked with `stream` or not: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` its `stop_reason`. `requestId` is the answer's `request-id` header, or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/9/fields/stopReason.
public func workerMessagesLoggedAnthropicAnsweredFieldsStopReason(stopReason: String) -> String {
  return [stopReason].joined()
}

/// An Anthropic engine's generation of an array of objects answered with one: `{model}` is the model, `{items}` how many objects it holds, in decimal digits, and `{stopReason}` its `stop_reason`. `requestId` is the answer's `request-id` header, or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/10/fields/model.
public func workerMessagesLoggedAnthropicAnsweredStructuredFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An Anthropic engine's generation of an array of objects answered with one: `{model}` is the model, `{items}` how many objects it holds, in decimal digits, and `{stopReason}` its `stop_reason`. `requestId` is the answer's `request-id` header, or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/10/fields/items.
public func workerMessagesLoggedAnthropicAnsweredStructuredFieldsItems(items: String) -> String {
  return [items].joined()
}

/// An Anthropic engine's generation of an array of objects answered with one: `{model}` is the model, `{items}` how many objects it holds, in decimal digits, and `{stopReason}` its `stop_reason`. `requestId` is the answer's `request-id` header, or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/10/fields/stopReason.
public func workerMessagesLoggedAnthropicAnsweredStructuredFieldsStopReason(stopReason: String)
  -> String
{
  return [stopReason].joined()
}

/// An Anthropic engine's answer with no text block, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` its `stop_reason`. `contentTypes` is the `type` of each block of its `content`, in order.
///
/// protocol/specs/src/worker/messages.json, /logged/11/fields/model.
public func workerMessagesLoggedAnthropicEmptyFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An Anthropic engine's answer with no text block, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` its `stop_reason`. `contentTypes` is the `type` of each block of its `content`, in order.
///
/// protocol/specs/src/worker/messages.json, /logged/11/fields/stopReason.
public func workerMessagesLoggedAnthropicEmptyFieldsStopReason(stopReason: String) -> String {
  return [stopReason].joined()
}

/// An answer the provider withheld (`withheld`): `{model}` is the model. `category` is its `stop_details.category`, or null where it states none.
///
/// protocol/specs/src/worker/messages.json, /logged/12/fields/model.
public func workerMessagesLoggedWithheldFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An answer the provider withheld (`withheld`): `{model}` is the model. `category` is its `stop_details.category`, or null where it states none.
///
/// protocol/specs/src/worker/messages.json, /logged/12/fields/stopReason.
public func workerMessagesLoggedWithheldFieldsStopReason() -> String {
  return "refusal"
}

/// An answer an Ollama or an Anthropic engine was asked for as an array of objects that cannot be read as one (`unreadable`): `{model}` is the model, `{textLength}` the length of its text in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `reason` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/13/fields/model.
public func workerMessagesLoggedUnreadableFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An answer an Ollama or an Anthropic engine was asked for as an array of objects that cannot be read as one (`unreadable`): `{model}` is the model, `{textLength}` the length of its text in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `reason` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/13/fields/textLength.
public func workerMessagesLoggedUnreadableFieldsTextLength(textLength: String) -> String {
  return [textLength].joined()
}

/// An answer an Ollama or an Anthropic engine was asked for as an array of objects that cannot be read as one (`unreadable`): `{model}` is the model, `{textLength}` the length of its text in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `reason` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/13/fields/stopReason.
public func workerMessagesLoggedUnreadableFieldsStopReason(stopReason: String) -> String {
  return [stopReason].joined()
}

/// An engine left out of a limits answer because its limits could not be learned (WORKER-SERVICE.md M3, LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its model. `reason` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/14/fields/engine.
public func workerMessagesLoggedLimitsUnlearnedFieldsEngine(provider: String, model: String)
  -> String
{
  return [provider, " ", model].joined()
}

/// An engine left out of a limits answer because its limits were not learned within 1.5 seconds (WORKER-SERVICE.md M4, LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its model.
///
/// protocol/specs/src/worker/messages.json, /logged/15/fields/engine.
public func workerMessagesLoggedLimitsLateFieldsEngine(provider: String, model: String) -> String {
  return [provider, " ", model].joined()
}

/// A limits answer the bus did not take, after which the service goes on answering: `{operation}` is the request's channel, `job:limits-requested`, `match:limits-requested` or `gather:limits-requested`. `error` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/16/fields/operation.
public func workerMessagesLoggedLimitsUnsentFieldsOperation(operation: String) -> String {
  return [operation].joined()
}

/// A PDF's source the compiler refused, handed back to the model (Y12): `{attempt}` is which repair it is, `1` or `2`. `error` is what the compiler said, or its first 500 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/17/fields/attempt.
public func workerMessagesLoggedPdfRepairedFieldsAttempt(attempt: String) -> String {
  return [attempt].joined()
}

/// A PDF whose source compiles, and does not with each claim's end marked, so that it is uploaded without its citations (Y13): `{citations}` is how many there were, in decimal digits. `error` is what the compiler said, or its first 500 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/18/fields/citations.
public func workerMessagesLoggedCitationsUnmarkedFieldsCitations(citations: String) -> String {
  return [citations].joined()
}

/// A citation of a PDF the compiler gives no point for (Y13): `{citedResourceId}` is the resource it cites. `exactPreview` is its claim, or the claim's first 80 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/19/fields/citedResourceId.
public func workerMessagesLoggedCitationUnlandedFieldsCitedResourceId(citedResourceId: String)
  -> String
{
  return [citedResourceId].joined()
}

/// A PDF the job made whose text is not to be had, so that none of its citations is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there were, in decimal digits. `reason` says why: the answer's `declined`, or its `kind` where it states none, or the failure's words where the asking failed.
///
/// protocol/specs/src/worker/messages.json, /logged/20/fields/jobId.
public func workerMessagesLoggedPdfTextAbsentFieldsJobId(jobId: String) -> String {
  return [jobId].joined()
}

/// A PDF the job made whose text is not to be had, so that none of its citations is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there were, in decimal digits. `reason` says why: the answer's `declined`, or its `kind` where it states none, or the failure's words where the asking failed.
///
/// protocol/specs/src/worker/messages.json, /logged/20/fields/resourceId.
public func workerMessagesLoggedPdfTextAbsentFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A PDF the job made whose text is not to be had, so that none of its citations is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there were, in decimal digits. `reason` says why: the answer's `declined`, or its `kind` where it states none, or the failure's words where the asking failed.
///
/// protocol/specs/src/worker/messages.json, /logged/20/fields/citations.
public func workerMessagesLoggedPdfTextAbsentFieldsCitations(citations: String) -> String {
  return [citations].joined()
}

/// A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is the claim, or its first 80 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/21/fields/jobId.
public func workerMessagesLoggedCitationUnfoundFieldsJobId(jobId: String) -> String {
  return [jobId].joined()
}

/// A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is the claim, or its first 80 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/21/fields/resourceId.
public func workerMessagesLoggedCitationUnfoundFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is the claim, or its first 80 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/21/fields/citedResourceId.
public func workerMessagesLoggedCitationUnfoundFieldsCitedResourceId(citedResourceId: String)
  -> String
{
  return [citedResourceId].joined()
}

/// A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is the claim, or its first 80 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/21/fields/landedPage.
public func workerMessagesLoggedCitationUnfoundFieldsLandedPage(landedPage: String) -> String {
  return [landedPage].joined()
}
