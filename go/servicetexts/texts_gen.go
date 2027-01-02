// Code generated from the services' tables of protocol/specs/src — DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/service_texts/go.ml)

package servicetexts

import "fmt"

// ArchivistDerivedFilesViewPath fills
// protocol/specs/src/archivist/derived.json, /files/view/path. Each kind of
// derived file, by its name. One kind of file the Archivist makes of the
// record and can make again, as definitions/tables/archivist/derived.ml lists
// them. Each is JSON indented by two spaces. Its whole path from the state
// directory, `/`-separated. What fills each part in braces is in the table's
// `holes`.
func ArchivistDerivedFilesViewPath(shard string, resourceId string) string {
	return "resources/" + shard + "/" + resourceId + ".json"
}

// ArchivistDerivedFilesStorageUriPath fills
// protocol/specs/src/archivist/derived.json, /files/storageUri/path. Each
// kind of derived file, by its name. One kind of file the Archivist makes of
// the record and can make again, as definitions/tables/archivist/derived.ml
// lists them. Each is JSON indented by two spaces. Its whole path from the
// state directory, `/`-separated. What fills each part in braces is in the
// table's `holes`.
func ArchivistDerivedFilesStorageUriPath(shard string, uriHash string) string {
	return "projections/storage-uri/" + shard + "/" + uriHash + ".json"
}

// ArchivistLayoutFilesInferencePath fills
// protocol/specs/src/archivist/layout.json, /files/inference/path. Every kind
// of file in the folder, by its name. A file there that is of none of them is
// no part of a knowledge base. One kind of file in a knowledge base's folder,
// as `files` in definitions/tables/archivist/layout.ml lists them: where a
// file of the kind is, what it holds, who writes it, and whether it may
// change. Its whole path from the root of the working tree, `/`-separated.
// What fills each part in braces is in the table's `holes`.
func ArchivistLayoutFilesInferencePath(inferenceName string) string {
	return ".xyno/stack/inference/" + inferenceName + ".yaml"
}

// ArchivistLayoutFilesResourceEventsPath fills
// protocol/specs/src/archivist/layout.json, /files/resourceEvents/path. Every
// kind of file in the folder, by its name. A file there that is of none of
// them is no part of a knowledge base. One kind of file in a knowledge base's
// folder, as `files` in definitions/tables/archivist/layout.ml lists them:
// where a file of the kind is, what it holds, who writes it, and whether it
// may change. Its whole path from the root of the working tree,
// `/`-separated. What fills each part in braces is in the table's `holes`.
func ArchivistLayoutFilesResourceEventsPath(shard string, resourceId string, eventFile string) string {
	return ".xyno/resources/" + shard + "/" + resourceId + "/" + eventFile
}

// ArchivistLayoutFilesVocabularyEventsPath fills
// protocol/specs/src/archivist/layout.json, /files/vocabularyEvents/path.
// Every kind of file in the folder, by its name. A file there that is of none
// of them is no part of a knowledge base. One kind of file in a knowledge
// base's folder, as `files` in definitions/tables/archivist/layout.ml lists
// them: where a file of the kind is, what it holds, who writes it, and
// whether it may change. Its whole path from the root of the working tree,
// `/`-separated. What fills each part in braces is in the table's `holes`.
func ArchivistLayoutFilesVocabularyEventsPath(eventFile string) string {
	return ".xyno/vocabulary/" + eventFile
}

// ArchivistLayoutFilesPrincipalEventsPath fills
// protocol/specs/src/archivist/layout.json, /files/principalEvents/path.
// Every kind of file in the folder, by its name. A file there that is of none
// of them is no part of a knowledge base. One kind of file in a knowledge
// base's folder, as `files` in definitions/tables/archivist/layout.ml lists
// them: where a file of the kind is, what it holds, who writes it, and
// whether it may change. Its whole path from the root of the working tree,
// `/`-separated. What fills each part in braces is in the table's `holes`.
func ArchivistLayoutFilesPrincipalEventsPath(shard string, didHash string, eventFile string) string {
	return ".xyno/principals/" + shard + "/" + didHash + "/" + eventFile
}

// ArchivistLayoutFilesConversationEventsPath fills
// protocol/specs/src/archivist/layout.json, /files/conversationEvents/path.
// Every kind of file in the folder, by its name. A file there that is of none
// of them is no part of a knowledge base. One kind of file in a knowledge
// base's folder, as `files` in definitions/tables/archivist/layout.ml lists
// them: where a file of the kind is, what it holds, who writes it, and
// whether it may change. Its whole path from the root of the working tree,
// `/`-separated. What fills each part in braces is in the table's `holes`.
func ArchivistLayoutFilesConversationEventsPath(shard string, conversationId string, eventFile string) string {
	return ".xyno/conversations/" + shard + "/" + conversationId + "/" + eventFile
}

// ArchivistLayoutFilesMessagePath fills
// protocol/specs/src/archivist/layout.json, /files/message/path. Every kind
// of file in the folder, by its name. A file there that is of none of them is
// no part of a knowledge base. One kind of file in a knowledge base's folder,
// as `files` in definitions/tables/archivist/layout.ml lists them: where a
// file of the kind is, what it holds, who writes it, and whether it may
// change. Its whole path from the root of the working tree, `/`-separated.
// What fills each part in braces is in the table's `holes`.
func ArchivistLayoutFilesMessagePath(shard string, conversationId string, resourceId string) string {
	return ".xyno/conversations/" + shard + "/" + conversationId + "/" + resourceId
}

// ArchivistLayoutFilesGivenTextPath fills
// protocol/specs/src/archivist/layout.json, /files/givenText/path. Every kind
// of file in the folder, by its name. A file there that is of none of them is
// no part of a knowledge base. One kind of file in a knowledge base's folder,
// as `files` in definitions/tables/archivist/layout.ml lists them: where a
// file of the kind is, what it holds, who writes it, and whether it may
// change. Its whole path from the root of the working tree, `/`-separated.
// What fills each part in braces is in the table's `holes`.
func ArchivistLayoutFilesGivenTextPath(contentChecksum string) string {
	return ".xyno/conversations/given/" + contentChecksum
}

// ArchivistLayoutFilesAnchoredTextPath fills
// protocol/specs/src/archivist/layout.json, /files/anchoredText/path. Every
// kind of file in the folder, by its name. A file there that is of none of
// them is no part of a knowledge base. One kind of file in a knowledge base's
// folder, as `files` in definitions/tables/archivist/layout.ml lists them:
// where a file of the kind is, what it holds, who writes it, and whether it
// may change. Its whole path from the root of the working tree,
// `/`-separated. What fills each part in braces is in the table's `holes`.
func ArchivistLayoutFilesAnchoredTextPath(shard string, resourceId string, contentChecksum string) string {
	return ".xyno/resources/" + shard + "/" + resourceId + "/" + contentChecksum + ".json"
}

// ArchivistLayoutStreamsResourceName fills
// protocol/specs/src/archivist/layout.json, /streams/resource/name. Each kind
// of stream the record has, as definitions/tables/bus/registry.ml says which
// kind an event is in: what a stream of it is called, and its directory. A
// resource's stream. The stream's name: what follows the knowledge base's DID
// and a `/` in a link to what it is of.
func ArchivistLayoutStreamsResourceName(resourceId string) string {
	return "resources/" + resourceId
}

// ArchivistLayoutStreamsResourceDirectory fills
// protocol/specs/src/archivist/layout.json, /streams/resource/directory. Each
// kind of stream the record has, as definitions/tables/bus/registry.ml says
// which kind an event is in: what a stream of it is called, and its
// directory. A resource's stream. Its directory, from the root of the working
// tree.
func ArchivistLayoutStreamsResourceDirectory(shard string, resourceId string) string {
	return ".xyno/resources/" + shard + "/" + resourceId
}

// ArchivistLayoutStreamsPrincipalName fills
// protocol/specs/src/archivist/layout.json, /streams/principal/name. Each
// kind of stream the record has, as definitions/tables/bus/registry.ml says
// which kind an event is in: what a stream of it is called, and its
// directory. A person's stream, or an agent's. The stream's name, as a
// resource's is.
func ArchivistLayoutStreamsPrincipalName(principalDid string) string {
	return "principals/" + principalDid
}

// ArchivistLayoutStreamsPrincipalDirectory fills
// protocol/specs/src/archivist/layout.json, /streams/principal/directory.
// Each kind of stream the record has, as definitions/tables/bus/registry.ml
// says which kind an event is in: what a stream of it is called, and its
// directory. A person's stream, or an agent's. Its directory, from the root
// of the working tree.
func ArchivistLayoutStreamsPrincipalDirectory(shard string, didHash string) string {
	return ".xyno/principals/" + shard + "/" + didHash
}

// ArchivistLayoutStreamsConversationName fills
// protocol/specs/src/archivist/layout.json, /streams/conversation/name. Each
// kind of stream the record has, as definitions/tables/bus/registry.ml says
// which kind an event is in: what a stream of it is called, and its
// directory. A conversation's stream. Its directory also holds the files of
// the conversation's messages, each named by its resource's id, which is no
// event file's name. The stream's name, as a resource's is.
func ArchivistLayoutStreamsConversationName(conversationId string) string {
	return "conversations/" + conversationId
}

// ArchivistLayoutStreamsConversationDirectory fills
// protocol/specs/src/archivist/layout.json, /streams/conversation/directory.
// Each kind of stream the record has, as definitions/tables/bus/registry.ml
// says which kind an event is in: what a stream of it is called, and its
// directory. A conversation's stream. Its directory also holds the files of
// the conversation's messages, each named by its resource's id, which is no
// event file's name. Its directory, from the root of the working tree.
func ArchivistLayoutStreamsConversationDirectory(shard string, conversationId string) string {
	return ".xyno/conversations/" + shard + "/" + conversationId
}

// ArchivistLayoutEventFileName fills
// protocol/specs/src/archivist/layout.json, /eventFile/name. The files of a
// stream. A file's name, `{number}` its number in `digits` decimal digits.
func ArchivistLayoutEventFileName(number uint64) string {
	return "events-" + fmt.Sprintf("%06d", number) + ".jsonl"
}

// ArchivistMessagesBootNoProjectFile fills
// protocol/specs/src/archivist/messages.json, /boot/0/refusal. The working
// tree commits no project file, so it declares no `site.domain` (step 3).
func ArchivistMessagesBootNoProjectFile() string {
	return "The knowledge base commits no .xyno/config.yaml, so declares no site.domain: it is the identity this knowledge base acts under, and the audience it accepts tokens for"
}

// ArchivistMessagesBootMisplacedEvents fills
// protocol/specs/src/archivist/messages.json, /boot/1/refusal. The tree holds
// an event file, one named as `eventFile` in
// definitions/tables/archivist/layout.ml says, somewhere in the knowledge
// base's folder where no stream is (step 3): `{root}` is the document's
// `root`, and `{file}` the file's path from it, `/`-separated. Of several,
// any one is named.
func ArchivistMessagesBootMisplacedEvents(root string, file string) string {
	return "The knowledge base at " + root + " holds events where no log is kept, in " + file + ". Nothing was changed. Move that log to its place, or delete it, and start again."
}

// ArchivistMessagesBootNotACheckout fills
// protocol/specs/src/archivist/messages.json, /boot/2/refusal. The project
// file says `git.sync` is true, and git cannot be run in the root or says it
// is not inside a work tree (step 6): `{root}` is the document's `root`, and
// `{why}` git's or the system's reason, which varies.
func ArchivistMessagesBootNotACheckout(root string, why string) string {
	return "The knowledge base's project file says git.sync is true, and " + root + " is not a git checkout (" + why + "). Make it one (git init), or set git.sync to false."
}

// ArchivistMessagesBootGatewaySilent fills
// protocol/specs/src/archivist/messages.json, /boot/3/refusal. The gateway
// does not answer its protected-resource metadata (step 5): `{gateway}` is
// the document's `gatewayUrl`, and `{reason}` why, which varies.
func ArchivistMessagesBootGatewaySilent(gateway string, reason string) string {
	return "The gateway at " + gateway + " did not say which knowledge base it serves (/.well-known/oauth-protected-resource): " + reason
}

// ArchivistMessagesBootGatewayElsewhere fills
// protocol/specs/src/archivist/messages.json, /boot/4/refusal. The gateway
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
// reply that cannot be sent, once the transport gives up, but a
// `mark:commit-ok`, which is logged and not answered (ARCHIVIST.md §
// Commands): `{why}` is why, which varies.
func ArchivistMessagesUnsentNotSent(why string) string {
	return "The answer could not be sent: " + why
}

// ArchivistMessagesRefusalsJobHalfCited fills
// protocol/specs/src/archivist/messages.json, /refusals/0/message. A command
// that has one of `jobId` and `attempt` and not the other.
func ArchivistMessagesRefusalsJobHalfCited(channel string) string {
	return channel + " refused: a write for a job names both `jobId` and `attempt`"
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
// citing a job that its sender was not the last to take: `{jobId}` is the
// cited job, `{holder}` the `holder` of its last `job:assigned`, and
// `{writer}` the command's sender.
func ArchivistMessagesRefusalsNotTheHolder(channel string, jobId string, holder string, writer string) string {
	return channel + " refused: job " + jobId + "'s recorded holder is " + holder + ", not the writer " + writer
}

// ArchivistMessagesRefusalsAttemptNotOpen fills
// protocol/specs/src/archivist/messages.json, /refusals/3/message. A command
// citing an attempt of its sender's that is not the job's last, or is over:
// `{attempt}` is the attempt, and `{jobId}` the cited job.
func ArchivistMessagesRefusalsAttemptNotOpen(channel string, attempt string, jobId string) string {
	return channel + " refused: attempt " + attempt + " of job " + jobId + " is not open"
}

// ArchivistMessagesRefusalsJobNotForThis fills
// protocol/specs/src/archivist/messages.json, /refusals/4/message. A command
// that writes what the cited job is not for (ARCHIVIST.md § What a job is
// for): `{jobId}` is the cited job, and `{resourceId}` the resource the
// command writes on, or, for `yield:create`, names in `generatedFrom`.
func ArchivistMessagesRefusalsJobNotForThis(channel string, jobId string, resourceId string) string {
	return channel + " refused: job " + jobId + " does not ask for this of " + resourceId
}

// ArchivistMessagesRefusalsJobMadeAnother fills
// protocol/specs/src/archivist/messages.json, /refusals/5/message. A command
// citing a job that has made its resource, and that would record another than
// the one there: `{jobId}` is the cited job, and `{resourceId}` the resource
// it made.
func ArchivistMessagesRefusalsJobMadeAnother(channel string, jobId string, resourceId string) string {
	return channel + " refused: job " + jobId + " has made " + resourceId + ", from other fields or other content"
}

// ArchivistMessagesRefusalsAnnotationElsewhere fills
// protocol/specs/src/archivist/messages.json, /refusals/6/message. An
// annotation whose target is not the resource the command names: `{source}`
// is the target's, and `{resourceId}` the command's.
func ArchivistMessagesRefusalsAnnotationElsewhere(channel string, source string, resourceId string) string {
	return channel + " refused: an annotation is recorded on the resource it targets, " + source + ", and not on " + resourceId
}

// ArchivistMessagesRefusalsSourcelessCreate fills
// protocol/specs/src/archivist/messages.json, /refusals/7/message. A
// `yield:create` that cites a job and names no `generatedFrom.resourceId`.
func ArchivistMessagesRefusalsSourcelessCreate() string {
	return "yield:create refused: a create citing a job must name the source resource its job was assigned on (generatedFrom.resourceId)"
}

// ArchivistMessagesRefusalsAnnotationWithProvenance fills
// protocol/specs/src/archivist/messages.json, /refusals/8/message. An
// annotation that arrives with a member the knowledge base sets: `{member}`
// is the first it has of `creator`, `generator`, `wasAttributedTo`,
// `instrument`, in that order, and `{annotationId}` is its `id`. What it was
// made with is said beside it, in the command's own `instrument`.
func ArchivistMessagesRefusalsAnnotationWithProvenance(channel string, member string, annotationId string) string {
	return channel + " refused: `" + member + "` on annotation " + annotationId + " is set by the knowledge base, never sent on an annotation"
}

// ArchivistMessagesRefusalsNotAnnotatable fills
// protocol/specs/src/archivist/messages.json, /refusals/9/message. A target
// whose resource's content cannot be annotated: `{mediaType}` is its media
// type.
func ArchivistMessagesRefusalsNotAnnotatable(mediaType string) string {
	return "\"" + mediaType + "\" cannot be annotated"
}

// ArchivistMessagesRefusalsUpdateNotTheDisplay fills
// protocol/specs/src/archivist/messages.json, /refusals/10/message. New
// content at a place the resource's display is not at, or for a resource the
// record holds no display of: `{uri}` is the URI.
func ArchivistMessagesRefusalsUpdateNotTheDisplay(uri string) string {
	return "The resource's display is not at this storage URI: " + uri
}

// ArchivistMessagesRefusalsStorageUriScheme fills
// protocol/specs/src/archivist/messages.json, /refusals/11/message. A storage
// URI that does not begin `file://`: `{uri}` is the URI.
func ArchivistMessagesRefusalsStorageUriScheme(uri string) string {
	return "Invalid storage URI (must start with file://): " + uri
}

// ArchivistMessagesRefusalsStorageUriOutside fills
// protocol/specs/src/archivist/messages.json, /refusals/12/message. A storage
// URI that begins `file://` and either names the working tree's root or has a
// `..` part: `{uri}` is the URI.
func ArchivistMessagesRefusalsStorageUriOutside(uri string) string {
	return "Invalid storage URI (must name a file inside the working tree): " + uri
}

// ArchivistMessagesRefusalsStorageUriHidden fills
// protocol/specs/src/archivist/messages.json, /refusals/13/message. A storage
// URI that is neither `storage-uri-scheme`'s nor `storage-uri-outside`'s and
// has a part that begins `.`, what prints nothing passed over, and is not `.`
// alone: the event log, the project file and git's own files are in such
// places. `{uri}` is the URI.
func ArchivistMessagesRefusalsStorageUriHidden(uri string) string {
	return "Invalid storage URI (must not name a hidden file or directory): " + uri
}

// ArchivistMessagesRefusalsStorageUriTaken fills
// protocol/specs/src/archivist/messages.json, /refusals/14/message. A new
// resource at a place a resource holds, by whatever name of the place, though
// that resource be archived or its file be gone: `{uri}` is the URI the
// command names.
func ArchivistMessagesRefusalsStorageUriTaken(uri string) string {
	return "Another resource is at this storage URI: " + uri
}

// ArchivistMessagesRefusalsChecksumMismatch fills
// protocol/specs/src/archivist/messages.json, /refusals/15/message. Content
// registered whose file is not the checksum expected: `{uri}` is the URI,
// `{expected}` the first 8 characters of the checksum expected, and
// `{actual}` the first 8 of the file's.
func ArchivistMessagesRefusalsChecksumMismatch(uri string, expected string, actual string) string {
	return "Checksum mismatch for " + uri + ": expected " + expected + "... but got " + actual + "...\nThe file on disk differs from the recorded checksum. Has it been modified since staging?"
}

// ArchivistMessagesRefusalsEntityTypeNotRegistered fills
// protocol/specs/src/archivist/messages.json, /refusals/16/message. Types to
// add that are not in the vocabulary: `{types}` is each that is not, in the
// order the command names them, joined by `, `.
func ArchivistMessagesRefusalsEntityTypeNotRegistered(types string) string {
	return "Entity type not registered: " + types
}

// ArchivistMessagesRefusalsResourceNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/17/message. A
// resource with no events; for `mark:create-request`, also one whose view
// holds no display, so names no media type to annotate; and for
// `yield:create`, one whose annotation `generatedFrom` names, which the new
// resource would be linked from.
func ArchivistMessagesRefusalsResourceNotFound() string {
	return "Resource not found"
}

// ArchivistMessagesRefusalsAnnotatedResourceNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/18/message. An
// annotation asked for on a resource the Archivist holds no view of:
// `{resourceId}` is the resource's id.
func ArchivistMessagesRefusalsAnnotatedResourceNotFound(resourceId string) string {
	return "Resource " + resourceId + " not found in view storage"
}

// ArchivistMessagesRefusalsAnnotationNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/19/message. An
// annotation the resource's view does not hold.
func ArchivistMessagesRefusalsAnnotationNotFound() string {
	return "Annotation not found"
}

// ArchivistMessagesRefusalsPathEscapes fills
// protocol/specs/src/archivist/messages.json, /refusals/20/message. A path
// outside the working tree.
func ArchivistMessagesRefusalsPathEscapes() string {
	return "path escapes project root"
}

// ArchivistMessagesRefusalsPathNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/21/message. A path of
// the working tree that is not there.
func ArchivistMessagesRefusalsPathNotFound() string {
	return "path not found"
}

// ArchivistMessagesRefusalsCloneSourceNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/22/message. A token
// asked for a resource with no view.
func ArchivistMessagesRefusalsCloneSourceNotFound() string {
	return "Resource not found"
}

// ArchivistMessagesRefusalsCloneContentNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/23/message. A token
// asked for a resource whose content is not in the working tree.
func ArchivistMessagesRefusalsCloneContentNotFound() string {
	return "Resource content not found"
}

// ArchivistMessagesRefusalsInvalidToken fills
// protocol/specs/src/archivist/messages.json, /refusals/24/message. A token
// the Archivist did not issue, or has forgotten or spent.
func ArchivistMessagesRefusalsInvalidToken() string {
	return "Invalid or expired token"
}

// ArchivistMessagesRefusalsTokenExpired fills
// protocol/specs/src/archivist/messages.json, /refusals/25/message. A token
// issued more than fifteen minutes before.
func ArchivistMessagesRefusalsTokenExpired() string {
	return "Token expired"
}

// ArchivistMessagesRefusalsTokenSourceNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/26/message. A token
// whose resource is no longer held.
func ArchivistMessagesRefusalsTokenSourceNotFound() string {
	return "Source resource not found"
}

// ArchivistMessagesRefusalsConversationNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/27/message. A
// conversation that has no turn: only a turn begins one.
func ArchivistMessagesRefusalsConversationNotFound() string {
	return "Conversation not found"
}

// ArchivistMessagesRefusalsRunNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/28/message. A run the
// conversation does not have: `{runId}` is the run.
func ArchivistMessagesRefusalsRunNotFound(runId string) string {
	return "Run " + runId + " is not in the conversation"
}

// ArchivistMessagesRefusalsTurnNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/29/message. A turn to
// come after, to answer or to show from that the conversation does not have:
// `{turnId}` is the turn. A conversation that has no turn yet has none to
// come after.
func ArchivistMessagesRefusalsTurnNotFound(turnId string) string {
	return "Turn " + turnId + " is not in the conversation"
}

// ArchivistMessagesRefusalsMessageNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/30/message. A turn
// whose message is a resource with no view, or with no display.
func ArchivistMessagesRefusalsMessageNotFound() string {
	return "Resource not found"
}

// ArchivistMessagesRefusalsIdTaken fills
// protocol/specs/src/archivist/messages.json, /refusals/31/message. An id the
// conversation has for something else, or for what another principal sent:
// `{kind}` is `turn`, `run` or `call`, and `{id}` the id. For
// `conversation:return-tool` it is a call that has another result. For
// `conversation:call-tools` it is the first call, in the command's order,
// whose id its run has, where the command is not the very one recorded; or
// whose id the command has twice.
func ArchivistMessagesRefusalsIdTaken(kind string, id string) string {
	return "Another " + kind + " is recorded under this id: " + id
}

// ArchivistMessagesRefusalsRunOver fills
// protocol/specs/src/archivist/messages.json, /refusals/32/message. A run
// that is over, by its turn or by its end, and whose ending is not this
// command: `{runId}` is the run.
func ArchivistMessagesRefusalsRunOver(runId string) string {
	return "Run " + runId + " is over"
}

// ArchivistMessagesRefusalsAnswerElsewhere fills
// protocol/specs/src/archivist/messages.json, /refusals/33/message. A turn
// made by a run that does not come after the turn the run answers, next or
// further on: `{turnId}` is the turn the run answers, and `{runId}` the run.
func ArchivistMessagesRefusalsAnswerElsewhere(turnId string, runId string) string {
	return "The turn does not come after turn " + turnId + ", which run " + runId + " answers"
}

// ArchivistMessagesRefusalsShownElsewhere fills
// protocol/specs/src/archivist/messages.json, /refusals/34/message. A turn to
// show from that is not the turn the run answers, nor on the way back from
// it: `{turnId}` is the turn to show from, and `{answersTurnId}` the one the
// run answers.
func ArchivistMessagesRefusalsShownElsewhere(turnId string, answersTurnId string) string {
	return "Turn " + turnId + " is not on the way back from turn " + answersTurnId
}

// ArchivistMessagesRefusalsNotAGivenText fills
// protocol/specs/src/archivist/messages.json, /refusals/35/message. A text
// the model is given by a resource that is not there, or was made as neither
// instructions nor tool definitions: `{resourceId}` is the resource.
func ArchivistMessagesRefusalsNotAGivenText(resourceId string) string {
	return "Resource " + resourceId + " holds no text given to a model"
}

// ArchivistMessagesRefusalsCallNotFound fills
// protocol/specs/src/archivist/messages.json, /refusals/36/message. A result
// of a call the run did not make: `{callId}` is the call, and `{runId}` the
// run.
func ArchivistMessagesRefusalsCallNotFound(runId string, callId string) string {
	return "Run " + runId + " made no call " + callId
}

// ArchivistMessagesRefusalsContentFixed fills
// protocol/specs/src/archivist/messages.json, /refusals/37/message. New
// content for a resource made for a conversation: `{resourceId}` is the
// resource, and `{madeAs}` what it was made as.
func ArchivistMessagesRefusalsContentFixed(resourceId string, madeAs string) string {
	return "The content of resource " + resourceId + " does not change: it was made as " + madeAs
}

// ArchivistMessagesHttpStreamListingFailed fills
// protocol/specs/src/archivist/messages.json, /http/0/error. A listing of the
// log's streams that failed.
func ArchivistMessagesHttpStreamListingFailed() string {
	return "stream listing failed"
}

// ArchivistMessagesHttpResourceEventsBadRequest fills
// protocol/specs/src/archivist/messages.json, /http/1/error. A `fromSequence`
// that is not an integer of at least 1 in decimal digits, or an id that is
// not one.
func ArchivistMessagesHttpResourceEventsBadRequest() string {
	return "resourceId path segment and integer fromSequence >= 1 are required"
}

// ArchivistMessagesHttpResourceEventsReadFailed fills
// protocol/specs/src/archivist/messages.json, /http/2/error. A read of the
// stream that failed.
func ArchivistMessagesHttpResourceEventsReadFailed() string {
	return "event read failed"
}

// ArchivistMessagesHttpVocabularyEventsBadRequest fills
// protocol/specs/src/archivist/messages.json, /http/3/error. A `fromSequence`
// that is not an integer of at least 1 in decimal digits.
func ArchivistMessagesHttpVocabularyEventsBadRequest() string {
	return "integer fromSequence >= 1 is required"
}

// ArchivistMessagesHttpVocabularyEventsReadFailed fills
// protocol/specs/src/archivist/messages.json, /http/4/error. A read of the
// stream that failed.
func ArchivistMessagesHttpVocabularyEventsReadFailed() string {
	return "event read failed"
}

// ArchivistMessagesHttpPrincipalEventsBadRequest fills
// protocol/specs/src/archivist/messages.json, /http/5/error. A `fromSequence`
// that is not an integer of at least 1 in decimal digits, or an id that is
// not one.
func ArchivistMessagesHttpPrincipalEventsBadRequest() string {
	return "principalDid path segment and integer fromSequence >= 1 are required"
}

// ArchivistMessagesHttpPrincipalEventsReadFailed fills
// protocol/specs/src/archivist/messages.json, /http/6/error. A read of the
// stream that failed.
func ArchivistMessagesHttpPrincipalEventsReadFailed() string {
	return "event read failed"
}

// ArchivistMessagesHttpConversationEventsBadRequest fills
// protocol/specs/src/archivist/messages.json, /http/7/error. A `fromSequence`
// that is not an integer of at least 1 in decimal digits, or an id that is
// not one.
func ArchivistMessagesHttpConversationEventsBadRequest() string {
	return "conversationId path segment and integer fromSequence >= 1 are required"
}

// ArchivistMessagesHttpConversationEventsReadFailed fills
// protocol/specs/src/archivist/messages.json, /http/8/error. A read of the
// stream that failed.
func ArchivistMessagesHttpConversationEventsReadFailed() string {
	return "event read failed"
}

// ArchivistMessagesHttpContentReadFailed fills
// protocol/specs/src/archivist/messages.json, /http/9/error. A file missing
// from the working tree.
func ArchivistMessagesHttpContentReadFailed() string {
	return "content read failed"
}

// ArchivistMessagesHttpContentNoResource fills
// protocol/specs/src/archivist/messages.json, /http/10/error. No view of the
// resource: `{id}` is the path's id.
func ArchivistMessagesHttpContentNoResource(id string) string {
	return "Resource not found: " + id
}

// ArchivistMessagesHttpContentNoRepresentation fills
// protocol/specs/src/archivist/messages.json, /http/11/error. A view with no
// display, or one with no storage URI, and a read whose `Accept` does not
// name `application/ld+json`: `{id}` is the path's id.
func ArchivistMessagesHttpContentNoRepresentation(id string) string {
	return "Resource representation not found: no storageUri for " + id
}

// ArchivistMessagesHttpContentNoChecksum fills
// protocol/specs/src/archivist/messages.json, /http/12/error. A `checksum`
// that none of the resource's representations has: `{id}` is the path's id,
// and `{checksum}` the checksum as it was asked.
func ArchivistMessagesHttpContentNoChecksum(id string, checksum string) string {
	return "Resource representation not found: " + id + " holds none with checksum " + checksum
}

// ArchivistMessagesHttpContentTextNotYet fills
// protocol/specs/src/archivist/messages.json, /http/13/error. A read with no
// `checksum` whose `Accept` allows an anchored text and nothing the resource
// has, where the text of its display's type is derived and none has been read
// from its present bytes: `{id}` is the path's id.
func ArchivistMessagesHttpContentTextNotYet(id string) string {
	return "Not acceptable: no anchored text of " + id + " has been read from its present content"
}

// ArchivistMessagesHttpContentNoSuchType fills
// protocol/specs/src/archivist/messages.json, /http/14/error. Any other read
// with no `checksum` whose `Accept` allows nothing the resource has: `{id}`
// is the path's id.
func ArchivistMessagesHttpContentNoSuchType(id string) string {
	return "Not acceptable: " + id + " holds no representation of a media type that Accept allows"
}

// ArchivistMessagesHttpContentRangeNotSatisfiable fills
// protocol/specs/src/archivist/messages.json, /http/15/error. A `Range` that
// is answered 416 by contract/TRANSPORT-HTTP.md § A range of a resource's
// bytes: `{length}` is how many bytes the representation holds.
func ArchivistMessagesHttpContentRangeNotSatisfiable(length string) string {
	return "Range not satisfiable: the representation holds " + length + " bytes"
}

// ArchivistMessagesHttpAnnotationsNotFound fills
// protocol/specs/src/archivist/messages.json, /http/16/error. No view of the
// resource, or an id that is not one.
func ArchivistMessagesHttpAnnotationsNotFound() string {
	return "Resource not found"
}

// ArchivistMessagesHttpUploadUnattributed fills
// protocol/specs/src/archivist/messages.json, /http/17/error. An upload
// without `Xynolog-Principal`.
func ArchivistMessagesHttpUploadUnattributed() string {
	return "Xynolog-Principal is required: the record attributes every resource to someone"
}

// ArchivistMessagesHttpUploadNotMultipart fills
// protocol/specs/src/archivist/messages.json, /http/18/error. A body that is
// not `multipart/form-data`.
func ArchivistMessagesHttpUploadNotMultipart() string {
	return "The body is not multipart/form-data"
}

// ArchivistMessagesHttpUploadUnsupportedMedia fills
// protocol/specs/src/archivist/messages.json, /http/19/error. A `format`, the
// display's or a further file's, whose media type is not one Xynolog knows:
// `{type}` is the media type.
func ArchivistMessagesHttpUploadUnsupportedMedia(type_ string) string {
	return "Unsupported media type: " + type_
}

// ArchivistMessagesHttpUploadKeyReused fills
// protocol/specs/src/archivist/messages.json, /http/20/error. An
// `Idempotency-Key` whose resource was recorded from other fields or other
// bytes of the display, a copy's key sent with no clone token, or a new
// resource's sent with one.
func ArchivistMessagesHttpUploadKeyReused() string {
	return "This Idempotency-Key names a resource recorded from other fields or other bytes"
}

// ArchivistMessagesHttpUploadSourceNotFound fills
// protocol/specs/src/archivist/messages.json, /http/21/error. An upload that
// names an annotation it was made for, on a resource with no events.
func ArchivistMessagesHttpUploadSourceNotFound() string {
	return "Resource not found"
}

// ArchivistMessagesHttpUploadJobNotHeld fills
// protocol/specs/src/archivist/messages.json, /http/22/error. An upload for a
// job in an attempt that its sender does not hold or that is over:
// `{refusal}` is the refusal's message, as `refusals` states it of
// `yield:create` for `unassigned-job`, `not-the-holder` or
// `attempt-not-open`.
func ArchivistMessagesHttpUploadJobNotHeld(refusal string) string {
	return refusal
}

// ArchivistMessagesHttpUploadJobNotForThis fills
// protocol/specs/src/archivist/messages.json, /http/23/error. An upload that
// cites a job by one of `jobId` and `attempt`, cites one and names no
// resource it was made from, or is not what the job is for: `{refusal}` is
// the refusal's message, as `refusals` states it of `yield:create` for
// `job-half-cited`, `sourceless-create` or `job-not-for-this`.
func ArchivistMessagesHttpUploadJobNotForThis(refusal string) string {
	return refusal
}

// ArchivistMessagesHttpUploadJobMadeAnother fills
// protocol/specs/src/archivist/messages.json, /http/24/error. An upload for a
// job that has made its resource, from other fields or other bytes of the
// display: `{refusal}` is the refusal's message, as `refusals` states it of
// `yield:create` for `job-made-another`.
func ArchivistMessagesHttpUploadJobMadeAnother(refusal string) string {
	return refusal
}

// ArchivistMessagesHttpUploadRefused fills
// protocol/specs/src/archivist/messages.json, /http/25/error. Bytes that
// could not be stored, the display's or a further file's, or a record that
// could not be written or is refused, a further file's or a link's among
// them: `{refusal}` says why. For a file that could not be stored it has the
// file's `storageUri`, and for a refused copy it is as `refusals` states it
// for `yield:clone-create`.
func ArchivistMessagesHttpUploadRefused(refusal string) string {
	return refusal
}

// ArchivistMessagesHttpRepresentationUnattributed fills
// protocol/specs/src/archivist/messages.json, /http/26/error. A file added
// without `Xynolog-Principal`.
func ArchivistMessagesHttpRepresentationUnattributed() string {
	return "Xynolog-Principal is required: the record attributes every resource to someone"
}

// ArchivistMessagesHttpRepresentationNotMultipart fills
// protocol/specs/src/archivist/messages.json, /http/27/error. A body that is
// not `multipart/form-data`.
func ArchivistMessagesHttpRepresentationNotMultipart() string {
	return "The body is not multipart/form-data"
}

// ArchivistMessagesHttpRepresentationUnsupportedMedia fills
// protocol/specs/src/archivist/messages.json, /http/28/error. A `format`
// whose media type is not one Xynolog knows: `{type}` is the media type.
func ArchivistMessagesHttpRepresentationUnsupportedMedia(type_ string) string {
	return "Unsupported media type: " + type_
}

// ArchivistMessagesHttpRepresentationNotAnAnchoredText fills
// protocol/specs/src/archivist/messages.json, /http/29/error. An anchored
// text whose bytes do not unpack, as definitions/tables/text/unpack_cases.ml
// says: `{why}` is why, which varies.
func ArchivistMessagesHttpRepresentationNotAnAnchoredText(why string) string {
	return "The file is not an anchored text: " + why
}

// ArchivistMessagesHttpRepresentationTextHalfCited fills
// protocol/specs/src/archivist/messages.json, /http/30/error. An anchored
// text whose upload has one of `jobId` and `attempt` and not the other.
func ArchivistMessagesHttpRepresentationTextHalfCited() string {
	return "A text for a job names both `jobId` and `attempt`"
}

// ArchivistMessagesHttpRepresentationTextUnassigned fills
// protocol/specs/src/archivist/messages.json, /http/31/error. An anchored
// text citing a job that the resource's log holds no `job:assigned` of, and
// that did not make the resource: `{jobId}` is the cited job, and
// `{resourceId}` the resource.
func ArchivistMessagesHttpRepresentationTextUnassigned(resourceId string, jobId string) string {
	return "The log of " + resourceId + " holds no assignment of job " + jobId + ", and the job did not make it"
}

// ArchivistMessagesHttpRepresentationTextNotTheHolder fills
// protocol/specs/src/archivist/messages.json, /http/32/error. An anchored
// text citing a job that its sender was not the last to take: `{jobId}` is
// the cited job, `{holder}` the `holder` of its last `job:assigned`, and
// `{writer}` the upload's sender.
func ArchivistMessagesHttpRepresentationTextNotTheHolder(jobId string, holder string, writer string) string {
	return "Job " + jobId + "'s recorded holder is " + holder + ", not " + writer
}

// ArchivistMessagesHttpRepresentationTextAttemptNotOpen fills
// protocol/specs/src/archivist/messages.json, /http/33/error. An anchored
// text citing an attempt of its sender's that is not the job's last, or is
// over: `{attempt}` is the attempt, and `{jobId}` the cited job.
func ArchivistMessagesHttpRepresentationTextAttemptNotOpen(attempt string, jobId string) string {
	return "Attempt " + attempt + " of job " + jobId + " is not open"
}

// ArchivistMessagesHttpRepresentationTextOfAnotherJob fills
// protocol/specs/src/archivist/messages.json, /http/34/error. An anchored
// text citing a job that is not for the text of this resource (ARCHIVIST.md §
// What a job is for): `{jobId}` is the cited job, and `{resourceId}` the
// resource.
func ArchivistMessagesHttpRepresentationTextOfAnotherJob(jobId string, resourceId string) string {
	return "Job " + jobId + " does not ask for the text of " + resourceId
}

// ArchivistMessagesHttpRepresentationTextNotDerived fills
// protocol/specs/src/archivist/messages.json, /http/35/error. An anchored
// text for a resource whose display has none: `{type}` is the display's media
// type, or `no display`.
func ArchivistMessagesHttpRepresentationTextNotDerived(type_ string) string {
	return "This resource's text is not derived: " + type_
}

// ArchivistMessagesHttpRepresentationTextOfOtherContent fills
// protocol/specs/src/archivist/messages.json, /http/36/error. An anchored
// text whose `contentChecksum` is that of no content the resource's log has
// given its display.
func ArchivistMessagesHttpRepresentationTextOfOtherContent() string {
	return "This text was read from content the resource never had"
}

// ArchivistMessagesHttpRepresentationTextReplaced fills
// protocol/specs/src/archivist/messages.json, /http/37/error. An anchored
// text whose `replaces` is not the checksum of the one its content has, or
// that has none where its content has one: `{checksum}` is the checksum of
// the one that content has, or `none`.
func ArchivistMessagesHttpRepresentationTextReplaced(checksum string) string {
	return "This content has another anchored text: " + checksum
}

// ArchivistMessagesHttpRepresentationNoResource fills
// protocol/specs/src/archivist/messages.json, /http/38/error. No view of the
// resource, or an id that is not one.
func ArchivistMessagesHttpRepresentationNoResource() string {
	return "Resource not found"
}

// ArchivistMessagesHttpRepresentationRefused fills
// protocol/specs/src/archivist/messages.json, /http/39/error. Bytes that
// could not be stored, or a record that is refused: `{refusal}` says why, and
// has the `storageUri` of a file that could not be stored.
func ArchivistMessagesHttpRepresentationRefused(refusal string) string {
	return refusal
}

// ArchivistMessagesHttpMessageUnattributed fills
// protocol/specs/src/archivist/messages.json, /http/40/error. A message
// without `Xynolog-Principal`.
func ArchivistMessagesHttpMessageUnattributed() string {
	return "Xynolog-Principal is required: the record attributes every resource to someone"
}

// ArchivistMessagesHttpMessageNotAnId fills
// protocol/specs/src/archivist/messages.json, /http/41/error. An id of the
// path that is not one: `{name}` is the path's parameter, `conversationId` or
// `turnId`.
func ArchivistMessagesHttpMessageNotAnId(name string) string {
	return name + " is not an id"
}

// ArchivistMessagesHttpMessageNotMultipart fills
// protocol/specs/src/archivist/messages.json, /http/42/error. A body that is
// not `multipart/form-data`.
func ArchivistMessagesHttpMessageNotMultipart() string {
	return "The body is not multipart/form-data"
}

// ArchivistMessagesHttpMessageUnsupportedMedia fills
// protocol/specs/src/archivist/messages.json, /http/43/error. A `format`
// whose media type is not one Xynolog knows: `{type}` is the media type.
func ArchivistMessagesHttpMessageUnsupportedMedia(type_ string) string {
	return "Unsupported media type: " + type_
}

// ArchivistMessagesHttpMessageMisplaced fills
// protocol/specs/src/archivist/messages.json, /http/44/error. A turn the
// conversation cannot take: `{refusal}` is as `refusals` states it for
// `yield:add-turn`, where that is `turn-not-found`, `run-not-found`,
// `run-over` or `answer-elsewhere`.
func ArchivistMessagesHttpMessageMisplaced(refusal string) string {
	return refusal
}

// ArchivistMessagesHttpMessageAnother fills
// protocol/specs/src/archivist/messages.json, /http/45/error. A turn the
// conversation has, sent by another principal, with other fields or with
// other bytes: `{turnId}` is the turn. What was sent with the same two ids
// and recorded without its turn is held to the same.
func ArchivistMessagesHttpMessageAnother(turnId string) string {
	return "Another turn is recorded under this id: " + turnId
}

// ArchivistMessagesHttpMessageRefused fills
// protocol/specs/src/archivist/messages.json, /http/46/error. Bytes that
// could not be stored, or a record that is refused: `{refusal}` says why.
func ArchivistMessagesHttpMessageRefused(refusal string) string {
	return refusal
}

// ArchivistMessagesHttpGivenUnattributed fills
// protocol/specs/src/archivist/messages.json, /http/47/error. A text without
// `Xynolog-Principal`.
func ArchivistMessagesHttpGivenUnattributed() string {
	return "Xynolog-Principal is required: the record attributes every resource to someone"
}

// ArchivistMessagesHttpGivenNotMultipart fills
// protocol/specs/src/archivist/messages.json, /http/48/error. A body that is
// not `multipart/form-data`.
func ArchivistMessagesHttpGivenNotMultipart() string {
	return "The body is not multipart/form-data"
}

// ArchivistMessagesHttpGivenNoText fills
// protocol/specs/src/archivist/messages.json, /http/49/error. A text that is
// empty or not UTF-8.
func ArchivistMessagesHttpGivenNoText() string {
	return "The text is empty, or is not UTF-8"
}

// ArchivistMessagesHttpGivenNotJson fills
// protocol/specs/src/archivist/messages.json, /http/50/error. Tool
// definitions that are not JSON.
func ArchivistMessagesHttpGivenNotJson() string {
	return "The tool definitions are not JSON"
}

// ArchivistMessagesHttpGivenMadeOtherwise fills
// protocol/specs/src/archivist/messages.json, /http/51/error. A text the
// record holds as the other kind: `{madeAs}` is what it was made as.
func ArchivistMessagesHttpGivenMadeOtherwise(madeAs string) string {
	return "This text is recorded as another kind: " + madeAs
}

// ArchivistMessagesHttpGivenRefused fills
// protocol/specs/src/archivist/messages.json, /http/52/error. A text that
// could not be stored, or a record that is refused: `{refusal}` says why.
func ArchivistMessagesHttpGivenRefused(refusal string) string {
	return refusal
}

// ArchivistMessagesHttpConversationReadNotFound fills
// protocol/specs/src/archivist/messages.json, /http/53/error. A conversation
// that has no turn, or an id that is not one.
func ArchivistMessagesHttpConversationReadNotFound() string {
	return "Conversation not found"
}

// ArchivistMessagesHttpRunReadNoConversation fills
// protocol/specs/src/archivist/messages.json, /http/54/error. A conversation
// that has no turn, or an id that is not one.
func ArchivistMessagesHttpRunReadNoConversation() string {
	return "Conversation not found"
}

// ArchivistMessagesHttpRunReadNotFound fills
// protocol/specs/src/archivist/messages.json, /http/55/error. A run the
// conversation does not have, or an id that is not one.
func ArchivistMessagesHttpRunReadNotFound() string {
	return "Run not found"
}

// ArchivistMessagesHttpUploadAnchoredTextType fills
// protocol/specs/src/archivist/messages.json, /http/56/error. The display, or
// a further, file whose `format` is the media type of an anchored text, and
// which is not added as one: `{type}` is the media type.
func ArchivistMessagesHttpUploadAnchoredTextType(type_ string) string {
	return "This media type is an anchored text's: " + type_
}

// ArchivistMessagesHttpUploadPlaceInvalid fills
// protocol/specs/src/archivist/messages.json, /http/57/error. The display's,
// or a `representation` part's, `storageUri` that names no place an upload
// may: `{refusal}` is the refusal's message, as `refusals` states it for
// `storage-uri-scheme`, `storage-uri-outside` or `storage-uri-hidden`.
func ArchivistMessagesHttpUploadPlaceInvalid(refusal string) string {
	return refusal
}

// ArchivistMessagesHttpUploadPlaceTaken fills
// protocol/specs/src/archivist/messages.json, /http/58/error. The display's,
// or a `representation` part's, `storageUri` where another file is, by
// whatever name of the place: the storage-uri index has an entry for it, or
// the working tree has something there that is neither a file of these bytes
// nor an empty one, or a file or a link to nothing where one of its
// directories would be. Another file of the same upload that is to be there,
// inside it or around it, is such a file too. `{uri}` is the URI.
func ArchivistMessagesHttpUploadPlaceTaken(uri string) string {
	return "Another file is at this storage URI: " + uri
}

// ArchivistMessagesHttpUploadPlaceEmpty fills
// protocol/specs/src/archivist/messages.json, /http/59/error. The display's,
// or a `representation` part's, `storageUri` where an empty file is that no
// resource holds, and the bytes sent are not empty. `{uri}` is the URI.
func ArchivistMessagesHttpUploadPlaceEmpty(uri string) string {
	return "An empty file is at this storage URI: " + uri
}

// ArchivistMessagesHttpRepresentationAnchoredTextType fills
// protocol/specs/src/archivist/messages.json, /http/60/error. A file whose
// `format` is the media type of an anchored text, and which is not added as
// one: `{type}` is the media type.
func ArchivistMessagesHttpRepresentationAnchoredTextType(type_ string) string {
	return "This media type is an anchored text's: " + type_
}

// ArchivistMessagesHttpMessageAnchoredTextType fills
// protocol/specs/src/archivist/messages.json, /http/61/error. A message's
// file whose `format` is the media type of an anchored text, and which is not
// added as one: `{type}` is the media type.
func ArchivistMessagesHttpMessageAnchoredTextType(type_ string) string {
	return "This media type is an anchored text's: " + type_
}

// ArchivistMessagesHttpRepresentationPlaceInvalid fills
// protocol/specs/src/archivist/messages.json, /http/62/error. A `storageUri`
// that names no place an upload may: `{refusal}` is the refusal's message, as
// `refusals` states it for `storage-uri-scheme`, `storage-uri-outside` or
// `storage-uri-hidden`.
func ArchivistMessagesHttpRepresentationPlaceInvalid(refusal string) string {
	return refusal
}

// ArchivistMessagesHttpRepresentationPlaceTaken fills
// protocol/specs/src/archivist/messages.json, /http/63/error. A `storageUri`
// where another file is, by whatever name of the place: the storage-uri index
// has an entry for it, or the working tree has something there that is
// neither a file of these bytes nor an empty one, or a file or a link to
// nothing where one of its directories would be. `{uri}` is the URI.
func ArchivistMessagesHttpRepresentationPlaceTaken(uri string) string {
	return "Another file is at this storage URI: " + uri
}

// ArchivistMessagesHttpRepresentationPlaceEmpty fills
// protocol/specs/src/archivist/messages.json, /http/64/error. A `storageUri`
// where an empty file is that no resource holds, and the bytes sent are not
// empty. `{uri}` is the URI.
func ArchivistMessagesHttpRepresentationPlaceEmpty(uri string) string {
	return "An empty file is at this storage URI: " + uri
}

// ArchivistMessagesLoggedNotAnEventFieldsWhat fills
// protocol/specs/src/archivist/messages.json, /logged/0/fields/what. A line
// of the log that is not an event, found when the views are rebuilt: `{path}`
// is its event file's path, and `{line}` its line number, counted from 1.
func ArchivistMessagesLoggedNotAnEventFieldsWhat(path string, line string) string {
	return path + " line " + line + " is not an event"
}

// ArchivistMessagesLoggedDirectoryNotFlushedFieldsDirectory fills
// protocol/specs/src/archivist/messages.json, /logged/1/fields/directory. The
// first directory in the life of the process that the storage under it cannot
// flush, as the system says with `EINVAL`: `{directory}` is its path. The
// Archivist flushes the root when it starts, so each start on such storage
// logs this.
func ArchivistMessagesLoggedDirectoryNotFlushedFieldsDirectory(directory string) string {
	return directory
}

// DispatcherMessagesRefusalsWithoutUser fills
// protocol/specs/src/dispatcher/messages.json, /refusals/0/message. A request
// with no `_userId`, refused before anything else is looked at: each of these
// says who asks. The gateway stamps `_userId` on every frame it accepts, so
// only a frame that reached the bus around it is refused so. `{operation}` is
// the request's channel.
func DispatcherMessagesRefusalsWithoutUser(operation string) string {
	return operation + " missing _userId (gateway injection)"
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
// job that yields a resource, given parameters GenerationJobParams does not
// name (check 4): `{params}` is each, in the order the job gives them, joined
// by `, `.
func DispatcherMessagesRefusalsYieldParameter(params string) string {
	return "a yield job takes no parameter " + params
}

// DispatcherMessagesRefusalsJobTooLarge fills
// protocol/specs/src/dispatcher/messages.json, /refusals/4/message. A job
// that no message could carry to its holder, with its `context` and with all
// it can gain by its end (check 6). And a `job:settle` that says a job is
// completed, with a result that the job has no room for.
func DispatcherMessagesRefusalsJobTooLarge() string {
	return "The job is too large to be told of"
}

// DispatcherMessagesRefusalsNonePending fills
// protocol/specs/src/dispatcher/messages.json, /refusals/5/message. A
// `job:claim` for a worker that takes none of the jobs that wait: a decline,
// not an error.
func DispatcherMessagesRefusalsNonePending() string {
	return "No pending job matches the claim"
}

// DispatcherMessagesRefusalsNotRegistered fills
// protocol/specs/src/dispatcher/messages.json, /refusals/6/message. A
// `job:claim` for a worker that its account has not registered, or no longer.
func DispatcherMessagesRefusalsNotRegistered() string {
	return "The worker is not registered"
}

// DispatcherMessagesRefusalsJobNotFound fills
// protocol/specs/src/dispatcher/messages.json, /refusals/7/message. A request
// naming a job the queue holds no record of, never created or let go of, or
// one it keeps no longer and has yet to delete.
func DispatcherMessagesRefusalsJobNotFound() string {
	return "Job not found"
}

// DispatcherMessagesRefusalsResultOfAnother fills
// protocol/specs/src/dispatcher/messages.json, /refusals/8/message. A
// `job:settle` that says a job is completed, with the result of another kind
// of job than it is.
func DispatcherMessagesRefusalsResultOfAnother() string {
	return "The result is another kind of job's"
}

// DispatcherMessagesRefusalsNoAnswerInTime fills
// protocol/specs/src/dispatcher/messages.json, /refusals/9/message. The
// Archivist did not answer in time, or the queue's own store did not: `{who}`
// is `Archivist` or `queue's store`. Where the Archivist answers that it
// cannot write, the refusal has this code and the Archivist's words.
func DispatcherMessagesRefusalsNoAnswerInTime(who string) string {
	return "The " + who + " did not answer in time"
}

// DispatcherMessagesRefusalsListNotSent fills
// protocol/specs/src/dispatcher/messages.json, /refusals/10/message. A page
// of a `job:list-requested` that could not be sent, once the transport gives
// up: `{why}` is why.
func DispatcherMessagesRefusalsListNotSent(why string) string {
	return "The page could not be sent: " + why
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

// GatewayMediaTokenClaimsChecksum fills
// protocol/specs/src/gateway/media-token.json, /claims/checksum. Its claims
// beside `iat` and `exp`, each filled as the table says.
func GatewayMediaTokenClaimsChecksum(checksum string) string {
	return checksum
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
// base, of another resource, of another file than the read names or on a read
// that names none, or not one.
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

// GatewayMessagesMessagesNotAnId fills
// protocol/specs/src/gateway/messages.json, /messages/8/error. An upload to a
// conversation or a turn whose id in the path is not one: `{name}` is the
// path's parameter, `conversationId` or `turnId`. The Archivist is not asked.
func GatewayMessagesMessagesNotAnId(name string) string {
	return name + " is not an id"
}

// GatewayMessagesMessagesUnknownChannel fills
// protocol/specs/src/gateway/messages.json, /messages/9/error. An emit on a
// channel the bus registry does not register: `{channel}` is the one it
// named.
func GatewayMessagesMessagesUnknownChannel(channel string) string {
	return "Unknown channel: " + channel
}

// GatewayMessagesMessagesNotEmitted fills
// protocol/specs/src/gateway/messages.json, /messages/10/error. An emit on a
// channel no principal may emit through the gateway: one that never leaves a
// process, or one the gateway publishes itself (the bus registry's
// `mayEmit`). `{channel}` is the one it named.
func GatewayMessagesMessagesNotEmitted(channel string) string {
	return channel + " is not emitted through the gateway"
}

// GatewayMessagesMessagesEmitForbidden fills
// protocol/specs/src/gateway/messages.json, /messages/11/error. An emit on a
// channel only a principal holding a role may emit, by one whose token does
// not carry it (the bus registry's `mayEmit`): `{channel}` is the channel,
// and `{role}` the role.
func GatewayMessagesMessagesEmitForbidden(role string, channel string) string {
	return "Only a principal holding " + role + " may emit " + channel
}

// GatewayMessagesMessagesInvalidPayload fills
// protocol/specs/src/gateway/messages.json, /messages/12/error. An emit whose
// payload its channel's schema refuses: `{channel}` is the channel, and
// `{problems}` each refusal, as `<the JSON Pointer of what is refused, or
// root>: <the refusal>`, joined by `; `. A member that is missing, or that
// its object may not have, is refused of the object, and the refusal names
// the member. Where a schema is one of several, the refusals are those of the
// one the value says it is. An object says it by the member the schema's
// `discriminator` names; where that member is missing, or says none of them,
// that is the one refusal. Any other value says it by what it is and holds:
// one of the several is ruled out by the value's JSON type, by a member of
// the value that it has not and another has, and by what a member holds,
// where it refuses that and another takes it. Where none is left, or more
// than one, the one refusal is that the value is none of them.
func GatewayMessagesMessagesInvalidPayload(channel string, problems string) string {
	return "Invalid payload for " + channel + ": " + problems
}

// GatewayMessagesMessagesCorrelationWithoutClient fills
// protocol/specs/src/gateway/messages.json, /messages/13/error. An emit that
// carries a `correlationId` and no `clientId`: `{channel}` is its channel.
func GatewayMessagesMessagesCorrelationWithoutClient(channel string) string {
	return "clientId is required to emit " + channel + " with a correlationId"
}

// GatewayMessagesMessagesNoSubscription fills
// protocol/specs/src/gateway/messages.json, /messages/14/error. A
// subscription with no global channel and no scoped entry.
func GatewayMessagesMessagesNoSubscription() string {
	return "At least one global channel or scoped entry is required"
}

// GatewayMessagesMessagesDuplicateScope fills
// protocol/specs/src/gateway/messages.json, /messages/15/error. A
// subscription whose `scoped` names one scope twice: `{scope}` is that scope.
func GatewayMessagesMessagesDuplicateScope(scope string) string {
	return "duplicate scope \"" + scope + "\" in matrix"
}

// GatewayMessagesMessagesNotFound fills
// protocol/specs/src/gateway/messages.json, /messages/16/error. A path the
// gateway does not serve, or a method a path it serves does not take.
func GatewayMessagesMessagesNotFound() string {
	return "Not found"
}

// GatewayMessagesMessagesResourceNotFound fills
// protocol/specs/src/gateway/messages.json, /messages/17/error. A resource
// the knowledge base does not hold: an `{id}` that is no ResourceId, one the
// Archivist holds no view of, or one whose bytes the Archivist answers it
// does not hold the resource of.
func GatewayMessagesMessagesResourceNotFound() string {
	return "Resource not found"
}

// GatewayMessagesMessagesConversationNotFound fills
// protocol/specs/src/gateway/messages.json, /messages/18/error. A
// conversation the knowledge base does not hold: a `{conversationId}` that is
// no ConversationId, or one the Archivist answers it does not hold.
func GatewayMessagesMessagesConversationNotFound() string {
	return "Conversation not found"
}

// GatewayMessagesMessagesRunNotFound fills
// protocol/specs/src/gateway/messages.json, /messages/19/error. A run a
// conversation the knowledge base holds does not have: a `{runId}` that is no
// RunId, or one the Archivist answers the conversation does not have.
func GatewayMessagesMessagesRunNotFound() string {
	return "Run not found"
}

// GatewayMessagesMessagesRepresentationNotFound fills
// protocol/specs/src/gateway/messages.json, /messages/20/error. A resource
// the knowledge base holds, whose bytes the Archivist answers it does not
// hold, or which has no representation with the `checksum` asked for.
func GatewayMessagesMessagesRepresentationNotFound() string {
	return "Resource representation not found"
}

// GatewayMessagesMessagesCorrelationClaimed fills
// protocol/specs/src/gateway/messages.json, /messages/21/error. An emit whose
// `correlationId` another client has claimed: `{correlationId}` is it.
func GatewayMessagesMessagesCorrelationClaimed(correlationId string) string {
	return "correlationId " + correlationId + " is already claimed"
}

// GatewayMessagesMessagesTooLarge fills
// protocol/specs/src/gateway/messages.json, /messages/22/error. A body larger
// than its operation's `maxBodyBytes`, which `{maxBodyBytes}` is.
func GatewayMessagesMessagesTooLarge(maxBodyBytes string) string {
	return "The body is larger than " + maxBodyBytes + " bytes, this operation's maxBodyBytes"
}

// GatewayMessagesMessagesIdempotencyKeyReused fills
// protocol/specs/src/gateway/messages.json, /messages/23/error. An emit sent
// again under its `Idempotency-Key` with another body.
func GatewayMessagesMessagesIdempotencyKeyReused() string {
	return "This Idempotency-Key was first sent with another body"
}

// GatewayMessagesMessagesEmitRate fills
// protocol/specs/src/gateway/messages.json, /messages/24/error. An emit past
// its principal's emit-rate bucket.
func GatewayMessagesMessagesEmitRate() string {
	return "This principal's emits have used its bucket"
}

// GatewayMessagesMessagesUnansweredRequests fills
// protocol/specs/src/gateway/messages.json, /messages/25/error. A request on
// the bus past its client's unanswered requests: `{max}` is the most it may
// hold.
func GatewayMessagesMessagesUnansweredRequests(max string) string {
	return "client has " + max + " unanswered requests; retry when one settles"
}

// GatewayMessagesMessagesStreams fills
// protocol/specs/src/gateway/messages.json, /messages/26/error. A
// subscription past the streams its principal may hold.
func GatewayMessagesMessagesStreams() string {
	return "This principal holds as many streams as it may"
}

// GatewayMessagesMessagesInternal fills
// protocol/specs/src/gateway/messages.json, /messages/27/error. A fault of
// the gateway's own; its log says what.
func GatewayMessagesMessagesInternal() string {
	return "Internal server error"
}

// GatewayMessagesMessagesContentStoreUnavailable fills
// protocol/specs/src/gateway/messages.json, /messages/28/error. A read or an
// upload the Archivist did not answer as its API states: it could not be
// reached, it did not answer in time, it refused the gateway, or it answered
// what its API does not; or the gateway could not get its own service token
// to ask it with.
func GatewayMessagesMessagesContentStoreUnavailable() string {
	return "Content store unavailable"
}

// GatewayMessagesMessagesPlaneUnavailable fills
// protocol/specs/src/gateway/messages.json, /messages/29/error. An emit, or
// anything that reads or writes a table the replicas share, while the signal
// plane's broker is not connected.
func GatewayMessagesMessagesPlaneUnavailable() string {
	return "The signal plane is unavailable: its broker is not connected"
}

// GatewayMessagesMessagesCapacity fills
// protocol/specs/src/gateway/messages.json, /messages/30/error. A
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
// the file `modelCatalogue` names cannot be read, states nothing of the
// model, or names a least reasoning effort the provider has no level for:
// `{catalogue}` is `modelCatalogue`, `{actor}` the actor, `matcher` or
// `gatherer`, and `{refused}` definitions/tables/worker/messages.ml's
// `factory` row `catalogue-unreadable`, `catalogue-lacks-model` or
// `effort-unsendable`.
func LibrarianMessagesBootCatalogueRefused(catalogue string, actor string, refused string) string {
	return "modelCatalogue names " + catalogue + ", which does not serve the " + actor + ": " + refused
}

// LibrarianMessagesBootProviderUnmade fills
// protocol/specs/src/librarian/messages.json, /boot/11/refusal. An actor of a
// provider the implementation makes no client of, or can make none of:
// `{actor}` is the actor, `matcher` or `gatherer`, `{provider}` its provider,
// and `{refused}` definitions/tables/worker/messages.ml's `factory` row
// `not-made` or `unready`.
func LibrarianMessagesBootProviderUnmade(actor string, provider string, refused string) string {
	return actor + ".engine.provider is " + provider + ": " + refused
}

// LibrarianMessagesBootSchemaUnheld fills
// protocol/specs/src/librarian/messages.json, /boot/12/refusal. An actor
// whose model's provider says that it does not hold a reply to a schema, or
// does not say that it does (LIBRARIAN.md § Boot): `{actor}` is the actor,
// `matcher` or `gatherer`, `{model}` its model, and `{refused}`
// definitions/tables/worker/messages.ml's `errors` row
// `no-structured-outputs` or `catalogue-no-structured-outputs`.
func LibrarianMessagesBootSchemaUnheld(actor string, model string, refused string) string {
	return actor + ".engine.model is " + model + ": " + refused
}

// LibrarianMessagesFailuresBusy fills
// protocol/specs/src/librarian/messages.json, /failures/0/message. A request
// that arrives while as many of its channel wait as
// definitions/tables/librarian/places.ml lets wait: `{channel}` is the
// channel, and `{waiting}` how many wait, in decimal digits.
func LibrarianMessagesFailuresBusy(waiting string, channel string) string {
	return "The librarian is busy: " + waiting + " requests on " + channel + " already wait to be answered. Ask again later"
}

// LibrarianMessagesLoggedSchemaUnansweredFieldsActor fills
// protocol/specs/src/librarian/messages.json, /logged/0/fields/actor. An
// actor whose model's provider did not say, within `inferenceSchemaTimeoutMs`
// of definitions/tables/client/timing.ml, whether the model holds a reply to
// a schema, or failed to (LIBRARIAN.md § Boot): `{actor}` is the actor,
// `matcher` or `gatherer`, and `{model}` its model. `error` says why.
func LibrarianMessagesLoggedSchemaUnansweredFieldsActor(actor string) string {
	return actor
}

// LibrarianMessagesLoggedSchemaUnansweredFieldsModel fills
// protocol/specs/src/librarian/messages.json, /logged/0/fields/model. An
// actor whose model's provider did not say, within `inferenceSchemaTimeoutMs`
// of definitions/tables/client/timing.ml, whether the model holds a reply to
// a schema, or failed to (LIBRARIAN.md § Boot): `{actor}` is the actor,
// `matcher` or `gatherer`, and `{model}` its model. `error` says why.
func LibrarianMessagesLoggedSchemaUnansweredFieldsModel(model string) string {
	return model
}

// LibrarianMessagesLoggedRequestMalformedFieldsChannel fills
// protocol/specs/src/librarian/messages.json, /logged/1/fields/channel. A
// request whose payload is not its channel's (LIBRARIAN.md § What it
// answers), answered or not: `{channel}` is the channel, and `{fault}` the
// frame's first fault, in the words of
// definitions/tables/client/fault_words.ml.
func LibrarianMessagesLoggedRequestMalformedFieldsChannel(channel string) string {
	return channel
}

// LibrarianMessagesLoggedRequestMalformedFieldsFault fills
// protocol/specs/src/librarian/messages.json, /logged/1/fields/fault. A
// request whose payload is not its channel's (LIBRARIAN.md § What it
// answers), answered or not: `{channel}` is the channel, and `{fault}` the
// frame's first fault, in the words of
// definitions/tables/client/fault_words.ml.
func LibrarianMessagesLoggedRequestMalformedFieldsFault(fault string) string {
	return fault
}

// LibrarianMessagesLoggedSignalMalformedFieldsChannel fills
// protocol/specs/src/librarian/messages.json, /logged/2/fields/channel. A
// signal it follows (definitions/tables/librarian/followed.ml) whose payload
// is not its channel's: `{channel}` is the channel, and `{fault}` the frame's
// first fault, in the words of definitions/tables/client/fault_words.ml.
func LibrarianMessagesLoggedSignalMalformedFieldsChannel(channel string) string {
	return channel
}

// LibrarianMessagesLoggedSignalMalformedFieldsFault fills
// protocol/specs/src/librarian/messages.json, /logged/2/fields/fault. A
// signal it follows (definitions/tables/librarian/followed.ml) whose payload
// is not its channel's: `{channel}` is the channel, and `{fault}` the frame's
// first fault, in the words of definitions/tables/client/fault_words.ml.
func LibrarianMessagesLoggedSignalMalformedFieldsFault(fault string) string {
	return fault
}

// LibrarianMessagesLoggedViewUnreadFieldsResourceId fills
// protocol/specs/src/librarian/messages.json, /logged/3/fields/resourceId. A
// view that only adds to an answer and cannot be read (LIBRARIAN.md § What a
// failed read does): `{resourceId}` is the resource it is the view of.
// `error` says why.
func LibrarianMessagesLoggedViewUnreadFieldsResourceId(resourceId string) string {
	return resourceId
}

// LibrarianMessagesLoggedPreviewUnreadFieldsResourceId fills
// protocol/specs/src/librarian/messages.json, /logged/5/fields/resourceId. A
// resource of a lexical page whose bytes, which are its text, cannot be read
// or decoded (LIBRARIAN.md § Text search): `{resourceId}` is the resource.
// `error` says why.
func LibrarianMessagesLoggedPreviewUnreadFieldsResourceId(resourceId string) string {
	return resourceId
}

// LibrarianMessagesLoggedReplyUnsentFieldsChannel fills
// protocol/specs/src/librarian/messages.json, /logged/6/fields/channel. A
// reply that cannot be sent, once the transport gives up (LIBRARIAN.md §
// Order): `{channel}` is the channel of the request. `correlationId` is the
// request's, and `error` says why.
func LibrarianMessagesLoggedReplyUnsentFieldsChannel(channel string) string {
	return channel
}

// LibrarianMessagesLoggedFailureUnsentFieldsChannel fills
// protocol/specs/src/librarian/messages.json, /logged/7/fields/channel. The
// failure that tells whoever asked of a `reply-unsent`, where it cannot be
// sent either: `{channel}` is the channel of the request. `correlationId` is
// the request's, and `error` says why.
func LibrarianMessagesLoggedFailureUnsentFieldsChannel(channel string) string {
	return channel
}

// LibrarianMessagesLoggedNeighboursFromViewsFieldsCount fills
// protocol/specs/src/librarian/messages.json, /logged/10/fields/count. A
// reference search (LIBRARIAN.md § Reference search) that had neighbours the
// graph does not hold, or could not read, and the views do, so that each is
// described from its view: `{count}` is how many, in decimal digits.
func LibrarianMessagesLoggedNeighboursFromViewsFieldsCount(count string) string {
	return count
}

// LibrarianMessagesLoggedVectorHitsFromViewsFieldsCount fills
// protocol/specs/src/librarian/messages.json, /logged/11/fields/count. A
// reference search (LIBRARIAN.md § Reference search) that had resources the
// vector index answered the graph does not hold, or could not read, and the
// views do, so that each is described from its view: `{count}` is how many,
// in decimal digits.
func LibrarianMessagesLoggedVectorHitsFromViewsFieldsCount(count string) string {
	return count
}

// LibrarianMessagesLoggedTextHitsFromViewsFieldsCount fills
// protocol/specs/src/librarian/messages.json, /logged/12/fields/count. A text
// search answered by meaning (LIBRARIAN.md § Text search) that had resources
// on its page the graph does not hold, or could not read, and the views do,
// so that each is described from its view: `{count}` is how many, in decimal
// digits.
func LibrarianMessagesLoggedTextHitsFromViewsFieldsCount(count string) string {
	return count
}

// LibrarianMessagesLoggedTextScoresFieldsChunkHits fills
// protocol/specs/src/librarian/messages.json, /logged/13/fields/chunkHits. A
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
// protocol/specs/src/librarian/messages.json, /logged/13/fields/resources. A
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
// protocol/specs/src/librarian/messages.json, /logged/13/fields/aboveFloor. A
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
// protocol/specs/src/librarian/messages.json, /logged/13/fields/belowFloor. A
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
// protocol/specs/src/librarian/messages.json, /logged/15/fields/resourceId. A
// gather of a resource the views hold, and the graph did not come to hold
// within the wait for it (LIBRARIAN.md § The two waits): `{resourceId}` is
// the resource, and `{lastSequence}` the sequence number its view states, in
// decimal digits.
func LibrarianMessagesLoggedGraphBehindFieldsResourceId(resourceId string) string {
	return resourceId
}

// LibrarianMessagesLoggedGraphBehindFieldsLastSequence fills
// protocol/specs/src/librarian/messages.json, /logged/15/fields/lastSequence.
// A gather of a resource the views hold, and the graph did not come to hold
// within the wait for it (LIBRARIAN.md § The two waits): `{resourceId}` is
// the resource, and `{lastSequence}` the sequence number its view states, in
// decimal digits.
func LibrarianMessagesLoggedGraphBehindFieldsLastSequence(lastSequence string) string {
	return lastSequence
}

// LibrarianMessagesLoggedIndexUnsettledFieldsResourceId fills
// protocol/specs/src/librarian/messages.json, /logged/16/fields/resourceId. A
// gather of a resource whose bytes the Smelter decided nothing of within the
// settle bound (LIBRARIAN.md § The waits): `{resourceId}` is the resource.
func LibrarianMessagesLoggedIndexUnsettledFieldsResourceId(resourceId string) string {
	return resourceId
}

// LibrarianMessagesLoggedCitationsSoughtFieldsResourceId fills
// protocol/specs/src/librarian/messages.json, /logged/17/fields/resourceId. A
// request for what refers to a resource, before anything is read
// (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource,
// and `{motivation}` the motivation the request names, or `all` where it
// names none.
func LibrarianMessagesLoggedCitationsSoughtFieldsResourceId(resourceId string) string {
	return resourceId
}

// LibrarianMessagesLoggedCitationsSoughtFieldsMotivation fills
// protocol/specs/src/librarian/messages.json, /logged/17/fields/motivation. A
// request for what refers to a resource, before anything is read
// (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource,
// and `{motivation}` the motivation the request names, or `all` where it
// names none.
func LibrarianMessagesLoggedCitationsSoughtFieldsMotivation(motivation string) string {
	return motivation
}

// LibrarianMessagesLoggedCitingFromViewFieldsResourceId fills
// protocol/specs/src/librarian/messages.json, /logged/18/fields/resourceId. A
// resource a page's annotations are on (LIBRARIAN.md § What refers to a
// resource) that the graph does not hold, or could not read, and the views
// do: `{resourceId}` is the resource.
func LibrarianMessagesLoggedCitingFromViewFieldsResourceId(resourceId string) string {
	return resourceId
}

// LibrarianMessagesLoggedCitingUndescribedFieldsResourceId fills
// protocol/specs/src/librarian/messages.json, /logged/19/fields/resourceId. A
// resource a page's annotations are on that neither the graph nor a view that
// can be read describes, so that its entries state no name (LIBRARIAN.md §
// What refers to a resource): `{resourceId}` is the resource. Where its view
// could not be read, `view-unread` is logged too.
func LibrarianMessagesLoggedCitingUndescribedFieldsResourceId(resourceId string) string {
	return resourceId
}

// LibrarianMessagesLoggedConversationsUntitledFieldsResourceId fills
// protocol/specs/src/librarian/messages.json, /logged/20/fields/resourceId.
// What a page's conversations are called could not be read from the
// Archivist, so that their entries state no title (LIBRARIAN.md § What refers
// to a resource): `{resourceId}` is the resource they refer to. `error` says
// why.
func LibrarianMessagesLoggedConversationsUntitledFieldsResourceId(resourceId string) string {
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

// WeaverMessagesLoggedDivergentMissingConversationFieldsConversationId fills
// protocol/specs/src/weaver/messages.json, /logged/7/fields/conversationId. A
// conversation of the knowledge base that the graph does not have (WEAVER.md
// § Reconcile), before it is healed: `{conversationId}` is the conversation.
func WeaverMessagesLoggedDivergentMissingConversationFieldsConversationId(conversationId string) string {
	return conversationId
}

// WeaverMessagesLoggedDivergentConversationTurnsMismatchFieldsConversationId
// fills protocol/specs/src/weaver/messages.json,
// /logged/8/fields/conversationId. A conversation of the knowledge base of
// which the graph and the record do not hold the same turns, each after the
// same one and with the same message (WEAVER.md § Reconcile), before it is
// healed: `{conversationId}` is the conversation.
func WeaverMessagesLoggedDivergentConversationTurnsMismatchFieldsConversationId(conversationId string) string {
	return conversationId
}

// WeaverMessagesLoggedDivergentConversationGivenMismatchFieldsConversationId
// fills protocol/specs/src/weaver/messages.json,
// /logged/9/fields/conversationId. A conversation of the knowledge base in
// which the graph and the record do not say a model was given the same texts
// (WEAVER.md § Reconcile), before it is healed: `{conversationId}` is the
// conversation.
func WeaverMessagesLoggedDivergentConversationGivenMismatchFieldsConversationId(conversationId string) string {
	return conversationId
}

// WeaverMessagesLoggedRebuildMalformedFieldsError fills
// protocol/specs/src/weaver/messages.json, /logged/10/fields/error. A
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
// file `modelCatalogue` names cannot be read, states nothing of the model, or
// names a least reasoning effort the provider has no level for: `{catalogue}`
// is `modelCatalogue`, `{knowledgeBase}` the index of the engine's knowledge
// base in `knowledgeBases`, and `{engine}` its index in that one's `engines`,
// each in decimal digits, and `{refused}` `factory`'s `catalogue-unreadable`,
// `catalogue-lacks-model` or `effort-unsendable`.
func WorkerMessagesBootCatalogueRefused(catalogue string, knowledgeBase string, engine string, refused string) string {
	return "modelCatalogue names " + catalogue + ", which does not serve knowledgeBases[" + knowledgeBase + "].engines[" + engine + "]: " + refused
}

// WorkerMessagesBootProviderUnmade fills
// protocol/specs/src/worker/messages.json, /boot/10/refusal. An engine of a
// provider the implementation makes no client of, or can make none of:
// `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`,
// and `{engine}` its index in that one's `engines`, each in decimal digits,
// `{provider}` its provider, and `{refused}` `factory`'s `not-made` or
// `unready`.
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

// WorkerMessagesBootTextByAModel fills
// protocol/specs/src/worker/messages.json, /boot/12/refusal. An engine with a
// model whose `jobs` name one that yields an anchored text: `{knowledgeBase}`
// is the index of its knowledge base in `knowledgeBases`, `{engine}` its
// index in that one's `engines`, and `{filter}` that of the first such filter
// in its `jobs`, each in decimal digits.
func WorkerMessagesBootTextByAModel(knowledgeBase string, engine string, filter string) string {
	return "knowledgeBases[" + knowledgeBase + "].engines[" + engine + "].jobs[" + filter + "] is for an anchored text, which is read from a file and not asked of a model: an engine that `reads` that type of file gives it"
}

// WorkerMessagesBootReaderUnready fills
// protocol/specs/src/worker/messages.json, /boot/13/refusal. An engine that
// reads files, where a process the service opens them in cannot be started,
// or its program does not say its version: `{knowledgeBase}` is the index of
// its knowledge base in `knowledgeBases`, and `{engine}` its index in that
// one's `engines`, each in decimal digits, `{program}` the program's name,
// and `{why}` the system's reason, which varies.
func WorkerMessagesBootReaderUnready(knowledgeBase string, engine string, program string, why string) string {
	return "knowledgeBases[" + knowledgeBase + "].engines[" + engine + "] reads files with " + program + ", which cannot be run: " + why
}

// WorkerMessagesBootNoneAdmits fills protocol/specs/src/worker/messages.json,
// /boot/14/refusal. Every knowledge base refused the service before any was
// confirmed.
func WorkerMessagesBootNoneAdmits() string {
	return "No knowledge base admits this worker: each of its knowledgeBases refused it"
}

// WorkerMessagesBootCannotListen fills
// protocol/specs/src/worker/messages.json, /boot/15/refusal. The service
// cannot listen on its `port`: `{port}` is the port, in decimal digits, and
// `{why}` the system's reason, which varies.
func WorkerMessagesBootCannotListen(port string, why string) string {
	return "Cannot listen on port " + port + ": " + why
}

// WorkerMessagesJobMark fills protocol/specs/src/worker/messages.json,
// /job/mark. How an error names the job, by its type, as `{job}`:
// `{motivation}` is a mark job's motivation, and `{yields}` what a yield job
// yields.
func WorkerMessagesJobMark(motivation string) string {
	return "mark (" + motivation + ")"
}

// WorkerMessagesJobYield fills protocol/specs/src/worker/messages.json,
// /job/yield. How an error names the job, by its type, as `{job}`:
// `{motivation}` is a mark job's motivation, and `{yields}` what a yield job
// yields.
func WorkerMessagesJobYield(yields string) string {
	return "yield (" + yields + ")"
}

// WorkerMessagesErrorsUnextractable fills
// protocol/specs/src/worker/messages.json, /errors/0/error. A job on a
// resource whose media type has no text the worker can read: `{resourceId}`
// is the resource, and `{mediaType}` its media type.
func WorkerMessagesErrorsUnextractable(job string, resourceId string, mediaType string) string {
	return "Cannot run " + job + " on resource " + resourceId + ": media type '" + mediaType + "' has no extractable text to analyze"
}

// WorkerMessagesErrorsTextNotYet fills
// protocol/specs/src/worker/messages.json, /errors/1/error. A mark job on a
// resource whose text is derived, and that has no text read from its
// display's bytes: `{resourceId}` is the resource.
func WorkerMessagesErrorsTextNotYet(job string, resourceId string) string {
	return "Cannot run " + job + " on resource " + resourceId + ": it has no anchored text yet"
}

// WorkerMessagesErrorsTextNotMade fills
// protocol/specs/src/worker/messages.json, /errors/2/error. Such a job, where
// the job for that text that ended last has failed (WORKER-SERVICE.md N4):
// `{resourceId}` is the resource, and `{why}` that job's `error`.
func WorkerMessagesErrorsTextNotMade(job string, resourceId string, why string) string {
	return "Cannot run " + job + " on resource " + resourceId + ": its text could not be made: " + why
}

// WorkerMessagesErrorsJobStalled fills
// protocol/specs/src/worker/messages.json, /errors/3/error. A job a worker
// held that showed no activity for `heldJobStallMs` of
// definitions/tables/client/timing.ml (WORKER-SERVICE.md R3): `{minutes}` is
// that, in minutes, in decimal digits.
func WorkerMessagesErrorsJobStalled(minutes string) string {
	return "The job stalled: nothing was heard of it for " + minutes + " minutes"
}

// WorkerMessagesErrorsBaseInTrouble fills
// protocol/specs/src/worker/messages.json, /errors/4/error. A job a worker
// held when its work at the knowledge base ended for any other trouble
// (WORKER-SERVICE.md R3): `{why}` is what the trouble was.
func WorkerMessagesErrorsBaseInTrouble(why string) string {
	return "The worker had to start again while it did the job: " + why
}

// WorkerMessagesErrorsDisplayChanged fills
// protocol/specs/src/worker/messages.json, /errors/5/error. A mark job on a
// resource whose text is derived by the description the job read, and that
// has no derived text (`no-map`) by the time the job asks for it:
// `{resourceId}` is the resource.
func WorkerMessagesErrorsDisplayChanged(job string, resourceId string) string {
	return "Cannot run " + job + " on resource " + resourceId + ": its content was replaced while the job was reading it"
}

// WorkerMessagesErrorsReaderUnstarted fills
// protocol/specs/src/worker/messages.json, /errors/6/error. A job for a
// resource's anchored text, where a process that reads the file cannot be
// started (WORKER-SERVICE.md W6): `{resourceId}` is the resource, `{program}`
// the program's name, and `{why}` the system's reason, which varies.
func WorkerMessagesErrorsReaderUnstarted(job string, resourceId string, program string, why string) string {
	return "Cannot run " + job + " on resource " + resourceId + ": " + program + " could not be started: " + why
}

// WorkerMessagesErrorsReaderEndedAgain fills
// protocol/specs/src/worker/messages.json, /errors/7/error. A job for a
// resource's anchored text, where a process that reads the file ended before
// its answer was whole, or was ended, and so did the one started after it
// (WORKER-SERVICE.md W6): `{resourceId}` is the resource, `{program}` the
// program's name, and `{why}` how the second ended, which varies.
func WorkerMessagesErrorsReaderEndedAgain(job string, resourceId string, program string, why string) string {
	return "Cannot run " + job + " on resource " + resourceId + ": " + program + " ended twice before its answer was whole: " + why
}

// WorkerMessagesErrorsDocumentOverdue fills
// protocol/specs/src/worker/messages.json, /errors/8/error. A job for a
// resource's anchored text, where the document was not read to its end in the
// time it has, which goes by its pages and by the size of its images
// (WORKER-SERVICE.md W6): `{resourceId}` is the resource, and `{pages}` how
// many pages it has, in decimal digits.
func WorkerMessagesErrorsDocumentOverdue(job string, resourceId string, pages string) string {
	return "Cannot run " + job + " on resource " + resourceId + ": it was not read to its end in the time that its " + pages + " pages have"
}

// WorkerMessagesErrorsNotServed fills
// protocol/specs/src/worker/messages.json, /errors/9/error. A job the filters
// of the engine that took it do not take.
func WorkerMessagesErrorsNotServed(job string) string {
	return "Worker not configured for job: " + job
}

// WorkerMessagesErrorsNoProcessor fills
// protocol/specs/src/worker/messages.json, /errors/10/error. A tagging job
// handed over without the schema it names.
func WorkerMessagesErrorsNoProcessor(job string) string {
	return "No processor for job: " + job
}

// WorkerMessagesErrorsWindowTooSmall fills
// protocol/specs/src/worker/messages.json, /errors/11/error. A model whose
// window leaves a piece 64 tokens or fewer: `{contextTokens}` is the window,
// `{scaffoldTokens}` the tokens of the prompt without its piece, and
// `{inputBudget}` what is left, each in decimal digits.
func WorkerMessagesErrorsWindowTooSmall(contextTokens string, scaffoldTokens string, inputBudget string) string {
	return "Inference window too small for detection: context " + contextTokens + " tokens minus scaffold " + scaffoldTokens + " leaves an input budget of " + inputBudget + " (need > 64). Use a model with a larger context window or reduce the prompt scaffold."
}

// WorkerMessagesErrorsRefused fills protocol/specs/src/worker/messages.json,
// /errors/12/error. A generation the provider refused: `{called}` is the
// provider's `called` in definitions/tables/inference/provider_keys.ml,
// `{status}` the refusal's status, in decimal digits, and `{message}` the
// words of its body's `error.message`, or the body as it was sent where it is
// not JSON whose `error` has a `message` that is a text.
func WorkerMessagesErrorsRefused(called string, status string, message string) string {
	return called + " API error (" + status + "): " + message
}

// WorkerMessagesErrorsGenerationUnanswered fills
// protocol/specs/src/worker/messages.json, /errors/13/error. A generation
// that ended with no status and no whole answer, on every asking it was given
// (WORKER-SERVICE.md F10): its connection was not made, or ended first, as
// one that ends part of the way through a stream does, or with no message in
// it, or it held an event that is not JSON. `{model}` is the model, and
// `{called}` is the provider's `called` in
// definitions/tables/inference/provider_keys.ml.
func WorkerMessagesErrorsGenerationUnanswered(model string, called string) string {
	return "Failed to generate with '" + model + "' from " + called + ": no whole answer came"
}

// WorkerMessagesErrorsGenerationFailed fills
// protocol/specs/src/worker/messages.json, /errors/14/error. A generation the
// provider says failed, for a reason that withholds nothing
// (WORKER-SERVICE.md F15): an OpenAI answer with a `status` of `failed`, or
// an `error` event in the stream an Anthropic answer is. `{called}` is the
// provider's `called` in definitions/tables/inference/provider_keys.ml,
// `{code}` the OpenAI answer's `error.code` or the Anthropic event's
// `error.type`, or `unknown` where it states none, and `{why}` `stopDetails`'
// `explanation`, where its situation holds.
func WorkerMessagesErrorsGenerationFailed(called string, code string, why string) string {
	return called + " reported that the generation failed: " + code + why
}

// WorkerMessagesErrorsUnreadable fills
// protocol/specs/src/worker/messages.json, /errors/15/error. An answer that
// cannot be read: `{detail}` is one of `details`, and `{stopReason}` why the
// model stopped: `end_turn` where it finished, `max_tokens` where it was cut
// off, the provider's own word for any other reason, and `unknown` where the
// provider states none.
func WorkerMessagesErrorsUnreadable(detail string, stopReason string) string {
	return "Structured response could not be read: " + detail + " (stop_reason: " + stopReason + ")"
}

// WorkerMessagesErrorsWaitStated fills
// protocol/specs/src/worker/messages.json, /errors/16/error. A refusal whose
// stated wait is over 120 seconds: `{failure}` is the refusal's error,
// `refused` or `limits-refused`, and `{said}` one of `waits`.
func WorkerMessagesErrorsWaitStated(failure string, said string) string {
	return failure + "; the provider said to wait (" + said + "), which is longer than the 120 seconds this driver waits"
}

// WorkerMessagesErrorsWithheld fills protocol/specs/src/worker/messages.json,
// /errors/17/error. An answer the provider withheld (WORKER-SERVICE.md F12):
// `{reason}` is the provider's word for why, and `{why}` is made of
// `stopDetails`' parts, each where its situation holds. The word is `refusal`
// of an Anthropic answer whose `stop_reason` is that, and of an OpenAI answer
// that holds a part of `type` `refusal`; `content_filter` of an OpenAI answer
// that is incomplete for that reason, and the `error.code` of one that failed
// for what was asked; and of a Google answer its
// `promptFeedback.blockReason`, or its candidate's `finishReason`. A streamed
// Anthropic answer states its `stop_details` on its `message_delta` event,
// beside its `stop_reason`.
func WorkerMessagesErrorsWithheld(reason string, why string) string {
	return "The provider withheld its answer: " + reason + why
}

// WorkerMessagesErrorsNoStructuredOutputs fills
// protocol/specs/src/worker/messages.json, /errors/18/error. A mark job on an
// Anthropic model the Models API does not report strict structured outputs
// for: `{model}` is the model.
func WorkerMessagesErrorsNoStructuredOutputs(model string) string {
	return "Model '" + model + "' does not report support for strict structured outputs (Models API capabilities.structured_outputs). It is refused: a generation the provider does not hold to the schema can come back unreadable. Give the agent that does this work a model that reports supported: true."
}

// WorkerMessagesErrorsCatalogueNoStructuredOutputs fills
// protocol/specs/src/worker/messages.json, /errors/19/error. A generation of
// an array of objects on a Google, an OpenAI or a Together engine whose model
// the model catalogue does not say holds a reply to a schema, whether it says
// that it does not or says nothing of it: `{model}` is the model.
func WorkerMessagesErrorsCatalogueNoStructuredOutputs(model string) string {
	return "Model '" + model + "' is not known to hold a reply to a JSON Schema: the model catalogue does not say that it does. It is refused: a generation the provider does not hold to the schema can come back unreadable. Give the agent that does this work a model the catalogue says holds a reply to a schema."
}

// WorkerMessagesErrorsLimitsRefused fills
// protocol/specs/src/worker/messages.json, /errors/20/error. A request that
// learns a model's limits refused: `{model}` is the model, `{source}` what
// was asked, `said`'s row for the provider, `{status}` the status, in decimal
// digits, and `{message}` what `refused` fills its `{message}` with.
func WorkerMessagesErrorsLimitsRefused(model string, source string, status string, message string) string {
	return "Failed to discover model limits for '" + model + "' from " + source + ": refused with status " + status + ": " + message
}

// WorkerMessagesErrorsLimitsUnanswered fills
// protocol/specs/src/worker/messages.json, /errors/21/error. A request that
// learns a model's limits that ended with no status and no whole answer, on
// every asking it was given: `{model}` is the model, and `{source}` what was
// asked, `said`'s row for the provider.
func WorkerMessagesErrorsLimitsUnanswered(model string, source string) string {
	return "Failed to discover model limits for '" + model + "' from " + source + ": no whole answer came"
}

// WorkerMessagesErrorsLimitsUnstated fills
// protocol/specs/src/worker/messages.json, /errors/22/error. A request that
// learns a model's limits answered without them: `{model}` is the model, and
// `{source}` what was asked, `said`'s row for the provider. An Ollama's
// `/api/show` states no context length (WORKER-SERVICE.md M2). Anthropic's
// Models API states no `max_input_tokens` or no `max_tokens`, or either as
// null (M5). Google's `models.get` states no `inputTokenLimit` or no
// `outputTokenLimit` (M6). Together's model list is no array, or has no entry
// for the model (M8).
func WorkerMessagesErrorsLimitsUnstated(model string, source string) string {
	return "Failed to discover model limits for '" + model + "' from " + source + ": its answer states none"
}

// WorkerMessagesErrorsUnsupportedOutput fills
// protocol/specs/src/worker/messages.json, /errors/23/error. A yield job for
// a media type the worker does not generate: `{mediaType}` is the job's
// `outputMediaType`, and `{generatable}` each media type
// definitions/tables/media_types/registry.ml says is generatable, in its
// order, joined by ` or `.
func WorkerMessagesErrorsUnsupportedOutput(mediaType string, generatable string) string {
	return "Unsupported outputMediaType for generation: " + mediaType + ". Generation produces " + generatable + "."
}

// WorkerMessagesErrorsOverWindow fills
// protocol/specs/src/worker/messages.json, /errors/24/error. A generation on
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
// protocol/specs/src/worker/messages.json, /errors/25/error. A yield job to
// PDF whose model was cut off in a source that does not compile (Y12):
// `{maxTokens}` is the tokens asked for, in decimal digits, and `{said}` what
// the compiler said, which varies, or `said`'s `compile-timed-out` or
// `compile-outgrew`.
func WorkerMessagesErrorsPdfCutOff(maxTokens string, said string) string {
	return "Generation stopped at the maxTokens ceiling (" + maxTokens + " tokens) and the cut-off Typst source does not compile — repair cannot help; raise maxTokens. Compile error: " + said
}

// WorkerMessagesErrorsPdfUncompiled fills
// protocol/specs/src/worker/messages.json, /errors/26/error. A yield job to
// PDF whose source did not compile, and neither did either repair of it
// (Y12): `{said}` is what the compiler said of the last, which varies, or
// `said`'s `compile-timed-out` or `compile-outgrew`.
func WorkerMessagesErrorsPdfUncompiled(said string) string {
	return "Typst compilation failed after 2 repair attempts: " + said
}

// WorkerMessagesErrorsOutputTooLarge fills
// protocol/specs/src/worker/messages.json, /errors/27/error. A yield job that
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

// WorkerMessagesFactoryEffortUnsendable fills
// protocol/specs/src/worker/messages.json, /factory/3/refused. A provider
// whose client is made with what the model catalogue says of its model, where
// the least reasoning effort the catalogue names is one the provider's API
// has no level for: `{effort}` is the effort, `{model}` the model, and
// `{called}` is the provider's `called` in
// definitions/tables/inference/provider_keys.ml.
func WorkerMessagesFactoryEffortUnsendable(effort string, model string, called string) string {
	return "the model catalogue names " + effort + " as the least reasoning effort of the model " + model + ", which " + called + "'s API has no level for"
}

// WorkerMessagesFactoryNotMade fills protocol/specs/src/worker/messages.json,
// /factory/4/refused. A provider the implementation makes no client of:
// `{provider}` is the provider.
func WorkerMessagesFactoryNotMade(provider string) string {
	return "this implementation makes no client of the provider " + provider
}

// WorkerMessagesFactoryUnready fills protocol/specs/src/worker/messages.json,
// /factory/5/refused. A process that can make no client to send the
// provider's requests with, as one on a machine with no certificates to
// trust: `{called}` is the provider's `called` in
// definitions/tables/inference/provider_keys.ml, and `{why}` is the reason,
// which varies.
func WorkerMessagesFactoryUnready(called string, why string) string {
	return "no client can be made to ask " + called + " with: " + why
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
// protocol/specs/src/worker/messages.json, /details/3/detail. An answer given
// whole, and not as a stream, whose body is not a JSON object, so that it
// states no text and no reason the model stopped, which is then `unknown`.
func WorkerMessagesDetailsNotAnObject() string {
	return "the provider's answer is not a JSON object"
}

// WorkerMessagesDetailsSeveral fills protocol/specs/src/worker/messages.json,
// /details/4/detail. An answer that holds more than the one asked for, none
// of which is chosen: `{count}` is how many, in decimal digits: a Google
// answer's candidates, an OpenAI answer's final texts, or a Together answer's
// choices.
func WorkerMessagesDetailsSeveral(count string) string {
	return "the reply holds " + count + " answers, not one"
}

// WorkerMessagesDetailsNoElements fills
// protocol/specs/src/worker/messages.json, /details/5/detail. An OpenAI
// engine's answer that is JSON, and is not an object whose `elements` is an
// array (WORKER-SERVICE.md D24).
func WorkerMessagesDetailsNoElements() string {
	return "the reply is no object whose `elements` is an array"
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

// WorkerMessagesWaitsDelay fills protocol/specs/src/worker/messages.json,
// /waits/2/said. A `retryDelay` of `{delay}`, as it was sent, in the
// `google.rpc.RetryInfo` of a Google refusal's body.
func WorkerMessagesWaitsDelay(delay string) string {
	return "retryDelay: " + delay
}

// WorkerMessagesSaidLimitsFromOllama fills
// protocol/specs/src/worker/messages.json, /said/0/said. What is asked of an
// Ollama model's limits (WORKER-SERVICE.md M2): the `{source}` of each error
// of learning them.
func WorkerMessagesSaidLimitsFromOllama() string {
	return "Ollama's /api/show"
}

// WorkerMessagesSaidLimitsFromAnthropic fills
// protocol/specs/src/worker/messages.json, /said/1/said. What is asked of an
// Anthropic model's limits (WORKER-SERVICE.md M5): the `{source}` of each
// error of learning them.
func WorkerMessagesSaidLimitsFromAnthropic() string {
	return "the Models API"
}

// WorkerMessagesSaidLimitsFromGoogle fills
// protocol/specs/src/worker/messages.json, /said/2/said. What is asked of a
// Google model's limits (WORKER-SERVICE.md M6): the `{source}` of each error
// of learning them.
func WorkerMessagesSaidLimitsFromGoogle() string {
	return "Google's models.get"
}

// WorkerMessagesSaidLimitsFromTogether fills
// protocol/specs/src/worker/messages.json, /said/3/said. What is asked of a
// Together model's limits (WORKER-SERVICE.md M8): the `{source}` of each
// error of learning them.
func WorkerMessagesSaidLimitsFromTogether() string {
	return "Together's model list"
}

// WorkerMessagesSaidCompileTimedOut fills
// protocol/specs/src/worker/messages.json, /said/4/said. A PDF's source whose
// compile was ended for its time (Y19), in the place of what the compiler
// says of one it refuses, wherever that is said: `{seconds}` is
// `pdfCompileTimeoutMs` in definitions/tables/client/timing.ml, in seconds,
// in decimal digits.
func WorkerMessagesSaidCompileTimedOut(seconds string) string {
	return "error: the source was still compiling after " + seconds + " seconds and was stopped. Look for a loop that runs too long"
}

// WorkerMessagesSaidCompileOutgrew fills
// protocol/specs/src/worker/messages.json, /said/5/said. A PDF's source whose
// compile was ended for the memory it took or for how much it wrote, or that
// ended by itself before it had said whether the source compiles (Y19), in
// the place of what the compiler says of one it refuses, wherever that is
// said.
func WorkerMessagesSaidCompileOutgrew() string {
	return "error: compiling the source took more memory, or wrote more, than a compile may, and it was stopped. Look for a loop that builds too much"
}

// WorkerMessagesStopDetailsCategory fills
// protocol/specs/src/worker/messages.json, /stopDetails/0/said. The withheld
// answer's `stop_details.category` is a text that is not empty, as an
// Anthropic one's can be: `{category}` is that text. It is null or absent
// where the refusal maps to no category the provider names.
func WorkerMessagesStopDetailsCategory(category string) string {
	return " (" + category + ")"
}

// WorkerMessagesStopDetailsPromptBlocked fills
// protocol/specs/src/worker/messages.json, /stopDetails/1/said. What a Google
// engine's provider withheld it withheld for its prompt: the answer's
// `promptFeedback` states a `blockReason`.
func WorkerMessagesStopDetailsPromptBlocked() string {
	return " (the prompt was blocked)"
}

// WorkerMessagesStopDetailsExplanation fills
// protocol/specs/src/worker/messages.json, /stopDetails/2/said. The provider
// explains why in a text that is not empty: `{explanation}` is that text. It
// is an Anthropic answer's `stop_details.explanation`, a Google candidate's
// `finishMessage`, the `refusal` of an OpenAI answer's part of that `type`,
// or the `error.message` of an OpenAI answer that failed or of an `error`
// event in an Anthropic stream.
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

// WorkerMessagesLoggedOllamaEmptyFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/4/fields/model. An Ollama
// engine's answer with no text (`details`' `empty`): `{model}` is the model,
// and `{stopReason}` why the model stopped, as `unreadable` says it.
// `thinkingChars` is the length of its `thinking` in code points, or null
// where it carries none.
func WorkerMessagesLoggedOllamaEmptyFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedOllamaEmptyFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/4/fields/stopReason. An
// Ollama engine's answer with no text (`details`' `empty`): `{model}` is the
// model, and `{stopReason}` why the model stopped, as `unreadable` says it.
// `thinkingChars` is the length of its `thinking` in code points, or null
// where it carries none.
func WorkerMessagesLoggedOllamaEmptyFieldsStopReason(stopReason string) string {
	return stopReason
}

// WorkerMessagesLoggedOllamaAnsweredFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/5/fields/model. An Ollama
// engine's generation answered with text: `{model}` is the model,
// `{textLength}` the text's length in code points, in decimal digits, and
// `{stopReason}` why the model stopped, as `unreadable` says it.
func WorkerMessagesLoggedOllamaAnsweredFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedOllamaAnsweredFieldsTextLength fills
// protocol/specs/src/worker/messages.json, /logged/5/fields/textLength. An
// Ollama engine's generation answered with text: `{model}` is the model,
// `{textLength}` the text's length in code points, in decimal digits, and
// `{stopReason}` why the model stopped, as `unreadable` says it.
func WorkerMessagesLoggedOllamaAnsweredFieldsTextLength(textLength string) string {
	return textLength
}

// WorkerMessagesLoggedOllamaAnsweredFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/5/fields/stopReason. An
// Ollama engine's generation answered with text: `{model}` is the model,
// `{textLength}` the text's length in code points, in decimal digits, and
// `{stopReason}` why the model stopped, as `unreadable` says it.
func WorkerMessagesLoggedOllamaAnsweredFieldsStopReason(stopReason string) string {
	return stopReason
}

// WorkerMessagesLoggedAskedFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/6/fields/model. A
// generation of text on an engine of any provider but Ollama, before it is
// asked (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model,
// `{promptLength}` the prompt's length in code points, and `{maxTokens}` the
// tokens asked for, each number in decimal digits. `temperature` is the
// temperature the caller asked for, whether or not it is sent.
func WorkerMessagesLoggedAskedFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedAskedFieldsPromptLength fills
// protocol/specs/src/worker/messages.json, /logged/6/fields/promptLength. A
// generation of text on an engine of any provider but Ollama, before it is
// asked (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model,
// `{promptLength}` the prompt's length in code points, and `{maxTokens}` the
// tokens asked for, each number in decimal digits. `temperature` is the
// temperature the caller asked for, whether or not it is sent.
func WorkerMessagesLoggedAskedFieldsPromptLength(promptLength string) string {
	return promptLength
}

// WorkerMessagesLoggedAskedFieldsMaxTokens fills
// protocol/specs/src/worker/messages.json, /logged/6/fields/maxTokens. A
// generation of text on an engine of any provider but Ollama, before it is
// asked (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model,
// `{promptLength}` the prompt's length in code points, and `{maxTokens}` the
// tokens asked for, each number in decimal digits. `temperature` is the
// temperature the caller asked for, whether or not it is sent.
func WorkerMessagesLoggedAskedFieldsMaxTokens(maxTokens string) string {
	return maxTokens
}

// WorkerMessagesLoggedAskedStructuredFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/7/fields/model. A
// generation of an array of objects on an engine of any provider but Ollama,
// once its model is known to hold a reply to a schema (F13) and before it is
// asked (D20, D23): `{model}` is the model, `{promptLength}` the prompt's
// length in code points, and `{maxTokens}` the tokens asked for, each number
// in decimal digits. `temperature` is the temperature the caller asked for,
// whether or not it is sent.
func WorkerMessagesLoggedAskedStructuredFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedAskedStructuredFieldsPromptLength fills
// protocol/specs/src/worker/messages.json, /logged/7/fields/promptLength. A
// generation of an array of objects on an engine of any provider but Ollama,
// once its model is known to hold a reply to a schema (F13) and before it is
// asked (D20, D23): `{model}` is the model, `{promptLength}` the prompt's
// length in code points, and `{maxTokens}` the tokens asked for, each number
// in decimal digits. `temperature` is the temperature the caller asked for,
// whether or not it is sent.
func WorkerMessagesLoggedAskedStructuredFieldsPromptLength(promptLength string) string {
	return promptLength
}

// WorkerMessagesLoggedAskedStructuredFieldsMaxTokens fills
// protocol/specs/src/worker/messages.json, /logged/7/fields/maxTokens. A
// generation of an array of objects on an engine of any provider but Ollama,
// once its model is known to hold a reply to a schema (F13) and before it is
// asked (D20, D23): `{model}` is the model, `{promptLength}` the prompt's
// length in code points, and `{maxTokens}` the tokens asked for, each number
// in decimal digits. `temperature` is the temperature the caller asked for,
// whether or not it is sent.
func WorkerMessagesLoggedAskedStructuredFieldsMaxTokens(maxTokens string) string {
	return maxTokens
}

// WorkerMessagesLoggedAnsweredFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/8/fields/model. A
// generation of text answered, whether asked for as a stream or not, on an
// engine of any provider but Ollama: `{model}` is the model, `{textLength}`
// the text's length in code points, in decimal digits, and `{stopReason}` why
// the model stopped, as `unreadable` says it. `providerRequestId` is what the
// provider names the answer by: an Anthropic answer's `request-id` header, an
// OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a
// Together answer's `id`; or null where it has none.
func WorkerMessagesLoggedAnsweredFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedAnsweredFieldsTextLength fills
// protocol/specs/src/worker/messages.json, /logged/8/fields/textLength. A
// generation of text answered, whether asked for as a stream or not, on an
// engine of any provider but Ollama: `{model}` is the model, `{textLength}`
// the text's length in code points, in decimal digits, and `{stopReason}` why
// the model stopped, as `unreadable` says it. `providerRequestId` is what the
// provider names the answer by: an Anthropic answer's `request-id` header, an
// OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a
// Together answer's `id`; or null where it has none.
func WorkerMessagesLoggedAnsweredFieldsTextLength(textLength string) string {
	return textLength
}

// WorkerMessagesLoggedAnsweredFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/8/fields/stopReason. A
// generation of text answered, whether asked for as a stream or not, on an
// engine of any provider but Ollama: `{model}` is the model, `{textLength}`
// the text's length in code points, in decimal digits, and `{stopReason}` why
// the model stopped, as `unreadable` says it. `providerRequestId` is what the
// provider names the answer by: an Anthropic answer's `request-id` header, an
// OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a
// Together answer's `id`; or null where it has none.
func WorkerMessagesLoggedAnsweredFieldsStopReason(stopReason string) string {
	return stopReason
}

// WorkerMessagesLoggedAnsweredStructuredFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/9/fields/model. A
// generation of an array of objects answered with one, on an engine of any
// provider but Ollama: `{model}` is the model, `{items}` how many objects it
// holds, in decimal digits, and `{stopReason}` why the model stopped, as
// `unreadable` says it. `providerRequestId` is what the provider names the
// answer by: an Anthropic answer's `request-id` header, an OpenAI answer's
// `x-request-id` header, a Google answer's `responseId`, or a Together
// answer's `id`; or null where it has none.
func WorkerMessagesLoggedAnsweredStructuredFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedAnsweredStructuredFieldsItems fills
// protocol/specs/src/worker/messages.json, /logged/9/fields/items. A
// generation of an array of objects answered with one, on an engine of any
// provider but Ollama: `{model}` is the model, `{items}` how many objects it
// holds, in decimal digits, and `{stopReason}` why the model stopped, as
// `unreadable` says it. `providerRequestId` is what the provider names the
// answer by: an Anthropic answer's `request-id` header, an OpenAI answer's
// `x-request-id` header, a Google answer's `responseId`, or a Together
// answer's `id`; or null where it has none.
func WorkerMessagesLoggedAnsweredStructuredFieldsItems(items string) string {
	return items
}

// WorkerMessagesLoggedAnsweredStructuredFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/9/fields/stopReason. A
// generation of an array of objects answered with one, on an engine of any
// provider but Ollama: `{model}` is the model, `{items}` how many objects it
// holds, in decimal digits, and `{stopReason}` why the model stopped, as
// `unreadable` says it. `providerRequestId` is what the provider names the
// answer by: an Anthropic answer's `request-id` header, an OpenAI answer's
// `x-request-id` header, a Google answer's `responseId`, or a Together
// answer's `id`; or null where it has none.
func WorkerMessagesLoggedAnsweredStructuredFieldsStopReason(stopReason string) string {
	return stopReason
}

// WorkerMessagesLoggedAnthropicEmptyFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/10/fields/model. An
// Anthropic engine's answer with no text block, or an empty one (`details`'
// `empty`): `{model}` is the model, and `{stopReason}` why the model stopped,
// as `unreadable` says it. `contentTypes` is the `type` of each block of its
// `content`, in order.
func WorkerMessagesLoggedAnthropicEmptyFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedAnthropicEmptyFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/10/fields/stopReason. An
// Anthropic engine's answer with no text block, or an empty one (`details`'
// `empty`): `{model}` is the model, and `{stopReason}` why the model stopped,
// as `unreadable` says it. `contentTypes` is the `type` of each block of its
// `content`, in order.
func WorkerMessagesLoggedAnthropicEmptyFieldsStopReason(stopReason string) string {
	return stopReason
}

// WorkerMessagesLoggedGoogleEmptyFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/11/fields/model. A Google
// engine's answer with no text but the model's thoughts, or none (`details`'
// `empty`): `{model}` is the model, and `{stopReason}` why the model stopped,
// as `unreadable` says it. `thoughtsTokens` is the answer's
// `thoughtsTokenCount`, or null where it states none.
func WorkerMessagesLoggedGoogleEmptyFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedGoogleEmptyFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/11/fields/stopReason. A
// Google engine's answer with no text but the model's thoughts, or none
// (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the
// model stopped, as `unreadable` says it. `thoughtsTokens` is the answer's
// `thoughtsTokenCount`, or null where it states none.
func WorkerMessagesLoggedGoogleEmptyFieldsStopReason(stopReason string) string {
	return stopReason
}

// WorkerMessagesLoggedOpenaiEmptyFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/12/fields/model. An OpenAI
// engine's answer with no final text, or an empty one (`details`' `empty`):
// `{model}` is the model, and `{stopReason}` why the model stopped, as
// `unreadable` says it. `outputTypes` is the `type` of each item of its
// `output`, in order.
func WorkerMessagesLoggedOpenaiEmptyFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedOpenaiEmptyFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/12/fields/stopReason. An
// OpenAI engine's answer with no final text, or an empty one (`details`'
// `empty`): `{model}` is the model, and `{stopReason}` why the model stopped,
// as `unreadable` says it. `outputTypes` is the `type` of each item of its
// `output`, in order.
func WorkerMessagesLoggedOpenaiEmptyFieldsStopReason(stopReason string) string {
	return stopReason
}

// WorkerMessagesLoggedTogetherEmptyFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/13/fields/model. A
// Together engine's answer with no `content`, or an empty one (`details`'
// `empty`): `{model}` is the model, and `{stopReason}` why the model stopped,
// as `unreadable` says it. `thinkingChars` is the length of its `reasoning`,
// or of its `reasoning_content`, in code points, or null where it carries
// neither.
func WorkerMessagesLoggedTogetherEmptyFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedTogetherEmptyFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/13/fields/stopReason. A
// Together engine's answer with no `content`, or an empty one (`details`'
// `empty`): `{model}` is the model, and `{stopReason}` why the model stopped,
// as `unreadable` says it. `thinkingChars` is the length of its `reasoning`,
// or of its `reasoning_content`, in code points, or null where it carries
// neither.
func WorkerMessagesLoggedTogetherEmptyFieldsStopReason(stopReason string) string {
	return stopReason
}

// WorkerMessagesLoggedTogetherThinkingFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/14/fields/model. A
// Together engine's answer that carries a `reasoning` or a
// `reasoning_content` although it was asked with `reasoning.enabled` false,
// said once for the answer: `{model}` is the model, and `{thinkingChars}` its
// length in code points, in decimal digits.
func WorkerMessagesLoggedTogetherThinkingFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedTogetherThinkingFieldsThinkingChars fills
// protocol/specs/src/worker/messages.json, /logged/14/fields/thinkingChars. A
// Together engine's answer that carries a `reasoning` or a
// `reasoning_content` although it was asked with `reasoning.enabled` false,
// said once for the answer: `{model}` is the model, and `{thinkingChars}` its
// length in code points, in decimal digits.
func WorkerMessagesLoggedTogetherThinkingFieldsThinkingChars(thinkingChars string) string {
	return thinkingChars
}

// WorkerMessagesLoggedTogetherWindowFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/15/fields/model. A
// Together model whose entry in the model list states no context length, so
// that its window is the model catalogue's (WORKER-SERVICE.md M8): `{model}`
// is the model, and `{contextTokens}` that window, in decimal digits.
func WorkerMessagesLoggedTogetherWindowFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedTogetherWindowFieldsContextTokens fills
// protocol/specs/src/worker/messages.json, /logged/15/fields/contextTokens. A
// Together model whose entry in the model list states no context length, so
// that its window is the model catalogue's (WORKER-SERVICE.md M8): `{model}`
// is the model, and `{contextTokens}` that window, in decimal digits.
func WorkerMessagesLoggedTogetherWindowFieldsContextTokens(contextTokens string) string {
	return contextTokens
}

// WorkerMessagesLoggedGenerationRefusedFieldsProvider fills
// protocol/specs/src/worker/messages.json, /logged/16/fields/provider. A
// generation the provider refused, once it is not to be asked again
// (`refused`): `{provider}` is the provider, `{model}` the model, `{status}`
// the status, in decimal digits, and `{message}` what `refused` fills its
// `{message}` with.
func WorkerMessagesLoggedGenerationRefusedFieldsProvider(provider string) string {
	return provider
}

// WorkerMessagesLoggedGenerationRefusedFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/16/fields/model. A
// generation the provider refused, once it is not to be asked again
// (`refused`): `{provider}` is the provider, `{model}` the model, `{status}`
// the status, in decimal digits, and `{message}` what `refused` fills its
// `{message}` with.
func WorkerMessagesLoggedGenerationRefusedFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedGenerationRefusedFieldsStatus fills
// protocol/specs/src/worker/messages.json, /logged/16/fields/status. A
// generation the provider refused, once it is not to be asked again
// (`refused`): `{provider}` is the provider, `{model}` the model, `{status}`
// the status, in decimal digits, and `{message}` what `refused` fills its
// `{message}` with.
func WorkerMessagesLoggedGenerationRefusedFieldsStatus(status string) string {
	return status
}

// WorkerMessagesLoggedGenerationRefusedFieldsSaid fills
// protocol/specs/src/worker/messages.json, /logged/16/fields/said. A
// generation the provider refused, once it is not to be asked again
// (`refused`): `{provider}` is the provider, `{model}` the model, `{status}`
// the status, in decimal digits, and `{message}` what `refused` fills its
// `{message}` with.
func WorkerMessagesLoggedGenerationRefusedFieldsSaid(message string) string {
	return message
}

// WorkerMessagesLoggedGenerationUnansweredFieldsProvider fills
// protocol/specs/src/worker/messages.json, /logged/17/fields/provider. A
// generation that ended with no status and no whole answer, once it is not to
// be asked again (`generation-unanswered`): `{provider}` is the provider, and
// `{model}` the model. `reason` is the failure's words and those of what
// caused it.
func WorkerMessagesLoggedGenerationUnansweredFieldsProvider(provider string) string {
	return provider
}

// WorkerMessagesLoggedGenerationUnansweredFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/17/fields/model. A
// generation that ended with no status and no whole answer, once it is not to
// be asked again (`generation-unanswered`): `{provider}` is the provider, and
// `{model}` the model. `reason` is the failure's words and those of what
// caused it.
func WorkerMessagesLoggedGenerationUnansweredFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedGenerationFailedFieldsProvider fills
// protocol/specs/src/worker/messages.json, /logged/18/fields/provider. A
// generation the provider answered as failed (`generation-failed`):
// `{provider}` is the provider, `{model}` the model, and `{code}` the code it
// states, or `unknown` where it states none.
func WorkerMessagesLoggedGenerationFailedFieldsProvider(provider string) string {
	return provider
}

// WorkerMessagesLoggedGenerationFailedFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/18/fields/model. A
// generation the provider answered as failed (`generation-failed`):
// `{provider}` is the provider, `{model}` the model, and `{code}` the code it
// states, or `unknown` where it states none.
func WorkerMessagesLoggedGenerationFailedFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedGenerationFailedFieldsCode fills
// protocol/specs/src/worker/messages.json, /logged/18/fields/code. A
// generation the provider answered as failed (`generation-failed`):
// `{provider}` is the provider, `{model}` the model, and `{code}` the code it
// states, or `unknown` where it states none.
func WorkerMessagesLoggedGenerationFailedFieldsCode(code string) string {
	return code
}

// WorkerMessagesLoggedNotAnObjectFieldsProvider fills
// protocol/specs/src/worker/messages.json, /logged/19/fields/provider. An
// answer given whole, and not as a stream, whose body is not a JSON object
// (`details`' `not-an-object`): `{provider}` is the provider, and `{model}`
// the model.
func WorkerMessagesLoggedNotAnObjectFieldsProvider(provider string) string {
	return provider
}

// WorkerMessagesLoggedNotAnObjectFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/19/fields/model. An answer
// given whole, and not as a stream, whose body is not a JSON object
// (`details`' `not-an-object`): `{provider}` is the provider, and `{model}`
// the model.
func WorkerMessagesLoggedNotAnObjectFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedSeveralFieldsProvider fills
// protocol/specs/src/worker/messages.json, /logged/20/fields/provider. An
// answer that holds more than the one asked for (`details`' `several`):
// `{provider}` is the provider, `{model}` the model, `{stopReason}` why the
// model stopped, as `unreadable` says it, and `{count}` how many it holds, in
// decimal digits.
func WorkerMessagesLoggedSeveralFieldsProvider(provider string) string {
	return provider
}

// WorkerMessagesLoggedSeveralFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/20/fields/model. An answer
// that holds more than the one asked for (`details`' `several`): `{provider}`
// is the provider, `{model}` the model, `{stopReason}` why the model stopped,
// as `unreadable` says it, and `{count}` how many it holds, in decimal
// digits.
func WorkerMessagesLoggedSeveralFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedSeveralFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/20/fields/stopReason. An
// answer that holds more than the one asked for (`details`' `several`):
// `{provider}` is the provider, `{model}` the model, `{stopReason}` why the
// model stopped, as `unreadable` says it, and `{count}` how many it holds, in
// decimal digits.
func WorkerMessagesLoggedSeveralFieldsStopReason(stopReason string) string {
	return stopReason
}

// WorkerMessagesLoggedSeveralFieldsAnswers fills
// protocol/specs/src/worker/messages.json, /logged/20/fields/answers. An
// answer that holds more than the one asked for (`details`' `several`):
// `{provider}` is the provider, `{model}` the model, `{stopReason}` why the
// model stopped, as `unreadable` says it, and `{count}` how many it holds, in
// decimal digits.
func WorkerMessagesLoggedSeveralFieldsAnswers(count string) string {
	return count
}

// WorkerMessagesLoggedWithheldFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/21/fields/model. An answer
// the provider withheld (`withheld`): `{model}` is the model, and `{reason}`
// the provider's word for why, as `withheld` fills it. `category` is an
// Anthropic answer's `stop_details.category`, or null where it states none or
// is another provider's.
func WorkerMessagesLoggedWithheldFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedWithheldFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/21/fields/stopReason. An
// answer the provider withheld (`withheld`): `{model}` is the model, and
// `{reason}` the provider's word for why, as `withheld` fills it. `category`
// is an Anthropic answer's `stop_details.category`, or null where it states
// none or is another provider's.
func WorkerMessagesLoggedWithheldFieldsStopReason(reason string) string {
	return reason
}

// WorkerMessagesLoggedUnreadableFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/22/fields/model. An answer
// asked for as an array of objects that has a text and cannot be read as one
// (`unreadable`): `{model}` is the model, `{textLength}` the length of its
// text in code points, in decimal digits, and `{stopReason}` why the model
// stopped, as `unreadable` says it. `reason` is the failure's words.
func WorkerMessagesLoggedUnreadableFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedUnreadableFieldsTextLength fills
// protocol/specs/src/worker/messages.json, /logged/22/fields/textLength. An
// answer asked for as an array of objects that has a text and cannot be read
// as one (`unreadable`): `{model}` is the model, `{textLength}` the length of
// its text in code points, in decimal digits, and `{stopReason}` why the
// model stopped, as `unreadable` says it. `reason` is the failure's words.
func WorkerMessagesLoggedUnreadableFieldsTextLength(textLength string) string {
	return textLength
}

// WorkerMessagesLoggedUnreadableFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/22/fields/stopReason. An
// answer asked for as an array of objects that has a text and cannot be read
// as one (`unreadable`): `{model}` is the model, `{textLength}` the length of
// its text in code points, in decimal digits, and `{stopReason}` why the
// model stopped, as `unreadable` says it. `reason` is the failure's words.
func WorkerMessagesLoggedUnreadableFieldsStopReason(stopReason string) string {
	return stopReason
}

// WorkerMessagesLoggedLimitsUnlearnedFieldsEngine fills
// protocol/specs/src/worker/messages.json, /logged/23/fields/engine. An
// engine whose limits could not be learned, and are not stated
// (WORKER-SERVICE.md M3, LIBRARIAN.md § Limits): `{provider}` is its provider
// and `{model}` its model. `reason` is the failure's words.
func WorkerMessagesLoggedLimitsUnlearnedFieldsEngine(provider string, model string) string {
	return provider + " " + model
}

// WorkerMessagesLoggedLimitsLateFieldsEngine fills
// protocol/specs/src/worker/messages.json, /logged/24/fields/engine. An
// engine left out of a limits answer because its limits were not learned in
// time (LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}`
// its model, and `{budgetMs}` is `inferenceLimitsTimeoutMs` of
// definitions/tables/client/timing.ml, in decimal digits.
func WorkerMessagesLoggedLimitsLateFieldsEngine(provider string, model string) string {
	return provider + " " + model
}

// WorkerMessagesLoggedLimitsLateFieldsBudgetMs fills
// protocol/specs/src/worker/messages.json, /logged/24/fields/budgetMs. An
// engine left out of a limits answer because its limits were not learned in
// time (LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}`
// its model, and `{budgetMs}` is `inferenceLimitsTimeoutMs` of
// definitions/tables/client/timing.ml, in decimal digits.
func WorkerMessagesLoggedLimitsLateFieldsBudgetMs(budgetMs string) string {
	return budgetMs
}

// WorkerMessagesLoggedLimitsMissedFieldsMissed fills
// protocol/specs/src/worker/messages.json, /logged/25/fields/missed. Requests
// a service never read, because it fell behind the stream that carries them,
// where it answers limits (LIBRARIAN.md § Limits): `{missed}` is how many, in
// decimal digits. Which they were is not known, so none is answered, and each
// asker's own wait ends its request.
func WorkerMessagesLoggedLimitsMissedFieldsMissed(missed string) string {
	return missed
}

// WorkerMessagesLoggedLimitsUnsentFieldsOperation fills
// protocol/specs/src/worker/messages.json, /logged/26/fields/operation. A
// limits answer the bus did not take, after which the service goes on
// answering: `{operation}` is the request's channel, `match:limits-requested`
// or `gather:limits-requested`. `error` is the failure's words.
func WorkerMessagesLoggedLimitsUnsentFieldsOperation(operation string) string {
	return operation
}

// WorkerMessagesLoggedPdfRepairedFieldsAttempt fills
// protocol/specs/src/worker/messages.json, /logged/27/fields/attempt. A PDF's
// source the compiler refused, handed back to the model (Y12): `{attempt}` is
// which repair it is, `1` or `2`. `error` is what the compiler said, or its
// first 500 code points.
func WorkerMessagesLoggedPdfRepairedFieldsAttempt(attempt string) string {
	return attempt
}

// WorkerMessagesLoggedCitationsUnmarkedFieldsCitations fills
// protocol/specs/src/worker/messages.json, /logged/28/fields/citations. A PDF
// whose source compiles, and does not with each claim's end marked, so that
// it is uploaded without its citations (Y13): `{citations}` is how many there
// were, in decimal digits. `error` is what the compiler said, or its first
// 500 code points.
func WorkerMessagesLoggedCitationsUnmarkedFieldsCitations(citations string) string {
	return citations
}

// WorkerMessagesLoggedCitationUnlandedFieldsCitedResourceId fills
// protocol/specs/src/worker/messages.json, /logged/29/fields/citedResourceId.
// A citation of a PDF the compiler gives no point for (Y13):
// `{citedResourceId}` is the resource it cites. `exactPreview` is its claim,
// or the claim's first 80 code points.
func WorkerMessagesLoggedCitationUnlandedFieldsCitedResourceId(citedResourceId string) string {
	return citedResourceId
}

// WorkerMessagesLoggedPdfTextAbsentFieldsJobId fills
// protocol/specs/src/worker/messages.json, /logged/30/fields/jobId. A PDF the
// job made whose text is not to be had, so that none of its citations is made
// (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and
// `{citations}` how many there were, in decimal digits. `reason` says why:
// the decline's, or `other-content`, or the failure's words where the text
// could not be made, added or read.
func WorkerMessagesLoggedPdfTextAbsentFieldsJobId(jobId string) string {
	return jobId
}

// WorkerMessagesLoggedPdfTextAbsentFieldsResourceId fills
// protocol/specs/src/worker/messages.json, /logged/30/fields/resourceId. A
// PDF the job made whose text is not to be had, so that none of its citations
// is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and
// `{citations}` how many there were, in decimal digits. `reason` says why:
// the decline's, or `other-content`, or the failure's words where the text
// could not be made, added or read.
func WorkerMessagesLoggedPdfTextAbsentFieldsResourceId(resourceId string) string {
	return resourceId
}

// WorkerMessagesLoggedPdfTextAbsentFieldsCitations fills
// protocol/specs/src/worker/messages.json, /logged/30/fields/citations. A PDF
// the job made whose text is not to be had, so that none of its citations is
// made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and
// `{citations}` how many there were, in decimal digits. `reason` says why:
// the decline's, or `other-content`, or the failure's words where the text
// could not be made, added or read.
func WorkerMessagesLoggedPdfTextAbsentFieldsCitations(citations string) string {
	return citations
}

// WorkerMessagesLoggedReaderEndedFieldsProgram fills
// protocol/specs/src/worker/messages.json, /logged/31/fields/program. A
// process that reads a file for its text ended before its answer was whole,
// or was ended, and is started again (WORKER-SERVICE.md W6): `{program}` is
// its program's name, `{jobId}` the job, and `{resourceId}` the resource.
// `error` is how it ended.
func WorkerMessagesLoggedReaderEndedFieldsProgram(program string) string {
	return program
}

// WorkerMessagesLoggedReaderEndedFieldsJobId fills
// protocol/specs/src/worker/messages.json, /logged/31/fields/jobId. A process
// that reads a file for its text ended before its answer was whole, or was
// ended, and is started again (WORKER-SERVICE.md W6): `{program}` is its
// program's name, `{jobId}` the job, and `{resourceId}` the resource. `error`
// is how it ended.
func WorkerMessagesLoggedReaderEndedFieldsJobId(jobId string) string {
	return jobId
}

// WorkerMessagesLoggedReaderEndedFieldsResourceId fills
// protocol/specs/src/worker/messages.json, /logged/31/fields/resourceId. A
// process that reads a file for its text ended before its answer was whole,
// or was ended, and is started again (WORKER-SERVICE.md W6): `{program}` is
// its program's name, `{jobId}` the job, and `{resourceId}` the resource.
// `error` is how it ended.
func WorkerMessagesLoggedReaderEndedFieldsResourceId(resourceId string) string {
	return resourceId
}

// WorkerMessagesLoggedCitationUnfoundFieldsJobId fills
// protocol/specs/src/worker/messages.json, /logged/32/fields/jobId. A
// citation whose claim is not in the PDF's text where the compiler says it
// ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource,
// `{citedResourceId}` the resource it cites, and `{landedPage}` the page the
// compiler says, in decimal digits. `exactPreview` is the claim, or its first
// 80 code points.
func WorkerMessagesLoggedCitationUnfoundFieldsJobId(jobId string) string {
	return jobId
}

// WorkerMessagesLoggedCitationUnfoundFieldsResourceId fills
// protocol/specs/src/worker/messages.json, /logged/32/fields/resourceId. A
// citation whose claim is not in the PDF's text where the compiler says it
// ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource,
// `{citedResourceId}` the resource it cites, and `{landedPage}` the page the
// compiler says, in decimal digits. `exactPreview` is the claim, or its first
// 80 code points.
func WorkerMessagesLoggedCitationUnfoundFieldsResourceId(resourceId string) string {
	return resourceId
}

// WorkerMessagesLoggedCitationUnfoundFieldsCitedResourceId fills
// protocol/specs/src/worker/messages.json, /logged/32/fields/citedResourceId.
// A citation whose claim is not in the PDF's text where the compiler says it
// ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource,
// `{citedResourceId}` the resource it cites, and `{landedPage}` the page the
// compiler says, in decimal digits. `exactPreview` is the claim, or its first
// 80 code points.
func WorkerMessagesLoggedCitationUnfoundFieldsCitedResourceId(citedResourceId string) string {
	return citedResourceId
}

// WorkerMessagesLoggedCitationUnfoundFieldsLandedPage fills
// protocol/specs/src/worker/messages.json, /logged/32/fields/landedPage. A
// citation whose claim is not in the PDF's text where the compiler says it
// ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource,
// `{citedResourceId}` the resource it cites, and `{landedPage}` the page the
// compiler says, in decimal digits. `exactPreview` is the claim, or its first
// 80 code points.
func WorkerMessagesLoggedCitationUnfoundFieldsLandedPage(landedPage string) string {
	return landedPage
}

// WorkerMessagesLoggedClaimDeclinedFieldsDomain fills
// protocol/specs/src/worker/messages.json, /logged/33/fields/domain. A claim,
// or a list of the workers, refused for any reason but `none-pending` (P3):
// `{domain}` is the knowledge base's domain. `code` is the refusal's code as
// the SDK says it, or null where the refusal was the worker's own, and
// `refusal` what it said.
func WorkerMessagesLoggedClaimDeclinedFieldsDomain(domain string) string {
	return domain
}

// WorkerMessagesLoggedCancelRequestedFieldsJobId fills
// protocol/specs/src/worker/messages.json, /logged/34/fields/jobId. A stop
// asked for of the job an engine holds, as the engine hears of it (Q4):
// `{jobId}` is the job.
func WorkerMessagesLoggedCancelRequestedFieldsJobId(jobId string) string {
	return jobId
}

// WorkerMessagesLoggedJobFailedFieldsJobId fills
// protocol/specs/src/worker/messages.json, /logged/35/fields/jobId. What
// stopped a job's work, or the settling of it (F1): `{jobId}` is the job.
// `error` is the failure's words, and `failureClass` its class, or null where
// it has none.
func WorkerMessagesLoggedJobFailedFieldsJobId(jobId string) string {
	return jobId
}

// WorkerMessagesLoggedFailureUnsentFieldsJobId fills
// protocol/specs/src/worker/messages.json, /logged/36/fields/jobId. An end of
// a job that the dispatcher did not take, or that nobody answered while the
// client was open (F1): `{jobId}` is the job. `error` is why, in words.
func WorkerMessagesLoggedFailureUnsentFieldsJobId(jobId string) string {
	return jobId
}

// WorkerMessagesLoggedGenerationOutOfTimeFieldsProvider fills
// protocol/specs/src/worker/messages.json, /logged/37/fields/provider. A
// generation ended because it was not answered in its time (F9): `{provider}`
// is the engine's provider, `{model}` its model, and `{boundMs}`
// `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal
// digits.
func WorkerMessagesLoggedGenerationOutOfTimeFieldsProvider(provider string) string {
	return provider
}

// WorkerMessagesLoggedGenerationOutOfTimeFieldsModel fills
// protocol/specs/src/worker/messages.json, /logged/37/fields/model. A
// generation ended because it was not answered in its time (F9): `{provider}`
// is the engine's provider, `{model}` its model, and `{boundMs}`
// `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal
// digits.
func WorkerMessagesLoggedGenerationOutOfTimeFieldsModel(model string) string {
	return model
}

// WorkerMessagesLoggedGenerationOutOfTimeFieldsLabel fills
// protocol/specs/src/worker/messages.json, /logged/37/fields/label. A
// generation ended because it was not answered in its time (F9): `{provider}`
// is the engine's provider, `{model}` its model, and `{boundMs}`
// `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal
// digits.
func WorkerMessagesLoggedGenerationOutOfTimeFieldsLabel(provider string, model string) string {
	return provider + ":" + model
}

// WorkerMessagesLoggedGenerationOutOfTimeFieldsBoundMs fills
// protocol/specs/src/worker/messages.json, /logged/37/fields/boundMs. A
// generation ended because it was not answered in its time (F9): `{provider}`
// is the engine's provider, `{model}` its model, and `{boundMs}`
// `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal
// digits.
func WorkerMessagesLoggedGenerationOutOfTimeFieldsBoundMs(boundMs string) string {
	return boundMs
}

// WorkerMessagesLoggedPieceHalvedFieldsDepth fills
// protocol/specs/src/worker/messages.json, /logged/38/fields/depth. A piece
// that is asked about again in halves (F6, F7): `{depth}` is how many
// halvings make a half, `1` for a half of a piece of the text, `{pieceChars}`
// the piece's length in code points, and `{size}` the size its halves are cut
// at, in tokens, each in decimal digits. `error` is why, in words.
func WorkerMessagesLoggedPieceHalvedFieldsDepth(depth string) string {
	return depth
}

// WorkerMessagesLoggedPieceHalvedFieldsPieceChars fills
// protocol/specs/src/worker/messages.json, /logged/38/fields/pieceChars. A
// piece that is asked about again in halves (F6, F7): `{depth}` is how many
// halvings make a half, `1` for a half of a piece of the text, `{pieceChars}`
// the piece's length in code points, and `{size}` the size its halves are cut
// at, in tokens, each in decimal digits. `error` is why, in words.
func WorkerMessagesLoggedPieceHalvedFieldsPieceChars(pieceChars string) string {
	return pieceChars
}

// WorkerMessagesLoggedPieceHalvedFieldsNextChunkSizeTokens fills
// protocol/specs/src/worker/messages.json,
// /logged/38/fields/nextChunkSizeTokens. A piece that is asked about again in
// halves (F6, F7): `{depth}` is how many halvings make a half, `1` for a half
// of a piece of the text, `{pieceChars}` the piece's length in code points,
// and `{size}` the size its halves are cut at, in tokens, each in decimal
// digits. `error` is why, in words.
func WorkerMessagesLoggedPieceHalvedFieldsNextChunkSizeTokens(size string) string {
	return size
}

// WorkerMessagesLoggedPieceAskedAgainFieldsPieceChars fills
// protocol/specs/src/worker/messages.json, /logged/39/fields/pieceChars. A
// piece that cannot be cut smaller, whose answer was cut off and which is
// asked about once more (F5): `{pieceChars}` is its length in code points,
// and `{pieceTokens}` its tokens (D3), each in decimal digits. `error` is
// why, in words.
func WorkerMessagesLoggedPieceAskedAgainFieldsPieceChars(pieceChars string) string {
	return pieceChars
}

// WorkerMessagesLoggedPieceAskedAgainFieldsPieceTokens fills
// protocol/specs/src/worker/messages.json, /logged/39/fields/pieceTokens. A
// piece that cannot be cut smaller, whose answer was cut off and which is
// asked about once more (F5): `{pieceChars}` is its length in code points,
// and `{pieceTokens}` its tokens (D3), each in decimal digits. `error` is
// why, in words.
func WorkerMessagesLoggedPieceAskedAgainFieldsPieceTokens(pieceTokens string) string {
	return pieceTokens
}

// WorkerMessagesLoggedPieceKeptFieldsPieceChars fills
// protocol/specs/src/worker/messages.json, /logged/40/fields/pieceChars. A
// piece that cannot be cut smaller, whose extraction is taken to have missed
// mentions and is kept all the same (K5): `{pieceChars}` is its length in
// code points, `{pieceTokens}` its tokens (D3), and `{mentions}` how many
// mentions it found, each in decimal digits. `error` says what was found and
// what was counted.
func WorkerMessagesLoggedPieceKeptFieldsPieceChars(pieceChars string) string {
	return pieceChars
}

// WorkerMessagesLoggedPieceKeptFieldsPieceTokens fills
// protocol/specs/src/worker/messages.json, /logged/40/fields/pieceTokens. A
// piece that cannot be cut smaller, whose extraction is taken to have missed
// mentions and is kept all the same (K5): `{pieceChars}` is its length in
// code points, `{pieceTokens}` its tokens (D3), and `{mentions}` how many
// mentions it found, each in decimal digits. `error` says what was found and
// what was counted.
func WorkerMessagesLoggedPieceKeptFieldsPieceTokens(pieceTokens string) string {
	return pieceTokens
}

// WorkerMessagesLoggedPieceKeptFieldsSalvaged fills
// protocol/specs/src/worker/messages.json, /logged/40/fields/salvaged. A
// piece that cannot be cut smaller, whose extraction is taken to have missed
// mentions and is kept all the same (K5): `{pieceChars}` is its length in
// code points, `{pieceTokens}` its tokens (D3), and `{mentions}` how many
// mentions it found, each in decimal digits. `error` says what was found and
// what was counted.
func WorkerMessagesLoggedPieceKeptFieldsSalvaged(mentions string) string {
	return mentions
}

// WorkerMessagesLoggedExtractionAskedFieldsEntityTypes fills
// protocol/specs/src/worker/messages.json, /logged/41/fields/entityTypes. An
// entity type of a linking job, before its first piece is asked about (K4):
// `{entityType}` is the type, `{textLength}` the text's length in code
// points, `{size}` the size its pieces open at, `{ceiling}` the most that
// size may become (D7), and `{output}` the tokens an answer is given (D3,
// D21), each number in decimal digits.
func WorkerMessagesLoggedExtractionAskedFieldsEntityTypes(entityType string) string {
	return entityType
}

// WorkerMessagesLoggedExtractionAskedFieldsChars fills
// protocol/specs/src/worker/messages.json, /logged/41/fields/chars. An entity
// type of a linking job, before its first piece is asked about (K4):
// `{entityType}` is the type, `{textLength}` the text's length in code
// points, `{size}` the size its pieces open at, `{ceiling}` the most that
// size may become (D7), and `{output}` the tokens an answer is given (D3,
// D21), each number in decimal digits.
func WorkerMessagesLoggedExtractionAskedFieldsChars(textLength string) string {
	return textLength
}

// WorkerMessagesLoggedExtractionAskedFieldsOpeningChunkSizeTokens fills
// protocol/specs/src/worker/messages.json,
// /logged/41/fields/openingChunkSizeTokens. An entity type of a linking job,
// before its first piece is asked about (K4): `{entityType}` is the type,
// `{textLength}` the text's length in code points, `{size}` the size its
// pieces open at, `{ceiling}` the most that size may become (D7), and
// `{output}` the tokens an answer is given (D3, D21), each number in decimal
// digits.
func WorkerMessagesLoggedExtractionAskedFieldsOpeningChunkSizeTokens(size string) string {
	return size
}

// WorkerMessagesLoggedExtractionAskedFieldsCeilingChunkSizeTokens fills
// protocol/specs/src/worker/messages.json,
// /logged/41/fields/ceilingChunkSizeTokens. An entity type of a linking job,
// before its first piece is asked about (K4): `{entityType}` is the type,
// `{textLength}` the text's length in code points, `{size}` the size its
// pieces open at, `{ceiling}` the most that size may become (D7), and
// `{output}` the tokens an answer is given (D3, D21), each number in decimal
// digits.
func WorkerMessagesLoggedExtractionAskedFieldsCeilingChunkSizeTokens(ceiling string) string {
	return ceiling
}

// WorkerMessagesLoggedExtractionAskedFieldsOutputBudget fills
// protocol/specs/src/worker/messages.json, /logged/41/fields/outputBudget. An
// entity type of a linking job, before its first piece is asked about (K4):
// `{entityType}` is the type, `{textLength}` the text's length in code
// points, `{size}` the size its pieces open at, `{ceiling}` the most that
// size may become (D7), and `{output}` the tokens an answer is given (D3,
// D21), each number in decimal digits.
func WorkerMessagesLoggedExtractionAskedFieldsOutputBudget(output string) string {
	return output
}

// WorkerMessagesLoggedExtractionAnsweredFieldsAt fills
// protocol/specs/src/worker/messages.json, /logged/42/fields/at. An
// extraction's answer, whatever is then made of it (K4): `{at}` is where its
// piece of the text starts, `{textLength}` the text's length, `{size}` the
// size the piece was cut at, in tokens, `{pieceChars}` the length of what was
// asked about, the piece or a half of it, and `{items}` how many elements the
// answer holds, each in decimal digits, and each length and place in code
// points.
func WorkerMessagesLoggedExtractionAnsweredFieldsAt(at string) string {
	return at
}

// WorkerMessagesLoggedExtractionAnsweredFieldsTotalChars fills
// protocol/specs/src/worker/messages.json, /logged/42/fields/totalChars. An
// extraction's answer, whatever is then made of it (K4): `{at}` is where its
// piece of the text starts, `{textLength}` the text's length, `{size}` the
// size the piece was cut at, in tokens, `{pieceChars}` the length of what was
// asked about, the piece or a half of it, and `{items}` how many elements the
// answer holds, each in decimal digits, and each length and place in code
// points.
func WorkerMessagesLoggedExtractionAnsweredFieldsTotalChars(textLength string) string {
	return textLength
}

// WorkerMessagesLoggedExtractionAnsweredFieldsChunkSizeTokens fills
// protocol/specs/src/worker/messages.json, /logged/42/fields/chunkSizeTokens.
// An extraction's answer, whatever is then made of it (K4): `{at}` is where
// its piece of the text starts, `{textLength}` the text's length, `{size}`
// the size the piece was cut at, in tokens, `{pieceChars}` the length of what
// was asked about, the piece or a half of it, and `{items}` how many elements
// the answer holds, each in decimal digits, and each length and place in code
// points.
func WorkerMessagesLoggedExtractionAnsweredFieldsChunkSizeTokens(size string) string {
	return size
}

// WorkerMessagesLoggedExtractionAnsweredFieldsPieceChars fills
// protocol/specs/src/worker/messages.json, /logged/42/fields/pieceChars. An
// extraction's answer, whatever is then made of it (K4): `{at}` is where its
// piece of the text starts, `{textLength}` the text's length, `{size}` the
// size the piece was cut at, in tokens, `{pieceChars}` the length of what was
// asked about, the piece or a half of it, and `{items}` how many elements the
// answer holds, each in decimal digits, and each length and place in code
// points.
func WorkerMessagesLoggedExtractionAnsweredFieldsPieceChars(pieceChars string) string {
	return pieceChars
}

// WorkerMessagesLoggedExtractionAnsweredFieldsItems fills
// protocol/specs/src/worker/messages.json, /logged/42/fields/items. An
// extraction's answer, whatever is then made of it (K4): `{at}` is where its
// piece of the text starts, `{textLength}` the text's length, `{size}` the
// size the piece was cut at, in tokens, `{pieceChars}` the length of what was
// asked about, the piece or a half of it, and `{items}` how many elements the
// answer holds, each in decimal digits, and each length and place in code
// points.
func WorkerMessagesLoggedExtractionAnsweredFieldsItems(items string) string {
	return items
}

// WorkerMessagesLoggedCountFailedFieldsPieceChars fills
// protocol/specs/src/worker/messages.json, /logged/43/fields/pieceChars. A
// count that failed, and so checked nothing (K6): `{pieceChars}` is the
// length of its piece in code points, in decimal digits. `error` is why, in
// words.
func WorkerMessagesLoggedCountFailedFieldsPieceChars(pieceChars string) string {
	return pieceChars
}

// WorkerMessagesLoggedCountUnansweredFieldsPieceChars fills
// protocol/specs/src/worker/messages.json, /logged/44/fields/pieceChars. A
// count whose answer answers no count, and so checked nothing (K6):
// `{pieceChars}` is the length of its piece in code points, and `{elements}`
// how many elements the answer holds, each in decimal digits, and
// `{stopReason}` why the model stopped, as `unreadable` says it.
func WorkerMessagesLoggedCountUnansweredFieldsPieceChars(pieceChars string) string {
	return pieceChars
}

// WorkerMessagesLoggedCountUnansweredFieldsStopReason fills
// protocol/specs/src/worker/messages.json, /logged/44/fields/stopReason. A
// count whose answer answers no count, and so checked nothing (K6):
// `{pieceChars}` is the length of its piece in code points, and `{elements}`
// how many elements the answer holds, each in decimal digits, and
// `{stopReason}` why the model stopped, as `unreadable` says it.
func WorkerMessagesLoggedCountUnansweredFieldsStopReason(stopReason string) string {
	return stopReason
}

// WorkerMessagesLoggedCountUnansweredFieldsElements fills
// protocol/specs/src/worker/messages.json, /logged/44/fields/elements. A
// count whose answer answers no count, and so checked nothing (K6):
// `{pieceChars}` is the length of its piece in code points, and `{elements}`
// how many elements the answer holds, each in decimal digits, and
// `{stopReason}` why the model stopped, as `unreadable` says it.
func WorkerMessagesLoggedCountUnansweredFieldsElements(elements string) string {
	return elements
}

// WorkerMessagesLoggedProposalsReadFieldsMotivation fills
// protocol/specs/src/worker/messages.json, /logged/45/fields/motivation. A
// commenting or a tagging job's answer, read (D8): `{motivation}` is the
// job's motivation, `{proposals}` how many of the answer's elements are
// proposals, and `{elements}` how many it holds, each number in decimal
// digits.
func WorkerMessagesLoggedProposalsReadFieldsMotivation(motivation string) string {
	return motivation
}

// WorkerMessagesLoggedProposalsReadFieldsProposals fills
// protocol/specs/src/worker/messages.json, /logged/45/fields/proposals. A
// commenting or a tagging job's answer, read (D8): `{motivation}` is the
// job's motivation, `{proposals}` how many of the answer's elements are
// proposals, and `{elements}` how many it holds, each number in decimal
// digits.
func WorkerMessagesLoggedProposalsReadFieldsProposals(proposals string) string {
	return proposals
}

// WorkerMessagesLoggedProposalsReadFieldsElements fills
// protocol/specs/src/worker/messages.json, /logged/45/fields/elements. A
// commenting or a tagging job's answer, read (D8): `{motivation}` is the
// job's motivation, `{proposals}` how many of the answer's elements are
// proposals, and `{elements}` how many it holds, each number in decimal
// digits.
func WorkerMessagesLoggedProposalsReadFieldsElements(elements string) string {
	return elements
}

// WorkerMessagesLoggedMentionOfAnotherTypeFieldsText fills
// protocol/specs/src/worker/messages.json, /logged/47/fields/text. A mention
// of another entity type than the one asked for (K4): `{exact}` is its text
// as the model quoted it, and `{entityType}` the type the model gave it.
func WorkerMessagesLoggedMentionOfAnotherTypeFieldsText(exact string) string {
	return exact
}

// WorkerMessagesLoggedMentionOfAnotherTypeFieldsEntityType fills
// protocol/specs/src/worker/messages.json, /logged/47/fields/entityType. A
// mention of another entity type than the one asked for (K4): `{exact}` is
// its text as the model quoted it, and `{entityType}` the type the model gave
// it.
func WorkerMessagesLoggedMentionOfAnotherTypeFieldsEntityType(entityType string) string {
	return entityType
}

// WorkerMessagesLoggedMentionUnfoundFieldsText fills
// protocol/specs/src/worker/messages.json, /logged/48/fields/text. A mention
// whose text is nowhere in the resource (D8): `{exact}` is its text as the
// model quoted it, and `{entityType}` its type.
func WorkerMessagesLoggedMentionUnfoundFieldsText(exact string) string {
	return exact
}

// WorkerMessagesLoggedMentionUnfoundFieldsEntityType fills
// protocol/specs/src/worker/messages.json, /logged/48/fields/entityType. A
// mention whose text is nowhere in the resource (D8): `{exact}` is its text
// as the model quoted it, and `{entityType}` its type.
func WorkerMessagesLoggedMentionUnfoundFieldsEntityType(entityType string) string {
	return entityType
}

// WorkerMessagesLoggedProposalUnfoundFieldsMotivation fills
// protocol/specs/src/worker/messages.json, /logged/49/fields/motivation. A
// proposal of a highlighting, a commenting or an assessing job whose text is
// nowhere in the resource (D8): `{motivation}` is the job's motivation, and
// `{exact}` the text as the model quoted it.
func WorkerMessagesLoggedProposalUnfoundFieldsMotivation(motivation string) string {
	return motivation
}

// WorkerMessagesLoggedProposalUnfoundFieldsText fills
// protocol/specs/src/worker/messages.json, /logged/49/fields/text. A proposal
// of a highlighting, a commenting or an assessing job whose text is nowhere
// in the resource (D8): `{motivation}` is the job's motivation, and `{exact}`
// the text as the model quoted it.
func WorkerMessagesLoggedProposalUnfoundFieldsText(exact string) string {
	return exact
}

// WorkerMessagesLoggedTagUnfoundFieldsMotivation fills
// protocol/specs/src/worker/messages.json, /logged/50/fields/motivation. A
// proposal of a tagging job whose text is nowhere in the resource (D8):
// `{category}` is the category asked for, and `{exact}` the text as the model
// quoted it.
func WorkerMessagesLoggedTagUnfoundFieldsMotivation() string {
	return "tagging"
}

// WorkerMessagesLoggedTagUnfoundFieldsCategory fills
// protocol/specs/src/worker/messages.json, /logged/50/fields/category. A
// proposal of a tagging job whose text is nowhere in the resource (D8):
// `{category}` is the category asked for, and `{exact}` the text as the model
// quoted it.
func WorkerMessagesLoggedTagUnfoundFieldsCategory(category string) string {
	return category
}

// WorkerMessagesLoggedTagUnfoundFieldsText fills
// protocol/specs/src/worker/messages.json, /logged/50/fields/text. A proposal
// of a tagging job whose text is nowhere in the resource (D8): `{category}`
// is the category asked for, and `{exact}` the text as the model quoted it.
func WorkerMessagesLoggedTagUnfoundFieldsText(exact string) string {
	return exact
}

// WorkerMessagesLoggedAnchoredInDoubtFieldsLabel fills
// protocol/specs/src/worker/messages.json, /logged/51/fields/label. A span
// whose place may not be the one the model meant (D8): `{label}` is what it
// is, as `xynolog.detection.anchors` counts it under `detection.label`
// (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as
// the model quoted it, and `{anchorMethod}` how its place was found,
// `first-of-many` or `fuzzy-match`
// (definitions/tables/annotations/reconcile_cases.ml).
func WorkerMessagesLoggedAnchoredInDoubtFieldsLabel(label string) string {
	return label
}

// WorkerMessagesLoggedAnchoredInDoubtFieldsText fills
// protocol/specs/src/worker/messages.json, /logged/51/fields/text. A span
// whose place may not be the one the model meant (D8): `{label}` is what it
// is, as `xynolog.detection.anchors` counts it under `detection.label`
// (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as
// the model quoted it, and `{anchorMethod}` how its place was found,
// `first-of-many` or `fuzzy-match`
// (definitions/tables/annotations/reconcile_cases.ml).
func WorkerMessagesLoggedAnchoredInDoubtFieldsText(exact string) string {
	return exact
}

// WorkerMessagesLoggedAnchoredInDoubtFieldsAnchorMethod fills
// protocol/specs/src/worker/messages.json, /logged/51/fields/anchorMethod. A
// span whose place may not be the one the model meant (D8): `{label}` is what
// it is, as `xynolog.detection.anchors` counts it under `detection.label`
// (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as
// the model quoted it, and `{anchorMethod}` how its place was found,
// `first-of-many` or `fuzzy-match`
// (definitions/tables/annotations/reconcile_cases.ml).
func WorkerMessagesLoggedAnchoredInDoubtFieldsAnchorMethod(anchorMethod string) string {
	return anchorMethod
}

// WorkerMessagesLoggedTaskUnknownFieldsTask fills
// protocol/specs/src/worker/messages.json, /logged/52/fields/task. A yield
// job whose `task` is none of the `tasks` of
// definitions/tables/worker/generation_choices.ml, and is the instruction its
// prompt gives, as it is written (Y2): `{task}` is the task.
func WorkerMessagesLoggedTaskUnknownFieldsTask(task string) string {
	return task
}

// WorkerMessagesLoggedStructureUnknownFieldsStructure fills
// protocol/specs/src/worker/messages.json, /logged/53/fields/structure. A
// yield job whose `structure` is not empty and none of the `structures` of
// definitions/tables/worker/generation_choices.ml, and is what its prompt
// asks the document to be organized as, as it is written (Y2): `{structure}`
// is the structure.
func WorkerMessagesLoggedStructureUnknownFieldsStructure(structure string) string {
	return structure
}

// WorkerMessagesLoggedCitationUnshownFieldsResourceId fills
// protocol/specs/src/worker/messages.json, /logged/54/fields/resourceId. A
// citation of a resource the context did not show (Y4): `{resourceId}` is the
// id the model wrote.
func WorkerMessagesLoggedCitationUnshownFieldsResourceId(resourceId string) string {
	return resourceId
}

// WorkerMessagesLoggedCitationAnnotationUnshownFieldsResourceId fills
// protocol/specs/src/worker/messages.json, /logged/55/fields/resourceId. A
// citation of a resource the context showed, by an annotation it did not
// (Y4): `{resourceId}` is the resource, and `{annotationId}` the annotation's
// id as the model wrote it.
func WorkerMessagesLoggedCitationAnnotationUnshownFieldsResourceId(resourceId string) string {
	return resourceId
}

// WorkerMessagesLoggedCitationAnnotationUnshownFieldsAnnotationId fills
// protocol/specs/src/worker/messages.json, /logged/55/fields/annotationId. A
// citation of a resource the context showed, by an annotation it did not
// (Y4): `{resourceId}` is the resource, and `{annotationId}` the annotation's
// id as the model wrote it.
func WorkerMessagesLoggedCitationAnnotationUnshownFieldsAnnotationId(annotationId string) string {
	return annotationId
}

// WorkerMessagesLoggedCitationUnnamedFieldsResourceId fills
// protocol/specs/src/worker/messages.json, /logged/56/fields/resourceId. A
// mark without a claim whose source the context named only by its id (Y4):
// `{resourceId}` is the source.
func WorkerMessagesLoggedCitationUnnamedFieldsResourceId(resourceId string) string {
	return resourceId
}

// WorkerMessagesLoggedCitationRepeatedFieldsResourceId fills
// protocol/specs/src/worker/messages.json, /logged/57/fields/resourceId. A
// citation that comes to the annotation another of the document's citations
// made, as where a claim names one source twice (Y7): `{resourceId}` is the
// resource it cites.
func WorkerMessagesLoggedCitationRepeatedFieldsResourceId(resourceId string) string {
	return resourceId
}

// WorkerMessagesLoggedCitationPassageUnreadFieldsResourceId fills
// protocol/specs/src/worker/messages.json, /logged/58/fields/resourceId. A
// citation of an annotation that was not to be read when the citations were
// made, so that its body names the cited resource alone (Y7): `{resourceId}`
// is the resource, and `{annotationId}` the annotation. `reason` is the
// failure's words.
func WorkerMessagesLoggedCitationPassageUnreadFieldsResourceId(resourceId string) string {
	return resourceId
}

// WorkerMessagesLoggedCitationPassageUnreadFieldsAnnotationId fills
// protocol/specs/src/worker/messages.json, /logged/58/fields/annotationId. A
// citation of an annotation that was not to be read when the citations were
// made, so that its body names the cited resource alone (Y7): `{resourceId}`
// is the resource, and `{annotationId}` the annotation. `reason` is the
// failure's words.
func WorkerMessagesLoggedCitationPassageUnreadFieldsAnnotationId(annotationId string) string {
	return annotationId
}

// WorkerMessagesLoggedExtensionOfAnotherFormatFieldsJobId fills
// protocol/specs/src/worker/messages.json, /logged/59/fields/jobId. A
// document whose `storageUri` does not end in its media type's `extension`
// (definitions/tables/media_types/registry.ml), in capital letters or small
// (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}`
// the document's media type, and `{extension}` that extension.
func WorkerMessagesLoggedExtensionOfAnotherFormatFieldsJobId(jobId string) string {
	return jobId
}

// WorkerMessagesLoggedExtensionOfAnotherFormatFieldsStorageUri fills
// protocol/specs/src/worker/messages.json, /logged/59/fields/storageUri. A
// document whose `storageUri` does not end in its media type's `extension`
// (definitions/tables/media_types/registry.ml), in capital letters or small
// (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}`
// the document's media type, and `{extension}` that extension.
func WorkerMessagesLoggedExtensionOfAnotherFormatFieldsStorageUri(storageUri string) string {
	return storageUri
}

// WorkerMessagesLoggedExtensionOfAnotherFormatFieldsFormat fills
// protocol/specs/src/worker/messages.json, /logged/59/fields/format. A
// document whose `storageUri` does not end in its media type's `extension`
// (definitions/tables/media_types/registry.ml), in capital letters or small
// (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}`
// the document's media type, and `{extension}` that extension.
func WorkerMessagesLoggedExtensionOfAnotherFormatFieldsFormat(mediaType string) string {
	return mediaType
}

// WorkerMessagesLoggedExtensionOfAnotherFormatFieldsExpectedExtension fills
// protocol/specs/src/worker/messages.json,
// /logged/59/fields/expectedExtension. A document whose `storageUri` does not
// end in its media type's `extension`
// (definitions/tables/media_types/registry.ml), in capital letters or small
// (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}`
// the document's media type, and `{extension}` that extension.
func WorkerMessagesLoggedExtensionOfAnotherFormatFieldsExpectedExtension(extension string) string {
	return extension
}
