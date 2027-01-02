// Generated from the services' tables of protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/service_texts/typescript.ml)

/**
 * Each kind of derived file, by its name. One kind of file the Archivist makes
 * of the record and can make again, as definitions/tables/archivist/derived.ml
 * lists them. Each is JSON indented by two spaces. Its whole path from the
 * state directory, `/`-separated. What fills each part in braces is in the
 * table's `holes`.
 *
 * protocol/specs/src/archivist/derived.json, /files/view/path.
 */
export function archivistDerivedFilesViewPath(placeholders: {
  readonly shard: string;
  readonly resourceId: string;
}): string {
  return `resources/${placeholders.shard}/${placeholders.resourceId}.json`;
}

/**
 * Each kind of derived file, by its name. One kind of file the Archivist makes
 * of the record and can make again, as definitions/tables/archivist/derived.ml
 * lists them. Each is JSON indented by two spaces. Its whole path from the
 * state directory, `/`-separated. What fills each part in braces is in the
 * table's `holes`.
 *
 * protocol/specs/src/archivist/derived.json, /files/storageUri/path.
 */
export function archivistDerivedFilesStorageUriPath(placeholders: {
  readonly shard: string;
  readonly uriHash: string;
}): string {
  return `projections/storage-uri/${placeholders.shard}/${placeholders.uriHash}.json`;
}

/**
 * Every kind of file in the folder, by its name. A file there that is of none
 * of them is no part of a knowledge base. One kind of file in a knowledge
 * base's folder, as `files` in definitions/tables/archivist/layout.ml lists
 * them: where a file of the kind is, what it holds, who writes it, and whether
 * it may change. Its whole path from the root of the working tree,
 * `/`-separated. What fills each part in braces is in the table's `holes`.
 *
 * protocol/specs/src/archivist/layout.json, /files/inference/path.
 */
export function archivistLayoutFilesInferencePath(placeholders: {
  readonly inferenceName: string;
}): string {
  return `.xyno/stack/inference/${placeholders.inferenceName}.yaml`;
}

/**
 * Every kind of file in the folder, by its name. A file there that is of none
 * of them is no part of a knowledge base. One kind of file in a knowledge
 * base's folder, as `files` in definitions/tables/archivist/layout.ml lists
 * them: where a file of the kind is, what it holds, who writes it, and whether
 * it may change. Its whole path from the root of the working tree,
 * `/`-separated. What fills each part in braces is in the table's `holes`.
 *
 * protocol/specs/src/archivist/layout.json, /files/resourceEvents/path.
 */
export function archivistLayoutFilesResourceEventsPath(placeholders: {
  readonly shard: string;
  readonly resourceId: string;
  readonly eventFile: string;
}): string {
  return `.xyno/resources/${placeholders.shard}/${placeholders.resourceId}/${placeholders.eventFile}`;
}

/**
 * Every kind of file in the folder, by its name. A file there that is of none
 * of them is no part of a knowledge base. One kind of file in a knowledge
 * base's folder, as `files` in definitions/tables/archivist/layout.ml lists
 * them: where a file of the kind is, what it holds, who writes it, and whether
 * it may change. Its whole path from the root of the working tree,
 * `/`-separated. What fills each part in braces is in the table's `holes`.
 *
 * protocol/specs/src/archivist/layout.json, /files/vocabularyEvents/path.
 */
export function archivistLayoutFilesVocabularyEventsPath(placeholders: {
  readonly eventFile: string;
}): string {
  return `.xyno/vocabulary/${placeholders.eventFile}`;
}

/**
 * Every kind of file in the folder, by its name. A file there that is of none
 * of them is no part of a knowledge base. One kind of file in a knowledge
 * base's folder, as `files` in definitions/tables/archivist/layout.ml lists
 * them: where a file of the kind is, what it holds, who writes it, and whether
 * it may change. Its whole path from the root of the working tree,
 * `/`-separated. What fills each part in braces is in the table's `holes`.
 *
 * protocol/specs/src/archivist/layout.json, /files/principalEvents/path.
 */
export function archivistLayoutFilesPrincipalEventsPath(placeholders: {
  readonly shard: string;
  readonly didHash: string;
  readonly eventFile: string;
}): string {
  return `.xyno/principals/${placeholders.shard}/${placeholders.didHash}/${placeholders.eventFile}`;
}

/**
 * Every kind of file in the folder, by its name. A file there that is of none
 * of them is no part of a knowledge base. One kind of file in a knowledge
 * base's folder, as `files` in definitions/tables/archivist/layout.ml lists
 * them: where a file of the kind is, what it holds, who writes it, and whether
 * it may change. Its whole path from the root of the working tree,
 * `/`-separated. What fills each part in braces is in the table's `holes`.
 *
 * protocol/specs/src/archivist/layout.json, /files/conversationEvents/path.
 */
export function archivistLayoutFilesConversationEventsPath(placeholders: {
  readonly shard: string;
  readonly conversationId: string;
  readonly eventFile: string;
}): string {
  return `.xyno/conversations/${placeholders.shard}/${placeholders.conversationId}/${placeholders.eventFile}`;
}

/**
 * Every kind of file in the folder, by its name. A file there that is of none
 * of them is no part of a knowledge base. One kind of file in a knowledge
 * base's folder, as `files` in definitions/tables/archivist/layout.ml lists
 * them: where a file of the kind is, what it holds, who writes it, and whether
 * it may change. Its whole path from the root of the working tree,
 * `/`-separated. What fills each part in braces is in the table's `holes`.
 *
 * protocol/specs/src/archivist/layout.json, /files/message/path.
 */
export function archivistLayoutFilesMessagePath(placeholders: {
  readonly shard: string;
  readonly conversationId: string;
  readonly resourceId: string;
}): string {
  return `.xyno/conversations/${placeholders.shard}/${placeholders.conversationId}/${placeholders.resourceId}`;
}

/**
 * Every kind of file in the folder, by its name. A file there that is of none
 * of them is no part of a knowledge base. One kind of file in a knowledge
 * base's folder, as `files` in definitions/tables/archivist/layout.ml lists
 * them: where a file of the kind is, what it holds, who writes it, and whether
 * it may change. Its whole path from the root of the working tree,
 * `/`-separated. What fills each part in braces is in the table's `holes`.
 *
 * protocol/specs/src/archivist/layout.json, /files/givenText/path.
 */
export function archivistLayoutFilesGivenTextPath(placeholders: {
  readonly contentChecksum: string;
}): string {
  return `.xyno/conversations/given/${placeholders.contentChecksum}`;
}

/**
 * Every kind of file in the folder, by its name. A file there that is of none
 * of them is no part of a knowledge base. One kind of file in a knowledge
 * base's folder, as `files` in definitions/tables/archivist/layout.ml lists
 * them: where a file of the kind is, what it holds, who writes it, and whether
 * it may change. Its whole path from the root of the working tree,
 * `/`-separated. What fills each part in braces is in the table's `holes`.
 *
 * protocol/specs/src/archivist/layout.json, /files/anchoredText/path.
 */
export function archivistLayoutFilesAnchoredTextPath(placeholders: {
  readonly shard: string;
  readonly resourceId: string;
  readonly contentChecksum: string;
}): string {
  return `.xyno/resources/${placeholders.shard}/${placeholders.resourceId}/${placeholders.contentChecksum}.json`;
}

/**
 * Each kind of stream the record has, as definitions/tables/bus/registry.ml
 * says which kind an event is in: what a stream of it is called, and its
 * directory. A resource's stream. The stream's name: what follows the knowledge
 * base's DID and a `/` in a link to what it is of.
 *
 * protocol/specs/src/archivist/layout.json, /streams/resource/name.
 */
export function archivistLayoutStreamsResourceName(placeholders: {
  readonly resourceId: string;
}): string {
  return `resources/${placeholders.resourceId}`;
}

/**
 * Each kind of stream the record has, as definitions/tables/bus/registry.ml
 * says which kind an event is in: what a stream of it is called, and its
 * directory. A resource's stream. Its directory, from the root of the working
 * tree.
 *
 * protocol/specs/src/archivist/layout.json, /streams/resource/directory.
 */
export function archivistLayoutStreamsResourceDirectory(placeholders: {
  readonly shard: string;
  readonly resourceId: string;
}): string {
  return `.xyno/resources/${placeholders.shard}/${placeholders.resourceId}`;
}

/**
 * Each kind of stream the record has, as definitions/tables/bus/registry.ml
 * says which kind an event is in: what a stream of it is called, and its
 * directory. A person's stream, or an agent's. The stream's name, as a
 * resource's is.
 *
 * protocol/specs/src/archivist/layout.json, /streams/principal/name.
 */
export function archivistLayoutStreamsPrincipalName(placeholders: {
  readonly principalDid: string;
}): string {
  return `principals/${placeholders.principalDid}`;
}

/**
 * Each kind of stream the record has, as definitions/tables/bus/registry.ml
 * says which kind an event is in: what a stream of it is called, and its
 * directory. A person's stream, or an agent's. Its directory, from the root of
 * the working tree.
 *
 * protocol/specs/src/archivist/layout.json, /streams/principal/directory.
 */
export function archivistLayoutStreamsPrincipalDirectory(placeholders: {
  readonly shard: string;
  readonly didHash: string;
}): string {
  return `.xyno/principals/${placeholders.shard}/${placeholders.didHash}`;
}

/**
 * Each kind of stream the record has, as definitions/tables/bus/registry.ml
 * says which kind an event is in: what a stream of it is called, and its
 * directory. A conversation's stream. Its directory also holds the files of the
 * conversation's messages, each named by its resource's id, which is no event
 * file's name. The stream's name, as a resource's is.
 *
 * protocol/specs/src/archivist/layout.json, /streams/conversation/name.
 */
export function archivistLayoutStreamsConversationName(placeholders: {
  readonly conversationId: string;
}): string {
  return `conversations/${placeholders.conversationId}`;
}

/**
 * Each kind of stream the record has, as definitions/tables/bus/registry.ml
 * says which kind an event is in: what a stream of it is called, and its
 * directory. A conversation's stream. Its directory also holds the files of the
 * conversation's messages, each named by its resource's id, which is no event
 * file's name. Its directory, from the root of the working tree.
 *
 * protocol/specs/src/archivist/layout.json, /streams/conversation/directory.
 */
export function archivistLayoutStreamsConversationDirectory(placeholders: {
  readonly shard: string;
  readonly conversationId: string;
}): string {
  return `.xyno/conversations/${placeholders.shard}/${placeholders.conversationId}`;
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
 * The working tree commits no project file, so it declares no `site.domain`
 * (step 3).
 *
 * protocol/specs/src/archivist/messages.json, /boot/0/refusal.
 */
export function archivistMessagesBootNoProjectFile(): string {
  return 'The knowledge base commits no .xyno/config.yaml, so declares no site.domain: it is the identity this knowledge base acts under, and the audience it accepts tokens for';
}

/**
 * The tree holds an event file, one named as `eventFile` in
 * definitions/tables/archivist/layout.ml says, somewhere in the knowledge
 * base's folder where no stream is (step 3): `{root}` is the document's `root`,
 * and `{file}` the file's path from it, `/`-separated. Of several, any one is
 * named.
 *
 * protocol/specs/src/archivist/messages.json, /boot/1/refusal.
 */
export function archivistMessagesBootMisplacedEvents(placeholders: {
  readonly root: string;
  readonly file: string;
}): string {
  return `The knowledge base at ${placeholders.root} holds events where no log is kept, in ${placeholders.file}. Nothing was changed. Move that log to its place, or delete it, and start again.`;
}

/**
 * The project file says `git.sync` is true, and git cannot be run in the root
 * or says it is not inside a work tree (step 6): `{root}` is the document's
 * `root`, and `{why}` git's or the system's reason, which varies.
 *
 * protocol/specs/src/archivist/messages.json, /boot/2/refusal.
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
 * protocol/specs/src/archivist/messages.json, /boot/3/refusal.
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
 * protocol/specs/src/archivist/messages.json, /boot/4/refusal.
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
 * Any other reply that cannot be sent, once the transport gives up, but a
 * `mark:commit-ok`, which is logged and not answered (ARCHIVIST.md § Commands):
 * `{why}` is why, which varies.
 *
 * protocol/specs/src/archivist/messages.json, /unsent/1/message.
 */
export function archivistMessagesUnsentNotSent(placeholders: {
  readonly why: string;
}): string {
  return `The answer could not be sent: ${placeholders.why}`;
}

/**
 * A command that has one of `jobId` and `attempt` and not the other.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/0/message.
 */
export function archivistMessagesRefusalsJobHalfCited(placeholders: {
  readonly channel: string;
}): string {
  return `${placeholders.channel} refused: a write for a job names both \`jobId\` and \`attempt\``;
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
 * A command citing a job that its sender was not the last to take: `{jobId}` is
 * the cited job, `{holder}` the `holder` of its last `job:assigned`, and
 * `{writer}` the command's sender.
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
 * A command citing an attempt of its sender's that is not the job's last, or is
 * over: `{attempt}` is the attempt, and `{jobId}` the cited job.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/3/message.
 */
export function archivistMessagesRefusalsAttemptNotOpen(placeholders: {
  readonly channel: string;
  readonly attempt: string;
  readonly jobId: string;
}): string {
  return `${placeholders.channel} refused: attempt ${placeholders.attempt} of job ${placeholders.jobId} is not open`;
}

/**
 * A command that writes what the cited job is not for (ARCHIVIST.md § What a
 * job is for): `{jobId}` is the cited job, and `{resourceId}` the resource the
 * command writes on, or, for `yield:create`, names in `generatedFrom`.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/4/message.
 */
export function archivistMessagesRefusalsJobNotForThis(placeholders: {
  readonly channel: string;
  readonly jobId: string;
  readonly resourceId: string;
}): string {
  return `${placeholders.channel} refused: job ${placeholders.jobId} does not ask for this of ${placeholders.resourceId}`;
}

/**
 * A command citing a job that has made its resource, and that would record
 * another than the one there: `{jobId}` is the cited job, and `{resourceId}`
 * the resource it made.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/5/message.
 */
export function archivistMessagesRefusalsJobMadeAnother(placeholders: {
  readonly channel: string;
  readonly jobId: string;
  readonly resourceId: string;
}): string {
  return `${placeholders.channel} refused: job ${placeholders.jobId} has made ${placeholders.resourceId}, from other fields or other content`;
}

/**
 * An annotation whose target is not the resource the command names: `{source}`
 * is the target's, and `{resourceId}` the command's.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/6/message.
 */
export function archivistMessagesRefusalsAnnotationElsewhere(placeholders: {
  readonly channel: string;
  readonly source: string;
  readonly resourceId: string;
}): string {
  return `${placeholders.channel} refused: an annotation is recorded on the resource it targets, ${placeholders.source}, and not on ${placeholders.resourceId}`;
}

/**
 * A `yield:create` that cites a job and names no `generatedFrom.resourceId`.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/7/message.
 */
export function archivistMessagesRefusalsSourcelessCreate(): string {
  return 'yield:create refused: a create citing a job must name the source resource its job was assigned on (generatedFrom.resourceId)';
}

/**
 * An annotation that arrives with a member the knowledge base sets: `{member}`
 * is the first it has of `creator`, `generator`, `wasAttributedTo`,
 * `instrument`, in that order, and `{annotationId}` is its `id`. What it was
 * made with is said beside it, in the command's own `instrument`.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/8/message.
 */
export function archivistMessagesRefusalsAnnotationWithProvenance(placeholders: {
  readonly channel: string;
  readonly member: string;
  readonly annotationId: string;
}): string {
  return `${placeholders.channel} refused: \`${placeholders.member}\` on annotation ${placeholders.annotationId} is set by the knowledge base, never sent on an annotation`;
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
 * New content at a place the resource's display is not at, or for a resource
 * the record holds no display of: `{uri}` is the URI.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/10/message.
 */
export function archivistMessagesRefusalsUpdateNotTheDisplay(placeholders: {
  readonly uri: string;
}): string {
  return `The resource's display is not at this storage URI: ${placeholders.uri}`;
}

/**
 * A storage URI that does not begin `file://`: `{uri}` is the URI.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/11/message.
 */
export function archivistMessagesRefusalsStorageUriScheme(placeholders: {
  readonly uri: string;
}): string {
  return `Invalid storage URI (must start with file://): ${placeholders.uri}`;
}

/**
 * A storage URI that begins `file://` and either names the working tree's root
 * or has a `..` part: `{uri}` is the URI.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/12/message.
 */
export function archivistMessagesRefusalsStorageUriOutside(placeholders: {
  readonly uri: string;
}): string {
  return `Invalid storage URI (must name a file inside the working tree): ${placeholders.uri}`;
}

/**
 * A storage URI that is neither `storage-uri-scheme`'s nor
 * `storage-uri-outside`'s and has a part that begins `.`, what prints nothing
 * passed over, and is not `.` alone: the event log, the project file and git's
 * own files are in such places. `{uri}` is the URI.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/13/message.
 */
export function archivistMessagesRefusalsStorageUriHidden(placeholders: {
  readonly uri: string;
}): string {
  return `Invalid storage URI (must not name a hidden file or directory): ${placeholders.uri}`;
}

/**
 * A new resource at a place a resource holds, by whatever name of the place,
 * though that resource be archived or its file be gone: `{uri}` is the URI the
 * command names.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/14/message.
 */
export function archivistMessagesRefusalsStorageUriTaken(placeholders: {
  readonly uri: string;
}): string {
  return `Another resource is at this storage URI: ${placeholders.uri}`;
}

/**
 * Content registered whose file is not the checksum expected: `{uri}` is the
 * URI, `{expected}` the first 8 characters of the checksum expected, and
 * `{actual}` the first 8 of the file's.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/15/message.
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
 * Types to add that are not in the vocabulary: `{types}` is each that is not,
 * in the order the command names them, joined by `, `.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/16/message.
 */
export function archivistMessagesRefusalsEntityTypeNotRegistered(placeholders: {
  readonly types: string;
}): string {
  return `Entity type not registered: ${placeholders.types}`;
}

/**
 * A resource with no events; for `mark:create-request`, also one whose view
 * holds no display, so names no media type to annotate; and for `yield:create`,
 * one whose annotation `generatedFrom` names, which the new resource would be
 * linked from.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/17/message.
 */
export function archivistMessagesRefusalsResourceNotFound(): string {
  return 'Resource not found';
}

/**
 * An annotation asked for on a resource the Archivist holds no view of:
 * `{resourceId}` is the resource's id.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/18/message.
 */
export function archivistMessagesRefusalsAnnotatedResourceNotFound(placeholders: {
  readonly resourceId: string;
}): string {
  return `Resource ${placeholders.resourceId} not found in view storage`;
}

/**
 * An annotation the resource's view does not hold.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/19/message.
 */
export function archivistMessagesRefusalsAnnotationNotFound(): string {
  return 'Annotation not found';
}

/**
 * A path outside the working tree.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/20/message.
 */
export function archivistMessagesRefusalsPathEscapes(): string {
  return 'path escapes project root';
}

/**
 * A path of the working tree that is not there.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/21/message.
 */
export function archivistMessagesRefusalsPathNotFound(): string {
  return 'path not found';
}

/**
 * A token asked for a resource with no view.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/22/message.
 */
export function archivistMessagesRefusalsCloneSourceNotFound(): string {
  return 'Resource not found';
}

/**
 * A token asked for a resource whose content is not in the working tree.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/23/message.
 */
export function archivistMessagesRefusalsCloneContentNotFound(): string {
  return 'Resource content not found';
}

/**
 * A token the Archivist did not issue, or has forgotten or spent.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/24/message.
 */
export function archivistMessagesRefusalsInvalidToken(): string {
  return 'Invalid or expired token';
}

/**
 * A token issued more than fifteen minutes before.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/25/message.
 */
export function archivistMessagesRefusalsTokenExpired(): string {
  return 'Token expired';
}

/**
 * A token whose resource is no longer held.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/26/message.
 */
export function archivistMessagesRefusalsTokenSourceNotFound(): string {
  return 'Source resource not found';
}

/**
 * A conversation that has no turn: only a turn begins one.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/27/message.
 */
export function archivistMessagesRefusalsConversationNotFound(): string {
  return 'Conversation not found';
}

/**
 * A run the conversation does not have: `{runId}` is the run.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/28/message.
 */
export function archivistMessagesRefusalsRunNotFound(placeholders: {
  readonly runId: string;
}): string {
  return `Run ${placeholders.runId} is not in the conversation`;
}

/**
 * A turn to come after, to answer or to show from that the conversation does
 * not have: `{turnId}` is the turn. A conversation that has no turn yet has
 * none to come after.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/29/message.
 */
export function archivistMessagesRefusalsTurnNotFound(placeholders: {
  readonly turnId: string;
}): string {
  return `Turn ${placeholders.turnId} is not in the conversation`;
}

/**
 * A turn whose message is a resource with no view, or with no display.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/30/message.
 */
export function archivistMessagesRefusalsMessageNotFound(): string {
  return 'Resource not found';
}

/**
 * An id the conversation has for something else, or for what another principal
 * sent: `{kind}` is `turn`, `run` or `call`, and `{id}` the id. For
 * `conversation:return-tool` it is a call that has another result. For
 * `conversation:call-tools` it is the first call, in the command's order, whose
 * id its run has, where the command is not the very one recorded; or whose id
 * the command has twice.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/31/message.
 */
export function archivistMessagesRefusalsIdTaken(placeholders: {
  readonly kind: string;
  readonly id: string;
}): string {
  return `Another ${placeholders.kind} is recorded under this id: ${placeholders.id}`;
}

/**
 * A run that is over, by its turn or by its end, and whose ending is not this
 * command: `{runId}` is the run.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/32/message.
 */
export function archivistMessagesRefusalsRunOver(placeholders: {
  readonly runId: string;
}): string {
  return `Run ${placeholders.runId} is over`;
}

/**
 * A turn made by a run that does not come after the turn the run answers, next
 * or further on: `{turnId}` is the turn the run answers, and `{runId}` the run.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/33/message.
 */
export function archivistMessagesRefusalsAnswerElsewhere(placeholders: {
  readonly turnId: string;
  readonly runId: string;
}): string {
  return `The turn does not come after turn ${placeholders.turnId}, which run ${placeholders.runId} answers`;
}

/**
 * A turn to show from that is not the turn the run answers, nor on the way back
 * from it: `{turnId}` is the turn to show from, and `{answersTurnId}` the one
 * the run answers.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/34/message.
 */
export function archivistMessagesRefusalsShownElsewhere(placeholders: {
  readonly turnId: string;
  readonly answersTurnId: string;
}): string {
  return `Turn ${placeholders.turnId} is not on the way back from turn ${placeholders.answersTurnId}`;
}

/**
 * A text the model is given by a resource that is not there, or was made as
 * neither instructions nor tool definitions: `{resourceId}` is the resource.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/35/message.
 */
export function archivistMessagesRefusalsNotAGivenText(placeholders: {
  readonly resourceId: string;
}): string {
  return `Resource ${placeholders.resourceId} holds no text given to a model`;
}

/**
 * A result of a call the run did not make: `{callId}` is the call, and
 * `{runId}` the run.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/36/message.
 */
export function archivistMessagesRefusalsCallNotFound(placeholders: {
  readonly runId: string;
  readonly callId: string;
}): string {
  return `Run ${placeholders.runId} made no call ${placeholders.callId}`;
}

/**
 * New content for a resource made for a conversation: `{resourceId}` is the
 * resource, and `{madeAs}` what it was made as.
 *
 * protocol/specs/src/archivist/messages.json, /refusals/37/message.
 */
export function archivistMessagesRefusalsContentFixed(placeholders: {
  readonly resourceId: string;
  readonly madeAs: string;
}): string {
  return `The content of resource ${placeholders.resourceId} does not change: it was made as ${placeholders.madeAs}`;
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
export function archivistMessagesHttpResourceEventsBadRequest(): string {
  return 'resourceId path segment and integer fromSequence >= 1 are required';
}

/**
 * A read of the stream that failed.
 *
 * protocol/specs/src/archivist/messages.json, /http/2/error.
 */
export function archivistMessagesHttpResourceEventsReadFailed(): string {
  return 'event read failed';
}

/**
 * A `fromSequence` that is not an integer of at least 1 in decimal digits.
 *
 * protocol/specs/src/archivist/messages.json, /http/3/error.
 */
export function archivistMessagesHttpVocabularyEventsBadRequest(): string {
  return 'integer fromSequence >= 1 is required';
}

/**
 * A read of the stream that failed.
 *
 * protocol/specs/src/archivist/messages.json, /http/4/error.
 */
export function archivistMessagesHttpVocabularyEventsReadFailed(): string {
  return 'event read failed';
}

/**
 * A `fromSequence` that is not an integer of at least 1 in decimal digits, or
 * an id that is not one.
 *
 * protocol/specs/src/archivist/messages.json, /http/5/error.
 */
export function archivistMessagesHttpPrincipalEventsBadRequest(): string {
  return 'principalDid path segment and integer fromSequence >= 1 are required';
}

/**
 * A read of the stream that failed.
 *
 * protocol/specs/src/archivist/messages.json, /http/6/error.
 */
export function archivistMessagesHttpPrincipalEventsReadFailed(): string {
  return 'event read failed';
}

/**
 * A `fromSequence` that is not an integer of at least 1 in decimal digits, or
 * an id that is not one.
 *
 * protocol/specs/src/archivist/messages.json, /http/7/error.
 */
export function archivistMessagesHttpConversationEventsBadRequest(): string {
  return 'conversationId path segment and integer fromSequence >= 1 are required';
}

/**
 * A read of the stream that failed.
 *
 * protocol/specs/src/archivist/messages.json, /http/8/error.
 */
export function archivistMessagesHttpConversationEventsReadFailed(): string {
  return 'event read failed';
}

/**
 * A file missing from the working tree.
 *
 * protocol/specs/src/archivist/messages.json, /http/9/error.
 */
export function archivistMessagesHttpContentReadFailed(): string {
  return 'content read failed';
}

/**
 * No view of the resource: `{id}` is the path's id.
 *
 * protocol/specs/src/archivist/messages.json, /http/10/error.
 */
export function archivistMessagesHttpContentNoResource(placeholders: {
  readonly id: string;
}): string {
  return `Resource not found: ${placeholders.id}`;
}

/**
 * A view with no display, or one with no storage URI, and a read whose `Accept`
 * does not name `application/ld+json`: `{id}` is the path's id.
 *
 * protocol/specs/src/archivist/messages.json, /http/11/error.
 */
export function archivistMessagesHttpContentNoRepresentation(placeholders: {
  readonly id: string;
}): string {
  return `Resource representation not found: no storageUri for ${placeholders.id}`;
}

/**
 * A `checksum` that none of the resource's representations has: `{id}` is the
 * path's id, and `{checksum}` the checksum as it was asked.
 *
 * protocol/specs/src/archivist/messages.json, /http/12/error.
 */
export function archivistMessagesHttpContentNoChecksum(placeholders: {
  readonly id: string;
  readonly checksum: string;
}): string {
  return `Resource representation not found: ${placeholders.id} holds none with checksum ${placeholders.checksum}`;
}

/**
 * A read with no `checksum` whose `Accept` allows an anchored text and nothing
 * the resource has, where the text of its display's type is derived and none
 * has been read from its present bytes: `{id}` is the path's id.
 *
 * protocol/specs/src/archivist/messages.json, /http/13/error.
 */
export function archivistMessagesHttpContentTextNotYet(placeholders: {
  readonly id: string;
}): string {
  return `Not acceptable: no anchored text of ${placeholders.id} has been read from its present content`;
}

/**
 * Any other read with no `checksum` whose `Accept` allows nothing the resource
 * has: `{id}` is the path's id.
 *
 * protocol/specs/src/archivist/messages.json, /http/14/error.
 */
export function archivistMessagesHttpContentNoSuchType(placeholders: {
  readonly id: string;
}): string {
  return `Not acceptable: ${placeholders.id} holds no representation of a media type that Accept allows`;
}

/**
 * A `Range` that is answered 416 by contract/TRANSPORT-HTTP.md § A range of a
 * resource's bytes: `{length}` is how many bytes the representation holds.
 *
 * protocol/specs/src/archivist/messages.json, /http/15/error.
 */
export function archivistMessagesHttpContentRangeNotSatisfiable(placeholders: {
  readonly length: string;
}): string {
  return `Range not satisfiable: the representation holds ${placeholders.length} bytes`;
}

/**
 * No view of the resource, or an id that is not one.
 *
 * protocol/specs/src/archivist/messages.json, /http/16/error.
 */
export function archivistMessagesHttpAnnotationsNotFound(): string {
  return 'Resource not found';
}

/**
 * An upload without `Xynolog-Principal`.
 *
 * protocol/specs/src/archivist/messages.json, /http/17/error.
 */
export function archivistMessagesHttpUploadUnattributed(): string {
  return 'Xynolog-Principal is required: the record attributes every resource to someone';
}

/**
 * A body that is not `multipart/form-data`.
 *
 * protocol/specs/src/archivist/messages.json, /http/18/error.
 */
export function archivistMessagesHttpUploadNotMultipart(): string {
  return 'The body is not multipart/form-data';
}

/**
 * A `format`, the display's or a further file's, whose media type is not one
 * Xynolog knows: `{type}` is the media type.
 *
 * protocol/specs/src/archivist/messages.json, /http/19/error.
 */
export function archivistMessagesHttpUploadUnsupportedMedia(placeholders: {
  readonly type: string;
}): string {
  return `Unsupported media type: ${placeholders.type}`;
}

/**
 * An `Idempotency-Key` whose resource was recorded from other fields or other
 * bytes of the display, a copy's key sent with no clone token, or a new
 * resource's sent with one.
 *
 * protocol/specs/src/archivist/messages.json, /http/20/error.
 */
export function archivistMessagesHttpUploadKeyReused(): string {
  return 'This Idempotency-Key names a resource recorded from other fields or other bytes';
}

/**
 * An upload that names an annotation it was made for, on a resource with no
 * events.
 *
 * protocol/specs/src/archivist/messages.json, /http/21/error.
 */
export function archivistMessagesHttpUploadSourceNotFound(): string {
  return 'Resource not found';
}

/**
 * An upload for a job in an attempt that its sender does not hold or that is
 * over: `{refusal}` is the refusal's message, as `refusals` states it of
 * `yield:create` for `unassigned-job`, `not-the-holder` or `attempt-not-open`.
 *
 * protocol/specs/src/archivist/messages.json, /http/22/error.
 */
export function archivistMessagesHttpUploadJobNotHeld(placeholders: {
  readonly refusal: string;
}): string {
  return `${placeholders.refusal}`;
}

/**
 * An upload that cites a job by one of `jobId` and `attempt`, cites one and
 * names no resource it was made from, or is not what the job is for:
 * `{refusal}` is the refusal's message, as `refusals` states it of
 * `yield:create` for `job-half-cited`, `sourceless-create` or
 * `job-not-for-this`.
 *
 * protocol/specs/src/archivist/messages.json, /http/23/error.
 */
export function archivistMessagesHttpUploadJobNotForThis(placeholders: {
  readonly refusal: string;
}): string {
  return `${placeholders.refusal}`;
}

/**
 * An upload for a job that has made its resource, from other fields or other
 * bytes of the display: `{refusal}` is the refusal's message, as `refusals`
 * states it of `yield:create` for `job-made-another`.
 *
 * protocol/specs/src/archivist/messages.json, /http/24/error.
 */
export function archivistMessagesHttpUploadJobMadeAnother(placeholders: {
  readonly refusal: string;
}): string {
  return `${placeholders.refusal}`;
}

/**
 * Bytes that could not be stored, the display's or a further file's, or a
 * record that could not be written or is refused, a further file's or a link's
 * among them: `{refusal}` says why. For a file that could not be stored it has
 * the file's `storageUri`, and for a refused copy it is as `refusals` states it
 * for `yield:clone-create`.
 *
 * protocol/specs/src/archivist/messages.json, /http/25/error.
 */
export function archivistMessagesHttpUploadRefused(placeholders: {
  readonly refusal: string;
}): string {
  return `${placeholders.refusal}`;
}

/**
 * A file added without `Xynolog-Principal`.
 *
 * protocol/specs/src/archivist/messages.json, /http/26/error.
 */
export function archivistMessagesHttpRepresentationUnattributed(): string {
  return 'Xynolog-Principal is required: the record attributes every resource to someone';
}

/**
 * A body that is not `multipart/form-data`.
 *
 * protocol/specs/src/archivist/messages.json, /http/27/error.
 */
export function archivistMessagesHttpRepresentationNotMultipart(): string {
  return 'The body is not multipart/form-data';
}

/**
 * A `format` whose media type is not one Xynolog knows: `{type}` is the media
 * type.
 *
 * protocol/specs/src/archivist/messages.json, /http/28/error.
 */
export function archivistMessagesHttpRepresentationUnsupportedMedia(placeholders: {
  readonly type: string;
}): string {
  return `Unsupported media type: ${placeholders.type}`;
}

/**
 * An anchored text whose bytes do not unpack, as
 * definitions/tables/text/unpack_cases.ml says: `{why}` is why, which varies.
 *
 * protocol/specs/src/archivist/messages.json, /http/29/error.
 */
export function archivistMessagesHttpRepresentationNotAnAnchoredText(placeholders: {
  readonly why: string;
}): string {
  return `The file is not an anchored text: ${placeholders.why}`;
}

/**
 * An anchored text whose upload has one of `jobId` and `attempt` and not the
 * other.
 *
 * protocol/specs/src/archivist/messages.json, /http/30/error.
 */
export function archivistMessagesHttpRepresentationTextHalfCited(): string {
  return 'A text for a job names both `jobId` and `attempt`';
}

/**
 * An anchored text citing a job that the resource's log holds no `job:assigned`
 * of, and that did not make the resource: `{jobId}` is the cited job, and
 * `{resourceId}` the resource.
 *
 * protocol/specs/src/archivist/messages.json, /http/31/error.
 */
export function archivistMessagesHttpRepresentationTextUnassigned(placeholders: {
  readonly resourceId: string;
  readonly jobId: string;
}): string {
  return `The log of ${placeholders.resourceId} holds no assignment of job ${placeholders.jobId}, and the job did not make it`;
}

/**
 * An anchored text citing a job that its sender was not the last to take:
 * `{jobId}` is the cited job, `{holder}` the `holder` of its last
 * `job:assigned`, and `{writer}` the upload's sender.
 *
 * protocol/specs/src/archivist/messages.json, /http/32/error.
 */
export function archivistMessagesHttpRepresentationTextNotTheHolder(placeholders: {
  readonly jobId: string;
  readonly holder: string;
  readonly writer: string;
}): string {
  return `Job ${placeholders.jobId}'s recorded holder is ${placeholders.holder}, not ${placeholders.writer}`;
}

/**
 * An anchored text citing an attempt of its sender's that is not the job's
 * last, or is over: `{attempt}` is the attempt, and `{jobId}` the cited job.
 *
 * protocol/specs/src/archivist/messages.json, /http/33/error.
 */
export function archivistMessagesHttpRepresentationTextAttemptNotOpen(placeholders: {
  readonly attempt: string;
  readonly jobId: string;
}): string {
  return `Attempt ${placeholders.attempt} of job ${placeholders.jobId} is not open`;
}

/**
 * An anchored text citing a job that is not for the text of this resource
 * (ARCHIVIST.md § What a job is for): `{jobId}` is the cited job, and
 * `{resourceId}` the resource.
 *
 * protocol/specs/src/archivist/messages.json, /http/34/error.
 */
export function archivistMessagesHttpRepresentationTextOfAnotherJob(placeholders: {
  readonly jobId: string;
  readonly resourceId: string;
}): string {
  return `Job ${placeholders.jobId} does not ask for the text of ${placeholders.resourceId}`;
}

/**
 * An anchored text for a resource whose display has none: `{type}` is the
 * display's media type, or `no display`.
 *
 * protocol/specs/src/archivist/messages.json, /http/35/error.
 */
export function archivistMessagesHttpRepresentationTextNotDerived(placeholders: {
  readonly type: string;
}): string {
  return `This resource's text is not derived: ${placeholders.type}`;
}

/**
 * An anchored text whose `contentChecksum` is that of no content the resource's
 * log has given its display.
 *
 * protocol/specs/src/archivist/messages.json, /http/36/error.
 */
export function archivistMessagesHttpRepresentationTextOfOtherContent(): string {
  return 'This text was read from content the resource never had';
}

/**
 * An anchored text whose `replaces` is not the checksum of the one its content
 * has, or that has none where its content has one: `{checksum}` is the checksum
 * of the one that content has, or `none`.
 *
 * protocol/specs/src/archivist/messages.json, /http/37/error.
 */
export function archivistMessagesHttpRepresentationTextReplaced(placeholders: {
  readonly checksum: string;
}): string {
  return `This content has another anchored text: ${placeholders.checksum}`;
}

/**
 * No view of the resource, or an id that is not one.
 *
 * protocol/specs/src/archivist/messages.json, /http/38/error.
 */
export function archivistMessagesHttpRepresentationNoResource(): string {
  return 'Resource not found';
}

/**
 * Bytes that could not be stored, or a record that is refused: `{refusal}` says
 * why, and has the `storageUri` of a file that could not be stored.
 *
 * protocol/specs/src/archivist/messages.json, /http/39/error.
 */
export function archivistMessagesHttpRepresentationRefused(placeholders: {
  readonly refusal: string;
}): string {
  return `${placeholders.refusal}`;
}

/**
 * A message without `Xynolog-Principal`.
 *
 * protocol/specs/src/archivist/messages.json, /http/40/error.
 */
export function archivistMessagesHttpMessageUnattributed(): string {
  return 'Xynolog-Principal is required: the record attributes every resource to someone';
}

/**
 * An id of the path that is not one: `{name}` is the path's parameter,
 * `conversationId` or `turnId`.
 *
 * protocol/specs/src/archivist/messages.json, /http/41/error.
 */
export function archivistMessagesHttpMessageNotAnId(placeholders: {
  readonly name: string;
}): string {
  return `${placeholders.name} is not an id`;
}

/**
 * A body that is not `multipart/form-data`.
 *
 * protocol/specs/src/archivist/messages.json, /http/42/error.
 */
export function archivistMessagesHttpMessageNotMultipart(): string {
  return 'The body is not multipart/form-data';
}

/**
 * A `format` whose media type is not one Xynolog knows: `{type}` is the media
 * type.
 *
 * protocol/specs/src/archivist/messages.json, /http/43/error.
 */
export function archivistMessagesHttpMessageUnsupportedMedia(placeholders: {
  readonly type: string;
}): string {
  return `Unsupported media type: ${placeholders.type}`;
}

/**
 * A turn the conversation cannot take: `{refusal}` is as `refusals` states it
 * for `yield:add-turn`, where that is `turn-not-found`, `run-not-found`,
 * `run-over` or `answer-elsewhere`.
 *
 * protocol/specs/src/archivist/messages.json, /http/44/error.
 */
export function archivistMessagesHttpMessageMisplaced(placeholders: {
  readonly refusal: string;
}): string {
  return `${placeholders.refusal}`;
}

/**
 * A turn the conversation has, sent by another principal, with other fields or
 * with other bytes: `{turnId}` is the turn. What was sent with the same two ids
 * and recorded without its turn is held to the same.
 *
 * protocol/specs/src/archivist/messages.json, /http/45/error.
 */
export function archivistMessagesHttpMessageAnother(placeholders: {
  readonly turnId: string;
}): string {
  return `Another turn is recorded under this id: ${placeholders.turnId}`;
}

/**
 * Bytes that could not be stored, or a record that is refused: `{refusal}` says
 * why.
 *
 * protocol/specs/src/archivist/messages.json, /http/46/error.
 */
export function archivistMessagesHttpMessageRefused(placeholders: {
  readonly refusal: string;
}): string {
  return `${placeholders.refusal}`;
}

/**
 * A text without `Xynolog-Principal`.
 *
 * protocol/specs/src/archivist/messages.json, /http/47/error.
 */
export function archivistMessagesHttpGivenUnattributed(): string {
  return 'Xynolog-Principal is required: the record attributes every resource to someone';
}

/**
 * A body that is not `multipart/form-data`.
 *
 * protocol/specs/src/archivist/messages.json, /http/48/error.
 */
export function archivistMessagesHttpGivenNotMultipart(): string {
  return 'The body is not multipart/form-data';
}

/**
 * A text that is empty or not UTF-8.
 *
 * protocol/specs/src/archivist/messages.json, /http/49/error.
 */
export function archivistMessagesHttpGivenNoText(): string {
  return 'The text is empty, or is not UTF-8';
}

/**
 * Tool definitions that are not JSON.
 *
 * protocol/specs/src/archivist/messages.json, /http/50/error.
 */
export function archivistMessagesHttpGivenNotJson(): string {
  return 'The tool definitions are not JSON';
}

/**
 * A text the record holds as the other kind: `{madeAs}` is what it was made as.
 *
 * protocol/specs/src/archivist/messages.json, /http/51/error.
 */
export function archivistMessagesHttpGivenMadeOtherwise(placeholders: {
  readonly madeAs: string;
}): string {
  return `This text is recorded as another kind: ${placeholders.madeAs}`;
}

/**
 * A text that could not be stored, or a record that is refused: `{refusal}`
 * says why.
 *
 * protocol/specs/src/archivist/messages.json, /http/52/error.
 */
export function archivistMessagesHttpGivenRefused(placeholders: {
  readonly refusal: string;
}): string {
  return `${placeholders.refusal}`;
}

/**
 * A conversation that has no turn, or an id that is not one.
 *
 * protocol/specs/src/archivist/messages.json, /http/53/error.
 */
export function archivistMessagesHttpConversationReadNotFound(): string {
  return 'Conversation not found';
}

/**
 * A conversation that has no turn, or an id that is not one.
 *
 * protocol/specs/src/archivist/messages.json, /http/54/error.
 */
export function archivistMessagesHttpRunReadNoConversation(): string {
  return 'Conversation not found';
}

/**
 * A run the conversation does not have, or an id that is not one.
 *
 * protocol/specs/src/archivist/messages.json, /http/55/error.
 */
export function archivistMessagesHttpRunReadNotFound(): string {
  return 'Run not found';
}

/**
 * The display, or a further, file whose `format` is the media type of an
 * anchored text, and which is not added as one: `{type}` is the media type.
 *
 * protocol/specs/src/archivist/messages.json, /http/56/error.
 */
export function archivistMessagesHttpUploadAnchoredTextType(placeholders: {
  readonly type: string;
}): string {
  return `This media type is an anchored text's: ${placeholders.type}`;
}

/**
 * The display's, or a `representation` part's, `storageUri` that names no place
 * an upload may: `{refusal}` is the refusal's message, as `refusals` states it
 * for `storage-uri-scheme`, `storage-uri-outside` or `storage-uri-hidden`.
 *
 * protocol/specs/src/archivist/messages.json, /http/57/error.
 */
export function archivistMessagesHttpUploadPlaceInvalid(placeholders: {
  readonly refusal: string;
}): string {
  return `${placeholders.refusal}`;
}

/**
 * The display's, or a `representation` part's, `storageUri` where another file
 * is, by whatever name of the place: the storage-uri index has an entry for it,
 * or the working tree has something there that is neither a file of these bytes
 * nor an empty one, or a file or a link to nothing where one of its directories
 * would be. Another file of the same upload that is to be there, inside it or
 * around it, is such a file too. `{uri}` is the URI.
 *
 * protocol/specs/src/archivist/messages.json, /http/58/error.
 */
export function archivistMessagesHttpUploadPlaceTaken(placeholders: {
  readonly uri: string;
}): string {
  return `Another file is at this storage URI: ${placeholders.uri}`;
}

/**
 * The display's, or a `representation` part's, `storageUri` where an empty file
 * is that no resource holds, and the bytes sent are not empty. `{uri}` is the
 * URI.
 *
 * protocol/specs/src/archivist/messages.json, /http/59/error.
 */
export function archivistMessagesHttpUploadPlaceEmpty(placeholders: {
  readonly uri: string;
}): string {
  return `An empty file is at this storage URI: ${placeholders.uri}`;
}

/**
 * A file whose `format` is the media type of an anchored text, and which is not
 * added as one: `{type}` is the media type.
 *
 * protocol/specs/src/archivist/messages.json, /http/60/error.
 */
export function archivistMessagesHttpRepresentationAnchoredTextType(placeholders: {
  readonly type: string;
}): string {
  return `This media type is an anchored text's: ${placeholders.type}`;
}

/**
 * A message's file whose `format` is the media type of an anchored text, and
 * which is not added as one: `{type}` is the media type.
 *
 * protocol/specs/src/archivist/messages.json, /http/61/error.
 */
export function archivistMessagesHttpMessageAnchoredTextType(placeholders: {
  readonly type: string;
}): string {
  return `This media type is an anchored text's: ${placeholders.type}`;
}

/**
 * A `storageUri` that names no place an upload may: `{refusal}` is the
 * refusal's message, as `refusals` states it for `storage-uri-scheme`,
 * `storage-uri-outside` or `storage-uri-hidden`.
 *
 * protocol/specs/src/archivist/messages.json, /http/62/error.
 */
export function archivistMessagesHttpRepresentationPlaceInvalid(placeholders: {
  readonly refusal: string;
}): string {
  return `${placeholders.refusal}`;
}

/**
 * A `storageUri` where another file is, by whatever name of the place: the
 * storage-uri index has an entry for it, or the working tree has something
 * there that is neither a file of these bytes nor an empty one, or a file or a
 * link to nothing where one of its directories would be. `{uri}` is the URI.
 *
 * protocol/specs/src/archivist/messages.json, /http/63/error.
 */
export function archivistMessagesHttpRepresentationPlaceTaken(placeholders: {
  readonly uri: string;
}): string {
  return `Another file is at this storage URI: ${placeholders.uri}`;
}

/**
 * A `storageUri` where an empty file is that no resource holds, and the bytes
 * sent are not empty. `{uri}` is the URI.
 *
 * protocol/specs/src/archivist/messages.json, /http/64/error.
 */
export function archivistMessagesHttpRepresentationPlaceEmpty(placeholders: {
  readonly uri: string;
}): string {
  return `An empty file is at this storage URI: ${placeholders.uri}`;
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
 * The first directory in the life of the process that the storage under it
 * cannot flush, as the system says with `EINVAL`: `{directory}` is its path.
 * The Archivist flushes the root when it starts, so each start on such storage
 * logs this.
 *
 * protocol/specs/src/archivist/messages.json, /logged/1/fields/directory.
 */
export function archivistMessagesLoggedDirectoryNotFlushedFieldsDirectory(placeholders: {
  readonly directory: string;
}): string {
  return `${placeholders.directory}`;
}

/**
 * A request with no `_userId`, refused before anything else is looked at: each
 * of these says who asks. The gateway stamps `_userId` on every frame it
 * accepts, so only a frame that reached the bus around it is refused so.
 * `{operation}` is the request's channel.
 *
 * protocol/specs/src/dispatcher/messages.json, /refusals/0/message.
 */
export function dispatcherMessagesRefusalsWithoutUser(placeholders: {
  readonly operation: string;
}): string {
  return `${placeholders.operation} missing _userId (gateway injection)`;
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
 * A `yield` job that yields a resource, given parameters GenerationJobParams
 * does not name (check 4): `{params}` is each, in the order the job gives them,
 * joined by `, `.
 *
 * protocol/specs/src/dispatcher/messages.json, /refusals/3/message.
 */
export function dispatcherMessagesRefusalsYieldParameter(placeholders: {
  readonly params: string;
}): string {
  return `a yield job takes no parameter ${placeholders.params}`;
}

/**
 * A job that no message could carry to its holder, with its `context` and with
 * all it can gain by its end (check 6). And a `job:settle` that says a job is
 * completed, with a result that the job has no room for.
 *
 * protocol/specs/src/dispatcher/messages.json, /refusals/4/message.
 */
export function dispatcherMessagesRefusalsJobTooLarge(): string {
  return 'The job is too large to be told of';
}

/**
 * A `job:claim` for a worker that takes none of the jobs that wait: a decline,
 * not an error.
 *
 * protocol/specs/src/dispatcher/messages.json, /refusals/5/message.
 */
export function dispatcherMessagesRefusalsNonePending(): string {
  return 'No pending job matches the claim';
}

/**
 * A `job:claim` for a worker that its account has not registered, or no longer.
 *
 * protocol/specs/src/dispatcher/messages.json, /refusals/6/message.
 */
export function dispatcherMessagesRefusalsNotRegistered(): string {
  return 'The worker is not registered';
}

/**
 * A request naming a job the queue holds no record of, never created or let go
 * of, or one it keeps no longer and has yet to delete.
 *
 * protocol/specs/src/dispatcher/messages.json, /refusals/7/message.
 */
export function dispatcherMessagesRefusalsJobNotFound(): string {
  return 'Job not found';
}

/**
 * A `job:settle` that says a job is completed, with the result of another kind
 * of job than it is.
 *
 * protocol/specs/src/dispatcher/messages.json, /refusals/8/message.
 */
export function dispatcherMessagesRefusalsResultOfAnother(): string {
  return "The result is another kind of job's";
}

/**
 * The Archivist did not answer in time, or the queue's own store did not:
 * `{who}` is `Archivist` or `queue's store`. Where the Archivist answers that
 * it cannot write, the refusal has this code and the Archivist's words.
 *
 * protocol/specs/src/dispatcher/messages.json, /refusals/9/message.
 */
export function dispatcherMessagesRefusalsNoAnswerInTime(placeholders: {
  readonly who: string;
}): string {
  return `The ${placeholders.who} did not answer in time`;
}

/**
 * A page of a `job:list-requested` that could not be sent, once the transport
 * gives up: `{why}` is why.
 *
 * protocol/specs/src/dispatcher/messages.json, /refusals/10/message.
 */
export function dispatcherMessagesRefusalsListNotSent(placeholders: {
  readonly why: string;
}): string {
  return `The page could not be sent: ${placeholders.why}`;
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
 * Its claims beside `iat` and `exp`, each filled as the table says.
 *
 * protocol/specs/src/gateway/media-token.json, /claims/checksum.
 */
export function gatewayMediaTokenClaimsChecksum(placeholders: {
  readonly checksum: string;
}): string {
  return `${placeholders.checksum}`;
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
 * knowledge base, of another resource, of another file than the read names or
 * on a read that names none, or not one.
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
 * An upload to a conversation or a turn whose id in the path is not one:
 * `{name}` is the path's parameter, `conversationId` or `turnId`. The Archivist
 * is not asked.
 *
 * protocol/specs/src/gateway/messages.json, /messages/8/error.
 */
export function gatewayMessagesMessagesNotAnId(placeholders: {
  readonly name: string;
}): string {
  return `${placeholders.name} is not an id`;
}

/**
 * An emit on a channel the bus registry does not register: `{channel}` is the
 * one it named.
 *
 * protocol/specs/src/gateway/messages.json, /messages/9/error.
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
 * protocol/specs/src/gateway/messages.json, /messages/10/error.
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
 * protocol/specs/src/gateway/messages.json, /messages/11/error.
 */
export function gatewayMessagesMessagesEmitForbidden(placeholders: {
  readonly role: string;
  readonly channel: string;
}): string {
  return `Only a principal holding ${placeholders.role} may emit ${placeholders.channel}`;
}

/**
 * An emit whose payload its channel's schema refuses: `{channel}` is the
 * channel, and `{problems}` each refusal, as `<the JSON Pointer of what is
 * refused, or root>: <the refusal>`, joined by `; `. A member that is missing,
 * or that its object may not have, is refused of the object, and the refusal
 * names the member. Where a schema is one of several, the refusals are those of
 * the one the value says it is. An object says it by the member the schema's
 * `discriminator` names; where that member is missing, or says none of them,
 * that is the one refusal. Any other value says it by what it is and holds: one
 * of the several is ruled out by the value's JSON type, by a member of the
 * value that it has not and another has, and by what a member holds, where it
 * refuses that and another takes it. Where none is left, or more than one, the
 * one refusal is that the value is none of them.
 *
 * protocol/specs/src/gateway/messages.json, /messages/12/error.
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
 * protocol/specs/src/gateway/messages.json, /messages/13/error.
 */
export function gatewayMessagesMessagesCorrelationWithoutClient(placeholders: {
  readonly channel: string;
}): string {
  return `clientId is required to emit ${placeholders.channel} with a correlationId`;
}

/**
 * A subscription with no global channel and no scoped entry.
 *
 * protocol/specs/src/gateway/messages.json, /messages/14/error.
 */
export function gatewayMessagesMessagesNoSubscription(): string {
  return 'At least one global channel or scoped entry is required';
}

/**
 * A subscription whose `scoped` names one scope twice: `{scope}` is that scope.
 *
 * protocol/specs/src/gateway/messages.json, /messages/15/error.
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
 * protocol/specs/src/gateway/messages.json, /messages/16/error.
 */
export function gatewayMessagesMessagesNotFound(): string {
  return 'Not found';
}

/**
 * A resource the knowledge base does not hold: an `{id}` that is no ResourceId,
 * one the Archivist holds no view of, or one whose bytes the Archivist answers
 * it does not hold the resource of.
 *
 * protocol/specs/src/gateway/messages.json, /messages/17/error.
 */
export function gatewayMessagesMessagesResourceNotFound(): string {
  return 'Resource not found';
}

/**
 * A conversation the knowledge base does not hold: a `{conversationId}` that is
 * no ConversationId, or one the Archivist answers it does not hold.
 *
 * protocol/specs/src/gateway/messages.json, /messages/18/error.
 */
export function gatewayMessagesMessagesConversationNotFound(): string {
  return 'Conversation not found';
}

/**
 * A run a conversation the knowledge base holds does not have: a `{runId}` that
 * is no RunId, or one the Archivist answers the conversation does not have.
 *
 * protocol/specs/src/gateway/messages.json, /messages/19/error.
 */
export function gatewayMessagesMessagesRunNotFound(): string {
  return 'Run not found';
}

/**
 * A resource the knowledge base holds, whose bytes the Archivist answers it
 * does not hold, or which has no representation with the `checksum` asked for.
 *
 * protocol/specs/src/gateway/messages.json, /messages/20/error.
 */
export function gatewayMessagesMessagesRepresentationNotFound(): string {
  return 'Resource representation not found';
}

/**
 * An emit whose `correlationId` another client has claimed: `{correlationId}`
 * is it.
 *
 * protocol/specs/src/gateway/messages.json, /messages/21/error.
 */
export function gatewayMessagesMessagesCorrelationClaimed(placeholders: {
  readonly correlationId: string;
}): string {
  return `correlationId ${placeholders.correlationId} is already claimed`;
}

/**
 * A body larger than its operation's `maxBodyBytes`, which `{maxBodyBytes}` is.
 *
 * protocol/specs/src/gateway/messages.json, /messages/22/error.
 */
export function gatewayMessagesMessagesTooLarge(placeholders: {
  readonly maxBodyBytes: string;
}): string {
  return `The body is larger than ${placeholders.maxBodyBytes} bytes, this operation's maxBodyBytes`;
}

/**
 * An emit sent again under its `Idempotency-Key` with another body.
 *
 * protocol/specs/src/gateway/messages.json, /messages/23/error.
 */
export function gatewayMessagesMessagesIdempotencyKeyReused(): string {
  return 'This Idempotency-Key was first sent with another body';
}

/**
 * An emit past its principal's emit-rate bucket.
 *
 * protocol/specs/src/gateway/messages.json, /messages/24/error.
 */
export function gatewayMessagesMessagesEmitRate(): string {
  return "This principal's emits have used its bucket";
}

/**
 * A request on the bus past its client's unanswered requests: `{max}` is the
 * most it may hold.
 *
 * protocol/specs/src/gateway/messages.json, /messages/25/error.
 */
export function gatewayMessagesMessagesUnansweredRequests(placeholders: {
  readonly max: string;
}): string {
  return `client has ${placeholders.max} unanswered requests; retry when one settles`;
}

/**
 * A subscription past the streams its principal may hold.
 *
 * protocol/specs/src/gateway/messages.json, /messages/26/error.
 */
export function gatewayMessagesMessagesStreams(): string {
  return 'This principal holds as many streams as it may';
}

/**
 * A fault of the gateway's own; its log says what.
 *
 * protocol/specs/src/gateway/messages.json, /messages/27/error.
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
 * protocol/specs/src/gateway/messages.json, /messages/28/error.
 */
export function gatewayMessagesMessagesContentStoreUnavailable(): string {
  return 'Content store unavailable';
}

/**
 * An emit, or anything that reads or writes a table the replicas share, while
 * the signal plane's broker is not connected.
 *
 * protocol/specs/src/gateway/messages.json, /messages/29/error.
 */
export function gatewayMessagesMessagesPlaneUnavailable(): string {
  return 'The signal plane is unavailable: its broker is not connected';
}

/**
 * A subscription past the queued bytes the gateway can hold.
 *
 * protocol/specs/src/gateway/messages.json, /messages/30/error.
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
 * model, where the file `modelCatalogue` names cannot be read, states nothing
 * of the model, or names a least reasoning effort the provider has no level
 * for: `{catalogue}` is `modelCatalogue`, `{actor}` the actor, `matcher` or
 * `gatherer`, and `{refused}` definitions/tables/worker/messages.ml's `factory`
 * row `catalogue-unreadable`, `catalogue-lacks-model` or `effort-unsendable`.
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
 * An actor of a provider the implementation makes no client of, or can make
 * none of: `{actor}` is the actor, `matcher` or `gatherer`, `{provider}` its
 * provider, and `{refused}` definitions/tables/worker/messages.ml's `factory`
 * row `not-made` or `unready`.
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
 * An actor whose model's provider says that it does not hold a reply to a
 * schema, or does not say that it does (LIBRARIAN.md § Boot): `{actor}` is the
 * actor, `matcher` or `gatherer`, `{model}` its model, and `{refused}`
 * definitions/tables/worker/messages.ml's `errors` row `no-structured-outputs`
 * or `catalogue-no-structured-outputs`.
 *
 * protocol/specs/src/librarian/messages.json, /boot/12/refusal.
 */
export function librarianMessagesBootSchemaUnheld(placeholders: {
  readonly actor: string;
  readonly model: string;
  readonly refused: string;
}): string {
  return `${placeholders.actor}.engine.model is ${placeholders.model}: ${placeholders.refused}`;
}

/**
 * A request that arrives while as many of its channel wait as
 * definitions/tables/librarian/places.ml lets wait: `{channel}` is the channel,
 * and `{waiting}` how many wait, in decimal digits.
 *
 * protocol/specs/src/librarian/messages.json, /failures/0/message.
 */
export function librarianMessagesFailuresBusy(placeholders: {
  readonly waiting: string;
  readonly channel: string;
}): string {
  return `The librarian is busy: ${placeholders.waiting} requests on ${placeholders.channel} already wait to be answered. Ask again later`;
}

/**
 * An actor whose model's provider did not say, within
 * `inferenceSchemaTimeoutMs` of definitions/tables/client/timing.ml, whether
 * the model holds a reply to a schema, or failed to (LIBRARIAN.md § Boot):
 * `{actor}` is the actor, `matcher` or `gatherer`, and `{model}` its model.
 * `error` says why.
 *
 * protocol/specs/src/librarian/messages.json, /logged/0/fields/actor.
 */
export function librarianMessagesLoggedSchemaUnansweredFieldsActor(placeholders: {
  readonly actor: string;
}): string {
  return `${placeholders.actor}`;
}

/**
 * An actor whose model's provider did not say, within
 * `inferenceSchemaTimeoutMs` of definitions/tables/client/timing.ml, whether
 * the model holds a reply to a schema, or failed to (LIBRARIAN.md § Boot):
 * `{actor}` is the actor, `matcher` or `gatherer`, and `{model}` its model.
 * `error` says why.
 *
 * protocol/specs/src/librarian/messages.json, /logged/0/fields/model.
 */
export function librarianMessagesLoggedSchemaUnansweredFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * A request whose payload is not its channel's (LIBRARIAN.md § What it
 * answers), answered or not: `{channel}` is the channel, and `{fault}` the
 * frame's first fault, in the words of
 * definitions/tables/client/fault_words.ml.
 *
 * protocol/specs/src/librarian/messages.json, /logged/1/fields/channel.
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
 * protocol/specs/src/librarian/messages.json, /logged/1/fields/fault.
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
 * protocol/specs/src/librarian/messages.json, /logged/2/fields/channel.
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
 * protocol/specs/src/librarian/messages.json, /logged/2/fields/fault.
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
 * protocol/specs/src/librarian/messages.json, /logged/3/fields/resourceId.
 */
export function librarianMessagesLoggedViewUnreadFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A resource of a lexical page whose bytes, which are its text, cannot be read
 * or decoded (LIBRARIAN.md § Text search): `{resourceId}` is the resource.
 * `error` says why.
 *
 * protocol/specs/src/librarian/messages.json, /logged/5/fields/resourceId.
 */
export function librarianMessagesLoggedPreviewUnreadFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A reply that cannot be sent, once the transport gives up (LIBRARIAN.md §
 * Order): `{channel}` is the channel of the request. `correlationId` is the
 * request's, and `error` says why.
 *
 * protocol/specs/src/librarian/messages.json, /logged/6/fields/channel.
 */
export function librarianMessagesLoggedReplyUnsentFieldsChannel(placeholders: {
  readonly channel: string;
}): string {
  return `${placeholders.channel}`;
}

/**
 * The failure that tells whoever asked of a `reply-unsent`, where it cannot be
 * sent either: `{channel}` is the channel of the request. `correlationId` is
 * the request's, and `error` says why.
 *
 * protocol/specs/src/librarian/messages.json, /logged/7/fields/channel.
 */
export function librarianMessagesLoggedFailureUnsentFieldsChannel(placeholders: {
  readonly channel: string;
}): string {
  return `${placeholders.channel}`;
}

/**
 * A reference search (LIBRARIAN.md § Reference search) that had neighbours the
 * graph does not hold, or could not read, and the views do, so that each is
 * described from its view: `{count}` is how many, in decimal digits.
 *
 * protocol/specs/src/librarian/messages.json, /logged/10/fields/count.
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
 * protocol/specs/src/librarian/messages.json, /logged/11/fields/count.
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
 * protocol/specs/src/librarian/messages.json, /logged/12/fields/count.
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
 * protocol/specs/src/librarian/messages.json, /logged/13/fields/chunkHits.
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
 * protocol/specs/src/librarian/messages.json, /logged/13/fields/resources.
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
 * protocol/specs/src/librarian/messages.json, /logged/13/fields/aboveFloor.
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
 * protocol/specs/src/librarian/messages.json, /logged/13/fields/belowFloor.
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
 * protocol/specs/src/librarian/messages.json, /logged/15/fields/resourceId.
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
 * protocol/specs/src/librarian/messages.json, /logged/15/fields/lastSequence.
 */
export function librarianMessagesLoggedGraphBehindFieldsLastSequence(placeholders: {
  readonly lastSequence: string;
}): string {
  return `${placeholders.lastSequence}`;
}

/**
 * A gather of a resource whose bytes the Smelter decided nothing of within the
 * settle bound (LIBRARIAN.md § The waits): `{resourceId}` is the resource.
 *
 * protocol/specs/src/librarian/messages.json, /logged/16/fields/resourceId.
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
 * protocol/specs/src/librarian/messages.json, /logged/17/fields/resourceId.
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
 * protocol/specs/src/librarian/messages.json, /logged/17/fields/motivation.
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
 * protocol/specs/src/librarian/messages.json, /logged/18/fields/resourceId.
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
 * protocol/specs/src/librarian/messages.json, /logged/19/fields/resourceId.
 */
export function librarianMessagesLoggedCitingUndescribedFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * What a page's conversations are called could not be read from the Archivist,
 * so that their entries state no title (LIBRARIAN.md § What refers to a
 * resource): `{resourceId}` is the resource they refer to. `error` says why.
 *
 * protocol/specs/src/librarian/messages.json, /logged/20/fields/resourceId.
 */
export function librarianMessagesLoggedConversationsUntitledFieldsResourceId(placeholders: {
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
 * A conversation of the knowledge base that the graph does not have (WEAVER.md
 * § Reconcile), before it is healed: `{conversationId}` is the conversation.
 *
 * protocol/specs/src/weaver/messages.json, /logged/7/fields/conversationId.
 */
export function weaverMessagesLoggedDivergentMissingConversationFieldsConversationId(placeholders: {
  readonly conversationId: string;
}): string {
  return `${placeholders.conversationId}`;
}

/**
 * A conversation of the knowledge base of which the graph and the record do not
 * hold the same turns, each after the same one and with the same message
 * (WEAVER.md § Reconcile), before it is healed: `{conversationId}` is the
 * conversation.
 *
 * protocol/specs/src/weaver/messages.json, /logged/8/fields/conversationId.
 */
export function weaverMessagesLoggedDivergentConversationTurnsMismatchFieldsConversationId(placeholders: {
  readonly conversationId: string;
}): string {
  return `${placeholders.conversationId}`;
}

/**
 * A conversation of the knowledge base in which the graph and the record do not
 * say a model was given the same texts (WEAVER.md § Reconcile), before it is
 * healed: `{conversationId}` is the conversation.
 *
 * protocol/specs/src/weaver/messages.json, /logged/9/fields/conversationId.
 */
export function weaverMessagesLoggedDivergentConversationGivenMismatchFieldsConversationId(placeholders: {
  readonly conversationId: string;
}): string {
  return `${placeholders.conversationId}`;
}

/**
 * A `weave:rebuild` whose payload is not its channel's (WEAVER.md § Rebuild):
 * `{fault}` is the payload's first fault, in the words TRANSPORT-CONTRACT.md §
 * Identity says a fault in.
 *
 * protocol/specs/src/weaver/messages.json, /logged/10/fields/error.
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
 * model, where the file `modelCatalogue` names cannot be read, states nothing
 * of the model, or names a least reasoning effort the provider has no level
 * for: `{catalogue}` is `modelCatalogue`, `{knowledgeBase}` the index of the
 * engine's knowledge base in `knowledgeBases`, and `{engine}` its index in that
 * one's `engines`, each in decimal digits, and `{refused}` `factory`'s
 * `catalogue-unreadable`, `catalogue-lacks-model` or `effort-unsendable`.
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
 * An engine of a provider the implementation makes no client of, or can make
 * none of: `{knowledgeBase}` is the index of its knowledge base in
 * `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in
 * decimal digits, `{provider}` its provider, and `{refused}` `factory`'s
 * `not-made` or `unready`.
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
 * An engine with a model whose `jobs` name one that yields an anchored text:
 * `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`,
 * `{engine}` its index in that one's `engines`, and `{filter}` that of the
 * first such filter in its `jobs`, each in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /boot/12/refusal.
 */
export function workerMessagesBootTextByAModel(placeholders: {
  readonly knowledgeBase: string;
  readonly engine: string;
  readonly filter: string;
}): string {
  return `knowledgeBases[${placeholders.knowledgeBase}].engines[${placeholders.engine}].jobs[${placeholders.filter}] is for an anchored text, which is read from a file and not asked of a model: an engine that \`reads\` that type of file gives it`;
}

/**
 * An engine that reads files, where a process the service opens them in cannot
 * be started, or its program does not say its version: `{knowledgeBase}` is the
 * index of its knowledge base in `knowledgeBases`, and `{engine}` its index in
 * that one's `engines`, each in decimal digits, `{program}` the program's name,
 * and `{why}` the system's reason, which varies.
 *
 * protocol/specs/src/worker/messages.json, /boot/13/refusal.
 */
export function workerMessagesBootReaderUnready(placeholders: {
  readonly knowledgeBase: string;
  readonly engine: string;
  readonly program: string;
  readonly why: string;
}): string {
  return `knowledgeBases[${placeholders.knowledgeBase}].engines[${placeholders.engine}] reads files with ${placeholders.program}, which cannot be run: ${placeholders.why}`;
}

/**
 * Every knowledge base refused the service before any was confirmed.
 *
 * protocol/specs/src/worker/messages.json, /boot/14/refusal.
 */
export function workerMessagesBootNoneAdmits(): string {
  return 'No knowledge base admits this worker: each of its knowledgeBases refused it';
}

/**
 * The service cannot listen on its `port`: `{port}` is the port, in decimal
 * digits, and `{why}` the system's reason, which varies.
 *
 * protocol/specs/src/worker/messages.json, /boot/15/refusal.
 */
export function workerMessagesBootCannotListen(placeholders: {
  readonly port: string;
  readonly why: string;
}): string {
  return `Cannot listen on port ${placeholders.port}: ${placeholders.why}`;
}

/**
 * How an error names the job, by its type, as `{job}`: `{motivation}` is a mark
 * job's motivation, and `{yields}` what a yield job yields.
 *
 * protocol/specs/src/worker/messages.json, /job/mark.
 */
export function workerMessagesJobMark(placeholders: {
  readonly motivation: string;
}): string {
  return `mark (${placeholders.motivation})`;
}

/**
 * How an error names the job, by its type, as `{job}`: `{motivation}` is a mark
 * job's motivation, and `{yields}` what a yield job yields.
 *
 * protocol/specs/src/worker/messages.json, /job/yield.
 */
export function workerMessagesJobYield(placeholders: {
  readonly yields: string;
}): string {
  return `yield (${placeholders.yields})`;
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
 * A mark job on a resource whose text is derived, and that has no text read
 * from its display's bytes: `{resourceId}` is the resource.
 *
 * protocol/specs/src/worker/messages.json, /errors/1/error.
 */
export function workerMessagesErrorsTextNotYet(placeholders: {
  readonly job: string;
  readonly resourceId: string;
}): string {
  return `Cannot run ${placeholders.job} on resource ${placeholders.resourceId}: it has no anchored text yet`;
}

/**
 * Such a job, where the job for that text that ended last has failed
 * (WORKER-SERVICE.md N4): `{resourceId}` is the resource, and `{why}` that
 * job's `error`.
 *
 * protocol/specs/src/worker/messages.json, /errors/2/error.
 */
export function workerMessagesErrorsTextNotMade(placeholders: {
  readonly job: string;
  readonly resourceId: string;
  readonly why: string;
}): string {
  return `Cannot run ${placeholders.job} on resource ${placeholders.resourceId}: its text could not be made: ${placeholders.why}`;
}

/**
 * A job a worker held that showed no activity for `heldJobStallMs` of
 * definitions/tables/client/timing.ml (WORKER-SERVICE.md R3): `{minutes}` is
 * that, in minutes, in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /errors/3/error.
 */
export function workerMessagesErrorsJobStalled(placeholders: {
  readonly minutes: string;
}): string {
  return `The job stalled: nothing was heard of it for ${placeholders.minutes} minutes`;
}

/**
 * A job a worker held when its work at the knowledge base ended for any other
 * trouble (WORKER-SERVICE.md R3): `{why}` is what the trouble was.
 *
 * protocol/specs/src/worker/messages.json, /errors/4/error.
 */
export function workerMessagesErrorsBaseInTrouble(placeholders: {
  readonly why: string;
}): string {
  return `The worker had to start again while it did the job: ${placeholders.why}`;
}

/**
 * A mark job on a resource whose text is derived by the description the job
 * read, and that has no derived text (`no-map`) by the time the job asks for
 * it: `{resourceId}` is the resource.
 *
 * protocol/specs/src/worker/messages.json, /errors/5/error.
 */
export function workerMessagesErrorsDisplayChanged(placeholders: {
  readonly job: string;
  readonly resourceId: string;
}): string {
  return `Cannot run ${placeholders.job} on resource ${placeholders.resourceId}: its content was replaced while the job was reading it`;
}

/**
 * A job for a resource's anchored text, where a process that reads the file
 * cannot be started (WORKER-SERVICE.md W6): `{resourceId}` is the resource,
 * `{program}` the program's name, and `{why}` the system's reason, which
 * varies.
 *
 * protocol/specs/src/worker/messages.json, /errors/6/error.
 */
export function workerMessagesErrorsReaderUnstarted(placeholders: {
  readonly job: string;
  readonly resourceId: string;
  readonly program: string;
  readonly why: string;
}): string {
  return `Cannot run ${placeholders.job} on resource ${placeholders.resourceId}: ${placeholders.program} could not be started: ${placeholders.why}`;
}

/**
 * A job for a resource's anchored text, where a process that reads the file
 * ended before its answer was whole, or was ended, and so did the one started
 * after it (WORKER-SERVICE.md W6): `{resourceId}` is the resource, `{program}`
 * the program's name, and `{why}` how the second ended, which varies.
 *
 * protocol/specs/src/worker/messages.json, /errors/7/error.
 */
export function workerMessagesErrorsReaderEndedAgain(placeholders: {
  readonly job: string;
  readonly resourceId: string;
  readonly program: string;
  readonly why: string;
}): string {
  return `Cannot run ${placeholders.job} on resource ${placeholders.resourceId}: ${placeholders.program} ended twice before its answer was whole: ${placeholders.why}`;
}

/**
 * A job for a resource's anchored text, where the document was not read to its
 * end in the time it has, which goes by its pages and by the size of its images
 * (WORKER-SERVICE.md W6): `{resourceId}` is the resource, and `{pages}` how
 * many pages it has, in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /errors/8/error.
 */
export function workerMessagesErrorsDocumentOverdue(placeholders: {
  readonly job: string;
  readonly resourceId: string;
  readonly pages: string;
}): string {
  return `Cannot run ${placeholders.job} on resource ${placeholders.resourceId}: it was not read to its end in the time that its ${placeholders.pages} pages have`;
}

/**
 * A job the filters of the engine that took it do not take.
 *
 * protocol/specs/src/worker/messages.json, /errors/9/error.
 */
export function workerMessagesErrorsNotServed(placeholders: {
  readonly job: string;
}): string {
  return `Worker not configured for job: ${placeholders.job}`;
}

/**
 * A tagging job handed over without the schema it names.
 *
 * protocol/specs/src/worker/messages.json, /errors/10/error.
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
 * protocol/specs/src/worker/messages.json, /errors/11/error.
 */
export function workerMessagesErrorsWindowTooSmall(placeholders: {
  readonly contextTokens: string;
  readonly scaffoldTokens: string;
  readonly inputBudget: string;
}): string {
  return `Inference window too small for detection: context ${placeholders.contextTokens} tokens minus scaffold ${placeholders.scaffoldTokens} leaves an input budget of ${placeholders.inputBudget} (need > 64). Use a model with a larger context window or reduce the prompt scaffold.`;
}

/**
 * A generation the provider refused: `{called}` is the provider's `called` in
 * definitions/tables/inference/provider_keys.ml, `{status}` the refusal's
 * status, in decimal digits, and `{message}` the words of its body's
 * `error.message`, or the body as it was sent where it is not JSON whose
 * `error` has a `message` that is a text.
 *
 * protocol/specs/src/worker/messages.json, /errors/12/error.
 */
export function workerMessagesErrorsRefused(placeholders: {
  readonly called: string;
  readonly status: string;
  readonly message: string;
}): string {
  return `${placeholders.called} API error (${placeholders.status}): ${placeholders.message}`;
}

/**
 * A generation that ended with no status and no whole answer, on every asking
 * it was given (WORKER-SERVICE.md F10): its connection was not made, or ended
 * first, as one that ends part of the way through a stream does, or with no
 * message in it, or it held an event that is not JSON. `{model}` is the model,
 * and `{called}` is the provider's `called` in
 * definitions/tables/inference/provider_keys.ml.
 *
 * protocol/specs/src/worker/messages.json, /errors/13/error.
 */
export function workerMessagesErrorsGenerationUnanswered(placeholders: {
  readonly model: string;
  readonly called: string;
}): string {
  return `Failed to generate with '${placeholders.model}' from ${placeholders.called}: no whole answer came`;
}

/**
 * A generation the provider says failed, for a reason that withholds nothing
 * (WORKER-SERVICE.md F15): an OpenAI answer with a `status` of `failed`, or an
 * `error` event in the stream an Anthropic answer is. `{called}` is the
 * provider's `called` in definitions/tables/inference/provider_keys.ml,
 * `{code}` the OpenAI answer's `error.code` or the Anthropic event's
 * `error.type`, or `unknown` where it states none, and `{why}` `stopDetails`'
 * `explanation`, where its situation holds.
 *
 * protocol/specs/src/worker/messages.json, /errors/14/error.
 */
export function workerMessagesErrorsGenerationFailed(placeholders: {
  readonly called: string;
  readonly code: string;
  readonly why: string;
}): string {
  return `${placeholders.called} reported that the generation failed: ${placeholders.code}${placeholders.why}`;
}

/**
 * An answer that cannot be read: `{detail}` is one of `details`, and
 * `{stopReason}` why the model stopped: `end_turn` where it finished,
 * `max_tokens` where it was cut off, the provider's own word for any other
 * reason, and `unknown` where the provider states none.
 *
 * protocol/specs/src/worker/messages.json, /errors/15/error.
 */
export function workerMessagesErrorsUnreadable(placeholders: {
  readonly detail: string;
  readonly stopReason: string;
}): string {
  return `Structured response could not be read: ${placeholders.detail} (stop_reason: ${placeholders.stopReason})`;
}

/**
 * A refusal whose stated wait is over 120 seconds: `{failure}` is the refusal's
 * error, `refused` or `limits-refused`, and `{said}` one of `waits`.
 *
 * protocol/specs/src/worker/messages.json, /errors/16/error.
 */
export function workerMessagesErrorsWaitStated(placeholders: {
  readonly failure: string;
  readonly said: string;
}): string {
  return `${placeholders.failure}; the provider said to wait (${placeholders.said}), which is longer than the 120 seconds this driver waits`;
}

/**
 * An answer the provider withheld (WORKER-SERVICE.md F12): `{reason}` is the
 * provider's word for why, and `{why}` is made of `stopDetails`' parts, each
 * where its situation holds. The word is `refusal` of an Anthropic answer whose
 * `stop_reason` is that, and of an OpenAI answer that holds a part of `type`
 * `refusal`; `content_filter` of an OpenAI answer that is incomplete for that
 * reason, and the `error.code` of one that failed for what was asked; and of a
 * Google answer its `promptFeedback.blockReason`, or its candidate's
 * `finishReason`. A streamed Anthropic answer states its `stop_details` on its
 * `message_delta` event, beside its `stop_reason`.
 *
 * protocol/specs/src/worker/messages.json, /errors/17/error.
 */
export function workerMessagesErrorsWithheld(placeholders: {
  readonly reason: string;
  readonly why: string;
}): string {
  return `The provider withheld its answer: ${placeholders.reason}${placeholders.why}`;
}

/**
 * A mark job on an Anthropic model the Models API does not report strict
 * structured outputs for: `{model}` is the model.
 *
 * protocol/specs/src/worker/messages.json, /errors/18/error.
 */
export function workerMessagesErrorsNoStructuredOutputs(placeholders: {
  readonly model: string;
}): string {
  return `Model '${placeholders.model}' does not report support for strict structured outputs (Models API capabilities.structured_outputs). It is refused: a generation the provider does not hold to the schema can come back unreadable. Give the agent that does this work a model that reports supported: true.`;
}

/**
 * A generation of an array of objects on a Google, an OpenAI or a Together
 * engine whose model the model catalogue does not say holds a reply to a
 * schema, whether it says that it does not or says nothing of it: `{model}` is
 * the model.
 *
 * protocol/specs/src/worker/messages.json, /errors/19/error.
 */
export function workerMessagesErrorsCatalogueNoStructuredOutputs(placeholders: {
  readonly model: string;
}): string {
  return `Model '${placeholders.model}' is not known to hold a reply to a JSON Schema: the model catalogue does not say that it does. It is refused: a generation the provider does not hold to the schema can come back unreadable. Give the agent that does this work a model the catalogue says holds a reply to a schema.`;
}

/**
 * A request that learns a model's limits refused: `{model}` is the model,
 * `{source}` what was asked, `said`'s row for the provider, `{status}` the
 * status, in decimal digits, and `{message}` what `refused` fills its
 * `{message}` with.
 *
 * protocol/specs/src/worker/messages.json, /errors/20/error.
 */
export function workerMessagesErrorsLimitsRefused(placeholders: {
  readonly model: string;
  readonly source: string;
  readonly status: string;
  readonly message: string;
}): string {
  return `Failed to discover model limits for '${placeholders.model}' from ${placeholders.source}: refused with status ${placeholders.status}: ${placeholders.message}`;
}

/**
 * A request that learns a model's limits that ended with no status and no whole
 * answer, on every asking it was given: `{model}` is the model, and `{source}`
 * what was asked, `said`'s row for the provider.
 *
 * protocol/specs/src/worker/messages.json, /errors/21/error.
 */
export function workerMessagesErrorsLimitsUnanswered(placeholders: {
  readonly model: string;
  readonly source: string;
}): string {
  return `Failed to discover model limits for '${placeholders.model}' from ${placeholders.source}: no whole answer came`;
}

/**
 * A request that learns a model's limits answered without them: `{model}` is
 * the model, and `{source}` what was asked, `said`'s row for the provider. An
 * Ollama's `/api/show` states no context length (WORKER-SERVICE.md M2).
 * Anthropic's Models API states no `max_input_tokens` or no `max_tokens`, or
 * either as null (M5). Google's `models.get` states no `inputTokenLimit` or no
 * `outputTokenLimit` (M6). Together's model list is no array, or has no entry
 * for the model (M8).
 *
 * protocol/specs/src/worker/messages.json, /errors/22/error.
 */
export function workerMessagesErrorsLimitsUnstated(placeholders: {
  readonly model: string;
  readonly source: string;
}): string {
  return `Failed to discover model limits for '${placeholders.model}' from ${placeholders.source}: its answer states none`;
}

/**
 * A yield job for a media type the worker does not generate: `{mediaType}` is
 * the job's `outputMediaType`, and `{generatable}` each media type
 * definitions/tables/media_types/registry.ml says is generatable, in its order,
 * joined by ` or `.
 *
 * protocol/specs/src/worker/messages.json, /errors/23/error.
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
 * protocol/specs/src/worker/messages.json, /errors/24/error.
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
 * what the compiler said, which varies, or `said`'s `compile-timed-out` or
 * `compile-outgrew`.
 *
 * protocol/specs/src/worker/messages.json, /errors/25/error.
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
 * varies, or `said`'s `compile-timed-out` or `compile-outgrew`.
 *
 * protocol/specs/src/worker/messages.json, /errors/26/error.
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
 * protocol/specs/src/worker/messages.json, /errors/27/error.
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
 * A provider whose client is made with what the model catalogue says of its
 * model, where the least reasoning effort the catalogue names is one the
 * provider's API has no level for: `{effort}` is the effort, `{model}` the
 * model, and `{called}` is the provider's `called` in
 * definitions/tables/inference/provider_keys.ml.
 *
 * protocol/specs/src/worker/messages.json, /factory/3/refused.
 */
export function workerMessagesFactoryEffortUnsendable(placeholders: {
  readonly effort: string;
  readonly model: string;
  readonly called: string;
}): string {
  return `the model catalogue names ${placeholders.effort} as the least reasoning effort of the model ${placeholders.model}, which ${placeholders.called}'s API has no level for`;
}

/**
 * A provider the implementation makes no client of: `{provider}` is the
 * provider.
 *
 * protocol/specs/src/worker/messages.json, /factory/4/refused.
 */
export function workerMessagesFactoryNotMade(placeholders: {
  readonly provider: string;
}): string {
  return `this implementation makes no client of the provider ${placeholders.provider}`;
}

/**
 * A process that can make no client to send the provider's requests with, as
 * one on a machine with no certificates to trust: `{called}` is the provider's
 * `called` in definitions/tables/inference/provider_keys.ml, and `{why}` is the
 * reason, which varies.
 *
 * protocol/specs/src/worker/messages.json, /factory/5/refused.
 */
export function workerMessagesFactoryUnready(placeholders: {
  readonly called: string;
  readonly why: string;
}): string {
  return `no client can be made to ask ${placeholders.called} with: ${placeholders.why}`;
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
 * An answer given whole, and not as a stream, whose body is not a JSON object,
 * so that it states no text and no reason the model stopped, which is then
 * `unknown`.
 *
 * protocol/specs/src/worker/messages.json, /details/3/detail.
 */
export function workerMessagesDetailsNotAnObject(): string {
  return "the provider's answer is not a JSON object";
}

/**
 * An answer that holds more than the one asked for, none of which is chosen:
 * `{count}` is how many, in decimal digits: a Google answer's candidates, an
 * OpenAI answer's final texts, or a Together answer's choices.
 *
 * protocol/specs/src/worker/messages.json, /details/4/detail.
 */
export function workerMessagesDetailsSeveral(placeholders: {
  readonly count: string;
}): string {
  return `the reply holds ${placeholders.count} answers, not one`;
}

/**
 * An OpenAI engine's answer that is JSON, and is not an object whose `elements`
 * is an array (WORKER-SERVICE.md D24).
 *
 * protocol/specs/src/worker/messages.json, /details/5/detail.
 */
export function workerMessagesDetailsNoElements(): string {
  return 'the reply is no object whose `elements` is an array';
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
 * A `retryDelay` of `{delay}`, as it was sent, in the `google.rpc.RetryInfo` of
 * a Google refusal's body.
 *
 * protocol/specs/src/worker/messages.json, /waits/2/said.
 */
export function workerMessagesWaitsDelay(placeholders: {
  readonly delay: string;
}): string {
  return `retryDelay: ${placeholders.delay}`;
}

/**
 * What is asked of an Ollama model's limits (WORKER-SERVICE.md M2): the
 * `{source}` of each error of learning them.
 *
 * protocol/specs/src/worker/messages.json, /said/0/said.
 */
export function workerMessagesSaidLimitsFromOllama(): string {
  return "Ollama's /api/show";
}

/**
 * What is asked of an Anthropic model's limits (WORKER-SERVICE.md M5): the
 * `{source}` of each error of learning them.
 *
 * protocol/specs/src/worker/messages.json, /said/1/said.
 */
export function workerMessagesSaidLimitsFromAnthropic(): string {
  return 'the Models API';
}

/**
 * What is asked of a Google model's limits (WORKER-SERVICE.md M6): the
 * `{source}` of each error of learning them.
 *
 * protocol/specs/src/worker/messages.json, /said/2/said.
 */
export function workerMessagesSaidLimitsFromGoogle(): string {
  return "Google's models.get";
}

/**
 * What is asked of a Together model's limits (WORKER-SERVICE.md M8): the
 * `{source}` of each error of learning them.
 *
 * protocol/specs/src/worker/messages.json, /said/3/said.
 */
export function workerMessagesSaidLimitsFromTogether(): string {
  return "Together's model list";
}

/**
 * A PDF's source whose compile was ended for its time (Y19), in the place of
 * what the compiler says of one it refuses, wherever that is said: `{seconds}`
 * is `pdfCompileTimeoutMs` in definitions/tables/client/timing.ml, in seconds,
 * in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /said/4/said.
 */
export function workerMessagesSaidCompileTimedOut(placeholders: {
  readonly seconds: string;
}): string {
  return `error: the source was still compiling after ${placeholders.seconds} seconds and was stopped. Look for a loop that runs too long`;
}

/**
 * A PDF's source whose compile was ended for the memory it took or for how much
 * it wrote, or that ended by itself before it had said whether the source
 * compiles (Y19), in the place of what the compiler says of one it refuses,
 * wherever that is said.
 *
 * protocol/specs/src/worker/messages.json, /said/5/said.
 */
export function workerMessagesSaidCompileOutgrew(): string {
  return 'error: compiling the source took more memory, or wrote more, than a compile may, and it was stopped. Look for a loop that builds too much';
}

/**
 * The withheld answer's `stop_details.category` is a text that is not empty, as
 * an Anthropic one's can be: `{category}` is that text. It is null or absent
 * where the refusal maps to no category the provider names.
 *
 * protocol/specs/src/worker/messages.json, /stopDetails/0/said.
 */
export function workerMessagesStopDetailsCategory(placeholders: {
  readonly category: string;
}): string {
  return ` (${placeholders.category})`;
}

/**
 * What a Google engine's provider withheld it withheld for its prompt: the
 * answer's `promptFeedback` states a `blockReason`.
 *
 * protocol/specs/src/worker/messages.json, /stopDetails/1/said.
 */
export function workerMessagesStopDetailsPromptBlocked(): string {
  return ' (the prompt was blocked)';
}

/**
 * The provider explains why in a text that is not empty: `{explanation}` is
 * that text. It is an Anthropic answer's `stop_details.explanation`, a Google
 * candidate's `finishMessage`, the `refusal` of an OpenAI answer's part of that
 * `type`, or the `error.message` of an OpenAI answer that failed or of an
 * `error` event in an Anthropic stream.
 *
 * protocol/specs/src/worker/messages.json, /stopDetails/2/said.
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
 * An Ollama engine's answer with no text (`details`' `empty`): `{model}` is the
 * model, and `{stopReason}` why the model stopped, as `unreadable` says it.
 * `thinkingChars` is the length of its `thinking` in code points, or null where
 * it carries none.
 *
 * protocol/specs/src/worker/messages.json, /logged/4/fields/model.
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
 * protocol/specs/src/worker/messages.json, /logged/4/fields/stopReason.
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
 * protocol/specs/src/worker/messages.json, /logged/5/fields/model.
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
 * protocol/specs/src/worker/messages.json, /logged/5/fields/textLength.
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
 * protocol/specs/src/worker/messages.json, /logged/5/fields/stopReason.
 */
export function workerMessagesLoggedOllamaAnsweredFieldsStopReason(placeholders: {
  readonly stopReason: string;
}): string {
  return `${placeholders.stopReason}`;
}

/**
 * A generation of text on an engine of any provider but Ollama, before it is
 * asked (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model,
 * `{promptLength}` the prompt's length in code points, and `{maxTokens}` the
 * tokens asked for, each number in decimal digits. `temperature` is the
 * temperature the caller asked for, whether or not it is sent.
 *
 * protocol/specs/src/worker/messages.json, /logged/6/fields/model.
 */
export function workerMessagesLoggedAskedFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * A generation of text on an engine of any provider but Ollama, before it is
 * asked (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model,
 * `{promptLength}` the prompt's length in code points, and `{maxTokens}` the
 * tokens asked for, each number in decimal digits. `temperature` is the
 * temperature the caller asked for, whether or not it is sent.
 *
 * protocol/specs/src/worker/messages.json, /logged/6/fields/promptLength.
 */
export function workerMessagesLoggedAskedFieldsPromptLength(placeholders: {
  readonly promptLength: string;
}): string {
  return `${placeholders.promptLength}`;
}

/**
 * A generation of text on an engine of any provider but Ollama, before it is
 * asked (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model,
 * `{promptLength}` the prompt's length in code points, and `{maxTokens}` the
 * tokens asked for, each number in decimal digits. `temperature` is the
 * temperature the caller asked for, whether or not it is sent.
 *
 * protocol/specs/src/worker/messages.json, /logged/6/fields/maxTokens.
 */
export function workerMessagesLoggedAskedFieldsMaxTokens(placeholders: {
  readonly maxTokens: string;
}): string {
  return `${placeholders.maxTokens}`;
}

/**
 * A generation of an array of objects on an engine of any provider but Ollama,
 * once its model is known to hold a reply to a schema (F13) and before it is
 * asked (D20, D23): `{model}` is the model, `{promptLength}` the prompt's
 * length in code points, and `{maxTokens}` the tokens asked for, each number in
 * decimal digits. `temperature` is the temperature the caller asked for,
 * whether or not it is sent.
 *
 * protocol/specs/src/worker/messages.json, /logged/7/fields/model.
 */
export function workerMessagesLoggedAskedStructuredFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * A generation of an array of objects on an engine of any provider but Ollama,
 * once its model is known to hold a reply to a schema (F13) and before it is
 * asked (D20, D23): `{model}` is the model, `{promptLength}` the prompt's
 * length in code points, and `{maxTokens}` the tokens asked for, each number in
 * decimal digits. `temperature` is the temperature the caller asked for,
 * whether or not it is sent.
 *
 * protocol/specs/src/worker/messages.json, /logged/7/fields/promptLength.
 */
export function workerMessagesLoggedAskedStructuredFieldsPromptLength(placeholders: {
  readonly promptLength: string;
}): string {
  return `${placeholders.promptLength}`;
}

/**
 * A generation of an array of objects on an engine of any provider but Ollama,
 * once its model is known to hold a reply to a schema (F13) and before it is
 * asked (D20, D23): `{model}` is the model, `{promptLength}` the prompt's
 * length in code points, and `{maxTokens}` the tokens asked for, each number in
 * decimal digits. `temperature` is the temperature the caller asked for,
 * whether or not it is sent.
 *
 * protocol/specs/src/worker/messages.json, /logged/7/fields/maxTokens.
 */
export function workerMessagesLoggedAskedStructuredFieldsMaxTokens(placeholders: {
  readonly maxTokens: string;
}): string {
  return `${placeholders.maxTokens}`;
}

/**
 * A generation of text answered, whether asked for as a stream or not, on an
 * engine of any provider but Ollama: `{model}` is the model, `{textLength}` the
 * text's length in code points, in decimal digits, and `{stopReason}` why the
 * model stopped, as `unreadable` says it. `providerRequestId` is what the
 * provider names the answer by: an Anthropic answer's `request-id` header, an
 * OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a
 * Together answer's `id`; or null where it has none.
 *
 * protocol/specs/src/worker/messages.json, /logged/8/fields/model.
 */
export function workerMessagesLoggedAnsweredFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * A generation of text answered, whether asked for as a stream or not, on an
 * engine of any provider but Ollama: `{model}` is the model, `{textLength}` the
 * text's length in code points, in decimal digits, and `{stopReason}` why the
 * model stopped, as `unreadable` says it. `providerRequestId` is what the
 * provider names the answer by: an Anthropic answer's `request-id` header, an
 * OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a
 * Together answer's `id`; or null where it has none.
 *
 * protocol/specs/src/worker/messages.json, /logged/8/fields/textLength.
 */
export function workerMessagesLoggedAnsweredFieldsTextLength(placeholders: {
  readonly textLength: string;
}): string {
  return `${placeholders.textLength}`;
}

/**
 * A generation of text answered, whether asked for as a stream or not, on an
 * engine of any provider but Ollama: `{model}` is the model, `{textLength}` the
 * text's length in code points, in decimal digits, and `{stopReason}` why the
 * model stopped, as `unreadable` says it. `providerRequestId` is what the
 * provider names the answer by: an Anthropic answer's `request-id` header, an
 * OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a
 * Together answer's `id`; or null where it has none.
 *
 * protocol/specs/src/worker/messages.json, /logged/8/fields/stopReason.
 */
export function workerMessagesLoggedAnsweredFieldsStopReason(placeholders: {
  readonly stopReason: string;
}): string {
  return `${placeholders.stopReason}`;
}

/**
 * A generation of an array of objects answered with one, on an engine of any
 * provider but Ollama: `{model}` is the model, `{items}` how many objects it
 * holds, in decimal digits, and `{stopReason}` why the model stopped, as
 * `unreadable` says it. `providerRequestId` is what the provider names the
 * answer by: an Anthropic answer's `request-id` header, an OpenAI answer's
 * `x-request-id` header, a Google answer's `responseId`, or a Together answer's
 * `id`; or null where it has none.
 *
 * protocol/specs/src/worker/messages.json, /logged/9/fields/model.
 */
export function workerMessagesLoggedAnsweredStructuredFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * A generation of an array of objects answered with one, on an engine of any
 * provider but Ollama: `{model}` is the model, `{items}` how many objects it
 * holds, in decimal digits, and `{stopReason}` why the model stopped, as
 * `unreadable` says it. `providerRequestId` is what the provider names the
 * answer by: an Anthropic answer's `request-id` header, an OpenAI answer's
 * `x-request-id` header, a Google answer's `responseId`, or a Together answer's
 * `id`; or null where it has none.
 *
 * protocol/specs/src/worker/messages.json, /logged/9/fields/items.
 */
export function workerMessagesLoggedAnsweredStructuredFieldsItems(placeholders: {
  readonly items: string;
}): string {
  return `${placeholders.items}`;
}

/**
 * A generation of an array of objects answered with one, on an engine of any
 * provider but Ollama: `{model}` is the model, `{items}` how many objects it
 * holds, in decimal digits, and `{stopReason}` why the model stopped, as
 * `unreadable` says it. `providerRequestId` is what the provider names the
 * answer by: an Anthropic answer's `request-id` header, an OpenAI answer's
 * `x-request-id` header, a Google answer's `responseId`, or a Together answer's
 * `id`; or null where it has none.
 *
 * protocol/specs/src/worker/messages.json, /logged/9/fields/stopReason.
 */
export function workerMessagesLoggedAnsweredStructuredFieldsStopReason(placeholders: {
  readonly stopReason: string;
}): string {
  return `${placeholders.stopReason}`;
}

/**
 * An Anthropic engine's answer with no text block, or an empty one (`details`'
 * `empty`): `{model}` is the model, and `{stopReason}` why the model stopped,
 * as `unreadable` says it. `contentTypes` is the `type` of each block of its
 * `content`, in order.
 *
 * protocol/specs/src/worker/messages.json, /logged/10/fields/model.
 */
export function workerMessagesLoggedAnthropicEmptyFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An Anthropic engine's answer with no text block, or an empty one (`details`'
 * `empty`): `{model}` is the model, and `{stopReason}` why the model stopped,
 * as `unreadable` says it. `contentTypes` is the `type` of each block of its
 * `content`, in order.
 *
 * protocol/specs/src/worker/messages.json, /logged/10/fields/stopReason.
 */
export function workerMessagesLoggedAnthropicEmptyFieldsStopReason(placeholders: {
  readonly stopReason: string;
}): string {
  return `${placeholders.stopReason}`;
}

/**
 * A Google engine's answer with no text but the model's thoughts, or none
 * (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the
 * model stopped, as `unreadable` says it. `thoughtsTokens` is the answer's
 * `thoughtsTokenCount`, or null where it states none.
 *
 * protocol/specs/src/worker/messages.json, /logged/11/fields/model.
 */
export function workerMessagesLoggedGoogleEmptyFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * A Google engine's answer with no text but the model's thoughts, or none
 * (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the
 * model stopped, as `unreadable` says it. `thoughtsTokens` is the answer's
 * `thoughtsTokenCount`, or null where it states none.
 *
 * protocol/specs/src/worker/messages.json, /logged/11/fields/stopReason.
 */
export function workerMessagesLoggedGoogleEmptyFieldsStopReason(placeholders: {
  readonly stopReason: string;
}): string {
  return `${placeholders.stopReason}`;
}

/**
 * An OpenAI engine's answer with no final text, or an empty one (`details`'
 * `empty`): `{model}` is the model, and `{stopReason}` why the model stopped,
 * as `unreadable` says it. `outputTypes` is the `type` of each item of its
 * `output`, in order.
 *
 * protocol/specs/src/worker/messages.json, /logged/12/fields/model.
 */
export function workerMessagesLoggedOpenaiEmptyFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An OpenAI engine's answer with no final text, or an empty one (`details`'
 * `empty`): `{model}` is the model, and `{stopReason}` why the model stopped,
 * as `unreadable` says it. `outputTypes` is the `type` of each item of its
 * `output`, in order.
 *
 * protocol/specs/src/worker/messages.json, /logged/12/fields/stopReason.
 */
export function workerMessagesLoggedOpenaiEmptyFieldsStopReason(placeholders: {
  readonly stopReason: string;
}): string {
  return `${placeholders.stopReason}`;
}

/**
 * A Together engine's answer with no `content`, or an empty one (`details`'
 * `empty`): `{model}` is the model, and `{stopReason}` why the model stopped,
 * as `unreadable` says it. `thinkingChars` is the length of its `reasoning`, or
 * of its `reasoning_content`, in code points, or null where it carries neither.
 *
 * protocol/specs/src/worker/messages.json, /logged/13/fields/model.
 */
export function workerMessagesLoggedTogetherEmptyFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * A Together engine's answer with no `content`, or an empty one (`details`'
 * `empty`): `{model}` is the model, and `{stopReason}` why the model stopped,
 * as `unreadable` says it. `thinkingChars` is the length of its `reasoning`, or
 * of its `reasoning_content`, in code points, or null where it carries neither.
 *
 * protocol/specs/src/worker/messages.json, /logged/13/fields/stopReason.
 */
export function workerMessagesLoggedTogetherEmptyFieldsStopReason(placeholders: {
  readonly stopReason: string;
}): string {
  return `${placeholders.stopReason}`;
}

/**
 * A Together engine's answer that carries a `reasoning` or a
 * `reasoning_content` although it was asked with `reasoning.enabled` false,
 * said once for the answer: `{model}` is the model, and `{thinkingChars}` its
 * length in code points, in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/14/fields/model.
 */
export function workerMessagesLoggedTogetherThinkingFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * A Together engine's answer that carries a `reasoning` or a
 * `reasoning_content` although it was asked with `reasoning.enabled` false,
 * said once for the answer: `{model}` is the model, and `{thinkingChars}` its
 * length in code points, in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/14/fields/thinkingChars.
 */
export function workerMessagesLoggedTogetherThinkingFieldsThinkingChars(placeholders: {
  readonly thinkingChars: string;
}): string {
  return `${placeholders.thinkingChars}`;
}

/**
 * A Together model whose entry in the model list states no context length, so
 * that its window is the model catalogue's (WORKER-SERVICE.md M8): `{model}` is
 * the model, and `{contextTokens}` that window, in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/15/fields/model.
 */
export function workerMessagesLoggedTogetherWindowFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * A Together model whose entry in the model list states no context length, so
 * that its window is the model catalogue's (WORKER-SERVICE.md M8): `{model}` is
 * the model, and `{contextTokens}` that window, in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/15/fields/contextTokens.
 */
export function workerMessagesLoggedTogetherWindowFieldsContextTokens(placeholders: {
  readonly contextTokens: string;
}): string {
  return `${placeholders.contextTokens}`;
}

/**
 * A generation the provider refused, once it is not to be asked again
 * (`refused`): `{provider}` is the provider, `{model}` the model, `{status}`
 * the status, in decimal digits, and `{message}` what `refused` fills its
 * `{message}` with.
 *
 * protocol/specs/src/worker/messages.json, /logged/16/fields/provider.
 */
export function workerMessagesLoggedGenerationRefusedFieldsProvider(placeholders: {
  readonly provider: string;
}): string {
  return `${placeholders.provider}`;
}

/**
 * A generation the provider refused, once it is not to be asked again
 * (`refused`): `{provider}` is the provider, `{model}` the model, `{status}`
 * the status, in decimal digits, and `{message}` what `refused` fills its
 * `{message}` with.
 *
 * protocol/specs/src/worker/messages.json, /logged/16/fields/model.
 */
export function workerMessagesLoggedGenerationRefusedFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * A generation the provider refused, once it is not to be asked again
 * (`refused`): `{provider}` is the provider, `{model}` the model, `{status}`
 * the status, in decimal digits, and `{message}` what `refused` fills its
 * `{message}` with.
 *
 * protocol/specs/src/worker/messages.json, /logged/16/fields/status.
 */
export function workerMessagesLoggedGenerationRefusedFieldsStatus(placeholders: {
  readonly status: string;
}): string {
  return `${placeholders.status}`;
}

/**
 * A generation the provider refused, once it is not to be asked again
 * (`refused`): `{provider}` is the provider, `{model}` the model, `{status}`
 * the status, in decimal digits, and `{message}` what `refused` fills its
 * `{message}` with.
 *
 * protocol/specs/src/worker/messages.json, /logged/16/fields/said.
 */
export function workerMessagesLoggedGenerationRefusedFieldsSaid(placeholders: {
  readonly message: string;
}): string {
  return `${placeholders.message}`;
}

/**
 * A generation that ended with no status and no whole answer, once it is not to
 * be asked again (`generation-unanswered`): `{provider}` is the provider, and
 * `{model}` the model. `reason` is the failure's words and those of what caused
 * it.
 *
 * protocol/specs/src/worker/messages.json, /logged/17/fields/provider.
 */
export function workerMessagesLoggedGenerationUnansweredFieldsProvider(placeholders: {
  readonly provider: string;
}): string {
  return `${placeholders.provider}`;
}

/**
 * A generation that ended with no status and no whole answer, once it is not to
 * be asked again (`generation-unanswered`): `{provider}` is the provider, and
 * `{model}` the model. `reason` is the failure's words and those of what caused
 * it.
 *
 * protocol/specs/src/worker/messages.json, /logged/17/fields/model.
 */
export function workerMessagesLoggedGenerationUnansweredFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * A generation the provider answered as failed (`generation-failed`):
 * `{provider}` is the provider, `{model}` the model, and `{code}` the code it
 * states, or `unknown` where it states none.
 *
 * protocol/specs/src/worker/messages.json, /logged/18/fields/provider.
 */
export function workerMessagesLoggedGenerationFailedFieldsProvider(placeholders: {
  readonly provider: string;
}): string {
  return `${placeholders.provider}`;
}

/**
 * A generation the provider answered as failed (`generation-failed`):
 * `{provider}` is the provider, `{model}` the model, and `{code}` the code it
 * states, or `unknown` where it states none.
 *
 * protocol/specs/src/worker/messages.json, /logged/18/fields/model.
 */
export function workerMessagesLoggedGenerationFailedFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * A generation the provider answered as failed (`generation-failed`):
 * `{provider}` is the provider, `{model}` the model, and `{code}` the code it
 * states, or `unknown` where it states none.
 *
 * protocol/specs/src/worker/messages.json, /logged/18/fields/code.
 */
export function workerMessagesLoggedGenerationFailedFieldsCode(placeholders: {
  readonly code: string;
}): string {
  return `${placeholders.code}`;
}

/**
 * An answer given whole, and not as a stream, whose body is not a JSON object
 * (`details`' `not-an-object`): `{provider}` is the provider, and `{model}` the
 * model.
 *
 * protocol/specs/src/worker/messages.json, /logged/19/fields/provider.
 */
export function workerMessagesLoggedNotAnObjectFieldsProvider(placeholders: {
  readonly provider: string;
}): string {
  return `${placeholders.provider}`;
}

/**
 * An answer given whole, and not as a stream, whose body is not a JSON object
 * (`details`' `not-an-object`): `{provider}` is the provider, and `{model}` the
 * model.
 *
 * protocol/specs/src/worker/messages.json, /logged/19/fields/model.
 */
export function workerMessagesLoggedNotAnObjectFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An answer that holds more than the one asked for (`details`' `several`):
 * `{provider}` is the provider, `{model}` the model, `{stopReason}` why the
 * model stopped, as `unreadable` says it, and `{count}` how many it holds, in
 * decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/20/fields/provider.
 */
export function workerMessagesLoggedSeveralFieldsProvider(placeholders: {
  readonly provider: string;
}): string {
  return `${placeholders.provider}`;
}

/**
 * An answer that holds more than the one asked for (`details`' `several`):
 * `{provider}` is the provider, `{model}` the model, `{stopReason}` why the
 * model stopped, as `unreadable` says it, and `{count}` how many it holds, in
 * decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/20/fields/model.
 */
export function workerMessagesLoggedSeveralFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An answer that holds more than the one asked for (`details`' `several`):
 * `{provider}` is the provider, `{model}` the model, `{stopReason}` why the
 * model stopped, as `unreadable` says it, and `{count}` how many it holds, in
 * decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/20/fields/stopReason.
 */
export function workerMessagesLoggedSeveralFieldsStopReason(placeholders: {
  readonly stopReason: string;
}): string {
  return `${placeholders.stopReason}`;
}

/**
 * An answer that holds more than the one asked for (`details`' `several`):
 * `{provider}` is the provider, `{model}` the model, `{stopReason}` why the
 * model stopped, as `unreadable` says it, and `{count}` how many it holds, in
 * decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/20/fields/answers.
 */
export function workerMessagesLoggedSeveralFieldsAnswers(placeholders: {
  readonly count: string;
}): string {
  return `${placeholders.count}`;
}

/**
 * An answer the provider withheld (`withheld`): `{model}` is the model, and
 * `{reason}` the provider's word for why, as `withheld` fills it. `category` is
 * an Anthropic answer's `stop_details.category`, or null where it states none
 * or is another provider's.
 *
 * protocol/specs/src/worker/messages.json, /logged/21/fields/model.
 */
export function workerMessagesLoggedWithheldFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An answer the provider withheld (`withheld`): `{model}` is the model, and
 * `{reason}` the provider's word for why, as `withheld` fills it. `category` is
 * an Anthropic answer's `stop_details.category`, or null where it states none
 * or is another provider's.
 *
 * protocol/specs/src/worker/messages.json, /logged/21/fields/stopReason.
 */
export function workerMessagesLoggedWithheldFieldsStopReason(placeholders: {
  readonly reason: string;
}): string {
  return `${placeholders.reason}`;
}

/**
 * An answer asked for as an array of objects that has a text and cannot be read
 * as one (`unreadable`): `{model}` is the model, `{textLength}` the length of
 * its text in code points, in decimal digits, and `{stopReason}` why the model
 * stopped, as `unreadable` says it. `reason` is the failure's words.
 *
 * protocol/specs/src/worker/messages.json, /logged/22/fields/model.
 */
export function workerMessagesLoggedUnreadableFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * An answer asked for as an array of objects that has a text and cannot be read
 * as one (`unreadable`): `{model}` is the model, `{textLength}` the length of
 * its text in code points, in decimal digits, and `{stopReason}` why the model
 * stopped, as `unreadable` says it. `reason` is the failure's words.
 *
 * protocol/specs/src/worker/messages.json, /logged/22/fields/textLength.
 */
export function workerMessagesLoggedUnreadableFieldsTextLength(placeholders: {
  readonly textLength: string;
}): string {
  return `${placeholders.textLength}`;
}

/**
 * An answer asked for as an array of objects that has a text and cannot be read
 * as one (`unreadable`): `{model}` is the model, `{textLength}` the length of
 * its text in code points, in decimal digits, and `{stopReason}` why the model
 * stopped, as `unreadable` says it. `reason` is the failure's words.
 *
 * protocol/specs/src/worker/messages.json, /logged/22/fields/stopReason.
 */
export function workerMessagesLoggedUnreadableFieldsStopReason(placeholders: {
  readonly stopReason: string;
}): string {
  return `${placeholders.stopReason}`;
}

/**
 * An engine whose limits could not be learned, and are not stated
 * (WORKER-SERVICE.md M3, LIBRARIAN.md § Limits): `{provider}` is its provider
 * and `{model}` its model. `reason` is the failure's words.
 *
 * protocol/specs/src/worker/messages.json, /logged/23/fields/engine.
 */
export function workerMessagesLoggedLimitsUnlearnedFieldsEngine(placeholders: {
  readonly provider: string;
  readonly model: string;
}): string {
  return `${placeholders.provider} ${placeholders.model}`;
}

/**
 * An engine left out of a limits answer because its limits were not learned in
 * time (LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its
 * model, and `{budgetMs}` is `inferenceLimitsTimeoutMs` of
 * definitions/tables/client/timing.ml, in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/24/fields/engine.
 */
export function workerMessagesLoggedLimitsLateFieldsEngine(placeholders: {
  readonly provider: string;
  readonly model: string;
}): string {
  return `${placeholders.provider} ${placeholders.model}`;
}

/**
 * An engine left out of a limits answer because its limits were not learned in
 * time (LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its
 * model, and `{budgetMs}` is `inferenceLimitsTimeoutMs` of
 * definitions/tables/client/timing.ml, in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/24/fields/budgetMs.
 */
export function workerMessagesLoggedLimitsLateFieldsBudgetMs(placeholders: {
  readonly budgetMs: string;
}): string {
  return `${placeholders.budgetMs}`;
}

/**
 * Requests a service never read, because it fell behind the stream that carries
 * them, where it answers limits (LIBRARIAN.md § Limits): `{missed}` is how
 * many, in decimal digits. Which they were is not known, so none is answered,
 * and each asker's own wait ends its request.
 *
 * protocol/specs/src/worker/messages.json, /logged/25/fields/missed.
 */
export function workerMessagesLoggedLimitsMissedFieldsMissed(placeholders: {
  readonly missed: string;
}): string {
  return `${placeholders.missed}`;
}

/**
 * A limits answer the bus did not take, after which the service goes on
 * answering: `{operation}` is the request's channel, `match:limits-requested`
 * or `gather:limits-requested`. `error` is the failure's words.
 *
 * protocol/specs/src/worker/messages.json, /logged/26/fields/operation.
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
 * protocol/specs/src/worker/messages.json, /logged/27/fields/attempt.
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
 * protocol/specs/src/worker/messages.json, /logged/28/fields/citations.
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
 * protocol/specs/src/worker/messages.json, /logged/29/fields/citedResourceId.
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
 * decline's, or `other-content`, or the failure's words where the text could
 * not be made, added or read.
 *
 * protocol/specs/src/worker/messages.json, /logged/30/fields/jobId.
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
 * decline's, or `other-content`, or the failure's words where the text could
 * not be made, added or read.
 *
 * protocol/specs/src/worker/messages.json, /logged/30/fields/resourceId.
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
 * decline's, or `other-content`, or the failure's words where the text could
 * not be made, added or read.
 *
 * protocol/specs/src/worker/messages.json, /logged/30/fields/citations.
 */
export function workerMessagesLoggedPdfTextAbsentFieldsCitations(placeholders: {
  readonly citations: string;
}): string {
  return `${placeholders.citations}`;
}

/**
 * A process that reads a file for its text ended before its answer was whole,
 * or was ended, and is started again (WORKER-SERVICE.md W6): `{program}` is its
 * program's name, `{jobId}` the job, and `{resourceId}` the resource. `error`
 * is how it ended.
 *
 * protocol/specs/src/worker/messages.json, /logged/31/fields/program.
 */
export function workerMessagesLoggedReaderEndedFieldsProgram(placeholders: {
  readonly program: string;
}): string {
  return `${placeholders.program}`;
}

/**
 * A process that reads a file for its text ended before its answer was whole,
 * or was ended, and is started again (WORKER-SERVICE.md W6): `{program}` is its
 * program's name, `{jobId}` the job, and `{resourceId}` the resource. `error`
 * is how it ended.
 *
 * protocol/specs/src/worker/messages.json, /logged/31/fields/jobId.
 */
export function workerMessagesLoggedReaderEndedFieldsJobId(placeholders: {
  readonly jobId: string;
}): string {
  return `${placeholders.jobId}`;
}

/**
 * A process that reads a file for its text ended before its answer was whole,
 * or was ended, and is started again (WORKER-SERVICE.md W6): `{program}` is its
 * program's name, `{jobId}` the job, and `{resourceId}` the resource. `error`
 * is how it ended.
 *
 * protocol/specs/src/worker/messages.json, /logged/31/fields/resourceId.
 */
export function workerMessagesLoggedReaderEndedFieldsResourceId(placeholders: {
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
 * protocol/specs/src/worker/messages.json, /logged/32/fields/jobId.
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
 * protocol/specs/src/worker/messages.json, /logged/32/fields/resourceId.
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
 * protocol/specs/src/worker/messages.json, /logged/32/fields/citedResourceId.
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
 * protocol/specs/src/worker/messages.json, /logged/32/fields/landedPage.
 */
export function workerMessagesLoggedCitationUnfoundFieldsLandedPage(placeholders: {
  readonly landedPage: string;
}): string {
  return `${placeholders.landedPage}`;
}

/**
 * A claim, or a list of the workers, refused for any reason but `none-pending`
 * (P3): `{domain}` is the knowledge base's domain. `code` is the refusal's code
 * as the SDK says it, or null where the refusal was the worker's own, and
 * `refusal` what it said.
 *
 * protocol/specs/src/worker/messages.json, /logged/33/fields/domain.
 */
export function workerMessagesLoggedClaimDeclinedFieldsDomain(placeholders: {
  readonly domain: string;
}): string {
  return `${placeholders.domain}`;
}

/**
 * A stop asked for of the job an engine holds, as the engine hears of it (Q4):
 * `{jobId}` is the job.
 *
 * protocol/specs/src/worker/messages.json, /logged/34/fields/jobId.
 */
export function workerMessagesLoggedCancelRequestedFieldsJobId(placeholders: {
  readonly jobId: string;
}): string {
  return `${placeholders.jobId}`;
}

/**
 * What stopped a job's work, or the settling of it (F1): `{jobId}` is the job.
 * `error` is the failure's words, and `failureClass` its class, or null where
 * it has none.
 *
 * protocol/specs/src/worker/messages.json, /logged/35/fields/jobId.
 */
export function workerMessagesLoggedJobFailedFieldsJobId(placeholders: {
  readonly jobId: string;
}): string {
  return `${placeholders.jobId}`;
}

/**
 * An end of a job that the dispatcher did not take, or that nobody answered
 * while the client was open (F1): `{jobId}` is the job. `error` is why, in
 * words.
 *
 * protocol/specs/src/worker/messages.json, /logged/36/fields/jobId.
 */
export function workerMessagesLoggedFailureUnsentFieldsJobId(placeholders: {
  readonly jobId: string;
}): string {
  return `${placeholders.jobId}`;
}

/**
 * A generation ended because it was not answered in its time (F9): `{provider}`
 * is the engine's provider, `{model}` its model, and `{boundMs}`
 * `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal
 * digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/37/fields/provider.
 */
export function workerMessagesLoggedGenerationOutOfTimeFieldsProvider(placeholders: {
  readonly provider: string;
}): string {
  return `${placeholders.provider}`;
}

/**
 * A generation ended because it was not answered in its time (F9): `{provider}`
 * is the engine's provider, `{model}` its model, and `{boundMs}`
 * `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal
 * digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/37/fields/model.
 */
export function workerMessagesLoggedGenerationOutOfTimeFieldsModel(placeholders: {
  readonly model: string;
}): string {
  return `${placeholders.model}`;
}

/**
 * A generation ended because it was not answered in its time (F9): `{provider}`
 * is the engine's provider, `{model}` its model, and `{boundMs}`
 * `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal
 * digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/37/fields/label.
 */
export function workerMessagesLoggedGenerationOutOfTimeFieldsLabel(placeholders: {
  readonly provider: string;
  readonly model: string;
}): string {
  return `${placeholders.provider}:${placeholders.model}`;
}

/**
 * A generation ended because it was not answered in its time (F9): `{provider}`
 * is the engine's provider, `{model}` its model, and `{boundMs}`
 * `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal
 * digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/37/fields/boundMs.
 */
export function workerMessagesLoggedGenerationOutOfTimeFieldsBoundMs(placeholders: {
  readonly boundMs: string;
}): string {
  return `${placeholders.boundMs}`;
}

/**
 * A piece that is asked about again in halves (F6, F7): `{depth}` is how many
 * halvings make a half, `1` for a half of a piece of the text, `{pieceChars}`
 * the piece's length in code points, and `{size}` the size its halves are cut
 * at, in tokens, each in decimal digits. `error` is why, in words.
 *
 * protocol/specs/src/worker/messages.json, /logged/38/fields/depth.
 */
export function workerMessagesLoggedPieceHalvedFieldsDepth(placeholders: {
  readonly depth: string;
}): string {
  return `${placeholders.depth}`;
}

/**
 * A piece that is asked about again in halves (F6, F7): `{depth}` is how many
 * halvings make a half, `1` for a half of a piece of the text, `{pieceChars}`
 * the piece's length in code points, and `{size}` the size its halves are cut
 * at, in tokens, each in decimal digits. `error` is why, in words.
 *
 * protocol/specs/src/worker/messages.json, /logged/38/fields/pieceChars.
 */
export function workerMessagesLoggedPieceHalvedFieldsPieceChars(placeholders: {
  readonly pieceChars: string;
}): string {
  return `${placeholders.pieceChars}`;
}

/**
 * A piece that is asked about again in halves (F6, F7): `{depth}` is how many
 * halvings make a half, `1` for a half of a piece of the text, `{pieceChars}`
 * the piece's length in code points, and `{size}` the size its halves are cut
 * at, in tokens, each in decimal digits. `error` is why, in words.
 *
 * protocol/specs/src/worker/messages.json,
 * /logged/38/fields/nextChunkSizeTokens.
 */
export function workerMessagesLoggedPieceHalvedFieldsNextChunkSizeTokens(placeholders: {
  readonly size: string;
}): string {
  return `${placeholders.size}`;
}

/**
 * A piece that cannot be cut smaller, whose answer was cut off and which is
 * asked about once more (F5): `{pieceChars}` is its length in code points, and
 * `{pieceTokens}` its tokens (D3), each in decimal digits. `error` is why, in
 * words.
 *
 * protocol/specs/src/worker/messages.json, /logged/39/fields/pieceChars.
 */
export function workerMessagesLoggedPieceAskedAgainFieldsPieceChars(placeholders: {
  readonly pieceChars: string;
}): string {
  return `${placeholders.pieceChars}`;
}

/**
 * A piece that cannot be cut smaller, whose answer was cut off and which is
 * asked about once more (F5): `{pieceChars}` is its length in code points, and
 * `{pieceTokens}` its tokens (D3), each in decimal digits. `error` is why, in
 * words.
 *
 * protocol/specs/src/worker/messages.json, /logged/39/fields/pieceTokens.
 */
export function workerMessagesLoggedPieceAskedAgainFieldsPieceTokens(placeholders: {
  readonly pieceTokens: string;
}): string {
  return `${placeholders.pieceTokens}`;
}

/**
 * A piece that cannot be cut smaller, whose extraction is taken to have missed
 * mentions and is kept all the same (K5): `{pieceChars}` is its length in code
 * points, `{pieceTokens}` its tokens (D3), and `{mentions}` how many mentions
 * it found, each in decimal digits. `error` says what was found and what was
 * counted.
 *
 * protocol/specs/src/worker/messages.json, /logged/40/fields/pieceChars.
 */
export function workerMessagesLoggedPieceKeptFieldsPieceChars(placeholders: {
  readonly pieceChars: string;
}): string {
  return `${placeholders.pieceChars}`;
}

/**
 * A piece that cannot be cut smaller, whose extraction is taken to have missed
 * mentions and is kept all the same (K5): `{pieceChars}` is its length in code
 * points, `{pieceTokens}` its tokens (D3), and `{mentions}` how many mentions
 * it found, each in decimal digits. `error` says what was found and what was
 * counted.
 *
 * protocol/specs/src/worker/messages.json, /logged/40/fields/pieceTokens.
 */
export function workerMessagesLoggedPieceKeptFieldsPieceTokens(placeholders: {
  readonly pieceTokens: string;
}): string {
  return `${placeholders.pieceTokens}`;
}

/**
 * A piece that cannot be cut smaller, whose extraction is taken to have missed
 * mentions and is kept all the same (K5): `{pieceChars}` is its length in code
 * points, `{pieceTokens}` its tokens (D3), and `{mentions}` how many mentions
 * it found, each in decimal digits. `error` says what was found and what was
 * counted.
 *
 * protocol/specs/src/worker/messages.json, /logged/40/fields/salvaged.
 */
export function workerMessagesLoggedPieceKeptFieldsSalvaged(placeholders: {
  readonly mentions: string;
}): string {
  return `${placeholders.mentions}`;
}

/**
 * An entity type of a linking job, before its first piece is asked about (K4):
 * `{entityType}` is the type, `{textLength}` the text's length in code points,
 * `{size}` the size its pieces open at, `{ceiling}` the most that size may
 * become (D7), and `{output}` the tokens an answer is given (D3, D21), each
 * number in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/41/fields/entityTypes.
 */
export function workerMessagesLoggedExtractionAskedFieldsEntityTypes(placeholders: {
  readonly entityType: string;
}): string {
  return `${placeholders.entityType}`;
}

/**
 * An entity type of a linking job, before its first piece is asked about (K4):
 * `{entityType}` is the type, `{textLength}` the text's length in code points,
 * `{size}` the size its pieces open at, `{ceiling}` the most that size may
 * become (D7), and `{output}` the tokens an answer is given (D3, D21), each
 * number in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/41/fields/chars.
 */
export function workerMessagesLoggedExtractionAskedFieldsChars(placeholders: {
  readonly textLength: string;
}): string {
  return `${placeholders.textLength}`;
}

/**
 * An entity type of a linking job, before its first piece is asked about (K4):
 * `{entityType}` is the type, `{textLength}` the text's length in code points,
 * `{size}` the size its pieces open at, `{ceiling}` the most that size may
 * become (D7), and `{output}` the tokens an answer is given (D3, D21), each
 * number in decimal digits.
 *
 * protocol/specs/src/worker/messages.json,
 * /logged/41/fields/openingChunkSizeTokens.
 */
export function workerMessagesLoggedExtractionAskedFieldsOpeningChunkSizeTokens(placeholders: {
  readonly size: string;
}): string {
  return `${placeholders.size}`;
}

/**
 * An entity type of a linking job, before its first piece is asked about (K4):
 * `{entityType}` is the type, `{textLength}` the text's length in code points,
 * `{size}` the size its pieces open at, `{ceiling}` the most that size may
 * become (D7), and `{output}` the tokens an answer is given (D3, D21), each
 * number in decimal digits.
 *
 * protocol/specs/src/worker/messages.json,
 * /logged/41/fields/ceilingChunkSizeTokens.
 */
export function workerMessagesLoggedExtractionAskedFieldsCeilingChunkSizeTokens(placeholders: {
  readonly ceiling: string;
}): string {
  return `${placeholders.ceiling}`;
}

/**
 * An entity type of a linking job, before its first piece is asked about (K4):
 * `{entityType}` is the type, `{textLength}` the text's length in code points,
 * `{size}` the size its pieces open at, `{ceiling}` the most that size may
 * become (D7), and `{output}` the tokens an answer is given (D3, D21), each
 * number in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/41/fields/outputBudget.
 */
export function workerMessagesLoggedExtractionAskedFieldsOutputBudget(placeholders: {
  readonly output: string;
}): string {
  return `${placeholders.output}`;
}

/**
 * An extraction's answer, whatever is then made of it (K4): `{at}` is where its
 * piece of the text starts, `{textLength}` the text's length, `{size}` the size
 * the piece was cut at, in tokens, `{pieceChars}` the length of what was asked
 * about, the piece or a half of it, and `{items}` how many elements the answer
 * holds, each in decimal digits, and each length and place in code points.
 *
 * protocol/specs/src/worker/messages.json, /logged/42/fields/at.
 */
export function workerMessagesLoggedExtractionAnsweredFieldsAt(placeholders: {
  readonly at: string;
}): string {
  return `${placeholders.at}`;
}

/**
 * An extraction's answer, whatever is then made of it (K4): `{at}` is where its
 * piece of the text starts, `{textLength}` the text's length, `{size}` the size
 * the piece was cut at, in tokens, `{pieceChars}` the length of what was asked
 * about, the piece or a half of it, and `{items}` how many elements the answer
 * holds, each in decimal digits, and each length and place in code points.
 *
 * protocol/specs/src/worker/messages.json, /logged/42/fields/totalChars.
 */
export function workerMessagesLoggedExtractionAnsweredFieldsTotalChars(placeholders: {
  readonly textLength: string;
}): string {
  return `${placeholders.textLength}`;
}

/**
 * An extraction's answer, whatever is then made of it (K4): `{at}` is where its
 * piece of the text starts, `{textLength}` the text's length, `{size}` the size
 * the piece was cut at, in tokens, `{pieceChars}` the length of what was asked
 * about, the piece or a half of it, and `{items}` how many elements the answer
 * holds, each in decimal digits, and each length and place in code points.
 *
 * protocol/specs/src/worker/messages.json, /logged/42/fields/chunkSizeTokens.
 */
export function workerMessagesLoggedExtractionAnsweredFieldsChunkSizeTokens(placeholders: {
  readonly size: string;
}): string {
  return `${placeholders.size}`;
}

/**
 * An extraction's answer, whatever is then made of it (K4): `{at}` is where its
 * piece of the text starts, `{textLength}` the text's length, `{size}` the size
 * the piece was cut at, in tokens, `{pieceChars}` the length of what was asked
 * about, the piece or a half of it, and `{items}` how many elements the answer
 * holds, each in decimal digits, and each length and place in code points.
 *
 * protocol/specs/src/worker/messages.json, /logged/42/fields/pieceChars.
 */
export function workerMessagesLoggedExtractionAnsweredFieldsPieceChars(placeholders: {
  readonly pieceChars: string;
}): string {
  return `${placeholders.pieceChars}`;
}

/**
 * An extraction's answer, whatever is then made of it (K4): `{at}` is where its
 * piece of the text starts, `{textLength}` the text's length, `{size}` the size
 * the piece was cut at, in tokens, `{pieceChars}` the length of what was asked
 * about, the piece or a half of it, and `{items}` how many elements the answer
 * holds, each in decimal digits, and each length and place in code points.
 *
 * protocol/specs/src/worker/messages.json, /logged/42/fields/items.
 */
export function workerMessagesLoggedExtractionAnsweredFieldsItems(placeholders: {
  readonly items: string;
}): string {
  return `${placeholders.items}`;
}

/**
 * A count that failed, and so checked nothing (K6): `{pieceChars}` is the
 * length of its piece in code points, in decimal digits. `error` is why, in
 * words.
 *
 * protocol/specs/src/worker/messages.json, /logged/43/fields/pieceChars.
 */
export function workerMessagesLoggedCountFailedFieldsPieceChars(placeholders: {
  readonly pieceChars: string;
}): string {
  return `${placeholders.pieceChars}`;
}

/**
 * A count whose answer answers no count, and so checked nothing (K6):
 * `{pieceChars}` is the length of its piece in code points, and `{elements}`
 * how many elements the answer holds, each in decimal digits, and
 * `{stopReason}` why the model stopped, as `unreadable` says it.
 *
 * protocol/specs/src/worker/messages.json, /logged/44/fields/pieceChars.
 */
export function workerMessagesLoggedCountUnansweredFieldsPieceChars(placeholders: {
  readonly pieceChars: string;
}): string {
  return `${placeholders.pieceChars}`;
}

/**
 * A count whose answer answers no count, and so checked nothing (K6):
 * `{pieceChars}` is the length of its piece in code points, and `{elements}`
 * how many elements the answer holds, each in decimal digits, and
 * `{stopReason}` why the model stopped, as `unreadable` says it.
 *
 * protocol/specs/src/worker/messages.json, /logged/44/fields/stopReason.
 */
export function workerMessagesLoggedCountUnansweredFieldsStopReason(placeholders: {
  readonly stopReason: string;
}): string {
  return `${placeholders.stopReason}`;
}

/**
 * A count whose answer answers no count, and so checked nothing (K6):
 * `{pieceChars}` is the length of its piece in code points, and `{elements}`
 * how many elements the answer holds, each in decimal digits, and
 * `{stopReason}` why the model stopped, as `unreadable` says it.
 *
 * protocol/specs/src/worker/messages.json, /logged/44/fields/elements.
 */
export function workerMessagesLoggedCountUnansweredFieldsElements(placeholders: {
  readonly elements: string;
}): string {
  return `${placeholders.elements}`;
}

/**
 * A commenting or a tagging job's answer, read (D8): `{motivation}` is the
 * job's motivation, `{proposals}` how many of the answer's elements are
 * proposals, and `{elements}` how many it holds, each number in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/45/fields/motivation.
 */
export function workerMessagesLoggedProposalsReadFieldsMotivation(placeholders: {
  readonly motivation: string;
}): string {
  return `${placeholders.motivation}`;
}

/**
 * A commenting or a tagging job's answer, read (D8): `{motivation}` is the
 * job's motivation, `{proposals}` how many of the answer's elements are
 * proposals, and `{elements}` how many it holds, each number in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/45/fields/proposals.
 */
export function workerMessagesLoggedProposalsReadFieldsProposals(placeholders: {
  readonly proposals: string;
}): string {
  return `${placeholders.proposals}`;
}

/**
 * A commenting or a tagging job's answer, read (D8): `{motivation}` is the
 * job's motivation, `{proposals}` how many of the answer's elements are
 * proposals, and `{elements}` how many it holds, each number in decimal digits.
 *
 * protocol/specs/src/worker/messages.json, /logged/45/fields/elements.
 */
export function workerMessagesLoggedProposalsReadFieldsElements(placeholders: {
  readonly elements: string;
}): string {
  return `${placeholders.elements}`;
}

/**
 * A mention of another entity type than the one asked for (K4): `{exact}` is
 * its text as the model quoted it, and `{entityType}` the type the model gave
 * it.
 *
 * protocol/specs/src/worker/messages.json, /logged/47/fields/text.
 */
export function workerMessagesLoggedMentionOfAnotherTypeFieldsText(placeholders: {
  readonly exact: string;
}): string {
  return `${placeholders.exact}`;
}

/**
 * A mention of another entity type than the one asked for (K4): `{exact}` is
 * its text as the model quoted it, and `{entityType}` the type the model gave
 * it.
 *
 * protocol/specs/src/worker/messages.json, /logged/47/fields/entityType.
 */
export function workerMessagesLoggedMentionOfAnotherTypeFieldsEntityType(placeholders: {
  readonly entityType: string;
}): string {
  return `${placeholders.entityType}`;
}

/**
 * A mention whose text is nowhere in the resource (D8): `{exact}` is its text
 * as the model quoted it, and `{entityType}` its type.
 *
 * protocol/specs/src/worker/messages.json, /logged/48/fields/text.
 */
export function workerMessagesLoggedMentionUnfoundFieldsText(placeholders: {
  readonly exact: string;
}): string {
  return `${placeholders.exact}`;
}

/**
 * A mention whose text is nowhere in the resource (D8): `{exact}` is its text
 * as the model quoted it, and `{entityType}` its type.
 *
 * protocol/specs/src/worker/messages.json, /logged/48/fields/entityType.
 */
export function workerMessagesLoggedMentionUnfoundFieldsEntityType(placeholders: {
  readonly entityType: string;
}): string {
  return `${placeholders.entityType}`;
}

/**
 * A proposal of a highlighting, a commenting or an assessing job whose text is
 * nowhere in the resource (D8): `{motivation}` is the job's motivation, and
 * `{exact}` the text as the model quoted it.
 *
 * protocol/specs/src/worker/messages.json, /logged/49/fields/motivation.
 */
export function workerMessagesLoggedProposalUnfoundFieldsMotivation(placeholders: {
  readonly motivation: string;
}): string {
  return `${placeholders.motivation}`;
}

/**
 * A proposal of a highlighting, a commenting or an assessing job whose text is
 * nowhere in the resource (D8): `{motivation}` is the job's motivation, and
 * `{exact}` the text as the model quoted it.
 *
 * protocol/specs/src/worker/messages.json, /logged/49/fields/text.
 */
export function workerMessagesLoggedProposalUnfoundFieldsText(placeholders: {
  readonly exact: string;
}): string {
  return `${placeholders.exact}`;
}

/**
 * A proposal of a tagging job whose text is nowhere in the resource (D8):
 * `{category}` is the category asked for, and `{exact}` the text as the model
 * quoted it.
 *
 * protocol/specs/src/worker/messages.json, /logged/50/fields/motivation.
 */
export function workerMessagesLoggedTagUnfoundFieldsMotivation(): string {
  return 'tagging';
}

/**
 * A proposal of a tagging job whose text is nowhere in the resource (D8):
 * `{category}` is the category asked for, and `{exact}` the text as the model
 * quoted it.
 *
 * protocol/specs/src/worker/messages.json, /logged/50/fields/category.
 */
export function workerMessagesLoggedTagUnfoundFieldsCategory(placeholders: {
  readonly category: string;
}): string {
  return `${placeholders.category}`;
}

/**
 * A proposal of a tagging job whose text is nowhere in the resource (D8):
 * `{category}` is the category asked for, and `{exact}` the text as the model
 * quoted it.
 *
 * protocol/specs/src/worker/messages.json, /logged/50/fields/text.
 */
export function workerMessagesLoggedTagUnfoundFieldsText(placeholders: {
  readonly exact: string;
}): string {
  return `${placeholders.exact}`;
}

/**
 * A span whose place may not be the one the model meant (D8): `{label}` is what
 * it is, as `xynolog.detection.anchors` counts it under `detection.label`
 * (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as
 * the model quoted it, and `{anchorMethod}` how its place was found,
 * `first-of-many` or `fuzzy-match`
 * (definitions/tables/annotations/reconcile_cases.ml).
 *
 * protocol/specs/src/worker/messages.json, /logged/51/fields/label.
 */
export function workerMessagesLoggedAnchoredInDoubtFieldsLabel(placeholders: {
  readonly label: string;
}): string {
  return `${placeholders.label}`;
}

/**
 * A span whose place may not be the one the model meant (D8): `{label}` is what
 * it is, as `xynolog.detection.anchors` counts it under `detection.label`
 * (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as
 * the model quoted it, and `{anchorMethod}` how its place was found,
 * `first-of-many` or `fuzzy-match`
 * (definitions/tables/annotations/reconcile_cases.ml).
 *
 * protocol/specs/src/worker/messages.json, /logged/51/fields/text.
 */
export function workerMessagesLoggedAnchoredInDoubtFieldsText(placeholders: {
  readonly exact: string;
}): string {
  return `${placeholders.exact}`;
}

/**
 * A span whose place may not be the one the model meant (D8): `{label}` is what
 * it is, as `xynolog.detection.anchors` counts it under `detection.label`
 * (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as
 * the model quoted it, and `{anchorMethod}` how its place was found,
 * `first-of-many` or `fuzzy-match`
 * (definitions/tables/annotations/reconcile_cases.ml).
 *
 * protocol/specs/src/worker/messages.json, /logged/51/fields/anchorMethod.
 */
export function workerMessagesLoggedAnchoredInDoubtFieldsAnchorMethod(placeholders: {
  readonly anchorMethod: string;
}): string {
  return `${placeholders.anchorMethod}`;
}

/**
 * A yield job whose `task` is none of the `tasks` of
 * definitions/tables/worker/generation_choices.ml, and is the instruction its
 * prompt gives, as it is written (Y2): `{task}` is the task.
 *
 * protocol/specs/src/worker/messages.json, /logged/52/fields/task.
 */
export function workerMessagesLoggedTaskUnknownFieldsTask(placeholders: {
  readonly task: string;
}): string {
  return `${placeholders.task}`;
}

/**
 * A yield job whose `structure` is not empty and none of the `structures` of
 * definitions/tables/worker/generation_choices.ml, and is what its prompt asks
 * the document to be organized as, as it is written (Y2): `{structure}` is the
 * structure.
 *
 * protocol/specs/src/worker/messages.json, /logged/53/fields/structure.
 */
export function workerMessagesLoggedStructureUnknownFieldsStructure(placeholders: {
  readonly structure: string;
}): string {
  return `${placeholders.structure}`;
}

/**
 * A citation of a resource the context did not show (Y4): `{resourceId}` is the
 * id the model wrote.
 *
 * protocol/specs/src/worker/messages.json, /logged/54/fields/resourceId.
 */
export function workerMessagesLoggedCitationUnshownFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A citation of a resource the context showed, by an annotation it did not
 * (Y4): `{resourceId}` is the resource, and `{annotationId}` the annotation's
 * id as the model wrote it.
 *
 * protocol/specs/src/worker/messages.json, /logged/55/fields/resourceId.
 */
export function workerMessagesLoggedCitationAnnotationUnshownFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A citation of a resource the context showed, by an annotation it did not
 * (Y4): `{resourceId}` is the resource, and `{annotationId}` the annotation's
 * id as the model wrote it.
 *
 * protocol/specs/src/worker/messages.json, /logged/55/fields/annotationId.
 */
export function workerMessagesLoggedCitationAnnotationUnshownFieldsAnnotationId(placeholders: {
  readonly annotationId: string;
}): string {
  return `${placeholders.annotationId}`;
}

/**
 * A mark without a claim whose source the context named only by its id (Y4):
 * `{resourceId}` is the source.
 *
 * protocol/specs/src/worker/messages.json, /logged/56/fields/resourceId.
 */
export function workerMessagesLoggedCitationUnnamedFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A citation that comes to the annotation another of the document's citations
 * made, as where a claim names one source twice (Y7): `{resourceId}` is the
 * resource it cites.
 *
 * protocol/specs/src/worker/messages.json, /logged/57/fields/resourceId.
 */
export function workerMessagesLoggedCitationRepeatedFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A citation of an annotation that was not to be read when the citations were
 * made, so that its body names the cited resource alone (Y7): `{resourceId}` is
 * the resource, and `{annotationId}` the annotation. `reason` is the failure's
 * words.
 *
 * protocol/specs/src/worker/messages.json, /logged/58/fields/resourceId.
 */
export function workerMessagesLoggedCitationPassageUnreadFieldsResourceId(placeholders: {
  readonly resourceId: string;
}): string {
  return `${placeholders.resourceId}`;
}

/**
 * A citation of an annotation that was not to be read when the citations were
 * made, so that its body names the cited resource alone (Y7): `{resourceId}` is
 * the resource, and `{annotationId}` the annotation. `reason` is the failure's
 * words.
 *
 * protocol/specs/src/worker/messages.json, /logged/58/fields/annotationId.
 */
export function workerMessagesLoggedCitationPassageUnreadFieldsAnnotationId(placeholders: {
  readonly annotationId: string;
}): string {
  return `${placeholders.annotationId}`;
}

/**
 * A document whose `storageUri` does not end in its media type's `extension`
 * (definitions/tables/media_types/registry.ml), in capital letters or small
 * (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}`
 * the document's media type, and `{extension}` that extension.
 *
 * protocol/specs/src/worker/messages.json, /logged/59/fields/jobId.
 */
export function workerMessagesLoggedExtensionOfAnotherFormatFieldsJobId(placeholders: {
  readonly jobId: string;
}): string {
  return `${placeholders.jobId}`;
}

/**
 * A document whose `storageUri` does not end in its media type's `extension`
 * (definitions/tables/media_types/registry.ml), in capital letters or small
 * (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}`
 * the document's media type, and `{extension}` that extension.
 *
 * protocol/specs/src/worker/messages.json, /logged/59/fields/storageUri.
 */
export function workerMessagesLoggedExtensionOfAnotherFormatFieldsStorageUri(placeholders: {
  readonly storageUri: string;
}): string {
  return `${placeholders.storageUri}`;
}

/**
 * A document whose `storageUri` does not end in its media type's `extension`
 * (definitions/tables/media_types/registry.ml), in capital letters or small
 * (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}`
 * the document's media type, and `{extension}` that extension.
 *
 * protocol/specs/src/worker/messages.json, /logged/59/fields/format.
 */
export function workerMessagesLoggedExtensionOfAnotherFormatFieldsFormat(placeholders: {
  readonly mediaType: string;
}): string {
  return `${placeholders.mediaType}`;
}

/**
 * A document whose `storageUri` does not end in its media type's `extension`
 * (definitions/tables/media_types/registry.ml), in capital letters or small
 * (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}`
 * the document's media type, and `{extension}` that extension.
 *
 * protocol/specs/src/worker/messages.json, /logged/59/fields/expectedExtension.
 */
export function workerMessagesLoggedExtensionOfAnotherFormatFieldsExpectedExtension(placeholders: {
  readonly extension: string;
}): string {
  return `${placeholders.extension}`;
}
