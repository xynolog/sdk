// Generated from the services' tables of protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/texts.ml)

package xynolog.services

import xynolog.Generated

/** The texts of the tables the services keep to that are filled, each a function: its placeholders are its parameters, in the order they appear, and it answers the text filled. A number a table states the digits of, as an event file's, is written in them, with leading zeros. */
@Generated
public object ServiceTexts {
    /** Each kind of derived file, by its name. One kind of file the Archivist makes of the record and can make again, as definitions/tables/archivist/derived.ml lists them. Each is JSON indented by two spaces. Its whole path from the state directory, `/`-separated. What fills each part in braces is in the table's `holes`. protocol/specs/src/archivist/derived.json, /files/view/path. */
    public fun archivistDerivedFilesViewPath(shard: String, resourceId: String): String = "resources/" + shard + "/" + resourceId + ".json"

    /** Each kind of derived file, by its name. One kind of file the Archivist makes of the record and can make again, as definitions/tables/archivist/derived.ml lists them. Each is JSON indented by two spaces. Its whole path from the state directory, `/`-separated. What fills each part in braces is in the table's `holes`. protocol/specs/src/archivist/derived.json, /files/storageUri/path. */
    public fun archivistDerivedFilesStorageUriPath(shard: String, uriHash: String): String = "projections/storage-uri/" + shard + "/" + uriHash + ".json"

    /** Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`. protocol/specs/src/archivist/layout.json, /files/inference/path. */
    public fun archivistLayoutFilesInferencePath(inferenceName: String): String = ".xyno/stack/inference/" + inferenceName + ".yaml"

    /** Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`. protocol/specs/src/archivist/layout.json, /files/resourceEvents/path. */
    public fun archivistLayoutFilesResourceEventsPath(shard: String, resourceId: String, eventFile: String): String = ".xyno/resources/" + shard + "/" + resourceId + "/" + eventFile

    /** Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`. protocol/specs/src/archivist/layout.json, /files/vocabularyEvents/path. */
    public fun archivistLayoutFilesVocabularyEventsPath(eventFile: String): String = ".xyno/vocabulary/" + eventFile

    /** Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`. protocol/specs/src/archivist/layout.json, /files/principalEvents/path. */
    public fun archivistLayoutFilesPrincipalEventsPath(shard: String, didHash: String, eventFile: String): String = ".xyno/principals/" + shard + "/" + didHash + "/" + eventFile

    /** Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`. protocol/specs/src/archivist/layout.json, /files/conversationEvents/path. */
    public fun archivistLayoutFilesConversationEventsPath(shard: String, conversationId: String, eventFile: String): String = ".xyno/conversations/" + shard + "/" + conversationId + "/" + eventFile

    /** Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`. protocol/specs/src/archivist/layout.json, /files/message/path. */
    public fun archivistLayoutFilesMessagePath(shard: String, conversationId: String, resourceId: String): String = ".xyno/conversations/" + shard + "/" + conversationId + "/" + resourceId

    /** Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`. protocol/specs/src/archivist/layout.json, /files/givenText/path. */
    public fun archivistLayoutFilesGivenTextPath(contentChecksum: String): String = ".xyno/conversations/given/" + contentChecksum

    /** Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`. protocol/specs/src/archivist/layout.json, /files/anchoredText/path. */
    public fun archivistLayoutFilesAnchoredTextPath(shard: String, resourceId: String, contentChecksum: String): String = ".xyno/resources/" + shard + "/" + resourceId + "/" + contentChecksum + ".json"

    /** Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A resource's stream. The stream's name: what follows the knowledge base's DID and a `/` in a link to what it is of. protocol/specs/src/archivist/layout.json, /streams/resource/name. */
    public fun archivistLayoutStreamsResourceName(resourceId: String): String = "resources/" + resourceId

    /** Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A resource's stream. Its directory, from the root of the working tree. protocol/specs/src/archivist/layout.json, /streams/resource/directory. */
    public fun archivistLayoutStreamsResourceDirectory(shard: String, resourceId: String): String = ".xyno/resources/" + shard + "/" + resourceId

    /** Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A person's stream, or an agent's. The stream's name, as a resource's is. protocol/specs/src/archivist/layout.json, /streams/principal/name. */
    public fun archivistLayoutStreamsPrincipalName(principalDid: String): String = "principals/" + principalDid

    /** Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A person's stream, or an agent's. Its directory, from the root of the working tree. protocol/specs/src/archivist/layout.json, /streams/principal/directory. */
    public fun archivistLayoutStreamsPrincipalDirectory(shard: String, didHash: String): String = ".xyno/principals/" + shard + "/" + didHash

    /** Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A conversation's stream. Its directory also holds the files of the conversation's messages, each named by its resource's id, which is no event file's name. The stream's name, as a resource's is. protocol/specs/src/archivist/layout.json, /streams/conversation/name. */
    public fun archivistLayoutStreamsConversationName(conversationId: String): String = "conversations/" + conversationId

    /** Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A conversation's stream. Its directory also holds the files of the conversation's messages, each named by its resource's id, which is no event file's name. Its directory, from the root of the working tree. protocol/specs/src/archivist/layout.json, /streams/conversation/directory. */
    public fun archivistLayoutStreamsConversationDirectory(shard: String, conversationId: String): String = ".xyno/conversations/" + shard + "/" + conversationId

    /** The files of a stream. A file's name, `{number}` its number in `digits` decimal digits. protocol/specs/src/archivist/layout.json, /eventFile/name. */
    public fun archivistLayoutEventFileName(number: ULong): String = "events-" + number.toString().padStart(6, '0') + ".jsonl"

    /** The working tree commits no project file, so it declares no `site.domain` (step 3). protocol/specs/src/archivist/messages.json, /boot/0/refusal. */
    public fun archivistMessagesBootNoProjectFile(): String = "The knowledge base commits no .xyno/config.yaml, so declares no site.domain: it is the identity this knowledge base acts under, and the audience it accepts tokens for"

    /** The tree holds an event file, one named as `eventFile` in definitions/tables/archivist/layout.ml says, somewhere in the knowledge base's folder where no stream is (step 3): `{root}` is the document's `root`, and `{file}` the file's path from it, `/`-separated. Of several, any one is named. protocol/specs/src/archivist/messages.json, /boot/1/refusal. */
    public fun archivistMessagesBootMisplacedEvents(root: String, file: String): String = "The knowledge base at " + root + " holds events where no log is kept, in " + file + ". Nothing was changed. Move that log to its place, or delete it, and start again."

    /** The project file says `git.sync` is true, and git cannot be run in the root or says it is not inside a work tree (step 6): `{root}` is the document's `root`, and `{why}` git's or the system's reason, which varies. protocol/specs/src/archivist/messages.json, /boot/2/refusal. */
    public fun archivistMessagesBootNotACheckout(root: String, why: String): String = "The knowledge base's project file says git.sync is true, and " + root + " is not a git checkout (" + why + "). Make it one (git init), or set git.sync to false."

    /** The gateway does not answer its protected-resource metadata (step 5): `{gateway}` is the document's `gatewayUrl`, and `{reason}` why, which varies. protocol/specs/src/archivist/messages.json, /boot/3/refusal. */
    public fun archivistMessagesBootGatewaySilent(gateway: String, reason: String): String = "The gateway at " + gateway + " did not say which knowledge base it serves (/.well-known/oauth-protected-resource): " + reason

    /** The gateway serves another knowledge base than the tree (step 5): `{gateway}` is the document's `gatewayUrl`, `{served}` the `resource` its metadata names, `{root}` the document's `root`, `{tree}` the tree's audience (`https://<domain>`, each `:` written `/`), and `{did}` the tree's DID. protocol/specs/src/archivist/messages.json, /boot/4/refusal. */
    public fun archivistMessagesBootGatewayElsewhere(gateway: String, served: String, root: String, tree: String, did: String): String = "The gateway at " + gateway + " serves " + served + ", and the tree at " + root + " is " + tree + " (" + did + ")"

    /** A reply whose JSON is larger than a bus message may be: `{bytes}` is its size in bytes, and `{maxBodyBytes}` `POST /bus/emit`'s `x-xynolog-limits.maxBodyBytes` in the gateway's API. protocol/specs/src/archivist/messages.json, /unsent/0/message. */
    public fun archivistMessagesUnsentTooLarge(bytes: String, maxBodyBytes: String): String = "The answer could not be sent: it is " + bytes + " bytes, and a bus message may be " + maxBodyBytes

    /** Any other reply that cannot be sent, once the transport gives up, but a `mark:commit-ok`, which is logged and not answered (ARCHIVIST.md § Commands): `{why}` is why, which varies. protocol/specs/src/archivist/messages.json, /unsent/1/message. */
    public fun archivistMessagesUnsentNotSent(why: String): String = "The answer could not be sent: " + why

    /** A command that has one of `jobId` and `attempt` and not the other. protocol/specs/src/archivist/messages.json, /refusals/0/message. */
    public fun archivistMessagesRefusalsJobHalfCited(channel: String): String = channel + " refused: a write for a job names both `jobId` and `attempt`"

    /** A command citing a job that the log of the resource it is checked against holds no `job:assigned` of, and that did not make the resource: `{jobId}` is the cited job, and `{resourceId}` that resource. protocol/specs/src/archivist/messages.json, /refusals/1/message. */
    public fun archivistMessagesRefusalsUnassignedJob(channel: String, jobId: String, resourceId: String): String = channel + " refused: cites job " + jobId + ", but the log of " + resourceId + " holds no assignment of it, and the job did not make it"

    /** A command citing a job that its sender was not the last to take: `{jobId}` is the cited job, `{holder}` the `holder` of its last `job:assigned`, and `{writer}` the command's sender. protocol/specs/src/archivist/messages.json, /refusals/2/message. */
    public fun archivistMessagesRefusalsNotTheHolder(channel: String, jobId: String, holder: String, writer: String): String = channel + " refused: job " + jobId + "'s recorded holder is " + holder + ", not the writer " + writer

    /** A command citing an attempt of its sender's that is not the job's last, or is over: `{attempt}` is the attempt, and `{jobId}` the cited job. protocol/specs/src/archivist/messages.json, /refusals/3/message. */
    public fun archivistMessagesRefusalsAttemptNotOpen(channel: String, attempt: String, jobId: String): String = channel + " refused: attempt " + attempt + " of job " + jobId + " is not open"

    /** A command that writes what the cited job is not for (ARCHIVIST.md § What a job is for): `{jobId}` is the cited job, and `{resourceId}` the resource the command writes on, or, for `yield:create`, names in `generatedFrom`. protocol/specs/src/archivist/messages.json, /refusals/4/message. */
    public fun archivistMessagesRefusalsJobNotForThis(channel: String, jobId: String, resourceId: String): String = channel + " refused: job " + jobId + " does not ask for this of " + resourceId

    /** A command citing a job that has made its resource, and that would record another than the one there: `{jobId}` is the cited job, and `{resourceId}` the resource it made. protocol/specs/src/archivist/messages.json, /refusals/5/message. */
    public fun archivistMessagesRefusalsJobMadeAnother(channel: String, jobId: String, resourceId: String): String = channel + " refused: job " + jobId + " has made " + resourceId + ", from other fields or other content"

    /** An annotation whose target is not the resource the command names: `{source}` is the target's, and `{resourceId}` the command's. protocol/specs/src/archivist/messages.json, /refusals/6/message. */
    public fun archivistMessagesRefusalsAnnotationElsewhere(channel: String, source: String, resourceId: String): String = channel + " refused: an annotation is recorded on the resource it targets, " + source + ", and not on " + resourceId

    /** A `yield:create` that cites a job and names no `generatedFrom.resourceId`. protocol/specs/src/archivist/messages.json, /refusals/7/message. */
    public fun archivistMessagesRefusalsSourcelessCreate(): String = "yield:create refused: a create citing a job must name the source resource its job was assigned on (generatedFrom.resourceId)"

    /** An annotation that arrives with a member the knowledge base sets: `{member}` is the first it has of `creator`, `generator`, `wasAttributedTo`, `instrument`, in that order, and `{annotationId}` is its `id`. What it was made with is said beside it, in the command's own `instrument`. protocol/specs/src/archivist/messages.json, /refusals/8/message. */
    public fun archivistMessagesRefusalsAnnotationWithProvenance(channel: String, member: String, annotationId: String): String = channel + " refused: `" + member + "` on annotation " + annotationId + " is set by the knowledge base, never sent on an annotation"

    /** A target whose resource's content cannot be annotated: `{mediaType}` is its media type. protocol/specs/src/archivist/messages.json, /refusals/9/message. */
    public fun archivistMessagesRefusalsNotAnnotatable(mediaType: String): String = "\"" + mediaType + "\" cannot be annotated"

    /** New content at a place the resource's display is not at, or for a resource the record holds no display of: `{uri}` is the URI. protocol/specs/src/archivist/messages.json, /refusals/10/message. */
    public fun archivistMessagesRefusalsUpdateNotTheDisplay(uri: String): String = "The resource's display is not at this storage URI: " + uri

    /** A storage URI that does not begin `file://`: `{uri}` is the URI. protocol/specs/src/archivist/messages.json, /refusals/11/message. */
    public fun archivistMessagesRefusalsStorageUriScheme(uri: String): String = "Invalid storage URI (must start with file://): " + uri

    /** A storage URI that begins `file://` and either names the working tree's root or has a `..` part: `{uri}` is the URI. protocol/specs/src/archivist/messages.json, /refusals/12/message. */
    public fun archivistMessagesRefusalsStorageUriOutside(uri: String): String = "Invalid storage URI (must name a file inside the working tree): " + uri

    /** A storage URI that is neither `storage-uri-scheme`'s nor `storage-uri-outside`'s and has a part that begins `.`, what prints nothing passed over, and is not `.` alone: the event log, the project file and git's own files are in such places. `{uri}` is the URI. protocol/specs/src/archivist/messages.json, /refusals/13/message. */
    public fun archivistMessagesRefusalsStorageUriHidden(uri: String): String = "Invalid storage URI (must not name a hidden file or directory): " + uri

    /** A new resource at a place a resource holds, by whatever name of the place, though that resource be archived or its file be gone: `{uri}` is the URI the command names. protocol/specs/src/archivist/messages.json, /refusals/14/message. */
    public fun archivistMessagesRefusalsStorageUriTaken(uri: String): String = "Another resource is at this storage URI: " + uri

    /** Content registered whose file is not the checksum expected: `{uri}` is the URI, `{expected}` the first 8 characters of the checksum expected, and `{actual}` the first 8 of the file's. protocol/specs/src/archivist/messages.json, /refusals/15/message. */
    public fun archivistMessagesRefusalsChecksumMismatch(uri: String, expected: String, actual: String): String = "Checksum mismatch for " + uri + ": expected " + expected + "... but got " + actual + "...\nThe file on disk differs from the recorded checksum. Has it been modified since staging?"

    /** Types to add that are not in the vocabulary: `{types}` is each that is not, in the order the command names them, joined by `, `. protocol/specs/src/archivist/messages.json, /refusals/16/message. */
    public fun archivistMessagesRefusalsEntityTypeNotRegistered(types: String): String = "Entity type not registered: " + types

    /** A resource with no events; for `mark:create-request`, also one whose view holds no display, so names no media type to annotate; and for `yield:create`, one whose annotation `generatedFrom` names, which the new resource would be linked from. protocol/specs/src/archivist/messages.json, /refusals/17/message. */
    public fun archivistMessagesRefusalsResourceNotFound(): String = "Resource not found"

    /** An annotation asked for on a resource the Archivist holds no view of: `{resourceId}` is the resource's id. protocol/specs/src/archivist/messages.json, /refusals/18/message. */
    public fun archivistMessagesRefusalsAnnotatedResourceNotFound(resourceId: String): String = "Resource " + resourceId + " not found in view storage"

    /** An annotation the resource's view does not hold. protocol/specs/src/archivist/messages.json, /refusals/19/message. */
    public fun archivistMessagesRefusalsAnnotationNotFound(): String = "Annotation not found"

    /** A path outside the working tree. protocol/specs/src/archivist/messages.json, /refusals/20/message. */
    public fun archivistMessagesRefusalsPathEscapes(): String = "path escapes project root"

    /** A path of the working tree that is not there. protocol/specs/src/archivist/messages.json, /refusals/21/message. */
    public fun archivistMessagesRefusalsPathNotFound(): String = "path not found"

    /** A token asked for a resource with no view. protocol/specs/src/archivist/messages.json, /refusals/22/message. */
    public fun archivistMessagesRefusalsCloneSourceNotFound(): String = "Resource not found"

    /** A token asked for a resource whose content is not in the working tree. protocol/specs/src/archivist/messages.json, /refusals/23/message. */
    public fun archivistMessagesRefusalsCloneContentNotFound(): String = "Resource content not found"

    /** A token the Archivist did not issue, or has forgotten or spent. protocol/specs/src/archivist/messages.json, /refusals/24/message. */
    public fun archivistMessagesRefusalsInvalidToken(): String = "Invalid or expired token"

    /** A token issued more than fifteen minutes before. protocol/specs/src/archivist/messages.json, /refusals/25/message. */
    public fun archivistMessagesRefusalsTokenExpired(): String = "Token expired"

    /** A token whose resource is no longer held. protocol/specs/src/archivist/messages.json, /refusals/26/message. */
    public fun archivistMessagesRefusalsTokenSourceNotFound(): String = "Source resource not found"

    /** A conversation that has no turn: only a turn begins one. protocol/specs/src/archivist/messages.json, /refusals/27/message. */
    public fun archivistMessagesRefusalsConversationNotFound(): String = "Conversation not found"

    /** A run the conversation does not have: `{runId}` is the run. protocol/specs/src/archivist/messages.json, /refusals/28/message. */
    public fun archivistMessagesRefusalsRunNotFound(runId: String): String = "Run " + runId + " is not in the conversation"

    /** A turn to come after, to answer or to show from that the conversation does not have: `{turnId}` is the turn. A conversation that has no turn yet has none to come after. protocol/specs/src/archivist/messages.json, /refusals/29/message. */
    public fun archivistMessagesRefusalsTurnNotFound(turnId: String): String = "Turn " + turnId + " is not in the conversation"

    /** A turn whose message is a resource with no view, or with no display. protocol/specs/src/archivist/messages.json, /refusals/30/message. */
    public fun archivistMessagesRefusalsMessageNotFound(): String = "Resource not found"

    /** An id the conversation has for something else, or for what another principal sent: `{kind}` is `turn`, `run` or `call`, and `{id}` the id. For `conversation:return-tool` it is a call that has another result. For `conversation:call-tools` it is the first call, in the command's order, whose id its run has, where the command is not the very one recorded; or whose id the command has twice. protocol/specs/src/archivist/messages.json, /refusals/31/message. */
    public fun archivistMessagesRefusalsIdTaken(kind: String, id: String): String = "Another " + kind + " is recorded under this id: " + id

    /** A run that is over, by its turn or by its end, and whose ending is not this command: `{runId}` is the run. protocol/specs/src/archivist/messages.json, /refusals/32/message. */
    public fun archivistMessagesRefusalsRunOver(runId: String): String = "Run " + runId + " is over"

    /** A turn made by a run that does not come after the turn the run answers, next or further on: `{turnId}` is the turn the run answers, and `{runId}` the run. protocol/specs/src/archivist/messages.json, /refusals/33/message. */
    public fun archivistMessagesRefusalsAnswerElsewhere(turnId: String, runId: String): String = "The turn does not come after turn " + turnId + ", which run " + runId + " answers"

    /** A turn to show from that is not the turn the run answers, nor on the way back from it: `{turnId}` is the turn to show from, and `{answersTurnId}` the one the run answers. protocol/specs/src/archivist/messages.json, /refusals/34/message. */
    public fun archivistMessagesRefusalsShownElsewhere(turnId: String, answersTurnId: String): String = "Turn " + turnId + " is not on the way back from turn " + answersTurnId

    /** A text the model is given by a resource that is not there, or was made as neither instructions nor tool definitions: `{resourceId}` is the resource. protocol/specs/src/archivist/messages.json, /refusals/35/message. */
    public fun archivistMessagesRefusalsNotAGivenText(resourceId: String): String = "Resource " + resourceId + " holds no text given to a model"

    /** A result of a call the run did not make: `{callId}` is the call, and `{runId}` the run. protocol/specs/src/archivist/messages.json, /refusals/36/message. */
    public fun archivistMessagesRefusalsCallNotFound(runId: String, callId: String): String = "Run " + runId + " made no call " + callId

    /** New content for a resource made for a conversation: `{resourceId}` is the resource, and `{madeAs}` what it was made as. protocol/specs/src/archivist/messages.json, /refusals/37/message. */
    public fun archivistMessagesRefusalsContentFixed(resourceId: String, madeAs: String): String = "The content of resource " + resourceId + " does not change: it was made as " + madeAs

    /** A listing of the log's streams that failed. protocol/specs/src/archivist/messages.json, /http/0/error. */
    public fun archivistMessagesHttpStreamListingFailed(): String = "stream listing failed"

    /** A `fromSequence` that is not an integer of at least 1 in decimal digits, or an id that is not one. protocol/specs/src/archivist/messages.json, /http/1/error. */
    public fun archivistMessagesHttpResourceEventsBadRequest(): String = "resourceId path segment and integer fromSequence >= 1 are required"

    /** A read of the stream that failed. protocol/specs/src/archivist/messages.json, /http/2/error. */
    public fun archivistMessagesHttpResourceEventsReadFailed(): String = "event read failed"

    /** A `fromSequence` that is not an integer of at least 1 in decimal digits. protocol/specs/src/archivist/messages.json, /http/3/error. */
    public fun archivistMessagesHttpVocabularyEventsBadRequest(): String = "integer fromSequence >= 1 is required"

    /** A read of the stream that failed. protocol/specs/src/archivist/messages.json, /http/4/error. */
    public fun archivistMessagesHttpVocabularyEventsReadFailed(): String = "event read failed"

    /** A `fromSequence` that is not an integer of at least 1 in decimal digits, or an id that is not one. protocol/specs/src/archivist/messages.json, /http/5/error. */
    public fun archivistMessagesHttpPrincipalEventsBadRequest(): String = "principalDid path segment and integer fromSequence >= 1 are required"

    /** A read of the stream that failed. protocol/specs/src/archivist/messages.json, /http/6/error. */
    public fun archivistMessagesHttpPrincipalEventsReadFailed(): String = "event read failed"

    /** A `fromSequence` that is not an integer of at least 1 in decimal digits, or an id that is not one. protocol/specs/src/archivist/messages.json, /http/7/error. */
    public fun archivistMessagesHttpConversationEventsBadRequest(): String = "conversationId path segment and integer fromSequence >= 1 are required"

    /** A read of the stream that failed. protocol/specs/src/archivist/messages.json, /http/8/error. */
    public fun archivistMessagesHttpConversationEventsReadFailed(): String = "event read failed"

    /** A file missing from the working tree. protocol/specs/src/archivist/messages.json, /http/9/error. */
    public fun archivistMessagesHttpContentReadFailed(): String = "content read failed"

    /** No view of the resource: `{id}` is the path's id. protocol/specs/src/archivist/messages.json, /http/10/error. */
    public fun archivistMessagesHttpContentNoResource(id: String): String = "Resource not found: " + id

    /** A view with no display, or one with no storage URI, and a read whose `Accept` does not name `application/ld+json`: `{id}` is the path's id. protocol/specs/src/archivist/messages.json, /http/11/error. */
    public fun archivistMessagesHttpContentNoRepresentation(id: String): String = "Resource representation not found: no storageUri for " + id

    /** A `checksum` that none of the resource's representations has: `{id}` is the path's id, and `{checksum}` the checksum as it was asked. protocol/specs/src/archivist/messages.json, /http/12/error. */
    public fun archivistMessagesHttpContentNoChecksum(id: String, checksum: String): String = "Resource representation not found: " + id + " holds none with checksum " + checksum

    /** A read with no `checksum` whose `Accept` allows an anchored text and nothing the resource has, where the text of its display's type is derived and none has been read from its present bytes: `{id}` is the path's id. protocol/specs/src/archivist/messages.json, /http/13/error. */
    public fun archivistMessagesHttpContentTextNotYet(id: String): String = "Not acceptable: no anchored text of " + id + " has been read from its present content"

    /** Any other read with no `checksum` whose `Accept` allows nothing the resource has: `{id}` is the path's id. protocol/specs/src/archivist/messages.json, /http/14/error. */
    public fun archivistMessagesHttpContentNoSuchType(id: String): String = "Not acceptable: " + id + " holds no representation of a media type that Accept allows"

    /** A `Range` that is answered 416 by contract/TRANSPORT-HTTP.md § A range of a resource's bytes: `{length}` is how many bytes the representation holds. protocol/specs/src/archivist/messages.json, /http/15/error. */
    public fun archivistMessagesHttpContentRangeNotSatisfiable(length: String): String = "Range not satisfiable: the representation holds " + length + " bytes"

    /** No view of the resource, or an id that is not one. protocol/specs/src/archivist/messages.json, /http/16/error. */
    public fun archivistMessagesHttpAnnotationsNotFound(): String = "Resource not found"

    /** An upload without `Xynolog-Principal`. protocol/specs/src/archivist/messages.json, /http/17/error. */
    public fun archivistMessagesHttpUploadUnattributed(): String = "Xynolog-Principal is required: the record attributes every resource to someone"

    /** A body that is not `multipart/form-data`. protocol/specs/src/archivist/messages.json, /http/18/error. */
    public fun archivistMessagesHttpUploadNotMultipart(): String = "The body is not multipart/form-data"

    /** A `format`, the display's or a further file's, whose media type is not one Xynolog knows: `{type}` is the media type. protocol/specs/src/archivist/messages.json, /http/19/error. */
    public fun archivistMessagesHttpUploadUnsupportedMedia(type: String): String = "Unsupported media type: " + type

    /** An `Idempotency-Key` whose resource was recorded from other fields or other bytes of the display, a copy's key sent with no clone token, or a new resource's sent with one. protocol/specs/src/archivist/messages.json, /http/20/error. */
    public fun archivistMessagesHttpUploadKeyReused(): String = "This Idempotency-Key names a resource recorded from other fields or other bytes"

    /** An upload that names an annotation it was made for, on a resource with no events. protocol/specs/src/archivist/messages.json, /http/21/error. */
    public fun archivistMessagesHttpUploadSourceNotFound(): String = "Resource not found"

    /** An upload for a job in an attempt that its sender does not hold or that is over: `{refusal}` is the refusal's message, as `refusals` states it of `yield:create` for `unassigned-job`, `not-the-holder` or `attempt-not-open`. protocol/specs/src/archivist/messages.json, /http/22/error. */
    public fun archivistMessagesHttpUploadJobNotHeld(refusal: String): String = refusal

    /** An upload that cites a job by one of `jobId` and `attempt`, cites one and names no resource it was made from, or is not what the job is for: `{refusal}` is the refusal's message, as `refusals` states it of `yield:create` for `job-half-cited`, `sourceless-create` or `job-not-for-this`. protocol/specs/src/archivist/messages.json, /http/23/error. */
    public fun archivistMessagesHttpUploadJobNotForThis(refusal: String): String = refusal

    /** An upload for a job that has made its resource, from other fields or other bytes of the display: `{refusal}` is the refusal's message, as `refusals` states it of `yield:create` for `job-made-another`. protocol/specs/src/archivist/messages.json, /http/24/error. */
    public fun archivistMessagesHttpUploadJobMadeAnother(refusal: String): String = refusal

    /** Bytes that could not be stored, the display's or a further file's, or a record that could not be written or is refused, a further file's or a link's among them: `{refusal}` says why. For a file that could not be stored it has the file's `storageUri`, and for a refused copy it is as `refusals` states it for `yield:clone-create`. protocol/specs/src/archivist/messages.json, /http/25/error. */
    public fun archivistMessagesHttpUploadRefused(refusal: String): String = refusal

    /** A file added without `Xynolog-Principal`. protocol/specs/src/archivist/messages.json, /http/26/error. */
    public fun archivistMessagesHttpRepresentationUnattributed(): String = "Xynolog-Principal is required: the record attributes every resource to someone"

    /** A body that is not `multipart/form-data`. protocol/specs/src/archivist/messages.json, /http/27/error. */
    public fun archivistMessagesHttpRepresentationNotMultipart(): String = "The body is not multipart/form-data"

    /** A `format` whose media type is not one Xynolog knows: `{type}` is the media type. protocol/specs/src/archivist/messages.json, /http/28/error. */
    public fun archivistMessagesHttpRepresentationUnsupportedMedia(type: String): String = "Unsupported media type: " + type

    /** An anchored text whose bytes do not unpack, as definitions/tables/text/unpack_cases.ml says: `{why}` is why, which varies. protocol/specs/src/archivist/messages.json, /http/29/error. */
    public fun archivistMessagesHttpRepresentationNotAnAnchoredText(why: String): String = "The file is not an anchored text: " + why

    /** An anchored text whose upload has one of `jobId` and `attempt` and not the other. protocol/specs/src/archivist/messages.json, /http/30/error. */
    public fun archivistMessagesHttpRepresentationTextHalfCited(): String = "A text for a job names both `jobId` and `attempt`"

    /** An anchored text citing a job that the resource's log holds no `job:assigned` of, and that did not make the resource: `{jobId}` is the cited job, and `{resourceId}` the resource. protocol/specs/src/archivist/messages.json, /http/31/error. */
    public fun archivistMessagesHttpRepresentationTextUnassigned(resourceId: String, jobId: String): String = "The log of " + resourceId + " holds no assignment of job " + jobId + ", and the job did not make it"

    /** An anchored text citing a job that its sender was not the last to take: `{jobId}` is the cited job, `{holder}` the `holder` of its last `job:assigned`, and `{writer}` the upload's sender. protocol/specs/src/archivist/messages.json, /http/32/error. */
    public fun archivistMessagesHttpRepresentationTextNotTheHolder(jobId: String, holder: String, writer: String): String = "Job " + jobId + "'s recorded holder is " + holder + ", not " + writer

    /** An anchored text citing an attempt of its sender's that is not the job's last, or is over: `{attempt}` is the attempt, and `{jobId}` the cited job. protocol/specs/src/archivist/messages.json, /http/33/error. */
    public fun archivistMessagesHttpRepresentationTextAttemptNotOpen(attempt: String, jobId: String): String = "Attempt " + attempt + " of job " + jobId + " is not open"

    /** An anchored text citing a job that is not for the text of this resource (ARCHIVIST.md § What a job is for): `{jobId}` is the cited job, and `{resourceId}` the resource. protocol/specs/src/archivist/messages.json, /http/34/error. */
    public fun archivistMessagesHttpRepresentationTextOfAnotherJob(jobId: String, resourceId: String): String = "Job " + jobId + " does not ask for the text of " + resourceId

    /** An anchored text for a resource whose display has none: `{type}` is the display's media type, or `no display`. protocol/specs/src/archivist/messages.json, /http/35/error. */
    public fun archivistMessagesHttpRepresentationTextNotDerived(type: String): String = "This resource's text is not derived: " + type

    /** An anchored text whose `contentChecksum` is that of no content the resource's log has given its display. protocol/specs/src/archivist/messages.json, /http/36/error. */
    public fun archivistMessagesHttpRepresentationTextOfOtherContent(): String = "This text was read from content the resource never had"

    /** An anchored text whose `replaces` is not the checksum of the one its content has, or that has none where its content has one: `{checksum}` is the checksum of the one that content has, or `none`. protocol/specs/src/archivist/messages.json, /http/37/error. */
    public fun archivistMessagesHttpRepresentationTextReplaced(checksum: String): String = "This content has another anchored text: " + checksum

    /** No view of the resource, or an id that is not one. protocol/specs/src/archivist/messages.json, /http/38/error. */
    public fun archivistMessagesHttpRepresentationNoResource(): String = "Resource not found"

    /** Bytes that could not be stored, or a record that is refused: `{refusal}` says why, and has the `storageUri` of a file that could not be stored. protocol/specs/src/archivist/messages.json, /http/39/error. */
    public fun archivistMessagesHttpRepresentationRefused(refusal: String): String = refusal

    /** A message without `Xynolog-Principal`. protocol/specs/src/archivist/messages.json, /http/40/error. */
    public fun archivistMessagesHttpMessageUnattributed(): String = "Xynolog-Principal is required: the record attributes every resource to someone"

    /** An id of the path that is not one: `{name}` is the path's parameter, `conversationId` or `turnId`. protocol/specs/src/archivist/messages.json, /http/41/error. */
    public fun archivistMessagesHttpMessageNotAnId(name: String): String = name + " is not an id"

    /** A body that is not `multipart/form-data`. protocol/specs/src/archivist/messages.json, /http/42/error. */
    public fun archivistMessagesHttpMessageNotMultipart(): String = "The body is not multipart/form-data"

    /** A `format` whose media type is not one Xynolog knows: `{type}` is the media type. protocol/specs/src/archivist/messages.json, /http/43/error. */
    public fun archivistMessagesHttpMessageUnsupportedMedia(type: String): String = "Unsupported media type: " + type

    /** A turn the conversation cannot take: `{refusal}` is as `refusals` states it for `yield:add-turn`, where that is `turn-not-found`, `run-not-found`, `run-over` or `answer-elsewhere`. protocol/specs/src/archivist/messages.json, /http/44/error. */
    public fun archivistMessagesHttpMessageMisplaced(refusal: String): String = refusal

    /** A turn the conversation has, sent by another principal, with other fields or with other bytes: `{turnId}` is the turn. What was sent with the same two ids and recorded without its turn is held to the same. protocol/specs/src/archivist/messages.json, /http/45/error. */
    public fun archivistMessagesHttpMessageAnother(turnId: String): String = "Another turn is recorded under this id: " + turnId

    /** Bytes that could not be stored, or a record that is refused: `{refusal}` says why. protocol/specs/src/archivist/messages.json, /http/46/error. */
    public fun archivistMessagesHttpMessageRefused(refusal: String): String = refusal

    /** A text without `Xynolog-Principal`. protocol/specs/src/archivist/messages.json, /http/47/error. */
    public fun archivistMessagesHttpGivenUnattributed(): String = "Xynolog-Principal is required: the record attributes every resource to someone"

    /** A body that is not `multipart/form-data`. protocol/specs/src/archivist/messages.json, /http/48/error. */
    public fun archivistMessagesHttpGivenNotMultipart(): String = "The body is not multipart/form-data"

    /** A text that is empty or not UTF-8. protocol/specs/src/archivist/messages.json, /http/49/error. */
    public fun archivistMessagesHttpGivenNoText(): String = "The text is empty, or is not UTF-8"

    /** Tool definitions that are not JSON. protocol/specs/src/archivist/messages.json, /http/50/error. */
    public fun archivistMessagesHttpGivenNotJson(): String = "The tool definitions are not JSON"

    /** A text the record holds as the other kind: `{madeAs}` is what it was made as. protocol/specs/src/archivist/messages.json, /http/51/error. */
    public fun archivistMessagesHttpGivenMadeOtherwise(madeAs: String): String = "This text is recorded as another kind: " + madeAs

    /** A text that could not be stored, or a record that is refused: `{refusal}` says why. protocol/specs/src/archivist/messages.json, /http/52/error. */
    public fun archivistMessagesHttpGivenRefused(refusal: String): String = refusal

    /** A conversation that has no turn, or an id that is not one. protocol/specs/src/archivist/messages.json, /http/53/error. */
    public fun archivistMessagesHttpConversationReadNotFound(): String = "Conversation not found"

    /** A conversation that has no turn, or an id that is not one. protocol/specs/src/archivist/messages.json, /http/54/error. */
    public fun archivistMessagesHttpRunReadNoConversation(): String = "Conversation not found"

    /** A run the conversation does not have, or an id that is not one. protocol/specs/src/archivist/messages.json, /http/55/error. */
    public fun archivistMessagesHttpRunReadNotFound(): String = "Run not found"

    /** The display, or a further, file whose `format` is the media type of an anchored text, and which is not added as one: `{type}` is the media type. protocol/specs/src/archivist/messages.json, /http/56/error. */
    public fun archivistMessagesHttpUploadAnchoredTextType(type: String): String = "This media type is an anchored text's: " + type

    /** The display's, or a `representation` part's, `storageUri` that names no place an upload may: `{refusal}` is the refusal's message, as `refusals` states it for `storage-uri-scheme`, `storage-uri-outside` or `storage-uri-hidden`. protocol/specs/src/archivist/messages.json, /http/57/error. */
    public fun archivistMessagesHttpUploadPlaceInvalid(refusal: String): String = refusal

    /** The display's, or a `representation` part's, `storageUri` where another file is, by whatever name of the place: the storage-uri index has an entry for it, or the working tree has something there that is neither a file of these bytes nor an empty one, or a file or a link to nothing where one of its directories would be. Another file of the same upload that is to be there, inside it or around it, is such a file too. `{uri}` is the URI. protocol/specs/src/archivist/messages.json, /http/58/error. */
    public fun archivistMessagesHttpUploadPlaceTaken(uri: String): String = "Another file is at this storage URI: " + uri

    /** The display's, or a `representation` part's, `storageUri` where an empty file is that no resource holds, and the bytes sent are not empty. `{uri}` is the URI. protocol/specs/src/archivist/messages.json, /http/59/error. */
    public fun archivistMessagesHttpUploadPlaceEmpty(uri: String): String = "An empty file is at this storage URI: " + uri

    /** A file whose `format` is the media type of an anchored text, and which is not added as one: `{type}` is the media type. protocol/specs/src/archivist/messages.json, /http/60/error. */
    public fun archivistMessagesHttpRepresentationAnchoredTextType(type: String): String = "This media type is an anchored text's: " + type

    /** A message's file whose `format` is the media type of an anchored text, and which is not added as one: `{type}` is the media type. protocol/specs/src/archivist/messages.json, /http/61/error. */
    public fun archivistMessagesHttpMessageAnchoredTextType(type: String): String = "This media type is an anchored text's: " + type

    /** A `storageUri` that names no place an upload may: `{refusal}` is the refusal's message, as `refusals` states it for `storage-uri-scheme`, `storage-uri-outside` or `storage-uri-hidden`. protocol/specs/src/archivist/messages.json, /http/62/error. */
    public fun archivistMessagesHttpRepresentationPlaceInvalid(refusal: String): String = refusal

    /** A `storageUri` where another file is, by whatever name of the place: the storage-uri index has an entry for it, or the working tree has something there that is neither a file of these bytes nor an empty one, or a file or a link to nothing where one of its directories would be. `{uri}` is the URI. protocol/specs/src/archivist/messages.json, /http/63/error. */
    public fun archivistMessagesHttpRepresentationPlaceTaken(uri: String): String = "Another file is at this storage URI: " + uri

    /** A `storageUri` where an empty file is that no resource holds, and the bytes sent are not empty. `{uri}` is the URI. protocol/specs/src/archivist/messages.json, /http/64/error. */
    public fun archivistMessagesHttpRepresentationPlaceEmpty(uri: String): String = "An empty file is at this storage URI: " + uri

    /** A line of the log that is not an event, found when the views are rebuilt: `{path}` is its event file's path, and `{line}` its line number, counted from 1. protocol/specs/src/archivist/messages.json, /logged/0/fields/what. */
    public fun archivistMessagesLoggedNotAnEventFieldsWhat(path: String, line: String): String = path + " line " + line + " is not an event"

    /** The first directory in the life of the process that the storage under it cannot flush, as the system says with `EINVAL`: `{directory}` is its path. The Archivist flushes the root when it starts, so each start on such storage logs this. protocol/specs/src/archivist/messages.json, /logged/1/fields/directory. */
    public fun archivistMessagesLoggedDirectoryNotFlushedFieldsDirectory(directory: String): String = directory

    /** A request with no `_userId`, refused before anything else is looked at: each of these says who asks. The gateway stamps `_userId` on every frame it accepts, so only a frame that reached the bus around it is refused so. `{operation}` is the request's channel. protocol/specs/src/dispatcher/messages.json, /refusals/0/message. */
    public fun dispatcherMessagesRefusalsWithoutUser(operation: String): String = operation + " missing _userId (gateway injection)"

    /** A `mark` linking job, or a `yield` job, naming entity types that are not registered (checks 2 and 5): `{types}` is each that is not, in the order the job names them, joined by `, `. protocol/specs/src/dispatcher/messages.json, /refusals/1/message. */
    public fun dispatcherMessagesRefusalsEntityTypeNotRegistered(types: String): String = "Entity type not registered: " + types

    /** A `mark` tagging job whose `schemaId` names no registered tag schema (check 3): `{schemaId}` is the `schemaId`. protocol/specs/src/dispatcher/messages.json, /refusals/2/message. */
    public fun dispatcherMessagesRefusalsTagSchemaNotRegistered(schemaId: String): String = "Tag schema not registered: " + schemaId

    /** A `yield` job that yields a resource, given parameters GenerationJobParams does not name (check 4): `{params}` is each, in the order the job gives them, joined by `, `. protocol/specs/src/dispatcher/messages.json, /refusals/3/message. */
    public fun dispatcherMessagesRefusalsYieldParameter(params: String): String = "a yield job takes no parameter " + params

    /** A job that no message could carry to its holder, with its `context` and with all it can gain by its end (check 6). And a `job:settle` that says a job is completed, with a result that the job has no room for. protocol/specs/src/dispatcher/messages.json, /refusals/4/message. */
    public fun dispatcherMessagesRefusalsJobTooLarge(): String = "The job is too large to be told of"

    /** A `job:claim` for a worker that takes none of the jobs that wait: a decline, not an error. protocol/specs/src/dispatcher/messages.json, /refusals/5/message. */
    public fun dispatcherMessagesRefusalsNonePending(): String = "No pending job matches the claim"

    /** A `job:claim` for a worker that its account has not registered, or no longer. protocol/specs/src/dispatcher/messages.json, /refusals/6/message. */
    public fun dispatcherMessagesRefusalsNotRegistered(): String = "The worker is not registered"

    /** A request naming a job the queue holds no record of, never created or let go of, or one it keeps no longer and has yet to delete. protocol/specs/src/dispatcher/messages.json, /refusals/7/message. */
    public fun dispatcherMessagesRefusalsJobNotFound(): String = "Job not found"

    /** A `job:settle` that says a job is completed, with the result of another kind of job than it is. protocol/specs/src/dispatcher/messages.json, /refusals/8/message. */
    public fun dispatcherMessagesRefusalsResultOfAnother(): String = "The result is another kind of job's"

    /** The Archivist did not answer in time, or the queue's own store did not: `{who}` is `Archivist` or `queue's store`. Where the Archivist answers that it cannot write, the refusal has this code and the Archivist's words. protocol/specs/src/dispatcher/messages.json, /refusals/9/message. */
    public fun dispatcherMessagesRefusalsNoAnswerInTime(who: String): String = "The " + who + " did not answer in time"

    /** A page of a `job:list-requested` that could not be sent, once the transport gives up: `{why}` is why. protocol/specs/src/dispatcher/messages.json, /refusals/10/message. */
    public fun dispatcherMessagesRefusalsListNotSent(why: String): String = "The page could not be sent: " + why

    /** Its claims beside `iat` and `exp`, each filled as the table says. protocol/specs/src/gateway/media-token.json, /claims/iss. */
    public fun gatewayMediaTokenClaimsIss(domain: String): String = domain

    /** Its claims beside `iat` and `exp`, each filled as the table says. protocol/specs/src/gateway/media-token.json, /claims/sub. */
    public fun gatewayMediaTokenClaimsSub(resourceId: String): String = resourceId

    /** Its claims beside `iat` and `exp`, each filled as the table says. protocol/specs/src/gateway/media-token.json, /claims/checksum. */
    public fun gatewayMediaTokenClaimsChecksum(checksum: String): String = checksum

    /** A protected operation, asked with no credential: no `Authorization` header, a scheme that is not `Bearer`, a `Bearer` with no token, or a media token anywhere it is not accepted. protocol/specs/src/gateway/messages.json, /messages/0/error. */
    public fun gatewayMessagesMessagesNoCredential(): String = "Unauthorized"

    /** A bearer token the gateway does not accept. protocol/specs/src/gateway/messages.json, /messages/1/error. */
    public fun gatewayMessagesMessagesRefusedToken(): String = "Invalid token"

    /** A media token `GET /api/resources/{id}` does not accept: expired, of another knowledge base, of another resource, of another file than the read names or on a read that names none, or not one. protocol/specs/src/gateway/messages.json, /messages/2/error. */
    public fun gatewayMessagesMessagesRefusedMediaToken(): String = "Invalid media token"

    /** Any of the 401s above, once the refusals its holder has had have used their allowance. protocol/specs/src/gateway/messages.json, /messages/3/error. */
    public fun gatewayMessagesMessagesRefusalRate(): String = "The credential was refused, and its holder's refused requests have used their allowance"

    /** An operation whose body is JSON, given one that is not. protocol/specs/src/gateway/messages.json, /messages/4/error. */
    public fun gatewayMessagesMessagesNotJson(): String = "The body is not JSON"

    /** An operation that requires an `Idempotency-Key`, asked without one. protocol/specs/src/gateway/messages.json, /messages/5/error. */
    public fun gatewayMessagesMessagesNoIdempotencyKey(): String = "The request carries no Idempotency-Key"

    /** An `Idempotency-Key` with a character that is not visible ASCII. protocol/specs/src/gateway/messages.json, /messages/6/error. */
    public fun gatewayMessagesMessagesIdempotencyKeyNotText(): String = "The Idempotency-Key is not text: only visible ASCII characters"

    /** An `Idempotency-Key` shorter or longer than its parameter allows: `{minLength}` and `{maxLength}` are its schema's. protocol/specs/src/gateway/messages.json, /messages/7/error. */
    public fun gatewayMessagesMessagesIdempotencyKeyLength(minLength: String, maxLength: String): String = "The Idempotency-Key must be " + minLength + " to " + maxLength + " characters"

    /** An upload to a conversation or a turn whose id in the path is not one: `{name}` is the path's parameter, `conversationId` or `turnId`. The Archivist is not asked. protocol/specs/src/gateway/messages.json, /messages/8/error. */
    public fun gatewayMessagesMessagesNotAnId(name: String): String = name + " is not an id"

    /** An emit on a channel the bus registry does not register: `{channel}` is the one it named. protocol/specs/src/gateway/messages.json, /messages/9/error. */
    public fun gatewayMessagesMessagesUnknownChannel(channel: String): String = "Unknown channel: " + channel

    /** An emit on a channel no principal may emit through the gateway: one that never leaves a process, or one the gateway publishes itself (the bus registry's `mayEmit`). `{channel}` is the one it named. protocol/specs/src/gateway/messages.json, /messages/10/error. */
    public fun gatewayMessagesMessagesNotEmitted(channel: String): String = channel + " is not emitted through the gateway"

    /** An emit on a channel only a principal holding a role may emit, by one whose token does not carry it (the bus registry's `mayEmit`): `{channel}` is the channel, and `{role}` the role. protocol/specs/src/gateway/messages.json, /messages/11/error. */
    public fun gatewayMessagesMessagesEmitForbidden(role: String, channel: String): String = "Only a principal holding " + role + " may emit " + channel

    /** An emit whose payload its channel's schema refuses: `{channel}` is the channel, and `{problems}` each refusal, as `<the JSON Pointer of what is refused, or root>: <the refusal>`, joined by `; `. A member that is missing, or that its object may not have, is refused of the object, and the refusal names the member. Where a schema is one of several, the refusals are those of the one the value says it is. An object says it by the member the schema's `discriminator` names; where that member is missing, or says none of them, that is the one refusal. Any other value says it by what it is and holds: one of the several is ruled out by the value's JSON type, by a member of the value that it has not and another has, and by what a member holds, where it refuses that and another takes it. Where none is left, or more than one, the one refusal is that the value is none of them. protocol/specs/src/gateway/messages.json, /messages/12/error. */
    public fun gatewayMessagesMessagesInvalidPayload(channel: String, problems: String): String = "Invalid payload for " + channel + ": " + problems

    /** An emit that carries a `correlationId` and no `clientId`: `{channel}` is its channel. protocol/specs/src/gateway/messages.json, /messages/13/error. */
    public fun gatewayMessagesMessagesCorrelationWithoutClient(channel: String): String = "clientId is required to emit " + channel + " with a correlationId"

    /** A subscription with no global channel and no scoped entry. protocol/specs/src/gateway/messages.json, /messages/14/error. */
    public fun gatewayMessagesMessagesNoSubscription(): String = "At least one global channel or scoped entry is required"

    /** A subscription whose `scoped` names one scope twice: `{scope}` is that scope. protocol/specs/src/gateway/messages.json, /messages/15/error. */
    public fun gatewayMessagesMessagesDuplicateScope(scope: String): String = "duplicate scope \"" + scope + "\" in matrix"

    /** A path the gateway does not serve, or a method a path it serves does not take. protocol/specs/src/gateway/messages.json, /messages/16/error. */
    public fun gatewayMessagesMessagesNotFound(): String = "Not found"

    /** A resource the knowledge base does not hold: an `{id}` that is no ResourceId, one the Archivist holds no view of, or one whose bytes the Archivist answers it does not hold the resource of. protocol/specs/src/gateway/messages.json, /messages/17/error. */
    public fun gatewayMessagesMessagesResourceNotFound(): String = "Resource not found"

    /** A conversation the knowledge base does not hold: a `{conversationId}` that is no ConversationId, or one the Archivist answers it does not hold. protocol/specs/src/gateway/messages.json, /messages/18/error. */
    public fun gatewayMessagesMessagesConversationNotFound(): String = "Conversation not found"

    /** A run a conversation the knowledge base holds does not have: a `{runId}` that is no RunId, or one the Archivist answers the conversation does not have. protocol/specs/src/gateway/messages.json, /messages/19/error. */
    public fun gatewayMessagesMessagesRunNotFound(): String = "Run not found"

    /** A resource the knowledge base holds, whose bytes the Archivist answers it does not hold, or which has no representation with the `checksum` asked for. protocol/specs/src/gateway/messages.json, /messages/20/error. */
    public fun gatewayMessagesMessagesRepresentationNotFound(): String = "Resource representation not found"

    /** An emit whose `correlationId` another client has claimed: `{correlationId}` is it. protocol/specs/src/gateway/messages.json, /messages/21/error. */
    public fun gatewayMessagesMessagesCorrelationClaimed(correlationId: String): String = "correlationId " + correlationId + " is already claimed"

    /** A body larger than its operation's `maxBodyBytes`, which `{maxBodyBytes}` is. protocol/specs/src/gateway/messages.json, /messages/22/error. */
    public fun gatewayMessagesMessagesTooLarge(maxBodyBytes: String): String = "The body is larger than " + maxBodyBytes + " bytes, this operation's maxBodyBytes"

    /** An emit sent again under its `Idempotency-Key` with another body. protocol/specs/src/gateway/messages.json, /messages/23/error. */
    public fun gatewayMessagesMessagesIdempotencyKeyReused(): String = "This Idempotency-Key was first sent with another body"

    /** An emit past its principal's emit-rate bucket. protocol/specs/src/gateway/messages.json, /messages/24/error. */
    public fun gatewayMessagesMessagesEmitRate(): String = "This principal's emits have used its bucket"

    /** A request on the bus past its client's unanswered requests: `{max}` is the most it may hold. protocol/specs/src/gateway/messages.json, /messages/25/error. */
    public fun gatewayMessagesMessagesUnansweredRequests(max: String): String = "client has " + max + " unanswered requests; retry when one settles"

    /** A subscription past the streams its principal may hold. protocol/specs/src/gateway/messages.json, /messages/26/error. */
    public fun gatewayMessagesMessagesStreams(): String = "This principal holds as many streams as it may"

    /** A fault of the gateway's own; its log says what. protocol/specs/src/gateway/messages.json, /messages/27/error. */
    public fun gatewayMessagesMessagesInternal(): String = "Internal server error"

    /** A read or an upload the Archivist did not answer as its API states: it could not be reached, it did not answer in time, it refused the gateway, or it answered what its API does not; or the gateway could not get its own service token to ask it with. protocol/specs/src/gateway/messages.json, /messages/28/error. */
    public fun gatewayMessagesMessagesContentStoreUnavailable(): String = "Content store unavailable"

    /** An emit, or anything that reads or writes a table the replicas share, while the signal plane's broker is not connected. protocol/specs/src/gateway/messages.json, /messages/29/error. */
    public fun gatewayMessagesMessagesPlaneUnavailable(): String = "The signal plane is unavailable: its broker is not connected"

    /** A subscription past the queued bytes the gateway can hold. protocol/specs/src/gateway/messages.json, /messages/30/error. */
    public fun gatewayMessagesMessagesCapacity(): String = "The gateway holds as many queued bytes as it can"

    /** A request on the bus that no subscriber answers: `{channel}` is the request's channel. Its payload carries no stamp. protocol/specs/src/gateway/messages.json, /failures/0/message. */
    public fun gatewayMessagesFailuresPeerUnavailable(channel: String): String = "No subscriber for " + channel + ": the service that answers it is not connected"

    /** The `WWW-Authenticate` of a 401. For a request that presents no credential. The challenge. `{origin}` is the origin the Unauthorized response names: `http://` and the request's `Host`, or, for a request that names none, the gateway's `publicUrl`. protocol/specs/src/gateway/messages.json, /challenges/noCredential. */
    public fun gatewayMessagesChallengesNoCredential(origin: String): String = "Bearer resource_metadata=\"" + origin + "/.well-known/oauth-protected-resource\""

    /** The `WWW-Authenticate` of a 401. For a request whose credential, a bearer token or a media token, is refused. The challenge. `{origin}` is the origin the Unauthorized response names: `http://` and the request's `Host`, or, for a request that names none, the gateway's `publicUrl`. protocol/specs/src/gateway/messages.json, /challenges/refused. */
    public fun gatewayMessagesChallengesRefused(origin: String): String = "Bearer error=\"invalid_token\", resource_metadata=\"" + origin + "/.well-known/oauth-protected-resource\""

    /** A graph whose `type` is `memory`. protocol/specs/src/librarian/messages.json, /boot/4/refusal. */
    public fun librarianMessagesBootGraphInMemory(): String = "graph.type is memory: a graph held in the librarian's own memory is not the graph the Weaver writes"

    /** A vector index whose `type` is `memory`. protocol/specs/src/librarian/messages.json, /boot/5/refusal. */
    public fun librarianMessagesBootVectorsInMemory(): String = "vectors.type is memory: an index held in the librarian's own memory is not the index the Smelter writes"

    /** A `gather.settleTimeoutMs` that, with the milliseconds a gather can wait for the graph (LIBRARIAN.md § The knowledge graph), is not less than `heldJobStallMs` of definitions/tables/client/timing.ml: `{heldJobStallMs}` is that, `{graphWaitMs}` the wait for the graph, and `{bound}` the first less the second, each in decimal digits. protocol/specs/src/librarian/messages.json, /boot/6/refusal. */
    public fun librarianMessagesBootSettleTooLong(bound: String, graphWaitMs: String, heldJobStallMs: String): String = "gather.settleTimeoutMs must be less than " + bound + ": with the " + graphWaitMs + " milliseconds a gather can wait for the graph, it is to end before a held job is called stalled (heldJobStallMs, " + heldJobStallMs + ")"

    /** `XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is unset or empty: `{variable}` is the first of the two that is, in that order. protocol/specs/src/librarian/messages.json, /boot/7/refusal. */
    public fun librarianMessagesBootServiceAccountUnset(variable: String): String = variable + " is not set in the librarian's environment: a librarian signs in as a service account"

    /** A member of the document names a variable that is unset or empty: `{member}` is that member, `graph.passwordEnv`, `embedding.apiKeyEnv`, `vectors.tokenEnv`, `matcher.apiKeyEnv` or `gatherer.apiKeyEnv`. protocol/specs/src/librarian/messages.json, /boot/8/refusal. */
    public fun librarianMessagesBootSecretUnset(member: String): String = member + " names a variable that is not set in the librarian's environment"

    /** An actor whose provider always takes a key (definitions/tables/inference/provider_keys.ml) names no variable for one by its `apiKeyEnv`: `{actor}` is the actor, `matcher` or `gatherer`, `{provider}` its provider, and `{refused}` definitions/tables/worker/messages.ml's `factory` row `key-required`. protocol/specs/src/librarian/messages.json, /boot/9/refusal. */
    public fun librarianMessagesBootApiKeyUnnamed(actor: String, provider: String, refused: String): String = actor + ".apiKeyEnv is not stated, and " + actor + ".engine.provider is " + provider + ": " + refused

    /** An actor whose client is made with what the model catalogue says of its model, where the file `modelCatalogue` names cannot be read, states nothing of the model, or names a least reasoning effort the provider has no level for: `{catalogue}` is `modelCatalogue`, `{actor}` the actor, `matcher` or `gatherer`, and `{refused}` definitions/tables/worker/messages.ml's `factory` row `catalogue-unreadable`, `catalogue-lacks-model` or `effort-unsendable`. protocol/specs/src/librarian/messages.json, /boot/10/refusal. */
    public fun librarianMessagesBootCatalogueRefused(catalogue: String, actor: String, refused: String): String = "modelCatalogue names " + catalogue + ", which does not serve the " + actor + ": " + refused

    /** An actor of a provider the implementation makes no client of, or can make none of: `{actor}` is the actor, `matcher` or `gatherer`, `{provider}` its provider, and `{refused}` definitions/tables/worker/messages.ml's `factory` row `not-made` or `unready`. protocol/specs/src/librarian/messages.json, /boot/11/refusal. */
    public fun librarianMessagesBootProviderUnmade(actor: String, provider: String, refused: String): String = actor + ".engine.provider is " + provider + ": " + refused

    /** An actor whose model's provider says that it does not hold a reply to a schema, or does not say that it does (LIBRARIAN.md § Boot): `{actor}` is the actor, `matcher` or `gatherer`, `{model}` its model, and `{refused}` definitions/tables/worker/messages.ml's `errors` row `no-structured-outputs` or `catalogue-no-structured-outputs`. protocol/specs/src/librarian/messages.json, /boot/12/refusal. */
    public fun librarianMessagesBootSchemaUnheld(actor: String, model: String, refused: String): String = actor + ".engine.model is " + model + ": " + refused

    /** A request that arrives while as many of its channel wait as definitions/tables/librarian/places.ml lets wait: `{channel}` is the channel, and `{waiting}` how many wait, in decimal digits. protocol/specs/src/librarian/messages.json, /failures/0/message. */
    public fun librarianMessagesFailuresBusy(waiting: String, channel: String): String = "The librarian is busy: " + waiting + " requests on " + channel + " already wait to be answered. Ask again later"

    /** An actor whose model's provider did not say, within `inferenceSchemaTimeoutMs` of definitions/tables/client/timing.ml, whether the model holds a reply to a schema, or failed to (LIBRARIAN.md § Boot): `{actor}` is the actor, `matcher` or `gatherer`, and `{model}` its model. `error` says why. protocol/specs/src/librarian/messages.json, /logged/0/fields/actor. */
    public fun librarianMessagesLoggedSchemaUnansweredFieldsActor(actor: String): String = actor

    /** An actor whose model's provider did not say, within `inferenceSchemaTimeoutMs` of definitions/tables/client/timing.ml, whether the model holds a reply to a schema, or failed to (LIBRARIAN.md § Boot): `{actor}` is the actor, `matcher` or `gatherer`, and `{model}` its model. `error` says why. protocol/specs/src/librarian/messages.json, /logged/0/fields/model. */
    public fun librarianMessagesLoggedSchemaUnansweredFieldsModel(model: String): String = model

    /** A request whose payload is not its channel's (LIBRARIAN.md § What it answers), answered or not: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml. protocol/specs/src/librarian/messages.json, /logged/1/fields/channel. */
    public fun librarianMessagesLoggedRequestMalformedFieldsChannel(channel: String): String = channel

    /** A request whose payload is not its channel's (LIBRARIAN.md § What it answers), answered or not: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml. protocol/specs/src/librarian/messages.json, /logged/1/fields/fault. */
    public fun librarianMessagesLoggedRequestMalformedFieldsFault(fault: String): String = fault

    /** A signal it follows (definitions/tables/librarian/followed.ml) whose payload is not its channel's: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml. protocol/specs/src/librarian/messages.json, /logged/2/fields/channel. */
    public fun librarianMessagesLoggedSignalMalformedFieldsChannel(channel: String): String = channel

    /** A signal it follows (definitions/tables/librarian/followed.ml) whose payload is not its channel's: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml. protocol/specs/src/librarian/messages.json, /logged/2/fields/fault. */
    public fun librarianMessagesLoggedSignalMalformedFieldsFault(fault: String): String = fault

    /** A view that only adds to an answer and cannot be read (LIBRARIAN.md § What a failed read does): `{resourceId}` is the resource it is the view of. `error` says why. protocol/specs/src/librarian/messages.json, /logged/3/fields/resourceId. */
    public fun librarianMessagesLoggedViewUnreadFieldsResourceId(resourceId: String): String = resourceId

    /** A resource of a lexical page whose bytes, which are its text, cannot be read or decoded (LIBRARIAN.md § Text search): `{resourceId}` is the resource. `error` says why. protocol/specs/src/librarian/messages.json, /logged/5/fields/resourceId. */
    public fun librarianMessagesLoggedPreviewUnreadFieldsResourceId(resourceId: String): String = resourceId

    /** A reply that cannot be sent, once the transport gives up (LIBRARIAN.md § Order): `{channel}` is the channel of the request. `correlationId` is the request's, and `error` says why. protocol/specs/src/librarian/messages.json, /logged/6/fields/channel. */
    public fun librarianMessagesLoggedReplyUnsentFieldsChannel(channel: String): String = channel

    /** The failure that tells whoever asked of a `reply-unsent`, where it cannot be sent either: `{channel}` is the channel of the request. `correlationId` is the request's, and `error` says why. protocol/specs/src/librarian/messages.json, /logged/7/fields/channel. */
    public fun librarianMessagesLoggedFailureUnsentFieldsChannel(channel: String): String = channel

    /** A reference search (LIBRARIAN.md § Reference search) that had neighbours the graph does not hold, or could not read, and the views do, so that each is described from its view: `{count}` is how many, in decimal digits. protocol/specs/src/librarian/messages.json, /logged/10/fields/count. */
    public fun librarianMessagesLoggedNeighboursFromViewsFieldsCount(count: String): String = count

    /** A reference search (LIBRARIAN.md § Reference search) that had resources the vector index answered the graph does not hold, or could not read, and the views do, so that each is described from its view: `{count}` is how many, in decimal digits. protocol/specs/src/librarian/messages.json, /logged/11/fields/count. */
    public fun librarianMessagesLoggedVectorHitsFromViewsFieldsCount(count: String): String = count

    /** A text search answered by meaning (LIBRARIAN.md § Text search) that had resources on its page the graph does not hold, or could not read, and the views do, so that each is described from its view: `{count}` is how many, in decimal digits. protocol/specs/src/librarian/messages.json, /logged/12/fields/count. */
    public fun librarianMessagesLoggedTextHitsFromViewsFieldsCount(count: String): String = count

    /** A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of those are kept and are not, each in decimal digits. `topScore` and `bottomScore` are the highest and the lowest score of those resources, each null where there are none, and `floor` the semantic floor: three numbers. protocol/specs/src/librarian/messages.json, /logged/13/fields/chunkHits. */
    public fun librarianMessagesLoggedTextScoresFieldsChunkHits(chunkHits: String): String = chunkHits

    /** A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of those are kept and are not, each in decimal digits. `topScore` and `bottomScore` are the highest and the lowest score of those resources, each null where there are none, and `floor` the semantic floor: three numbers. protocol/specs/src/librarian/messages.json, /logged/13/fields/resources. */
    public fun librarianMessagesLoggedTextScoresFieldsResources(resources: String): String = resources

    /** A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of those are kept and are not, each in decimal digits. `topScore` and `bottomScore` are the highest and the lowest score of those resources, each null where there are none, and `floor` the semantic floor: three numbers. protocol/specs/src/librarian/messages.json, /logged/13/fields/aboveFloor. */
    public fun librarianMessagesLoggedTextScoresFieldsAboveFloor(aboveFloor: String): String = aboveFloor

    /** A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of those are kept and are not, each in decimal digits. `topScore` and `bottomScore` are the highest and the lowest score of those resources, each null where there are none, and `floor` the semantic floor: three numbers. protocol/specs/src/librarian/messages.json, /logged/13/fields/belowFloor. */
    public fun librarianMessagesLoggedTextScoresFieldsBelowFloor(belowFloor: String): String = belowFloor

    /** A gather of a resource the views hold, and the graph did not come to hold within the wait for it (LIBRARIAN.md § The two waits): `{resourceId}` is the resource, and `{lastSequence}` the sequence number its view states, in decimal digits. protocol/specs/src/librarian/messages.json, /logged/15/fields/resourceId. */
    public fun librarianMessagesLoggedGraphBehindFieldsResourceId(resourceId: String): String = resourceId

    /** A gather of a resource the views hold, and the graph did not come to hold within the wait for it (LIBRARIAN.md § The two waits): `{resourceId}` is the resource, and `{lastSequence}` the sequence number its view states, in decimal digits. protocol/specs/src/librarian/messages.json, /logged/15/fields/lastSequence. */
    public fun librarianMessagesLoggedGraphBehindFieldsLastSequence(lastSequence: String): String = lastSequence

    /** A gather of a resource whose bytes the Smelter decided nothing of within the settle bound (LIBRARIAN.md § The waits): `{resourceId}` is the resource. protocol/specs/src/librarian/messages.json, /logged/16/fields/resourceId. */
    public fun librarianMessagesLoggedIndexUnsettledFieldsResourceId(resourceId: String): String = resourceId

    /** A request for what refers to a resource, before anything is read (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource, and `{motivation}` the motivation the request names, or `all` where it names none. protocol/specs/src/librarian/messages.json, /logged/17/fields/resourceId. */
    public fun librarianMessagesLoggedCitationsSoughtFieldsResourceId(resourceId: String): String = resourceId

    /** A request for what refers to a resource, before anything is read (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource, and `{motivation}` the motivation the request names, or `all` where it names none. protocol/specs/src/librarian/messages.json, /logged/17/fields/motivation. */
    public fun librarianMessagesLoggedCitationsSoughtFieldsMotivation(motivation: String): String = motivation

    /** A resource a page's annotations are on (LIBRARIAN.md § What refers to a resource) that the graph does not hold, or could not read, and the views do: `{resourceId}` is the resource. protocol/specs/src/librarian/messages.json, /logged/18/fields/resourceId. */
    public fun librarianMessagesLoggedCitingFromViewFieldsResourceId(resourceId: String): String = resourceId

    /** A resource a page's annotations are on that neither the graph nor a view that can be read describes, so that its entries state no name (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource. Where its view could not be read, `view-unread` is logged too. protocol/specs/src/librarian/messages.json, /logged/19/fields/resourceId. */
    public fun librarianMessagesLoggedCitingUndescribedFieldsResourceId(resourceId: String): String = resourceId

    /** What a page's conversations are called could not be read from the Archivist, so that their entries state no title (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource they refer to. `error` says why. protocol/specs/src/librarian/messages.json, /logged/20/fields/resourceId. */
    public fun librarianMessagesLoggedConversationsUntitledFieldsResourceId(resourceId: String): String = resourceId

    /** The one line the service writes to stderr, its refusal in place of `{refusal}`, before it exits. protocol/specs/src/service-environment/boot-refusals.json, /line. */
    public fun serviceEnvironmentBootRefusalsLine(refusal: String): String = "[fatal] " + refusal

    /** Started without `--config <path>` or `--config=<path>` naming a path. protocol/specs/src/service-environment/boot-refusals.json, /refusals/0/refusal. */
    public fun serviceEnvironmentBootRefusalsRefusalsUnnamed(service: String): String = "The " + service + "'s configuration document is not named: start it with --config <path>"

    /** The path names no file the service can read: `{path}` is the path as it was given, and `{reason}` the system's reason, which varies. protocol/specs/src/service-environment/boot-refusals.json, /refusals/1/refusal. */
    public fun serviceEnvironmentBootRefusalsRefusalsUnreadable(service: String, path: String, reason: String, schema: String): String = "Cannot read the " + service + "'s configuration document at " + path + " (" + reason + "). The launcher writes it; a " + service + " started another way is given one (" + schema + " in protocol/specs/)."

    /** The file is not JSON: `{path}` is the path as it was given, and `{reason}` the parser's reason, which varies. protocol/specs/src/service-environment/boot-refusals.json, /refusals/2/refusal. */
    public fun serviceEnvironmentBootRefusalsRefusalsNotJson(path: String, reason: String): String = path + " is not JSON: " + reason

    /** The document is not its schema's: `{path}` is the path as it was given, and `{fault}` the document's first fault, named as a payload's is (TRANSPORT-CONTRACT.md § Identity), in the words definitions/tables/client/fault_words.ml says one in. A Gateway's `signal` of `nats` with no `servers`, which its schema does not refuse, `lacks` `signal.servers`. protocol/specs/src/service-environment/boot-refusals.json, /refusals/3/refusal. */
    public fun serviceEnvironmentBootRefusalsRefusalsInvalid(path: String, service: String, schema: String, fault: String): String = path + " is not a " + service + " configuration document (" + schema + "): " + fault

    /** `XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is unset or empty: `{missing}` is each that is, in that order, joined by ` and `. protocol/specs/src/service-environment/boot-refusals.json, /refusals/4/refusal. */
    public fun serviceEnvironmentBootRefusalsRefusalsNoServiceAccount(missing: String, service: String): String = missing + " not set — this " + service + " has no service account to sign in with.\nThe launcher passes both for each service it starts; a " + service + " started another way needs the client its realm registers for it (XYNOLOG_OIDC_CLIENT_ID=xynolog-" + service + ")."

    /** A member of the document names an environment variable that is unset or empty: `{field}` is the member's JSON pointer, and `{name}` the variable. protocol/specs/src/service-environment/boot-refusals.json, /refusals/5/refusal. */
    public fun serviceEnvironmentBootRefusalsRefusalsUnset(field: String, name: String): String = field + " names the environment variable " + name + ", which is not set"

    /** The lines of a service's logger. A line of the `simple` format. protocol/specs/src/service-telemetry/log-lines.json, /logger/simple. */
    public fun serviceTelemetryLogLinesLoggerSimple(timestamp: String, level: String, message: String): String = timestamp + " [" + level + "] " + message

    /** The line the supervisor writes when it starts a service. The line. protocol/specs/src/service-telemetry/log-lines.json, /supervisor/line. */
    public fun serviceTelemetryLogLinesSupervisorLine(time: String, name: String, count: String): String = "[supervise " + time + "] starting " + name + " (rapid failures so far: " + count + ")"

    /** The line the supervisor writes when it starts a service. What a service counts the lines that hold of, for each of its lives. protocol/specs/src/service-telemetry/log-lines.json, /supervisor/counted. */
    public fun serviceTelemetryLogLinesSupervisorCounted(name: String): String = "starting " + name

    /** A knowledge base that answered `browse:kb-requested` with the domain the service's document names for it, which the service then serves (LIBRARIAN.md § Boot, SMELTER.md § Boot, WEAVER.md § Boot, WORKER-SERVICE.md R1): `{domain}` is that domain, and `{did}` the DID the knowledge base names the service's agent by. protocol/specs/src/service-telemetry/messages.json, /logged/0/fields/domain. */
    public fun serviceTelemetryMessagesLoggedConfirmedFieldsDomain(domain: String): String = domain

    /** A knowledge base that answered `browse:kb-requested` with the domain the service's document names for it, which the service then serves (LIBRARIAN.md § Boot, SMELTER.md § Boot, WEAVER.md § Boot, WORKER-SERVICE.md R1): `{domain}` is that domain, and `{did}` the DID the knowledge base names the service's agent by. protocol/specs/src/service-telemetry/messages.json, /logged/0/fields/did. */
    public fun serviceTelemetryMessagesLoggedConfirmedFieldsDid(did: String): String = did

    /** An attribute of the resource the services' spans and metrics are exported under. Its value when nothing says another, with `{service}` the service's name. protocol/specs/src/service-telemetry/telemetry.json, /resource/0/default. */
    public fun serviceTelemetryTelemetryResourceServiceName(service: String): String = "xynolog-" + service

    /** A resource the Smelter decided not to index (SMELTER.md § What it decides): `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled` carries, `{mediaType}` the media type its bytes were read as, and `{checksum}` the checksum of those bytes. protocol/specs/src/smelter/messages.json, /logged/0/fields/resourceId. */
    public fun smelterMessagesLoggedNotIndexedFieldsResourceId(resourceId: String): String = resourceId

    /** A resource the Smelter decided not to index (SMELTER.md § What it decides): `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled` carries, `{mediaType}` the media type its bytes were read as, and `{checksum}` the checksum of those bytes. protocol/specs/src/smelter/messages.json, /logged/0/fields/reason. */
    public fun smelterMessagesLoggedNotIndexedFieldsReason(reason: String): String = reason

    /** A resource the Smelter decided not to index (SMELTER.md § What it decides): `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled` carries, `{mediaType}` the media type its bytes were read as, and `{checksum}` the checksum of those bytes. protocol/specs/src/smelter/messages.json, /logged/0/fields/contentType. */
    public fun smelterMessagesLoggedNotIndexedFieldsContentType(mediaType: String): String = mediaType

    /** A resource the Smelter decided not to index (SMELTER.md § What it decides): `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled` carries, `{mediaType}` the media type its bytes were read as, and `{checksum}` the checksum of those bytes. protocol/specs/src/smelter/messages.json, /logged/0/fields/contentChecksum. */
    public fun smelterMessagesLoggedNotIndexedFieldsContentChecksum(checksum: String): String = checksum

    /** A resource whose bytes the Smelter could not read (SMELTER.md § What it decides): `{resourceId}` is the resource. `error` says why. protocol/specs/src/smelter/messages.json, /logged/1/fields/resourceId. */
    public fun smelterMessagesLoggedContentUnreadFieldsResourceId(resourceId: String): String = resourceId

    /** An event the Smelter could not apply because its embedding provider failed a request (SMELTER.md § The embedding provider): `{resourceId}` is the event's resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}` the model it was asked for, and `{status}` the status it answered with. `slice` is which request of the batch it was, and `error` says why. protocol/specs/src/smelter/messages.json, /logged/2/fields/resourceId. */
    public fun smelterMessagesLoggedEventFailedFieldsResourceId(resourceId: String): String = resourceId

    /** An event the Smelter could not apply because its embedding provider failed a request (SMELTER.md § The embedding provider): `{resourceId}` is the event's resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}` the model it was asked for, and `{status}` the status it answered with. `slice` is which request of the batch it was, and `error` says why. protocol/specs/src/smelter/messages.json, /logged/2/fields/provider. */
    public fun smelterMessagesLoggedEventFailedFieldsProvider(provider: String): String = provider

    /** An event the Smelter could not apply because its embedding provider failed a request (SMELTER.md § The embedding provider): `{resourceId}` is the event's resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}` the model it was asked for, and `{status}` the status it answered with. `slice` is which request of the batch it was, and `error` says why. protocol/specs/src/smelter/messages.json, /logged/2/fields/model. */
    public fun smelterMessagesLoggedEventFailedFieldsModel(model: String): String = model

    /** An event the Smelter could not apply because its embedding provider failed a request (SMELTER.md § The embedding provider): `{resourceId}` is the event's resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}` the model it was asked for, and `{status}` the status it answered with. `slice` is which request of the batch it was, and `error` says why. protocol/specs/src/smelter/messages.json, /logged/2/fields/status. */
    public fun smelterMessagesLoggedEventFailedFieldsStatus(status: String): String = status

    /** A frame on a channel of the record that carries no recorded event (WEAVER.md § What it follows): `{channel}` is the channel. `error` says why it carries none. protocol/specs/src/weaver/messages.json, /logged/0/fields/channel. */
    public fun weaverMessagesLoggedFrameUnrecordedFieldsChannel(channel: String): String = channel

    /** A resource of the catalog that the graph does not have (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource. protocol/specs/src/weaver/messages.json, /logged/1/fields/resourceId. */
    public fun weaverMessagesLoggedDivergentMissingNodeFieldsResourceId(resourceId: String): String = resourceId

    /** A resource of the catalog whose archived flag in the graph is not the record's (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource. protocol/specs/src/weaver/messages.json, /logged/2/fields/resourceId. */
    public fun weaverMessagesLoggedDivergentArchivedMismatchFieldsResourceId(resourceId: String): String = resourceId

    /** A resource of the catalog whose entity types in the graph are not the record's (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource. protocol/specs/src/weaver/messages.json, /logged/3/fields/resourceId. */
    public fun weaverMessagesLoggedDivergentEntityTypesMismatchFieldsResourceId(resourceId: String): String = resourceId

    /** A resource of the catalog of which the graph and the record do not hold the same annotations (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource. protocol/specs/src/weaver/messages.json, /logged/4/fields/resourceId. */
    public fun weaverMessagesLoggedDivergentAnnotationSetMismatchFieldsResourceId(resourceId: String): String = resourceId

    /** A resource of the catalog with an annotation in the graph whose creator the record does not state (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource. protocol/specs/src/weaver/messages.json, /logged/5/fields/resourceId. */
    public fun weaverMessagesLoggedDivergentAnnotationCreatorUnrecordedFieldsResourceId(resourceId: String): String = resourceId

    /** A resource of the catalog with an annotation in the graph that is not what the graph is to hold of the record's (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource. protocol/specs/src/weaver/messages.json, /logged/6/fields/resourceId. */
    public fun weaverMessagesLoggedDivergentAnnotationContentMismatchFieldsResourceId(resourceId: String): String = resourceId

    /** A conversation of the knowledge base that the graph does not have (WEAVER.md § Reconcile), before it is healed: `{conversationId}` is the conversation. protocol/specs/src/weaver/messages.json, /logged/7/fields/conversationId. */
    public fun weaverMessagesLoggedDivergentMissingConversationFieldsConversationId(conversationId: String): String = conversationId

    /** A conversation of the knowledge base of which the graph and the record do not hold the same turns, each after the same one and with the same message (WEAVER.md § Reconcile), before it is healed: `{conversationId}` is the conversation. protocol/specs/src/weaver/messages.json, /logged/8/fields/conversationId. */
    public fun weaverMessagesLoggedDivergentConversationTurnsMismatchFieldsConversationId(conversationId: String): String = conversationId

    /** A conversation of the knowledge base in which the graph and the record do not say a model was given the same texts (WEAVER.md § Reconcile), before it is healed: `{conversationId}` is the conversation. protocol/specs/src/weaver/messages.json, /logged/9/fields/conversationId. */
    public fun weaverMessagesLoggedDivergentConversationGivenMismatchFieldsConversationId(conversationId: String): String = conversationId

    /** A `weave:rebuild` whose payload is not its channel's (WEAVER.md § Rebuild): `{fault}` is the payload's first fault, in the words TRANSPORT-CONTRACT.md § Identity says a fault in. protocol/specs/src/weaver/messages.json, /logged/10/fields/error. */
    public fun weaverMessagesLoggedRebuildMalformedFieldsError(fault: String): String = fault

    /** `XYNOLOG_OIDC_CLIENT_KEY` is unset or empty. protocol/specs/src/worker/messages.json, /boot/4/refusal. */
    public fun workerMessagesBootKeyUnset(): String = "XYNOLOG_OIDC_CLIENT_KEY is not set in the worker's environment: a worker signs in as a service account"

    /** `XYNOLOG_OIDC_CLIENT_KEY` is not a PEM private key the service can read without a passphrase. protocol/specs/src/worker/messages.json, /boot/5/refusal. */
    public fun workerMessagesBootKeyUnreadable(): String = "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not an unencrypted PEM private key"

    /** `XYNOLOG_OIDC_CLIENT_KEY` is a private key that is not RSA. protocol/specs/src/worker/messages.json, /boot/6/refusal. */
    public fun workerMessagesBootKeyNotRsa(): String = "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not an RSA key: a worker signs its assertions with RS256"

    /** An engine names, by its `apiKeyEnv`, a variable that is unset or empty: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits. protocol/specs/src/worker/messages.json, /boot/7/refusal. */
    public fun workerMessagesBootApiKeyUnset(knowledgeBase: String, engine: String): String = "knowledgeBases[" + knowledgeBase + "].engines[" + engine + "].apiKeyEnv names a variable that is not set in the worker's environment"

    /** An engine whose provider always takes a key (definitions/tables/inference/provider_keys.ml) names no variable for one by its `apiKeyEnv`: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, `{provider}` its provider, and `{refused}` `factory`'s `key-required`. protocol/specs/src/worker/messages.json, /boot/8/refusal. */
    public fun workerMessagesBootApiKeyUnnamed(knowledgeBase: String, engine: String, provider: String, refused: String): String = "knowledgeBases[" + knowledgeBase + "].engines[" + engine + "].apiKeyEnv is not stated, and knowledgeBases[" + knowledgeBase + "].engines[" + engine + "].engine.provider is " + provider + ": " + refused

    /** An engine whose client is made with what the model catalogue says of its model, where the file `modelCatalogue` names cannot be read, states nothing of the model, or names a least reasoning effort the provider has no level for: `{catalogue}` is `modelCatalogue`, `{knowledgeBase}` the index of the engine's knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, and `{refused}` `factory`'s `catalogue-unreadable`, `catalogue-lacks-model` or `effort-unsendable`. protocol/specs/src/worker/messages.json, /boot/9/refusal. */
    public fun workerMessagesBootCatalogueRefused(catalogue: String, knowledgeBase: String, engine: String, refused: String): String = "modelCatalogue names " + catalogue + ", which does not serve knowledgeBases[" + knowledgeBase + "].engines[" + engine + "]: " + refused

    /** An engine of a provider the implementation makes no client of, or can make none of: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, `{provider}` its provider, and `{refused}` `factory`'s `not-made` or `unready`. protocol/specs/src/worker/messages.json, /boot/10/refusal. */
    public fun workerMessagesBootProviderUnmade(knowledgeBase: String, engine: String, provider: String, refused: String): String = "knowledgeBases[" + knowledgeBase + "].engines[" + engine + "].engine.provider is " + provider + ": " + refused

    /** Two of `knowledgeBases` name one `domain`: `{later}` is the index of the later, and `{earlier}` of the earlier, each in decimal digits. protocol/specs/src/worker/messages.json, /boot/11/refusal. */
    public fun workerMessagesBootDomainTwice(later: String, earlier: String): String = "knowledgeBases[" + later + "].domain is the domain of knowledgeBases[" + earlier + "]: a worker serves a knowledge base once"

    /** An engine with a model whose `jobs` name one that yields an anchored text: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, `{engine}` its index in that one's `engines`, and `{filter}` that of the first such filter in its `jobs`, each in decimal digits. protocol/specs/src/worker/messages.json, /boot/12/refusal. */
    public fun workerMessagesBootTextByAModel(knowledgeBase: String, engine: String, filter: String): String = "knowledgeBases[" + knowledgeBase + "].engines[" + engine + "].jobs[" + filter + "] is for an anchored text, which is read from a file and not asked of a model: an engine that `reads` that type of file gives it"

    /** An engine that reads files, where a process the service opens them in cannot be started, or its program does not say its version: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, `{program}` the program's name, and `{why}` the system's reason, which varies. protocol/specs/src/worker/messages.json, /boot/13/refusal. */
    public fun workerMessagesBootReaderUnready(knowledgeBase: String, engine: String, program: String, why: String): String = "knowledgeBases[" + knowledgeBase + "].engines[" + engine + "] reads files with " + program + ", which cannot be run: " + why

    /** Every knowledge base refused the service before any was confirmed. protocol/specs/src/worker/messages.json, /boot/14/refusal. */
    public fun workerMessagesBootNoneAdmits(): String = "No knowledge base admits this worker: each of its knowledgeBases refused it"

    /** The service cannot listen on its `port`: `{port}` is the port, in decimal digits, and `{why}` the system's reason, which varies. protocol/specs/src/worker/messages.json, /boot/15/refusal. */
    public fun workerMessagesBootCannotListen(port: String, why: String): String = "Cannot listen on port " + port + ": " + why

    /** How an error names the job, by its type, as `{job}`: `{motivation}` is a mark job's motivation, and `{yields}` what a yield job yields. protocol/specs/src/worker/messages.json, /job/mark. */
    public fun workerMessagesJobMark(motivation: String): String = "mark (" + motivation + ")"

    /** How an error names the job, by its type, as `{job}`: `{motivation}` is a mark job's motivation, and `{yields}` what a yield job yields. protocol/specs/src/worker/messages.json, /job/yield. */
    public fun workerMessagesJobYield(yields: String): String = "yield (" + yields + ")"

    /** A job on a resource whose media type has no text the worker can read: `{resourceId}` is the resource, and `{mediaType}` its media type. protocol/specs/src/worker/messages.json, /errors/0/error. */
    public fun workerMessagesErrorsUnextractable(job: String, resourceId: String, mediaType: String): String = "Cannot run " + job + " on resource " + resourceId + ": media type '" + mediaType + "' has no extractable text to analyze"

    /** A mark job on a resource whose text is derived, and that has no text read from its display's bytes: `{resourceId}` is the resource. protocol/specs/src/worker/messages.json, /errors/1/error. */
    public fun workerMessagesErrorsTextNotYet(job: String, resourceId: String): String = "Cannot run " + job + " on resource " + resourceId + ": it has no anchored text yet"

    /** Such a job, where the job for that text that ended last has failed (WORKER-SERVICE.md N4): `{resourceId}` is the resource, and `{why}` that job's `error`. protocol/specs/src/worker/messages.json, /errors/2/error. */
    public fun workerMessagesErrorsTextNotMade(job: String, resourceId: String, why: String): String = "Cannot run " + job + " on resource " + resourceId + ": its text could not be made: " + why

    /** A job a worker held that showed no activity for `heldJobStallMs` of definitions/tables/client/timing.ml (WORKER-SERVICE.md R3): `{minutes}` is that, in minutes, in decimal digits. protocol/specs/src/worker/messages.json, /errors/3/error. */
    public fun workerMessagesErrorsJobStalled(minutes: String): String = "The job stalled: nothing was heard of it for " + minutes + " minutes"

    /** A job a worker held when its work at the knowledge base ended for any other trouble (WORKER-SERVICE.md R3): `{why}` is what the trouble was. protocol/specs/src/worker/messages.json, /errors/4/error. */
    public fun workerMessagesErrorsBaseInTrouble(why: String): String = "The worker had to start again while it did the job: " + why

    /** A mark job on a resource whose text is derived by the description the job read, and that has no derived text (`no-map`) by the time the job asks for it: `{resourceId}` is the resource. protocol/specs/src/worker/messages.json, /errors/5/error. */
    public fun workerMessagesErrorsDisplayChanged(job: String, resourceId: String): String = "Cannot run " + job + " on resource " + resourceId + ": its content was replaced while the job was reading it"

    /** A job for a resource's anchored text, where a process that reads the file cannot be started (WORKER-SERVICE.md W6): `{resourceId}` is the resource, `{program}` the program's name, and `{why}` the system's reason, which varies. protocol/specs/src/worker/messages.json, /errors/6/error. */
    public fun workerMessagesErrorsReaderUnstarted(job: String, resourceId: String, program: String, why: String): String = "Cannot run " + job + " on resource " + resourceId + ": " + program + " could not be started: " + why

    /** A job for a resource's anchored text, where a process that reads the file ended before its answer was whole, or was ended, and so did the one started after it (WORKER-SERVICE.md W6): `{resourceId}` is the resource, `{program}` the program's name, and `{why}` how the second ended, which varies. protocol/specs/src/worker/messages.json, /errors/7/error. */
    public fun workerMessagesErrorsReaderEndedAgain(job: String, resourceId: String, program: String, why: String): String = "Cannot run " + job + " on resource " + resourceId + ": " + program + " ended twice before its answer was whole: " + why

    /** A job for a resource's anchored text, where the document was not read to its end in the time it has, which goes by its pages and by the size of its images (WORKER-SERVICE.md W6): `{resourceId}` is the resource, and `{pages}` how many pages it has, in decimal digits. protocol/specs/src/worker/messages.json, /errors/8/error. */
    public fun workerMessagesErrorsDocumentOverdue(job: String, resourceId: String, pages: String): String = "Cannot run " + job + " on resource " + resourceId + ": it was not read to its end in the time that its " + pages + " pages have"

    /** A job the filters of the engine that took it do not take. protocol/specs/src/worker/messages.json, /errors/9/error. */
    public fun workerMessagesErrorsNotServed(job: String): String = "Worker not configured for job: " + job

    /** A tagging job handed over without the schema it names. protocol/specs/src/worker/messages.json, /errors/10/error. */
    public fun workerMessagesErrorsNoProcessor(job: String): String = "No processor for job: " + job

    /** A model whose window leaves a piece 64 tokens or fewer: `{contextTokens}` is the window, `{scaffoldTokens}` the tokens of the prompt without its piece, and `{inputBudget}` what is left, each in decimal digits. protocol/specs/src/worker/messages.json, /errors/11/error. */
    public fun workerMessagesErrorsWindowTooSmall(contextTokens: String, scaffoldTokens: String, inputBudget: String): String = "Inference window too small for detection: context " + contextTokens + " tokens minus scaffold " + scaffoldTokens + " leaves an input budget of " + inputBudget + " (need > 64). Use a model with a larger context window or reduce the prompt scaffold."

    /** A generation the provider refused: `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml, `{status}` the refusal's status, in decimal digits, and `{message}` the words of its body's `error.message`, or the body as it was sent where it is not JSON whose `error` has a `message` that is a text. protocol/specs/src/worker/messages.json, /errors/12/error. */
    public fun workerMessagesErrorsRefused(called: String, status: String, message: String): String = called + " API error (" + status + "): " + message

    /** A generation that ended with no status and no whole answer, on every asking it was given (WORKER-SERVICE.md F10): its connection was not made, or ended first, as one that ends part of the way through a stream does, or with no message in it, or it held an event that is not JSON. `{model}` is the model, and `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml. protocol/specs/src/worker/messages.json, /errors/13/error. */
    public fun workerMessagesErrorsGenerationUnanswered(model: String, called: String): String = "Failed to generate with '" + model + "' from " + called + ": no whole answer came"

    /** A generation the provider says failed, for a reason that withholds nothing (WORKER-SERVICE.md F15): an OpenAI answer with a `status` of `failed`, or an `error` event in the stream an Anthropic answer is. `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml, `{code}` the OpenAI answer's `error.code` or the Anthropic event's `error.type`, or `unknown` where it states none, and `{why}` `stopDetails`' `explanation`, where its situation holds. protocol/specs/src/worker/messages.json, /errors/14/error. */
    public fun workerMessagesErrorsGenerationFailed(called: String, code: String, why: String): String = called + " reported that the generation failed: " + code + why

    /** An answer that cannot be read: `{detail}` is one of `details`, and `{stopReason}` why the model stopped: `end_turn` where it finished, `max_tokens` where it was cut off, the provider's own word for any other reason, and `unknown` where the provider states none. protocol/specs/src/worker/messages.json, /errors/15/error. */
    public fun workerMessagesErrorsUnreadable(detail: String, stopReason: String): String = "Structured response could not be read: " + detail + " (stop_reason: " + stopReason + ")"

    /** A refusal whose stated wait is over 120 seconds: `{failure}` is the refusal's error, `refused` or `limits-refused`, and `{said}` one of `waits`. protocol/specs/src/worker/messages.json, /errors/16/error. */
    public fun workerMessagesErrorsWaitStated(failure: String, said: String): String = failure + "; the provider said to wait (" + said + "), which is longer than the 120 seconds this driver waits"

    /** An answer the provider withheld (WORKER-SERVICE.md F12): `{reason}` is the provider's word for why, and `{why}` is made of `stopDetails`' parts, each where its situation holds. The word is `refusal` of an Anthropic answer whose `stop_reason` is that, and of an OpenAI answer that holds a part of `type` `refusal`; `content_filter` of an OpenAI answer that is incomplete for that reason, and the `error.code` of one that failed for what was asked; and of a Google answer its `promptFeedback.blockReason`, or its candidate's `finishReason`. A streamed Anthropic answer states its `stop_details` on its `message_delta` event, beside its `stop_reason`. protocol/specs/src/worker/messages.json, /errors/17/error. */
    public fun workerMessagesErrorsWithheld(reason: String, why: String): String = "The provider withheld its answer: " + reason + why

    /** A mark job on an Anthropic model the Models API does not report strict structured outputs for: `{model}` is the model. protocol/specs/src/worker/messages.json, /errors/18/error. */
    public fun workerMessagesErrorsNoStructuredOutputs(model: String): String = "Model '" + model + "' does not report support for strict structured outputs (Models API capabilities.structured_outputs). It is refused: a generation the provider does not hold to the schema can come back unreadable. Give the agent that does this work a model that reports supported: true."

    /** A generation of an array of objects on a Google, an OpenAI or a Together engine whose model the model catalogue does not say holds a reply to a schema, whether it says that it does not or says nothing of it: `{model}` is the model. protocol/specs/src/worker/messages.json, /errors/19/error. */
    public fun workerMessagesErrorsCatalogueNoStructuredOutputs(model: String): String = "Model '" + model + "' is not known to hold a reply to a JSON Schema: the model catalogue does not say that it does. It is refused: a generation the provider does not hold to the schema can come back unreadable. Give the agent that does this work a model the catalogue says holds a reply to a schema."

    /** A request that learns a model's limits refused: `{model}` is the model, `{source}` what was asked, `said`'s row for the provider, `{status}` the status, in decimal digits, and `{message}` what `refused` fills its `{message}` with. protocol/specs/src/worker/messages.json, /errors/20/error. */
    public fun workerMessagesErrorsLimitsRefused(model: String, source: String, status: String, message: String): String = "Failed to discover model limits for '" + model + "' from " + source + ": refused with status " + status + ": " + message

    /** A request that learns a model's limits that ended with no status and no whole answer, on every asking it was given: `{model}` is the model, and `{source}` what was asked, `said`'s row for the provider. protocol/specs/src/worker/messages.json, /errors/21/error. */
    public fun workerMessagesErrorsLimitsUnanswered(model: String, source: String): String = "Failed to discover model limits for '" + model + "' from " + source + ": no whole answer came"

    /** A request that learns a model's limits answered without them: `{model}` is the model, and `{source}` what was asked, `said`'s row for the provider. An Ollama's `/api/show` states no context length (WORKER-SERVICE.md M2). Anthropic's Models API states no `max_input_tokens` or no `max_tokens`, or either as null (M5). Google's `models.get` states no `inputTokenLimit` or no `outputTokenLimit` (M6). Together's model list is no array, or has no entry for the model (M8). protocol/specs/src/worker/messages.json, /errors/22/error. */
    public fun workerMessagesErrorsLimitsUnstated(model: String, source: String): String = "Failed to discover model limits for '" + model + "' from " + source + ": its answer states none"

    /** A yield job for a media type the worker does not generate: `{mediaType}` is the job's `outputMediaType`, and `{generatable}` each media type definitions/tables/media_types/registry.ml says is generatable, in its order, joined by ` or `. protocol/specs/src/worker/messages.json, /errors/23/error. */
    public fun workerMessagesErrorsUnsupportedOutput(mediaType: String, generatable: String): String = "Unsupported outputMediaType for generation: " + mediaType + ". Generation produces " + generatable + "."

    /** A generation on an Ollama engine whose prompt and length are together over its model's window, in tokens as WORKER-SERVICE.md D3 counts them, refused before it is asked: a yield job's (Y2), and any other the engine's driver is asked for, a Librarian's among them. `{promptTokens}` is the tokens of the prompt, `{maxTokens}` the tokens asked for, a yield job's `maxTokens`, `{model}` the model, and `{contextTokens}` its window, each number in decimal digits. protocol/specs/src/worker/messages.json, /errors/24/error. */
    public fun workerMessagesErrorsOverWindow(promptTokens: String, maxTokens: String, model: String, contextTokens: String): String = "The prompt (~" + promptTokens + " tokens) and the " + maxTokens + " tokens asked for are together over the context window of '" + model + "' (" + contextTokens + " tokens)"

    /** A yield job to PDF whose model was cut off in a source that does not compile (Y12): `{maxTokens}` is the tokens asked for, in decimal digits, and `{said}` what the compiler said, which varies, or `said`'s `compile-timed-out` or `compile-outgrew`. protocol/specs/src/worker/messages.json, /errors/25/error. */
    public fun workerMessagesErrorsPdfCutOff(maxTokens: String, said: String): String = "Generation stopped at the maxTokens ceiling (" + maxTokens + " tokens) and the cut-off Typst source does not compile — repair cannot help; raise maxTokens. Compile error: " + said

    /** A yield job to PDF whose source did not compile, and neither did either repair of it (Y12): `{said}` is what the compiler said of the last, which varies, or `said`'s `compile-timed-out` or `compile-outgrew`. protocol/specs/src/worker/messages.json, /errors/26/error. */
    public fun workerMessagesErrorsPdfUncompiled(said: String): String = "Typst compilation failed after 2 repair attempts: " + said

    /** A yield job that made a document of more than 209715200 bytes (Y14): `{bytes}` is how many it is, in decimal digits. protocol/specs/src/worker/messages.json, /errors/27/error. */
    public fun workerMessagesErrorsOutputTooLarge(bytes: String): String = "Generated artifact exceeds the output byte budget: " + bytes + " bytes > 209715200. Refusing a runaway generation."

    /** A provider that always takes a key, given none: `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml. protocol/specs/src/worker/messages.json, /factory/0/refused. */
    public fun workerMessagesFactoryKeyRequired(called: String): String = "api_key is required for the " + called + " inference client"

    /** A provider whose client is made with what the model catalogue says of its model, where the catalogue's file cannot be read as one: `{why}` is the reader's reason, which varies. protocol/specs/src/worker/messages.json, /factory/1/refused. */
    public fun workerMessagesFactoryCatalogueUnreadable(why: String): String = "the model catalogue cannot be read: " + why

    /** A provider whose client is made with what the model catalogue says of its model, where the catalogue states nothing of that model: `{generatedAt}` is when the catalogue says it was made, as it says it, `{model}` the model, and `{provider}` the provider. protocol/specs/src/worker/messages.json, /factory/2/refused. */
    public fun workerMessagesFactoryCatalogueLacksModel(generatedAt: String, model: String, provider: String): String = "the model catalogue (models.dev, " + generatedAt + ") states nothing of the model " + model + " of the provider " + provider

    /** A provider whose client is made with what the model catalogue says of its model, where the least reasoning effort the catalogue names is one the provider's API has no level for: `{effort}` is the effort, `{model}` the model, and `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml. protocol/specs/src/worker/messages.json, /factory/3/refused. */
    public fun workerMessagesFactoryEffortUnsendable(effort: String, model: String, called: String): String = "the model catalogue names " + effort + " as the least reasoning effort of the model " + model + ", which " + called + "'s API has no level for"

    /** A provider the implementation makes no client of: `{provider}` is the provider. protocol/specs/src/worker/messages.json, /factory/4/refused. */
    public fun workerMessagesFactoryNotMade(provider: String): String = "this implementation makes no client of the provider " + provider

    /** A process that can make no client to send the provider's requests with, as one on a machine with no certificates to trust: `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml, and `{why}` is the reason, which varies. protocol/specs/src/worker/messages.json, /factory/5/refused. */
    public fun workerMessagesFactoryUnready(called: String, why: String): String = "no client can be made to ask " + called + " with: " + why

    /** An answer that is not JSON. protocol/specs/src/worker/messages.json, /details/0/detail. */
    public fun workerMessagesDetailsNotJson(): String = "response is not valid JSON"

    /** An answer that is JSON and not an array: `{kind}` is what it is, `object`, `string`, `number`, `boolean` or `null`. protocol/specs/src/worker/messages.json, /details/1/detail. */
    public fun workerMessagesDetailsNotArray(kind: String): String = "parsed to " + kind + ", not an array"

    /** An answer with no text. protocol/specs/src/worker/messages.json, /details/2/detail. */
    public fun workerMessagesDetailsEmpty(): String = "response is empty"

    /** An answer given whole, and not as a stream, whose body is not a JSON object, so that it states no text and no reason the model stopped, which is then `unknown`. protocol/specs/src/worker/messages.json, /details/3/detail. */
    public fun workerMessagesDetailsNotAnObject(): String = "the provider's answer is not a JSON object"

    /** An answer that holds more than the one asked for, none of which is chosen: `{count}` is how many, in decimal digits: a Google answer's candidates, an OpenAI answer's final texts, or a Together answer's choices. protocol/specs/src/worker/messages.json, /details/4/detail. */
    public fun workerMessagesDetailsSeveral(count: String): String = "the reply holds " + count + " answers, not one"

    /** An OpenAI engine's answer that is JSON, and is not an object whose `elements` is an array (WORKER-SERVICE.md D24). protocol/specs/src/worker/messages.json, /details/5/detail. */
    public fun workerMessagesDetailsNoElements(): String = "the reply is no object whose `elements` is an array"

    /** A `retry-after` of `{seconds}`, as it was sent. protocol/specs/src/worker/messages.json, /waits/0/said. */
    public fun workerMessagesWaitsSeconds(seconds: String): String = "retry-after: " + seconds

    /** A `retry-after-ms` of `{milliseconds}`, as it was sent. protocol/specs/src/worker/messages.json, /waits/1/said. */
    public fun workerMessagesWaitsMilliseconds(milliseconds: String): String = "retry-after-ms: " + milliseconds

    /** A `retryDelay` of `{delay}`, as it was sent, in the `google.rpc.RetryInfo` of a Google refusal's body. protocol/specs/src/worker/messages.json, /waits/2/said. */
    public fun workerMessagesWaitsDelay(delay: String): String = "retryDelay: " + delay

    /** What is asked of an Ollama model's limits (WORKER-SERVICE.md M2): the `{source}` of each error of learning them. protocol/specs/src/worker/messages.json, /said/0/said. */
    public fun workerMessagesSaidLimitsFromOllama(): String = "Ollama's /api/show"

    /** What is asked of an Anthropic model's limits (WORKER-SERVICE.md M5): the `{source}` of each error of learning them. protocol/specs/src/worker/messages.json, /said/1/said. */
    public fun workerMessagesSaidLimitsFromAnthropic(): String = "the Models API"

    /** What is asked of a Google model's limits (WORKER-SERVICE.md M6): the `{source}` of each error of learning them. protocol/specs/src/worker/messages.json, /said/2/said. */
    public fun workerMessagesSaidLimitsFromGoogle(): String = "Google's models.get"

    /** What is asked of a Together model's limits (WORKER-SERVICE.md M8): the `{source}` of each error of learning them. protocol/specs/src/worker/messages.json, /said/3/said. */
    public fun workerMessagesSaidLimitsFromTogether(): String = "Together's model list"

    /** A PDF's source whose compile was ended for its time (Y19), in the place of what the compiler says of one it refuses, wherever that is said: `{seconds}` is `pdfCompileTimeoutMs` in definitions/tables/client/timing.ml, in seconds, in decimal digits. protocol/specs/src/worker/messages.json, /said/4/said. */
    public fun workerMessagesSaidCompileTimedOut(seconds: String): String = "error: the source was still compiling after " + seconds + " seconds and was stopped. Look for a loop that runs too long"

    /** A PDF's source whose compile was ended for the memory it took or for how much it wrote, or that ended by itself before it had said whether the source compiles (Y19), in the place of what the compiler says of one it refuses, wherever that is said. protocol/specs/src/worker/messages.json, /said/5/said. */
    public fun workerMessagesSaidCompileOutgrew(): String = "error: compiling the source took more memory, or wrote more, than a compile may, and it was stopped. Look for a loop that builds too much"

    /** The withheld answer's `stop_details.category` is a text that is not empty, as an Anthropic one's can be: `{category}` is that text. It is null or absent where the refusal maps to no category the provider names. protocol/specs/src/worker/messages.json, /stopDetails/0/said. */
    public fun workerMessagesStopDetailsCategory(category: String): String = " (" + category + ")"

    /** What a Google engine's provider withheld it withheld for its prompt: the answer's `promptFeedback` states a `blockReason`. protocol/specs/src/worker/messages.json, /stopDetails/1/said. */
    public fun workerMessagesStopDetailsPromptBlocked(): String = " (the prompt was blocked)"

    /** The provider explains why in a text that is not empty: `{explanation}` is that text. It is an Anthropic answer's `stop_details.explanation`, a Google candidate's `finishMessage`, the `refusal` of an OpenAI answer's part of that `type`, or the `error.message` of an OpenAI answer that failed or of an `error` event in an Anthropic stream. protocol/specs/src/worker/messages.json, /stopDetails/2/said. */
    public fun workerMessagesStopDetailsExplanation(explanation: String): String = ": " + explanation

    /** A knowledge base that refused the worker: `{domain}` is its domain. `reason` says why. protocol/specs/src/worker/messages.json, /logged/0/fields/domain. */
    public fun workerMessagesLoggedRefusedFieldsDomain(domain: String): String = domain

    /** A knowledge base in trouble, which the worker starts again: `{domain}` is its domain. `error` says what the trouble was, and `waitMs` how long it waits, in milliseconds. protocol/specs/src/worker/messages.json, /logged/1/fields/domain. */
    public fun workerMessagesLoggedTroubleFieldsDomain(domain: String): String = domain

    /** An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature asked for, and `structured` whether the answer is to be an array of objects. protocol/specs/src/worker/messages.json, /logged/2/fields/model. */
    public fun workerMessagesLoggedOllamaAskedFieldsModel(model: String): String = model

    /** An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature asked for, and `structured` whether the answer is to be an array of objects. protocol/specs/src/worker/messages.json, /logged/2/fields/promptLength. */
    public fun workerMessagesLoggedOllamaAskedFieldsPromptLength(promptLength: String): String = promptLength

    /** An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature asked for, and `structured` whether the answer is to be an array of objects. protocol/specs/src/worker/messages.json, /logged/2/fields/maxTokens. */
    public fun workerMessagesLoggedOllamaAskedFieldsMaxTokens(maxTokens: String): String = maxTokens

    /** An Ollama engine's answer that carries a `thinking` although it was asked with `think: false`, said once for the answer: `{model}` is the model, and `{thinkingChars}` the length of its `thinking` in code points, in decimal digits. protocol/specs/src/worker/messages.json, /logged/3/fields/model. */
    public fun workerMessagesLoggedOllamaThinkingFieldsModel(model: String): String = model

    /** An Ollama engine's answer that carries a `thinking` although it was asked with `think: false`, said once for the answer: `{model}` is the model, and `{thinkingChars}` the length of its `thinking` in code points, in decimal digits. protocol/specs/src/worker/messages.json, /logged/3/fields/thinkingChars. */
    public fun workerMessagesLoggedOllamaThinkingFieldsThinkingChars(thinkingChars: String): String = thinkingChars

    /** An Ollama engine's answer with no text (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length of its `thinking` in code points, or null where it carries none. protocol/specs/src/worker/messages.json, /logged/4/fields/model. */
    public fun workerMessagesLoggedOllamaEmptyFieldsModel(model: String): String = model

    /** An Ollama engine's answer with no text (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length of its `thinking` in code points, or null where it carries none. protocol/specs/src/worker/messages.json, /logged/4/fields/stopReason. */
    public fun workerMessagesLoggedOllamaEmptyFieldsStopReason(stopReason: String): String = stopReason

    /** An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. protocol/specs/src/worker/messages.json, /logged/5/fields/model. */
    public fun workerMessagesLoggedOllamaAnsweredFieldsModel(model: String): String = model

    /** An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. protocol/specs/src/worker/messages.json, /logged/5/fields/textLength. */
    public fun workerMessagesLoggedOllamaAnsweredFieldsTextLength(textLength: String): String = textLength

    /** An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. protocol/specs/src/worker/messages.json, /logged/5/fields/stopReason. */
    public fun workerMessagesLoggedOllamaAnsweredFieldsStopReason(stopReason: String): String = stopReason

    /** A generation of text on an engine of any provider but Ollama, before it is asked (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent. protocol/specs/src/worker/messages.json, /logged/6/fields/model. */
    public fun workerMessagesLoggedAskedFieldsModel(model: String): String = model

    /** A generation of text on an engine of any provider but Ollama, before it is asked (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent. protocol/specs/src/worker/messages.json, /logged/6/fields/promptLength. */
    public fun workerMessagesLoggedAskedFieldsPromptLength(promptLength: String): String = promptLength

    /** A generation of text on an engine of any provider but Ollama, before it is asked (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent. protocol/specs/src/worker/messages.json, /logged/6/fields/maxTokens. */
    public fun workerMessagesLoggedAskedFieldsMaxTokens(maxTokens: String): String = maxTokens

    /** A generation of an array of objects on an engine of any provider but Ollama, once its model is known to hold a reply to a schema (F13) and before it is asked (D20, D23): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent. protocol/specs/src/worker/messages.json, /logged/7/fields/model. */
    public fun workerMessagesLoggedAskedStructuredFieldsModel(model: String): String = model

    /** A generation of an array of objects on an engine of any provider but Ollama, once its model is known to hold a reply to a schema (F13) and before it is asked (D20, D23): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent. protocol/specs/src/worker/messages.json, /logged/7/fields/promptLength. */
    public fun workerMessagesLoggedAskedStructuredFieldsPromptLength(promptLength: String): String = promptLength

    /** A generation of an array of objects on an engine of any provider but Ollama, once its model is known to hold a reply to a schema (F13) and before it is asked (D20, D23): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent. protocol/specs/src/worker/messages.json, /logged/7/fields/maxTokens. */
    public fun workerMessagesLoggedAskedStructuredFieldsMaxTokens(maxTokens: String): String = maxTokens

    /** A generation of text answered, whether asked for as a stream or not, on an engine of any provider but Ollama: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none. protocol/specs/src/worker/messages.json, /logged/8/fields/model. */
    public fun workerMessagesLoggedAnsweredFieldsModel(model: String): String = model

    /** A generation of text answered, whether asked for as a stream or not, on an engine of any provider but Ollama: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none. protocol/specs/src/worker/messages.json, /logged/8/fields/textLength. */
    public fun workerMessagesLoggedAnsweredFieldsTextLength(textLength: String): String = textLength

    /** A generation of text answered, whether asked for as a stream or not, on an engine of any provider but Ollama: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none. protocol/specs/src/worker/messages.json, /logged/8/fields/stopReason. */
    public fun workerMessagesLoggedAnsweredFieldsStopReason(stopReason: String): String = stopReason

    /** A generation of an array of objects answered with one, on an engine of any provider but Ollama: `{model}` is the model, `{items}` how many objects it holds, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none. protocol/specs/src/worker/messages.json, /logged/9/fields/model. */
    public fun workerMessagesLoggedAnsweredStructuredFieldsModel(model: String): String = model

    /** A generation of an array of objects answered with one, on an engine of any provider but Ollama: `{model}` is the model, `{items}` how many objects it holds, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none. protocol/specs/src/worker/messages.json, /logged/9/fields/items. */
    public fun workerMessagesLoggedAnsweredStructuredFieldsItems(items: String): String = items

    /** A generation of an array of objects answered with one, on an engine of any provider but Ollama: `{model}` is the model, `{items}` how many objects it holds, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none. protocol/specs/src/worker/messages.json, /logged/9/fields/stopReason. */
    public fun workerMessagesLoggedAnsweredStructuredFieldsStopReason(stopReason: String): String = stopReason

    /** An Anthropic engine's answer with no text block, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `contentTypes` is the `type` of each block of its `content`, in order. protocol/specs/src/worker/messages.json, /logged/10/fields/model. */
    public fun workerMessagesLoggedAnthropicEmptyFieldsModel(model: String): String = model

    /** An Anthropic engine's answer with no text block, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `contentTypes` is the `type` of each block of its `content`, in order. protocol/specs/src/worker/messages.json, /logged/10/fields/stopReason. */
    public fun workerMessagesLoggedAnthropicEmptyFieldsStopReason(stopReason: String): String = stopReason

    /** A Google engine's answer with no text but the model's thoughts, or none (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thoughtsTokens` is the answer's `thoughtsTokenCount`, or null where it states none. protocol/specs/src/worker/messages.json, /logged/11/fields/model. */
    public fun workerMessagesLoggedGoogleEmptyFieldsModel(model: String): String = model

    /** A Google engine's answer with no text but the model's thoughts, or none (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thoughtsTokens` is the answer's `thoughtsTokenCount`, or null where it states none. protocol/specs/src/worker/messages.json, /logged/11/fields/stopReason. */
    public fun workerMessagesLoggedGoogleEmptyFieldsStopReason(stopReason: String): String = stopReason

    /** An OpenAI engine's answer with no final text, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `outputTypes` is the `type` of each item of its `output`, in order. protocol/specs/src/worker/messages.json, /logged/12/fields/model. */
    public fun workerMessagesLoggedOpenaiEmptyFieldsModel(model: String): String = model

    /** An OpenAI engine's answer with no final text, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `outputTypes` is the `type` of each item of its `output`, in order. protocol/specs/src/worker/messages.json, /logged/12/fields/stopReason. */
    public fun workerMessagesLoggedOpenaiEmptyFieldsStopReason(stopReason: String): String = stopReason

    /** A Together engine's answer with no `content`, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length of its `reasoning`, or of its `reasoning_content`, in code points, or null where it carries neither. protocol/specs/src/worker/messages.json, /logged/13/fields/model. */
    public fun workerMessagesLoggedTogetherEmptyFieldsModel(model: String): String = model

    /** A Together engine's answer with no `content`, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length of its `reasoning`, or of its `reasoning_content`, in code points, or null where it carries neither. protocol/specs/src/worker/messages.json, /logged/13/fields/stopReason. */
    public fun workerMessagesLoggedTogetherEmptyFieldsStopReason(stopReason: String): String = stopReason

    /** A Together engine's answer that carries a `reasoning` or a `reasoning_content` although it was asked with `reasoning.enabled` false, said once for the answer: `{model}` is the model, and `{thinkingChars}` its length in code points, in decimal digits. protocol/specs/src/worker/messages.json, /logged/14/fields/model. */
    public fun workerMessagesLoggedTogetherThinkingFieldsModel(model: String): String = model

    /** A Together engine's answer that carries a `reasoning` or a `reasoning_content` although it was asked with `reasoning.enabled` false, said once for the answer: `{model}` is the model, and `{thinkingChars}` its length in code points, in decimal digits. protocol/specs/src/worker/messages.json, /logged/14/fields/thinkingChars. */
    public fun workerMessagesLoggedTogetherThinkingFieldsThinkingChars(thinkingChars: String): String = thinkingChars

    /** A Together model whose entry in the model list states no context length, so that its window is the model catalogue's (WORKER-SERVICE.md M8): `{model}` is the model, and `{contextTokens}` that window, in decimal digits. protocol/specs/src/worker/messages.json, /logged/15/fields/model. */
    public fun workerMessagesLoggedTogetherWindowFieldsModel(model: String): String = model

    /** A Together model whose entry in the model list states no context length, so that its window is the model catalogue's (WORKER-SERVICE.md M8): `{model}` is the model, and `{contextTokens}` that window, in decimal digits. protocol/specs/src/worker/messages.json, /logged/15/fields/contextTokens. */
    public fun workerMessagesLoggedTogetherWindowFieldsContextTokens(contextTokens: String): String = contextTokens

    /** A generation the provider refused, once it is not to be asked again (`refused`): `{provider}` is the provider, `{model}` the model, `{status}` the status, in decimal digits, and `{message}` what `refused` fills its `{message}` with. protocol/specs/src/worker/messages.json, /logged/16/fields/provider. */
    public fun workerMessagesLoggedGenerationRefusedFieldsProvider(provider: String): String = provider

    /** A generation the provider refused, once it is not to be asked again (`refused`): `{provider}` is the provider, `{model}` the model, `{status}` the status, in decimal digits, and `{message}` what `refused` fills its `{message}` with. protocol/specs/src/worker/messages.json, /logged/16/fields/model. */
    public fun workerMessagesLoggedGenerationRefusedFieldsModel(model: String): String = model

    /** A generation the provider refused, once it is not to be asked again (`refused`): `{provider}` is the provider, `{model}` the model, `{status}` the status, in decimal digits, and `{message}` what `refused` fills its `{message}` with. protocol/specs/src/worker/messages.json, /logged/16/fields/status. */
    public fun workerMessagesLoggedGenerationRefusedFieldsStatus(status: String): String = status

    /** A generation the provider refused, once it is not to be asked again (`refused`): `{provider}` is the provider, `{model}` the model, `{status}` the status, in decimal digits, and `{message}` what `refused` fills its `{message}` with. protocol/specs/src/worker/messages.json, /logged/16/fields/said. */
    public fun workerMessagesLoggedGenerationRefusedFieldsSaid(message: String): String = message

    /** A generation that ended with no status and no whole answer, once it is not to be asked again (`generation-unanswered`): `{provider}` is the provider, and `{model}` the model. `reason` is the failure's words and those of what caused it. protocol/specs/src/worker/messages.json, /logged/17/fields/provider. */
    public fun workerMessagesLoggedGenerationUnansweredFieldsProvider(provider: String): String = provider

    /** A generation that ended with no status and no whole answer, once it is not to be asked again (`generation-unanswered`): `{provider}` is the provider, and `{model}` the model. `reason` is the failure's words and those of what caused it. protocol/specs/src/worker/messages.json, /logged/17/fields/model. */
    public fun workerMessagesLoggedGenerationUnansweredFieldsModel(model: String): String = model

    /** A generation the provider answered as failed (`generation-failed`): `{provider}` is the provider, `{model}` the model, and `{code}` the code it states, or `unknown` where it states none. protocol/specs/src/worker/messages.json, /logged/18/fields/provider. */
    public fun workerMessagesLoggedGenerationFailedFieldsProvider(provider: String): String = provider

    /** A generation the provider answered as failed (`generation-failed`): `{provider}` is the provider, `{model}` the model, and `{code}` the code it states, or `unknown` where it states none. protocol/specs/src/worker/messages.json, /logged/18/fields/model. */
    public fun workerMessagesLoggedGenerationFailedFieldsModel(model: String): String = model

    /** A generation the provider answered as failed (`generation-failed`): `{provider}` is the provider, `{model}` the model, and `{code}` the code it states, or `unknown` where it states none. protocol/specs/src/worker/messages.json, /logged/18/fields/code. */
    public fun workerMessagesLoggedGenerationFailedFieldsCode(code: String): String = code

    /** An answer given whole, and not as a stream, whose body is not a JSON object (`details`' `not-an-object`): `{provider}` is the provider, and `{model}` the model. protocol/specs/src/worker/messages.json, /logged/19/fields/provider. */
    public fun workerMessagesLoggedNotAnObjectFieldsProvider(provider: String): String = provider

    /** An answer given whole, and not as a stream, whose body is not a JSON object (`details`' `not-an-object`): `{provider}` is the provider, and `{model}` the model. protocol/specs/src/worker/messages.json, /logged/19/fields/model. */
    public fun workerMessagesLoggedNotAnObjectFieldsModel(model: String): String = model

    /** An answer that holds more than the one asked for (`details`' `several`): `{provider}` is the provider, `{model}` the model, `{stopReason}` why the model stopped, as `unreadable` says it, and `{count}` how many it holds, in decimal digits. protocol/specs/src/worker/messages.json, /logged/20/fields/provider. */
    public fun workerMessagesLoggedSeveralFieldsProvider(provider: String): String = provider

    /** An answer that holds more than the one asked for (`details`' `several`): `{provider}` is the provider, `{model}` the model, `{stopReason}` why the model stopped, as `unreadable` says it, and `{count}` how many it holds, in decimal digits. protocol/specs/src/worker/messages.json, /logged/20/fields/model. */
    public fun workerMessagesLoggedSeveralFieldsModel(model: String): String = model

    /** An answer that holds more than the one asked for (`details`' `several`): `{provider}` is the provider, `{model}` the model, `{stopReason}` why the model stopped, as `unreadable` says it, and `{count}` how many it holds, in decimal digits. protocol/specs/src/worker/messages.json, /logged/20/fields/stopReason. */
    public fun workerMessagesLoggedSeveralFieldsStopReason(stopReason: String): String = stopReason

    /** An answer that holds more than the one asked for (`details`' `several`): `{provider}` is the provider, `{model}` the model, `{stopReason}` why the model stopped, as `unreadable` says it, and `{count}` how many it holds, in decimal digits. protocol/specs/src/worker/messages.json, /logged/20/fields/answers. */
    public fun workerMessagesLoggedSeveralFieldsAnswers(count: String): String = count

    /** An answer the provider withheld (`withheld`): `{model}` is the model, and `{reason}` the provider's word for why, as `withheld` fills it. `category` is an Anthropic answer's `stop_details.category`, or null where it states none or is another provider's. protocol/specs/src/worker/messages.json, /logged/21/fields/model. */
    public fun workerMessagesLoggedWithheldFieldsModel(model: String): String = model

    /** An answer the provider withheld (`withheld`): `{model}` is the model, and `{reason}` the provider's word for why, as `withheld` fills it. `category` is an Anthropic answer's `stop_details.category`, or null where it states none or is another provider's. protocol/specs/src/worker/messages.json, /logged/21/fields/stopReason. */
    public fun workerMessagesLoggedWithheldFieldsStopReason(reason: String): String = reason

    /** An answer asked for as an array of objects that has a text and cannot be read as one (`unreadable`): `{model}` is the model, `{textLength}` the length of its text in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `reason` is the failure's words. protocol/specs/src/worker/messages.json, /logged/22/fields/model. */
    public fun workerMessagesLoggedUnreadableFieldsModel(model: String): String = model

    /** An answer asked for as an array of objects that has a text and cannot be read as one (`unreadable`): `{model}` is the model, `{textLength}` the length of its text in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `reason` is the failure's words. protocol/specs/src/worker/messages.json, /logged/22/fields/textLength. */
    public fun workerMessagesLoggedUnreadableFieldsTextLength(textLength: String): String = textLength

    /** An answer asked for as an array of objects that has a text and cannot be read as one (`unreadable`): `{model}` is the model, `{textLength}` the length of its text in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `reason` is the failure's words. protocol/specs/src/worker/messages.json, /logged/22/fields/stopReason. */
    public fun workerMessagesLoggedUnreadableFieldsStopReason(stopReason: String): String = stopReason

    /** An engine whose limits could not be learned, and are not stated (WORKER-SERVICE.md M3, LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its model. `reason` is the failure's words. protocol/specs/src/worker/messages.json, /logged/23/fields/engine. */
    public fun workerMessagesLoggedLimitsUnlearnedFieldsEngine(provider: String, model: String): String = provider + " " + model

    /** An engine left out of a limits answer because its limits were not learned in time (LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its model, and `{budgetMs}` is `inferenceLimitsTimeoutMs` of definitions/tables/client/timing.ml, in decimal digits. protocol/specs/src/worker/messages.json, /logged/24/fields/engine. */
    public fun workerMessagesLoggedLimitsLateFieldsEngine(provider: String, model: String): String = provider + " " + model

    /** An engine left out of a limits answer because its limits were not learned in time (LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its model, and `{budgetMs}` is `inferenceLimitsTimeoutMs` of definitions/tables/client/timing.ml, in decimal digits. protocol/specs/src/worker/messages.json, /logged/24/fields/budgetMs. */
    public fun workerMessagesLoggedLimitsLateFieldsBudgetMs(budgetMs: String): String = budgetMs

    /** Requests a service never read, because it fell behind the stream that carries them, where it answers limits (LIBRARIAN.md § Limits): `{missed}` is how many, in decimal digits. Which they were is not known, so none is answered, and each asker's own wait ends its request. protocol/specs/src/worker/messages.json, /logged/25/fields/missed. */
    public fun workerMessagesLoggedLimitsMissedFieldsMissed(missed: String): String = missed

    /** A limits answer the bus did not take, after which the service goes on answering: `{operation}` is the request's channel, `match:limits-requested` or `gather:limits-requested`. `error` is the failure's words. protocol/specs/src/worker/messages.json, /logged/26/fields/operation. */
    public fun workerMessagesLoggedLimitsUnsentFieldsOperation(operation: String): String = operation

    /** A PDF's source the compiler refused, handed back to the model (Y12): `{attempt}` is which repair it is, `1` or `2`. `error` is what the compiler said, or its first 500 code points. protocol/specs/src/worker/messages.json, /logged/27/fields/attempt. */
    public fun workerMessagesLoggedPdfRepairedFieldsAttempt(attempt: String): String = attempt

    /** A PDF whose source compiles, and does not with each claim's end marked, so that it is uploaded without its citations (Y13): `{citations}` is how many there were, in decimal digits. `error` is what the compiler said, or its first 500 code points. protocol/specs/src/worker/messages.json, /logged/28/fields/citations. */
    public fun workerMessagesLoggedCitationsUnmarkedFieldsCitations(citations: String): String = citations

    /** A citation of a PDF the compiler gives no point for (Y13): `{citedResourceId}` is the resource it cites. `exactPreview` is its claim, or the claim's first 80 code points. protocol/specs/src/worker/messages.json, /logged/29/fields/citedResourceId. */
    public fun workerMessagesLoggedCitationUnlandedFieldsCitedResourceId(citedResourceId: String): String = citedResourceId

    /** A PDF the job made whose text is not to be had, so that none of its citations is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there were, in decimal digits. `reason` says why: the decline's, or `other-content`, or the failure's words where the text could not be made, added or read. protocol/specs/src/worker/messages.json, /logged/30/fields/jobId. */
    public fun workerMessagesLoggedPdfTextAbsentFieldsJobId(jobId: String): String = jobId

    /** A PDF the job made whose text is not to be had, so that none of its citations is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there were, in decimal digits. `reason` says why: the decline's, or `other-content`, or the failure's words where the text could not be made, added or read. protocol/specs/src/worker/messages.json, /logged/30/fields/resourceId. */
    public fun workerMessagesLoggedPdfTextAbsentFieldsResourceId(resourceId: String): String = resourceId

    /** A PDF the job made whose text is not to be had, so that none of its citations is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there were, in decimal digits. `reason` says why: the decline's, or `other-content`, or the failure's words where the text could not be made, added or read. protocol/specs/src/worker/messages.json, /logged/30/fields/citations. */
    public fun workerMessagesLoggedPdfTextAbsentFieldsCitations(citations: String): String = citations

    /** A process that reads a file for its text ended before its answer was whole, or was ended, and is started again (WORKER-SERVICE.md W6): `{program}` is its program's name, `{jobId}` the job, and `{resourceId}` the resource. `error` is how it ended. protocol/specs/src/worker/messages.json, /logged/31/fields/program. */
    public fun workerMessagesLoggedReaderEndedFieldsProgram(program: String): String = program

    /** A process that reads a file for its text ended before its answer was whole, or was ended, and is started again (WORKER-SERVICE.md W6): `{program}` is its program's name, `{jobId}` the job, and `{resourceId}` the resource. `error` is how it ended. protocol/specs/src/worker/messages.json, /logged/31/fields/jobId. */
    public fun workerMessagesLoggedReaderEndedFieldsJobId(jobId: String): String = jobId

    /** A process that reads a file for its text ended before its answer was whole, or was ended, and is started again (WORKER-SERVICE.md W6): `{program}` is its program's name, `{jobId}` the job, and `{resourceId}` the resource. `error` is how it ended. protocol/specs/src/worker/messages.json, /logged/31/fields/resourceId. */
    public fun workerMessagesLoggedReaderEndedFieldsResourceId(resourceId: String): String = resourceId

    /** A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is the claim, or its first 80 code points. protocol/specs/src/worker/messages.json, /logged/32/fields/jobId. */
    public fun workerMessagesLoggedCitationUnfoundFieldsJobId(jobId: String): String = jobId

    /** A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is the claim, or its first 80 code points. protocol/specs/src/worker/messages.json, /logged/32/fields/resourceId. */
    public fun workerMessagesLoggedCitationUnfoundFieldsResourceId(resourceId: String): String = resourceId

    /** A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is the claim, or its first 80 code points. protocol/specs/src/worker/messages.json, /logged/32/fields/citedResourceId. */
    public fun workerMessagesLoggedCitationUnfoundFieldsCitedResourceId(citedResourceId: String): String = citedResourceId

    /** A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is the claim, or its first 80 code points. protocol/specs/src/worker/messages.json, /logged/32/fields/landedPage. */
    public fun workerMessagesLoggedCitationUnfoundFieldsLandedPage(landedPage: String): String = landedPage

    /** A claim, or a list of the workers, refused for any reason but `none-pending` (P3): `{domain}` is the knowledge base's domain. `code` is the refusal's code as the SDK says it, or null where the refusal was the worker's own, and `refusal` what it said. protocol/specs/src/worker/messages.json, /logged/33/fields/domain. */
    public fun workerMessagesLoggedClaimDeclinedFieldsDomain(domain: String): String = domain

    /** A stop asked for of the job an engine holds, as the engine hears of it (Q4): `{jobId}` is the job. protocol/specs/src/worker/messages.json, /logged/34/fields/jobId. */
    public fun workerMessagesLoggedCancelRequestedFieldsJobId(jobId: String): String = jobId

    /** What stopped a job's work, or the settling of it (F1): `{jobId}` is the job. `error` is the failure's words, and `failureClass` its class, or null where it has none. protocol/specs/src/worker/messages.json, /logged/35/fields/jobId. */
    public fun workerMessagesLoggedJobFailedFieldsJobId(jobId: String): String = jobId

    /** An end of a job that the dispatcher did not take, or that nobody answered while the client was open (F1): `{jobId}` is the job. `error` is why, in words. protocol/specs/src/worker/messages.json, /logged/36/fields/jobId. */
    public fun workerMessagesLoggedFailureUnsentFieldsJobId(jobId: String): String = jobId

    /** A generation ended because it was not answered in its time (F9): `{provider}` is the engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal digits. protocol/specs/src/worker/messages.json, /logged/37/fields/provider. */
    public fun workerMessagesLoggedGenerationOutOfTimeFieldsProvider(provider: String): String = provider

    /** A generation ended because it was not answered in its time (F9): `{provider}` is the engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal digits. protocol/specs/src/worker/messages.json, /logged/37/fields/model. */
    public fun workerMessagesLoggedGenerationOutOfTimeFieldsModel(model: String): String = model

    /** A generation ended because it was not answered in its time (F9): `{provider}` is the engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal digits. protocol/specs/src/worker/messages.json, /logged/37/fields/label. */
    public fun workerMessagesLoggedGenerationOutOfTimeFieldsLabel(provider: String, model: String): String = provider + ":" + model

    /** A generation ended because it was not answered in its time (F9): `{provider}` is the engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal digits. protocol/specs/src/worker/messages.json, /logged/37/fields/boundMs. */
    public fun workerMessagesLoggedGenerationOutOfTimeFieldsBoundMs(boundMs: String): String = boundMs

    /** A piece that is asked about again in halves (F6, F7): `{depth}` is how many halvings make a half, `1` for a half of a piece of the text, `{pieceChars}` the piece's length in code points, and `{size}` the size its halves are cut at, in tokens, each in decimal digits. `error` is why, in words. protocol/specs/src/worker/messages.json, /logged/38/fields/depth. */
    public fun workerMessagesLoggedPieceHalvedFieldsDepth(depth: String): String = depth

    /** A piece that is asked about again in halves (F6, F7): `{depth}` is how many halvings make a half, `1` for a half of a piece of the text, `{pieceChars}` the piece's length in code points, and `{size}` the size its halves are cut at, in tokens, each in decimal digits. `error` is why, in words. protocol/specs/src/worker/messages.json, /logged/38/fields/pieceChars. */
    public fun workerMessagesLoggedPieceHalvedFieldsPieceChars(pieceChars: String): String = pieceChars

    /** A piece that is asked about again in halves (F6, F7): `{depth}` is how many halvings make a half, `1` for a half of a piece of the text, `{pieceChars}` the piece's length in code points, and `{size}` the size its halves are cut at, in tokens, each in decimal digits. `error` is why, in words. protocol/specs/src/worker/messages.json, /logged/38/fields/nextChunkSizeTokens. */
    public fun workerMessagesLoggedPieceHalvedFieldsNextChunkSizeTokens(size: String): String = size

    /** A piece that cannot be cut smaller, whose answer was cut off and which is asked about once more (F5): `{pieceChars}` is its length in code points, and `{pieceTokens}` its tokens (D3), each in decimal digits. `error` is why, in words. protocol/specs/src/worker/messages.json, /logged/39/fields/pieceChars. */
    public fun workerMessagesLoggedPieceAskedAgainFieldsPieceChars(pieceChars: String): String = pieceChars

    /** A piece that cannot be cut smaller, whose answer was cut off and which is asked about once more (F5): `{pieceChars}` is its length in code points, and `{pieceTokens}` its tokens (D3), each in decimal digits. `error` is why, in words. protocol/specs/src/worker/messages.json, /logged/39/fields/pieceTokens. */
    public fun workerMessagesLoggedPieceAskedAgainFieldsPieceTokens(pieceTokens: String): String = pieceTokens

    /** A piece that cannot be cut smaller, whose extraction is taken to have missed mentions and is kept all the same (K5): `{pieceChars}` is its length in code points, `{pieceTokens}` its tokens (D3), and `{mentions}` how many mentions it found, each in decimal digits. `error` says what was found and what was counted. protocol/specs/src/worker/messages.json, /logged/40/fields/pieceChars. */
    public fun workerMessagesLoggedPieceKeptFieldsPieceChars(pieceChars: String): String = pieceChars

    /** A piece that cannot be cut smaller, whose extraction is taken to have missed mentions and is kept all the same (K5): `{pieceChars}` is its length in code points, `{pieceTokens}` its tokens (D3), and `{mentions}` how many mentions it found, each in decimal digits. `error` says what was found and what was counted. protocol/specs/src/worker/messages.json, /logged/40/fields/pieceTokens. */
    public fun workerMessagesLoggedPieceKeptFieldsPieceTokens(pieceTokens: String): String = pieceTokens

    /** A piece that cannot be cut smaller, whose extraction is taken to have missed mentions and is kept all the same (K5): `{pieceChars}` is its length in code points, `{pieceTokens}` its tokens (D3), and `{mentions}` how many mentions it found, each in decimal digits. `error` says what was found and what was counted. protocol/specs/src/worker/messages.json, /logged/40/fields/salvaged. */
    public fun workerMessagesLoggedPieceKeptFieldsSalvaged(mentions: String): String = mentions

    /** An entity type of a linking job, before its first piece is asked about (K4): `{entityType}` is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer is given (D3, D21), each number in decimal digits. protocol/specs/src/worker/messages.json, /logged/41/fields/entityTypes. */
    public fun workerMessagesLoggedExtractionAskedFieldsEntityTypes(entityType: String): String = entityType

    /** An entity type of a linking job, before its first piece is asked about (K4): `{entityType}` is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer is given (D3, D21), each number in decimal digits. protocol/specs/src/worker/messages.json, /logged/41/fields/chars. */
    public fun workerMessagesLoggedExtractionAskedFieldsChars(textLength: String): String = textLength

    /** An entity type of a linking job, before its first piece is asked about (K4): `{entityType}` is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer is given (D3, D21), each number in decimal digits. protocol/specs/src/worker/messages.json, /logged/41/fields/openingChunkSizeTokens. */
    public fun workerMessagesLoggedExtractionAskedFieldsOpeningChunkSizeTokens(size: String): String = size

    /** An entity type of a linking job, before its first piece is asked about (K4): `{entityType}` is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer is given (D3, D21), each number in decimal digits. protocol/specs/src/worker/messages.json, /logged/41/fields/ceilingChunkSizeTokens. */
    public fun workerMessagesLoggedExtractionAskedFieldsCeilingChunkSizeTokens(ceiling: String): String = ceiling

    /** An entity type of a linking job, before its first piece is asked about (K4): `{entityType}` is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer is given (D3, D21), each number in decimal digits. protocol/specs/src/worker/messages.json, /logged/41/fields/outputBudget. */
    public fun workerMessagesLoggedExtractionAskedFieldsOutputBudget(output: String): String = output

    /** An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and `{items}` how many elements the answer holds, each in decimal digits, and each length and place in code points. protocol/specs/src/worker/messages.json, /logged/42/fields/at. */
    public fun workerMessagesLoggedExtractionAnsweredFieldsAt(at: String): String = at

    /** An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and `{items}` how many elements the answer holds, each in decimal digits, and each length and place in code points. protocol/specs/src/worker/messages.json, /logged/42/fields/totalChars. */
    public fun workerMessagesLoggedExtractionAnsweredFieldsTotalChars(textLength: String): String = textLength

    /** An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and `{items}` how many elements the answer holds, each in decimal digits, and each length and place in code points. protocol/specs/src/worker/messages.json, /logged/42/fields/chunkSizeTokens. */
    public fun workerMessagesLoggedExtractionAnsweredFieldsChunkSizeTokens(size: String): String = size

    /** An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and `{items}` how many elements the answer holds, each in decimal digits, and each length and place in code points. protocol/specs/src/worker/messages.json, /logged/42/fields/pieceChars. */
    public fun workerMessagesLoggedExtractionAnsweredFieldsPieceChars(pieceChars: String): String = pieceChars

    /** An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and `{items}` how many elements the answer holds, each in decimal digits, and each length and place in code points. protocol/specs/src/worker/messages.json, /logged/42/fields/items. */
    public fun workerMessagesLoggedExtractionAnsweredFieldsItems(items: String): String = items

    /** A count that failed, and so checked nothing (K6): `{pieceChars}` is the length of its piece in code points, in decimal digits. `error` is why, in words. protocol/specs/src/worker/messages.json, /logged/43/fields/pieceChars. */
    public fun workerMessagesLoggedCountFailedFieldsPieceChars(pieceChars: String): String = pieceChars

    /** A count whose answer answers no count, and so checked nothing (K6): `{pieceChars}` is the length of its piece in code points, and `{elements}` how many elements the answer holds, each in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. protocol/specs/src/worker/messages.json, /logged/44/fields/pieceChars. */
    public fun workerMessagesLoggedCountUnansweredFieldsPieceChars(pieceChars: String): String = pieceChars

    /** A count whose answer answers no count, and so checked nothing (K6): `{pieceChars}` is the length of its piece in code points, and `{elements}` how many elements the answer holds, each in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. protocol/specs/src/worker/messages.json, /logged/44/fields/stopReason. */
    public fun workerMessagesLoggedCountUnansweredFieldsStopReason(stopReason: String): String = stopReason

    /** A count whose answer answers no count, and so checked nothing (K6): `{pieceChars}` is the length of its piece in code points, and `{elements}` how many elements the answer holds, each in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. protocol/specs/src/worker/messages.json, /logged/44/fields/elements. */
    public fun workerMessagesLoggedCountUnansweredFieldsElements(elements: String): String = elements

    /** A commenting or a tagging job's answer, read (D8): `{motivation}` is the job's motivation, `{proposals}` how many of the answer's elements are proposals, and `{elements}` how many it holds, each number in decimal digits. protocol/specs/src/worker/messages.json, /logged/45/fields/motivation. */
    public fun workerMessagesLoggedProposalsReadFieldsMotivation(motivation: String): String = motivation

    /** A commenting or a tagging job's answer, read (D8): `{motivation}` is the job's motivation, `{proposals}` how many of the answer's elements are proposals, and `{elements}` how many it holds, each number in decimal digits. protocol/specs/src/worker/messages.json, /logged/45/fields/proposals. */
    public fun workerMessagesLoggedProposalsReadFieldsProposals(proposals: String): String = proposals

    /** A commenting or a tagging job's answer, read (D8): `{motivation}` is the job's motivation, `{proposals}` how many of the answer's elements are proposals, and `{elements}` how many it holds, each number in decimal digits. protocol/specs/src/worker/messages.json, /logged/45/fields/elements. */
    public fun workerMessagesLoggedProposalsReadFieldsElements(elements: String): String = elements

    /** A mention of another entity type than the one asked for (K4): `{exact}` is its text as the model quoted it, and `{entityType}` the type the model gave it. protocol/specs/src/worker/messages.json, /logged/47/fields/text. */
    public fun workerMessagesLoggedMentionOfAnotherTypeFieldsText(exact: String): String = exact

    /** A mention of another entity type than the one asked for (K4): `{exact}` is its text as the model quoted it, and `{entityType}` the type the model gave it. protocol/specs/src/worker/messages.json, /logged/47/fields/entityType. */
    public fun workerMessagesLoggedMentionOfAnotherTypeFieldsEntityType(entityType: String): String = entityType

    /** A mention whose text is nowhere in the resource (D8): `{exact}` is its text as the model quoted it, and `{entityType}` its type. protocol/specs/src/worker/messages.json, /logged/48/fields/text. */
    public fun workerMessagesLoggedMentionUnfoundFieldsText(exact: String): String = exact

    /** A mention whose text is nowhere in the resource (D8): `{exact}` is its text as the model quoted it, and `{entityType}` its type. protocol/specs/src/worker/messages.json, /logged/48/fields/entityType. */
    public fun workerMessagesLoggedMentionUnfoundFieldsEntityType(entityType: String): String = entityType

    /** A proposal of a highlighting, a commenting or an assessing job whose text is nowhere in the resource (D8): `{motivation}` is the job's motivation, and `{exact}` the text as the model quoted it. protocol/specs/src/worker/messages.json, /logged/49/fields/motivation. */
    public fun workerMessagesLoggedProposalUnfoundFieldsMotivation(motivation: String): String = motivation

    /** A proposal of a highlighting, a commenting or an assessing job whose text is nowhere in the resource (D8): `{motivation}` is the job's motivation, and `{exact}` the text as the model quoted it. protocol/specs/src/worker/messages.json, /logged/49/fields/text. */
    public fun workerMessagesLoggedProposalUnfoundFieldsText(exact: String): String = exact

    /** A proposal of a tagging job whose text is nowhere in the resource (D8): `{category}` is the category asked for, and `{exact}` the text as the model quoted it. protocol/specs/src/worker/messages.json, /logged/50/fields/motivation. */
    public fun workerMessagesLoggedTagUnfoundFieldsMotivation(): String = "tagging"

    /** A proposal of a tagging job whose text is nowhere in the resource (D8): `{category}` is the category asked for, and `{exact}` the text as the model quoted it. protocol/specs/src/worker/messages.json, /logged/50/fields/category. */
    public fun workerMessagesLoggedTagUnfoundFieldsCategory(category: String): String = category

    /** A proposal of a tagging job whose text is nowhere in the resource (D8): `{category}` is the category asked for, and `{exact}` the text as the model quoted it. protocol/specs/src/worker/messages.json, /logged/50/fields/text. */
    public fun workerMessagesLoggedTagUnfoundFieldsText(exact: String): String = exact

    /** A span whose place may not be the one the model meant (D8): `{label}` is what it is, as `xynolog.detection.anchors` counts it under `detection.label` (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as the model quoted it, and `{anchorMethod}` how its place was found, `first-of-many` or `fuzzy-match` (definitions/tables/annotations/reconcile_cases.ml). protocol/specs/src/worker/messages.json, /logged/51/fields/label. */
    public fun workerMessagesLoggedAnchoredInDoubtFieldsLabel(label: String): String = label

    /** A span whose place may not be the one the model meant (D8): `{label}` is what it is, as `xynolog.detection.anchors` counts it under `detection.label` (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as the model quoted it, and `{anchorMethod}` how its place was found, `first-of-many` or `fuzzy-match` (definitions/tables/annotations/reconcile_cases.ml). protocol/specs/src/worker/messages.json, /logged/51/fields/text. */
    public fun workerMessagesLoggedAnchoredInDoubtFieldsText(exact: String): String = exact

    /** A span whose place may not be the one the model meant (D8): `{label}` is what it is, as `xynolog.detection.anchors` counts it under `detection.label` (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as the model quoted it, and `{anchorMethod}` how its place was found, `first-of-many` or `fuzzy-match` (definitions/tables/annotations/reconcile_cases.ml). protocol/specs/src/worker/messages.json, /logged/51/fields/anchorMethod. */
    public fun workerMessagesLoggedAnchoredInDoubtFieldsAnchorMethod(anchorMethod: String): String = anchorMethod

    /** A yield job whose `task` is none of the `tasks` of definitions/tables/worker/generation_choices.ml, and is the instruction its prompt gives, as it is written (Y2): `{task}` is the task. protocol/specs/src/worker/messages.json, /logged/52/fields/task. */
    public fun workerMessagesLoggedTaskUnknownFieldsTask(task: String): String = task

    /** A yield job whose `structure` is not empty and none of the `structures` of definitions/tables/worker/generation_choices.ml, and is what its prompt asks the document to be organized as, as it is written (Y2): `{structure}` is the structure. protocol/specs/src/worker/messages.json, /logged/53/fields/structure. */
    public fun workerMessagesLoggedStructureUnknownFieldsStructure(structure: String): String = structure

    /** A citation of a resource the context did not show (Y4): `{resourceId}` is the id the model wrote. protocol/specs/src/worker/messages.json, /logged/54/fields/resourceId. */
    public fun workerMessagesLoggedCitationUnshownFieldsResourceId(resourceId: String): String = resourceId

    /** A citation of a resource the context showed, by an annotation it did not (Y4): `{resourceId}` is the resource, and `{annotationId}` the annotation's id as the model wrote it. protocol/specs/src/worker/messages.json, /logged/55/fields/resourceId. */
    public fun workerMessagesLoggedCitationAnnotationUnshownFieldsResourceId(resourceId: String): String = resourceId

    /** A citation of a resource the context showed, by an annotation it did not (Y4): `{resourceId}` is the resource, and `{annotationId}` the annotation's id as the model wrote it. protocol/specs/src/worker/messages.json, /logged/55/fields/annotationId. */
    public fun workerMessagesLoggedCitationAnnotationUnshownFieldsAnnotationId(annotationId: String): String = annotationId

    /** A mark without a claim whose source the context named only by its id (Y4): `{resourceId}` is the source. protocol/specs/src/worker/messages.json, /logged/56/fields/resourceId. */
    public fun workerMessagesLoggedCitationUnnamedFieldsResourceId(resourceId: String): String = resourceId

    /** A citation that comes to the annotation another of the document's citations made, as where a claim names one source twice (Y7): `{resourceId}` is the resource it cites. protocol/specs/src/worker/messages.json, /logged/57/fields/resourceId. */
    public fun workerMessagesLoggedCitationRepeatedFieldsResourceId(resourceId: String): String = resourceId

    /** A citation of an annotation that was not to be read when the citations were made, so that its body names the cited resource alone (Y7): `{resourceId}` is the resource, and `{annotationId}` the annotation. `reason` is the failure's words. protocol/specs/src/worker/messages.json, /logged/58/fields/resourceId. */
    public fun workerMessagesLoggedCitationPassageUnreadFieldsResourceId(resourceId: String): String = resourceId

    /** A citation of an annotation that was not to be read when the citations were made, so that its body names the cited resource alone (Y7): `{resourceId}` is the resource, and `{annotationId}` the annotation. `reason` is the failure's words. protocol/specs/src/worker/messages.json, /logged/58/fields/annotationId. */
    public fun workerMessagesLoggedCitationPassageUnreadFieldsAnnotationId(annotationId: String): String = annotationId

    /** A document whose `storageUri` does not end in its media type's `extension` (definitions/tables/media_types/registry.ml), in capital letters or small (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}` the document's media type, and `{extension}` that extension. protocol/specs/src/worker/messages.json, /logged/59/fields/jobId. */
    public fun workerMessagesLoggedExtensionOfAnotherFormatFieldsJobId(jobId: String): String = jobId

    /** A document whose `storageUri` does not end in its media type's `extension` (definitions/tables/media_types/registry.ml), in capital letters or small (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}` the document's media type, and `{extension}` that extension. protocol/specs/src/worker/messages.json, /logged/59/fields/storageUri. */
    public fun workerMessagesLoggedExtensionOfAnotherFormatFieldsStorageUri(storageUri: String): String = storageUri

    /** A document whose `storageUri` does not end in its media type's `extension` (definitions/tables/media_types/registry.ml), in capital letters or small (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}` the document's media type, and `{extension}` that extension. protocol/specs/src/worker/messages.json, /logged/59/fields/format. */
    public fun workerMessagesLoggedExtensionOfAnotherFormatFieldsFormat(mediaType: String): String = mediaType

    /** A document whose `storageUri` does not end in its media type's `extension` (definitions/tables/media_types/registry.ml), in capital letters or small (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}` the document's media type, and `{extension}` that extension. protocol/specs/src/worker/messages.json, /logged/59/fields/expectedExtension. */
    public fun workerMessagesLoggedExtensionOfAnotherFormatFieldsExpectedExtension(extension: String): String = extension
}
