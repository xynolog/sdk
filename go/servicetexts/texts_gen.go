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
// as it was given, and `{members}` is one line of `members` for each way it
// is not, each on a line of its own.
func ServiceEnvironmentBootRefusalsRefusalsInvalid(path string, service string, schema string, members string) string {
	return path + " is not a " + service + " configuration document (" + schema + "):\n" + members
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

// ServiceEnvironmentBootRefusalsMembersMissing fills
// protocol/specs/src/service-environment/boot-refusals.json, /members/0/line.
// An object without a member its schema requires: `{pointer}` is the object's
// JSON pointer, `/` for the document itself, and `{member}` the member.
func ServiceEnvironmentBootRefusalsMembersMissing(pointer string, member string) string {
	return "  " + pointer + " is missing " + member
}

// ServiceEnvironmentBootRefusalsMembersUndeclared fills
// protocol/specs/src/service-environment/boot-refusals.json, /members/1/line.
// An object with members its schema does not declare: `{pointer}` is the
// object's JSON pointer, `/` for the document itself, and `{members}` the
// members, joined by `, `.
func ServiceEnvironmentBootRefusalsMembersUndeclared(pointer string, members string) string {
	return "  " + pointer + " does not declare " + members
}

// ServiceEnvironmentBootRefusalsMembersOther fills
// protocol/specs/src/service-environment/boot-refusals.json, /members/2/line.
// Any other way a member is not its schema's: `{pointer}` is the member's
// JSON pointer, and `{why}` the validator's words, which vary and never carry
// the member's value.
func ServiceEnvironmentBootRefusalsMembersOther(pointer string, why string) string {
	return "  " + pointer + " " + why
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

// WorkerMessagesBootInvalid fills protocol/specs/src/worker/messages.json,
// /boot/3/refusal. The document is not a WorkerConfig: `{path}` is the path
// as it was given, and `{reasons}` one line of `reasons`, for the first way
// it is not.
func WorkerMessagesBootInvalid(path string, reasons string) string {
	return path + " is not a worker configuration document (WorkerConfig):\n" + reasons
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

// WorkerMessagesBootDomainTwice fills
// protocol/specs/src/worker/messages.json, /boot/8/refusal. Two of
// `knowledgeBases` name one `domain`: `{later}` is the index of the later,
// and `{earlier}` of the earlier, each in decimal digits.
func WorkerMessagesBootDomainTwice(later string, earlier string) string {
	return "knowledgeBases[" + later + "].domain is the domain of knowledgeBases[" + earlier + "]: a worker serves a knowledge base once"
}

// WorkerMessagesBootNoneAdmits fills protocol/specs/src/worker/messages.json,
// /boot/9/refusal. Every knowledge base refused the service before any was
// confirmed.
func WorkerMessagesBootNoneAdmits() string {
	return "No knowledge base admits this worker: each of its knowledgeBases refused it"
}

// WorkerMessagesBootCannotListen fills
// protocol/specs/src/worker/messages.json, /boot/10/refusal. The service
// cannot listen on its `port`: `{port}` is the port, in decimal digits, and
// `{why}` the system's reason, which varies.
func WorkerMessagesBootCannotListen(port string, why string) string {
	return "Cannot listen on port " + port + ": " + why
}

// WorkerMessagesReasonsMissing fills protocol/specs/src/worker/messages.json,
// /reasons/0/line. An object without a member its schema requires: `{member}`
// is the member's name.
func WorkerMessagesReasonsMissing(member string) string {
	return "  Missing required property: " + member
}

// WorkerMessagesReasonsOther fills protocol/specs/src/worker/messages.json,
// /reasons/1/line. Any other way the document is not its schema's: `{member}`
// is the names on the way from the document to the member, joined by `.`,
// with no index of an array.
func WorkerMessagesReasonsOther(member string) string {
	return "  " + member + ": is not what the schema states"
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
// engine's request refused: `{said}` is what its client says of the refusal,
// which varies, and carries the refusal's status and the words of its body's
// `error.message`.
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
// /errors/10/error. An answer the provider withheld: `{why}` is `
// ({category})` where it states a category and `: {explanation}` where it
// states an explanation, in that order, each left out where it states none.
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

// WorkerMessagesErrorsUnsupportedOutput fills
// protocol/specs/src/worker/messages.json, /errors/15/error. A yield job for
// a media type the worker does not generate: `{mediaType}` is the job's
// `outputMediaType`, and `{generatable}` each media type
// definitions/tables/media_types/registry.ml says is generatable, in its
// order, joined by ` or `.
func WorkerMessagesErrorsUnsupportedOutput(mediaType string, generatable string) string {
	return "Unsupported outputMediaType for generation: " + mediaType + ". Generation produces " + generatable + "."
}

// WorkerMessagesErrorsOverWindow fills
// protocol/specs/src/worker/messages.json, /errors/16/error. A yield job
// whose prompt and length are together over its model's window:
// `{promptTokens}` is the tokens of the prompt, `{maxTokens}` the job's
// `maxTokens`, `{model}` the model, and `{contextTokens}` its window, each
// number in decimal digits.
func WorkerMessagesErrorsOverWindow(promptTokens string, maxTokens string, model string, contextTokens string) string {
	return "The prompt (~" + promptTokens + " tokens) and the " + maxTokens + " tokens asked for are together over the context window of '" + model + "' (" + contextTokens + " tokens)"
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
