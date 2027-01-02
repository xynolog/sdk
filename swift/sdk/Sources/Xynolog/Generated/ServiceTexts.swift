// Generated from the services' tables of protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/service_texts/swift.ml)
import Foundation

/// Each kind of derived file, by its name. One kind of file the Archivist makes of the record and can make again, as definitions/tables/archivist/derived.ml lists them. Each is JSON indented by two spaces. Its whole path from the state directory, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/derived.json, /files/view/path.
public func archivistDerivedFilesViewPath(shard: String, resourceId: String) -> String {
  return ["resources/", shard, "/", resourceId, ".json"].joined()
}

/// Each kind of derived file, by its name. One kind of file the Archivist makes of the record and can make again, as definitions/tables/archivist/derived.ml lists them. Each is JSON indented by two spaces. Its whole path from the state directory, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/derived.json, /files/storageUri/path.
public func archivistDerivedFilesStorageUriPath(shard: String, uriHash: String) -> String {
  return ["projections/storage-uri/", shard, "/", uriHash, ".json"].joined()
}

/// Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/layout.json, /files/inference/path.
public func archivistLayoutFilesInferencePath(inferenceName: String) -> String {
  return [".xyno/stack/inference/", inferenceName, ".yaml"].joined()
}

/// Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/layout.json, /files/resourceEvents/path.
public func archivistLayoutFilesResourceEventsPath(
  shard: String, resourceId: String, eventFile: String
) -> String {
  return [".xyno/resources/", shard, "/", resourceId, "/", eventFile].joined()
}

/// Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/layout.json, /files/vocabularyEvents/path.
public func archivistLayoutFilesVocabularyEventsPath(eventFile: String) -> String {
  return [".xyno/vocabulary/", eventFile].joined()
}

/// Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/layout.json, /files/principalEvents/path.
public func archivistLayoutFilesPrincipalEventsPath(
  shard: String, didHash: String, eventFile: String
) -> String {
  return [".xyno/principals/", shard, "/", didHash, "/", eventFile].joined()
}

/// Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/layout.json, /files/conversationEvents/path.
public func archivistLayoutFilesConversationEventsPath(
  shard: String, conversationId: String, eventFile: String
) -> String {
  return [".xyno/conversations/", shard, "/", conversationId, "/", eventFile].joined()
}

/// Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/layout.json, /files/message/path.
public func archivistLayoutFilesMessagePath(
  shard: String, conversationId: String, resourceId: String
) -> String {
  return [".xyno/conversations/", shard, "/", conversationId, "/", resourceId].joined()
}

/// Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/layout.json, /files/givenText/path.
public func archivistLayoutFilesGivenTextPath(contentChecksum: String) -> String {
  return [".xyno/conversations/given/", contentChecksum].joined()
}

/// Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/layout.json, /files/anchoredText/path.
public func archivistLayoutFilesAnchoredTextPath(
  shard: String, resourceId: String, contentChecksum: String
) -> String {
  return [".xyno/resources/", shard, "/", resourceId, "/", contentChecksum, ".json"].joined()
}

/// Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A resource's stream. The stream's name: what follows the knowledge base's DID and a `/` in a link to what it is of.
///
/// protocol/specs/src/archivist/layout.json, /streams/resource/name.
public func archivistLayoutStreamsResourceName(resourceId: String) -> String {
  return ["resources/", resourceId].joined()
}

/// Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A resource's stream. Its directory, from the root of the working tree.
///
/// protocol/specs/src/archivist/layout.json, /streams/resource/directory.
public func archivistLayoutStreamsResourceDirectory(shard: String, resourceId: String) -> String {
  return [".xyno/resources/", shard, "/", resourceId].joined()
}

/// Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A person's stream, or an agent's. The stream's name, as a resource's is.
///
/// protocol/specs/src/archivist/layout.json, /streams/principal/name.
public func archivistLayoutStreamsPrincipalName(principalDid: String) -> String {
  return ["principals/", principalDid].joined()
}

/// Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A person's stream, or an agent's. Its directory, from the root of the working tree.
///
/// protocol/specs/src/archivist/layout.json, /streams/principal/directory.
public func archivistLayoutStreamsPrincipalDirectory(shard: String, didHash: String) -> String {
  return [".xyno/principals/", shard, "/", didHash].joined()
}

/// Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A conversation's stream. Its directory also holds the files of the conversation's messages, each named by its resource's id, which is no event file's name. The stream's name, as a resource's is.
///
/// protocol/specs/src/archivist/layout.json, /streams/conversation/name.
public func archivistLayoutStreamsConversationName(conversationId: String) -> String {
  return ["conversations/", conversationId].joined()
}

/// Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A conversation's stream. Its directory also holds the files of the conversation's messages, each named by its resource's id, which is no event file's name. Its directory, from the root of the working tree.
///
/// protocol/specs/src/archivist/layout.json, /streams/conversation/directory.
public func archivistLayoutStreamsConversationDirectory(shard: String, conversationId: String)
  -> String
{
  return [".xyno/conversations/", shard, "/", conversationId].joined()
}

/// The files of a stream. A file's name, `{number}` its number in `digits` decimal digits.
///
/// protocol/specs/src/archivist/layout.json, /eventFile/name.
public func archivistLayoutEventFileName(number: UInt) -> String {
  return ["events-", String(format: "%06lu", number), ".jsonl"].joined()
}

/// The working tree commits no project file, so it declares no `site.domain` (step 3).
///
/// protocol/specs/src/archivist/messages.json, /boot/0/refusal.
public func archivistMessagesBootNoProjectFile() -> String {
  return
    "The knowledge base commits no .xyno/config.yaml, so declares no site.domain: it is the identity this knowledge base acts under, and the audience it accepts tokens for"
}

/// The tree holds an event file, one named as `eventFile` in definitions/tables/archivist/layout.ml says, somewhere in the knowledge base's folder where no stream is (step 3): `{root}` is the document's `root`, and `{file}` the file's path from it, `/`-separated. Of several, any one is named.
///
/// protocol/specs/src/archivist/messages.json, /boot/1/refusal.
public func archivistMessagesBootMisplacedEvents(root: String, file: String) -> String {
  return [
    "The knowledge base at ", root, " holds events where no log is kept, in ", file,
    ". Nothing was changed. Move that log to its place, or delete it, and start again.",
  ].joined()
}

/// The project file says `git.sync` is true, and git cannot be run in the root or says it is not inside a work tree (step 6): `{root}` is the document's `root`, and `{why}` git's or the system's reason, which varies.
///
/// protocol/specs/src/archivist/messages.json, /boot/2/refusal.
public func archivistMessagesBootNotACheckout(root: String, why: String) -> String {
  return [
    "The knowledge base's project file says git.sync is true, and ", root,
    " is not a git checkout (", why, "). Make it one (git init), or set git.sync to false.",
  ].joined()
}

/// The gateway does not answer its protected-resource metadata (step 5): `{gateway}` is the document's `gatewayUrl`, and `{reason}` why, which varies.
///
/// protocol/specs/src/archivist/messages.json, /boot/3/refusal.
public func archivistMessagesBootGatewaySilent(gateway: String, reason: String) -> String {
  return [
    "The gateway at ", gateway,
    " did not say which knowledge base it serves (/.well-known/oauth-protected-resource): ", reason,
  ].joined()
}

/// The gateway serves another knowledge base than the tree (step 5): `{gateway}` is the document's `gatewayUrl`, `{served}` the `resource` its metadata names, `{root}` the document's `root`, `{tree}` the tree's audience (`https://<domain>`, each `:` written `/`), and `{did}` the tree's DID.
///
/// protocol/specs/src/archivist/messages.json, /boot/4/refusal.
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

/// Any other reply that cannot be sent, once the transport gives up, but a `mark:commit-ok`, which is logged and not answered (ARCHIVIST.md § Commands): `{why}` is why, which varies.
///
/// protocol/specs/src/archivist/messages.json, /unsent/1/message.
public func archivistMessagesUnsentNotSent(why: String) -> String {
  return ["The answer could not be sent: ", why].joined()
}

/// A command that has one of `jobId` and `attempt` and not the other.
///
/// protocol/specs/src/archivist/messages.json, /refusals/0/message.
public func archivistMessagesRefusalsJobHalfCited(channel: String) -> String {
  return [channel, " refused: a write for a job names both `jobId` and `attempt`"].joined()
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

/// A command citing a job that its sender was not the last to take: `{jobId}` is the cited job, `{holder}` the `holder` of its last `job:assigned`, and `{writer}` the command's sender.
///
/// protocol/specs/src/archivist/messages.json, /refusals/2/message.
public func archivistMessagesRefusalsNotTheHolder(
  channel: String, jobId: String, holder: String, writer: String
) -> String {
  return [
    channel, " refused: job ", jobId, "'s recorded holder is ", holder, ", not the writer ", writer,
  ].joined()
}

/// A command citing an attempt of its sender's that is not the job's last, or is over: `{attempt}` is the attempt, and `{jobId}` the cited job.
///
/// protocol/specs/src/archivist/messages.json, /refusals/3/message.
public func archivistMessagesRefusalsAttemptNotOpen(channel: String, attempt: String, jobId: String)
  -> String
{
  return [channel, " refused: attempt ", attempt, " of job ", jobId, " is not open"].joined()
}

/// A command that writes what the cited job is not for (ARCHIVIST.md § What a job is for): `{jobId}` is the cited job, and `{resourceId}` the resource the command writes on, or, for `yield:create`, names in `generatedFrom`.
///
/// protocol/specs/src/archivist/messages.json, /refusals/4/message.
public func archivistMessagesRefusalsJobNotForThis(
  channel: String, jobId: String, resourceId: String
) -> String {
  return [channel, " refused: job ", jobId, " does not ask for this of ", resourceId].joined()
}

/// A command citing a job that has made its resource, and that would record another than the one there: `{jobId}` is the cited job, and `{resourceId}` the resource it made.
///
/// protocol/specs/src/archivist/messages.json, /refusals/5/message.
public func archivistMessagesRefusalsJobMadeAnother(
  channel: String, jobId: String, resourceId: String
) -> String {
  return [
    channel, " refused: job ", jobId, " has made ", resourceId,
    ", from other fields or other content",
  ].joined()
}

/// An annotation whose target is not the resource the command names: `{source}` is the target's, and `{resourceId}` the command's.
///
/// protocol/specs/src/archivist/messages.json, /refusals/6/message.
public func archivistMessagesRefusalsAnnotationElsewhere(
  channel: String, source: String, resourceId: String
) -> String {
  return [
    channel, " refused: an annotation is recorded on the resource it targets, ", source,
    ", and not on ", resourceId,
  ].joined()
}

/// A `yield:create` that cites a job and names no `generatedFrom.resourceId`.
///
/// protocol/specs/src/archivist/messages.json, /refusals/7/message.
public func archivistMessagesRefusalsSourcelessCreate() -> String {
  return
    "yield:create refused: a create citing a job must name the source resource its job was assigned on (generatedFrom.resourceId)"
}

/// An annotation that arrives with a member the knowledge base sets: `{member}` is the first it has of `creator`, `generator`, `wasAttributedTo`, `instrument`, in that order, and `{annotationId}` is its `id`. What it was made with is said beside it, in the command's own `instrument`.
///
/// protocol/specs/src/archivist/messages.json, /refusals/8/message.
public func archivistMessagesRefusalsAnnotationWithProvenance(
  channel: String, member: String, annotationId: String
) -> String {
  return [
    channel, " refused: `", member, "` on annotation ", annotationId,
    " is set by the knowledge base, never sent on an annotation",
  ].joined()
}

/// A target whose resource's content cannot be annotated: `{mediaType}` is its media type.
///
/// protocol/specs/src/archivist/messages.json, /refusals/9/message.
public func archivistMessagesRefusalsNotAnnotatable(mediaType: String) -> String {
  return ["\"", mediaType, "\" cannot be annotated"].joined()
}

/// New content at a place the resource's display is not at, or for a resource the record holds no display of: `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /refusals/10/message.
public func archivistMessagesRefusalsUpdateNotTheDisplay(uri: String) -> String {
  return ["The resource's display is not at this storage URI: ", uri].joined()
}

/// A storage URI that does not begin `file://`: `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /refusals/11/message.
public func archivistMessagesRefusalsStorageUriScheme(uri: String) -> String {
  return ["Invalid storage URI (must start with file://): ", uri].joined()
}

/// A storage URI that begins `file://` and either names the working tree's root or has a `..` part: `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /refusals/12/message.
public func archivistMessagesRefusalsStorageUriOutside(uri: String) -> String {
  return ["Invalid storage URI (must name a file inside the working tree): ", uri].joined()
}

/// A storage URI that is neither `storage-uri-scheme`'s nor `storage-uri-outside`'s and has a part that begins `.`, what prints nothing passed over, and is not `.` alone: the event log, the project file and git's own files are in such places. `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /refusals/13/message.
public func archivistMessagesRefusalsStorageUriHidden(uri: String) -> String {
  return ["Invalid storage URI (must not name a hidden file or directory): ", uri].joined()
}

/// A new resource at a place a resource holds, by whatever name of the place, though that resource be archived or its file be gone: `{uri}` is the URI the command names.
///
/// protocol/specs/src/archivist/messages.json, /refusals/14/message.
public func archivistMessagesRefusalsStorageUriTaken(uri: String) -> String {
  return ["Another resource is at this storage URI: ", uri].joined()
}

/// Content registered whose file is not the checksum expected: `{uri}` is the URI, `{expected}` the first 8 characters of the checksum expected, and `{actual}` the first 8 of the file's.
///
/// protocol/specs/src/archivist/messages.json, /refusals/15/message.
public func archivistMessagesRefusalsChecksumMismatch(uri: String, expected: String, actual: String)
  -> String
{
  return [
    "Checksum mismatch for ", uri, ": expected ", expected, "... but got ", actual,
    "...\u{a}The file on disk differs from the recorded checksum. Has it been modified since staging?",
  ].joined()
}

/// Types to add that are not in the vocabulary: `{types}` is each that is not, in the order the command names them, joined by `, `.
///
/// protocol/specs/src/archivist/messages.json, /refusals/16/message.
public func archivistMessagesRefusalsEntityTypeNotRegistered(types: String) -> String {
  return ["Entity type not registered: ", types].joined()
}

/// A resource with no events; for `mark:create-request`, also one whose view holds no display, so names no media type to annotate; and for `yield:create`, one whose annotation `generatedFrom` names, which the new resource would be linked from.
///
/// protocol/specs/src/archivist/messages.json, /refusals/17/message.
public func archivistMessagesRefusalsResourceNotFound() -> String {
  return "Resource not found"
}

/// An annotation asked for on a resource the Archivist holds no view of: `{resourceId}` is the resource's id.
///
/// protocol/specs/src/archivist/messages.json, /refusals/18/message.
public func archivistMessagesRefusalsAnnotatedResourceNotFound(resourceId: String) -> String {
  return ["Resource ", resourceId, " not found in view storage"].joined()
}

/// An annotation the resource's view does not hold.
///
/// protocol/specs/src/archivist/messages.json, /refusals/19/message.
public func archivistMessagesRefusalsAnnotationNotFound() -> String {
  return "Annotation not found"
}

/// A path outside the working tree.
///
/// protocol/specs/src/archivist/messages.json, /refusals/20/message.
public func archivistMessagesRefusalsPathEscapes() -> String {
  return "path escapes project root"
}

/// A path of the working tree that is not there.
///
/// protocol/specs/src/archivist/messages.json, /refusals/21/message.
public func archivistMessagesRefusalsPathNotFound() -> String {
  return "path not found"
}

/// A token asked for a resource with no view.
///
/// protocol/specs/src/archivist/messages.json, /refusals/22/message.
public func archivistMessagesRefusalsCloneSourceNotFound() -> String {
  return "Resource not found"
}

/// A token asked for a resource whose content is not in the working tree.
///
/// protocol/specs/src/archivist/messages.json, /refusals/23/message.
public func archivistMessagesRefusalsCloneContentNotFound() -> String {
  return "Resource content not found"
}

/// A token the Archivist did not issue, or has forgotten or spent.
///
/// protocol/specs/src/archivist/messages.json, /refusals/24/message.
public func archivistMessagesRefusalsInvalidToken() -> String {
  return "Invalid or expired token"
}

/// A token issued more than fifteen minutes before.
///
/// protocol/specs/src/archivist/messages.json, /refusals/25/message.
public func archivistMessagesRefusalsTokenExpired() -> String {
  return "Token expired"
}

/// A token whose resource is no longer held.
///
/// protocol/specs/src/archivist/messages.json, /refusals/26/message.
public func archivistMessagesRefusalsTokenSourceNotFound() -> String {
  return "Source resource not found"
}

/// A conversation that has no turn: only a turn begins one.
///
/// protocol/specs/src/archivist/messages.json, /refusals/27/message.
public func archivistMessagesRefusalsConversationNotFound() -> String {
  return "Conversation not found"
}

/// A run the conversation does not have: `{runId}` is the run.
///
/// protocol/specs/src/archivist/messages.json, /refusals/28/message.
public func archivistMessagesRefusalsRunNotFound(runId: String) -> String {
  return ["Run ", runId, " is not in the conversation"].joined()
}

/// A turn to come after, to answer or to show from that the conversation does not have: `{turnId}` is the turn. A conversation that has no turn yet has none to come after.
///
/// protocol/specs/src/archivist/messages.json, /refusals/29/message.
public func archivistMessagesRefusalsTurnNotFound(turnId: String) -> String {
  return ["Turn ", turnId, " is not in the conversation"].joined()
}

/// A turn whose message is a resource with no view, or with no display.
///
/// protocol/specs/src/archivist/messages.json, /refusals/30/message.
public func archivistMessagesRefusalsMessageNotFound() -> String {
  return "Resource not found"
}

/// An id the conversation has for something else, or for what another principal sent: `{kind}` is `turn`, `run` or `call`, and `{id}` the id. For `conversation:return-tool` it is a call that has another result. For `conversation:call-tools` it is the first call, in the command's order, whose id its run has, where the command is not the very one recorded; or whose id the command has twice.
///
/// protocol/specs/src/archivist/messages.json, /refusals/31/message.
public func archivistMessagesRefusalsIdTaken(kind: String, id: String) -> String {
  return ["Another ", kind, " is recorded under this id: ", id].joined()
}

/// A run that is over, by its turn or by its end, and whose ending is not this command: `{runId}` is the run.
///
/// protocol/specs/src/archivist/messages.json, /refusals/32/message.
public func archivistMessagesRefusalsRunOver(runId: String) -> String {
  return ["Run ", runId, " is over"].joined()
}

/// A turn made by a run that does not come after the turn the run answers, next or further on: `{turnId}` is the turn the run answers, and `{runId}` the run.
///
/// protocol/specs/src/archivist/messages.json, /refusals/33/message.
public func archivistMessagesRefusalsAnswerElsewhere(turnId: String, runId: String) -> String {
  return ["The turn does not come after turn ", turnId, ", which run ", runId, " answers"].joined()
}

/// A turn to show from that is not the turn the run answers, nor on the way back from it: `{turnId}` is the turn to show from, and `{answersTurnId}` the one the run answers.
///
/// protocol/specs/src/archivist/messages.json, /refusals/34/message.
public func archivistMessagesRefusalsShownElsewhere(turnId: String, answersTurnId: String) -> String
{
  return ["Turn ", turnId, " is not on the way back from turn ", answersTurnId].joined()
}

/// A text the model is given by a resource that is not there, or was made as neither instructions nor tool definitions: `{resourceId}` is the resource.
///
/// protocol/specs/src/archivist/messages.json, /refusals/35/message.
public func archivistMessagesRefusalsNotAGivenText(resourceId: String) -> String {
  return ["Resource ", resourceId, " holds no text given to a model"].joined()
}

/// A result of a call the run did not make: `{callId}` is the call, and `{runId}` the run.
///
/// protocol/specs/src/archivist/messages.json, /refusals/36/message.
public func archivistMessagesRefusalsCallNotFound(runId: String, callId: String) -> String {
  return ["Run ", runId, " made no call ", callId].joined()
}

/// New content for a resource made for a conversation: `{resourceId}` is the resource, and `{madeAs}` what it was made as.
///
/// protocol/specs/src/archivist/messages.json, /refusals/37/message.
public func archivistMessagesRefusalsContentFixed(resourceId: String, madeAs: String) -> String {
  return ["The content of resource ", resourceId, " does not change: it was made as ", madeAs]
    .joined()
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
public func archivistMessagesHttpResourceEventsBadRequest() -> String {
  return "resourceId path segment and integer fromSequence >= 1 are required"
}

/// A read of the stream that failed.
///
/// protocol/specs/src/archivist/messages.json, /http/2/error.
public func archivistMessagesHttpResourceEventsReadFailed() -> String {
  return "event read failed"
}

/// A `fromSequence` that is not an integer of at least 1 in decimal digits.
///
/// protocol/specs/src/archivist/messages.json, /http/3/error.
public func archivistMessagesHttpVocabularyEventsBadRequest() -> String {
  return "integer fromSequence >= 1 is required"
}

/// A read of the stream that failed.
///
/// protocol/specs/src/archivist/messages.json, /http/4/error.
public func archivistMessagesHttpVocabularyEventsReadFailed() -> String {
  return "event read failed"
}

/// A `fromSequence` that is not an integer of at least 1 in decimal digits, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/5/error.
public func archivistMessagesHttpPrincipalEventsBadRequest() -> String {
  return "principalDid path segment and integer fromSequence >= 1 are required"
}

/// A read of the stream that failed.
///
/// protocol/specs/src/archivist/messages.json, /http/6/error.
public func archivistMessagesHttpPrincipalEventsReadFailed() -> String {
  return "event read failed"
}

/// A `fromSequence` that is not an integer of at least 1 in decimal digits, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/7/error.
public func archivistMessagesHttpConversationEventsBadRequest() -> String {
  return "conversationId path segment and integer fromSequence >= 1 are required"
}

/// A read of the stream that failed.
///
/// protocol/specs/src/archivist/messages.json, /http/8/error.
public func archivistMessagesHttpConversationEventsReadFailed() -> String {
  return "event read failed"
}

/// A file missing from the working tree.
///
/// protocol/specs/src/archivist/messages.json, /http/9/error.
public func archivistMessagesHttpContentReadFailed() -> String {
  return "content read failed"
}

/// No view of the resource: `{id}` is the path's id.
///
/// protocol/specs/src/archivist/messages.json, /http/10/error.
public func archivistMessagesHttpContentNoResource(id: String) -> String {
  return ["Resource not found: ", id].joined()
}

/// A view with no display, or one with no storage URI, and a read whose `Accept` does not name `application/ld+json`: `{id}` is the path's id.
///
/// protocol/specs/src/archivist/messages.json, /http/11/error.
public func archivistMessagesHttpContentNoRepresentation(id: String) -> String {
  return ["Resource representation not found: no storageUri for ", id].joined()
}

/// A `checksum` that none of the resource's representations has: `{id}` is the path's id, and `{checksum}` the checksum as it was asked.
///
/// protocol/specs/src/archivist/messages.json, /http/12/error.
public func archivistMessagesHttpContentNoChecksum(id: String, checksum: String) -> String {
  return ["Resource representation not found: ", id, " holds none with checksum ", checksum]
    .joined()
}

/// A read with no `checksum` whose `Accept` allows an anchored text and nothing the resource has, where the text of its display's type is derived and none has been read from its present bytes: `{id}` is the path's id.
///
/// protocol/specs/src/archivist/messages.json, /http/13/error.
public func archivistMessagesHttpContentTextNotYet(id: String) -> String {
  return ["Not acceptable: no anchored text of ", id, " has been read from its present content"]
    .joined()
}

/// Any other read with no `checksum` whose `Accept` allows nothing the resource has: `{id}` is the path's id.
///
/// protocol/specs/src/archivist/messages.json, /http/14/error.
public func archivistMessagesHttpContentNoSuchType(id: String) -> String {
  return ["Not acceptable: ", id, " holds no representation of a media type that Accept allows"]
    .joined()
}

/// A `Range` that is answered 416 by contract/TRANSPORT-HTTP.md § A range of a resource's bytes: `{length}` is how many bytes the representation holds.
///
/// protocol/specs/src/archivist/messages.json, /http/15/error.
public func archivistMessagesHttpContentRangeNotSatisfiable(length: String) -> String {
  return ["Range not satisfiable: the representation holds ", length, " bytes"].joined()
}

/// No view of the resource, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/16/error.
public func archivistMessagesHttpAnnotationsNotFound() -> String {
  return "Resource not found"
}

/// An upload without `Xynolog-Principal`.
///
/// protocol/specs/src/archivist/messages.json, /http/17/error.
public func archivistMessagesHttpUploadUnattributed() -> String {
  return "Xynolog-Principal is required: the record attributes every resource to someone"
}

/// A body that is not `multipart/form-data`.
///
/// protocol/specs/src/archivist/messages.json, /http/18/error.
public func archivistMessagesHttpUploadNotMultipart() -> String {
  return "The body is not multipart/form-data"
}

/// A `format`, the display's or a further file's, whose media type is not one Xynolog knows: `{type}` is the media type.
///
/// protocol/specs/src/archivist/messages.json, /http/19/error.
public func archivistMessagesHttpUploadUnsupportedMedia(type: String) -> String {
  return ["Unsupported media type: ", type].joined()
}

/// An `Idempotency-Key` whose resource was recorded from other fields or other bytes of the display, a copy's key sent with no clone token, or a new resource's sent with one.
///
/// protocol/specs/src/archivist/messages.json, /http/20/error.
public func archivistMessagesHttpUploadKeyReused() -> String {
  return "This Idempotency-Key names a resource recorded from other fields or other bytes"
}

/// An upload that names an annotation it was made for, on a resource with no events.
///
/// protocol/specs/src/archivist/messages.json, /http/21/error.
public func archivistMessagesHttpUploadSourceNotFound() -> String {
  return "Resource not found"
}

/// An upload for a job in an attempt that its sender does not hold or that is over: `{refusal}` is the refusal's message, as `refusals` states it of `yield:create` for `unassigned-job`, `not-the-holder` or `attempt-not-open`.
///
/// protocol/specs/src/archivist/messages.json, /http/22/error.
public func archivistMessagesHttpUploadJobNotHeld(refusal: String) -> String {
  return [refusal].joined()
}

/// An upload that cites a job by one of `jobId` and `attempt`, cites one and names no resource it was made from, or is not what the job is for: `{refusal}` is the refusal's message, as `refusals` states it of `yield:create` for `job-half-cited`, `sourceless-create` or `job-not-for-this`.
///
/// protocol/specs/src/archivist/messages.json, /http/23/error.
public func archivistMessagesHttpUploadJobNotForThis(refusal: String) -> String {
  return [refusal].joined()
}

/// An upload for a job that has made its resource, from other fields or other bytes of the display: `{refusal}` is the refusal's message, as `refusals` states it of `yield:create` for `job-made-another`.
///
/// protocol/specs/src/archivist/messages.json, /http/24/error.
public func archivistMessagesHttpUploadJobMadeAnother(refusal: String) -> String {
  return [refusal].joined()
}

/// Bytes that could not be stored, the display's or a further file's, or a record that could not be written or is refused, a further file's or a link's among them: `{refusal}` says why. For a file that could not be stored it has the file's `storageUri`, and for a refused copy it is as `refusals` states it for `yield:clone-create`.
///
/// protocol/specs/src/archivist/messages.json, /http/25/error.
public func archivistMessagesHttpUploadRefused(refusal: String) -> String {
  return [refusal].joined()
}

/// A file added without `Xynolog-Principal`.
///
/// protocol/specs/src/archivist/messages.json, /http/26/error.
public func archivistMessagesHttpRepresentationUnattributed() -> String {
  return "Xynolog-Principal is required: the record attributes every resource to someone"
}

/// A body that is not `multipart/form-data`.
///
/// protocol/specs/src/archivist/messages.json, /http/27/error.
public func archivistMessagesHttpRepresentationNotMultipart() -> String {
  return "The body is not multipart/form-data"
}

/// A `format` whose media type is not one Xynolog knows: `{type}` is the media type.
///
/// protocol/specs/src/archivist/messages.json, /http/28/error.
public func archivistMessagesHttpRepresentationUnsupportedMedia(type: String) -> String {
  return ["Unsupported media type: ", type].joined()
}

/// An anchored text whose bytes do not unpack, as definitions/tables/text/unpack_cases.ml says: `{why}` is why, which varies.
///
/// protocol/specs/src/archivist/messages.json, /http/29/error.
public func archivistMessagesHttpRepresentationNotAnAnchoredText(why: String) -> String {
  return ["The file is not an anchored text: ", why].joined()
}

/// An anchored text whose upload has one of `jobId` and `attempt` and not the other.
///
/// protocol/specs/src/archivist/messages.json, /http/30/error.
public func archivistMessagesHttpRepresentationTextHalfCited() -> String {
  return "A text for a job names both `jobId` and `attempt`"
}

/// An anchored text citing a job that the resource's log holds no `job:assigned` of, and that did not make the resource: `{jobId}` is the cited job, and `{resourceId}` the resource.
///
/// protocol/specs/src/archivist/messages.json, /http/31/error.
public func archivistMessagesHttpRepresentationTextUnassigned(resourceId: String, jobId: String)
  -> String
{
  return [
    "The log of ", resourceId, " holds no assignment of job ", jobId,
    ", and the job did not make it",
  ].joined()
}

/// An anchored text citing a job that its sender was not the last to take: `{jobId}` is the cited job, `{holder}` the `holder` of its last `job:assigned`, and `{writer}` the upload's sender.
///
/// protocol/specs/src/archivist/messages.json, /http/32/error.
public func archivistMessagesHttpRepresentationTextNotTheHolder(
  jobId: String, holder: String, writer: String
) -> String {
  return ["Job ", jobId, "'s recorded holder is ", holder, ", not ", writer].joined()
}

/// An anchored text citing an attempt of its sender's that is not the job's last, or is over: `{attempt}` is the attempt, and `{jobId}` the cited job.
///
/// protocol/specs/src/archivist/messages.json, /http/33/error.
public func archivistMessagesHttpRepresentationTextAttemptNotOpen(attempt: String, jobId: String)
  -> String
{
  return ["Attempt ", attempt, " of job ", jobId, " is not open"].joined()
}

/// An anchored text citing a job that is not for the text of this resource (ARCHIVIST.md § What a job is for): `{jobId}` is the cited job, and `{resourceId}` the resource.
///
/// protocol/specs/src/archivist/messages.json, /http/34/error.
public func archivistMessagesHttpRepresentationTextOfAnotherJob(jobId: String, resourceId: String)
  -> String
{
  return ["Job ", jobId, " does not ask for the text of ", resourceId].joined()
}

/// An anchored text for a resource whose display has none: `{type}` is the display's media type, or `no display`.
///
/// protocol/specs/src/archivist/messages.json, /http/35/error.
public func archivistMessagesHttpRepresentationTextNotDerived(type: String) -> String {
  return ["This resource's text is not derived: ", type].joined()
}

/// An anchored text whose `contentChecksum` is that of no content the resource's log has given its display.
///
/// protocol/specs/src/archivist/messages.json, /http/36/error.
public func archivistMessagesHttpRepresentationTextOfOtherContent() -> String {
  return "This text was read from content the resource never had"
}

/// An anchored text whose `replaces` is not the checksum of the one its content has, or that has none where its content has one: `{checksum}` is the checksum of the one that content has, or `none`.
///
/// protocol/specs/src/archivist/messages.json, /http/37/error.
public func archivistMessagesHttpRepresentationTextReplaced(checksum: String) -> String {
  return ["This content has another anchored text: ", checksum].joined()
}

/// No view of the resource, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/38/error.
public func archivistMessagesHttpRepresentationNoResource() -> String {
  return "Resource not found"
}

/// Bytes that could not be stored, or a record that is refused: `{refusal}` says why, and has the `storageUri` of a file that could not be stored.
///
/// protocol/specs/src/archivist/messages.json, /http/39/error.
public func archivistMessagesHttpRepresentationRefused(refusal: String) -> String {
  return [refusal].joined()
}

/// A message without `Xynolog-Principal`.
///
/// protocol/specs/src/archivist/messages.json, /http/40/error.
public func archivistMessagesHttpMessageUnattributed() -> String {
  return "Xynolog-Principal is required: the record attributes every resource to someone"
}

/// An id of the path that is not one: `{name}` is the path's parameter, `conversationId` or `turnId`.
///
/// protocol/specs/src/archivist/messages.json, /http/41/error.
public func archivistMessagesHttpMessageNotAnId(name: String) -> String {
  return [name, " is not an id"].joined()
}

/// A body that is not `multipart/form-data`.
///
/// protocol/specs/src/archivist/messages.json, /http/42/error.
public func archivistMessagesHttpMessageNotMultipart() -> String {
  return "The body is not multipart/form-data"
}

/// A `format` whose media type is not one Xynolog knows: `{type}` is the media type.
///
/// protocol/specs/src/archivist/messages.json, /http/43/error.
public func archivistMessagesHttpMessageUnsupportedMedia(type: String) -> String {
  return ["Unsupported media type: ", type].joined()
}

/// A turn the conversation cannot take: `{refusal}` is as `refusals` states it for `yield:add-turn`, where that is `turn-not-found`, `run-not-found`, `run-over` or `answer-elsewhere`.
///
/// protocol/specs/src/archivist/messages.json, /http/44/error.
public func archivistMessagesHttpMessageMisplaced(refusal: String) -> String {
  return [refusal].joined()
}

/// A turn the conversation has, sent by another principal, with other fields or with other bytes: `{turnId}` is the turn. What was sent with the same two ids and recorded without its turn is held to the same.
///
/// protocol/specs/src/archivist/messages.json, /http/45/error.
public func archivistMessagesHttpMessageAnother(turnId: String) -> String {
  return ["Another turn is recorded under this id: ", turnId].joined()
}

/// Bytes that could not be stored, or a record that is refused: `{refusal}` says why.
///
/// protocol/specs/src/archivist/messages.json, /http/46/error.
public func archivistMessagesHttpMessageRefused(refusal: String) -> String {
  return [refusal].joined()
}

/// A text without `Xynolog-Principal`.
///
/// protocol/specs/src/archivist/messages.json, /http/47/error.
public func archivistMessagesHttpGivenUnattributed() -> String {
  return "Xynolog-Principal is required: the record attributes every resource to someone"
}

/// A body that is not `multipart/form-data`.
///
/// protocol/specs/src/archivist/messages.json, /http/48/error.
public func archivistMessagesHttpGivenNotMultipart() -> String {
  return "The body is not multipart/form-data"
}

/// A text that is empty or not UTF-8.
///
/// protocol/specs/src/archivist/messages.json, /http/49/error.
public func archivistMessagesHttpGivenNoText() -> String {
  return "The text is empty, or is not UTF-8"
}

/// Tool definitions that are not JSON.
///
/// protocol/specs/src/archivist/messages.json, /http/50/error.
public func archivistMessagesHttpGivenNotJson() -> String {
  return "The tool definitions are not JSON"
}

/// A text the record holds as the other kind: `{madeAs}` is what it was made as.
///
/// protocol/specs/src/archivist/messages.json, /http/51/error.
public func archivistMessagesHttpGivenMadeOtherwise(madeAs: String) -> String {
  return ["This text is recorded as another kind: ", madeAs].joined()
}

/// A text that could not be stored, or a record that is refused: `{refusal}` says why.
///
/// protocol/specs/src/archivist/messages.json, /http/52/error.
public func archivistMessagesHttpGivenRefused(refusal: String) -> String {
  return [refusal].joined()
}

/// A conversation that has no turn, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/53/error.
public func archivistMessagesHttpConversationReadNotFound() -> String {
  return "Conversation not found"
}

/// A conversation that has no turn, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/54/error.
public func archivistMessagesHttpRunReadNoConversation() -> String {
  return "Conversation not found"
}

/// A run the conversation does not have, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/55/error.
public func archivistMessagesHttpRunReadNotFound() -> String {
  return "Run not found"
}

/// The display, or a further, file whose `format` is the media type of an anchored text, and which is not added as one: `{type}` is the media type.
///
/// protocol/specs/src/archivist/messages.json, /http/56/error.
public func archivistMessagesHttpUploadAnchoredTextType(type: String) -> String {
  return ["This media type is an anchored text's: ", type].joined()
}

/// The display's, or a `representation` part's, `storageUri` that names no place an upload may: `{refusal}` is the refusal's message, as `refusals` states it for `storage-uri-scheme`, `storage-uri-outside` or `storage-uri-hidden`.
///
/// protocol/specs/src/archivist/messages.json, /http/57/error.
public func archivistMessagesHttpUploadPlaceInvalid(refusal: String) -> String {
  return [refusal].joined()
}

/// The display's, or a `representation` part's, `storageUri` where another file is, by whatever name of the place: the storage-uri index has an entry for it, or the working tree has something there that is neither a file of these bytes nor an empty one, or a file or a link to nothing where one of its directories would be. Another file of the same upload that is to be there, inside it or around it, is such a file too. `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /http/58/error.
public func archivistMessagesHttpUploadPlaceTaken(uri: String) -> String {
  return ["Another file is at this storage URI: ", uri].joined()
}

/// The display's, or a `representation` part's, `storageUri` where an empty file is that no resource holds, and the bytes sent are not empty. `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /http/59/error.
public func archivistMessagesHttpUploadPlaceEmpty(uri: String) -> String {
  return ["An empty file is at this storage URI: ", uri].joined()
}

/// A file whose `format` is the media type of an anchored text, and which is not added as one: `{type}` is the media type.
///
/// protocol/specs/src/archivist/messages.json, /http/60/error.
public func archivistMessagesHttpRepresentationAnchoredTextType(type: String) -> String {
  return ["This media type is an anchored text's: ", type].joined()
}

/// A message's file whose `format` is the media type of an anchored text, and which is not added as one: `{type}` is the media type.
///
/// protocol/specs/src/archivist/messages.json, /http/61/error.
public func archivistMessagesHttpMessageAnchoredTextType(type: String) -> String {
  return ["This media type is an anchored text's: ", type].joined()
}

/// A `storageUri` that names no place an upload may: `{refusal}` is the refusal's message, as `refusals` states it for `storage-uri-scheme`, `storage-uri-outside` or `storage-uri-hidden`.
///
/// protocol/specs/src/archivist/messages.json, /http/62/error.
public func archivistMessagesHttpRepresentationPlaceInvalid(refusal: String) -> String {
  return [refusal].joined()
}

/// A `storageUri` where another file is, by whatever name of the place: the storage-uri index has an entry for it, or the working tree has something there that is neither a file of these bytes nor an empty one, or a file or a link to nothing where one of its directories would be. `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /http/63/error.
public func archivistMessagesHttpRepresentationPlaceTaken(uri: String) -> String {
  return ["Another file is at this storage URI: ", uri].joined()
}

/// A `storageUri` where an empty file is that no resource holds, and the bytes sent are not empty. `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /http/64/error.
public func archivistMessagesHttpRepresentationPlaceEmpty(uri: String) -> String {
  return ["An empty file is at this storage URI: ", uri].joined()
}

/// A line of the log that is not an event, found when the views are rebuilt: `{path}` is its event file's path, and `{line}` its line number, counted from 1.
///
/// protocol/specs/src/archivist/messages.json, /logged/0/fields/what.
public func archivistMessagesLoggedNotAnEventFieldsWhat(path: String, line: String) -> String {
  return [path, " line ", line, " is not an event"].joined()
}

/// The first directory in the life of the process that the storage under it cannot flush, as the system says with `EINVAL`: `{directory}` is its path. The Archivist flushes the root when it starts, so each start on such storage logs this.
///
/// protocol/specs/src/archivist/messages.json, /logged/1/fields/directory.
public func archivistMessagesLoggedDirectoryNotFlushedFieldsDirectory(directory: String) -> String {
  return [directory].joined()
}

/// A request with no `_userId`, refused before anything else is looked at: each of these says who asks. The gateway stamps `_userId` on every frame it accepts, so only a frame that reached the bus around it is refused so. `{operation}` is the request's channel.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/0/message.
public func dispatcherMessagesRefusalsWithoutUser(operation: String) -> String {
  return [operation, " missing _userId (gateway injection)"].joined()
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

/// A `yield` job that yields a resource, given parameters GenerationJobParams does not name (check 4): `{params}` is each, in the order the job gives them, joined by `, `.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/3/message.
public func dispatcherMessagesRefusalsYieldParameter(params: String) -> String {
  return ["a yield job takes no parameter ", params].joined()
}

/// A job that no message could carry to its holder, with its `context` and with all it can gain by its end (check 6). And a `job:settle` that says a job is completed, with a result that the job has no room for.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/4/message.
public func dispatcherMessagesRefusalsJobTooLarge() -> String {
  return "The job is too large to be told of"
}

/// A `job:claim` for a worker that takes none of the jobs that wait: a decline, not an error.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/5/message.
public func dispatcherMessagesRefusalsNonePending() -> String {
  return "No pending job matches the claim"
}

/// A `job:claim` for a worker that its account has not registered, or no longer.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/6/message.
public func dispatcherMessagesRefusalsNotRegistered() -> String {
  return "The worker is not registered"
}

/// A request naming a job the queue holds no record of, never created or let go of, or one it keeps no longer and has yet to delete.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/7/message.
public func dispatcherMessagesRefusalsJobNotFound() -> String {
  return "Job not found"
}

/// A `job:settle` that says a job is completed, with the result of another kind of job than it is.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/8/message.
public func dispatcherMessagesRefusalsResultOfAnother() -> String {
  return "The result is another kind of job's"
}

/// The Archivist did not answer in time, or the queue's own store did not: `{who}` is `Archivist` or `queue's store`. Where the Archivist answers that it cannot write, the refusal has this code and the Archivist's words.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/9/message.
public func dispatcherMessagesRefusalsNoAnswerInTime(who: String) -> String {
  return ["The ", who, " did not answer in time"].joined()
}

/// A page of a `job:list-requested` that could not be sent, once the transport gives up: `{why}` is why.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/10/message.
public func dispatcherMessagesRefusalsListNotSent(why: String) -> String {
  return ["The page could not be sent: ", why].joined()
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

/// Its claims beside `iat` and `exp`, each filled as the table says.
///
/// protocol/specs/src/gateway/media-token.json, /claims/checksum.
public func gatewayMediaTokenClaimsChecksum(checksum: String) -> String {
  return [checksum].joined()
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

/// A media token `GET /api/resources/{id}` does not accept: expired, of another knowledge base, of another resource, of another file than the read names or on a read that names none, or not one.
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

/// An upload to a conversation or a turn whose id in the path is not one: `{name}` is the path's parameter, `conversationId` or `turnId`. The Archivist is not asked.
///
/// protocol/specs/src/gateway/messages.json, /messages/8/error.
public func gatewayMessagesMessagesNotAnId(name: String) -> String {
  return [name, " is not an id"].joined()
}

/// An emit on a channel the bus registry does not register: `{channel}` is the one it named.
///
/// protocol/specs/src/gateway/messages.json, /messages/9/error.
public func gatewayMessagesMessagesUnknownChannel(channel: String) -> String {
  return ["Unknown channel: ", channel].joined()
}

/// An emit on a channel no principal may emit through the gateway: one that never leaves a process, or one the gateway publishes itself (the bus registry's `mayEmit`). `{channel}` is the one it named.
///
/// protocol/specs/src/gateway/messages.json, /messages/10/error.
public func gatewayMessagesMessagesNotEmitted(channel: String) -> String {
  return [channel, " is not emitted through the gateway"].joined()
}

/// An emit on a channel only a principal holding a role may emit, by one whose token does not carry it (the bus registry's `mayEmit`): `{channel}` is the channel, and `{role}` the role.
///
/// protocol/specs/src/gateway/messages.json, /messages/11/error.
public func gatewayMessagesMessagesEmitForbidden(role: String, channel: String) -> String {
  return ["Only a principal holding ", role, " may emit ", channel].joined()
}

/// An emit whose payload its channel's schema refuses: `{channel}` is the channel, and `{problems}` each refusal, as `<the JSON Pointer of what is refused, or root>: <the refusal>`, joined by `; `. A member that is missing, or that its object may not have, is refused of the object, and the refusal names the member. Where a schema is one of several, the refusals are those of the one the value says it is. An object says it by the member the schema's `discriminator` names; where that member is missing, or says none of them, that is the one refusal. Any other value says it by what it is and holds: one of the several is ruled out by the value's JSON type, by a member of the value that it has not and another has, and by what a member holds, where it refuses that and another takes it. Where none is left, or more than one, the one refusal is that the value is none of them.
///
/// protocol/specs/src/gateway/messages.json, /messages/12/error.
public func gatewayMessagesMessagesInvalidPayload(channel: String, problems: String) -> String {
  return ["Invalid payload for ", channel, ": ", problems].joined()
}

/// An emit that carries a `correlationId` and no `clientId`: `{channel}` is its channel.
///
/// protocol/specs/src/gateway/messages.json, /messages/13/error.
public func gatewayMessagesMessagesCorrelationWithoutClient(channel: String) -> String {
  return ["clientId is required to emit ", channel, " with a correlationId"].joined()
}

/// A subscription with no global channel and no scoped entry.
///
/// protocol/specs/src/gateway/messages.json, /messages/14/error.
public func gatewayMessagesMessagesNoSubscription() -> String {
  return "At least one global channel or scoped entry is required"
}

/// A subscription whose `scoped` names one scope twice: `{scope}` is that scope.
///
/// protocol/specs/src/gateway/messages.json, /messages/15/error.
public func gatewayMessagesMessagesDuplicateScope(scope: String) -> String {
  return ["duplicate scope \"", scope, "\" in matrix"].joined()
}

/// A path the gateway does not serve, or a method a path it serves does not take.
///
/// protocol/specs/src/gateway/messages.json, /messages/16/error.
public func gatewayMessagesMessagesNotFound() -> String {
  return "Not found"
}

/// A resource the knowledge base does not hold: an `{id}` that is no ResourceId, one the Archivist holds no view of, or one whose bytes the Archivist answers it does not hold the resource of.
///
/// protocol/specs/src/gateway/messages.json, /messages/17/error.
public func gatewayMessagesMessagesResourceNotFound() -> String {
  return "Resource not found"
}

/// A conversation the knowledge base does not hold: a `{conversationId}` that is no ConversationId, or one the Archivist answers it does not hold.
///
/// protocol/specs/src/gateway/messages.json, /messages/18/error.
public func gatewayMessagesMessagesConversationNotFound() -> String {
  return "Conversation not found"
}

/// A run a conversation the knowledge base holds does not have: a `{runId}` that is no RunId, or one the Archivist answers the conversation does not have.
///
/// protocol/specs/src/gateway/messages.json, /messages/19/error.
public func gatewayMessagesMessagesRunNotFound() -> String {
  return "Run not found"
}

/// A resource the knowledge base holds, whose bytes the Archivist answers it does not hold, or which has no representation with the `checksum` asked for.
///
/// protocol/specs/src/gateway/messages.json, /messages/20/error.
public func gatewayMessagesMessagesRepresentationNotFound() -> String {
  return "Resource representation not found"
}

/// An emit whose `correlationId` another client has claimed: `{correlationId}` is it.
///
/// protocol/specs/src/gateway/messages.json, /messages/21/error.
public func gatewayMessagesMessagesCorrelationClaimed(correlationId: String) -> String {
  return ["correlationId ", correlationId, " is already claimed"].joined()
}

/// A body larger than its operation's `maxBodyBytes`, which `{maxBodyBytes}` is.
///
/// protocol/specs/src/gateway/messages.json, /messages/22/error.
public func gatewayMessagesMessagesTooLarge(maxBodyBytes: String) -> String {
  return ["The body is larger than ", maxBodyBytes, " bytes, this operation's maxBodyBytes"]
    .joined()
}

/// An emit sent again under its `Idempotency-Key` with another body.
///
/// protocol/specs/src/gateway/messages.json, /messages/23/error.
public func gatewayMessagesMessagesIdempotencyKeyReused() -> String {
  return "This Idempotency-Key was first sent with another body"
}

/// An emit past its principal's emit-rate bucket.
///
/// protocol/specs/src/gateway/messages.json, /messages/24/error.
public func gatewayMessagesMessagesEmitRate() -> String {
  return "This principal's emits have used its bucket"
}

/// A request on the bus past its client's unanswered requests: `{max}` is the most it may hold.
///
/// protocol/specs/src/gateway/messages.json, /messages/25/error.
public func gatewayMessagesMessagesUnansweredRequests(max: String) -> String {
  return ["client has ", max, " unanswered requests; retry when one settles"].joined()
}

/// A subscription past the streams its principal may hold.
///
/// protocol/specs/src/gateway/messages.json, /messages/26/error.
public func gatewayMessagesMessagesStreams() -> String {
  return "This principal holds as many streams as it may"
}

/// A fault of the gateway's own; its log says what.
///
/// protocol/specs/src/gateway/messages.json, /messages/27/error.
public func gatewayMessagesMessagesInternal() -> String {
  return "Internal server error"
}

/// A read or an upload the Archivist did not answer as its API states: it could not be reached, it did not answer in time, it refused the gateway, or it answered what its API does not; or the gateway could not get its own service token to ask it with.
///
/// protocol/specs/src/gateway/messages.json, /messages/28/error.
public func gatewayMessagesMessagesContentStoreUnavailable() -> String {
  return "Content store unavailable"
}

/// An emit, or anything that reads or writes a table the replicas share, while the signal plane's broker is not connected.
///
/// protocol/specs/src/gateway/messages.json, /messages/29/error.
public func gatewayMessagesMessagesPlaneUnavailable() -> String {
  return "The signal plane is unavailable: its broker is not connected"
}

/// A subscription past the queued bytes the gateway can hold.
///
/// protocol/specs/src/gateway/messages.json, /messages/30/error.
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

/// An actor whose client is made with what the model catalogue says of its model, where the file `modelCatalogue` names cannot be read, states nothing of the model, or names a least reasoning effort the provider has no level for: `{catalogue}` is `modelCatalogue`, `{actor}` the actor, `matcher` or `gatherer`, and `{refused}` definitions/tables/worker/messages.ml's `factory` row `catalogue-unreadable`, `catalogue-lacks-model` or `effort-unsendable`.
///
/// protocol/specs/src/librarian/messages.json, /boot/10/refusal.
public func librarianMessagesBootCatalogueRefused(catalogue: String, actor: String, refused: String)
  -> String
{
  return ["modelCatalogue names ", catalogue, ", which does not serve the ", actor, ": ", refused]
    .joined()
}

/// An actor of a provider the implementation makes no client of, or can make none of: `{actor}` is the actor, `matcher` or `gatherer`, `{provider}` its provider, and `{refused}` definitions/tables/worker/messages.ml's `factory` row `not-made` or `unready`.
///
/// protocol/specs/src/librarian/messages.json, /boot/11/refusal.
public func librarianMessagesBootProviderUnmade(actor: String, provider: String, refused: String)
  -> String
{
  return [actor, ".engine.provider is ", provider, ": ", refused].joined()
}

/// An actor whose model's provider says that it does not hold a reply to a schema, or does not say that it does (LIBRARIAN.md § Boot): `{actor}` is the actor, `matcher` or `gatherer`, `{model}` its model, and `{refused}` definitions/tables/worker/messages.ml's `errors` row `no-structured-outputs` or `catalogue-no-structured-outputs`.
///
/// protocol/specs/src/librarian/messages.json, /boot/12/refusal.
public func librarianMessagesBootSchemaUnheld(actor: String, model: String, refused: String)
  -> String
{
  return [actor, ".engine.model is ", model, ": ", refused].joined()
}

/// A request that arrives while as many of its channel wait as definitions/tables/librarian/places.ml lets wait: `{channel}` is the channel, and `{waiting}` how many wait, in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /failures/0/message.
public func librarianMessagesFailuresBusy(waiting: String, channel: String) -> String {
  return [
    "The librarian is busy: ", waiting, " requests on ", channel,
    " already wait to be answered. Ask again later",
  ].joined()
}

/// An actor whose model's provider did not say, within `inferenceSchemaTimeoutMs` of definitions/tables/client/timing.ml, whether the model holds a reply to a schema, or failed to (LIBRARIAN.md § Boot): `{actor}` is the actor, `matcher` or `gatherer`, and `{model}` its model. `error` says why.
///
/// protocol/specs/src/librarian/messages.json, /logged/0/fields/actor.
public func librarianMessagesLoggedSchemaUnansweredFieldsActor(actor: String) -> String {
  return [actor].joined()
}

/// An actor whose model's provider did not say, within `inferenceSchemaTimeoutMs` of definitions/tables/client/timing.ml, whether the model holds a reply to a schema, or failed to (LIBRARIAN.md § Boot): `{actor}` is the actor, `matcher` or `gatherer`, and `{model}` its model. `error` says why.
///
/// protocol/specs/src/librarian/messages.json, /logged/0/fields/model.
public func librarianMessagesLoggedSchemaUnansweredFieldsModel(model: String) -> String {
  return [model].joined()
}

/// A request whose payload is not its channel's (LIBRARIAN.md § What it answers), answered or not: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml.
///
/// protocol/specs/src/librarian/messages.json, /logged/1/fields/channel.
public func librarianMessagesLoggedRequestMalformedFieldsChannel(channel: String) -> String {
  return [channel].joined()
}

/// A request whose payload is not its channel's (LIBRARIAN.md § What it answers), answered or not: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml.
///
/// protocol/specs/src/librarian/messages.json, /logged/1/fields/fault.
public func librarianMessagesLoggedRequestMalformedFieldsFault(fault: String) -> String {
  return [fault].joined()
}

/// A signal it follows (definitions/tables/librarian/followed.ml) whose payload is not its channel's: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml.
///
/// protocol/specs/src/librarian/messages.json, /logged/2/fields/channel.
public func librarianMessagesLoggedSignalMalformedFieldsChannel(channel: String) -> String {
  return [channel].joined()
}

/// A signal it follows (definitions/tables/librarian/followed.ml) whose payload is not its channel's: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml.
///
/// protocol/specs/src/librarian/messages.json, /logged/2/fields/fault.
public func librarianMessagesLoggedSignalMalformedFieldsFault(fault: String) -> String {
  return [fault].joined()
}

/// A view that only adds to an answer and cannot be read (LIBRARIAN.md § What a failed read does): `{resourceId}` is the resource it is the view of. `error` says why.
///
/// protocol/specs/src/librarian/messages.json, /logged/3/fields/resourceId.
public func librarianMessagesLoggedViewUnreadFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A resource of a lexical page whose bytes, which are its text, cannot be read or decoded (LIBRARIAN.md § Text search): `{resourceId}` is the resource. `error` says why.
///
/// protocol/specs/src/librarian/messages.json, /logged/5/fields/resourceId.
public func librarianMessagesLoggedPreviewUnreadFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A reply that cannot be sent, once the transport gives up (LIBRARIAN.md § Order): `{channel}` is the channel of the request. `correlationId` is the request's, and `error` says why.
///
/// protocol/specs/src/librarian/messages.json, /logged/6/fields/channel.
public func librarianMessagesLoggedReplyUnsentFieldsChannel(channel: String) -> String {
  return [channel].joined()
}

/// The failure that tells whoever asked of a `reply-unsent`, where it cannot be sent either: `{channel}` is the channel of the request. `correlationId` is the request's, and `error` says why.
///
/// protocol/specs/src/librarian/messages.json, /logged/7/fields/channel.
public func librarianMessagesLoggedFailureUnsentFieldsChannel(channel: String) -> String {
  return [channel].joined()
}

/// A reference search (LIBRARIAN.md § Reference search) that had neighbours the graph does not hold, or could not read, and the views do, so that each is described from its view: `{count}` is how many, in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /logged/10/fields/count.
public func librarianMessagesLoggedNeighboursFromViewsFieldsCount(count: String) -> String {
  return [count].joined()
}

/// A reference search (LIBRARIAN.md § Reference search) that had resources the vector index answered the graph does not hold, or could not read, and the views do, so that each is described from its view: `{count}` is how many, in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /logged/11/fields/count.
public func librarianMessagesLoggedVectorHitsFromViewsFieldsCount(count: String) -> String {
  return [count].joined()
}

/// A text search answered by meaning (LIBRARIAN.md § Text search) that had resources on its page the graph does not hold, or could not read, and the views do, so that each is described from its view: `{count}` is how many, in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /logged/12/fields/count.
public func librarianMessagesLoggedTextHitsFromViewsFieldsCount(count: String) -> String {
  return [count].joined()
}

/// A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of those are kept and are not, each in decimal digits. `topScore` and `bottomScore` are the highest and the lowest score of those resources, each null where there are none, and `floor` the semantic floor: three numbers.
///
/// protocol/specs/src/librarian/messages.json, /logged/13/fields/chunkHits.
public func librarianMessagesLoggedTextScoresFieldsChunkHits(chunkHits: String) -> String {
  return [chunkHits].joined()
}

/// A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of those are kept and are not, each in decimal digits. `topScore` and `bottomScore` are the highest and the lowest score of those resources, each null where there are none, and `floor` the semantic floor: three numbers.
///
/// protocol/specs/src/librarian/messages.json, /logged/13/fields/resources.
public func librarianMessagesLoggedTextScoresFieldsResources(resources: String) -> String {
  return [resources].joined()
}

/// A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of those are kept and are not, each in decimal digits. `topScore` and `bottomScore` are the highest and the lowest score of those resources, each null where there are none, and `floor` the semantic floor: three numbers.
///
/// protocol/specs/src/librarian/messages.json, /logged/13/fields/aboveFloor.
public func librarianMessagesLoggedTextScoresFieldsAboveFloor(aboveFloor: String) -> String {
  return [aboveFloor].joined()
}

/// A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of those are kept and are not, each in decimal digits. `topScore` and `bottomScore` are the highest and the lowest score of those resources, each null where there are none, and `floor` the semantic floor: three numbers.
///
/// protocol/specs/src/librarian/messages.json, /logged/13/fields/belowFloor.
public func librarianMessagesLoggedTextScoresFieldsBelowFloor(belowFloor: String) -> String {
  return [belowFloor].joined()
}

/// A gather of a resource the views hold, and the graph did not come to hold within the wait for it (LIBRARIAN.md § The two waits): `{resourceId}` is the resource, and `{lastSequence}` the sequence number its view states, in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /logged/15/fields/resourceId.
public func librarianMessagesLoggedGraphBehindFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A gather of a resource the views hold, and the graph did not come to hold within the wait for it (LIBRARIAN.md § The two waits): `{resourceId}` is the resource, and `{lastSequence}` the sequence number its view states, in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /logged/15/fields/lastSequence.
public func librarianMessagesLoggedGraphBehindFieldsLastSequence(lastSequence: String) -> String {
  return [lastSequence].joined()
}

/// A gather of a resource whose bytes the Smelter decided nothing of within the settle bound (LIBRARIAN.md § The waits): `{resourceId}` is the resource.
///
/// protocol/specs/src/librarian/messages.json, /logged/16/fields/resourceId.
public func librarianMessagesLoggedIndexUnsettledFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A request for what refers to a resource, before anything is read (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource, and `{motivation}` the motivation the request names, or `all` where it names none.
///
/// protocol/specs/src/librarian/messages.json, /logged/17/fields/resourceId.
public func librarianMessagesLoggedCitationsSoughtFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A request for what refers to a resource, before anything is read (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource, and `{motivation}` the motivation the request names, or `all` where it names none.
///
/// protocol/specs/src/librarian/messages.json, /logged/17/fields/motivation.
public func librarianMessagesLoggedCitationsSoughtFieldsMotivation(motivation: String) -> String {
  return [motivation].joined()
}

/// A resource a page's annotations are on (LIBRARIAN.md § What refers to a resource) that the graph does not hold, or could not read, and the views do: `{resourceId}` is the resource.
///
/// protocol/specs/src/librarian/messages.json, /logged/18/fields/resourceId.
public func librarianMessagesLoggedCitingFromViewFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A resource a page's annotations are on that neither the graph nor a view that can be read describes, so that its entries state no name (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource. Where its view could not be read, `view-unread` is logged too.
///
/// protocol/specs/src/librarian/messages.json, /logged/19/fields/resourceId.
public func librarianMessagesLoggedCitingUndescribedFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// What a page's conversations are called could not be read from the Archivist, so that their entries state no title (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource they refer to. `error` says why.
///
/// protocol/specs/src/librarian/messages.json, /logged/20/fields/resourceId.
public func librarianMessagesLoggedConversationsUntitledFieldsResourceId(resourceId: String)
  -> String
{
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

/// A conversation of the knowledge base that the graph does not have (WEAVER.md § Reconcile), before it is healed: `{conversationId}` is the conversation.
///
/// protocol/specs/src/weaver/messages.json, /logged/7/fields/conversationId.
public func weaverMessagesLoggedDivergentMissingConversationFieldsConversationId(
  conversationId: String
) -> String {
  return [conversationId].joined()
}

/// A conversation of the knowledge base of which the graph and the record do not hold the same turns, each after the same one and with the same message (WEAVER.md § Reconcile), before it is healed: `{conversationId}` is the conversation.
///
/// protocol/specs/src/weaver/messages.json, /logged/8/fields/conversationId.
public func weaverMessagesLoggedDivergentConversationTurnsMismatchFieldsConversationId(
  conversationId: String
) -> String {
  return [conversationId].joined()
}

/// A conversation of the knowledge base in which the graph and the record do not say a model was given the same texts (WEAVER.md § Reconcile), before it is healed: `{conversationId}` is the conversation.
///
/// protocol/specs/src/weaver/messages.json, /logged/9/fields/conversationId.
public func weaverMessagesLoggedDivergentConversationGivenMismatchFieldsConversationId(
  conversationId: String
) -> String {
  return [conversationId].joined()
}

/// A `weave:rebuild` whose payload is not its channel's (WEAVER.md § Rebuild): `{fault}` is the payload's first fault, in the words TRANSPORT-CONTRACT.md § Identity says a fault in.
///
/// protocol/specs/src/weaver/messages.json, /logged/10/fields/error.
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

/// An engine whose client is made with what the model catalogue says of its model, where the file `modelCatalogue` names cannot be read, states nothing of the model, or names a least reasoning effort the provider has no level for: `{catalogue}` is `modelCatalogue`, `{knowledgeBase}` the index of the engine's knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, and `{refused}` `factory`'s `catalogue-unreadable`, `catalogue-lacks-model` or `effort-unsendable`.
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

/// An engine of a provider the implementation makes no client of, or can make none of: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, `{provider}` its provider, and `{refused}` `factory`'s `not-made` or `unready`.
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

/// An engine with a model whose `jobs` name one that yields an anchored text: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, `{engine}` its index in that one's `engines`, and `{filter}` that of the first such filter in its `jobs`, each in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /boot/12/refusal.
public func workerMessagesBootTextByAModel(knowledgeBase: String, engine: String, filter: String)
  -> String
{
  return [
    "knowledgeBases[", knowledgeBase, "].engines[", engine, "].jobs[", filter,
    "] is for an anchored text, which is read from a file and not asked of a model: an engine that `reads` that type of file gives it",
  ].joined()
}

/// An engine that reads files, where a process the service opens them in cannot be started, or its program does not say its version: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, `{program}` the program's name, and `{why}` the system's reason, which varies.
///
/// protocol/specs/src/worker/messages.json, /boot/13/refusal.
public func workerMessagesBootReaderUnready(
  knowledgeBase: String, engine: String, program: String, why: String
) -> String {
  return [
    "knowledgeBases[", knowledgeBase, "].engines[", engine, "] reads files with ", program,
    ", which cannot be run: ", why,
  ].joined()
}

/// Every knowledge base refused the service before any was confirmed.
///
/// protocol/specs/src/worker/messages.json, /boot/14/refusal.
public func workerMessagesBootNoneAdmits() -> String {
  return "No knowledge base admits this worker: each of its knowledgeBases refused it"
}

/// The service cannot listen on its `port`: `{port}` is the port, in decimal digits, and `{why}` the system's reason, which varies.
///
/// protocol/specs/src/worker/messages.json, /boot/15/refusal.
public func workerMessagesBootCannotListen(port: String, why: String) -> String {
  return ["Cannot listen on port ", port, ": ", why].joined()
}

/// How an error names the job, by its type, as `{job}`: `{motivation}` is a mark job's motivation, and `{yields}` what a yield job yields.
///
/// protocol/specs/src/worker/messages.json, /job/mark.
public func workerMessagesJobMark(motivation: String) -> String {
  return ["mark (", motivation, ")"].joined()
}

/// How an error names the job, by its type, as `{job}`: `{motivation}` is a mark job's motivation, and `{yields}` what a yield job yields.
///
/// protocol/specs/src/worker/messages.json, /job/yield.
public func workerMessagesJobYield(yields: String) -> String {
  return ["yield (", yields, ")"].joined()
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

/// A mark job on a resource whose text is derived, and that has no text read from its display's bytes: `{resourceId}` is the resource.
///
/// protocol/specs/src/worker/messages.json, /errors/1/error.
public func workerMessagesErrorsTextNotYet(job: String, resourceId: String) -> String {
  return ["Cannot run ", job, " on resource ", resourceId, ": it has no anchored text yet"].joined()
}

/// Such a job, where the job for that text that ended last has failed (WORKER-SERVICE.md N4): `{resourceId}` is the resource, and `{why}` that job's `error`.
///
/// protocol/specs/src/worker/messages.json, /errors/2/error.
public func workerMessagesErrorsTextNotMade(job: String, resourceId: String, why: String) -> String
{
  return ["Cannot run ", job, " on resource ", resourceId, ": its text could not be made: ", why]
    .joined()
}

/// A job a worker held that showed no activity for `heldJobStallMs` of definitions/tables/client/timing.ml (WORKER-SERVICE.md R3): `{minutes}` is that, in minutes, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /errors/3/error.
public func workerMessagesErrorsJobStalled(minutes: String) -> String {
  return ["The job stalled: nothing was heard of it for ", minutes, " minutes"].joined()
}

/// A job a worker held when its work at the knowledge base ended for any other trouble (WORKER-SERVICE.md R3): `{why}` is what the trouble was.
///
/// protocol/specs/src/worker/messages.json, /errors/4/error.
public func workerMessagesErrorsBaseInTrouble(why: String) -> String {
  return ["The worker had to start again while it did the job: ", why].joined()
}

/// A mark job on a resource whose text is derived by the description the job read, and that has no derived text (`no-map`) by the time the job asks for it: `{resourceId}` is the resource.
///
/// protocol/specs/src/worker/messages.json, /errors/5/error.
public func workerMessagesErrorsDisplayChanged(job: String, resourceId: String) -> String {
  return [
    "Cannot run ", job, " on resource ", resourceId,
    ": its content was replaced while the job was reading it",
  ].joined()
}

/// A job for a resource's anchored text, where a process that reads the file cannot be started (WORKER-SERVICE.md W6): `{resourceId}` is the resource, `{program}` the program's name, and `{why}` the system's reason, which varies.
///
/// protocol/specs/src/worker/messages.json, /errors/6/error.
public func workerMessagesErrorsReaderUnstarted(
  job: String, resourceId: String, program: String, why: String
) -> String {
  return [
    "Cannot run ", job, " on resource ", resourceId, ": ", program, " could not be started: ", why,
  ].joined()
}

/// A job for a resource's anchored text, where a process that reads the file ended before its answer was whole, or was ended, and so did the one started after it (WORKER-SERVICE.md W6): `{resourceId}` is the resource, `{program}` the program's name, and `{why}` how the second ended, which varies.
///
/// protocol/specs/src/worker/messages.json, /errors/7/error.
public func workerMessagesErrorsReaderEndedAgain(
  job: String, resourceId: String, program: String, why: String
) -> String {
  return [
    "Cannot run ", job, " on resource ", resourceId, ": ", program,
    " ended twice before its answer was whole: ", why,
  ].joined()
}

/// A job for a resource's anchored text, where the document was not read to its end in the time it has, which goes by its pages and by the size of its images (WORKER-SERVICE.md W6): `{resourceId}` is the resource, and `{pages}` how many pages it has, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /errors/8/error.
public func workerMessagesErrorsDocumentOverdue(job: String, resourceId: String, pages: String)
  -> String
{
  return [
    "Cannot run ", job, " on resource ", resourceId,
    ": it was not read to its end in the time that its ", pages, " pages have",
  ].joined()
}

/// A job the filters of the engine that took it do not take.
///
/// protocol/specs/src/worker/messages.json, /errors/9/error.
public func workerMessagesErrorsNotServed(job: String) -> String {
  return ["Worker not configured for job: ", job].joined()
}

/// A tagging job handed over without the schema it names.
///
/// protocol/specs/src/worker/messages.json, /errors/10/error.
public func workerMessagesErrorsNoProcessor(job: String) -> String {
  return ["No processor for job: ", job].joined()
}

/// A model whose window leaves a piece 64 tokens or fewer: `{contextTokens}` is the window, `{scaffoldTokens}` the tokens of the prompt without its piece, and `{inputBudget}` what is left, each in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /errors/11/error.
public func workerMessagesErrorsWindowTooSmall(
  contextTokens: String, scaffoldTokens: String, inputBudget: String
) -> String {
  return [
    "Inference window too small for detection: context ", contextTokens, " tokens minus scaffold ",
    scaffoldTokens, " leaves an input budget of ", inputBudget,
    " (need > 64). Use a model with a larger context window or reduce the prompt scaffold.",
  ].joined()
}

/// A generation the provider refused: `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml, `{status}` the refusal's status, in decimal digits, and `{message}` the words of its body's `error.message`, or the body as it was sent where it is not JSON whose `error` has a `message` that is a text.
///
/// protocol/specs/src/worker/messages.json, /errors/12/error.
public func workerMessagesErrorsRefused(called: String, status: String, message: String) -> String {
  return [called, " API error (", status, "): ", message].joined()
}

/// A generation that ended with no status and no whole answer, on every asking it was given (WORKER-SERVICE.md F10): its connection was not made, or ended first, as one that ends part of the way through a stream does, or with no message in it, or it held an event that is not JSON. `{model}` is the model, and `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml.
///
/// protocol/specs/src/worker/messages.json, /errors/13/error.
public func workerMessagesErrorsGenerationUnanswered(model: String, called: String) -> String {
  return ["Failed to generate with '", model, "' from ", called, ": no whole answer came"].joined()
}

/// A generation the provider says failed, for a reason that withholds nothing (WORKER-SERVICE.md F15): an OpenAI answer with a `status` of `failed`, or an `error` event in the stream an Anthropic answer is. `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml, `{code}` the OpenAI answer's `error.code` or the Anthropic event's `error.type`, or `unknown` where it states none, and `{why}` `stopDetails`' `explanation`, where its situation holds.
///
/// protocol/specs/src/worker/messages.json, /errors/14/error.
public func workerMessagesErrorsGenerationFailed(called: String, code: String, why: String)
  -> String
{
  return [called, " reported that the generation failed: ", code, why].joined()
}

/// An answer that cannot be read: `{detail}` is one of `details`, and `{stopReason}` why the model stopped: `end_turn` where it finished, `max_tokens` where it was cut off, the provider's own word for any other reason, and `unknown` where the provider states none.
///
/// protocol/specs/src/worker/messages.json, /errors/15/error.
public func workerMessagesErrorsUnreadable(detail: String, stopReason: String) -> String {
  return ["Structured response could not be read: ", detail, " (stop_reason: ", stopReason, ")"]
    .joined()
}

/// A refusal whose stated wait is over 120 seconds: `{failure}` is the refusal's error, `refused` or `limits-refused`, and `{said}` one of `waits`.
///
/// protocol/specs/src/worker/messages.json, /errors/16/error.
public func workerMessagesErrorsWaitStated(failure: String, said: String) -> String {
  return [
    failure, "; the provider said to wait (", said,
    "), which is longer than the 120 seconds this driver waits",
  ].joined()
}

/// An answer the provider withheld (WORKER-SERVICE.md F12): `{reason}` is the provider's word for why, and `{why}` is made of `stopDetails`' parts, each where its situation holds. The word is `refusal` of an Anthropic answer whose `stop_reason` is that, and of an OpenAI answer that holds a part of `type` `refusal`; `content_filter` of an OpenAI answer that is incomplete for that reason, and the `error.code` of one that failed for what was asked; and of a Google answer its `promptFeedback.blockReason`, or its candidate's `finishReason`. A streamed Anthropic answer states its `stop_details` on its `message_delta` event, beside its `stop_reason`.
///
/// protocol/specs/src/worker/messages.json, /errors/17/error.
public func workerMessagesErrorsWithheld(reason: String, why: String) -> String {
  return ["The provider withheld its answer: ", reason, why].joined()
}

/// A mark job on an Anthropic model the Models API does not report strict structured outputs for: `{model}` is the model.
///
/// protocol/specs/src/worker/messages.json, /errors/18/error.
public func workerMessagesErrorsNoStructuredOutputs(model: String) -> String {
  return [
    "Model '", model,
    "' does not report support for strict structured outputs (Models API capabilities.structured_outputs). It is refused: a generation the provider does not hold to the schema can come back unreadable. Give the agent that does this work a model that reports supported: true.",
  ].joined()
}

/// A generation of an array of objects on a Google, an OpenAI or a Together engine whose model the model catalogue does not say holds a reply to a schema, whether it says that it does not or says nothing of it: `{model}` is the model.
///
/// protocol/specs/src/worker/messages.json, /errors/19/error.
public func workerMessagesErrorsCatalogueNoStructuredOutputs(model: String) -> String {
  return [
    "Model '", model,
    "' is not known to hold a reply to a JSON Schema: the model catalogue does not say that it does. It is refused: a generation the provider does not hold to the schema can come back unreadable. Give the agent that does this work a model the catalogue says holds a reply to a schema.",
  ].joined()
}

/// A request that learns a model's limits refused: `{model}` is the model, `{source}` what was asked, `said`'s row for the provider, `{status}` the status, in decimal digits, and `{message}` what `refused` fills its `{message}` with.
///
/// protocol/specs/src/worker/messages.json, /errors/20/error.
public func workerMessagesErrorsLimitsRefused(
  model: String, source: String, status: String, message: String
) -> String {
  return [
    "Failed to discover model limits for '", model, "' from ", source, ": refused with status ",
    status, ": ", message,
  ].joined()
}

/// A request that learns a model's limits that ended with no status and no whole answer, on every asking it was given: `{model}` is the model, and `{source}` what was asked, `said`'s row for the provider.
///
/// protocol/specs/src/worker/messages.json, /errors/21/error.
public func workerMessagesErrorsLimitsUnanswered(model: String, source: String) -> String {
  return [
    "Failed to discover model limits for '", model, "' from ", source, ": no whole answer came",
  ].joined()
}

/// A request that learns a model's limits answered without them: `{model}` is the model, and `{source}` what was asked, `said`'s row for the provider. An Ollama's `/api/show` states no context length (WORKER-SERVICE.md M2). Anthropic's Models API states no `max_input_tokens` or no `max_tokens`, or either as null (M5). Google's `models.get` states no `inputTokenLimit` or no `outputTokenLimit` (M6). Together's model list is no array, or has no entry for the model (M8).
///
/// protocol/specs/src/worker/messages.json, /errors/22/error.
public func workerMessagesErrorsLimitsUnstated(model: String, source: String) -> String {
  return [
    "Failed to discover model limits for '", model, "' from ", source, ": its answer states none",
  ].joined()
}

/// A yield job for a media type the worker does not generate: `{mediaType}` is the job's `outputMediaType`, and `{generatable}` each media type definitions/tables/media_types/registry.ml says is generatable, in its order, joined by ` or `.
///
/// protocol/specs/src/worker/messages.json, /errors/23/error.
public func workerMessagesErrorsUnsupportedOutput(mediaType: String, generatable: String) -> String
{
  return [
    "Unsupported outputMediaType for generation: ", mediaType, ". Generation produces ",
    generatable, ".",
  ].joined()
}

/// A generation on an Ollama engine whose prompt and length are together over its model's window, in tokens as WORKER-SERVICE.md D3 counts them, refused before it is asked: a yield job's (Y2), and any other the engine's driver is asked for, a Librarian's among them. `{promptTokens}` is the tokens of the prompt, `{maxTokens}` the tokens asked for, a yield job's `maxTokens`, `{model}` the model, and `{contextTokens}` its window, each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /errors/24/error.
public func workerMessagesErrorsOverWindow(
  promptTokens: String, maxTokens: String, model: String, contextTokens: String
) -> String {
  return [
    "The prompt (~", promptTokens, " tokens) and the ", maxTokens,
    " tokens asked for are together over the context window of '", model, "' (", contextTokens,
    " tokens)",
  ].joined()
}

/// A yield job to PDF whose model was cut off in a source that does not compile (Y12): `{maxTokens}` is the tokens asked for, in decimal digits, and `{said}` what the compiler said, which varies, or `said`'s `compile-timed-out` or `compile-outgrew`.
///
/// protocol/specs/src/worker/messages.json, /errors/25/error.
public func workerMessagesErrorsPdfCutOff(maxTokens: String, said: String) -> String {
  return [
    "Generation stopped at the maxTokens ceiling (", maxTokens,
    " tokens) and the cut-off Typst source does not compile — repair cannot help; raise maxTokens. Compile error: ",
    said,
  ].joined()
}

/// A yield job to PDF whose source did not compile, and neither did either repair of it (Y12): `{said}` is what the compiler said of the last, which varies, or `said`'s `compile-timed-out` or `compile-outgrew`.
///
/// protocol/specs/src/worker/messages.json, /errors/26/error.
public func workerMessagesErrorsPdfUncompiled(said: String) -> String {
  return ["Typst compilation failed after 2 repair attempts: ", said].joined()
}

/// A yield job that made a document of more than 209715200 bytes (Y14): `{bytes}` is how many it is, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /errors/27/error.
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

/// A provider whose client is made with what the model catalogue says of its model, where the least reasoning effort the catalogue names is one the provider's API has no level for: `{effort}` is the effort, `{model}` the model, and `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml.
///
/// protocol/specs/src/worker/messages.json, /factory/3/refused.
public func workerMessagesFactoryEffortUnsendable(effort: String, model: String, called: String)
  -> String
{
  return [
    "the model catalogue names ", effort, " as the least reasoning effort of the model ", model,
    ", which ", called, "'s API has no level for",
  ].joined()
}

/// A provider the implementation makes no client of: `{provider}` is the provider.
///
/// protocol/specs/src/worker/messages.json, /factory/4/refused.
public func workerMessagesFactoryNotMade(provider: String) -> String {
  return ["this implementation makes no client of the provider ", provider].joined()
}

/// A process that can make no client to send the provider's requests with, as one on a machine with no certificates to trust: `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml, and `{why}` is the reason, which varies.
///
/// protocol/specs/src/worker/messages.json, /factory/5/refused.
public func workerMessagesFactoryUnready(called: String, why: String) -> String {
  return ["no client can be made to ask ", called, " with: ", why].joined()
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

/// An answer given whole, and not as a stream, whose body is not a JSON object, so that it states no text and no reason the model stopped, which is then `unknown`.
///
/// protocol/specs/src/worker/messages.json, /details/3/detail.
public func workerMessagesDetailsNotAnObject() -> String {
  return "the provider's answer is not a JSON object"
}

/// An answer that holds more than the one asked for, none of which is chosen: `{count}` is how many, in decimal digits: a Google answer's candidates, an OpenAI answer's final texts, or a Together answer's choices.
///
/// protocol/specs/src/worker/messages.json, /details/4/detail.
public func workerMessagesDetailsSeveral(count: String) -> String {
  return ["the reply holds ", count, " answers, not one"].joined()
}

/// An OpenAI engine's answer that is JSON, and is not an object whose `elements` is an array (WORKER-SERVICE.md D24).
///
/// protocol/specs/src/worker/messages.json, /details/5/detail.
public func workerMessagesDetailsNoElements() -> String {
  return "the reply is no object whose `elements` is an array"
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

/// A `retryDelay` of `{delay}`, as it was sent, in the `google.rpc.RetryInfo` of a Google refusal's body.
///
/// protocol/specs/src/worker/messages.json, /waits/2/said.
public func workerMessagesWaitsDelay(delay: String) -> String {
  return ["retryDelay: ", delay].joined()
}

/// What is asked of an Ollama model's limits (WORKER-SERVICE.md M2): the `{source}` of each error of learning them.
///
/// protocol/specs/src/worker/messages.json, /said/0/said.
public func workerMessagesSaidLimitsFromOllama() -> String {
  return "Ollama's /api/show"
}

/// What is asked of an Anthropic model's limits (WORKER-SERVICE.md M5): the `{source}` of each error of learning them.
///
/// protocol/specs/src/worker/messages.json, /said/1/said.
public func workerMessagesSaidLimitsFromAnthropic() -> String {
  return "the Models API"
}

/// What is asked of a Google model's limits (WORKER-SERVICE.md M6): the `{source}` of each error of learning them.
///
/// protocol/specs/src/worker/messages.json, /said/2/said.
public func workerMessagesSaidLimitsFromGoogle() -> String {
  return "Google's models.get"
}

/// What is asked of a Together model's limits (WORKER-SERVICE.md M8): the `{source}` of each error of learning them.
///
/// protocol/specs/src/worker/messages.json, /said/3/said.
public func workerMessagesSaidLimitsFromTogether() -> String {
  return "Together's model list"
}

/// A PDF's source whose compile was ended for its time (Y19), in the place of what the compiler says of one it refuses, wherever that is said: `{seconds}` is `pdfCompileTimeoutMs` in definitions/tables/client/timing.ml, in seconds, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /said/4/said.
public func workerMessagesSaidCompileTimedOut(seconds: String) -> String {
  return [
    "error: the source was still compiling after ", seconds,
    " seconds and was stopped. Look for a loop that runs too long",
  ].joined()
}

/// A PDF's source whose compile was ended for the memory it took or for how much it wrote, or that ended by itself before it had said whether the source compiles (Y19), in the place of what the compiler says of one it refuses, wherever that is said.
///
/// protocol/specs/src/worker/messages.json, /said/5/said.
public func workerMessagesSaidCompileOutgrew() -> String {
  return
    "error: compiling the source took more memory, or wrote more, than a compile may, and it was stopped. Look for a loop that builds too much"
}

/// The withheld answer's `stop_details.category` is a text that is not empty, as an Anthropic one's can be: `{category}` is that text. It is null or absent where the refusal maps to no category the provider names.
///
/// protocol/specs/src/worker/messages.json, /stopDetails/0/said.
public func workerMessagesStopDetailsCategory(category: String) -> String {
  return [" (", category, ")"].joined()
}

/// What a Google engine's provider withheld it withheld for its prompt: the answer's `promptFeedback` states a `blockReason`.
///
/// protocol/specs/src/worker/messages.json, /stopDetails/1/said.
public func workerMessagesStopDetailsPromptBlocked() -> String {
  return " (the prompt was blocked)"
}

/// The provider explains why in a text that is not empty: `{explanation}` is that text. It is an Anthropic answer's `stop_details.explanation`, a Google candidate's `finishMessage`, the `refusal` of an OpenAI answer's part of that `type`, or the `error.message` of an OpenAI answer that failed or of an `error` event in an Anthropic stream.
///
/// protocol/specs/src/worker/messages.json, /stopDetails/2/said.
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

/// An Ollama engine's answer with no text (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length of its `thinking` in code points, or null where it carries none.
///
/// protocol/specs/src/worker/messages.json, /logged/4/fields/model.
public func workerMessagesLoggedOllamaEmptyFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An Ollama engine's answer with no text (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length of its `thinking` in code points, or null where it carries none.
///
/// protocol/specs/src/worker/messages.json, /logged/4/fields/stopReason.
public func workerMessagesLoggedOllamaEmptyFieldsStopReason(stopReason: String) -> String {
  return [stopReason].joined()
}

/// An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
///
/// protocol/specs/src/worker/messages.json, /logged/5/fields/model.
public func workerMessagesLoggedOllamaAnsweredFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
///
/// protocol/specs/src/worker/messages.json, /logged/5/fields/textLength.
public func workerMessagesLoggedOllamaAnsweredFieldsTextLength(textLength: String) -> String {
  return [textLength].joined()
}

/// An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
///
/// protocol/specs/src/worker/messages.json, /logged/5/fields/stopReason.
public func workerMessagesLoggedOllamaAnsweredFieldsStopReason(stopReason: String) -> String {
  return [stopReason].joined()
}

/// A generation of text on an engine of any provider but Ollama, before it is asked (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent.
///
/// protocol/specs/src/worker/messages.json, /logged/6/fields/model.
public func workerMessagesLoggedAskedFieldsModel(model: String) -> String {
  return [model].joined()
}

/// A generation of text on an engine of any provider but Ollama, before it is asked (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent.
///
/// protocol/specs/src/worker/messages.json, /logged/6/fields/promptLength.
public func workerMessagesLoggedAskedFieldsPromptLength(promptLength: String) -> String {
  return [promptLength].joined()
}

/// A generation of text on an engine of any provider but Ollama, before it is asked (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent.
///
/// protocol/specs/src/worker/messages.json, /logged/6/fields/maxTokens.
public func workerMessagesLoggedAskedFieldsMaxTokens(maxTokens: String) -> String {
  return [maxTokens].joined()
}

/// A generation of an array of objects on an engine of any provider but Ollama, once its model is known to hold a reply to a schema (F13) and before it is asked (D20, D23): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent.
///
/// protocol/specs/src/worker/messages.json, /logged/7/fields/model.
public func workerMessagesLoggedAskedStructuredFieldsModel(model: String) -> String {
  return [model].joined()
}

/// A generation of an array of objects on an engine of any provider but Ollama, once its model is known to hold a reply to a schema (F13) and before it is asked (D20, D23): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent.
///
/// protocol/specs/src/worker/messages.json, /logged/7/fields/promptLength.
public func workerMessagesLoggedAskedStructuredFieldsPromptLength(promptLength: String) -> String {
  return [promptLength].joined()
}

/// A generation of an array of objects on an engine of any provider but Ollama, once its model is known to hold a reply to a schema (F13) and before it is asked (D20, D23): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent.
///
/// protocol/specs/src/worker/messages.json, /logged/7/fields/maxTokens.
public func workerMessagesLoggedAskedStructuredFieldsMaxTokens(maxTokens: String) -> String {
  return [maxTokens].joined()
}

/// A generation of text answered, whether asked for as a stream or not, on an engine of any provider but Ollama: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/8/fields/model.
public func workerMessagesLoggedAnsweredFieldsModel(model: String) -> String {
  return [model].joined()
}

/// A generation of text answered, whether asked for as a stream or not, on an engine of any provider but Ollama: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/8/fields/textLength.
public func workerMessagesLoggedAnsweredFieldsTextLength(textLength: String) -> String {
  return [textLength].joined()
}

/// A generation of text answered, whether asked for as a stream or not, on an engine of any provider but Ollama: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/8/fields/stopReason.
public func workerMessagesLoggedAnsweredFieldsStopReason(stopReason: String) -> String {
  return [stopReason].joined()
}

/// A generation of an array of objects answered with one, on an engine of any provider but Ollama: `{model}` is the model, `{items}` how many objects it holds, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/9/fields/model.
public func workerMessagesLoggedAnsweredStructuredFieldsModel(model: String) -> String {
  return [model].joined()
}

/// A generation of an array of objects answered with one, on an engine of any provider but Ollama: `{model}` is the model, `{items}` how many objects it holds, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/9/fields/items.
public func workerMessagesLoggedAnsweredStructuredFieldsItems(items: String) -> String {
  return [items].joined()
}

/// A generation of an array of objects answered with one, on an engine of any provider but Ollama: `{model}` is the model, `{items}` how many objects it holds, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/9/fields/stopReason.
public func workerMessagesLoggedAnsweredStructuredFieldsStopReason(stopReason: String) -> String {
  return [stopReason].joined()
}

/// An Anthropic engine's answer with no text block, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `contentTypes` is the `type` of each block of its `content`, in order.
///
/// protocol/specs/src/worker/messages.json, /logged/10/fields/model.
public func workerMessagesLoggedAnthropicEmptyFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An Anthropic engine's answer with no text block, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `contentTypes` is the `type` of each block of its `content`, in order.
///
/// protocol/specs/src/worker/messages.json, /logged/10/fields/stopReason.
public func workerMessagesLoggedAnthropicEmptyFieldsStopReason(stopReason: String) -> String {
  return [stopReason].joined()
}

/// A Google engine's answer with no text but the model's thoughts, or none (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thoughtsTokens` is the answer's `thoughtsTokenCount`, or null where it states none.
///
/// protocol/specs/src/worker/messages.json, /logged/11/fields/model.
public func workerMessagesLoggedGoogleEmptyFieldsModel(model: String) -> String {
  return [model].joined()
}

/// A Google engine's answer with no text but the model's thoughts, or none (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thoughtsTokens` is the answer's `thoughtsTokenCount`, or null where it states none.
///
/// protocol/specs/src/worker/messages.json, /logged/11/fields/stopReason.
public func workerMessagesLoggedGoogleEmptyFieldsStopReason(stopReason: String) -> String {
  return [stopReason].joined()
}

/// An OpenAI engine's answer with no final text, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `outputTypes` is the `type` of each item of its `output`, in order.
///
/// protocol/specs/src/worker/messages.json, /logged/12/fields/model.
public func workerMessagesLoggedOpenaiEmptyFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An OpenAI engine's answer with no final text, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `outputTypes` is the `type` of each item of its `output`, in order.
///
/// protocol/specs/src/worker/messages.json, /logged/12/fields/stopReason.
public func workerMessagesLoggedOpenaiEmptyFieldsStopReason(stopReason: String) -> String {
  return [stopReason].joined()
}

/// A Together engine's answer with no `content`, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length of its `reasoning`, or of its `reasoning_content`, in code points, or null where it carries neither.
///
/// protocol/specs/src/worker/messages.json, /logged/13/fields/model.
public func workerMessagesLoggedTogetherEmptyFieldsModel(model: String) -> String {
  return [model].joined()
}

/// A Together engine's answer with no `content`, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length of its `reasoning`, or of its `reasoning_content`, in code points, or null where it carries neither.
///
/// protocol/specs/src/worker/messages.json, /logged/13/fields/stopReason.
public func workerMessagesLoggedTogetherEmptyFieldsStopReason(stopReason: String) -> String {
  return [stopReason].joined()
}

/// A Together engine's answer that carries a `reasoning` or a `reasoning_content` although it was asked with `reasoning.enabled` false, said once for the answer: `{model}` is the model, and `{thinkingChars}` its length in code points, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/14/fields/model.
public func workerMessagesLoggedTogetherThinkingFieldsModel(model: String) -> String {
  return [model].joined()
}

/// A Together engine's answer that carries a `reasoning` or a `reasoning_content` although it was asked with `reasoning.enabled` false, said once for the answer: `{model}` is the model, and `{thinkingChars}` its length in code points, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/14/fields/thinkingChars.
public func workerMessagesLoggedTogetherThinkingFieldsThinkingChars(thinkingChars: String) -> String
{
  return [thinkingChars].joined()
}

/// A Together model whose entry in the model list states no context length, so that its window is the model catalogue's (WORKER-SERVICE.md M8): `{model}` is the model, and `{contextTokens}` that window, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/15/fields/model.
public func workerMessagesLoggedTogetherWindowFieldsModel(model: String) -> String {
  return [model].joined()
}

/// A Together model whose entry in the model list states no context length, so that its window is the model catalogue's (WORKER-SERVICE.md M8): `{model}` is the model, and `{contextTokens}` that window, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/15/fields/contextTokens.
public func workerMessagesLoggedTogetherWindowFieldsContextTokens(contextTokens: String) -> String {
  return [contextTokens].joined()
}

/// A generation the provider refused, once it is not to be asked again (`refused`): `{provider}` is the provider, `{model}` the model, `{status}` the status, in decimal digits, and `{message}` what `refused` fills its `{message}` with.
///
/// protocol/specs/src/worker/messages.json, /logged/16/fields/provider.
public func workerMessagesLoggedGenerationRefusedFieldsProvider(provider: String) -> String {
  return [provider].joined()
}

/// A generation the provider refused, once it is not to be asked again (`refused`): `{provider}` is the provider, `{model}` the model, `{status}` the status, in decimal digits, and `{message}` what `refused` fills its `{message}` with.
///
/// protocol/specs/src/worker/messages.json, /logged/16/fields/model.
public func workerMessagesLoggedGenerationRefusedFieldsModel(model: String) -> String {
  return [model].joined()
}

/// A generation the provider refused, once it is not to be asked again (`refused`): `{provider}` is the provider, `{model}` the model, `{status}` the status, in decimal digits, and `{message}` what `refused` fills its `{message}` with.
///
/// protocol/specs/src/worker/messages.json, /logged/16/fields/status.
public func workerMessagesLoggedGenerationRefusedFieldsStatus(status: String) -> String {
  return [status].joined()
}

/// A generation the provider refused, once it is not to be asked again (`refused`): `{provider}` is the provider, `{model}` the model, `{status}` the status, in decimal digits, and `{message}` what `refused` fills its `{message}` with.
///
/// protocol/specs/src/worker/messages.json, /logged/16/fields/said.
public func workerMessagesLoggedGenerationRefusedFieldsSaid(message: String) -> String {
  return [message].joined()
}

/// A generation that ended with no status and no whole answer, once it is not to be asked again (`generation-unanswered`): `{provider}` is the provider, and `{model}` the model. `reason` is the failure's words and those of what caused it.
///
/// protocol/specs/src/worker/messages.json, /logged/17/fields/provider.
public func workerMessagesLoggedGenerationUnansweredFieldsProvider(provider: String) -> String {
  return [provider].joined()
}

/// A generation that ended with no status and no whole answer, once it is not to be asked again (`generation-unanswered`): `{provider}` is the provider, and `{model}` the model. `reason` is the failure's words and those of what caused it.
///
/// protocol/specs/src/worker/messages.json, /logged/17/fields/model.
public func workerMessagesLoggedGenerationUnansweredFieldsModel(model: String) -> String {
  return [model].joined()
}

/// A generation the provider answered as failed (`generation-failed`): `{provider}` is the provider, `{model}` the model, and `{code}` the code it states, or `unknown` where it states none.
///
/// protocol/specs/src/worker/messages.json, /logged/18/fields/provider.
public func workerMessagesLoggedGenerationFailedFieldsProvider(provider: String) -> String {
  return [provider].joined()
}

/// A generation the provider answered as failed (`generation-failed`): `{provider}` is the provider, `{model}` the model, and `{code}` the code it states, or `unknown` where it states none.
///
/// protocol/specs/src/worker/messages.json, /logged/18/fields/model.
public func workerMessagesLoggedGenerationFailedFieldsModel(model: String) -> String {
  return [model].joined()
}

/// A generation the provider answered as failed (`generation-failed`): `{provider}` is the provider, `{model}` the model, and `{code}` the code it states, or `unknown` where it states none.
///
/// protocol/specs/src/worker/messages.json, /logged/18/fields/code.
public func workerMessagesLoggedGenerationFailedFieldsCode(code: String) -> String {
  return [code].joined()
}

/// An answer given whole, and not as a stream, whose body is not a JSON object (`details`' `not-an-object`): `{provider}` is the provider, and `{model}` the model.
///
/// protocol/specs/src/worker/messages.json, /logged/19/fields/provider.
public func workerMessagesLoggedNotAnObjectFieldsProvider(provider: String) -> String {
  return [provider].joined()
}

/// An answer given whole, and not as a stream, whose body is not a JSON object (`details`' `not-an-object`): `{provider}` is the provider, and `{model}` the model.
///
/// protocol/specs/src/worker/messages.json, /logged/19/fields/model.
public func workerMessagesLoggedNotAnObjectFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An answer that holds more than the one asked for (`details`' `several`): `{provider}` is the provider, `{model}` the model, `{stopReason}` why the model stopped, as `unreadable` says it, and `{count}` how many it holds, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/20/fields/provider.
public func workerMessagesLoggedSeveralFieldsProvider(provider: String) -> String {
  return [provider].joined()
}

/// An answer that holds more than the one asked for (`details`' `several`): `{provider}` is the provider, `{model}` the model, `{stopReason}` why the model stopped, as `unreadable` says it, and `{count}` how many it holds, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/20/fields/model.
public func workerMessagesLoggedSeveralFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An answer that holds more than the one asked for (`details`' `several`): `{provider}` is the provider, `{model}` the model, `{stopReason}` why the model stopped, as `unreadable` says it, and `{count}` how many it holds, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/20/fields/stopReason.
public func workerMessagesLoggedSeveralFieldsStopReason(stopReason: String) -> String {
  return [stopReason].joined()
}

/// An answer that holds more than the one asked for (`details`' `several`): `{provider}` is the provider, `{model}` the model, `{stopReason}` why the model stopped, as `unreadable` says it, and `{count}` how many it holds, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/20/fields/answers.
public func workerMessagesLoggedSeveralFieldsAnswers(count: String) -> String {
  return [count].joined()
}

/// An answer the provider withheld (`withheld`): `{model}` is the model, and `{reason}` the provider's word for why, as `withheld` fills it. `category` is an Anthropic answer's `stop_details.category`, or null where it states none or is another provider's.
///
/// protocol/specs/src/worker/messages.json, /logged/21/fields/model.
public func workerMessagesLoggedWithheldFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An answer the provider withheld (`withheld`): `{model}` is the model, and `{reason}` the provider's word for why, as `withheld` fills it. `category` is an Anthropic answer's `stop_details.category`, or null where it states none or is another provider's.
///
/// protocol/specs/src/worker/messages.json, /logged/21/fields/stopReason.
public func workerMessagesLoggedWithheldFieldsStopReason(reason: String) -> String {
  return [reason].joined()
}

/// An answer asked for as an array of objects that has a text and cannot be read as one (`unreadable`): `{model}` is the model, `{textLength}` the length of its text in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `reason` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/22/fields/model.
public func workerMessagesLoggedUnreadableFieldsModel(model: String) -> String {
  return [model].joined()
}

/// An answer asked for as an array of objects that has a text and cannot be read as one (`unreadable`): `{model}` is the model, `{textLength}` the length of its text in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `reason` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/22/fields/textLength.
public func workerMessagesLoggedUnreadableFieldsTextLength(textLength: String) -> String {
  return [textLength].joined()
}

/// An answer asked for as an array of objects that has a text and cannot be read as one (`unreadable`): `{model}` is the model, `{textLength}` the length of its text in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `reason` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/22/fields/stopReason.
public func workerMessagesLoggedUnreadableFieldsStopReason(stopReason: String) -> String {
  return [stopReason].joined()
}

/// An engine whose limits could not be learned, and are not stated (WORKER-SERVICE.md M3, LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its model. `reason` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/23/fields/engine.
public func workerMessagesLoggedLimitsUnlearnedFieldsEngine(provider: String, model: String)
  -> String
{
  return [provider, " ", model].joined()
}

/// An engine left out of a limits answer because its limits were not learned in time (LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its model, and `{budgetMs}` is `inferenceLimitsTimeoutMs` of definitions/tables/client/timing.ml, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/24/fields/engine.
public func workerMessagesLoggedLimitsLateFieldsEngine(provider: String, model: String) -> String {
  return [provider, " ", model].joined()
}

/// An engine left out of a limits answer because its limits were not learned in time (LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its model, and `{budgetMs}` is `inferenceLimitsTimeoutMs` of definitions/tables/client/timing.ml, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/24/fields/budgetMs.
public func workerMessagesLoggedLimitsLateFieldsBudgetMs(budgetMs: String) -> String {
  return [budgetMs].joined()
}

/// Requests a service never read, because it fell behind the stream that carries them, where it answers limits (LIBRARIAN.md § Limits): `{missed}` is how many, in decimal digits. Which they were is not known, so none is answered, and each asker's own wait ends its request.
///
/// protocol/specs/src/worker/messages.json, /logged/25/fields/missed.
public func workerMessagesLoggedLimitsMissedFieldsMissed(missed: String) -> String {
  return [missed].joined()
}

/// A limits answer the bus did not take, after which the service goes on answering: `{operation}` is the request's channel, `match:limits-requested` or `gather:limits-requested`. `error` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/26/fields/operation.
public func workerMessagesLoggedLimitsUnsentFieldsOperation(operation: String) -> String {
  return [operation].joined()
}

/// A PDF's source the compiler refused, handed back to the model (Y12): `{attempt}` is which repair it is, `1` or `2`. `error` is what the compiler said, or its first 500 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/27/fields/attempt.
public func workerMessagesLoggedPdfRepairedFieldsAttempt(attempt: String) -> String {
  return [attempt].joined()
}

/// A PDF whose source compiles, and does not with each claim's end marked, so that it is uploaded without its citations (Y13): `{citations}` is how many there were, in decimal digits. `error` is what the compiler said, or its first 500 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/28/fields/citations.
public func workerMessagesLoggedCitationsUnmarkedFieldsCitations(citations: String) -> String {
  return [citations].joined()
}

/// A citation of a PDF the compiler gives no point for (Y13): `{citedResourceId}` is the resource it cites. `exactPreview` is its claim, or the claim's first 80 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/29/fields/citedResourceId.
public func workerMessagesLoggedCitationUnlandedFieldsCitedResourceId(citedResourceId: String)
  -> String
{
  return [citedResourceId].joined()
}

/// A PDF the job made whose text is not to be had, so that none of its citations is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there were, in decimal digits. `reason` says why: the decline's, or `other-content`, or the failure's words where the text could not be made, added or read.
///
/// protocol/specs/src/worker/messages.json, /logged/30/fields/jobId.
public func workerMessagesLoggedPdfTextAbsentFieldsJobId(jobId: String) -> String {
  return [jobId].joined()
}

/// A PDF the job made whose text is not to be had, so that none of its citations is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there were, in decimal digits. `reason` says why: the decline's, or `other-content`, or the failure's words where the text could not be made, added or read.
///
/// protocol/specs/src/worker/messages.json, /logged/30/fields/resourceId.
public func workerMessagesLoggedPdfTextAbsentFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A PDF the job made whose text is not to be had, so that none of its citations is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there were, in decimal digits. `reason` says why: the decline's, or `other-content`, or the failure's words where the text could not be made, added or read.
///
/// protocol/specs/src/worker/messages.json, /logged/30/fields/citations.
public func workerMessagesLoggedPdfTextAbsentFieldsCitations(citations: String) -> String {
  return [citations].joined()
}

/// A process that reads a file for its text ended before its answer was whole, or was ended, and is started again (WORKER-SERVICE.md W6): `{program}` is its program's name, `{jobId}` the job, and `{resourceId}` the resource. `error` is how it ended.
///
/// protocol/specs/src/worker/messages.json, /logged/31/fields/program.
public func workerMessagesLoggedReaderEndedFieldsProgram(program: String) -> String {
  return [program].joined()
}

/// A process that reads a file for its text ended before its answer was whole, or was ended, and is started again (WORKER-SERVICE.md W6): `{program}` is its program's name, `{jobId}` the job, and `{resourceId}` the resource. `error` is how it ended.
///
/// protocol/specs/src/worker/messages.json, /logged/31/fields/jobId.
public func workerMessagesLoggedReaderEndedFieldsJobId(jobId: String) -> String {
  return [jobId].joined()
}

/// A process that reads a file for its text ended before its answer was whole, or was ended, and is started again (WORKER-SERVICE.md W6): `{program}` is its program's name, `{jobId}` the job, and `{resourceId}` the resource. `error` is how it ended.
///
/// protocol/specs/src/worker/messages.json, /logged/31/fields/resourceId.
public func workerMessagesLoggedReaderEndedFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is the claim, or its first 80 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/32/fields/jobId.
public func workerMessagesLoggedCitationUnfoundFieldsJobId(jobId: String) -> String {
  return [jobId].joined()
}

/// A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is the claim, or its first 80 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/32/fields/resourceId.
public func workerMessagesLoggedCitationUnfoundFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is the claim, or its first 80 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/32/fields/citedResourceId.
public func workerMessagesLoggedCitationUnfoundFieldsCitedResourceId(citedResourceId: String)
  -> String
{
  return [citedResourceId].joined()
}

/// A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is the claim, or its first 80 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/32/fields/landedPage.
public func workerMessagesLoggedCitationUnfoundFieldsLandedPage(landedPage: String) -> String {
  return [landedPage].joined()
}

/// A claim, or a list of the workers, refused for any reason but `none-pending` (P3): `{domain}` is the knowledge base's domain. `code` is the refusal's code as the SDK says it, or null where the refusal was the worker's own, and `refusal` what it said.
///
/// protocol/specs/src/worker/messages.json, /logged/33/fields/domain.
public func workerMessagesLoggedClaimDeclinedFieldsDomain(domain: String) -> String {
  return [domain].joined()
}

/// A stop asked for of the job an engine holds, as the engine hears of it (Q4): `{jobId}` is the job.
///
/// protocol/specs/src/worker/messages.json, /logged/34/fields/jobId.
public func workerMessagesLoggedCancelRequestedFieldsJobId(jobId: String) -> String {
  return [jobId].joined()
}

/// What stopped a job's work, or the settling of it (F1): `{jobId}` is the job. `error` is the failure's words, and `failureClass` its class, or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/35/fields/jobId.
public func workerMessagesLoggedJobFailedFieldsJobId(jobId: String) -> String {
  return [jobId].joined()
}

/// An end of a job that the dispatcher did not take, or that nobody answered while the client was open (F1): `{jobId}` is the job. `error` is why, in words.
///
/// protocol/specs/src/worker/messages.json, /logged/36/fields/jobId.
public func workerMessagesLoggedFailureUnsentFieldsJobId(jobId: String) -> String {
  return [jobId].joined()
}

/// A generation ended because it was not answered in its time (F9): `{provider}` is the engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/37/fields/provider.
public func workerMessagesLoggedGenerationOutOfTimeFieldsProvider(provider: String) -> String {
  return [provider].joined()
}

/// A generation ended because it was not answered in its time (F9): `{provider}` is the engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/37/fields/model.
public func workerMessagesLoggedGenerationOutOfTimeFieldsModel(model: String) -> String {
  return [model].joined()
}

/// A generation ended because it was not answered in its time (F9): `{provider}` is the engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/37/fields/label.
public func workerMessagesLoggedGenerationOutOfTimeFieldsLabel(provider: String, model: String)
  -> String
{
  return [provider, ":", model].joined()
}

/// A generation ended because it was not answered in its time (F9): `{provider}` is the engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/37/fields/boundMs.
public func workerMessagesLoggedGenerationOutOfTimeFieldsBoundMs(boundMs: String) -> String {
  return [boundMs].joined()
}

/// A piece that is asked about again in halves (F6, F7): `{depth}` is how many halvings make a half, `1` for a half of a piece of the text, `{pieceChars}` the piece's length in code points, and `{size}` the size its halves are cut at, in tokens, each in decimal digits. `error` is why, in words.
///
/// protocol/specs/src/worker/messages.json, /logged/38/fields/depth.
public func workerMessagesLoggedPieceHalvedFieldsDepth(depth: String) -> String {
  return [depth].joined()
}

/// A piece that is asked about again in halves (F6, F7): `{depth}` is how many halvings make a half, `1` for a half of a piece of the text, `{pieceChars}` the piece's length in code points, and `{size}` the size its halves are cut at, in tokens, each in decimal digits. `error` is why, in words.
///
/// protocol/specs/src/worker/messages.json, /logged/38/fields/pieceChars.
public func workerMessagesLoggedPieceHalvedFieldsPieceChars(pieceChars: String) -> String {
  return [pieceChars].joined()
}

/// A piece that is asked about again in halves (F6, F7): `{depth}` is how many halvings make a half, `1` for a half of a piece of the text, `{pieceChars}` the piece's length in code points, and `{size}` the size its halves are cut at, in tokens, each in decimal digits. `error` is why, in words.
///
/// protocol/specs/src/worker/messages.json, /logged/38/fields/nextChunkSizeTokens.
public func workerMessagesLoggedPieceHalvedFieldsNextChunkSizeTokens(size: String) -> String {
  return [size].joined()
}

/// A piece that cannot be cut smaller, whose answer was cut off and which is asked about once more (F5): `{pieceChars}` is its length in code points, and `{pieceTokens}` its tokens (D3), each in decimal digits. `error` is why, in words.
///
/// protocol/specs/src/worker/messages.json, /logged/39/fields/pieceChars.
public func workerMessagesLoggedPieceAskedAgainFieldsPieceChars(pieceChars: String) -> String {
  return [pieceChars].joined()
}

/// A piece that cannot be cut smaller, whose answer was cut off and which is asked about once more (F5): `{pieceChars}` is its length in code points, and `{pieceTokens}` its tokens (D3), each in decimal digits. `error` is why, in words.
///
/// protocol/specs/src/worker/messages.json, /logged/39/fields/pieceTokens.
public func workerMessagesLoggedPieceAskedAgainFieldsPieceTokens(pieceTokens: String) -> String {
  return [pieceTokens].joined()
}

/// A piece that cannot be cut smaller, whose extraction is taken to have missed mentions and is kept all the same (K5): `{pieceChars}` is its length in code points, `{pieceTokens}` its tokens (D3), and `{mentions}` how many mentions it found, each in decimal digits. `error` says what was found and what was counted.
///
/// protocol/specs/src/worker/messages.json, /logged/40/fields/pieceChars.
public func workerMessagesLoggedPieceKeptFieldsPieceChars(pieceChars: String) -> String {
  return [pieceChars].joined()
}

/// A piece that cannot be cut smaller, whose extraction is taken to have missed mentions and is kept all the same (K5): `{pieceChars}` is its length in code points, `{pieceTokens}` its tokens (D3), and `{mentions}` how many mentions it found, each in decimal digits. `error` says what was found and what was counted.
///
/// protocol/specs/src/worker/messages.json, /logged/40/fields/pieceTokens.
public func workerMessagesLoggedPieceKeptFieldsPieceTokens(pieceTokens: String) -> String {
  return [pieceTokens].joined()
}

/// A piece that cannot be cut smaller, whose extraction is taken to have missed mentions and is kept all the same (K5): `{pieceChars}` is its length in code points, `{pieceTokens}` its tokens (D3), and `{mentions}` how many mentions it found, each in decimal digits. `error` says what was found and what was counted.
///
/// protocol/specs/src/worker/messages.json, /logged/40/fields/salvaged.
public func workerMessagesLoggedPieceKeptFieldsSalvaged(mentions: String) -> String {
  return [mentions].joined()
}

/// An entity type of a linking job, before its first piece is asked about (K4): `{entityType}` is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer is given (D3, D21), each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/41/fields/entityTypes.
public func workerMessagesLoggedExtractionAskedFieldsEntityTypes(entityType: String) -> String {
  return [entityType].joined()
}

/// An entity type of a linking job, before its first piece is asked about (K4): `{entityType}` is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer is given (D3, D21), each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/41/fields/chars.
public func workerMessagesLoggedExtractionAskedFieldsChars(textLength: String) -> String {
  return [textLength].joined()
}

/// An entity type of a linking job, before its first piece is asked about (K4): `{entityType}` is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer is given (D3, D21), each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/41/fields/openingChunkSizeTokens.
public func workerMessagesLoggedExtractionAskedFieldsOpeningChunkSizeTokens(size: String) -> String
{
  return [size].joined()
}

/// An entity type of a linking job, before its first piece is asked about (K4): `{entityType}` is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer is given (D3, D21), each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/41/fields/ceilingChunkSizeTokens.
public func workerMessagesLoggedExtractionAskedFieldsCeilingChunkSizeTokens(ceiling: String)
  -> String
{
  return [ceiling].joined()
}

/// An entity type of a linking job, before its first piece is asked about (K4): `{entityType}` is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer is given (D3, D21), each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/41/fields/outputBudget.
public func workerMessagesLoggedExtractionAskedFieldsOutputBudget(output: String) -> String {
  return [output].joined()
}

/// An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and `{items}` how many elements the answer holds, each in decimal digits, and each length and place in code points.
///
/// protocol/specs/src/worker/messages.json, /logged/42/fields/at.
public func workerMessagesLoggedExtractionAnsweredFieldsAt(at: String) -> String {
  return [at].joined()
}

/// An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and `{items}` how many elements the answer holds, each in decimal digits, and each length and place in code points.
///
/// protocol/specs/src/worker/messages.json, /logged/42/fields/totalChars.
public func workerMessagesLoggedExtractionAnsweredFieldsTotalChars(textLength: String) -> String {
  return [textLength].joined()
}

/// An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and `{items}` how many elements the answer holds, each in decimal digits, and each length and place in code points.
///
/// protocol/specs/src/worker/messages.json, /logged/42/fields/chunkSizeTokens.
public func workerMessagesLoggedExtractionAnsweredFieldsChunkSizeTokens(size: String) -> String {
  return [size].joined()
}

/// An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and `{items}` how many elements the answer holds, each in decimal digits, and each length and place in code points.
///
/// protocol/specs/src/worker/messages.json, /logged/42/fields/pieceChars.
public func workerMessagesLoggedExtractionAnsweredFieldsPieceChars(pieceChars: String) -> String {
  return [pieceChars].joined()
}

/// An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and `{items}` how many elements the answer holds, each in decimal digits, and each length and place in code points.
///
/// protocol/specs/src/worker/messages.json, /logged/42/fields/items.
public func workerMessagesLoggedExtractionAnsweredFieldsItems(items: String) -> String {
  return [items].joined()
}

/// A count that failed, and so checked nothing (K6): `{pieceChars}` is the length of its piece in code points, in decimal digits. `error` is why, in words.
///
/// protocol/specs/src/worker/messages.json, /logged/43/fields/pieceChars.
public func workerMessagesLoggedCountFailedFieldsPieceChars(pieceChars: String) -> String {
  return [pieceChars].joined()
}

/// A count whose answer answers no count, and so checked nothing (K6): `{pieceChars}` is the length of its piece in code points, and `{elements}` how many elements the answer holds, each in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
///
/// protocol/specs/src/worker/messages.json, /logged/44/fields/pieceChars.
public func workerMessagesLoggedCountUnansweredFieldsPieceChars(pieceChars: String) -> String {
  return [pieceChars].joined()
}

/// A count whose answer answers no count, and so checked nothing (K6): `{pieceChars}` is the length of its piece in code points, and `{elements}` how many elements the answer holds, each in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
///
/// protocol/specs/src/worker/messages.json, /logged/44/fields/stopReason.
public func workerMessagesLoggedCountUnansweredFieldsStopReason(stopReason: String) -> String {
  return [stopReason].joined()
}

/// A count whose answer answers no count, and so checked nothing (K6): `{pieceChars}` is the length of its piece in code points, and `{elements}` how many elements the answer holds, each in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
///
/// protocol/specs/src/worker/messages.json, /logged/44/fields/elements.
public func workerMessagesLoggedCountUnansweredFieldsElements(elements: String) -> String {
  return [elements].joined()
}

/// A commenting or a tagging job's answer, read (D8): `{motivation}` is the job's motivation, `{proposals}` how many of the answer's elements are proposals, and `{elements}` how many it holds, each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/45/fields/motivation.
public func workerMessagesLoggedProposalsReadFieldsMotivation(motivation: String) -> String {
  return [motivation].joined()
}

/// A commenting or a tagging job's answer, read (D8): `{motivation}` is the job's motivation, `{proposals}` how many of the answer's elements are proposals, and `{elements}` how many it holds, each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/45/fields/proposals.
public func workerMessagesLoggedProposalsReadFieldsProposals(proposals: String) -> String {
  return [proposals].joined()
}

/// A commenting or a tagging job's answer, read (D8): `{motivation}` is the job's motivation, `{proposals}` how many of the answer's elements are proposals, and `{elements}` how many it holds, each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/45/fields/elements.
public func workerMessagesLoggedProposalsReadFieldsElements(elements: String) -> String {
  return [elements].joined()
}

/// A mention of another entity type than the one asked for (K4): `{exact}` is its text as the model quoted it, and `{entityType}` the type the model gave it.
///
/// protocol/specs/src/worker/messages.json, /logged/47/fields/text.
public func workerMessagesLoggedMentionOfAnotherTypeFieldsText(exact: String) -> String {
  return [exact].joined()
}

/// A mention of another entity type than the one asked for (K4): `{exact}` is its text as the model quoted it, and `{entityType}` the type the model gave it.
///
/// protocol/specs/src/worker/messages.json, /logged/47/fields/entityType.
public func workerMessagesLoggedMentionOfAnotherTypeFieldsEntityType(entityType: String) -> String {
  return [entityType].joined()
}

/// A mention whose text is nowhere in the resource (D8): `{exact}` is its text as the model quoted it, and `{entityType}` its type.
///
/// protocol/specs/src/worker/messages.json, /logged/48/fields/text.
public func workerMessagesLoggedMentionUnfoundFieldsText(exact: String) -> String {
  return [exact].joined()
}

/// A mention whose text is nowhere in the resource (D8): `{exact}` is its text as the model quoted it, and `{entityType}` its type.
///
/// protocol/specs/src/worker/messages.json, /logged/48/fields/entityType.
public func workerMessagesLoggedMentionUnfoundFieldsEntityType(entityType: String) -> String {
  return [entityType].joined()
}

/// A proposal of a highlighting, a commenting or an assessing job whose text is nowhere in the resource (D8): `{motivation}` is the job's motivation, and `{exact}` the text as the model quoted it.
///
/// protocol/specs/src/worker/messages.json, /logged/49/fields/motivation.
public func workerMessagesLoggedProposalUnfoundFieldsMotivation(motivation: String) -> String {
  return [motivation].joined()
}

/// A proposal of a highlighting, a commenting or an assessing job whose text is nowhere in the resource (D8): `{motivation}` is the job's motivation, and `{exact}` the text as the model quoted it.
///
/// protocol/specs/src/worker/messages.json, /logged/49/fields/text.
public func workerMessagesLoggedProposalUnfoundFieldsText(exact: String) -> String {
  return [exact].joined()
}

/// A proposal of a tagging job whose text is nowhere in the resource (D8): `{category}` is the category asked for, and `{exact}` the text as the model quoted it.
///
/// protocol/specs/src/worker/messages.json, /logged/50/fields/motivation.
public func workerMessagesLoggedTagUnfoundFieldsMotivation() -> String {
  return "tagging"
}

/// A proposal of a tagging job whose text is nowhere in the resource (D8): `{category}` is the category asked for, and `{exact}` the text as the model quoted it.
///
/// protocol/specs/src/worker/messages.json, /logged/50/fields/category.
public func workerMessagesLoggedTagUnfoundFieldsCategory(category: String) -> String {
  return [category].joined()
}

/// A proposal of a tagging job whose text is nowhere in the resource (D8): `{category}` is the category asked for, and `{exact}` the text as the model quoted it.
///
/// protocol/specs/src/worker/messages.json, /logged/50/fields/text.
public func workerMessagesLoggedTagUnfoundFieldsText(exact: String) -> String {
  return [exact].joined()
}

/// A span whose place may not be the one the model meant (D8): `{label}` is what it is, as `xynolog.detection.anchors` counts it under `detection.label` (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as the model quoted it, and `{anchorMethod}` how its place was found, `first-of-many` or `fuzzy-match` (definitions/tables/annotations/reconcile_cases.ml).
///
/// protocol/specs/src/worker/messages.json, /logged/51/fields/label.
public func workerMessagesLoggedAnchoredInDoubtFieldsLabel(label: String) -> String {
  return [label].joined()
}

/// A span whose place may not be the one the model meant (D8): `{label}` is what it is, as `xynolog.detection.anchors` counts it under `detection.label` (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as the model quoted it, and `{anchorMethod}` how its place was found, `first-of-many` or `fuzzy-match` (definitions/tables/annotations/reconcile_cases.ml).
///
/// protocol/specs/src/worker/messages.json, /logged/51/fields/text.
public func workerMessagesLoggedAnchoredInDoubtFieldsText(exact: String) -> String {
  return [exact].joined()
}

/// A span whose place may not be the one the model meant (D8): `{label}` is what it is, as `xynolog.detection.anchors` counts it under `detection.label` (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as the model quoted it, and `{anchorMethod}` how its place was found, `first-of-many` or `fuzzy-match` (definitions/tables/annotations/reconcile_cases.ml).
///
/// protocol/specs/src/worker/messages.json, /logged/51/fields/anchorMethod.
public func workerMessagesLoggedAnchoredInDoubtFieldsAnchorMethod(anchorMethod: String) -> String {
  return [anchorMethod].joined()
}

/// A yield job whose `task` is none of the `tasks` of definitions/tables/worker/generation_choices.ml, and is the instruction its prompt gives, as it is written (Y2): `{task}` is the task.
///
/// protocol/specs/src/worker/messages.json, /logged/52/fields/task.
public func workerMessagesLoggedTaskUnknownFieldsTask(task: String) -> String {
  return [task].joined()
}

/// A yield job whose `structure` is not empty and none of the `structures` of definitions/tables/worker/generation_choices.ml, and is what its prompt asks the document to be organized as, as it is written (Y2): `{structure}` is the structure.
///
/// protocol/specs/src/worker/messages.json, /logged/53/fields/structure.
public func workerMessagesLoggedStructureUnknownFieldsStructure(structure: String) -> String {
  return [structure].joined()
}

/// A citation of a resource the context did not show (Y4): `{resourceId}` is the id the model wrote.
///
/// protocol/specs/src/worker/messages.json, /logged/54/fields/resourceId.
public func workerMessagesLoggedCitationUnshownFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A citation of a resource the context showed, by an annotation it did not (Y4): `{resourceId}` is the resource, and `{annotationId}` the annotation's id as the model wrote it.
///
/// protocol/specs/src/worker/messages.json, /logged/55/fields/resourceId.
public func workerMessagesLoggedCitationAnnotationUnshownFieldsResourceId(resourceId: String)
  -> String
{
  return [resourceId].joined()
}

/// A citation of a resource the context showed, by an annotation it did not (Y4): `{resourceId}` is the resource, and `{annotationId}` the annotation's id as the model wrote it.
///
/// protocol/specs/src/worker/messages.json, /logged/55/fields/annotationId.
public func workerMessagesLoggedCitationAnnotationUnshownFieldsAnnotationId(annotationId: String)
  -> String
{
  return [annotationId].joined()
}

/// A mark without a claim whose source the context named only by its id (Y4): `{resourceId}` is the source.
///
/// protocol/specs/src/worker/messages.json, /logged/56/fields/resourceId.
public func workerMessagesLoggedCitationUnnamedFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A citation that comes to the annotation another of the document's citations made, as where a claim names one source twice (Y7): `{resourceId}` is the resource it cites.
///
/// protocol/specs/src/worker/messages.json, /logged/57/fields/resourceId.
public func workerMessagesLoggedCitationRepeatedFieldsResourceId(resourceId: String) -> String {
  return [resourceId].joined()
}

/// A citation of an annotation that was not to be read when the citations were made, so that its body names the cited resource alone (Y7): `{resourceId}` is the resource, and `{annotationId}` the annotation. `reason` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/58/fields/resourceId.
public func workerMessagesLoggedCitationPassageUnreadFieldsResourceId(resourceId: String) -> String
{
  return [resourceId].joined()
}

/// A citation of an annotation that was not to be read when the citations were made, so that its body names the cited resource alone (Y7): `{resourceId}` is the resource, and `{annotationId}` the annotation. `reason` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/58/fields/annotationId.
public func workerMessagesLoggedCitationPassageUnreadFieldsAnnotationId(annotationId: String)
  -> String
{
  return [annotationId].joined()
}

/// A document whose `storageUri` does not end in its media type's `extension` (definitions/tables/media_types/registry.ml), in capital letters or small (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}` the document's media type, and `{extension}` that extension.
///
/// protocol/specs/src/worker/messages.json, /logged/59/fields/jobId.
public func workerMessagesLoggedExtensionOfAnotherFormatFieldsJobId(jobId: String) -> String {
  return [jobId].joined()
}

/// A document whose `storageUri` does not end in its media type's `extension` (definitions/tables/media_types/registry.ml), in capital letters or small (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}` the document's media type, and `{extension}` that extension.
///
/// protocol/specs/src/worker/messages.json, /logged/59/fields/storageUri.
public func workerMessagesLoggedExtensionOfAnotherFormatFieldsStorageUri(storageUri: String)
  -> String
{
  return [storageUri].joined()
}

/// A document whose `storageUri` does not end in its media type's `extension` (definitions/tables/media_types/registry.ml), in capital letters or small (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}` the document's media type, and `{extension}` that extension.
///
/// protocol/specs/src/worker/messages.json, /logged/59/fields/format.
public func workerMessagesLoggedExtensionOfAnotherFormatFieldsFormat(mediaType: String) -> String {
  return [mediaType].joined()
}

/// A document whose `storageUri` does not end in its media type's `extension` (definitions/tables/media_types/registry.ml), in capital letters or small (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}` the document's media type, and `{extension}` that extension.
///
/// protocol/specs/src/worker/messages.json, /logged/59/fields/expectedExtension.
public func workerMessagesLoggedExtensionOfAnotherFormatFieldsExpectedExtension(`extension`: String)
  -> String
{
  return [`extension`].joined()
}
