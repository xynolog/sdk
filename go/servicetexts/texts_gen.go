// Code generated from the services' tables of protocol/specs/src — DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/service_texts/go.ml)

package servicetexts

import "fmt"

// ArchivistLayoutEventStreamPath fills
// protocol/specs/src/archivist/layout.json, /eventStream/path. A resource's
// event stream: a directory of event files. Its path in its tree,
// `/`-separated.
func ArchivistLayoutEventStreamPath(shard string, resourceId string) string {
	return ".xynolog/events/" + shard + "/" + resourceId
}

// ArchivistLayoutEventFileName fills
// protocol/specs/src/archivist/layout.json, /eventFile/name. The files of a
// stream. A file's name, `{number}` its number in `digits` decimal digits.
func ArchivistLayoutEventFileName(number uint64) string {
	return "events-" + fmt.Sprintf("%06d", number) + ".jsonl"
}

// ArchivistLayoutViewPath fills protocol/specs/src/archivist/layout.json,
// /view/path. A resource's view, in the state directory. Its path in its
// tree, `/`-separated.
func ArchivistLayoutViewPath(shard string, resourceId string) string {
	return "resources/" + shard + "/" + resourceId + ".json"
}

// ArchivistLayoutStorageUriIndexPath fills
// protocol/specs/src/archivist/layout.json, /storageUriIndex/path. An entry
// of the storage-uri index, which names the resource whose content is at a
// storage URI. Its path in its tree, `/`-separated.
func ArchivistLayoutStorageUriIndexPath(shard string, uriHash string) string {
	return "projections/storage-uri/" + shard + "/" + uriHash + ".json"
}

// ArchivistLayoutAnchoredTextEntryPath fills
// protocol/specs/src/archivist/layout.json, /anchoredTextEntry/path. An entry
// of the anchored-text store, keyed by the checksum of the content it was
// extracted from. Its path in its tree, `/`-separated.
func ArchivistLayoutAnchoredTextEntryPath(shard string, contentChecksum string) string {
	return shard + "/" + contentChecksum + ".json"
}

// ArchivistMessagesBootNoProjectFile fills
// protocol/specs/src/archivist/messages.json, /boot/0/refusal. The working
// tree commits no `.xynolog/config.yaml`, so it declares no `site.domain`
// (step 3).
func ArchivistMessagesBootNoProjectFile() string {
	return "The knowledge base commits no .xynolog/config.yaml, so declares no site.domain: it is the identity this knowledge base acts under, and the audience it accepts tokens for"
}

// ArchivistMessagesBootNotACheckout fills
// protocol/specs/src/archivist/messages.json, /boot/1/refusal. The project
// file says `git.sync` is true, and git cannot be run in the root or says it
// is not inside a work tree (step 6): `{root}` is the document's `root`, and
// `{why}` git's or the system's reason, which varies.
func ArchivistMessagesBootNotACheckout(root string, why string) string {
	return "The knowledge base's project file says git.sync is true, and " + root + " is not a git checkout (" + why + "). Make it one (git init), or set git.sync to false."
}

// ArchivistMessagesBootGatewaySilent fills
// protocol/specs/src/archivist/messages.json, /boot/2/refusal. The gateway
// does not answer its protected-resource metadata (step 5): `{gateway}` is
// the document's `gatewayUrl`, and `{reason}` why, which varies.
func ArchivistMessagesBootGatewaySilent(gateway string, reason string) string {
	return "The gateway at " + gateway + " did not say which knowledge base it serves (/.well-known/oauth-protected-resource): " + reason
}

// ArchivistMessagesBootGatewayElsewhere fills
// protocol/specs/src/archivist/messages.json, /boot/3/refusal. The gateway
// serves another knowledge base than the tree (step 5): `{gateway}` is the
// document's `gatewayUrl`, `{served}` the `resource` its metadata names,
// `{root}` the document's `root`, `{tree}` the tree's audience
// (`https://<domain>`, each `:` written `/`), and `{did}` the tree's DID.
func ArchivistMessagesBootGatewayElsewhere(gateway string, served string, root string, tree string, did string) string {
	return "The gateway at " + gateway + " serves " + served + ", and the tree at " + root + " is " + tree + " (" + did + ")"
}

// ArchivistMessagesUnsentTooLarge fills
// protocol/specs/src/archivist/messages.json, /unsent/0/message. A reply
// whose JSON is larger than a bus message may be: `{bytes}` is its size in
// bytes, and `{maxBodyBytes}` `POST /bus/emit`'s
// `x-xynolog-limits.maxBodyBytes` in the gateway's API.
func ArchivistMessagesUnsentTooLarge(bytes string, maxBodyBytes string) string {
	return "The answer could not be sent: it is " + bytes + " bytes, and a bus message may be " + maxBodyBytes
}

// ArchivistMessagesUnsentNotSent fills
// protocol/specs/src/archivist/messages.json, /unsent/1/message. Any other
// reply that cannot be sent, once the transport gives up: `{why}` is why,
// which varies.
func ArchivistMessagesUnsentNotSent(why string) string {
	return "The answer could not be sent: " + why
}

// ArchivistMessagesRefusalsUncitedWorker fills
// protocol/specs/src/archivist/messages.json, /refusals/0/message. A sender
// holding the worker role whose command cites no `jobId`.
func ArchivistMessagesRefusalsUncitedWorker(channel string) string {
	return channel + " refused: a worker-role emitter must cite the job it fulfils in `jobId`"
}

// ArchivistMessagesRefusalsUnassignedJob fills
// protocol/specs/src/archivist/messages.json, /refusals/1/message. A command
// citing a job that the log of the resource it is checked against holds no
// `job:assigned` of, and that did not make the resource: `{jobId}` is the
// cited job, and `{resourceId}` that resource.
func ArchivistMessagesRefusalsUnassignedJob(channel string, jobId string, resourceId string) string {
	return channel + " refused: cites job " + jobId + ", but the log of " + resourceId + " holds no assignment of it, and the job did not make it"
}

// ArchivistMessagesRefusalsNotTheHolder fills
// protocol/specs/src/archivist/messages.json, /refusals/2/message. A command
// citing a job whose recorded holder is not its sender: `{jobId}` is the
// cited job, `{holder}` the assignment's `holder` or the sender of the
// `yield:created` the job made, and `{writer}` the command's sender.
func ArchivistMessagesRefusalsNotTheHolder(channel string, jobId string, holder string, writer string) string {
	return channel + " refused: job " + jobId + "'s recorded holder is " + holder + ", not the writer " + writer
}

// ArchivistMessagesRefusalsSourcelessCreate fills
// protocol/specs/src/archivist/messages.json, /refusals/3/message. A
// `yield:create` that cites a job and names no `generatedFrom.resourceId`.
func ArchivistMessagesRefusalsSourcelessCreate() string {
	return "yield:create refused: a create citing a job must name the source resource its job was assigned on (generatedFrom.resourceId)"
}

// ArchivistMessagesRefusalsMultiAgentCreate fills
// protocol/specs/src/archivist/messages.json, /refusals/4/message. A
// `yield:create` whose `generator` is a list.
func ArchivistMessagesRefusalsMultiAgentCreate() string {
	return "yield:create refused: a multi-agent generator is not supported; derivation binds one generator to the executor"
}

// ArchivistMessagesRefusalsGeneratorNotExecutor fills
// protocol/specs/src/archivist/messages.json, /refusals/5/message. A supplied
// generator that is not the command's sender: `{generator}` is the
// generator's `@id`, and `{executor}` the sender.
func ArchivistMessagesRefusalsGeneratorNotExecutor(channel string, generator string, executor string) string {
	return channel + " refused: generator " + generator + " is not the executor " + executor
}

// ArchivistMessagesRefusalsExecutorNotSoftware fills
// protocol/specs/src/archivist/messages.json, /refusals/6/message. A supplied
// generator from a sender that is not software: `{executor}` is the sender.
func ArchivistMessagesRefusalsExecutorNotSoftware(channel string, executor string) string {
	return channel + " refused: a generator was supplied, but the executor " + executor + " is not software"
}

// ArchivistMessagesRefusalsAnnotationWithCreator fills
// protocol/specs/src/archivist/messages.json, /refusals/7/message. An
// annotation that arrives with a `creator`: `{annotationId}` is its `id`.
func ArchivistMessagesRefusalsAnnotationWithCreator(channel string, annotationId string) string {
	return channel + " refused: `creator` on annotation " + annotationId + " is derived by the knowledge base, never sent"
}

// ArchivistMessagesRefusalsMultiAgentAnnotation fills
// protocol/specs/src/archivist/messages.json, /refusals/8/message. An
// annotation whose `generator` is a list: `{annotationId}` is its `id`.
func ArchivistMessagesRefusalsMultiAgentAnnotation(channel string, annotationId string) string {
	return channel + " refused: annotation " + annotationId + " carries a multi-agent generator; derivation binds one generator to the executor"
}

// ArchivistMessagesRefusalsNotAnnotatable fills
// protocol/specs/src/archivist/messages.json, /refusals/9/message. A target
// whose resource's content cannot be annotated: `{mediaType}` is its media
// type.
func ArchivistMessagesRefusalsNotAnnotatable(mediaType string) string {
	return "\"" + mediaType + "\" cannot be annotated"
}

// ArchivistMessagesRefusalsStorageUriScheme fills
// protocol/specs/src/archivist/messages.json, /refusals/10/message. A storage
// URI that does not begin `file://`: `{uri}` is the URI.
func ArchivistMessagesRefusalsStorageUriScheme(uri string) string {
	return "Invalid storage URI (must start with file://): " + uri
}

// ArchivistMessagesRefusalsStorageUriOutside fills
// protocol/specs/src/archivist/messages.json, /refusals/11/message. A storage
// URI naming a place outside the working tree: `{uri}` is the URI.
func ArchivistMessagesRefusalsStorageUriOutside(uri string) string {
	return "Invalid storage URI (must name a file inside the working tree): " + uri
}

// ArchivistMessagesRefusalsChecksumMismatch fills
// protocol/specs/src/archivist/messages.json, /refusals/12/message. Content
// registered whose file is not the checksum expected: `{uri}` is the URI,
// `{expected}` the first 8 characters of the checksum expected, and
// `{actual}` the first 8 of the file's.
func ArchivistMessagesRefusalsChecksumMismatch(uri string, expected string, actual string) string {
	return "Checksum mismatch for " + uri + ": expected " + expected + "... but got " + actual + "...\nThe file on disk differs from the recorded checksum. Has it been modified since staging?"
}

// ArchivistMessagesRefusalsUnarchiveWithoutFile fills
// protocol/specs/src/archivist/messages.json, /refusals/13/message. A
// `mark:unarchive` naming a storage URI with no file at it: `{uri}` is the
// URI.
func ArchivistMessagesRefusalsUnarchiveWithoutFile(uri string) string {
	return "Cannot unarchive: file not found at " + uri
}

// ArchivistMessagesRefusalsEntityTypeNotRegistered fills
// protocol/specs/src/archivist/messages.json, /refusals/14/message. Types to
// add that are not in the vocabulary: `{types}` is each that is not, in the
// order the command names them, joined by `, `.
func ArchivistMessagesRefusalsEntityTypeNotRegistered(types string) string {
	return "Entity type not registered: " + types
}

// ArchivistMessagesRefusalsResourceNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/15/message. A
// resource the Archivist holds no view of, one with no events; and, for
// `mark:create-request`, a target whose resource's view holds no
// representation, so names no media type to annotate.
func ArchivistMessagesRefusalsResourceNotFound() string {
	return "Resource not found"
}

// ArchivistMessagesRefusalsAnnotationNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/16/message. An
// annotation the resource's view does not hold.
func ArchivistMessagesRefusalsAnnotationNotFound() string {
	return "Annotation not found"
}

// ArchivistMessagesRefusalsPathEscapes fills
// protocol/specs/src/archivist/messages.json, /refusals/17/message. A path
// outside the working tree.
func ArchivistMessagesRefusalsPathEscapes() string {
	return "path escapes project root"
}

// ArchivistMessagesRefusalsPathNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/18/message. A path of
// the working tree that is not there.
func ArchivistMessagesRefusalsPathNotFound() string {
	return "path not found"
}

// ArchivistMessagesRefusalsCloneSourceNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/19/message. A token
// asked for a resource with no view.
func ArchivistMessagesRefusalsCloneSourceNotFound() string {
	return "Resource not found"
}

// ArchivistMessagesRefusalsCloneContentNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/20/message. A token
// asked for a resource whose content is not in the working tree.
func ArchivistMessagesRefusalsCloneContentNotFound() string {
	return "Resource content not found"
}

// ArchivistMessagesRefusalsInvalidToken fills
// protocol/specs/src/archivist/messages.json, /refusals/21/message. A token
// the Archivist did not issue, or has forgotten or spent.
func ArchivistMessagesRefusalsInvalidToken() string {
	return "Invalid or expired token"
}

// ArchivistMessagesRefusalsTokenExpired fills
// protocol/specs/src/archivist/messages.json, /refusals/22/message. A token
// issued more than fifteen minutes before.
func ArchivistMessagesRefusalsTokenExpired() string {
	return "Token expired"
}

// ArchivistMessagesRefusalsTokenSourceNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/23/message. A token
// whose resource is no longer held.
func ArchivistMessagesRefusalsTokenSourceNotFound() string {
	return "Source resource not found"
}

// ArchivistMessagesHttpStreamListingFailed fills
// protocol/specs/src/archivist/messages.json, /http/0/error. A listing of the
// log's streams that failed.
func ArchivistMessagesHttpStreamListingFailed() string {
	return "stream listing failed"
}

// ArchivistMessagesHttpEventsBadRequest fills
// protocol/specs/src/archivist/messages.json, /http/1/error. A `fromSequence`
// that is not an integer of at least 1 in decimal digits, or an id that is
// not one.
func ArchivistMessagesHttpEventsBadRequest() string {
	return "resourceId path segment and integer fromSequence >= 1 are required"
}

// ArchivistMessagesHttpEventReadFailed fills
// protocol/specs/src/archivist/messages.json, /http/2/error. A read of the
// stream that failed.
func ArchivistMessagesHttpEventReadFailed() string {
	return "event read failed"
}

// ArchivistMessagesHttpContentReadFailed fills
// protocol/specs/src/archivist/messages.json, /http/3/error. A file missing
// from the working tree.
func ArchivistMessagesHttpContentReadFailed() string {
	return "content read failed"
}

// ArchivistMessagesHttpContentNoResource fills
// protocol/specs/src/archivist/messages.json, /http/4/error. No view of the
// resource: `{id}` is the path's id.
func ArchivistMessagesHttpContentNoResource(id string) string {
	return "Resource not found: " + id
}

// ArchivistMessagesHttpContentNoRepresentation fills
// protocol/specs/src/archivist/messages.json, /http/5/error. A view with no
// storage URI: `{id}` is the path's id.
func ArchivistMessagesHttpContentNoRepresentation(id string) string {
	return "Resource representation not found: no storageUri for " + id
}

// ArchivistMessagesHttpJsonldNotFound fills
// protocol/specs/src/archivist/messages.json, /http/6/error. A resource with
// no events.
func ArchivistMessagesHttpJsonldNotFound() string {
	return "Resource not found"
}

// ArchivistMessagesHttpAnnotationsNotFound fills
// protocol/specs/src/archivist/messages.json, /http/7/error. No view of the
// resource, or an id that is not one.
func ArchivistMessagesHttpAnnotationsNotFound() string {
	return "Resource not found"
}

// ArchivistMessagesHttpAnchoredTextReadFailed fills
// protocol/specs/src/archivist/messages.json, /http/8/error. A read of the
// store that failed.
func ArchivistMessagesHttpAnchoredTextReadFailed() string {
	return "anchored-text read failed"
}

// ArchivistMessagesHttpAnchoredTextNotAWrite fills
// protocol/specs/src/archivist/messages.json, /http/9/error. A body that is
// not an AnchoredTextWrite: `{why}` is why, which varies.
func ArchivistMessagesHttpAnchoredTextNotAWrite(why string) string {
	return "The body is no AnchoredTextWrite: " + why
}

// ArchivistMessagesHttpAnchoredTextWriteNotFound fills
// protocol/specs/src/archivist/messages.json, /http/10/error. No view of the
// resource, or an id that is not one.
func ArchivistMessagesHttpAnchoredTextWriteNotFound() string {
	return "Resource not found"
}

// ArchivistMessagesHttpAnchoredTextStoredNotFound fills
// protocol/specs/src/archivist/messages.json, /http/11/error. No view of the
// resource, or an id that is not one.
func ArchivistMessagesHttpAnchoredTextStoredNotFound() string {
	return "Resource not found"
}

// ArchivistMessagesHttpAnchoredTextNoEntry fills
// protocol/specs/src/archivist/messages.json, /http/12/error. No entry stored
// for the resource's content under the stamp stated.
func ArchivistMessagesHttpAnchoredTextNoEntry() string {
	return "No entry is stored for this content"
}

// ArchivistMessagesHttpUploadUnattributed fills
// protocol/specs/src/archivist/messages.json, /http/13/error. An upload
// without `Xynolog-Principal`.
func ArchivistMessagesHttpUploadUnattributed() string {
	return "Xynolog-Principal is required: the record attributes every resource to someone"
}

// ArchivistMessagesHttpUploadNotMultipart fills
// protocol/specs/src/archivist/messages.json, /http/14/error. A body that is
// not `multipart/form-data`.
func ArchivistMessagesHttpUploadNotMultipart() string {
	return "The body is not multipart/form-data"
}

// ArchivistMessagesHttpUploadUnsupportedMedia fills
// protocol/specs/src/archivist/messages.json, /http/15/error. A `format`
// whose media type is not one Xynolog knows: `{type}` is the media type.
func ArchivistMessagesHttpUploadUnsupportedMedia(type_ string) string {
	return "Unsupported media type: " + type_
}

// ArchivistMessagesHttpUploadKeyReused fills
// protocol/specs/src/archivist/messages.json, /http/16/error. An
// `Idempotency-Key` whose resource was recorded from other fields or other
// bytes, a copy's key sent with no clone token, or a new resource's sent with
// one.
func ArchivistMessagesHttpUploadKeyReused() string {
	return "This Idempotency-Key names a resource recorded from other fields or other bytes"
}

// ArchivistMessagesHttpUploadRefused fills
// protocol/specs/src/archivist/messages.json, /http/17/error. A record that
// is refused: `{refusal}` is the refusal's message, as `refusals` states it
// for `yield:create`, or `yield:clone-create` with a clone token.
func ArchivistMessagesHttpUploadRefused(refusal string) string {
	return refusal
}

// ArchivistMessagesLoggedNotAnEventFieldsWhat fills
// protocol/specs/src/archivist/messages.json, /logged/0/fields/what. A line
// of the log that is not an event, found when the views are rebuilt: `{path}`
// is its event file's path, and `{line}` its line number, counted from 1.
func ArchivistMessagesLoggedNotAnEventFieldsWhat(path string, line string) string {
	return path + " line " + line + " is not an event"
}

// DispatcherMessagesRefusalsCreateWithoutUser fills
// protocol/specs/src/dispatcher/messages.json, /refusals/0/message. A
// `job:create` with no `_userId` (check 1). The gateway stamps `_userId` on
// every frame it accepts, so only a frame that reached the bus around it is
// refused so.
func DispatcherMessagesRefusalsCreateWithoutUser() string {
	return "_userId is required (injected by bus gateway)"
}

// DispatcherMessagesRefusalsEntityTypeNotRegistered fills
// protocol/specs/src/dispatcher/messages.json, /refusals/1/message. A `mark`
// linking job, or a `yield` job, naming entity types that are not registered
// (checks 2 and 5): `{types}` is each that is not, in the order the job names
// them, joined by `, `.
func DispatcherMessagesRefusalsEntityTypeNotRegistered(types string) string {
	return "Entity type not registered: " + types
}

// DispatcherMessagesRefusalsTagSchemaNotRegistered fills
// protocol/specs/src/dispatcher/messages.json, /refusals/2/message. A `mark`
// tagging job whose `schemaId` names no registered tag schema (check 3):
// `{schemaId}` is the `schemaId`.
func DispatcherMessagesRefusalsTagSchemaNotRegistered(schemaId string) string {
	return "Tag schema not registered: " + schemaId
}

// DispatcherMessagesRefusalsYieldParameter fills
// protocol/specs/src/dispatcher/messages.json, /refusals/3/message. A `yield`
// job given parameters GenerationJobParams does not name (check 4):
// `{params}` is each, in the order the job gives them, joined by `, `.
func DispatcherMessagesRefusalsYieldParameter(params string) string {
	return "a yield job takes no parameter " + params
}

// DispatcherMessagesRefusalsNotAWorker fills
// protocol/specs/src/dispatcher/messages.json, /refusals/4/message. A
// `job:claim` whose `_roles` does not hold the worker role, checked before
// the queue is consulted.
func DispatcherMessagesRefusalsNotAWorker() string {
	return "job:claim refused: the caller is not a worker for this knowledge base"
}

// DispatcherMessagesRefusalsNonePending fills
// protocol/specs/src/dispatcher/messages.json, /refusals/5/message. A
// `job:claim` from a worker that no pending job matches: a decline, not an
// error.
func DispatcherMessagesRefusalsNonePending() string {
	return "No pending job matches the claim"
}

// DispatcherMessagesRefusalsClaimWithoutUser fills
// protocol/specs/src/dispatcher/messages.json, /refusals/6/message. A
// `job:claim` from a worker with no `_userId`, checked after the transition,
// which leaves the job `running`. The gateway stamps `_userId` on every frame
// it accepts, so only a frame that reached the bus around it is refused so.
func DispatcherMessagesRefusalsClaimWithoutUser() string {
	return "job:claim missing _userId (gateway injection)"
}

// DispatcherMessagesRefusalsJobNotFound fills
// protocol/specs/src/dispatcher/messages.json, /refusals/7/message. A
// `job:status-requested` naming a job the queue holds no record of: never
// created, or deleted by retention.
func DispatcherMessagesRefusalsJobNotFound() string {
	return "Job not found"
}

// DispatcherMessagesErrorsPresumedDead fills
// protocol/specs/src/dispatcher/messages.json, /errors/0/error. The
// dead-worker sweep's, for a running job with no write for `staleRunningMs`:
// `{minutes}` is `staleRunningMs` divided by 60000, as the shortest decimal
// that reads back as that number, with no `.0` when it is whole.
func DispatcherMessagesErrorsPresumedDead(minutes string) string {
	return "worker presumed dead — no progress within " + minutes + " minutes"
}

// GatewayMediaTokenClaimsIss fills
// protocol/specs/src/gateway/media-token.json, /claims/iss. Its claims beside
// `iat` and `exp`, each filled as the table says.
func GatewayMediaTokenClaimsIss(domain string) string {
	return domain
}

// GatewayMediaTokenClaimsSub fills
// protocol/specs/src/gateway/media-token.json, /claims/sub. Its claims beside
// `iat` and `exp`, each filled as the table says.
func GatewayMediaTokenClaimsSub(resourceId string) string {
	return resourceId
}

// GatewayMessagesMessagesNoCredential fills
// protocol/specs/src/gateway/messages.json, /messages/0/error. A protected
// operation, asked with no credential: no `Authorization` header, a scheme
// that is not `Bearer`, a `Bearer` with no token, or a media token anywhere
// it is not accepted.
func GatewayMessagesMessagesNoCredential() string {
	return "Unauthorized"
}

// GatewayMessagesMessagesRefusedToken fills
// protocol/specs/src/gateway/messages.json, /messages/1/error. A bearer token
// the gateway does not accept.
func GatewayMessagesMessagesRefusedToken() string {
	return "Invalid token"
}

// GatewayMessagesMessagesRefusedMediaToken fills
// protocol/specs/src/gateway/messages.json, /messages/2/error. A media token
// `GET /api/resources/{id}` does not accept: expired, of another knowledge
// base, of another resource, or not one.
func GatewayMessagesMessagesRefusedMediaToken() string {
	return "Invalid media token"
}

// GatewayMessagesMessagesRefusalRate fills
// protocol/specs/src/gateway/messages.json, /messages/3/error. Any of the
// 401s above, once the refusals its holder has had have used their allowance.
func GatewayMessagesMessagesRefusalRate() string {
	return "The credential was refused, and its holder's refused requests have used their allowance"
}

// GatewayMessagesMessagesNotJson fills
// protocol/specs/src/gateway/messages.json, /messages/4/error. An operation
// whose body is JSON, given one that is not.
func GatewayMessagesMessagesNotJson() string {
	return "The body is not JSON"
}

// GatewayMessagesMessagesNoIdempotencyKey fills
// protocol/specs/src/gateway/messages.json, /messages/5/error. An operation
// that requires an `Idempotency-Key`, asked without one.
func GatewayMessagesMessagesNoIdempotencyKey() string {
	return "The request carries no Idempotency-Key"
}

// GatewayMessagesMessagesIdempotencyKeyNotText fills
// protocol/specs/src/gateway/messages.json, /messages/6/error. An
// `Idempotency-Key` with a character that is not visible ASCII.
func GatewayMessagesMessagesIdempotencyKeyNotText() string {
	return "The Idempotency-Key is not text: only visible ASCII characters"
}

// GatewayMessagesMessagesIdempotencyKeyLength fills
// protocol/specs/src/gateway/messages.json, /messages/7/error. An
// `Idempotency-Key` shorter or longer than its parameter allows:
// `{minLength}` and `{maxLength}` are its schema's.
func GatewayMessagesMessagesIdempotencyKeyLength(minLength string, maxLength string) string {
	return "The Idempotency-Key must be " + minLength + " to " + maxLength + " characters"
}

// GatewayMessagesMessagesUnknownChannel fills
// protocol/specs/src/gateway/messages.json, /messages/8/error. An emit on a
// channel the bus registry does not register: `{channel}` is the one it
// named.
func GatewayMessagesMessagesUnknownChannel(channel string) string {
	return "Unknown channel: " + channel
}

// GatewayMessagesMessagesNotEmitted fills
// protocol/specs/src/gateway/messages.json, /messages/9/error. An emit on a
// channel no principal may emit through the gateway: one that never leaves a
// process, or one the gateway publishes itself (the bus registry's
// `mayEmit`). `{channel}` is the one it named.
func GatewayMessagesMessagesNotEmitted(channel string) string {
	return channel + " is not emitted through the gateway"
}

// GatewayMessagesMessagesEmitForbidden fills
// protocol/specs/src/gateway/messages.json, /messages/10/error. An emit on a
// channel only a principal holding a role may emit, by one whose token does
// not carry it (the bus registry's `mayEmit`): `{channel}` is the channel,
// and `{role}` the role.
func GatewayMessagesMessagesEmitForbidden(role string, channel string) string {
	return "Only a principal holding " + role + " may emit " + channel
}

// GatewayMessagesMessagesInvalidPayload fills
// protocol/specs/src/gateway/messages.json, /messages/11/error. An emit whose
// payload its channel's schema refuses: `{channel}` is the channel, and
// `{problems}` each refusal, as `<the member's JSON Pointer, or root>: <the
// refusal>`, joined by `; `.
func GatewayMessagesMessagesInvalidPayload(channel string, problems string) string {
	return "Invalid payload for " + channel + ": " + problems
}

// GatewayMessagesMessagesCorrelationWithoutClient fills
// protocol/specs/src/gateway/messages.json, /messages/12/error. An emit that
// carries a `correlationId` and no `clientId`: `{channel}` is its channel.
func GatewayMessagesMessagesCorrelationWithoutClient(channel string) string {
	return "clientId is required to emit " + channel + " with a correlationId"
}

// GatewayMessagesMessagesNoSubscription fills
// protocol/specs/src/gateway/messages.json, /messages/13/error. A
// subscription with no global channel and no scoped entry.
func GatewayMessagesMessagesNoSubscription() string {
	return "At least one global channel or scoped entry is required"
}

// GatewayMessagesMessagesDuplicateScope fills
// protocol/specs/src/gateway/messages.json, /messages/14/error. A
// subscription whose `scoped` names one scope twice: `{scope}` is that scope.
func GatewayMessagesMessagesDuplicateScope(scope string) string {
	return "duplicate scope \"" + scope + "\" in matrix"
}

// GatewayMessagesMessagesNotFound fills
// protocol/specs/src/gateway/messages.json, /messages/15/error. A path the
// gateway does not serve, or a method a path it serves does not take.
func GatewayMessagesMessagesNotFound() string {
	return "Not found"
}

// GatewayMessagesMessagesResourceNotFound fills
// protocol/specs/src/gateway/messages.json, /messages/16/error. A resource
// the knowledge base does not hold: an `{id}` that is no ResourceId, one the
// Archivist holds no view of, or one whose bytes the Archivist answers it
// does not hold the resource of.
func GatewayMessagesMessagesResourceNotFound() string {
	return "Resource not found"
}

// GatewayMessagesMessagesRepresentationNotFound fills
// protocol/specs/src/gateway/messages.json, /messages/17/error. A resource
// the knowledge base holds, whose bytes the Archivist answers it does not
// hold.
func GatewayMessagesMessagesRepresentationNotFound() string {
	return "Resource representation not found"
}

// GatewayMessagesMessagesCorrelationClaimed fills
// protocol/specs/src/gateway/messages.json, /messages/18/error. An emit whose
// `correlationId` another client has claimed: `{correlationId}` is it.
func GatewayMessagesMessagesCorrelationClaimed(correlationId string) string {
	return "correlationId " + correlationId + " is already claimed"
}

// GatewayMessagesMessagesTooLarge fills
// protocol/specs/src/gateway/messages.json, /messages/19/error. A body larger
// than its operation's `maxBodyBytes`, which `{maxBodyBytes}` is.
func GatewayMessagesMessagesTooLarge(maxBodyBytes string) string {
	return "The body is larger than " + maxBodyBytes + " bytes, this operation's maxBodyBytes"
}

// GatewayMessagesMessagesIdempotencyKeyReused fills
// protocol/specs/src/gateway/messages.json, /messages/20/error. An emit sent
// again under its `Idempotency-Key` with another body.
func GatewayMessagesMessagesIdempotencyKeyReused() string {
	return "This Idempotency-Key was first sent with another body"
}

// GatewayMessagesMessagesEmitRate fills
// protocol/specs/src/gateway/messages.json, /messages/21/error. An emit past
// its principal's emit-rate bucket.
func GatewayMessagesMessagesEmitRate() string {
	return "This principal's emits have used its bucket"
}

// GatewayMessagesMessagesUnansweredRequests fills
// protocol/specs/src/gateway/messages.json, /messages/22/error. A request on
// the bus past its client's unanswered requests: `{max}` is the most it may
// hold.
func GatewayMessagesMessagesUnansweredRequests(max string) string {
	return "client has " + max + " unanswered requests; retry when one settles"
}

// GatewayMessagesMessagesStreams fills
// protocol/specs/src/gateway/messages.json, /messages/23/error. A
// subscription past the streams its principal may hold.
func GatewayMessagesMessagesStreams() string {
	return "This principal holds as many streams as it may"
}

// GatewayMessagesMessagesInternal fills
// protocol/specs/src/gateway/messages.json, /messages/24/error. A fault of
// the gateway's own; its log says what.
func GatewayMessagesMessagesInternal() string {
	return "Internal server error"
}

// GatewayMessagesMessagesContentStoreUnavailable fills
// protocol/specs/src/gateway/messages.json, /messages/25/error. A read or an
// upload the Archivist did not answer as its API states: it could not be
// reached, it did not answer in time, it refused the gateway, or it answered
// what its API does not; or the gateway could not get its own service token
// to ask it with.
func GatewayMessagesMessagesContentStoreUnavailable() string {
	return "Content store unavailable"
}

// GatewayMessagesMessagesPlaneUnavailable fills
// protocol/specs/src/gateway/messages.json, /messages/26/error. An emit, or
// anything that reads or writes a table the replicas share, while the signal
// plane's broker is not connected.
func GatewayMessagesMessagesPlaneUnavailable() string {
	return "The signal plane is unavailable: its broker is not connected"
}

// GatewayMessagesMessagesCapacity fills
// protocol/specs/src/gateway/messages.json, /messages/27/error. A
// subscription past the queued bytes the gateway can hold.
func GatewayMessagesMessagesCapacity() string {
	return "The gateway holds as many queued bytes as it can"
}

// GatewayMessagesFailuresPeerUnavailable fills
// protocol/specs/src/gateway/messages.json, /failures/0/message. A request on
// the bus that no subscriber answers: `{channel}` is the request's channel.
// Its payload carries no stamp.
func GatewayMessagesFailuresPeerUnavailable(channel string) string {
	return "No subscriber for " + channel + ": the service that answers it is not connected"
}

// GatewayMessagesChallengesNoCredential fills
// protocol/specs/src/gateway/messages.json, /challenges/noCredential. The
// `WWW-Authenticate` of a 401. For a request that presents no credential. The
// challenge. `{origin}` is the origin the Unauthorized response names:
// `http://` and the request's `Host`, or, for a request that names none, the
// gateway's `publicUrl`.
func GatewayMessagesChallengesNoCredential(origin string) string {
	return "Bearer resource_metadata=\"" + origin + "/.well-known/oauth-protected-resource\""
}

// GatewayMessagesChallengesRefused fills
// protocol/specs/src/gateway/messages.json, /challenges/refused. The
// `WWW-Authenticate` of a 401. For a request whose credential, a bearer token
// or a media token, is refused. The challenge. `{origin}` is the origin the
// Unauthorized response names: `http://` and the request's `Host`, or, for a
// request that names none, the gateway's `publicUrl`.
func GatewayMessagesChallengesRefused(origin string) string {
	return "Bearer error=\"invalid_token\", resource_metadata=\"" + origin + "/.well-known/oauth-protected-resource\""
}

// LibrarianMessagesBootGraphInMemory fills
// protocol/specs/src/librarian/messages.json, /boot/4/refusal. A graph whose
// `type` is `memory`.
func LibrarianMessagesBootGraphInMemory() string {
	return "graph.type is memory: a graph held in the librarian's own memory is not the graph the Weaver writes"
}

// LibrarianMessagesBootVectorsInMemory fills
// protocol/specs/src/librarian/messages.json, /boot/5/refusal. A vector index
// whose `type` is `memory`.
func LibrarianMessagesBootVectorsInMemory() string {
	return "vectors.type is memory: an index held in the librarian's own memory is not the index the Smelter writes"
}

// LibrarianMessagesBootSettleTooLong fills
// protocol/specs/src/librarian/messages.json, /boot/6/refusal. A
// `gather.settleTimeoutMs` that, with the milliseconds a gather can wait for
// the graph (LIBRARIAN.md § The knowledge graph), is not less than
// `heldJobStallMs` of definitions/tables/client/timing.ml: `{heldJobStallMs}`
// is that, `{graphWaitMs}` the wait for the graph, and `{bound}` the first
// less the second, each in decimal digits.
func LibrarianMessagesBootSettleTooLong(bound string, graphWaitMs string, heldJobStallMs string) string {
	return "gather.settleTimeoutMs must be less than " + bound + ": with the " + graphWaitMs + " milliseconds a gather can wait for the graph, it is to end before a held job is called stalled (heldJobStallMs, " + heldJobStallMs + ")"
}

// LibrarianMessagesBootServiceAccountUnset fills
// protocol/specs/src/librarian/messages.json, /boot/7/refusal.
// `XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is unset or empty:
// `{variable}` is the first of the two that is, in that order.
func LibrarianMessagesBootServiceAccountUnset(variable string) string {
	return variable + " is not set in the librarian's environment: a librarian signs in as a service account"
}

// LibrarianMessagesBootSecretUnset fills
// protocol/specs/src/librarian/messages.json, /boot/8/refusal. A member of
// the document names a variable that is unset or empty: `{member}` is that
// member, `graph.passwordEnv`, `embedding.apiKeyEnv`, `vectors.tokenEnv`,
// `matcher.apiKeyEnv` or `gatherer.apiKeyEnv`.
func LibrarianMessagesBootSecretUnset(member string) string {
	return member + " names a variable that is not set in the librarian's environment"
}

// LibrarianMessagesBootApiKeyUnnamed fills
// protocol/specs/src/librarian/messages.json, /boot/9/refusal. An actor whose
// provider always takes a key (definitions/tables/inference/provider_keys.ml)
// names no variable for one by its `apiKeyEnv`: `{actor}` is the actor,
// `matcher` or `gatherer`, `{provider}` its provider, and `{refused}`
// definitions/tables/worker/messages.ml's `factory` row `key-required`.
func LibrarianMessagesBootApiKeyUnnamed(actor string, provider string, refused string) string {
	return actor + ".apiKeyEnv is not stated, and " + actor + ".engine.provider is " + provider + ": " + refused
}

// LibrarianMessagesBootCatalogueRefused fills
// protocol/specs/src/librarian/messages.json, /boot/10/refusal. An actor
// whose client is made with what the model catalogue says of its model, where
// the file `modelCatalogue` names cannot be read or states nothing of the
// model: `{catalogue}` is `modelCatalogue`, `{actor}` the actor, `matcher` or
// `gatherer`, and `{refused}` definitions/tables/worker/messages.ml's
// `factory` row `catalogue-unreadable` or `catalogue-lacks-model`.
func LibrarianMessagesBootCatalogueRefused(catalogue string, actor string, refused string) string {
	return "modelCatalogue names " + catalogue + ", which does not serve the " + actor + ": " + refused
}

// LibrarianMessagesBootProviderUnmade fills
// protocol/specs/src/librarian/messages.json, /boot/11/refusal. An actor of a
// provider the implementation makes no client of: `{actor}` is the actor,
// `matcher` or `gatherer`, `{provider}` its provider, and `{refused}`
// definitions/tables/worker/messages.ml's `factory` row `not-made`.
func LibrarianMessagesBootProviderUnmade(actor string, provider string, refused string) string {
	return actor + ".engine.provider is " + provider + ": " + refused
}

// LibrarianMessagesLoggedRequestMalformedFieldsChannel fills
// protocol/specs/src/librarian/messages.json, /logged/0/fields/channel. A
// request whose payload is not its channel's (LIBRARIAN.md § What it
// answers), answered or not: `{channel}` is the channel, and `{fault}` the
// frame's first fault, in the words of
// definitions/tables/client/fault_words.ml.
func LibrarianMessagesLoggedRequestMalformedFieldsChannel(channel string) string {
	return channel
}

// LibrarianMessagesLoggedRequestMalformedFieldsFault fills
// protocol/specs/src/librarian/messages.json, /logged/0/fields/fault. A
// request whose payload is not its channel's (LIBRARIAN.md § What it
// answers), answered or not: `{channel}` is the channel, and `{fault}` the
// frame's first fault, in the words of
// definitions/tables/client/fault_words.ml.
func LibrarianMessagesLoggedRequestMalformedFieldsFault(fault string) string {
	return fault
}

// LibrarianMessagesLoggedSignalMalformedFieldsChannel fills
// protocol/specs/src/librarian/messages.json, /logged/1/fields/channel. A
// signal it follows (definitions/tables/librarian/followed.ml) whose payload
// is not its channel's: `{channel}` is the channel, and `{fault}` the frame's
// first fault, in the words of definitions/tables/client/fault_words.ml.
func LibrarianMessagesLoggedSignalMalformedFieldsChannel(channel string) string {
	return channel
}

// LibrarianMessagesLoggedSignalMalformedFieldsFault fills
// protocol/specs/src/librarian/messages.json, /logged/1/fields/fault. A
// signal it follows (definitions/tables/librarian/followed.ml) whose payload
// is not its channel's: `{channel}` is the channel, and `{fault}` the frame's
// first fault, in the words of definitions/tables/client/fault_words.ml.
func LibrarianMessagesLoggedSignalMalformedFieldsFault(fault string) string {
	return fault
}

// LibrarianMessagesLoggedViewUnreadFieldsResourceId fills
// protocol/specs/src/librarian/messages.json, /logged/2/fields/resourceId. A
// view that only adds to an answer and cannot be read (LIBRARIAN.md § What a
// failed read does): `{resourceId}` is the resource it is the view of.
// `error` says why.
func LibrarianMessagesLoggedViewUnreadFieldsResourceId(resourceId string) string {
	return resourceId
}

// LibrarianMessagesLoggedNeighboursFromViewsFieldsCount fills
// protocol/specs/src/librarian/messages.json, /logged/4/fields/count. A
// reference search (LIBRARIAN.md § Reference search) that had neighbours the
// graph does not hold, or could not read, and the views do, so that each is
// described from its view: `{count}` is how many, in decimal digits.
func LibrarianMessagesLoggedNeighboursFromViewsFieldsCount(count string) string {
	return count
}

// LibrarianMessagesLoggedVectorHitsFromViewsFieldsCount fills
// protocol/specs/src/librarian/messages.json, /logged/5/fields/count. A
// reference search (LIBRARIAN.md § Reference search) that had resources the
// vector index answered the graph does not hold, or could not read, and the
// views do, so that each is described from its view: `{count}` is how many,
// in decimal digits.
func LibrarianMessagesLoggedVectorHitsFromViewsFieldsCount(count string) string {
	return count
}

// LibrarianMessagesLoggedTextHitsFromViewsFieldsCount fills
// protocol/specs/src/librarian/messages.json, /logged/6/fields/count. A text
// search answered by meaning (LIBRARIAN.md § Text search) that had resources
// on its page the graph does not hold, or could not read, and the views do,
// so that each is described from its view: `{count}` is how many, in decimal
// digits.
func LibrarianMessagesLoggedTextHitsFromViewsFieldsCount(count string) string {
	return count
}

// LibrarianMessagesLoggedTextScoresFieldsChunkHits fills
// protocol/specs/src/librarian/messages.json, /logged/7/fields/chunkHits. A
// text search the vector index answered (LIBRARIAN.md § Text search):
// `{chunkHits}` is how many chunks it answered, `{resources}` how many
// resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of
// those are kept and are not, each in decimal digits. `topScore` and
// `bottomScore` are the highest and the lowest score of those resources, each
// null where there are none, and `floor` the semantic floor: three numbers.
func LibrarianMessagesLoggedTextScoresFieldsChunkHits(chunkHits string) string {
	return chunkHits
}

// LibrarianMessagesLoggedTextScoresFieldsResources fills
// protocol/specs/src/librarian/messages.json, /logged/7/fields/resources. A
// text search the vector index answered (LIBRARIAN.md § Text search):
// `{chunkHits}` is how many chunks it answered, `{resources}` how many
// resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of
// those are kept and are not, each in decimal digits. `topScore` and
// `bottomScore` are the highest and the lowest score of those resources, each
// null where there are none, and `floor` the semantic floor: three numbers.
func LibrarianMessagesLoggedTextScoresFieldsResources(resources string) string {
	return resources
}

// LibrarianMessagesLoggedTextScoresFieldsAboveFloor fills
// protocol/specs/src/librarian/messages.json, /logged/7/fields/aboveFloor. A
// text search the vector index answered (LIBRARIAN.md § Text search):
// `{chunkHits}` is how many chunks it answered, `{resources}` how many
// resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of
// those are kept and are not, each in decimal digits. `topScore` and
// `bottomScore` are the highest and the lowest score of those resources, each
// null where there are none, and `floor` the semantic floor: three numbers.
func LibrarianMessagesLoggedTextScoresFieldsAboveFloor(aboveFloor string) string {
	return aboveFloor
}

// LibrarianMessagesLoggedTextScoresFieldsBelowFloor fills
// protocol/specs/src/librarian/messages.json, /logged/7/fields/belowFloor. A
// text search the vector index answered (LIBRARIAN.md § Text search):
// `{chunkHits}` is how many chunks it answered, `{resources}` how many
// resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of
// those are kept and are not, each in decimal digits. `topScore` and
// `bottomScore` are the highest and the lowest score of those resources, each
// null where there are none, and `floor` the semantic floor: three numbers.
func LibrarianMessagesLoggedTextScoresFieldsBelowFloor(belowFloor string) string {
	return belowFloor
}

// LibrarianMessagesLoggedGraphBehindFieldsResourceId fills
// protocol/specs/src/librarian/messages.json, /logged/9/fields/resourceId. A
// gather of a resource the views hold, and the graph did not come to hold
// within the wait for it (LIBRARIAN.md § The two waits): `{resourceId}` is
// the resource, and `{lastSequence}` the sequence number its view states, in
// decimal digits.
func LibrarianMessagesLoggedGraphBehindFieldsResourceId(resourceId string) string {
	return resourceId
}

// LibrarianMessagesLoggedGraphBehindFieldsLastSequence fills
// protocol/specs/src/librarian/messages.json, /logged/9/fields/lastSequence.
// A gather of a resource the views hold, and the graph did not come to hold
// within the wait for it (LIBRARIAN.md § The two waits): `{resourceId}` is
// the resource, and `{lastSequence}` the sequence number its view states, in
// decimal digits.
func LibrarianMessagesLoggedGraphBehindFieldsLastSequence(lastSequence string) string {
	return lastSequence
}

// LibrarianMessagesLoggedIndexUnsettledFieldsResourceId fills
// protocol/specs/src/librarian/messages.json, /logged/10/fields/resourceId. A
// gather of a resource whose bytes the Smelter decided nothing of within the
// settle bound (LIBRARIAN.md § The two waits): `{resourceId}` is the
// resource.
func LibrarianMessagesLoggedIndexUnsettledFieldsResourceId(resourceId string) string {
	return resourceId
}

// LibrarianMessagesLoggedCitationsSoughtFieldsResourceId fills
// protocol/specs/src/librarian/messages.json, /logged/11/fields/resourceId. A
// request for what refers to a resource, before anything is read
// (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource,
// and `{motivation}` the motivation the request names, or `all` where it
// names none.
func LibrarianMessagesLoggedCitationsSoughtFieldsResourceId(resourceId string) string {
	return resourceId
}

// LibrarianMessagesLoggedCitationsSoughtFieldsMotivation fills
// protocol/specs/src/librarian/messages.json, /logged/11/fields/motivation. A
// request for what refers to a resource, before anything is read
// (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource,
// and `{motivation}` the motivation the request names, or `all` where it
// names none.
func LibrarianMessagesLoggedCitationsSoughtFieldsMotivation(motivation string) string {
	return motivation
}

// LibrarianMessagesLoggedCitingFromViewFieldsResourceId fills
// protocol/specs/src/librarian/messages.json, /logged/12/fields/resourceId. A
// resource a page's annotations are on (LIBRARIAN.md § What refers to a
// resource) that the graph does not hold, or could not read, and the views
// do: `{resourceId}` is the resource.
func LibrarianMessagesLoggedCitingFromViewFieldsResourceId(resourceId string) string {
	return resourceId
}

// LibrarianMessagesLoggedCitingUndescribedFieldsResourceId fills
// protocol/specs/src/librarian/messages.json, /logged/13/fields/resourceId. A
// resource a page's annotations are on that neither the graph nor a view that
// can be read describes, so that its entries state no name (LIBRARIAN.md §
// What refers to a resource): `{resourceId}` is the resource. Where its view
// could not be read, `view-unread` is logged too.
func LibrarianMessagesLoggedCitingUndescribedFieldsResourceId(resourceId string) string {
	return resourceId
}

// ServiceEnvironmentBootRefusalsLine fills
// protocol/specs/src/service-environment/boot-refusals.json, /line. The one
// line the service writes to stderr, its refusal in place of `{refusal}`,
// before it exits.
func ServiceEnvironmentBootRefusalsLine(refusal string) string {
	return "[fatal] " + refusal
}

// ServiceEnvironmentBootRefusalsRefusalsUnnamed fills
// protocol/specs/src/service-environment/boot-refusals.json,
// /refusals/0/refusal. Started without `--config <path>` or `--config=<path>`
// naming a path.
func ServiceEnvironmentBootRefusalsRefusalsUnnamed(service string) string {
	return "The " + service + "'s configuration document is not named: start it with --config <path>"
}

// ServiceEnvironmentBootRefusalsRefusalsUnreadable fills
// protocol/specs/src/service-environment/boot-refusals.json,
// /refusals/1/refusal. The path names no file the service can read: `{path}`
// is the path as it was given, and `{reason}` the system's reason, which
// varies.
func ServiceEnvironmentBootRefusalsRefusalsUnreadable(service string, path string, reason string, schema string) string {
	return "Cannot read the " + service + "'s configuration document at " + path + " (" + reason + "). The launcher writes it; a " + service + " started another way is given one (" + schema + " in protocol/specs/)."
}

// ServiceEnvironmentBootRefusalsRefusalsNotJson fills
// protocol/specs/src/service-environment/boot-refusals.json,
// /refusals/2/refusal. The file is not JSON: `{path}` is the path as it was
// given, and `{reason}` the parser's reason, which varies.
func ServiceEnvironmentBootRefusalsRefusalsNotJson(path string, reason string) string {
	return path + " is not JSON: " + reason
}

// ServiceEnvironmentBootRefusalsRefusalsInvalid fills
// protocol/specs/src/service-environment/boot-refusals.json,
// /refusals/3/refusal. The document is not its schema's: `{path}` is the path
// as it was given, and `{fault}` the document's first fault, named as a
// payload's is (TRANSPORT-CONTRACT.md § Identity), in the words
// definitions/tables/client/fault_words.ml says one in. A Gateway's `signal`
// of `nats` with no `servers`, which its schema does not refuse, `lacks`
// `signal.servers`.
func ServiceEnvironmentBootRefusalsRefusalsInvalid(path string, service string, schema string, fault string) string {
	return path + " is not a " + service + " configuration document (" + schema + "): " + fault
}

// ServiceEnvironmentBootRefusalsRefusalsNoServiceAccount fills
// protocol/specs/src/service-environment/boot-refusals.json,
// /refusals/4/refusal. `XYNOLOG_OIDC_CLIENT_ID` or
// `XYNOLOG_OIDC_CLIENT_SECRET` is unset or empty: `{missing}` is each that
// is, in that order, joined by ` and `.
func ServiceEnvironmentBootRefusalsRefusalsNoServiceAccount(missing string, service string) string {
	return missing + " not set — this " + service + " has no service account to sign in with.\nThe launcher passes both for each service it starts; a " + service + " started another way needs the client its realm registers for it (XYNOLOG_OIDC_CLIENT_ID=xynolog-" + service + ")."
}

// ServiceEnvironmentBootRefusalsRefusalsUnset fills
// protocol/specs/src/service-environment/boot-refusals.json,
// /refusals/5/refusal. A member of the document names an environment variable
// that is unset or empty: `{field}` is the member's JSON pointer, and
// `{name}` the variable.
func ServiceEnvironmentBootRefusalsRefusalsUnset(field string, name string) string {
	return field + " names the environment variable " + name + ", which is not set"
}

// ServiceTelemetryLogLinesLoggerSimple fills
// protocol/specs/src/service-telemetry/log-lines.json, /logger/simple. The
// lines of a service's logger. A line of the `simple` format.
func ServiceTelemetryLogLinesLoggerSimple(timestamp string, level string, message string) string {
	return timestamp + " [" + level + "] " + message
}

// ServiceTelemetryLogLinesSupervisorLine fills
// protocol/specs/src/service-telemetry/log-lines.json, /supervisor/line. The
// line the supervisor writes when it starts a service. The line.
func ServiceTelemetryLogLinesSupervisorLine(time string, name string, count string) string {
	return "[supervise " + time + "] starting " + name + " (rapid failures so far: " + count + ")"
}

// ServiceTelemetryLogLinesSupervisorCounted fills
// protocol/specs/src/service-telemetry/log-lines.json, /supervisor/counted.
// The line the supervisor writes when it starts a service. What a service
// counts the lines that hold of, for each of its lives.
func ServiceTelemetryLogLinesSupervisorCounted(name string) string {
	return "starting " + name
}

// ServiceTelemetryMessagesLoggedConfirmedFieldsDomain fills
// protocol/specs/src/service-telemetry/messages.json,
// /logged/0/fields/domain. A knowledge base that answered
// `browse:kb-requested` with the domain the service's document names for it,
// which the service then serves (LIBRARIAN.md § Boot, SMELTER.md § Boot,
// WEAVER.md § Boot, WORKER-SERVICE.md R1): `{domain}` is that domain, and
// `{did}` the DID the knowledge base names the service's agent by.
func ServiceTelemetryMessagesLoggedConfirmedFieldsDomain(domain string) string {
	return domain
}

// ServiceTelemetryMessagesLoggedConfirmedFieldsDid fills
// protocol/specs/src/service-telemetry/messages.json, /logged/0/fields/did. A
// knowledge base that answered `browse:kb-requested` with the domain the
// service's document names for it, which the service then serves
// (LIBRARIAN.md § Boot, SMELTER.md § Boot, WEAVER.md § Boot,
// WORKER-SERVICE.md R1): `{domain}` is that domain, and `{did}` the DID the
// knowledge base names the service's agent by.
func ServiceTelemetryMessagesLoggedConfirmedFieldsDid(did string) string {
	return did
}

// ServiceTelemetryTelemetryResourceServiceName fills
// protocol/specs/src/service-telemetry/telemetry.json, /resource/0/default.
// An attribute of the resource the services' spans and metrics are exported
// under. Its value when nothing says another, with `{service}` the service's
// name.
func ServiceTelemetryTelemetryResourceServiceName(service string) string {
	return "xynolog-" + service
}

// SmelterMessagesRefusalsRebuildIncomplete fills
// protocol/specs/src/smelter/messages.json, /refusals/0/message. A rebuild of
// anchored text that could not do every resource it set out to (SMELTER.md §
// Rebuild): `{failed}` is how many it could not do, and `{total}` how many it
// set out to do, each in decimal digits.
func SmelterMessagesRefusalsRebuildIncomplete(failed string, total string) string {
	return failed + " of " + total + " resources failed to re-anchor: see the Smelter's log"
}

// SmelterMessagesLoggedNotIndexedFieldsResourceId fills
// protocol/specs/src/smelter/messages.json, /logged/0/fields/resourceId. A
// resource the Smelter decided not to index (SMELTER.md § What it decides):
// `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled`
// carries, `{mediaType}` the media type its bytes were read as, and
// `{checksum}` the checksum of those bytes.
func SmelterMessagesLoggedNotIndexedFieldsResourceId(resourceId string) string {
	return resourceId
}

// SmelterMessagesLoggedNotIndexedFieldsReason fills
// protocol/specs/src/smelter/messages.json, /logged/0/fields/reason. A
// resource the Smelter decided not to index (SMELTER.md § What it decides):
// `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled`
// carries, `{mediaType}` the media type its bytes were read as, and
// `{checksum}` the checksum of those bytes.
func SmelterMessagesLoggedNotIndexedFieldsReason(reason string) string {
	return reason
}

// SmelterMessagesLoggedNotIndexedFieldsContentType fills
// protocol/specs/src/smelter/messages.json, /logged/0/fields/contentType. A
// resource the Smelter decided not to index (SMELTER.md § What it decides):
// `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled`
// carries, `{mediaType}` the media type its bytes were read as, and
// `{checksum}` the checksum of those bytes.
func SmelterMessagesLoggedNotIndexedFieldsContentType(mediaType string) string {
	return mediaType
}

// SmelterMessagesLoggedNotIndexedFieldsContentChecksum fills
// protocol/specs/src/smelter/messages.json, /logged/0/fields/contentChecksum.
// A resource the Smelter decided not to index (SMELTER.md § What it decides):
// `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled`
// carries, `{mediaType}` the media type its bytes were read as, and
// `{checksum}` the checksum of those bytes.
func SmelterMessagesLoggedNotIndexedFieldsContentChecksum(checksum string) string {
	return checksum
}

// SmelterMessagesLoggedContentUnreadFieldsResourceId fills
// protocol/specs/src/smelter/messages.json, /logged/1/fields/resourceId. A
// resource whose bytes the Smelter could not read (SMELTER.md § What it
// decides): `{resourceId}` is the resource. `error` says why.
func SmelterMessagesLoggedContentUnreadFieldsResourceId(resourceId string) string {
	return resourceId
}

// SmelterMessagesLoggedEventFailedFieldsResourceId fills
// protocol/specs/src/smelter/messages.json, /logged/2/fields/resourceId. An
// event the Smelter could not apply because its embedding provider failed a
// request (SMELTER.md § The embedding provider): `{resourceId}` is the
// event's resource, `{provider}` the provider's `type` (EmbeddingConfig),
// `{model}` the model it was asked for, and `{status}` the status it answered
// with. `slice` is which request of the batch it was, and `error` says why.
func SmelterMessagesLoggedEventFailedFieldsResourceId(resourceId string) string {
	return resourceId
}

// SmelterMessagesLoggedEventFailedFieldsProvider fills
// protocol/specs/src/smelter/messages.json, /logged/2/fields/provider. An
// event the Smelter could not apply because its embedding provider failed a
// request (SMELTER.md § The embedding provider): `{resourceId}` is the
// event's resource, `{provider}` the provider's `type` (EmbeddingConfig),
// `{model}` the model it was asked for, and `{status}` the status it answered
// with. `slice` is which request of the batch it was, and `error` says why.
func SmelterMessagesLoggedEventFailedFieldsProvider(provider string) string {
	return provider
}

// SmelterMessagesLoggedEventFailedFieldsModel fills
// protocol/specs/src/smelter/messages.json, /logged/2/fields/model. An event
// the Smelter could not apply because its embedding provider failed a request
// (SMELTER.md § The embedding provider): `{resourceId}` is the event's
// resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}`
// the model it was asked for, and `{status}` the status it answered with.
// `slice` is which request of the batch it was, and `error` says why.
func SmelterMessagesLoggedEventFailedFieldsModel(model string) string {
	return model
}

// SmelterMessagesLoggedEventFailedFieldsStatus fills
// protocol/specs/src/smelter/messages.json, /logged/2/fields/status. An event
// the Smelter could not apply because its embedding provider failed a request
// (SMELTER.md § The embedding provider): `{resourceId}` is the event's
// resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}`
// the model it was asked for, and `{status}` the status it answered with.
// `slice` is which request of the batch it was, and `error` says why.
func SmelterMessagesLoggedEventFailedFieldsStatus(status string) string {
	return status
}

// WeaverMessagesLoggedFrameUnrecordedFieldsChannel fills
// protocol/specs/src/weaver/messages.json, /logged/0/fields/channel. A frame
// on a channel of the record that carries no recorded event (WEAVER.md § What
// it follows): `{channel}` is the channel. `error` says why it carries none.
func WeaverMessagesLoggedFrameUnrecordedFieldsChannel(channel string) string {
	return channel
}

// WeaverMessagesLoggedDivergentMissingNodeFieldsResourceId fills
// protocol/specs/src/weaver/messages.json, /logged/1/fields/resourceId. A
// resource of the catalog that the graph does not have (WEAVER.md §
// Reconcile), before it is healed: `{resourceId}` is the resource.
func WeaverMessagesLoggedDivergentMissingNodeFieldsResourceId(resourceId string) string {
	return resourceId
}

// WeaverMessagesLoggedDivergentArchivedMismatchFieldsResourceId fills
// protocol/specs/src/weaver/messages.json, /logged/2/fields/resourceId. A
// resource of the catalog whose archived flag in the graph is not the
// record's (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is
// the resource.
func WeaverMessagesLoggedDivergentArchivedMismatchFieldsResourceId(resourceId string) string {
	return resourceId
}

// WeaverMessagesLoggedDivergentEntityTypesMismatchFieldsResourceId fills
// protocol/specs/src/weaver/messages.json, /logged/3/fields/resourceId. A
// resource of the catalog whose entity types in the graph are not the
// record's (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is
// the resource.
func WeaverMessagesLoggedDivergentEntityTypesMismatchFieldsResourceId(resourceId string) string {
	return resourceId
}

// WeaverMessagesLoggedDivergentAnnotationSetMismatchFieldsResourceId fills
// protocol/specs/src/weaver/messages.json, /logged/4/fields/resourceId. A
// resource of the catalog of which the graph and the record do not hold the
// same annotations (WEAVER.md § Reconcile), before it is healed:
// `{resourceId}` is the resource.
func WeaverMessagesLoggedDivergentAnnotationSetMismatchFieldsResourceId(resourceId string) string {
	return resourceId
}

// WeaverMessagesLoggedDivergentAnnotationCreatorUnrecordedFieldsResourceId
// fills protocol/specs/src/weaver/messages.json, /logged/5/fields/resourceId.
// A resource of the catalog with an annotation in the graph whose creator the
// record does not state (WEAVER.md § Reconcile), before it is healed:
// `{resourceId}` is the resource.
func WeaverMessagesLoggedDivergentAnnotationCreatorUnrecordedFieldsResourceId(resourceId string) string {
	return resourceId
}

// WeaverMessagesLoggedDivergentAnnotationContentMismatchFieldsResourceId
// fills protocol/specs/src/weaver/messages.json, /logged/6/fields/resourceId.
// A resource of the catalog with an annotation in the graph that is not what
// the graph is to hold of the record's (WEAVER.md § Reconcile), before it is
// healed: `{resourceId}` is the resource.
func WeaverMessagesLoggedDivergentAnnotationContentMismatchFieldsResourceId(resourceId string) string {
	return resourceId
}

// WeaverMessagesLoggedRebuildMalformedFieldsError fills
// protocol/specs/src/weaver/messages.json, /logged/7/fields/error. A
// `weave:rebuild` whose payload is not its channel's (WEAVER.md § Rebuild):
// `{fault}` is the payload's first fault, in the words TRANSPORT-CONTRACT.md
// § Identity says a fault in.
func WeaverMessagesLoggedRebuildMalformedFieldsError(fault string) string {
	return fault
}

// WorkerMessagesBootKeyUnset fills protocol/specs/src/worker/messages.json,
// /boot/4/refusal. `XYNOLOG_OIDC_CLIENT_KEY` is unset or empty.
func WorkerMessagesBootKeyUnset() string {
	return "XYNOLOG_OIDC_CLIENT_KEY is not set in the worker's environment: a worker signs in as a service account"
}

// WorkerMessagesBootKeyUnreadable fills
// protocol/specs/src/worker/messages.json, /boot/5/refusal.
// `XYNOLOG_OIDC_CLIENT_KEY` is not a PEM private key the service can read
// without a passphrase.
func WorkerMessagesBootKeyUnreadable() string {
	return "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not an unencrypted PEM private key"
}

// WorkerMessagesBootKeyNotRsa fills protocol/specs/src/worker/messages.json,
// /boot/6/refusal. `XYNOLOG_OIDC_CLIENT_KEY` is a private key that is not
// RSA.
func WorkerMessagesBootKeyNotRsa() string {
	return "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not an RSA key: a worker signs its assertions with RS256"
}

// WorkerMessagesBootApiKeyUnset fills
// protocol/specs/src/worker/messages.json, /boot/7/refusal. An engine names,
// by its `apiKeyEnv`, a variable that is unset or empty: `{knowledgeBase}` is
// the index of its knowledge base in `knowledgeBases`, and `{engine}` its
// index in that one's `engines`, each in decimal digits.
func WorkerMessagesBootApiKeyUnset(knowledgeBase string, engine string) string {
	return "knowledgeBases[" + knowledgeBase + "].engines[" + engine + "].apiKeyEnv names a variable that is not set in the worker's environment"
}

// WorkerMessagesBootApiKeyUnnamed fills
// protocol/specs/src/worker/messages.json, /boot/8/refusal. An engine whose
// provider always takes a key (definitions/tables/inference/provider_keys.ml)
// names no variable for one by its `apiKeyEnv`: `{knowledgeBase}` is the
// index of its knowledge base in `knowledgeBases`, and `{engine}` its index
// in that one's `engines`, each in decimal digits, `{provider}` its provider,
// and `{refused}` `factory`'s `key-required`.
func WorkerMessagesBootApiKeyUnnamed(knowledgeBase string, engine string, provider string, refused string) string {
	return "knowledgeBases[" + knowledgeBase + "].engines[" + engine + "].apiKeyEnv is not stated, and knowledgeBases[" + knowledgeBase + "].engines[" + engine + "].engine.provider is " + provider + ": " + refused
}

// WorkerMessagesBootCatalogueRefused fills
// protocol/specs/src/worker/messages.json, /boot/9/refusal. An engine whose
// client is made with what the model catalogue says of its model, where the
// file `modelCatalogue` names cannot be read or states nothing of the model:
// `{catalogue}` is `modelCatalogue`, `{knowledgeBase}` the index of the
// engine's knowledge base in `knowledgeBases`, and `{engine}` its index in
// that one's `engines`, each in decimal digits, and `{refused}` `factory`'s
// `catalogue-unreadable` or `catalogue-lacks-model`.
func WorkerMessagesBootCatalogueRefused(catalogue string, knowledgeBase string, engine string, refused string) string {
	return "modelCatalogue names " + catalogue + ", which does not serve knowledgeBases[" + knowledgeBase + "].engines[" + engine + "]: " + refused
}

// WorkerMessagesBootProviderUnmade fills
// protocol/specs/src/worker/messages.json, /boot/10/refusal. An engine of a
// provider the implementation makes no client of: `{knowledgeBase}` is the
// index of its knowledge base in `knowledgeBases`, and `{engine}` its index
// in that one's `engines`, each in decimal digits, `{provider}` its provider,
// and `{refused}` `factory`'s `not-made`.
func WorkerMessagesBootProviderUnmade(knowledgeBase string, engine string, provider string, refused string) string {
	return "knowledgeBases[" + knowledgeBase + "].engines[" + engine + "].engine.provider is " + provider + ": " + refused
}

// WorkerMessagesBootDomainTwice fills
// protocol/specs/src/worker/messages.json, /boot/11/refusal. Two of
// `knowledgeBases` name one `domain`: `{later}` is the index of the later,
// and `{earlier}` of the earlier, each in decimal digits.
func WorkerMessagesBootDomainTwice(later string, earlier string) string {
	return "knowledgeBases[" + later + "].domain is the domain of knowledgeBases[" + earlier + "]: a worker serves a knowledge base once"
}

// WorkerMessagesBootNoneAdmits fills protocol/specs/src/worker/messages.json,
// /boot/12/refusal. Every knowledge base refused the service before any was
// confirmed.
func WorkerMessagesBootNoneAdmits() string {
	return "No knowledge base admits this worker: each of its knowledgeBases refused it"
}

// WorkerMessagesBootCannotListen fills
// protocol/specs/src/worker/messages.json, /boot/13/refusal. The service
// cannot listen on its `port`: `{port}` is the port, in decimal digits, and
// `{why}` the system's reason, which varies.
func WorkerMessagesBootCannotListen(port string, why string) string {
	return "Cannot listen on port " + port + ": " + why
}

// WorkerMessagesJobMark fills protocol/specs/src/worker/messages.json,
// /job/mark. How an error names the job, by its type, as `{job}`:
// `{motivation}` is a mark job's motivation.
func WorkerMessagesJobMark(motivation string) string {
	return "mark (" + motivation + ")"
}

// WorkerMessagesErrorsUnextractable fills
// protocol/specs/src/worker/messages.json, /errors/0/error. A job on a
// resource whose media type has no text the worker can read: `{resourceId}`
// is the resource, and `{mediaType}` its media type.
func WorkerMessagesErrorsUnextractable(job string, resourceId string, mediaType string) string {
	return "Cannot run " + job + " on resource " + resourceId + ": media type '" + mediaType + "' has no extractable text to analyze"
}

// WorkerMessagesErrorsNotSettled fills
// protocol/specs/src/worker/messages.json, /errors/1/error. A job on a
// resource whose anchored text the Smelter has not yet settled:
// `{resourceId}` is the resource.
func WorkerMessagesErrorsNotSettled(resourceId string) string {
	return "Anchored text not yet derived for resource " + resourceId + " — Smelter has not settled; retrying"
}

// WorkerMessagesErrorsAnchoredDeclined fills
// protocol/specs/src/worker/messages.json, /errors/2/error. A job on a
// resource the anchored-text consult declines: `{resourceId}` is the
// resource, and `{declined}` what the consult answered, `no-map` or
// `unknown`.
func WorkerMessagesErrorsAnchoredDeclined(job string, resourceId string, declined string) string {
	return "Cannot run " + job + " on resource " + resourceId + ": anchored-text consult returned '" + declined + "'"
}

// WorkerMessagesErrorsNotServed fills
// protocol/specs/src/worker/messages.json, /errors/3/error. A job of a
// motivation the engine that took it does not serve.
func WorkerMessagesErrorsNotServed(job string) string {
	return "Worker not configured for job: " + job
}

// WorkerMessagesErrorsNoProcessor fills
// protocol/specs/src/worker/messages.json, /errors/4/error. A tagging job
// handed over without the schema it names.
func WorkerMessagesErrorsNoProcessor(job string) string {
	return "No processor for job: " + job
}

// WorkerMessagesErrorsWindowTooSmall fills
// protocol/specs/src/worker/messages.json, /errors/5/error. A model whose
// window leaves a piece 64 tokens or fewer: `{contextTokens}` is the window,
// `{scaffoldTokens}` the tokens of the prompt without its piece, and
// `{inputBudget}` what is left, each in decimal digits.
func WorkerMessagesErrorsWindowTooSmall(contextTokens string, scaffoldTokens string, inputBudget string) string {
	return "Inference window too small for detection: context " + contextTokens + " tokens minus scaffold " + scaffoldTokens + " leaves an input budget of " + inputBudget + " (need > 64). Use a model with a larger context window or reduce the prompt scaffold."
}

// WorkerMessagesErrorsOllamaRefused fills
// protocol/specs/src/worker/messages.json, /errors/6/error. An Ollama
// engine's generation refused: `{status}` is the status, and `{body}` the
// body, as it was sent.
func WorkerMessagesErrorsOllamaRefused(status string, body string) string {
	return "Ollama API error (" + status + "): " + body
}

// WorkerMessagesErrorsAnthropicRefused fills
// protocol/specs/src/worker/messages.json, /errors/7/error. An Anthropic
// engine's request refused: `{said}` is `said`'s `anthropic`.
func WorkerMessagesErrorsAnthropicRefused(said string) string {
	return said
}

// WorkerMessagesErrorsUnreadable fills
// protocol/specs/src/worker/messages.json, /errors/8/error. An answer that
// cannot be read: `{detail}` is one of `details`, and `{stopReason}` why the
// model stopped, `end_turn` where an Ollama engine's says `stop`.
func WorkerMessagesErrorsUnreadable(detail string, stopReason string) string {
	return "Structured response could not be read: " + detail + " (stop_reason: " + stopReason + ")"
}

// WorkerMessagesErrorsWaitStated fills
// protocol/specs/src/worker/messages.json, /errors/9/error. A refusal whose
// stated wait is over 120 seconds: `{failure}` is the refusal's error,
// `anthropic-refused` or `anthropic-limits-refused`, and `{said}` one of
// `waits`.
func WorkerMessagesErrorsWaitStated(failure string, said string) string {
	return failure + "; the provider said to wait (" + said + "), which is longer than the 120 seconds this driver waits"
}

// WorkerMessagesErrorsWithheld fills protocol/specs/src/worker/messages.json,
// /errors/10/error. An answer the provider withheld, an Anthropic
// `stop_reason` of `refusal`: `{why}` is made of `stopDetails`' parts, each
// where its situation holds. A streamed answer states its `stop_details` on
// its `message_delta` event, beside its `stop_reason`.
func WorkerMessagesErrorsWithheld(why string) string {
	return "The provider withheld its answer: refusal" + why
}

// WorkerMessagesErrorsNoStructuredOutputs fills
// protocol/specs/src/worker/messages.json, /errors/11/error. A mark job on an
// Anthropic model the Models API does not report strict structured outputs
// for: `{model}` is the model.
func WorkerMessagesErrorsNoStructuredOutputs(model string) string {
	return "Model '" + model + "' does not report support for strict structured outputs (Models API capabilities.structured_outputs). It is refused: a generation the provider does not hold to the schema can come back unreadable. Give the agent that does this work a model that reports supported: true."
}

// WorkerMessagesErrorsOllamaLimitsRefused fills
// protocol/specs/src/worker/messages.json, /errors/12/error. `/api/show`
// refused: `{model}` is the model, `{status}` the status, and `{said}` the
// body, as it was sent.
func WorkerMessagesErrorsOllamaLimitsRefused(model string, status string, said string) string {
	return "Failed to discover model limits for '" + model + "' from Ollama's /api/show: refused with status " + status + ": " + said
}

// WorkerMessagesErrorsAnthropicLimitsRefused fills
// protocol/specs/src/worker/messages.json, /errors/13/error. The Models API
// refused: `{model}` is the model, `{status}` the status, and `{said}` what
// `anthropic-refused` says of the refusal.
func WorkerMessagesErrorsAnthropicLimitsRefused(model string, status string, said string) string {
	return "Failed to discover model limits for '" + model + "' from the Models API: refused with status " + status + ": " + said
}

// WorkerMessagesErrorsNoContextLength fills
// protocol/specs/src/worker/messages.json, /errors/14/error. `/api/show`
// answered with no context length: `{model}` is the model.
func WorkerMessagesErrorsNoContextLength(model string) string {
	return "/api/show reports no context length for '" + model + "'"
}

// WorkerMessagesErrorsNoCeilings fills
// protocol/specs/src/worker/messages.json, /errors/15/error. The Models API
// answered without a `max_input_tokens` or without a `max_tokens`, or with
// either null: `{model}` is the model.
func WorkerMessagesErrorsNoCeilings(model string) string {
	return "Models API reports no context/output ceilings for '" + model + "'"
}

// WorkerMessagesErrorsAnthropicLimitsUnanswered fills
// protocol/specs/src/worker/messages.json, /errors/16/error. A request that
// learns an Anthropic model's limits that ended with no answer and no status
// on every asking, as a connection that ends unanswered does: `{model}` is
// the model.
func WorkerMessagesErrorsAnthropicLimitsUnanswered(model string) string {
	return "Failed to discover model limits for '" + model + "' from the Models API"
}

// WorkerMessagesErrorsUnsupportedOutput fills
// protocol/specs/src/worker/messages.json, /errors/17/error. A yield job for
// a media type the worker does not generate: `{mediaType}` is the job's
// `outputMediaType`, and `{generatable}` each media type
// definitions/tables/media_types/registry.ml says is generatable, in its
// order, joined by ` or `.
func WorkerMessagesErrorsUnsupportedOutput(mediaType string, generatable string) string {
	return "Unsupported outputMediaType for generation: " + mediaType + ". Generation produces " + generatable + "."
}

// WorkerMessagesErrorsOverWindow fills
// protocol/specs/src/worker/messages.json, /errors/18/error. A generation on
// an Ollama engine whose prompt and length are together over its model's
// window, in tokens as WORKER-SERVICE.md D3 counts them, refused before it is
// asked: a yield job's (Y2), and any other the engine's driver is asked for,
// a Librarian's among them. `{promptTokens}` is the tokens of the prompt,
// `{maxTokens}` the tokens asked for, a yield job's `maxTokens`, `{model}`
// the model, and `{contextTokens}` its window, each number in decimal digits.
func WorkerMessagesErrorsOverWindow(promptTokens string, maxTokens string, model string, contextTokens string) string {
	return "The prompt (~" + promptTokens + " tokens) and the " + maxTokens + " tokens asked for are together over the context window of '" + model + "' (" + contextTokens + " tokens)"
}

// WorkerMessagesErrorsPdfCutOff fills
// protocol/specs/src/worker/messages.json, /errors/19/error. A yield job to
// PDF whose model was cut off in a source that does not compile (Y12):
// `{maxTokens}` is the tokens asked for, in decimal digits, and `{said}` what
// the compiler said, which varies, or `said`'s `compile-timed-out`.
func WorkerMessagesErrorsPdfCutOff(maxTokens string, said string) string {
	return "Generation stopped at the maxTokens ceiling (" + maxTokens + " tokens) and the cut-off Typst source does not compile — repair cannot help; raise maxTokens. Compile error: " + said
}

// WorkerMessagesErrorsPdfUncompiled fills
// protocol/specs/src/worker/messages.json, /errors/20/error. A yield job to
// PDF whose source did not compile, and neither did either repair of it
// (Y12): `{said}` is what the compiler said of the last, which varies, or
// `said`'s `compile-timed-out`.
func WorkerMessagesErrorsPdfUncompiled(said string) string {
	return "Typst compilation failed after 2 repair attempts: " + said
}

// WorkerMessagesErrorsOutputTooLarge fills
// protocol/specs/src/worker/messages.json, /errors/21/error. A yield job that
// made a document of more than 209715200 bytes (Y14): `{bytes}` is how many
// it is, in decimal digits.
func WorkerMessagesErrorsOutputTooLarge(bytes string) string {
	return "Generated artifact exceeds the output byte budget: " + bytes + " bytes > 209715200. Refusing a runaway generation."
}

// WorkerMessagesFactoryKeyRequired fills
// protocol/specs/src/worker/messages.json, /factory/0/refused. A provider
// that always takes a key, given none: `{called}` is the provider's `called`
// in definitions/tables/inference/provider_keys.ml.
func WorkerMessagesFactoryKeyRequired(called string) string {
	return "api_key is required for the " + called + " inference client"
}

// WorkerMessagesFactoryCatalogueUnreadable fills
// protocol/specs/src/worker/messages.json, /factory/1/refused. A provider
// whose client is made with what the model catalogue says of its model, where
// the catalogue's file cannot be read as one: `{why}` is the reader's reason,
// which varies.
func WorkerMessagesFactoryCatalogueUnreadable(why string) string {
	return "the model catalogue cannot be read: " + why
}

// WorkerMessagesFactoryCatalogueLacksModel fills
// protocol/specs/src/worker/messages.json, /factory/2/refused. A provider
// whose client is made with what the model catalogue says of its model, where
// the catalogue states nothing of that model: `{generatedAt}` is when the
// catalogue says it was made, as it says it, `{model}` the model, and
// `{provider}` the provider.
func WorkerMessagesFactoryCatalogueLacksModel(generatedAt string, model string, provider string) string {
	return "the model catalogue (models.dev, " + generatedAt + ") states nothing of the model " + model + " of the provider " + provider
}

// WorkerMessagesFactoryNotMade fills protocol/specs/src/worker/messages.json,
// /factory/3/refused. A provider the implementation makes no client of:
// `{provider}` is the provider.
func WorkerMessagesFactoryNotMade(provider string) string {
	return "this implementation makes no client of the provider " + provider
}

// WorkerMessagesDetailsNotJson fills protocol/specs/src/worker/messages.json,
// /details/0/detail. An answer that is not JSON.
func WorkerMessagesDetailsNotJson() string {
	return "response is not valid JSON"
}

// WorkerMessagesDetailsNotArray fills
// protocol/specs/src/worker/messages.json, /details/1/detail. An answer that
// is JSON and not an array: `{kind}` is what it is, `object`, `string`,
// `number`, `boolean` or `null`.
func WorkerMessagesDetailsNotArray(kind string) string {
	return "parsed to " + kind + ", not an array"
}

// WorkerMessagesDetailsEmpty fills protocol/specs/src/worker/messages.json,
// /details/2/detail. An answer with no text.
func WorkerMessagesDetailsEmpty() string {
	return "response is empty"
}

// WorkerMessagesDetailsNotAnObject fills
// protocol/specs/src/worker/messages.json, /details/3/detail. An Ollama
// engine's answer whose body is not a JSON object, so that it states no text
// and no reason the model stopped, which is then `unknown`.
func WorkerMessagesDetailsNotAnObject() string {
	return "the provider's answer is not a JSON object"
}

// WorkerMessagesWaitsSeconds fills protocol/specs/src/worker/messages.json,
// /waits/0/said. A `retry-after` of `{seconds}`, as it was sent.
func WorkerMessagesWaitsSeconds(seconds string) string {
	return "retry-after: " + seconds
}

// WorkerMessagesWaitsMilliseconds fills
// protocol/specs/src/worker/messages.json, /waits/1/said. A `retry-after-ms`
// of `{milliseconds}`, as it was sent.
func WorkerMessagesWaitsMilliseconds(milliseconds string) string {
	return "retry-after-ms: " + milliseconds
}

// WorkerMessagesSaidAnthropic fills protocol/specs/src/worker/messages.json,
// /said/0/said. An Anthropic engine's request refused: `{status}` is the
// refusal's status, in decimal digits, and `{message}` the words of its
// body's `error.message`, or the body as it was sent where it is not JSON
// whose `error` has a `message` that is a text.
func WorkerMessagesSaidAnthropic(status string, message string) string {
	return "Anthropic API error (" + status + "): " + message
}

// WorkerMessagesSaidCompileTimedOut fills
// protocol/specs/src/worker/messages.json, /said/1/said. A PDF's source whose
// compile was ended (Y19), in the place of what the compiler says of one it
// refuses, wherever that is said: `{seconds}` is `pdfCompileTimeoutMs` in
// definitions/tables/client/timing.ml, in seconds, in decimal digits.
func WorkerMessagesSaidCompileTimedOut(seconds string) string {
	return "error: the source was still compiling after " + seconds + " seconds and was stopped. Look for a loop that runs too long"
}

// WorkerMessagesStopDetailsCategory fills
// protocol/specs/src/worker/messages.json, /stopDetails/0/said. The withheld
// answer's `stop_details.category` is a text that is not empty: `{category}`
// is that text. It is null or absent where the refusal maps to no category
// the provider names.
func WorkerMessagesStopDetailsCategory(category string) string {
	return " (" + category + ")"
}

// WorkerMessagesStopDetailsExplanation fills
// protocol/specs/src/worker/messages.json, /stopDetails/1/said. The withheld
// answer's `stop_details.explanation` is a text that is not empty:
// `{explanation}` is that text. It is null or absent where the refusal maps
// to no category the provider names.
func WorkerMessagesStopDetailsExplanation(explanation string) string {
	return ": " + explanation
}

// WorkerMessagesLoggedRefusedFieldsDomain fills
// protocol/specs/src/worker/messages.json, /logged/0/fields/domain. A
// knowledge base that refused the worker: `{domain}` is its domain. `reason`
// says why.
func WorkerMessagesLoggedRefusedFieldsDomain(domain string) string {
	return domain
}

// WorkerMessagesLoggedTroubleFieldsDomain fills
// protocol/specs/src/worker/messages.json, /logged/1/fields/domain. A
// knowledge base in trouble, which the worker starts again: `{domain}` is its
// domain. `error` says what the trouble was, and `waitMs` how long it waits,
// in milliseconds.
func WorkerMessagesLoggedTroubleFieldsDomain(domain string) string {
	return domain
}

// WorkerMessagesLoggedOllamaAskedFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/2/fields/model. An Ollama
// engine's generation, before it is asked (WORKER-SERVICE.md D1): `{model}`
// is the model, `{promptLength}` the prompt's length in code points, and
// `{maxTokens}` the tokens asked for, each number in decimal digits.
// `temperature` is the temperature asked for, and `structured` whether the
// answer is to be an array of objects.
func WorkerMessagesLoggedOllamaAskedFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedOllamaAskedFieldsPromptLength fills
// protocol/specs/src/worker/messages.json, /logged/2/fields/promptLength. An
// Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1):
// `{model}` is the model, `{promptLength}` the prompt's length in code
// points, and `{maxTokens}` the tokens asked for, each number in decimal
// digits. `temperature` is the temperature asked for, and `structured`
// whether the answer is to be an array of objects.
func WorkerMessagesLoggedOllamaAskedFieldsPromptLength(promptLength string) string {
	return promptLength
}

// WorkerMessagesLoggedOllamaAskedFieldsMaxTokens fills
// protocol/specs/src/worker/messages.json, /logged/2/fields/maxTokens. An
// Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1):
// `{model}` is the model, `{promptLength}` the prompt's length in code
// points, and `{maxTokens}` the tokens asked for, each number in decimal
// digits. `temperature` is the temperature asked for, and `structured`
// whether the answer is to be an array of objects.
func WorkerMessagesLoggedOllamaAskedFieldsMaxTokens(maxTokens string) string {
	return maxTokens
}

// WorkerMessagesLoggedOllamaThinkingFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/3/fields/model. An Ollama
// engine's answer that carries a `thinking` although it was asked with
// `think: false`, said once for the answer: `{model}` is the model, and
// `{thinkingChars}` the length of its `thinking` in code points, in decimal
// digits.
func WorkerMessagesLoggedOllamaThinkingFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedOllamaThinkingFieldsThinkingChars fills
// protocol/specs/src/worker/messages.json, /logged/3/fields/thinkingChars. An
// Ollama engine's answer that carries a `thinking` although it was asked with
// `think: false`, said once for the answer: `{model}` is the model, and
// `{thinkingChars}` the length of its `thinking` in code points, in decimal
// digits.
func WorkerMessagesLoggedOllamaThinkingFieldsThinkingChars(thinkingChars string) string {
	return thinkingChars
}

// WorkerMessagesLoggedOllamaRefusedFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/4/fields/model. An Ollama
// engine's generation refused (`ollama-refused`): `{model}` is the model,
// `{status}` the status, in decimal digits, and `{body}` the body, as it was
// sent.
func WorkerMessagesLoggedOllamaRefusedFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedOllamaRefusedFieldsStatus fills
// protocol/specs/src/worker/messages.json, /logged/4/fields/status. An Ollama
// engine's generation refused (`ollama-refused`): `{model}` is the model,
// `{status}` the status, in decimal digits, and `{body}` the body, as it was
// sent.
func WorkerMessagesLoggedOllamaRefusedFieldsStatus(status string) string {
	return status
}

// WorkerMessagesLoggedOllamaRefusedFieldsBody fills
// protocol/specs/src/worker/messages.json, /logged/4/fields/body. An Ollama
// engine's generation refused (`ollama-refused`): `{model}` is the model,
// `{status}` the status, in decimal digits, and `{body}` the body, as it was
// sent.
func WorkerMessagesLoggedOllamaRefusedFieldsBody(body string) string {
	return body
}

// WorkerMessagesLoggedOllamaEmptyFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/5/fields/model. An Ollama
// engine's answer with no text (`details`' `empty`): `{model}` is the model,
// and `{stopReason}` why the model stopped, as `unreadable` says it.
// `thinkingChars` is the length of its `thinking` in code points, or null
// where it carries none.
func WorkerMessagesLoggedOllamaEmptyFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedOllamaEmptyFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/5/fields/stopReason. An
// Ollama engine's answer with no text (`details`' `empty`): `{model}` is the
// model, and `{stopReason}` why the model stopped, as `unreadable` says it.
// `thinkingChars` is the length of its `thinking` in code points, or null
// where it carries none.
func WorkerMessagesLoggedOllamaEmptyFieldsStopReason(stopReason string) string {
	return stopReason
}

// WorkerMessagesLoggedOllamaAnsweredFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/6/fields/model. An Ollama
// engine's generation answered with text: `{model}` is the model,
// `{textLength}` the text's length in code points, in decimal digits, and
// `{stopReason}` why the model stopped, as `unreadable` says it.
func WorkerMessagesLoggedOllamaAnsweredFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedOllamaAnsweredFieldsTextLength fills
// protocol/specs/src/worker/messages.json, /logged/6/fields/textLength. An
// Ollama engine's generation answered with text: `{model}` is the model,
// `{textLength}` the text's length in code points, in decimal digits, and
// `{stopReason}` why the model stopped, as `unreadable` says it.
func WorkerMessagesLoggedOllamaAnsweredFieldsTextLength(textLength string) string {
	return textLength
}

// WorkerMessagesLoggedOllamaAnsweredFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/6/fields/stopReason. An
// Ollama engine's generation answered with text: `{model}` is the model,
// `{textLength}` the text's length in code points, in decimal digits, and
// `{stopReason}` why the model stopped, as `unreadable` says it.
func WorkerMessagesLoggedOllamaAnsweredFieldsStopReason(stopReason string) string {
	return stopReason
}

// WorkerMessagesLoggedAnthropicAskedFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/7/fields/model. An
// Anthropic engine's generation of text, before it is asked
// (WORKER-SERVICE.md D20, Y9): `{model}` is the model, `{promptLength}` the
// prompt's length in code points, and `{maxTokens}` the tokens asked for,
// each number in decimal digits. `temperature` is the temperature the caller
// asked for, which is not sent.
func WorkerMessagesLoggedAnthropicAskedFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedAnthropicAskedFieldsPromptLength fills
// protocol/specs/src/worker/messages.json, /logged/7/fields/promptLength. An
// Anthropic engine's generation of text, before it is asked
// (WORKER-SERVICE.md D20, Y9): `{model}` is the model, `{promptLength}` the
// prompt's length in code points, and `{maxTokens}` the tokens asked for,
// each number in decimal digits. `temperature` is the temperature the caller
// asked for, which is not sent.
func WorkerMessagesLoggedAnthropicAskedFieldsPromptLength(promptLength string) string {
	return promptLength
}

// WorkerMessagesLoggedAnthropicAskedFieldsMaxTokens fills
// protocol/specs/src/worker/messages.json, /logged/7/fields/maxTokens. An
// Anthropic engine's generation of text, before it is asked
// (WORKER-SERVICE.md D20, Y9): `{model}` is the model, `{promptLength}` the
// prompt's length in code points, and `{maxTokens}` the tokens asked for,
// each number in decimal digits. `temperature` is the temperature the caller
// asked for, which is not sent.
func WorkerMessagesLoggedAnthropicAskedFieldsMaxTokens(maxTokens string) string {
	return maxTokens
}

// WorkerMessagesLoggedAnthropicAskedStructuredFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/8/fields/model. An
// Anthropic engine's generation of an array of objects, once its model is
// known to hold a reply to a schema (F13) and before it is asked (D20):
// `{model}` is the model, `{promptLength}` the prompt's length in code
// points, and `{maxTokens}` the tokens asked for, each number in decimal
// digits. `temperature` is the temperature the caller asked for, which is not
// sent.
func WorkerMessagesLoggedAnthropicAskedStructuredFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedAnthropicAskedStructuredFieldsPromptLength fills
// protocol/specs/src/worker/messages.json, /logged/8/fields/promptLength. An
// Anthropic engine's generation of an array of objects, once its model is
// known to hold a reply to a schema (F13) and before it is asked (D20):
// `{model}` is the model, `{promptLength}` the prompt's length in code
// points, and `{maxTokens}` the tokens asked for, each number in decimal
// digits. `temperature` is the temperature the caller asked for, which is not
// sent.
func WorkerMessagesLoggedAnthropicAskedStructuredFieldsPromptLength(promptLength string) string {
	return promptLength
}

// WorkerMessagesLoggedAnthropicAskedStructuredFieldsMaxTokens fills
// protocol/specs/src/worker/messages.json, /logged/8/fields/maxTokens. An
// Anthropic engine's generation of an array of objects, once its model is
// known to hold a reply to a schema (F13) and before it is asked (D20):
// `{model}` is the model, `{promptLength}` the prompt's length in code
// points, and `{maxTokens}` the tokens asked for, each number in decimal
// digits. `temperature` is the temperature the caller asked for, which is not
// sent.
func WorkerMessagesLoggedAnthropicAskedStructuredFieldsMaxTokens(maxTokens string) string {
	return maxTokens
}

// WorkerMessagesLoggedAnthropicAnsweredFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/9/fields/model. An
// Anthropic engine's generation of text answered, whether asked with `stream`
// or not: `{model}` is the model, `{textLength}` the text's length in code
// points, in decimal digits, and `{stopReason}` its `stop_reason`.
// `requestId` is the answer's `request-id` header, or null where it has none.
func WorkerMessagesLoggedAnthropicAnsweredFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedAnthropicAnsweredFieldsTextLength fills
// protocol/specs/src/worker/messages.json, /logged/9/fields/textLength. An
// Anthropic engine's generation of text answered, whether asked with `stream`
// or not: `{model}` is the model, `{textLength}` the text's length in code
// points, in decimal digits, and `{stopReason}` its `stop_reason`.
// `requestId` is the answer's `request-id` header, or null where it has none.
func WorkerMessagesLoggedAnthropicAnsweredFieldsTextLength(textLength string) string {
	return textLength
}

// WorkerMessagesLoggedAnthropicAnsweredFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/9/fields/stopReason. An
// Anthropic engine's generation of text answered, whether asked with `stream`
// or not: `{model}` is the model, `{textLength}` the text's length in code
// points, in decimal digits, and `{stopReason}` its `stop_reason`.
// `requestId` is the answer's `request-id` header, or null where it has none.
func WorkerMessagesLoggedAnthropicAnsweredFieldsStopReason(stopReason string) string {
	return stopReason
}

// WorkerMessagesLoggedAnthropicAnsweredStructuredFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/10/fields/model. An
// Anthropic engine's generation of an array of objects answered with one:
// `{model}` is the model, `{items}` how many objects it holds, in decimal
// digits, and `{stopReason}` its `stop_reason`. `requestId` is the answer's
// `request-id` header, or null where it has none.
func WorkerMessagesLoggedAnthropicAnsweredStructuredFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedAnthropicAnsweredStructuredFieldsItems fills
// protocol/specs/src/worker/messages.json, /logged/10/fields/items. An
// Anthropic engine's generation of an array of objects answered with one:
// `{model}` is the model, `{items}` how many objects it holds, in decimal
// digits, and `{stopReason}` its `stop_reason`. `requestId` is the answer's
// `request-id` header, or null where it has none.
func WorkerMessagesLoggedAnthropicAnsweredStructuredFieldsItems(items string) string {
	return items
}

// WorkerMessagesLoggedAnthropicAnsweredStructuredFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/10/fields/stopReason. An
// Anthropic engine's generation of an array of objects answered with one:
// `{model}` is the model, `{items}` how many objects it holds, in decimal
// digits, and `{stopReason}` its `stop_reason`. `requestId` is the answer's
// `request-id` header, or null where it has none.
func WorkerMessagesLoggedAnthropicAnsweredStructuredFieldsStopReason(stopReason string) string {
	return stopReason
}

// WorkerMessagesLoggedAnthropicEmptyFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/11/fields/model. An
// Anthropic engine's answer with no text block, or an empty one (`details`'
// `empty`): `{model}` is the model, and `{stopReason}` its `stop_reason`.
// `contentTypes` is the `type` of each block of its `content`, in order.
func WorkerMessagesLoggedAnthropicEmptyFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedAnthropicEmptyFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/11/fields/stopReason. An
// Anthropic engine's answer with no text block, or an empty one (`details`'
// `empty`): `{model}` is the model, and `{stopReason}` its `stop_reason`.
// `contentTypes` is the `type` of each block of its `content`, in order.
func WorkerMessagesLoggedAnthropicEmptyFieldsStopReason(stopReason string) string {
	return stopReason
}

// WorkerMessagesLoggedWithheldFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/12/fields/model. An answer
// the provider withheld (`withheld`): `{model}` is the model. `category` is
// its `stop_details.category`, or null where it states none.
func WorkerMessagesLoggedWithheldFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedWithheldFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/12/fields/stopReason. An
// answer the provider withheld (`withheld`): `{model}` is the model.
// `category` is its `stop_details.category`, or null where it states none.
func WorkerMessagesLoggedWithheldFieldsStopReason() string {
	return "refusal"
}

// WorkerMessagesLoggedUnreadableFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/13/fields/model. An answer
// an Ollama or an Anthropic engine was asked for as an array of objects that
// cannot be read as one (`unreadable`): `{model}` is the model,
// `{textLength}` the length of its text in code points, in decimal digits,
// and `{stopReason}` why the model stopped, as `unreadable` says it. `reason`
// is the failure's words.
func WorkerMessagesLoggedUnreadableFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedUnreadableFieldsTextLength fills
// protocol/specs/src/worker/messages.json, /logged/13/fields/textLength. An
// answer an Ollama or an Anthropic engine was asked for as an array of
// objects that cannot be read as one (`unreadable`): `{model}` is the model,
// `{textLength}` the length of its text in code points, in decimal digits,
// and `{stopReason}` why the model stopped, as `unreadable` says it. `reason`
// is the failure's words.
func WorkerMessagesLoggedUnreadableFieldsTextLength(textLength string) string {
	return textLength
}

// WorkerMessagesLoggedUnreadableFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/13/fields/stopReason. An
// answer an Ollama or an Anthropic engine was asked for as an array of
// objects that cannot be read as one (`unreadable`): `{model}` is the model,
// `{textLength}` the length of its text in code points, in decimal digits,
// and `{stopReason}` why the model stopped, as `unreadable` says it. `reason`
// is the failure's words.
func WorkerMessagesLoggedUnreadableFieldsStopReason(stopReason string) string {
	return stopReason
}

// WorkerMessagesLoggedLimitsUnlearnedFieldsEngine fills
// protocol/specs/src/worker/messages.json, /logged/14/fields/engine. An
// engine left out of a limits answer because its limits could not be learned
// (WORKER-SERVICE.md M3, LIBRARIAN.md § Limits): `{provider}` is its provider
// and `{model}` its model. `reason` is the failure's words.
func WorkerMessagesLoggedLimitsUnlearnedFieldsEngine(provider string, model string) string {
	return provider + " " + model
}

// WorkerMessagesLoggedLimitsLateFieldsEngine fills
// protocol/specs/src/worker/messages.json, /logged/15/fields/engine. An
// engine left out of a limits answer because its limits were not learned
// within 1.5 seconds (WORKER-SERVICE.md M4, LIBRARIAN.md § Limits):
// `{provider}` is its provider and `{model}` its model.
func WorkerMessagesLoggedLimitsLateFieldsEngine(provider string, model string) string {
	return provider + " " + model
}

// WorkerMessagesLoggedLimitsUnsentFieldsOperation fills
// protocol/specs/src/worker/messages.json, /logged/16/fields/operation. A
// limits answer the bus did not take, after which the service goes on
// answering: `{operation}` is the request's channel, `job:limits-requested`,
// `match:limits-requested` or `gather:limits-requested`. `error` is the
// failure's words.
func WorkerMessagesLoggedLimitsUnsentFieldsOperation(operation string) string {
	return operation
}

// WorkerMessagesLoggedPdfRepairedFieldsAttempt fills
// protocol/specs/src/worker/messages.json, /logged/17/fields/attempt. A PDF's
// source the compiler refused, handed back to the model (Y12): `{attempt}` is
// which repair it is, `1` or `2`. `error` is what the compiler said, or its
// first 500 code points.
func WorkerMessagesLoggedPdfRepairedFieldsAttempt(attempt string) string {
	return attempt
}

// WorkerMessagesLoggedCitationsUnmarkedFieldsCitations fills
// protocol/specs/src/worker/messages.json, /logged/18/fields/citations. A PDF
// whose source compiles, and does not with each claim's end marked, so that
// it is uploaded without its citations (Y13): `{citations}` is how many there
// were, in decimal digits. `error` is what the compiler said, or its first
// 500 code points.
func WorkerMessagesLoggedCitationsUnmarkedFieldsCitations(citations string) string {
	return citations
}

// WorkerMessagesLoggedCitationUnlandedFieldsCitedResourceId fills
// protocol/specs/src/worker/messages.json, /logged/19/fields/citedResourceId.
// A citation of a PDF the compiler gives no point for (Y13):
// `{citedResourceId}` is the resource it cites. `exactPreview` is its claim,
// or the claim's first 80 code points.
func WorkerMessagesLoggedCitationUnlandedFieldsCitedResourceId(citedResourceId string) string {
	return citedResourceId
}

// WorkerMessagesLoggedPdfTextAbsentFieldsJobId fills
// protocol/specs/src/worker/messages.json, /logged/20/fields/jobId. A PDF the
// job made whose text is not to be had, so that none of its citations is made
// (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and
// `{citations}` how many there were, in decimal digits. `reason` says why:
// the answer's `declined`, or its `kind` where it states none, or the
// failure's words where the asking failed.
func WorkerMessagesLoggedPdfTextAbsentFieldsJobId(jobId string) string {
	return jobId
}

// WorkerMessagesLoggedPdfTextAbsentFieldsResourceId fills
// protocol/specs/src/worker/messages.json, /logged/20/fields/resourceId. A
// PDF the job made whose text is not to be had, so that none of its citations
// is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and
// `{citations}` how many there were, in decimal digits. `reason` says why:
// the answer's `declined`, or its `kind` where it states none, or the
// failure's words where the asking failed.
func WorkerMessagesLoggedPdfTextAbsentFieldsResourceId(resourceId string) string {
	return resourceId
}

// WorkerMessagesLoggedPdfTextAbsentFieldsCitations fills
// protocol/specs/src/worker/messages.json, /logged/20/fields/citations. A PDF
// the job made whose text is not to be had, so that none of its citations is
// made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and
// `{citations}` how many there were, in decimal digits. `reason` says why:
// the answer's `declined`, or its `kind` where it states none, or the
// failure's words where the asking failed.
func WorkerMessagesLoggedPdfTextAbsentFieldsCitations(citations string) string {
	return citations
}

// WorkerMessagesLoggedCitationUnfoundFieldsJobId fills
// protocol/specs/src/worker/messages.json, /logged/21/fields/jobId. A
// citation whose claim is not in the PDF's text where the compiler says it
// ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource,
// `{citedResourceId}` the resource it cites, and `{landedPage}` the page the
// compiler says, in decimal digits. `exactPreview` is the claim, or its first
// 80 code points.
func WorkerMessagesLoggedCitationUnfoundFieldsJobId(jobId string) string {
	return jobId
}

// WorkerMessagesLoggedCitationUnfoundFieldsResourceId fills
// protocol/specs/src/worker/messages.json, /logged/21/fields/resourceId. A
// citation whose claim is not in the PDF's text where the compiler says it
// ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource,
// `{citedResourceId}` the resource it cites, and `{landedPage}` the page the
// compiler says, in decimal digits. `exactPreview` is the claim, or its first
// 80 code points.
func WorkerMessagesLoggedCitationUnfoundFieldsResourceId(resourceId string) string {
	return resourceId
}

// WorkerMessagesLoggedCitationUnfoundFieldsCitedResourceId fills
// protocol/specs/src/worker/messages.json, /logged/21/fields/citedResourceId.
// A citation whose claim is not in the PDF's text where the compiler says it
// ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource,
// `{citedResourceId}` the resource it cites, and `{landedPage}` the page the
// compiler says, in decimal digits. `exactPreview` is the claim, or its first
// 80 code points.
func WorkerMessagesLoggedCitationUnfoundFieldsCitedResourceId(citedResourceId string) string {
	return citedResourceId
}

// WorkerMessagesLoggedCitationUnfoundFieldsLandedPage fills
// protocol/specs/src/worker/messages.json, /logged/21/fields/landedPage. A
// citation whose claim is not in the PDF's text where the compiler says it
// ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource,
// `{citedResourceId}` the resource it cites, and `{landedPage}` the page the
// compiler says, in decimal digits. `exactPreview` is the claim, or its first
// 80 code points.
func WorkerMessagesLoggedCitationUnfoundFieldsLandedPage(landedPage string) string {
	return landedPage
}
