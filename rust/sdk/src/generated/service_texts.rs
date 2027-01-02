// Generated from the services' tables of protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/service_texts/rust.ml)
/// Each kind of derived file, by its name. One kind of file the Archivist makes of the record and can make again, as definitions/tables/archivist/derived.ml lists them. Each is JSON indented by two spaces. Its whole path from the state directory, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/derived.json, /files/view/path.
pub fn archivist_derived_files_view_path(shard: &str, resource_id: &str) -> String {
    ["resources/", shard, "/", resource_id, ".json"].concat()
}

/// Each kind of derived file, by its name. One kind of file the Archivist makes of the record and can make again, as definitions/tables/archivist/derived.ml lists them. Each is JSON indented by two spaces. Its whole path from the state directory, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/derived.json, /files/storageUri/path.
pub fn archivist_derived_files_storage_uri_path(shard: &str, uri_hash: &str) -> String {
    ["projections/storage-uri/", shard, "/", uri_hash, ".json"].concat()
}

/// Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/layout.json, /files/inference/path.
pub fn archivist_layout_files_inference_path(inference_name: &str) -> String {
    [".xyno/stack/inference/", inference_name, ".yaml"].concat()
}

/// Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/layout.json, /files/resourceEvents/path.
pub fn archivist_layout_files_resource_events_path(
    shard: &str,
    resource_id: &str,
    event_file: &str,
) -> String {
    [".xyno/resources/", shard, "/", resource_id, "/", event_file].concat()
}

/// Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/layout.json, /files/vocabularyEvents/path.
pub fn archivist_layout_files_vocabulary_events_path(event_file: &str) -> String {
    [".xyno/vocabulary/", event_file].concat()
}

/// Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/layout.json, /files/principalEvents/path.
pub fn archivist_layout_files_principal_events_path(
    shard: &str,
    did_hash: &str,
    event_file: &str,
) -> String {
    [".xyno/principals/", shard, "/", did_hash, "/", event_file].concat()
}

/// Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/layout.json, /files/conversationEvents/path.
pub fn archivist_layout_files_conversation_events_path(
    shard: &str,
    conversation_id: &str,
    event_file: &str,
) -> String {
    [
        ".xyno/conversations/",
        shard,
        "/",
        conversation_id,
        "/",
        event_file,
    ]
    .concat()
}

/// Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/layout.json, /files/message/path.
pub fn archivist_layout_files_message_path(
    shard: &str,
    conversation_id: &str,
    resource_id: &str,
) -> String {
    [
        ".xyno/conversations/",
        shard,
        "/",
        conversation_id,
        "/",
        resource_id,
    ]
    .concat()
}

/// Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/layout.json, /files/givenText/path.
pub fn archivist_layout_files_given_text_path(content_checksum: &str) -> String {
    [".xyno/conversations/given/", content_checksum].concat()
}

/// Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. One kind of file in a knowledge base's folder, as `files` in definitions/tables/archivist/layout.ml lists them: where a file of the kind is, what it holds, who writes it, and whether it may change. Its whole path from the root of the working tree, `/`-separated. What fills each part in braces is in the table's `holes`.
///
/// protocol/specs/src/archivist/layout.json, /files/anchoredText/path.
pub fn archivist_layout_files_anchored_text_path(
    shard: &str,
    resource_id: &str,
    content_checksum: &str,
) -> String {
    [
        ".xyno/resources/",
        shard,
        "/",
        resource_id,
        "/",
        content_checksum,
        ".json",
    ]
    .concat()
}

/// Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A resource's stream. The stream's name: what follows the knowledge base's DID and a `/` in a link to what it is of.
///
/// protocol/specs/src/archivist/layout.json, /streams/resource/name.
pub fn archivist_layout_streams_resource_name(resource_id: &str) -> String {
    ["resources/", resource_id].concat()
}

/// Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A resource's stream. Its directory, from the root of the working tree.
///
/// protocol/specs/src/archivist/layout.json, /streams/resource/directory.
pub fn archivist_layout_streams_resource_directory(shard: &str, resource_id: &str) -> String {
    [".xyno/resources/", shard, "/", resource_id].concat()
}

/// Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A person's stream, or an agent's. The stream's name, as a resource's is.
///
/// protocol/specs/src/archivist/layout.json, /streams/principal/name.
pub fn archivist_layout_streams_principal_name(principal_did: &str) -> String {
    ["principals/", principal_did].concat()
}

/// Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A person's stream, or an agent's. Its directory, from the root of the working tree.
///
/// protocol/specs/src/archivist/layout.json, /streams/principal/directory.
pub fn archivist_layout_streams_principal_directory(shard: &str, did_hash: &str) -> String {
    [".xyno/principals/", shard, "/", did_hash].concat()
}

/// Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A conversation's stream. Its directory also holds the files of the conversation's messages, each named by its resource's id, which is no event file's name. The stream's name, as a resource's is.
///
/// protocol/specs/src/archivist/layout.json, /streams/conversation/name.
pub fn archivist_layout_streams_conversation_name(conversation_id: &str) -> String {
    ["conversations/", conversation_id].concat()
}

/// Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. A conversation's stream. Its directory also holds the files of the conversation's messages, each named by its resource's id, which is no event file's name. Its directory, from the root of the working tree.
///
/// protocol/specs/src/archivist/layout.json, /streams/conversation/directory.
pub fn archivist_layout_streams_conversation_directory(
    shard: &str,
    conversation_id: &str,
) -> String {
    [".xyno/conversations/", shard, "/", conversation_id].concat()
}

/// The files of a stream. A file's name, `{number}` its number in `digits` decimal digits.
///
/// protocol/specs/src/archivist/layout.json, /eventFile/name.
pub fn archivist_layout_event_file_name(number: u64) -> String {
    ["events-", &format!("{number:06}"), ".jsonl"].concat()
}

/// The working tree commits no project file, so it declares no `site.domain` (step 3).
///
/// protocol/specs/src/archivist/messages.json, /boot/0/refusal.
pub fn archivist_messages_boot_no_project_file() -> String {
    [
        "The knowledge base commits no .xyno/config.yaml, so declares no ",
        "site.domain: it is the identity this knowledge base acts under, ",
        "and the audience it accepts tokens for",
    ]
    .concat()
}

/// The tree holds an event file, one named as `eventFile` in definitions/tables/archivist/layout.ml says, somewhere in the knowledge base's folder where no stream is (step 3): `{root}` is the document's `root`, and `{file}` the file's path from it, `/`-separated. Of several, any one is named.
///
/// protocol/specs/src/archivist/messages.json, /boot/1/refusal.
pub fn archivist_messages_boot_misplaced_events(root: &str, file: &str) -> String {
    [
        "The knowledge base at ",
        root,
        " holds events where no log is kept, in ",
        file,
        ". Nothing was changed. Move that log to its place, or delete ",
        "it, and start again.",
    ]
    .concat()
}

/// The project file says `git.sync` is true, and git cannot be run in the root or says it is not inside a work tree (step 6): `{root}` is the document's `root`, and `{why}` git's or the system's reason, which varies.
///
/// protocol/specs/src/archivist/messages.json, /boot/2/refusal.
pub fn archivist_messages_boot_not_a_checkout(root: &str, why: &str) -> String {
    [
        "The knowledge base's project file says git.sync is true, and ",
        root,
        " is not a git checkout (",
        why,
        "). Make it one (git init), or set git.sync to false.",
    ]
    .concat()
}

/// The gateway does not answer its protected-resource metadata (step 5): `{gateway}` is the document's `gatewayUrl`, and `{reason}` why, which varies.
///
/// protocol/specs/src/archivist/messages.json, /boot/3/refusal.
pub fn archivist_messages_boot_gateway_silent(gateway: &str, reason: &str) -> String {
    [
        "The gateway at ",
        gateway,
        " did not say which knowledge base it serves ",
        "(/.well-known/oauth-protected-resource): ",
        reason,
    ]
    .concat()
}

/// The gateway serves another knowledge base than the tree (step 5): `{gateway}` is the document's `gatewayUrl`, `{served}` the `resource` its metadata names, `{root}` the document's `root`, `{tree}` the tree's audience (`https://<domain>`, each `:` written `/`), and `{did}` the tree's DID.
///
/// protocol/specs/src/archivist/messages.json, /boot/4/refusal.
pub fn archivist_messages_boot_gateway_elsewhere(
    gateway: &str,
    served: &str,
    root: &str,
    tree: &str,
    did: &str,
) -> String {
    [
        "The gateway at ",
        gateway,
        " serves ",
        served,
        ", and the tree at ",
        root,
        " is ",
        tree,
        " (",
        did,
        ")",
    ]
    .concat()
}

/// A reply whose JSON is larger than a bus message may be: `{bytes}` is its size in bytes, and `{maxBodyBytes}` `POST /bus/emit`'s `x-xynolog-limits.maxBodyBytes` in the gateway's API.
///
/// protocol/specs/src/archivist/messages.json, /unsent/0/message.
pub fn archivist_messages_unsent_too_large(bytes: &str, max_body_bytes: &str) -> String {
    [
        "The answer could not be sent: it is ",
        bytes,
        " bytes, and a bus message may be ",
        max_body_bytes,
    ]
    .concat()
}

/// Any other reply that cannot be sent, once the transport gives up, but a `mark:commit-ok`, which is logged and not answered (ARCHIVIST.md § Commands): `{why}` is why, which varies.
///
/// protocol/specs/src/archivist/messages.json, /unsent/1/message.
pub fn archivist_messages_unsent_not_sent(why: &str) -> String {
    ["The answer could not be sent: ", why].concat()
}

/// A command that has one of `jobId` and `attempt` and not the other.
///
/// protocol/specs/src/archivist/messages.json, /refusals/0/message.
pub fn archivist_messages_refusals_job_half_cited(channel: &str) -> String {
    [
        channel,
        " refused: a write for a job names both `jobId` and `attempt`",
    ]
    .concat()
}

/// A command citing a job that the log of the resource it is checked against holds no `job:assigned` of, and that did not make the resource: `{jobId}` is the cited job, and `{resourceId}` that resource.
///
/// protocol/specs/src/archivist/messages.json, /refusals/1/message.
pub fn archivist_messages_refusals_unassigned_job(
    channel: &str,
    job_id: &str,
    resource_id: &str,
) -> String {
    [
        channel,
        " refused: cites job ",
        job_id,
        ", but the log of ",
        resource_id,
        " holds no assignment of it, and the job did not make it",
    ]
    .concat()
}

/// A command citing a job that its sender was not the last to take: `{jobId}` is the cited job, `{holder}` the `holder` of its last `job:assigned`, and `{writer}` the command's sender.
///
/// protocol/specs/src/archivist/messages.json, /refusals/2/message.
pub fn archivist_messages_refusals_not_the_holder(
    channel: &str,
    job_id: &str,
    holder: &str,
    writer: &str,
) -> String {
    [
        channel,
        " refused: job ",
        job_id,
        "'s recorded holder is ",
        holder,
        ", not the writer ",
        writer,
    ]
    .concat()
}

/// A command citing an attempt of its sender's that is not the job's last, or is over: `{attempt}` is the attempt, and `{jobId}` the cited job.
///
/// protocol/specs/src/archivist/messages.json, /refusals/3/message.
pub fn archivist_messages_refusals_attempt_not_open(
    channel: &str,
    attempt: &str,
    job_id: &str,
) -> String {
    [
        channel,
        " refused: attempt ",
        attempt,
        " of job ",
        job_id,
        " is not open",
    ]
    .concat()
}

/// A command that writes what the cited job is not for (ARCHIVIST.md § What a job is for): `{jobId}` is the cited job, and `{resourceId}` the resource the command writes on, or, for `yield:create`, names in `generatedFrom`.
///
/// protocol/specs/src/archivist/messages.json, /refusals/4/message.
pub fn archivist_messages_refusals_job_not_for_this(
    channel: &str,
    job_id: &str,
    resource_id: &str,
) -> String {
    [
        channel,
        " refused: job ",
        job_id,
        " does not ask for this of ",
        resource_id,
    ]
    .concat()
}

/// A command citing a job that has made its resource, and that would record another than the one there: `{jobId}` is the cited job, and `{resourceId}` the resource it made.
///
/// protocol/specs/src/archivist/messages.json, /refusals/5/message.
pub fn archivist_messages_refusals_job_made_another(
    channel: &str,
    job_id: &str,
    resource_id: &str,
) -> String {
    [
        channel,
        " refused: job ",
        job_id,
        " has made ",
        resource_id,
        ", from other fields or other content",
    ]
    .concat()
}

/// An annotation whose target is not the resource the command names: `{source}` is the target's, and `{resourceId}` the command's.
///
/// protocol/specs/src/archivist/messages.json, /refusals/6/message.
pub fn archivist_messages_refusals_annotation_elsewhere(
    channel: &str,
    source: &str,
    resource_id: &str,
) -> String {
    [
        channel,
        " refused: an annotation is recorded on the resource it targets, ",
        source,
        ", and not on ",
        resource_id,
    ]
    .concat()
}

/// A `yield:create` that cites a job and names no `generatedFrom.resourceId`.
///
/// protocol/specs/src/archivist/messages.json, /refusals/7/message.
pub fn archivist_messages_refusals_sourceless_create() -> String {
    [
        "yield:create refused: a create citing a job must name the ",
        "source resource its job was assigned on ",
        "(generatedFrom.resourceId)",
    ]
    .concat()
}

/// An annotation that arrives with a member the knowledge base sets: `{member}` is the first it has of `creator`, `generator`, `wasAttributedTo`, `instrument`, in that order, and `{annotationId}` is its `id`. What it was made with is said beside it, in the command's own `instrument`.
///
/// protocol/specs/src/archivist/messages.json, /refusals/8/message.
pub fn archivist_messages_refusals_annotation_with_provenance(
    channel: &str,
    member: &str,
    annotation_id: &str,
) -> String {
    [
        channel,
        " refused: `",
        member,
        "` on annotation ",
        annotation_id,
        " is set by the knowledge base, never sent on an annotation",
    ]
    .concat()
}

/// A target whose resource's content cannot be annotated: `{mediaType}` is its media type.
///
/// protocol/specs/src/archivist/messages.json, /refusals/9/message.
pub fn archivist_messages_refusals_not_annotatable(media_type: &str) -> String {
    ["\"", media_type, "\" cannot be annotated"].concat()
}

/// New content at a place the resource's display is not at, or for a resource the record holds no display of: `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /refusals/10/message.
pub fn archivist_messages_refusals_update_not_the_display(uri: &str) -> String {
    ["The resource's display is not at this storage URI: ", uri].concat()
}

/// A storage URI that does not begin `file://`: `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /refusals/11/message.
pub fn archivist_messages_refusals_storage_uri_scheme(uri: &str) -> String {
    ["Invalid storage URI (must start with file://): ", uri].concat()
}

/// A storage URI that begins `file://` and either names the working tree's root or has a `..` part: `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /refusals/12/message.
pub fn archivist_messages_refusals_storage_uri_outside(uri: &str) -> String {
    [
        "Invalid storage URI (must name a file inside the working tree): ",
        uri,
    ]
    .concat()
}

/// A storage URI that is neither `storage-uri-scheme`'s nor `storage-uri-outside`'s and has a part that begins `.`, what prints nothing passed over, and is not `.` alone: the event log, the project file and git's own files are in such places. `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /refusals/13/message.
pub fn archivist_messages_refusals_storage_uri_hidden(uri: &str) -> String {
    [
        "Invalid storage URI (must not name a hidden file or directory): ",
        uri,
    ]
    .concat()
}

/// A new resource at a place a resource holds, by whatever name of the place, though that resource be archived or its file be gone: `{uri}` is the URI the command names.
///
/// protocol/specs/src/archivist/messages.json, /refusals/14/message.
pub fn archivist_messages_refusals_storage_uri_taken(uri: &str) -> String {
    ["Another resource is at this storage URI: ", uri].concat()
}

/// Content registered whose file is not the checksum expected: `{uri}` is the URI, `{expected}` the first 8 characters of the checksum expected, and `{actual}` the first 8 of the file's.
///
/// protocol/specs/src/archivist/messages.json, /refusals/15/message.
pub fn archivist_messages_refusals_checksum_mismatch(
    uri: &str,
    expected: &str,
    actual: &str,
) -> String {
    [
        "Checksum mismatch for ",
        uri,
        ": expected ",
        expected,
        "... but got ",
        actual,
        "...\nThe file on disk differs from the recorded checksum. Has it ",
        "been modified since staging?",
    ]
    .concat()
}

/// Types to add that are not in the vocabulary: `{types}` is each that is not, in the order the command names them, joined by `, `.
///
/// protocol/specs/src/archivist/messages.json, /refusals/16/message.
pub fn archivist_messages_refusals_entity_type_not_registered(types: &str) -> String {
    ["Entity type not registered: ", types].concat()
}

/// A resource with no events; for `mark:create-request`, also one whose view holds no display, so names no media type to annotate; and for `yield:create`, one whose annotation `generatedFrom` names, which the new resource would be linked from.
///
/// protocol/specs/src/archivist/messages.json, /refusals/17/message.
pub fn archivist_messages_refusals_resource_not_found() -> String {
    "Resource not found".to_owned()
}

/// An annotation asked for on a resource the Archivist holds no view of: `{resourceId}` is the resource's id.
///
/// protocol/specs/src/archivist/messages.json, /refusals/18/message.
pub fn archivist_messages_refusals_annotated_resource_not_found(resource_id: &str) -> String {
    ["Resource ", resource_id, " not found in view storage"].concat()
}

/// An annotation the resource's view does not hold.
///
/// protocol/specs/src/archivist/messages.json, /refusals/19/message.
pub fn archivist_messages_refusals_annotation_not_found() -> String {
    "Annotation not found".to_owned()
}

/// A path outside the working tree.
///
/// protocol/specs/src/archivist/messages.json, /refusals/20/message.
pub fn archivist_messages_refusals_path_escapes() -> String {
    "path escapes project root".to_owned()
}

/// A path of the working tree that is not there.
///
/// protocol/specs/src/archivist/messages.json, /refusals/21/message.
pub fn archivist_messages_refusals_path_not_found() -> String {
    "path not found".to_owned()
}

/// A token asked for a resource with no view.
///
/// protocol/specs/src/archivist/messages.json, /refusals/22/message.
pub fn archivist_messages_refusals_clone_source_not_found() -> String {
    "Resource not found".to_owned()
}

/// A token asked for a resource whose content is not in the working tree.
///
/// protocol/specs/src/archivist/messages.json, /refusals/23/message.
pub fn archivist_messages_refusals_clone_content_not_found() -> String {
    "Resource content not found".to_owned()
}

/// A token the Archivist did not issue, or has forgotten or spent.
///
/// protocol/specs/src/archivist/messages.json, /refusals/24/message.
pub fn archivist_messages_refusals_invalid_token() -> String {
    "Invalid or expired token".to_owned()
}

/// A token issued more than fifteen minutes before.
///
/// protocol/specs/src/archivist/messages.json, /refusals/25/message.
pub fn archivist_messages_refusals_token_expired() -> String {
    "Token expired".to_owned()
}

/// A token whose resource is no longer held.
///
/// protocol/specs/src/archivist/messages.json, /refusals/26/message.
pub fn archivist_messages_refusals_token_source_not_found() -> String {
    "Source resource not found".to_owned()
}

/// A conversation that has no turn: only a turn begins one.
///
/// protocol/specs/src/archivist/messages.json, /refusals/27/message.
pub fn archivist_messages_refusals_conversation_not_found() -> String {
    "Conversation not found".to_owned()
}

/// A run the conversation does not have: `{runId}` is the run.
///
/// protocol/specs/src/archivist/messages.json, /refusals/28/message.
pub fn archivist_messages_refusals_run_not_found(run_id: &str) -> String {
    ["Run ", run_id, " is not in the conversation"].concat()
}

/// A turn to come after, to answer or to show from that the conversation does not have: `{turnId}` is the turn. A conversation that has no turn yet has none to come after.
///
/// protocol/specs/src/archivist/messages.json, /refusals/29/message.
pub fn archivist_messages_refusals_turn_not_found(turn_id: &str) -> String {
    ["Turn ", turn_id, " is not in the conversation"].concat()
}

/// A turn whose message is a resource with no view, or with no display.
///
/// protocol/specs/src/archivist/messages.json, /refusals/30/message.
pub fn archivist_messages_refusals_message_not_found() -> String {
    "Resource not found".to_owned()
}

/// An id the conversation has for something else, or for what another principal sent: `{kind}` is `turn`, `run` or `call`, and `{id}` the id. For `conversation:return-tool` it is a call that has another result. For `conversation:call-tools` it is the first call, in the command's order, whose id its run has, where the command is not the very one recorded; or whose id the command has twice.
///
/// protocol/specs/src/archivist/messages.json, /refusals/31/message.
pub fn archivist_messages_refusals_id_taken(kind: &str, id: &str) -> String {
    ["Another ", kind, " is recorded under this id: ", id].concat()
}

/// A run that is over, by its turn or by its end, and whose ending is not this command: `{runId}` is the run.
///
/// protocol/specs/src/archivist/messages.json, /refusals/32/message.
pub fn archivist_messages_refusals_run_over(run_id: &str) -> String {
    ["Run ", run_id, " is over"].concat()
}

/// A turn made by a run that does not come after the turn the run answers, next or further on: `{turnId}` is the turn the run answers, and `{runId}` the run.
///
/// protocol/specs/src/archivist/messages.json, /refusals/33/message.
pub fn archivist_messages_refusals_answer_elsewhere(turn_id: &str, run_id: &str) -> String {
    [
        "The turn does not come after turn ",
        turn_id,
        ", which run ",
        run_id,
        " answers",
    ]
    .concat()
}

/// A turn to show from that is not the turn the run answers, nor on the way back from it: `{turnId}` is the turn to show from, and `{answersTurnId}` the one the run answers.
///
/// protocol/specs/src/archivist/messages.json, /refusals/34/message.
pub fn archivist_messages_refusals_shown_elsewhere(turn_id: &str, answers_turn_id: &str) -> String {
    [
        "Turn ",
        turn_id,
        " is not on the way back from turn ",
        answers_turn_id,
    ]
    .concat()
}

/// A text the model is given by a resource that is not there, or was made as neither instructions nor tool definitions: `{resourceId}` is the resource.
///
/// protocol/specs/src/archivist/messages.json, /refusals/35/message.
pub fn archivist_messages_refusals_not_a_given_text(resource_id: &str) -> String {
    ["Resource ", resource_id, " holds no text given to a model"].concat()
}

/// A result of a call the run did not make: `{callId}` is the call, and `{runId}` the run.
///
/// protocol/specs/src/archivist/messages.json, /refusals/36/message.
pub fn archivist_messages_refusals_call_not_found(run_id: &str, call_id: &str) -> String {
    ["Run ", run_id, " made no call ", call_id].concat()
}

/// New content for a resource made for a conversation: `{resourceId}` is the resource, and `{madeAs}` what it was made as.
///
/// protocol/specs/src/archivist/messages.json, /refusals/37/message.
pub fn archivist_messages_refusals_content_fixed(resource_id: &str, made_as: &str) -> String {
    [
        "The content of resource ",
        resource_id,
        " does not change: it was made as ",
        made_as,
    ]
    .concat()
}

/// A listing of the log's streams that failed.
///
/// protocol/specs/src/archivist/messages.json, /http/0/error.
pub fn archivist_messages_http_stream_listing_failed() -> String {
    "stream listing failed".to_owned()
}

/// A `fromSequence` that is not an integer of at least 1 in decimal digits, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/1/error.
pub fn archivist_messages_http_resource_events_bad_request() -> String {
    [
        "resourceId path segment and integer fromSequence >= 1 are ",
        "required",
    ]
    .concat()
}

/// A read of the stream that failed.
///
/// protocol/specs/src/archivist/messages.json, /http/2/error.
pub fn archivist_messages_http_resource_events_read_failed() -> String {
    "event read failed".to_owned()
}

/// A `fromSequence` that is not an integer of at least 1 in decimal digits.
///
/// protocol/specs/src/archivist/messages.json, /http/3/error.
pub fn archivist_messages_http_vocabulary_events_bad_request() -> String {
    "integer fromSequence >= 1 is required".to_owned()
}

/// A read of the stream that failed.
///
/// protocol/specs/src/archivist/messages.json, /http/4/error.
pub fn archivist_messages_http_vocabulary_events_read_failed() -> String {
    "event read failed".to_owned()
}

/// A `fromSequence` that is not an integer of at least 1 in decimal digits, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/5/error.
pub fn archivist_messages_http_principal_events_bad_request() -> String {
    [
        "principalDid path segment and integer fromSequence >= 1 are ",
        "required",
    ]
    .concat()
}

/// A read of the stream that failed.
///
/// protocol/specs/src/archivist/messages.json, /http/6/error.
pub fn archivist_messages_http_principal_events_read_failed() -> String {
    "event read failed".to_owned()
}

/// A `fromSequence` that is not an integer of at least 1 in decimal digits, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/7/error.
pub fn archivist_messages_http_conversation_events_bad_request() -> String {
    [
        "conversationId path segment and integer fromSequence >= 1 are ",
        "required",
    ]
    .concat()
}

/// A read of the stream that failed.
///
/// protocol/specs/src/archivist/messages.json, /http/8/error.
pub fn archivist_messages_http_conversation_events_read_failed() -> String {
    "event read failed".to_owned()
}

/// A file missing from the working tree.
///
/// protocol/specs/src/archivist/messages.json, /http/9/error.
pub fn archivist_messages_http_content_read_failed() -> String {
    "content read failed".to_owned()
}

/// No view of the resource: `{id}` is the path's id.
///
/// protocol/specs/src/archivist/messages.json, /http/10/error.
pub fn archivist_messages_http_content_no_resource(id: &str) -> String {
    ["Resource not found: ", id].concat()
}

/// A view with no display, or one with no storage URI, and a read whose `Accept` does not name `application/ld+json`: `{id}` is the path's id.
///
/// protocol/specs/src/archivist/messages.json, /http/11/error.
pub fn archivist_messages_http_content_no_representation(id: &str) -> String {
    ["Resource representation not found: no storageUri for ", id].concat()
}

/// A `checksum` that none of the resource's representations has: `{id}` is the path's id, and `{checksum}` the checksum as it was asked.
///
/// protocol/specs/src/archivist/messages.json, /http/12/error.
pub fn archivist_messages_http_content_no_checksum(id: &str, checksum: &str) -> String {
    [
        "Resource representation not found: ",
        id,
        " holds none with checksum ",
        checksum,
    ]
    .concat()
}

/// A read with no `checksum` whose `Accept` allows an anchored text and nothing the resource has, where the text of its display's type is derived and none has been read from its present bytes: `{id}` is the path's id.
///
/// protocol/specs/src/archivist/messages.json, /http/13/error.
pub fn archivist_messages_http_content_text_not_yet(id: &str) -> String {
    [
        "Not acceptable: no anchored text of ",
        id,
        " has been read from its present content",
    ]
    .concat()
}

/// Any other read with no `checksum` whose `Accept` allows nothing the resource has: `{id}` is the path's id.
///
/// protocol/specs/src/archivist/messages.json, /http/14/error.
pub fn archivist_messages_http_content_no_such_type(id: &str) -> String {
    [
        "Not acceptable: ",
        id,
        " holds no representation of a media type that Accept allows",
    ]
    .concat()
}

/// A `Range` that is answered 416 by contract/TRANSPORT-HTTP.md § A range of a resource's bytes: `{length}` is how many bytes the representation holds.
///
/// protocol/specs/src/archivist/messages.json, /http/15/error.
pub fn archivist_messages_http_content_range_not_satisfiable(length: &str) -> String {
    [
        "Range not satisfiable: the representation holds ",
        length,
        " bytes",
    ]
    .concat()
}

/// No view of the resource, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/16/error.
pub fn archivist_messages_http_annotations_not_found() -> String {
    "Resource not found".to_owned()
}

/// An upload without `Xynolog-Principal`.
///
/// protocol/specs/src/archivist/messages.json, /http/17/error.
pub fn archivist_messages_http_upload_unattributed() -> String {
    [
        "Xynolog-Principal is required: the record attributes every ",
        "resource to someone",
    ]
    .concat()
}

/// A body that is not `multipart/form-data`.
///
/// protocol/specs/src/archivist/messages.json, /http/18/error.
pub fn archivist_messages_http_upload_not_multipart() -> String {
    "The body is not multipart/form-data".to_owned()
}

/// A `format`, the display's or a further file's, whose media type is not one Xynolog knows: `{type}` is the media type.
///
/// protocol/specs/src/archivist/messages.json, /http/19/error.
pub fn archivist_messages_http_upload_unsupported_media(r#type: &str) -> String {
    ["Unsupported media type: ", r#type].concat()
}

/// An `Idempotency-Key` whose resource was recorded from other fields or other bytes of the display, a copy's key sent with no clone token, or a new resource's sent with one.
///
/// protocol/specs/src/archivist/messages.json, /http/20/error.
pub fn archivist_messages_http_upload_key_reused() -> String {
    [
        "This Idempotency-Key names a resource recorded from other ",
        "fields or other bytes",
    ]
    .concat()
}

/// An upload that names an annotation it was made for, on a resource with no events.
///
/// protocol/specs/src/archivist/messages.json, /http/21/error.
pub fn archivist_messages_http_upload_source_not_found() -> String {
    "Resource not found".to_owned()
}

/// An upload for a job in an attempt that its sender does not hold or that is over: `{refusal}` is the refusal's message, as `refusals` states it of `yield:create` for `unassigned-job`, `not-the-holder` or `attempt-not-open`.
///
/// protocol/specs/src/archivist/messages.json, /http/22/error.
pub fn archivist_messages_http_upload_job_not_held(refusal: &str) -> String {
    [refusal].concat()
}

/// An upload that cites a job by one of `jobId` and `attempt`, cites one and names no resource it was made from, or is not what the job is for: `{refusal}` is the refusal's message, as `refusals` states it of `yield:create` for `job-half-cited`, `sourceless-create` or `job-not-for-this`.
///
/// protocol/specs/src/archivist/messages.json, /http/23/error.
pub fn archivist_messages_http_upload_job_not_for_this(refusal: &str) -> String {
    [refusal].concat()
}

/// An upload for a job that has made its resource, from other fields or other bytes of the display: `{refusal}` is the refusal's message, as `refusals` states it of `yield:create` for `job-made-another`.
///
/// protocol/specs/src/archivist/messages.json, /http/24/error.
pub fn archivist_messages_http_upload_job_made_another(refusal: &str) -> String {
    [refusal].concat()
}

/// Bytes that could not be stored, the display's or a further file's, or a record that could not be written or is refused, a further file's or a link's among them: `{refusal}` says why. For a file that could not be stored it has the file's `storageUri`, and for a refused copy it is as `refusals` states it for `yield:clone-create`.
///
/// protocol/specs/src/archivist/messages.json, /http/25/error.
pub fn archivist_messages_http_upload_refused(refusal: &str) -> String {
    [refusal].concat()
}

/// A file added without `Xynolog-Principal`.
///
/// protocol/specs/src/archivist/messages.json, /http/26/error.
pub fn archivist_messages_http_representation_unattributed() -> String {
    [
        "Xynolog-Principal is required: the record attributes every ",
        "resource to someone",
    ]
    .concat()
}

/// A body that is not `multipart/form-data`.
///
/// protocol/specs/src/archivist/messages.json, /http/27/error.
pub fn archivist_messages_http_representation_not_multipart() -> String {
    "The body is not multipart/form-data".to_owned()
}

/// A `format` whose media type is not one Xynolog knows: `{type}` is the media type.
///
/// protocol/specs/src/archivist/messages.json, /http/28/error.
pub fn archivist_messages_http_representation_unsupported_media(r#type: &str) -> String {
    ["Unsupported media type: ", r#type].concat()
}

/// An anchored text whose bytes do not unpack, as definitions/tables/text/unpack_cases.ml says: `{why}` is why, which varies.
///
/// protocol/specs/src/archivist/messages.json, /http/29/error.
pub fn archivist_messages_http_representation_not_an_anchored_text(why: &str) -> String {
    ["The file is not an anchored text: ", why].concat()
}

/// An anchored text whose upload has one of `jobId` and `attempt` and not the other.
///
/// protocol/specs/src/archivist/messages.json, /http/30/error.
pub fn archivist_messages_http_representation_text_half_cited() -> String {
    "A text for a job names both `jobId` and `attempt`".to_owned()
}

/// An anchored text citing a job that the resource's log holds no `job:assigned` of, and that did not make the resource: `{jobId}` is the cited job, and `{resourceId}` the resource.
///
/// protocol/specs/src/archivist/messages.json, /http/31/error.
pub fn archivist_messages_http_representation_text_unassigned(
    resource_id: &str,
    job_id: &str,
) -> String {
    [
        "The log of ",
        resource_id,
        " holds no assignment of job ",
        job_id,
        ", and the job did not make it",
    ]
    .concat()
}

/// An anchored text citing a job that its sender was not the last to take: `{jobId}` is the cited job, `{holder}` the `holder` of its last `job:assigned`, and `{writer}` the upload's sender.
///
/// protocol/specs/src/archivist/messages.json, /http/32/error.
pub fn archivist_messages_http_representation_text_not_the_holder(
    job_id: &str,
    holder: &str,
    writer: &str,
) -> String {
    [
        "Job ",
        job_id,
        "'s recorded holder is ",
        holder,
        ", not ",
        writer,
    ]
    .concat()
}

/// An anchored text citing an attempt of its sender's that is not the job's last, or is over: `{attempt}` is the attempt, and `{jobId}` the cited job.
///
/// protocol/specs/src/archivist/messages.json, /http/33/error.
pub fn archivist_messages_http_representation_text_attempt_not_open(
    attempt: &str,
    job_id: &str,
) -> String {
    ["Attempt ", attempt, " of job ", job_id, " is not open"].concat()
}

/// An anchored text citing a job that is not for the text of this resource (ARCHIVIST.md § What a job is for): `{jobId}` is the cited job, and `{resourceId}` the resource.
///
/// protocol/specs/src/archivist/messages.json, /http/34/error.
pub fn archivist_messages_http_representation_text_of_another_job(
    job_id: &str,
    resource_id: &str,
) -> String {
    [
        "Job ",
        job_id,
        " does not ask for the text of ",
        resource_id,
    ]
    .concat()
}

/// An anchored text for a resource whose display has none: `{type}` is the display's media type, or `no display`.
///
/// protocol/specs/src/archivist/messages.json, /http/35/error.
pub fn archivist_messages_http_representation_text_not_derived(r#type: &str) -> String {
    ["This resource's text is not derived: ", r#type].concat()
}

/// An anchored text whose `contentChecksum` is that of no content the resource's log has given its display.
///
/// protocol/specs/src/archivist/messages.json, /http/36/error.
pub fn archivist_messages_http_representation_text_of_other_content() -> String {
    "This text was read from content the resource never had".to_owned()
}

/// An anchored text whose `replaces` is not the checksum of the one its content has, or that has none where its content has one: `{checksum}` is the checksum of the one that content has, or `none`.
///
/// protocol/specs/src/archivist/messages.json, /http/37/error.
pub fn archivist_messages_http_representation_text_replaced(checksum: &str) -> String {
    ["This content has another anchored text: ", checksum].concat()
}

/// No view of the resource, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/38/error.
pub fn archivist_messages_http_representation_no_resource() -> String {
    "Resource not found".to_owned()
}

/// Bytes that could not be stored, or a record that is refused: `{refusal}` says why, and has the `storageUri` of a file that could not be stored.
///
/// protocol/specs/src/archivist/messages.json, /http/39/error.
pub fn archivist_messages_http_representation_refused(refusal: &str) -> String {
    [refusal].concat()
}

/// A message without `Xynolog-Principal`.
///
/// protocol/specs/src/archivist/messages.json, /http/40/error.
pub fn archivist_messages_http_message_unattributed() -> String {
    [
        "Xynolog-Principal is required: the record attributes every ",
        "resource to someone",
    ]
    .concat()
}

/// An id of the path that is not one: `{name}` is the path's parameter, `conversationId` or `turnId`.
///
/// protocol/specs/src/archivist/messages.json, /http/41/error.
pub fn archivist_messages_http_message_not_an_id(name: &str) -> String {
    [name, " is not an id"].concat()
}

/// A body that is not `multipart/form-data`.
///
/// protocol/specs/src/archivist/messages.json, /http/42/error.
pub fn archivist_messages_http_message_not_multipart() -> String {
    "The body is not multipart/form-data".to_owned()
}

/// A `format` whose media type is not one Xynolog knows: `{type}` is the media type.
///
/// protocol/specs/src/archivist/messages.json, /http/43/error.
pub fn archivist_messages_http_message_unsupported_media(r#type: &str) -> String {
    ["Unsupported media type: ", r#type].concat()
}

/// A turn the conversation cannot take: `{refusal}` is as `refusals` states it for `yield:add-turn`, where that is `turn-not-found`, `run-not-found`, `run-over` or `answer-elsewhere`.
///
/// protocol/specs/src/archivist/messages.json, /http/44/error.
pub fn archivist_messages_http_message_misplaced(refusal: &str) -> String {
    [refusal].concat()
}

/// A turn the conversation has, sent by another principal, with other fields or with other bytes: `{turnId}` is the turn. What was sent with the same two ids and recorded without its turn is held to the same.
///
/// protocol/specs/src/archivist/messages.json, /http/45/error.
pub fn archivist_messages_http_message_another(turn_id: &str) -> String {
    ["Another turn is recorded under this id: ", turn_id].concat()
}

/// Bytes that could not be stored, or a record that is refused: `{refusal}` says why.
///
/// protocol/specs/src/archivist/messages.json, /http/46/error.
pub fn archivist_messages_http_message_refused(refusal: &str) -> String {
    [refusal].concat()
}

/// A text without `Xynolog-Principal`.
///
/// protocol/specs/src/archivist/messages.json, /http/47/error.
pub fn archivist_messages_http_given_unattributed() -> String {
    [
        "Xynolog-Principal is required: the record attributes every ",
        "resource to someone",
    ]
    .concat()
}

/// A body that is not `multipart/form-data`.
///
/// protocol/specs/src/archivist/messages.json, /http/48/error.
pub fn archivist_messages_http_given_not_multipart() -> String {
    "The body is not multipart/form-data".to_owned()
}

/// A text that is empty or not UTF-8.
///
/// protocol/specs/src/archivist/messages.json, /http/49/error.
pub fn archivist_messages_http_given_no_text() -> String {
    "The text is empty, or is not UTF-8".to_owned()
}

/// Tool definitions that are not JSON.
///
/// protocol/specs/src/archivist/messages.json, /http/50/error.
pub fn archivist_messages_http_given_not_json() -> String {
    "The tool definitions are not JSON".to_owned()
}

/// A text the record holds as the other kind: `{madeAs}` is what it was made as.
///
/// protocol/specs/src/archivist/messages.json, /http/51/error.
pub fn archivist_messages_http_given_made_otherwise(made_as: &str) -> String {
    ["This text is recorded as another kind: ", made_as].concat()
}

/// A text that could not be stored, or a record that is refused: `{refusal}` says why.
///
/// protocol/specs/src/archivist/messages.json, /http/52/error.
pub fn archivist_messages_http_given_refused(refusal: &str) -> String {
    [refusal].concat()
}

/// A conversation that has no turn, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/53/error.
pub fn archivist_messages_http_conversation_read_not_found() -> String {
    "Conversation not found".to_owned()
}

/// A conversation that has no turn, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/54/error.
pub fn archivist_messages_http_run_read_no_conversation() -> String {
    "Conversation not found".to_owned()
}

/// A run the conversation does not have, or an id that is not one.
///
/// protocol/specs/src/archivist/messages.json, /http/55/error.
pub fn archivist_messages_http_run_read_not_found() -> String {
    "Run not found".to_owned()
}

/// The display, or a further, file whose `format` is the media type of an anchored text, and which is not added as one: `{type}` is the media type.
///
/// protocol/specs/src/archivist/messages.json, /http/56/error.
pub fn archivist_messages_http_upload_anchored_text_type(r#type: &str) -> String {
    ["This media type is an anchored text's: ", r#type].concat()
}

/// The display's, or a `representation` part's, `storageUri` that names no place an upload may: `{refusal}` is the refusal's message, as `refusals` states it for `storage-uri-scheme`, `storage-uri-outside` or `storage-uri-hidden`.
///
/// protocol/specs/src/archivist/messages.json, /http/57/error.
pub fn archivist_messages_http_upload_place_invalid(refusal: &str) -> String {
    [refusal].concat()
}

/// The display's, or a `representation` part's, `storageUri` where another file is, by whatever name of the place: the storage-uri index has an entry for it, or the working tree has something there that is neither a file of these bytes nor an empty one, or a file or a link to nothing where one of its directories would be. Another file of the same upload that is to be there, inside it or around it, is such a file too. `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /http/58/error.
pub fn archivist_messages_http_upload_place_taken(uri: &str) -> String {
    ["Another file is at this storage URI: ", uri].concat()
}

/// The display's, or a `representation` part's, `storageUri` where an empty file is that no resource holds, and the bytes sent are not empty. `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /http/59/error.
pub fn archivist_messages_http_upload_place_empty(uri: &str) -> String {
    ["An empty file is at this storage URI: ", uri].concat()
}

/// A file whose `format` is the media type of an anchored text, and which is not added as one: `{type}` is the media type.
///
/// protocol/specs/src/archivist/messages.json, /http/60/error.
pub fn archivist_messages_http_representation_anchored_text_type(r#type: &str) -> String {
    ["This media type is an anchored text's: ", r#type].concat()
}

/// A message's file whose `format` is the media type of an anchored text, and which is not added as one: `{type}` is the media type.
///
/// protocol/specs/src/archivist/messages.json, /http/61/error.
pub fn archivist_messages_http_message_anchored_text_type(r#type: &str) -> String {
    ["This media type is an anchored text's: ", r#type].concat()
}

/// A `storageUri` that names no place an upload may: `{refusal}` is the refusal's message, as `refusals` states it for `storage-uri-scheme`, `storage-uri-outside` or `storage-uri-hidden`.
///
/// protocol/specs/src/archivist/messages.json, /http/62/error.
pub fn archivist_messages_http_representation_place_invalid(refusal: &str) -> String {
    [refusal].concat()
}

/// A `storageUri` where another file is, by whatever name of the place: the storage-uri index has an entry for it, or the working tree has something there that is neither a file of these bytes nor an empty one, or a file or a link to nothing where one of its directories would be. `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /http/63/error.
pub fn archivist_messages_http_representation_place_taken(uri: &str) -> String {
    ["Another file is at this storage URI: ", uri].concat()
}

/// A `storageUri` where an empty file is that no resource holds, and the bytes sent are not empty. `{uri}` is the URI.
///
/// protocol/specs/src/archivist/messages.json, /http/64/error.
pub fn archivist_messages_http_representation_place_empty(uri: &str) -> String {
    ["An empty file is at this storage URI: ", uri].concat()
}

/// A line of the log that is not an event, found when the views are rebuilt: `{path}` is its event file's path, and `{line}` its line number, counted from 1.
///
/// protocol/specs/src/archivist/messages.json, /logged/0/fields/what.
pub fn archivist_messages_logged_not_an_event_fields_what(path: &str, line: &str) -> String {
    [path, " line ", line, " is not an event"].concat()
}

/// The first directory in the life of the process that the storage under it cannot flush, as the system says with `EINVAL`: `{directory}` is its path. The Archivist flushes the root when it starts, so each start on such storage logs this.
///
/// protocol/specs/src/archivist/messages.json, /logged/1/fields/directory.
pub fn archivist_messages_logged_directory_not_flushed_fields_directory(directory: &str) -> String {
    [directory].concat()
}

/// A request with no `_userId`, refused before anything else is looked at: each of these says who asks. The gateway stamps `_userId` on every frame it accepts, so only a frame that reached the bus around it is refused so. `{operation}` is the request's channel.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/0/message.
pub fn dispatcher_messages_refusals_without_user(operation: &str) -> String {
    [operation, " missing _userId (gateway injection)"].concat()
}

/// A `mark` linking job, or a `yield` job, naming entity types that are not registered (checks 2 and 5): `{types}` is each that is not, in the order the job names them, joined by `, `.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/1/message.
pub fn dispatcher_messages_refusals_entity_type_not_registered(types: &str) -> String {
    ["Entity type not registered: ", types].concat()
}

/// A `mark` tagging job whose `schemaId` names no registered tag schema (check 3): `{schemaId}` is the `schemaId`.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/2/message.
pub fn dispatcher_messages_refusals_tag_schema_not_registered(schema_id: &str) -> String {
    ["Tag schema not registered: ", schema_id].concat()
}

/// A `yield` job that yields a resource, given parameters GenerationJobParams does not name (check 4): `{params}` is each, in the order the job gives them, joined by `, `.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/3/message.
pub fn dispatcher_messages_refusals_yield_parameter(params: &str) -> String {
    ["a yield job takes no parameter ", params].concat()
}

/// A job that no message could carry to its holder, with its `context` and with all it can gain by its end (check 6). And a `job:settle` that says a job is completed, with a result that the job has no room for.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/4/message.
pub fn dispatcher_messages_refusals_job_too_large() -> String {
    "The job is too large to be told of".to_owned()
}

/// A `job:claim` for a worker that takes none of the jobs that wait: a decline, not an error.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/5/message.
pub fn dispatcher_messages_refusals_none_pending() -> String {
    "No pending job matches the claim".to_owned()
}

/// A `job:claim` for a worker that its account has not registered, or no longer.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/6/message.
pub fn dispatcher_messages_refusals_not_registered() -> String {
    "The worker is not registered".to_owned()
}

/// A request naming a job the queue holds no record of, never created or let go of, or one it keeps no longer and has yet to delete.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/7/message.
pub fn dispatcher_messages_refusals_job_not_found() -> String {
    "Job not found".to_owned()
}

/// A `job:settle` that says a job is completed, with the result of another kind of job than it is.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/8/message.
pub fn dispatcher_messages_refusals_result_of_another() -> String {
    "The result is another kind of job's".to_owned()
}

/// The Archivist did not answer in time, or the queue's own store did not: `{who}` is `Archivist` or `queue's store`. Where the Archivist answers that it cannot write, the refusal has this code and the Archivist's words.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/9/message.
pub fn dispatcher_messages_refusals_no_answer_in_time(who: &str) -> String {
    ["The ", who, " did not answer in time"].concat()
}

/// A page of a `job:list-requested` that could not be sent, once the transport gives up: `{why}` is why.
///
/// protocol/specs/src/dispatcher/messages.json, /refusals/10/message.
pub fn dispatcher_messages_refusals_list_not_sent(why: &str) -> String {
    ["The page could not be sent: ", why].concat()
}

/// Its claims beside `iat` and `exp`, each filled as the table says.
///
/// protocol/specs/src/gateway/media-token.json, /claims/iss.
pub fn gateway_media_token_claims_iss(domain: &str) -> String {
    [domain].concat()
}

/// Its claims beside `iat` and `exp`, each filled as the table says.
///
/// protocol/specs/src/gateway/media-token.json, /claims/sub.
pub fn gateway_media_token_claims_sub(resource_id: &str) -> String {
    [resource_id].concat()
}

/// Its claims beside `iat` and `exp`, each filled as the table says.
///
/// protocol/specs/src/gateway/media-token.json, /claims/checksum.
pub fn gateway_media_token_claims_checksum(checksum: &str) -> String {
    [checksum].concat()
}

/// A protected operation, asked with no credential: no `Authorization` header, a scheme that is not `Bearer`, a `Bearer` with no token, or a media token anywhere it is not accepted.
///
/// protocol/specs/src/gateway/messages.json, /messages/0/error.
pub fn gateway_messages_messages_no_credential() -> String {
    "Unauthorized".to_owned()
}

/// A bearer token the gateway does not accept.
///
/// protocol/specs/src/gateway/messages.json, /messages/1/error.
pub fn gateway_messages_messages_refused_token() -> String {
    "Invalid token".to_owned()
}

/// A media token `GET /api/resources/{id}` does not accept: expired, of another knowledge base, of another resource, of another file than the read names or on a read that names none, or not one.
///
/// protocol/specs/src/gateway/messages.json, /messages/2/error.
pub fn gateway_messages_messages_refused_media_token() -> String {
    "Invalid media token".to_owned()
}

/// Any of the 401s above, once the refusals its holder has had have used their allowance.
///
/// protocol/specs/src/gateway/messages.json, /messages/3/error.
pub fn gateway_messages_messages_refusal_rate() -> String {
    [
        "The credential was refused, and its holder's refused requests ",
        "have used their allowance",
    ]
    .concat()
}

/// An operation whose body is JSON, given one that is not.
///
/// protocol/specs/src/gateway/messages.json, /messages/4/error.
pub fn gateway_messages_messages_not_json() -> String {
    "The body is not JSON".to_owned()
}

/// An operation that requires an `Idempotency-Key`, asked without one.
///
/// protocol/specs/src/gateway/messages.json, /messages/5/error.
pub fn gateway_messages_messages_no_idempotency_key() -> String {
    "The request carries no Idempotency-Key".to_owned()
}

/// An `Idempotency-Key` with a character that is not visible ASCII.
///
/// protocol/specs/src/gateway/messages.json, /messages/6/error.
pub fn gateway_messages_messages_idempotency_key_not_text() -> String {
    "The Idempotency-Key is not text: only visible ASCII characters".to_owned()
}

/// An `Idempotency-Key` shorter or longer than its parameter allows: `{minLength}` and `{maxLength}` are its schema's.
///
/// protocol/specs/src/gateway/messages.json, /messages/7/error.
pub fn gateway_messages_messages_idempotency_key_length(
    min_length: &str,
    max_length: &str,
) -> String {
    [
        "The Idempotency-Key must be ",
        min_length,
        " to ",
        max_length,
        " characters",
    ]
    .concat()
}

/// An upload to a conversation or a turn whose id in the path is not one: `{name}` is the path's parameter, `conversationId` or `turnId`. The Archivist is not asked.
///
/// protocol/specs/src/gateway/messages.json, /messages/8/error.
pub fn gateway_messages_messages_not_an_id(name: &str) -> String {
    [name, " is not an id"].concat()
}

/// An emit on a channel the bus registry does not register: `{channel}` is the one it named.
///
/// protocol/specs/src/gateway/messages.json, /messages/9/error.
pub fn gateway_messages_messages_unknown_channel(channel: &str) -> String {
    ["Unknown channel: ", channel].concat()
}

/// An emit on a channel no principal may emit through the gateway: one that never leaves a process, or one the gateway publishes itself (the bus registry's `mayEmit`). `{channel}` is the one it named.
///
/// protocol/specs/src/gateway/messages.json, /messages/10/error.
pub fn gateway_messages_messages_not_emitted(channel: &str) -> String {
    [channel, " is not emitted through the gateway"].concat()
}

/// An emit on a channel only a principal holding a role may emit, by one whose token does not carry it (the bus registry's `mayEmit`): `{channel}` is the channel, and `{role}` the role.
///
/// protocol/specs/src/gateway/messages.json, /messages/11/error.
pub fn gateway_messages_messages_emit_forbidden(role: &str, channel: &str) -> String {
    ["Only a principal holding ", role, " may emit ", channel].concat()
}

/// An emit whose payload its channel's schema refuses: `{channel}` is the channel, and `{problems}` each refusal, as `<the JSON Pointer of what is refused, or root>: <the refusal>`, joined by `; `. A member that is missing, or that its object may not have, is refused of the object, and the refusal names the member. Where a schema is one of several, the refusals are those of the one the value says it is. An object says it by the member the schema's `discriminator` names; where that member is missing, or says none of them, that is the one refusal. Any other value says it by what it is and holds: one of the several is ruled out by the value's JSON type, by a member of the value that it has not and another has, and by what a member holds, where it refuses that and another takes it. Where none is left, or more than one, the one refusal is that the value is none of them.
///
/// protocol/specs/src/gateway/messages.json, /messages/12/error.
pub fn gateway_messages_messages_invalid_payload(channel: &str, problems: &str) -> String {
    ["Invalid payload for ", channel, ": ", problems].concat()
}

/// An emit that carries a `correlationId` and no `clientId`: `{channel}` is its channel.
///
/// protocol/specs/src/gateway/messages.json, /messages/13/error.
pub fn gateway_messages_messages_correlation_without_client(channel: &str) -> String {
    [
        "clientId is required to emit ",
        channel,
        " with a correlationId",
    ]
    .concat()
}

/// A subscription with no global channel and no scoped entry.
///
/// protocol/specs/src/gateway/messages.json, /messages/14/error.
pub fn gateway_messages_messages_no_subscription() -> String {
    "At least one global channel or scoped entry is required".to_owned()
}

/// A subscription whose `scoped` names one scope twice: `{scope}` is that scope.
///
/// protocol/specs/src/gateway/messages.json, /messages/15/error.
pub fn gateway_messages_messages_duplicate_scope(scope: &str) -> String {
    ["duplicate scope \"", scope, "\" in matrix"].concat()
}

/// A path the gateway does not serve, or a method a path it serves does not take.
///
/// protocol/specs/src/gateway/messages.json, /messages/16/error.
pub fn gateway_messages_messages_not_found() -> String {
    "Not found".to_owned()
}

/// A resource the knowledge base does not hold: an `{id}` that is no ResourceId, one the Archivist holds no view of, or one whose bytes the Archivist answers it does not hold the resource of.
///
/// protocol/specs/src/gateway/messages.json, /messages/17/error.
pub fn gateway_messages_messages_resource_not_found() -> String {
    "Resource not found".to_owned()
}

/// A conversation the knowledge base does not hold: a `{conversationId}` that is no ConversationId, or one the Archivist answers it does not hold.
///
/// protocol/specs/src/gateway/messages.json, /messages/18/error.
pub fn gateway_messages_messages_conversation_not_found() -> String {
    "Conversation not found".to_owned()
}

/// A run a conversation the knowledge base holds does not have: a `{runId}` that is no RunId, or one the Archivist answers the conversation does not have.
///
/// protocol/specs/src/gateway/messages.json, /messages/19/error.
pub fn gateway_messages_messages_run_not_found() -> String {
    "Run not found".to_owned()
}

/// A resource the knowledge base holds, whose bytes the Archivist answers it does not hold, or which has no representation with the `checksum` asked for.
///
/// protocol/specs/src/gateway/messages.json, /messages/20/error.
pub fn gateway_messages_messages_representation_not_found() -> String {
    "Resource representation not found".to_owned()
}

/// An emit whose `correlationId` another client has claimed: `{correlationId}` is it.
///
/// protocol/specs/src/gateway/messages.json, /messages/21/error.
pub fn gateway_messages_messages_correlation_claimed(correlation_id: &str) -> String {
    ["correlationId ", correlation_id, " is already claimed"].concat()
}

/// A body larger than its operation's `maxBodyBytes`, which `{maxBodyBytes}` is.
///
/// protocol/specs/src/gateway/messages.json, /messages/22/error.
pub fn gateway_messages_messages_too_large(max_body_bytes: &str) -> String {
    [
        "The body is larger than ",
        max_body_bytes,
        " bytes, this operation's maxBodyBytes",
    ]
    .concat()
}

/// An emit sent again under its `Idempotency-Key` with another body.
///
/// protocol/specs/src/gateway/messages.json, /messages/23/error.
pub fn gateway_messages_messages_idempotency_key_reused() -> String {
    "This Idempotency-Key was first sent with another body".to_owned()
}

/// An emit past its principal's emit-rate bucket.
///
/// protocol/specs/src/gateway/messages.json, /messages/24/error.
pub fn gateway_messages_messages_emit_rate() -> String {
    "This principal's emits have used its bucket".to_owned()
}

/// A request on the bus past its client's unanswered requests: `{max}` is the most it may hold.
///
/// protocol/specs/src/gateway/messages.json, /messages/25/error.
pub fn gateway_messages_messages_unanswered_requests(max: &str) -> String {
    [
        "client has ",
        max,
        " unanswered requests; retry when one settles",
    ]
    .concat()
}

/// A subscription past the streams its principal may hold.
///
/// protocol/specs/src/gateway/messages.json, /messages/26/error.
pub fn gateway_messages_messages_streams() -> String {
    "This principal holds as many streams as it may".to_owned()
}

/// A fault of the gateway's own; its log says what.
///
/// protocol/specs/src/gateway/messages.json, /messages/27/error.
pub fn gateway_messages_messages_internal() -> String {
    "Internal server error".to_owned()
}

/// A read or an upload the Archivist did not answer as its API states: it could not be reached, it did not answer in time, it refused the gateway, or it answered what its API does not; or the gateway could not get its own service token to ask it with.
///
/// protocol/specs/src/gateway/messages.json, /messages/28/error.
pub fn gateway_messages_messages_content_store_unavailable() -> String {
    "Content store unavailable".to_owned()
}

/// An emit, or anything that reads or writes a table the replicas share, while the signal plane's broker is not connected.
///
/// protocol/specs/src/gateway/messages.json, /messages/29/error.
pub fn gateway_messages_messages_plane_unavailable() -> String {
    "The signal plane is unavailable: its broker is not connected".to_owned()
}

/// A subscription past the queued bytes the gateway can hold.
///
/// protocol/specs/src/gateway/messages.json, /messages/30/error.
pub fn gateway_messages_messages_capacity() -> String {
    "The gateway holds as many queued bytes as it can".to_owned()
}

/// A request on the bus that no subscriber answers: `{channel}` is the request's channel. Its payload carries no stamp.
///
/// protocol/specs/src/gateway/messages.json, /failures/0/message.
pub fn gateway_messages_failures_peer_unavailable(channel: &str) -> String {
    [
        "No subscriber for ",
        channel,
        ": the service that answers it is not connected",
    ]
    .concat()
}

/// The `WWW-Authenticate` of a 401. For a request that presents no credential. The challenge. `{origin}` is the origin the Unauthorized response names: `http://` and the request's `Host`, or, for a request that names none, the gateway's `publicUrl`.
///
/// protocol/specs/src/gateway/messages.json, /challenges/noCredential.
pub fn gateway_messages_challenges_no_credential(origin: &str) -> String {
    [
        "Bearer resource_metadata=\"",
        origin,
        "/.well-known/oauth-protected-resource\"",
    ]
    .concat()
}

/// The `WWW-Authenticate` of a 401. For a request whose credential, a bearer token or a media token, is refused. The challenge. `{origin}` is the origin the Unauthorized response names: `http://` and the request's `Host`, or, for a request that names none, the gateway's `publicUrl`.
///
/// protocol/specs/src/gateway/messages.json, /challenges/refused.
pub fn gateway_messages_challenges_refused(origin: &str) -> String {
    [
        "Bearer error=\"invalid_token\", resource_metadata=\"",
        origin,
        "/.well-known/oauth-protected-resource\"",
    ]
    .concat()
}

/// A graph whose `type` is `memory`.
///
/// protocol/specs/src/librarian/messages.json, /boot/4/refusal.
pub fn librarian_messages_boot_graph_in_memory() -> String {
    [
        "graph.type is memory: a graph held in the librarian's own ",
        "memory is not the graph the Weaver writes",
    ]
    .concat()
}

/// A vector index whose `type` is `memory`.
///
/// protocol/specs/src/librarian/messages.json, /boot/5/refusal.
pub fn librarian_messages_boot_vectors_in_memory() -> String {
    [
        "vectors.type is memory: an index held in the librarian's own ",
        "memory is not the index the Smelter writes",
    ]
    .concat()
}

/// A `gather.settleTimeoutMs` that, with the milliseconds a gather can wait for the graph (LIBRARIAN.md § The knowledge graph), is not less than `heldJobStallMs` of definitions/tables/client/timing.ml: `{heldJobStallMs}` is that, `{graphWaitMs}` the wait for the graph, and `{bound}` the first less the second, each in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /boot/6/refusal.
pub fn librarian_messages_boot_settle_too_long(
    bound: &str,
    graph_wait_ms: &str,
    held_job_stall_ms: &str,
) -> String {
    [
        "gather.settleTimeoutMs must be less than ",
        bound,
        ": with the ",
        graph_wait_ms,
        " milliseconds a gather can wait for the graph, it is to end ",
        "before a held job is called stalled (heldJobStallMs, ",
        held_job_stall_ms,
        ")",
    ]
    .concat()
}

/// `XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is unset or empty: `{variable}` is the first of the two that is, in that order.
///
/// protocol/specs/src/librarian/messages.json, /boot/7/refusal.
pub fn librarian_messages_boot_service_account_unset(variable: &str) -> String {
    [
        variable,
        " is not set in the librarian's environment: a librarian signs ",
        "in as a service account",
    ]
    .concat()
}

/// A member of the document names a variable that is unset or empty: `{member}` is that member, `graph.passwordEnv`, `embedding.apiKeyEnv`, `vectors.tokenEnv`, `matcher.apiKeyEnv` or `gatherer.apiKeyEnv`.
///
/// protocol/specs/src/librarian/messages.json, /boot/8/refusal.
pub fn librarian_messages_boot_secret_unset(member: &str) -> String {
    [
        member,
        " names a variable that is not set in the librarian's environment",
    ]
    .concat()
}

/// An actor whose provider always takes a key (definitions/tables/inference/provider_keys.ml) names no variable for one by its `apiKeyEnv`: `{actor}` is the actor, `matcher` or `gatherer`, `{provider}` its provider, and `{refused}` definitions/tables/worker/messages.ml's `factory` row `key-required`.
///
/// protocol/specs/src/librarian/messages.json, /boot/9/refusal.
pub fn librarian_messages_boot_api_key_unnamed(
    actor: &str,
    provider: &str,
    refused: &str,
) -> String {
    [
        actor,
        ".apiKeyEnv is not stated, and ",
        actor,
        ".engine.provider is ",
        provider,
        ": ",
        refused,
    ]
    .concat()
}

/// An actor whose client is made with what the model catalogue says of its model, where the file `modelCatalogue` names cannot be read, states nothing of the model, or names a least reasoning effort the provider has no level for: `{catalogue}` is `modelCatalogue`, `{actor}` the actor, `matcher` or `gatherer`, and `{refused}` definitions/tables/worker/messages.ml's `factory` row `catalogue-unreadable`, `catalogue-lacks-model` or `effort-unsendable`.
///
/// protocol/specs/src/librarian/messages.json, /boot/10/refusal.
pub fn librarian_messages_boot_catalogue_refused(
    catalogue: &str,
    actor: &str,
    refused: &str,
) -> String {
    [
        "modelCatalogue names ",
        catalogue,
        ", which does not serve the ",
        actor,
        ": ",
        refused,
    ]
    .concat()
}

/// An actor of a provider the implementation makes no client of, or can make none of: `{actor}` is the actor, `matcher` or `gatherer`, `{provider}` its provider, and `{refused}` definitions/tables/worker/messages.ml's `factory` row `not-made` or `unready`.
///
/// protocol/specs/src/librarian/messages.json, /boot/11/refusal.
pub fn librarian_messages_boot_provider_unmade(
    actor: &str,
    provider: &str,
    refused: &str,
) -> String {
    [actor, ".engine.provider is ", provider, ": ", refused].concat()
}

/// An actor whose model's provider says that it does not hold a reply to a schema, or does not say that it does (LIBRARIAN.md § Boot): `{actor}` is the actor, `matcher` or `gatherer`, `{model}` its model, and `{refused}` definitions/tables/worker/messages.ml's `errors` row `no-structured-outputs` or `catalogue-no-structured-outputs`.
///
/// protocol/specs/src/librarian/messages.json, /boot/12/refusal.
pub fn librarian_messages_boot_schema_unheld(actor: &str, model: &str, refused: &str) -> String {
    [actor, ".engine.model is ", model, ": ", refused].concat()
}

/// A request that arrives while as many of its channel wait as definitions/tables/librarian/places.ml lets wait: `{channel}` is the channel, and `{waiting}` how many wait, in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /failures/0/message.
pub fn librarian_messages_failures_busy(waiting: &str, channel: &str) -> String {
    [
        "The librarian is busy: ",
        waiting,
        " requests on ",
        channel,
        " already wait to be answered. Ask again later",
    ]
    .concat()
}

/// An actor whose model's provider did not say, within `inferenceSchemaTimeoutMs` of definitions/tables/client/timing.ml, whether the model holds a reply to a schema, or failed to (LIBRARIAN.md § Boot): `{actor}` is the actor, `matcher` or `gatherer`, and `{model}` its model. `error` says why.
///
/// protocol/specs/src/librarian/messages.json, /logged/0/fields/actor.
pub fn librarian_messages_logged_schema_unanswered_fields_actor(actor: &str) -> String {
    [actor].concat()
}

/// An actor whose model's provider did not say, within `inferenceSchemaTimeoutMs` of definitions/tables/client/timing.ml, whether the model holds a reply to a schema, or failed to (LIBRARIAN.md § Boot): `{actor}` is the actor, `matcher` or `gatherer`, and `{model}` its model. `error` says why.
///
/// protocol/specs/src/librarian/messages.json, /logged/0/fields/model.
pub fn librarian_messages_logged_schema_unanswered_fields_model(model: &str) -> String {
    [model].concat()
}

/// A request whose payload is not its channel's (LIBRARIAN.md § What it answers), answered or not: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml.
///
/// protocol/specs/src/librarian/messages.json, /logged/1/fields/channel.
pub fn librarian_messages_logged_request_malformed_fields_channel(channel: &str) -> String {
    [channel].concat()
}

/// A request whose payload is not its channel's (LIBRARIAN.md § What it answers), answered or not: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml.
///
/// protocol/specs/src/librarian/messages.json, /logged/1/fields/fault.
pub fn librarian_messages_logged_request_malformed_fields_fault(fault: &str) -> String {
    [fault].concat()
}

/// A signal it follows (definitions/tables/librarian/followed.ml) whose payload is not its channel's: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml.
///
/// protocol/specs/src/librarian/messages.json, /logged/2/fields/channel.
pub fn librarian_messages_logged_signal_malformed_fields_channel(channel: &str) -> String {
    [channel].concat()
}

/// A signal it follows (definitions/tables/librarian/followed.ml) whose payload is not its channel's: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml.
///
/// protocol/specs/src/librarian/messages.json, /logged/2/fields/fault.
pub fn librarian_messages_logged_signal_malformed_fields_fault(fault: &str) -> String {
    [fault].concat()
}

/// A view that only adds to an answer and cannot be read (LIBRARIAN.md § What a failed read does): `{resourceId}` is the resource it is the view of. `error` says why.
///
/// protocol/specs/src/librarian/messages.json, /logged/3/fields/resourceId.
pub fn librarian_messages_logged_view_unread_fields_resource_id(resource_id: &str) -> String {
    [resource_id].concat()
}

/// A resource of a lexical page whose bytes, which are its text, cannot be read or decoded (LIBRARIAN.md § Text search): `{resourceId}` is the resource. `error` says why.
///
/// protocol/specs/src/librarian/messages.json, /logged/5/fields/resourceId.
pub fn librarian_messages_logged_preview_unread_fields_resource_id(resource_id: &str) -> String {
    [resource_id].concat()
}

/// A reply that cannot be sent, once the transport gives up (LIBRARIAN.md § Order): `{channel}` is the channel of the request. `correlationId` is the request's, and `error` says why.
///
/// protocol/specs/src/librarian/messages.json, /logged/6/fields/channel.
pub fn librarian_messages_logged_reply_unsent_fields_channel(channel: &str) -> String {
    [channel].concat()
}

/// The failure that tells whoever asked of a `reply-unsent`, where it cannot be sent either: `{channel}` is the channel of the request. `correlationId` is the request's, and `error` says why.
///
/// protocol/specs/src/librarian/messages.json, /logged/7/fields/channel.
pub fn librarian_messages_logged_failure_unsent_fields_channel(channel: &str) -> String {
    [channel].concat()
}

/// A reference search (LIBRARIAN.md § Reference search) that had neighbours the graph does not hold, or could not read, and the views do, so that each is described from its view: `{count}` is how many, in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /logged/10/fields/count.
pub fn librarian_messages_logged_neighbours_from_views_fields_count(count: &str) -> String {
    [count].concat()
}

/// A reference search (LIBRARIAN.md § Reference search) that had resources the vector index answered the graph does not hold, or could not read, and the views do, so that each is described from its view: `{count}` is how many, in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /logged/11/fields/count.
pub fn librarian_messages_logged_vector_hits_from_views_fields_count(count: &str) -> String {
    [count].concat()
}

/// A text search answered by meaning (LIBRARIAN.md § Text search) that had resources on its page the graph does not hold, or could not read, and the views do, so that each is described from its view: `{count}` is how many, in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /logged/12/fields/count.
pub fn librarian_messages_logged_text_hits_from_views_fields_count(count: &str) -> String {
    [count].concat()
}

/// A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of those are kept and are not, each in decimal digits. `topScore` and `bottomScore` are the highest and the lowest score of those resources, each null where there are none, and `floor` the semantic floor: three numbers.
///
/// protocol/specs/src/librarian/messages.json, /logged/13/fields/chunkHits.
pub fn librarian_messages_logged_text_scores_fields_chunk_hits(chunk_hits: &str) -> String {
    [chunk_hits].concat()
}

/// A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of those are kept and are not, each in decimal digits. `topScore` and `bottomScore` are the highest and the lowest score of those resources, each null where there are none, and `floor` the semantic floor: three numbers.
///
/// protocol/specs/src/librarian/messages.json, /logged/13/fields/resources.
pub fn librarian_messages_logged_text_scores_fields_resources(resources: &str) -> String {
    [resources].concat()
}

/// A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of those are kept and are not, each in decimal digits. `topScore` and `bottomScore` are the highest and the lowest score of those resources, each null where there are none, and `floor` the semantic floor: three numbers.
///
/// protocol/specs/src/librarian/messages.json, /logged/13/fields/aboveFloor.
pub fn librarian_messages_logged_text_scores_fields_above_floor(above_floor: &str) -> String {
    [above_floor].concat()
}

/// A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of those are kept and are not, each in decimal digits. `topScore` and `bottomScore` are the highest and the lowest score of those resources, each null where there are none, and `floor` the semantic floor: three numbers.
///
/// protocol/specs/src/librarian/messages.json, /logged/13/fields/belowFloor.
pub fn librarian_messages_logged_text_scores_fields_below_floor(below_floor: &str) -> String {
    [below_floor].concat()
}

/// A gather of a resource the views hold, and the graph did not come to hold within the wait for it (LIBRARIAN.md § The two waits): `{resourceId}` is the resource, and `{lastSequence}` the sequence number its view states, in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /logged/15/fields/resourceId.
pub fn librarian_messages_logged_graph_behind_fields_resource_id(resource_id: &str) -> String {
    [resource_id].concat()
}

/// A gather of a resource the views hold, and the graph did not come to hold within the wait for it (LIBRARIAN.md § The two waits): `{resourceId}` is the resource, and `{lastSequence}` the sequence number its view states, in decimal digits.
///
/// protocol/specs/src/librarian/messages.json, /logged/15/fields/lastSequence.
pub fn librarian_messages_logged_graph_behind_fields_last_sequence(last_sequence: &str) -> String {
    [last_sequence].concat()
}

/// A gather of a resource whose bytes the Smelter decided nothing of within the settle bound (LIBRARIAN.md § The waits): `{resourceId}` is the resource.
///
/// protocol/specs/src/librarian/messages.json, /logged/16/fields/resourceId.
pub fn librarian_messages_logged_index_unsettled_fields_resource_id(resource_id: &str) -> String {
    [resource_id].concat()
}

/// A request for what refers to a resource, before anything is read (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource, and `{motivation}` the motivation the request names, or `all` where it names none.
///
/// protocol/specs/src/librarian/messages.json, /logged/17/fields/resourceId.
pub fn librarian_messages_logged_citations_sought_fields_resource_id(resource_id: &str) -> String {
    [resource_id].concat()
}

/// A request for what refers to a resource, before anything is read (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource, and `{motivation}` the motivation the request names, or `all` where it names none.
///
/// protocol/specs/src/librarian/messages.json, /logged/17/fields/motivation.
pub fn librarian_messages_logged_citations_sought_fields_motivation(motivation: &str) -> String {
    [motivation].concat()
}

/// A resource a page's annotations are on (LIBRARIAN.md § What refers to a resource) that the graph does not hold, or could not read, and the views do: `{resourceId}` is the resource.
///
/// protocol/specs/src/librarian/messages.json, /logged/18/fields/resourceId.
pub fn librarian_messages_logged_citing_from_view_fields_resource_id(resource_id: &str) -> String {
    [resource_id].concat()
}

/// A resource a page's annotations are on that neither the graph nor a view that can be read describes, so that its entries state no name (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource. Where its view could not be read, `view-unread` is logged too.
///
/// protocol/specs/src/librarian/messages.json, /logged/19/fields/resourceId.
pub fn librarian_messages_logged_citing_undescribed_fields_resource_id(
    resource_id: &str,
) -> String {
    [resource_id].concat()
}

/// What a page's conversations are called could not be read from the Archivist, so that their entries state no title (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource they refer to. `error` says why.
///
/// protocol/specs/src/librarian/messages.json, /logged/20/fields/resourceId.
pub fn librarian_messages_logged_conversations_untitled_fields_resource_id(
    resource_id: &str,
) -> String {
    [resource_id].concat()
}

/// The one line the service writes to stderr, its refusal in place of `{refusal}`, before it exits.
///
/// protocol/specs/src/service-environment/boot-refusals.json, /line.
pub fn service_environment_boot_refusals_line(refusal: &str) -> String {
    ["[fatal] ", refusal].concat()
}

/// Started without `--config <path>` or `--config=<path>` naming a path.
///
/// protocol/specs/src/service-environment/boot-refusals.json, /refusals/0/refusal.
pub fn service_environment_boot_refusals_refusals_unnamed(service: &str) -> String {
    [
        "The ",
        service,
        "'s configuration document is not named: start it with --config ",
        "<path>",
    ]
    .concat()
}

/// The path names no file the service can read: `{path}` is the path as it was given, and `{reason}` the system's reason, which varies.
///
/// protocol/specs/src/service-environment/boot-refusals.json, /refusals/1/refusal.
pub fn service_environment_boot_refusals_refusals_unreadable(
    service: &str,
    path: &str,
    reason: &str,
    schema: &str,
) -> String {
    [
        "Cannot read the ",
        service,
        "'s configuration document at ",
        path,
        " (",
        reason,
        "). The launcher writes it; a ",
        service,
        " started another way is given one (",
        schema,
        " in protocol/specs/).",
    ]
    .concat()
}

/// The file is not JSON: `{path}` is the path as it was given, and `{reason}` the parser's reason, which varies.
///
/// protocol/specs/src/service-environment/boot-refusals.json, /refusals/2/refusal.
pub fn service_environment_boot_refusals_refusals_not_json(path: &str, reason: &str) -> String {
    [path, " is not JSON: ", reason].concat()
}

/// The document is not its schema's: `{path}` is the path as it was given, and `{fault}` the document's first fault, named as a payload's is (TRANSPORT-CONTRACT.md § Identity), in the words definitions/tables/client/fault_words.ml says one in. A Gateway's `signal` of `nats` with no `servers`, which its schema does not refuse, `lacks` `signal.servers`.
///
/// protocol/specs/src/service-environment/boot-refusals.json, /refusals/3/refusal.
pub fn service_environment_boot_refusals_refusals_invalid(
    path: &str,
    service: &str,
    schema: &str,
    fault: &str,
) -> String {
    [
        path,
        " is not a ",
        service,
        " configuration document (",
        schema,
        "): ",
        fault,
    ]
    .concat()
}

/// `XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is unset or empty: `{missing}` is each that is, in that order, joined by ` and `.
///
/// protocol/specs/src/service-environment/boot-refusals.json, /refusals/4/refusal.
pub fn service_environment_boot_refusals_refusals_no_service_account(
    missing: &str,
    service: &str,
) -> String {
    [
        missing,
        " not set \u{2014} this ",
        service,
        " has no service account to sign in with.\nThe launcher passes ",
        "both for each service it starts; a ",
        service,
        " started another way needs the client its realm registers for ",
        "it (XYNOLOG_OIDC_CLIENT_ID=xynolog-",
        service,
        ").",
    ]
    .concat()
}

/// A member of the document names an environment variable that is unset or empty: `{field}` is the member's JSON pointer, and `{name}` the variable.
///
/// protocol/specs/src/service-environment/boot-refusals.json, /refusals/5/refusal.
pub fn service_environment_boot_refusals_refusals_unset(field: &str, name: &str) -> String {
    [
        field,
        " names the environment variable ",
        name,
        ", which is not set",
    ]
    .concat()
}

/// The lines of a service's logger. A line of the `simple` format.
///
/// protocol/specs/src/service-telemetry/log-lines.json, /logger/simple.
pub fn service_telemetry_log_lines_logger_simple(
    timestamp: &str,
    level: &str,
    message: &str,
) -> String {
    [timestamp, " [", level, "] ", message].concat()
}

/// The line the supervisor writes when it starts a service. The line.
///
/// protocol/specs/src/service-telemetry/log-lines.json, /supervisor/line.
pub fn service_telemetry_log_lines_supervisor_line(time: &str, name: &str, count: &str) -> String {
    [
        "[supervise ",
        time,
        "] starting ",
        name,
        " (rapid failures so far: ",
        count,
        ")",
    ]
    .concat()
}

/// The line the supervisor writes when it starts a service. What a service counts the lines that hold of, for each of its lives.
///
/// protocol/specs/src/service-telemetry/log-lines.json, /supervisor/counted.
pub fn service_telemetry_log_lines_supervisor_counted(name: &str) -> String {
    ["starting ", name].concat()
}

/// A knowledge base that answered `browse:kb-requested` with the domain the service's document names for it, which the service then serves (LIBRARIAN.md § Boot, SMELTER.md § Boot, WEAVER.md § Boot, WORKER-SERVICE.md R1): `{domain}` is that domain, and `{did}` the DID the knowledge base names the service's agent by.
///
/// protocol/specs/src/service-telemetry/messages.json, /logged/0/fields/domain.
pub fn service_telemetry_messages_logged_confirmed_fields_domain(domain: &str) -> String {
    [domain].concat()
}

/// A knowledge base that answered `browse:kb-requested` with the domain the service's document names for it, which the service then serves (LIBRARIAN.md § Boot, SMELTER.md § Boot, WEAVER.md § Boot, WORKER-SERVICE.md R1): `{domain}` is that domain, and `{did}` the DID the knowledge base names the service's agent by.
///
/// protocol/specs/src/service-telemetry/messages.json, /logged/0/fields/did.
pub fn service_telemetry_messages_logged_confirmed_fields_did(did: &str) -> String {
    [did].concat()
}

/// An attribute of the resource the services' spans and metrics are exported under. Its value when nothing says another, with `{service}` the service's name.
///
/// protocol/specs/src/service-telemetry/telemetry.json, /resource/0/default.
pub fn service_telemetry_telemetry_resource_service_name(service: &str) -> String {
    ["xynolog-", service].concat()
}

/// A resource the Smelter decided not to index (SMELTER.md § What it decides): `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled` carries, `{mediaType}` the media type its bytes were read as, and `{checksum}` the checksum of those bytes.
///
/// protocol/specs/src/smelter/messages.json, /logged/0/fields/resourceId.
pub fn smelter_messages_logged_not_indexed_fields_resource_id(resource_id: &str) -> String {
    [resource_id].concat()
}

/// A resource the Smelter decided not to index (SMELTER.md § What it decides): `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled` carries, `{mediaType}` the media type its bytes were read as, and `{checksum}` the checksum of those bytes.
///
/// protocol/specs/src/smelter/messages.json, /logged/0/fields/reason.
pub fn smelter_messages_logged_not_indexed_fields_reason(reason: &str) -> String {
    [reason].concat()
}

/// A resource the Smelter decided not to index (SMELTER.md § What it decides): `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled` carries, `{mediaType}` the media type its bytes were read as, and `{checksum}` the checksum of those bytes.
///
/// protocol/specs/src/smelter/messages.json, /logged/0/fields/contentType.
pub fn smelter_messages_logged_not_indexed_fields_content_type(media_type: &str) -> String {
    [media_type].concat()
}

/// A resource the Smelter decided not to index (SMELTER.md § What it decides): `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled` carries, `{mediaType}` the media type its bytes were read as, and `{checksum}` the checksum of those bytes.
///
/// protocol/specs/src/smelter/messages.json, /logged/0/fields/contentChecksum.
pub fn smelter_messages_logged_not_indexed_fields_content_checksum(checksum: &str) -> String {
    [checksum].concat()
}

/// A resource whose bytes the Smelter could not read (SMELTER.md § What it decides): `{resourceId}` is the resource. `error` says why.
///
/// protocol/specs/src/smelter/messages.json, /logged/1/fields/resourceId.
pub fn smelter_messages_logged_content_unread_fields_resource_id(resource_id: &str) -> String {
    [resource_id].concat()
}

/// An event the Smelter could not apply because its embedding provider failed a request (SMELTER.md § The embedding provider): `{resourceId}` is the event's resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}` the model it was asked for, and `{status}` the status it answered with. `slice` is which request of the batch it was, and `error` says why.
///
/// protocol/specs/src/smelter/messages.json, /logged/2/fields/resourceId.
pub fn smelter_messages_logged_event_failed_fields_resource_id(resource_id: &str) -> String {
    [resource_id].concat()
}

/// An event the Smelter could not apply because its embedding provider failed a request (SMELTER.md § The embedding provider): `{resourceId}` is the event's resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}` the model it was asked for, and `{status}` the status it answered with. `slice` is which request of the batch it was, and `error` says why.
///
/// protocol/specs/src/smelter/messages.json, /logged/2/fields/provider.
pub fn smelter_messages_logged_event_failed_fields_provider(provider: &str) -> String {
    [provider].concat()
}

/// An event the Smelter could not apply because its embedding provider failed a request (SMELTER.md § The embedding provider): `{resourceId}` is the event's resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}` the model it was asked for, and `{status}` the status it answered with. `slice` is which request of the batch it was, and `error` says why.
///
/// protocol/specs/src/smelter/messages.json, /logged/2/fields/model.
pub fn smelter_messages_logged_event_failed_fields_model(model: &str) -> String {
    [model].concat()
}

/// An event the Smelter could not apply because its embedding provider failed a request (SMELTER.md § The embedding provider): `{resourceId}` is the event's resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}` the model it was asked for, and `{status}` the status it answered with. `slice` is which request of the batch it was, and `error` says why.
///
/// protocol/specs/src/smelter/messages.json, /logged/2/fields/status.
pub fn smelter_messages_logged_event_failed_fields_status(status: &str) -> String {
    [status].concat()
}

/// A frame on a channel of the record that carries no recorded event (WEAVER.md § What it follows): `{channel}` is the channel. `error` says why it carries none.
///
/// protocol/specs/src/weaver/messages.json, /logged/0/fields/channel.
pub fn weaver_messages_logged_frame_unrecorded_fields_channel(channel: &str) -> String {
    [channel].concat()
}

/// A resource of the catalog that the graph does not have (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.
///
/// protocol/specs/src/weaver/messages.json, /logged/1/fields/resourceId.
pub fn weaver_messages_logged_divergent_missing_node_fields_resource_id(
    resource_id: &str,
) -> String {
    [resource_id].concat()
}

/// A resource of the catalog whose archived flag in the graph is not the record's (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.
///
/// protocol/specs/src/weaver/messages.json, /logged/2/fields/resourceId.
pub fn weaver_messages_logged_divergent_archived_mismatch_fields_resource_id(
    resource_id: &str,
) -> String {
    [resource_id].concat()
}

/// A resource of the catalog whose entity types in the graph are not the record's (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.
///
/// protocol/specs/src/weaver/messages.json, /logged/3/fields/resourceId.
pub fn weaver_messages_logged_divergent_entity_types_mismatch_fields_resource_id(
    resource_id: &str,
) -> String {
    [resource_id].concat()
}

/// A resource of the catalog of which the graph and the record do not hold the same annotations (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.
///
/// protocol/specs/src/weaver/messages.json, /logged/4/fields/resourceId.
pub fn weaver_messages_logged_divergent_annotation_set_mismatch_fields_resource_id(
    resource_id: &str,
) -> String {
    [resource_id].concat()
}

/// A resource of the catalog with an annotation in the graph whose creator the record does not state (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.
///
/// protocol/specs/src/weaver/messages.json, /logged/5/fields/resourceId.
pub fn weaver_messages_logged_divergent_annotation_creator_unrecorded_fields_resource_id(
    resource_id: &str,
) -> String {
    [resource_id].concat()
}

/// A resource of the catalog with an annotation in the graph that is not what the graph is to hold of the record's (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.
///
/// protocol/specs/src/weaver/messages.json, /logged/6/fields/resourceId.
pub fn weaver_messages_logged_divergent_annotation_content_mismatch_fields_resource_id(
    resource_id: &str,
) -> String {
    [resource_id].concat()
}

/// A conversation of the knowledge base that the graph does not have (WEAVER.md § Reconcile), before it is healed: `{conversationId}` is the conversation.
///
/// protocol/specs/src/weaver/messages.json, /logged/7/fields/conversationId.
pub fn weaver_messages_logged_divergent_missing_conversation_fields_conversation_id(
    conversation_id: &str,
) -> String {
    [conversation_id].concat()
}

/// A conversation of the knowledge base of which the graph and the record do not hold the same turns, each after the same one and with the same message (WEAVER.md § Reconcile), before it is healed: `{conversationId}` is the conversation.
///
/// protocol/specs/src/weaver/messages.json, /logged/8/fields/conversationId.
pub fn weaver_messages_logged_divergent_conversation_turns_mismatch_fields_conversation_id(
    conversation_id: &str,
) -> String {
    [conversation_id].concat()
}

/// A conversation of the knowledge base in which the graph and the record do not say a model was given the same texts (WEAVER.md § Reconcile), before it is healed: `{conversationId}` is the conversation.
///
/// protocol/specs/src/weaver/messages.json, /logged/9/fields/conversationId.
pub fn weaver_messages_logged_divergent_conversation_given_mismatch_fields_conversation_id(
    conversation_id: &str,
) -> String {
    [conversation_id].concat()
}

/// A `weave:rebuild` whose payload is not its channel's (WEAVER.md § Rebuild): `{fault}` is the payload's first fault, in the words TRANSPORT-CONTRACT.md § Identity says a fault in.
///
/// protocol/specs/src/weaver/messages.json, /logged/10/fields/error.
pub fn weaver_messages_logged_rebuild_malformed_fields_error(fault: &str) -> String {
    [fault].concat()
}

/// `XYNOLOG_OIDC_CLIENT_KEY` is unset or empty.
///
/// protocol/specs/src/worker/messages.json, /boot/4/refusal.
pub fn worker_messages_boot_key_unset() -> String {
    [
        "XYNOLOG_OIDC_CLIENT_KEY is not set in the worker's environment: ",
        "a worker signs in as a service account",
    ]
    .concat()
}

/// `XYNOLOG_OIDC_CLIENT_KEY` is not a PEM private key the service can read without a passphrase.
///
/// protocol/specs/src/worker/messages.json, /boot/5/refusal.
pub fn worker_messages_boot_key_unreadable() -> String {
    [
        "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not an ",
        "unencrypted PEM private key",
    ]
    .concat()
}

/// `XYNOLOG_OIDC_CLIENT_KEY` is a private key that is not RSA.
///
/// protocol/specs/src/worker/messages.json, /boot/6/refusal.
pub fn worker_messages_boot_key_not_rsa() -> String {
    [
        "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not an ",
        "RSA key: a worker signs its assertions with RS256",
    ]
    .concat()
}

/// An engine names, by its `apiKeyEnv`, a variable that is unset or empty: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /boot/7/refusal.
pub fn worker_messages_boot_api_key_unset(knowledge_base: &str, engine: &str) -> String {
    [
        "knowledgeBases[",
        knowledge_base,
        "].engines[",
        engine,
        "].apiKeyEnv names a variable that is not set in the worker's ",
        "environment",
    ]
    .concat()
}

/// An engine whose provider always takes a key (definitions/tables/inference/provider_keys.ml) names no variable for one by its `apiKeyEnv`: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, `{provider}` its provider, and `{refused}` `factory`'s `key-required`.
///
/// protocol/specs/src/worker/messages.json, /boot/8/refusal.
pub fn worker_messages_boot_api_key_unnamed(
    knowledge_base: &str,
    engine: &str,
    provider: &str,
    refused: &str,
) -> String {
    [
        "knowledgeBases[",
        knowledge_base,
        "].engines[",
        engine,
        "].apiKeyEnv is not stated, and knowledgeBases[",
        knowledge_base,
        "].engines[",
        engine,
        "].engine.provider is ",
        provider,
        ": ",
        refused,
    ]
    .concat()
}

/// An engine whose client is made with what the model catalogue says of its model, where the file `modelCatalogue` names cannot be read, states nothing of the model, or names a least reasoning effort the provider has no level for: `{catalogue}` is `modelCatalogue`, `{knowledgeBase}` the index of the engine's knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, and `{refused}` `factory`'s `catalogue-unreadable`, `catalogue-lacks-model` or `effort-unsendable`.
///
/// protocol/specs/src/worker/messages.json, /boot/9/refusal.
pub fn worker_messages_boot_catalogue_refused(
    catalogue: &str,
    knowledge_base: &str,
    engine: &str,
    refused: &str,
) -> String {
    [
        "modelCatalogue names ",
        catalogue,
        ", which does not serve knowledgeBases[",
        knowledge_base,
        "].engines[",
        engine,
        "]: ",
        refused,
    ]
    .concat()
}

/// An engine of a provider the implementation makes no client of, or can make none of: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, `{provider}` its provider, and `{refused}` `factory`'s `not-made` or `unready`.
///
/// protocol/specs/src/worker/messages.json, /boot/10/refusal.
pub fn worker_messages_boot_provider_unmade(
    knowledge_base: &str,
    engine: &str,
    provider: &str,
    refused: &str,
) -> String {
    [
        "knowledgeBases[",
        knowledge_base,
        "].engines[",
        engine,
        "].engine.provider is ",
        provider,
        ": ",
        refused,
    ]
    .concat()
}

/// Two of `knowledgeBases` name one `domain`: `{later}` is the index of the later, and `{earlier}` of the earlier, each in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /boot/11/refusal.
pub fn worker_messages_boot_domain_twice(later: &str, earlier: &str) -> String {
    [
        "knowledgeBases[",
        later,
        "].domain is the domain of knowledgeBases[",
        earlier,
        "]: a worker serves a knowledge base once",
    ]
    .concat()
}

/// An engine with a model whose `jobs` name one that yields an anchored text: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, `{engine}` its index in that one's `engines`, and `{filter}` that of the first such filter in its `jobs`, each in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /boot/12/refusal.
pub fn worker_messages_boot_text_by_a_model(
    knowledge_base: &str,
    engine: &str,
    filter: &str,
) -> String {
    [
        "knowledgeBases[",
        knowledge_base,
        "].engines[",
        engine,
        "].jobs[",
        filter,
        "] is for an anchored text, which is read from a file and not ",
        "asked of a model: an engine that `reads` that type of file ",
        "gives it",
    ]
    .concat()
}

/// An engine that reads files, where a process the service opens them in cannot be started, or its program does not say its version: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, `{program}` the program's name, and `{why}` the system's reason, which varies.
///
/// protocol/specs/src/worker/messages.json, /boot/13/refusal.
pub fn worker_messages_boot_reader_unready(
    knowledge_base: &str,
    engine: &str,
    program: &str,
    why: &str,
) -> String {
    [
        "knowledgeBases[",
        knowledge_base,
        "].engines[",
        engine,
        "] reads files with ",
        program,
        ", which cannot be run: ",
        why,
    ]
    .concat()
}

/// Every knowledge base refused the service before any was confirmed.
///
/// protocol/specs/src/worker/messages.json, /boot/14/refusal.
pub fn worker_messages_boot_none_admits() -> String {
    [
        "No knowledge base admits this worker: each of its ",
        "knowledgeBases refused it",
    ]
    .concat()
}

/// The service cannot listen on its `port`: `{port}` is the port, in decimal digits, and `{why}` the system's reason, which varies.
///
/// protocol/specs/src/worker/messages.json, /boot/15/refusal.
pub fn worker_messages_boot_cannot_listen(port: &str, why: &str) -> String {
    ["Cannot listen on port ", port, ": ", why].concat()
}

/// How an error names the job, by its type, as `{job}`: `{motivation}` is a mark job's motivation, and `{yields}` what a yield job yields.
///
/// protocol/specs/src/worker/messages.json, /job/mark.
pub fn worker_messages_job_mark(motivation: &str) -> String {
    ["mark (", motivation, ")"].concat()
}

/// How an error names the job, by its type, as `{job}`: `{motivation}` is a mark job's motivation, and `{yields}` what a yield job yields.
///
/// protocol/specs/src/worker/messages.json, /job/yield.
pub fn worker_messages_job_yield(yields: &str) -> String {
    ["yield (", yields, ")"].concat()
}

/// A job on a resource whose media type has no text the worker can read: `{resourceId}` is the resource, and `{mediaType}` its media type.
///
/// protocol/specs/src/worker/messages.json, /errors/0/error.
pub fn worker_messages_errors_unextractable(
    job: &str,
    resource_id: &str,
    media_type: &str,
) -> String {
    [
        "Cannot run ",
        job,
        " on resource ",
        resource_id,
        ": media type '",
        media_type,
        "' has no extractable text to analyze",
    ]
    .concat()
}

/// A mark job on a resource whose text is derived, and that has no text read from its display's bytes: `{resourceId}` is the resource.
///
/// protocol/specs/src/worker/messages.json, /errors/1/error.
pub fn worker_messages_errors_text_not_yet(job: &str, resource_id: &str) -> String {
    [
        "Cannot run ",
        job,
        " on resource ",
        resource_id,
        ": it has no anchored text yet",
    ]
    .concat()
}

/// Such a job, where the job for that text that ended last has failed (WORKER-SERVICE.md N4): `{resourceId}` is the resource, and `{why}` that job's `error`.
///
/// protocol/specs/src/worker/messages.json, /errors/2/error.
pub fn worker_messages_errors_text_not_made(job: &str, resource_id: &str, why: &str) -> String {
    [
        "Cannot run ",
        job,
        " on resource ",
        resource_id,
        ": its text could not be made: ",
        why,
    ]
    .concat()
}

/// A job a worker held that showed no activity for `heldJobStallMs` of definitions/tables/client/timing.ml (WORKER-SERVICE.md R3): `{minutes}` is that, in minutes, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /errors/3/error.
pub fn worker_messages_errors_job_stalled(minutes: &str) -> String {
    [
        "The job stalled: nothing was heard of it for ",
        minutes,
        " minutes",
    ]
    .concat()
}

/// A job a worker held when its work at the knowledge base ended for any other trouble (WORKER-SERVICE.md R3): `{why}` is what the trouble was.
///
/// protocol/specs/src/worker/messages.json, /errors/4/error.
pub fn worker_messages_errors_base_in_trouble(why: &str) -> String {
    ["The worker had to start again while it did the job: ", why].concat()
}

/// A mark job on a resource whose text is derived by the description the job read, and that has no derived text (`no-map`) by the time the job asks for it: `{resourceId}` is the resource.
///
/// protocol/specs/src/worker/messages.json, /errors/5/error.
pub fn worker_messages_errors_display_changed(job: &str, resource_id: &str) -> String {
    [
        "Cannot run ",
        job,
        " on resource ",
        resource_id,
        ": its content was replaced while the job was reading it",
    ]
    .concat()
}

/// A job for a resource's anchored text, where a process that reads the file cannot be started (WORKER-SERVICE.md W6): `{resourceId}` is the resource, `{program}` the program's name, and `{why}` the system's reason, which varies.
///
/// protocol/specs/src/worker/messages.json, /errors/6/error.
pub fn worker_messages_errors_reader_unstarted(
    job: &str,
    resource_id: &str,
    program: &str,
    why: &str,
) -> String {
    [
        "Cannot run ",
        job,
        " on resource ",
        resource_id,
        ": ",
        program,
        " could not be started: ",
        why,
    ]
    .concat()
}

/// A job for a resource's anchored text, where a process that reads the file ended before its answer was whole, or was ended, and so did the one started after it (WORKER-SERVICE.md W6): `{resourceId}` is the resource, `{program}` the program's name, and `{why}` how the second ended, which varies.
///
/// protocol/specs/src/worker/messages.json, /errors/7/error.
pub fn worker_messages_errors_reader_ended_again(
    job: &str,
    resource_id: &str,
    program: &str,
    why: &str,
) -> String {
    [
        "Cannot run ",
        job,
        " on resource ",
        resource_id,
        ": ",
        program,
        " ended twice before its answer was whole: ",
        why,
    ]
    .concat()
}

/// A job for a resource's anchored text, where the document was not read to its end in the time it has, which goes by its pages and by the size of its images (WORKER-SERVICE.md W6): `{resourceId}` is the resource, and `{pages}` how many pages it has, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /errors/8/error.
pub fn worker_messages_errors_document_overdue(
    job: &str,
    resource_id: &str,
    pages: &str,
) -> String {
    [
        "Cannot run ",
        job,
        " on resource ",
        resource_id,
        ": it was not read to its end in the time that its ",
        pages,
        " pages have",
    ]
    .concat()
}

/// A job the filters of the engine that took it do not take.
///
/// protocol/specs/src/worker/messages.json, /errors/9/error.
pub fn worker_messages_errors_not_served(job: &str) -> String {
    ["Worker not configured for job: ", job].concat()
}

/// A tagging job handed over without the schema it names.
///
/// protocol/specs/src/worker/messages.json, /errors/10/error.
pub fn worker_messages_errors_no_processor(job: &str) -> String {
    ["No processor for job: ", job].concat()
}

/// A model whose window leaves a piece 64 tokens or fewer: `{contextTokens}` is the window, `{scaffoldTokens}` the tokens of the prompt without its piece, and `{inputBudget}` what is left, each in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /errors/11/error.
pub fn worker_messages_errors_window_too_small(
    context_tokens: &str,
    scaffold_tokens: &str,
    input_budget: &str,
) -> String {
    [
        "Inference window too small for detection: context ",
        context_tokens,
        " tokens minus scaffold ",
        scaffold_tokens,
        " leaves an input budget of ",
        input_budget,
        " (need > 64). Use a model with a larger context window or ",
        "reduce the prompt scaffold.",
    ]
    .concat()
}

/// A generation the provider refused: `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml, `{status}` the refusal's status, in decimal digits, and `{message}` the words of its body's `error.message`, or the body as it was sent where it is not JSON whose `error` has a `message` that is a text.
///
/// protocol/specs/src/worker/messages.json, /errors/12/error.
pub fn worker_messages_errors_refused(called: &str, status: &str, message: &str) -> String {
    [called, " API error (", status, "): ", message].concat()
}

/// A generation that ended with no status and no whole answer, on every asking it was given (WORKER-SERVICE.md F10): its connection was not made, or ended first, as one that ends part of the way through a stream does, or with no message in it, or it held an event that is not JSON. `{model}` is the model, and `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml.
///
/// protocol/specs/src/worker/messages.json, /errors/13/error.
pub fn worker_messages_errors_generation_unanswered(model: &str, called: &str) -> String {
    [
        "Failed to generate with '",
        model,
        "' from ",
        called,
        ": no whole answer came",
    ]
    .concat()
}

/// A generation the provider says failed, for a reason that withholds nothing (WORKER-SERVICE.md F15): an OpenAI answer with a `status` of `failed`, or an `error` event in the stream an Anthropic answer is. `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml, `{code}` the OpenAI answer's `error.code` or the Anthropic event's `error.type`, or `unknown` where it states none, and `{why}` `stopDetails`' `explanation`, where its situation holds.
///
/// protocol/specs/src/worker/messages.json, /errors/14/error.
pub fn worker_messages_errors_generation_failed(called: &str, code: &str, why: &str) -> String {
    [called, " reported that the generation failed: ", code, why].concat()
}

/// An answer that cannot be read: `{detail}` is one of `details`, and `{stopReason}` why the model stopped: `end_turn` where it finished, `max_tokens` where it was cut off, the provider's own word for any other reason, and `unknown` where the provider states none.
///
/// protocol/specs/src/worker/messages.json, /errors/15/error.
pub fn worker_messages_errors_unreadable(detail: &str, stop_reason: &str) -> String {
    [
        "Structured response could not be read: ",
        detail,
        " (stop_reason: ",
        stop_reason,
        ")",
    ]
    .concat()
}

/// A refusal whose stated wait is over 120 seconds: `{failure}` is the refusal's error, `refused` or `limits-refused`, and `{said}` one of `waits`.
///
/// protocol/specs/src/worker/messages.json, /errors/16/error.
pub fn worker_messages_errors_wait_stated(failure: &str, said: &str) -> String {
    [
        failure,
        "; the provider said to wait (",
        said,
        "), which is longer than the 120 seconds this driver waits",
    ]
    .concat()
}

/// An answer the provider withheld (WORKER-SERVICE.md F12): `{reason}` is the provider's word for why, and `{why}` is made of `stopDetails`' parts, each where its situation holds. The word is `refusal` of an Anthropic answer whose `stop_reason` is that, and of an OpenAI answer that holds a part of `type` `refusal`; `content_filter` of an OpenAI answer that is incomplete for that reason, and the `error.code` of one that failed for what was asked; and of a Google answer its `promptFeedback.blockReason`, or its candidate's `finishReason`. A streamed Anthropic answer states its `stop_details` on its `message_delta` event, beside its `stop_reason`.
///
/// protocol/specs/src/worker/messages.json, /errors/17/error.
pub fn worker_messages_errors_withheld(reason: &str, why: &str) -> String {
    ["The provider withheld its answer: ", reason, why].concat()
}

/// A mark job on an Anthropic model the Models API does not report strict structured outputs for: `{model}` is the model.
///
/// protocol/specs/src/worker/messages.json, /errors/18/error.
pub fn worker_messages_errors_no_structured_outputs(model: &str) -> String {
    [
        "Model '",
        model,
        "' does not report support for strict structured outputs (Models ",
        "API capabilities.structured_outputs). It is refused: a ",
        "generation the provider does not hold to the schema can come ",
        "back unreadable. Give the agent that does this work a model ",
        "that reports supported: true.",
    ]
    .concat()
}

/// A generation of an array of objects on a Google, an OpenAI or a Together engine whose model the model catalogue does not say holds a reply to a schema, whether it says that it does not or says nothing of it: `{model}` is the model.
///
/// protocol/specs/src/worker/messages.json, /errors/19/error.
pub fn worker_messages_errors_catalogue_no_structured_outputs(model: &str) -> String {
    [
        "Model '",
        model,
        "' is not known to hold a reply to a JSON Schema: the model ",
        "catalogue does not say that it does. It is refused: a ",
        "generation the provider does not hold to the schema can come ",
        "back unreadable. Give the agent that does this work a model the ",
        "catalogue says holds a reply to a schema.",
    ]
    .concat()
}

/// A request that learns a model's limits refused: `{model}` is the model, `{source}` what was asked, `said`'s row for the provider, `{status}` the status, in decimal digits, and `{message}` what `refused` fills its `{message}` with.
///
/// protocol/specs/src/worker/messages.json, /errors/20/error.
pub fn worker_messages_errors_limits_refused(
    model: &str,
    source: &str,
    status: &str,
    message: &str,
) -> String {
    [
        "Failed to discover model limits for '",
        model,
        "' from ",
        source,
        ": refused with status ",
        status,
        ": ",
        message,
    ]
    .concat()
}

/// A request that learns a model's limits that ended with no status and no whole answer, on every asking it was given: `{model}` is the model, and `{source}` what was asked, `said`'s row for the provider.
///
/// protocol/specs/src/worker/messages.json, /errors/21/error.
pub fn worker_messages_errors_limits_unanswered(model: &str, source: &str) -> String {
    [
        "Failed to discover model limits for '",
        model,
        "' from ",
        source,
        ": no whole answer came",
    ]
    .concat()
}

/// A request that learns a model's limits answered without them: `{model}` is the model, and `{source}` what was asked, `said`'s row for the provider. An Ollama's `/api/show` states no context length (WORKER-SERVICE.md M2). Anthropic's Models API states no `max_input_tokens` or no `max_tokens`, or either as null (M5). Google's `models.get` states no `inputTokenLimit` or no `outputTokenLimit` (M6). Together's model list is no array, or has no entry for the model (M8).
///
/// protocol/specs/src/worker/messages.json, /errors/22/error.
pub fn worker_messages_errors_limits_unstated(model: &str, source: &str) -> String {
    [
        "Failed to discover model limits for '",
        model,
        "' from ",
        source,
        ": its answer states none",
    ]
    .concat()
}

/// A yield job for a media type the worker does not generate: `{mediaType}` is the job's `outputMediaType`, and `{generatable}` each media type definitions/tables/media_types/registry.ml says is generatable, in its order, joined by ` or `.
///
/// protocol/specs/src/worker/messages.json, /errors/23/error.
pub fn worker_messages_errors_unsupported_output(media_type: &str, generatable: &str) -> String {
    [
        "Unsupported outputMediaType for generation: ",
        media_type,
        ". Generation produces ",
        generatable,
        ".",
    ]
    .concat()
}

/// A generation on an Ollama engine whose prompt and length are together over its model's window, in tokens as WORKER-SERVICE.md D3 counts them, refused before it is asked: a yield job's (Y2), and any other the engine's driver is asked for, a Librarian's among them. `{promptTokens}` is the tokens of the prompt, `{maxTokens}` the tokens asked for, a yield job's `maxTokens`, `{model}` the model, and `{contextTokens}` its window, each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /errors/24/error.
pub fn worker_messages_errors_over_window(
    prompt_tokens: &str,
    max_tokens: &str,
    model: &str,
    context_tokens: &str,
) -> String {
    [
        "The prompt (~",
        prompt_tokens,
        " tokens) and the ",
        max_tokens,
        " tokens asked for are together over the context window of '",
        model,
        "' (",
        context_tokens,
        " tokens)",
    ]
    .concat()
}

/// A yield job to PDF whose model was cut off in a source that does not compile (Y12): `{maxTokens}` is the tokens asked for, in decimal digits, and `{said}` what the compiler said, which varies, or `said`'s `compile-timed-out` or `compile-outgrew`.
///
/// protocol/specs/src/worker/messages.json, /errors/25/error.
pub fn worker_messages_errors_pdf_cut_off(max_tokens: &str, said: &str) -> String {
    [
        "Generation stopped at the maxTokens ceiling (",
        max_tokens,
        " tokens) and the cut-off Typst source does not compile \u{2014} ",
        "repair cannot help; raise maxTokens. Compile error: ",
        said,
    ]
    .concat()
}

/// A yield job to PDF whose source did not compile, and neither did either repair of it (Y12): `{said}` is what the compiler said of the last, which varies, or `said`'s `compile-timed-out` or `compile-outgrew`.
///
/// protocol/specs/src/worker/messages.json, /errors/26/error.
pub fn worker_messages_errors_pdf_uncompiled(said: &str) -> String {
    ["Typst compilation failed after 2 repair attempts: ", said].concat()
}

/// A yield job that made a document of more than 209715200 bytes (Y14): `{bytes}` is how many it is, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /errors/27/error.
pub fn worker_messages_errors_output_too_large(bytes: &str) -> String {
    [
        "Generated artifact exceeds the output byte budget: ",
        bytes,
        " bytes > 209715200. Refusing a runaway generation.",
    ]
    .concat()
}

/// A provider that always takes a key, given none: `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml.
///
/// protocol/specs/src/worker/messages.json, /factory/0/refused.
pub fn worker_messages_factory_key_required(called: &str) -> String {
    ["api_key is required for the ", called, " inference client"].concat()
}

/// A provider whose client is made with what the model catalogue says of its model, where the catalogue's file cannot be read as one: `{why}` is the reader's reason, which varies.
///
/// protocol/specs/src/worker/messages.json, /factory/1/refused.
pub fn worker_messages_factory_catalogue_unreadable(why: &str) -> String {
    ["the model catalogue cannot be read: ", why].concat()
}

/// A provider whose client is made with what the model catalogue says of its model, where the catalogue states nothing of that model: `{generatedAt}` is when the catalogue says it was made, as it says it, `{model}` the model, and `{provider}` the provider.
///
/// protocol/specs/src/worker/messages.json, /factory/2/refused.
pub fn worker_messages_factory_catalogue_lacks_model(
    generated_at: &str,
    model: &str,
    provider: &str,
) -> String {
    [
        "the model catalogue (models.dev, ",
        generated_at,
        ") states nothing of the model ",
        model,
        " of the provider ",
        provider,
    ]
    .concat()
}

/// A provider whose client is made with what the model catalogue says of its model, where the least reasoning effort the catalogue names is one the provider's API has no level for: `{effort}` is the effort, `{model}` the model, and `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml.
///
/// protocol/specs/src/worker/messages.json, /factory/3/refused.
pub fn worker_messages_factory_effort_unsendable(
    effort: &str,
    model: &str,
    called: &str,
) -> String {
    [
        "the model catalogue names ",
        effort,
        " as the least reasoning effort of the model ",
        model,
        ", which ",
        called,
        "'s API has no level for",
    ]
    .concat()
}

/// A provider the implementation makes no client of: `{provider}` is the provider.
///
/// protocol/specs/src/worker/messages.json, /factory/4/refused.
pub fn worker_messages_factory_not_made(provider: &str) -> String {
    [
        "this implementation makes no client of the provider ",
        provider,
    ]
    .concat()
}

/// A process that can make no client to send the provider's requests with, as one on a machine with no certificates to trust: `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml, and `{why}` is the reason, which varies.
///
/// protocol/specs/src/worker/messages.json, /factory/5/refused.
pub fn worker_messages_factory_unready(called: &str, why: &str) -> String {
    ["no client can be made to ask ", called, " with: ", why].concat()
}

/// An answer that is not JSON.
///
/// protocol/specs/src/worker/messages.json, /details/0/detail.
pub fn worker_messages_details_not_json() -> String {
    "response is not valid JSON".to_owned()
}

/// An answer that is JSON and not an array: `{kind}` is what it is, `object`, `string`, `number`, `boolean` or `null`.
///
/// protocol/specs/src/worker/messages.json, /details/1/detail.
pub fn worker_messages_details_not_array(kind: &str) -> String {
    ["parsed to ", kind, ", not an array"].concat()
}

/// An answer with no text.
///
/// protocol/specs/src/worker/messages.json, /details/2/detail.
pub fn worker_messages_details_empty() -> String {
    "response is empty".to_owned()
}

/// An answer given whole, and not as a stream, whose body is not a JSON object, so that it states no text and no reason the model stopped, which is then `unknown`.
///
/// protocol/specs/src/worker/messages.json, /details/3/detail.
pub fn worker_messages_details_not_an_object() -> String {
    "the provider's answer is not a JSON object".to_owned()
}

/// An answer that holds more than the one asked for, none of which is chosen: `{count}` is how many, in decimal digits: a Google answer's candidates, an OpenAI answer's final texts, or a Together answer's choices.
///
/// protocol/specs/src/worker/messages.json, /details/4/detail.
pub fn worker_messages_details_several(count: &str) -> String {
    ["the reply holds ", count, " answers, not one"].concat()
}

/// An OpenAI engine's answer that is JSON, and is not an object whose `elements` is an array (WORKER-SERVICE.md D24).
///
/// protocol/specs/src/worker/messages.json, /details/5/detail.
pub fn worker_messages_details_no_elements() -> String {
    "the reply is no object whose `elements` is an array".to_owned()
}

/// A `retry-after` of `{seconds}`, as it was sent.
///
/// protocol/specs/src/worker/messages.json, /waits/0/said.
pub fn worker_messages_waits_seconds(seconds: &str) -> String {
    ["retry-after: ", seconds].concat()
}

/// A `retry-after-ms` of `{milliseconds}`, as it was sent.
///
/// protocol/specs/src/worker/messages.json, /waits/1/said.
pub fn worker_messages_waits_milliseconds(milliseconds: &str) -> String {
    ["retry-after-ms: ", milliseconds].concat()
}

/// A `retryDelay` of `{delay}`, as it was sent, in the `google.rpc.RetryInfo` of a Google refusal's body.
///
/// protocol/specs/src/worker/messages.json, /waits/2/said.
pub fn worker_messages_waits_delay(delay: &str) -> String {
    ["retryDelay: ", delay].concat()
}

/// What is asked of an Ollama model's limits (WORKER-SERVICE.md M2): the `{source}` of each error of learning them.
///
/// protocol/specs/src/worker/messages.json, /said/0/said.
pub fn worker_messages_said_limits_from_ollama() -> String {
    "Ollama's /api/show".to_owned()
}

/// What is asked of an Anthropic model's limits (WORKER-SERVICE.md M5): the `{source}` of each error of learning them.
///
/// protocol/specs/src/worker/messages.json, /said/1/said.
pub fn worker_messages_said_limits_from_anthropic() -> String {
    "the Models API".to_owned()
}

/// What is asked of a Google model's limits (WORKER-SERVICE.md M6): the `{source}` of each error of learning them.
///
/// protocol/specs/src/worker/messages.json, /said/2/said.
pub fn worker_messages_said_limits_from_google() -> String {
    "Google's models.get".to_owned()
}

/// What is asked of a Together model's limits (WORKER-SERVICE.md M8): the `{source}` of each error of learning them.
///
/// protocol/specs/src/worker/messages.json, /said/3/said.
pub fn worker_messages_said_limits_from_together() -> String {
    "Together's model list".to_owned()
}

/// A PDF's source whose compile was ended for its time (Y19), in the place of what the compiler says of one it refuses, wherever that is said: `{seconds}` is `pdfCompileTimeoutMs` in definitions/tables/client/timing.ml, in seconds, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /said/4/said.
pub fn worker_messages_said_compile_timed_out(seconds: &str) -> String {
    [
        "error: the source was still compiling after ",
        seconds,
        " seconds and was stopped. Look for a loop that runs too long",
    ]
    .concat()
}

/// A PDF's source whose compile was ended for the memory it took or for how much it wrote, or that ended by itself before it had said whether the source compiles (Y19), in the place of what the compiler says of one it refuses, wherever that is said.
///
/// protocol/specs/src/worker/messages.json, /said/5/said.
pub fn worker_messages_said_compile_outgrew() -> String {
    [
        "error: compiling the source took more memory, or wrote more, ",
        "than a compile may, and it was stopped. Look for a loop that ",
        "builds too much",
    ]
    .concat()
}

/// The withheld answer's `stop_details.category` is a text that is not empty, as an Anthropic one's can be: `{category}` is that text. It is null or absent where the refusal maps to no category the provider names.
///
/// protocol/specs/src/worker/messages.json, /stopDetails/0/said.
pub fn worker_messages_stop_details_category(category: &str) -> String {
    [" (", category, ")"].concat()
}

/// What a Google engine's provider withheld it withheld for its prompt: the answer's `promptFeedback` states a `blockReason`.
///
/// protocol/specs/src/worker/messages.json, /stopDetails/1/said.
pub fn worker_messages_stop_details_prompt_blocked() -> String {
    " (the prompt was blocked)".to_owned()
}

/// The provider explains why in a text that is not empty: `{explanation}` is that text. It is an Anthropic answer's `stop_details.explanation`, a Google candidate's `finishMessage`, the `refusal` of an OpenAI answer's part of that `type`, or the `error.message` of an OpenAI answer that failed or of an `error` event in an Anthropic stream.
///
/// protocol/specs/src/worker/messages.json, /stopDetails/2/said.
pub fn worker_messages_stop_details_explanation(explanation: &str) -> String {
    [": ", explanation].concat()
}

/// A knowledge base that refused the worker: `{domain}` is its domain. `reason` says why.
///
/// protocol/specs/src/worker/messages.json, /logged/0/fields/domain.
pub fn worker_messages_logged_refused_fields_domain(domain: &str) -> String {
    [domain].concat()
}

/// A knowledge base in trouble, which the worker starts again: `{domain}` is its domain. `error` says what the trouble was, and `waitMs` how long it waits, in milliseconds.
///
/// protocol/specs/src/worker/messages.json, /logged/1/fields/domain.
pub fn worker_messages_logged_trouble_fields_domain(domain: &str) -> String {
    [domain].concat()
}

/// An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature asked for, and `structured` whether the answer is to be an array of objects.
///
/// protocol/specs/src/worker/messages.json, /logged/2/fields/model.
pub fn worker_messages_logged_ollama_asked_fields_model(model: &str) -> String {
    [model].concat()
}

/// An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature asked for, and `structured` whether the answer is to be an array of objects.
///
/// protocol/specs/src/worker/messages.json, /logged/2/fields/promptLength.
pub fn worker_messages_logged_ollama_asked_fields_prompt_length(prompt_length: &str) -> String {
    [prompt_length].concat()
}

/// An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature asked for, and `structured` whether the answer is to be an array of objects.
///
/// protocol/specs/src/worker/messages.json, /logged/2/fields/maxTokens.
pub fn worker_messages_logged_ollama_asked_fields_max_tokens(max_tokens: &str) -> String {
    [max_tokens].concat()
}

/// An Ollama engine's answer that carries a `thinking` although it was asked with `think: false`, said once for the answer: `{model}` is the model, and `{thinkingChars}` the length of its `thinking` in code points, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/3/fields/model.
pub fn worker_messages_logged_ollama_thinking_fields_model(model: &str) -> String {
    [model].concat()
}

/// An Ollama engine's answer that carries a `thinking` although it was asked with `think: false`, said once for the answer: `{model}` is the model, and `{thinkingChars}` the length of its `thinking` in code points, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/3/fields/thinkingChars.
pub fn worker_messages_logged_ollama_thinking_fields_thinking_chars(
    thinking_chars: &str,
) -> String {
    [thinking_chars].concat()
}

/// An Ollama engine's answer with no text (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length of its `thinking` in code points, or null where it carries none.
///
/// protocol/specs/src/worker/messages.json, /logged/4/fields/model.
pub fn worker_messages_logged_ollama_empty_fields_model(model: &str) -> String {
    [model].concat()
}

/// An Ollama engine's answer with no text (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length of its `thinking` in code points, or null where it carries none.
///
/// protocol/specs/src/worker/messages.json, /logged/4/fields/stopReason.
pub fn worker_messages_logged_ollama_empty_fields_stop_reason(stop_reason: &str) -> String {
    [stop_reason].concat()
}

/// An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
///
/// protocol/specs/src/worker/messages.json, /logged/5/fields/model.
pub fn worker_messages_logged_ollama_answered_fields_model(model: &str) -> String {
    [model].concat()
}

/// An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
///
/// protocol/specs/src/worker/messages.json, /logged/5/fields/textLength.
pub fn worker_messages_logged_ollama_answered_fields_text_length(text_length: &str) -> String {
    [text_length].concat()
}

/// An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
///
/// protocol/specs/src/worker/messages.json, /logged/5/fields/stopReason.
pub fn worker_messages_logged_ollama_answered_fields_stop_reason(stop_reason: &str) -> String {
    [stop_reason].concat()
}

/// A generation of text on an engine of any provider but Ollama, before it is asked (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent.
///
/// protocol/specs/src/worker/messages.json, /logged/6/fields/model.
pub fn worker_messages_logged_asked_fields_model(model: &str) -> String {
    [model].concat()
}

/// A generation of text on an engine of any provider but Ollama, before it is asked (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent.
///
/// protocol/specs/src/worker/messages.json, /logged/6/fields/promptLength.
pub fn worker_messages_logged_asked_fields_prompt_length(prompt_length: &str) -> String {
    [prompt_length].concat()
}

/// A generation of text on an engine of any provider but Ollama, before it is asked (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent.
///
/// protocol/specs/src/worker/messages.json, /logged/6/fields/maxTokens.
pub fn worker_messages_logged_asked_fields_max_tokens(max_tokens: &str) -> String {
    [max_tokens].concat()
}

/// A generation of an array of objects on an engine of any provider but Ollama, once its model is known to hold a reply to a schema (F13) and before it is asked (D20, D23): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent.
///
/// protocol/specs/src/worker/messages.json, /logged/7/fields/model.
pub fn worker_messages_logged_asked_structured_fields_model(model: &str) -> String {
    [model].concat()
}

/// A generation of an array of objects on an engine of any provider but Ollama, once its model is known to hold a reply to a schema (F13) and before it is asked (D20, D23): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent.
///
/// protocol/specs/src/worker/messages.json, /logged/7/fields/promptLength.
pub fn worker_messages_logged_asked_structured_fields_prompt_length(prompt_length: &str) -> String {
    [prompt_length].concat()
}

/// A generation of an array of objects on an engine of any provider but Ollama, once its model is known to hold a reply to a schema (F13) and before it is asked (D20, D23): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent.
///
/// protocol/specs/src/worker/messages.json, /logged/7/fields/maxTokens.
pub fn worker_messages_logged_asked_structured_fields_max_tokens(max_tokens: &str) -> String {
    [max_tokens].concat()
}

/// A generation of text answered, whether asked for as a stream or not, on an engine of any provider but Ollama: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/8/fields/model.
pub fn worker_messages_logged_answered_fields_model(model: &str) -> String {
    [model].concat()
}

/// A generation of text answered, whether asked for as a stream or not, on an engine of any provider but Ollama: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/8/fields/textLength.
pub fn worker_messages_logged_answered_fields_text_length(text_length: &str) -> String {
    [text_length].concat()
}

/// A generation of text answered, whether asked for as a stream or not, on an engine of any provider but Ollama: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/8/fields/stopReason.
pub fn worker_messages_logged_answered_fields_stop_reason(stop_reason: &str) -> String {
    [stop_reason].concat()
}

/// A generation of an array of objects answered with one, on an engine of any provider but Ollama: `{model}` is the model, `{items}` how many objects it holds, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/9/fields/model.
pub fn worker_messages_logged_answered_structured_fields_model(model: &str) -> String {
    [model].concat()
}

/// A generation of an array of objects answered with one, on an engine of any provider but Ollama: `{model}` is the model, `{items}` how many objects it holds, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/9/fields/items.
pub fn worker_messages_logged_answered_structured_fields_items(items: &str) -> String {
    [items].concat()
}

/// A generation of an array of objects answered with one, on an engine of any provider but Ollama: `{model}` is the model, `{items}` how many objects it holds, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/9/fields/stopReason.
pub fn worker_messages_logged_answered_structured_fields_stop_reason(stop_reason: &str) -> String {
    [stop_reason].concat()
}

/// An Anthropic engine's answer with no text block, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `contentTypes` is the `type` of each block of its `content`, in order.
///
/// protocol/specs/src/worker/messages.json, /logged/10/fields/model.
pub fn worker_messages_logged_anthropic_empty_fields_model(model: &str) -> String {
    [model].concat()
}

/// An Anthropic engine's answer with no text block, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `contentTypes` is the `type` of each block of its `content`, in order.
///
/// protocol/specs/src/worker/messages.json, /logged/10/fields/stopReason.
pub fn worker_messages_logged_anthropic_empty_fields_stop_reason(stop_reason: &str) -> String {
    [stop_reason].concat()
}

/// A Google engine's answer with no text but the model's thoughts, or none (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thoughtsTokens` is the answer's `thoughtsTokenCount`, or null where it states none.
///
/// protocol/specs/src/worker/messages.json, /logged/11/fields/model.
pub fn worker_messages_logged_google_empty_fields_model(model: &str) -> String {
    [model].concat()
}

/// A Google engine's answer with no text but the model's thoughts, or none (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thoughtsTokens` is the answer's `thoughtsTokenCount`, or null where it states none.
///
/// protocol/specs/src/worker/messages.json, /logged/11/fields/stopReason.
pub fn worker_messages_logged_google_empty_fields_stop_reason(stop_reason: &str) -> String {
    [stop_reason].concat()
}

/// An OpenAI engine's answer with no final text, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `outputTypes` is the `type` of each item of its `output`, in order.
///
/// protocol/specs/src/worker/messages.json, /logged/12/fields/model.
pub fn worker_messages_logged_openai_empty_fields_model(model: &str) -> String {
    [model].concat()
}

/// An OpenAI engine's answer with no final text, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `outputTypes` is the `type` of each item of its `output`, in order.
///
/// protocol/specs/src/worker/messages.json, /logged/12/fields/stopReason.
pub fn worker_messages_logged_openai_empty_fields_stop_reason(stop_reason: &str) -> String {
    [stop_reason].concat()
}

/// A Together engine's answer with no `content`, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length of its `reasoning`, or of its `reasoning_content`, in code points, or null where it carries neither.
///
/// protocol/specs/src/worker/messages.json, /logged/13/fields/model.
pub fn worker_messages_logged_together_empty_fields_model(model: &str) -> String {
    [model].concat()
}

/// A Together engine's answer with no `content`, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length of its `reasoning`, or of its `reasoning_content`, in code points, or null where it carries neither.
///
/// protocol/specs/src/worker/messages.json, /logged/13/fields/stopReason.
pub fn worker_messages_logged_together_empty_fields_stop_reason(stop_reason: &str) -> String {
    [stop_reason].concat()
}

/// A Together engine's answer that carries a `reasoning` or a `reasoning_content` although it was asked with `reasoning.enabled` false, said once for the answer: `{model}` is the model, and `{thinkingChars}` its length in code points, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/14/fields/model.
pub fn worker_messages_logged_together_thinking_fields_model(model: &str) -> String {
    [model].concat()
}

/// A Together engine's answer that carries a `reasoning` or a `reasoning_content` although it was asked with `reasoning.enabled` false, said once for the answer: `{model}` is the model, and `{thinkingChars}` its length in code points, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/14/fields/thinkingChars.
pub fn worker_messages_logged_together_thinking_fields_thinking_chars(
    thinking_chars: &str,
) -> String {
    [thinking_chars].concat()
}

/// A Together model whose entry in the model list states no context length, so that its window is the model catalogue's (WORKER-SERVICE.md M8): `{model}` is the model, and `{contextTokens}` that window, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/15/fields/model.
pub fn worker_messages_logged_together_window_fields_model(model: &str) -> String {
    [model].concat()
}

/// A Together model whose entry in the model list states no context length, so that its window is the model catalogue's (WORKER-SERVICE.md M8): `{model}` is the model, and `{contextTokens}` that window, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/15/fields/contextTokens.
pub fn worker_messages_logged_together_window_fields_context_tokens(
    context_tokens: &str,
) -> String {
    [context_tokens].concat()
}

/// A generation the provider refused, once it is not to be asked again (`refused`): `{provider}` is the provider, `{model}` the model, `{status}` the status, in decimal digits, and `{message}` what `refused` fills its `{message}` with.
///
/// protocol/specs/src/worker/messages.json, /logged/16/fields/provider.
pub fn worker_messages_logged_generation_refused_fields_provider(provider: &str) -> String {
    [provider].concat()
}

/// A generation the provider refused, once it is not to be asked again (`refused`): `{provider}` is the provider, `{model}` the model, `{status}` the status, in decimal digits, and `{message}` what `refused` fills its `{message}` with.
///
/// protocol/specs/src/worker/messages.json, /logged/16/fields/model.
pub fn worker_messages_logged_generation_refused_fields_model(model: &str) -> String {
    [model].concat()
}

/// A generation the provider refused, once it is not to be asked again (`refused`): `{provider}` is the provider, `{model}` the model, `{status}` the status, in decimal digits, and `{message}` what `refused` fills its `{message}` with.
///
/// protocol/specs/src/worker/messages.json, /logged/16/fields/status.
pub fn worker_messages_logged_generation_refused_fields_status(status: &str) -> String {
    [status].concat()
}

/// A generation the provider refused, once it is not to be asked again (`refused`): `{provider}` is the provider, `{model}` the model, `{status}` the status, in decimal digits, and `{message}` what `refused` fills its `{message}` with.
///
/// protocol/specs/src/worker/messages.json, /logged/16/fields/said.
pub fn worker_messages_logged_generation_refused_fields_said(message: &str) -> String {
    [message].concat()
}

/// A generation that ended with no status and no whole answer, once it is not to be asked again (`generation-unanswered`): `{provider}` is the provider, and `{model}` the model. `reason` is the failure's words and those of what caused it.
///
/// protocol/specs/src/worker/messages.json, /logged/17/fields/provider.
pub fn worker_messages_logged_generation_unanswered_fields_provider(provider: &str) -> String {
    [provider].concat()
}

/// A generation that ended with no status and no whole answer, once it is not to be asked again (`generation-unanswered`): `{provider}` is the provider, and `{model}` the model. `reason` is the failure's words and those of what caused it.
///
/// protocol/specs/src/worker/messages.json, /logged/17/fields/model.
pub fn worker_messages_logged_generation_unanswered_fields_model(model: &str) -> String {
    [model].concat()
}

/// A generation the provider answered as failed (`generation-failed`): `{provider}` is the provider, `{model}` the model, and `{code}` the code it states, or `unknown` where it states none.
///
/// protocol/specs/src/worker/messages.json, /logged/18/fields/provider.
pub fn worker_messages_logged_generation_failed_fields_provider(provider: &str) -> String {
    [provider].concat()
}

/// A generation the provider answered as failed (`generation-failed`): `{provider}` is the provider, `{model}` the model, and `{code}` the code it states, or `unknown` where it states none.
///
/// protocol/specs/src/worker/messages.json, /logged/18/fields/model.
pub fn worker_messages_logged_generation_failed_fields_model(model: &str) -> String {
    [model].concat()
}

/// A generation the provider answered as failed (`generation-failed`): `{provider}` is the provider, `{model}` the model, and `{code}` the code it states, or `unknown` where it states none.
///
/// protocol/specs/src/worker/messages.json, /logged/18/fields/code.
pub fn worker_messages_logged_generation_failed_fields_code(code: &str) -> String {
    [code].concat()
}

/// An answer given whole, and not as a stream, whose body is not a JSON object (`details`' `not-an-object`): `{provider}` is the provider, and `{model}` the model.
///
/// protocol/specs/src/worker/messages.json, /logged/19/fields/provider.
pub fn worker_messages_logged_not_an_object_fields_provider(provider: &str) -> String {
    [provider].concat()
}

/// An answer given whole, and not as a stream, whose body is not a JSON object (`details`' `not-an-object`): `{provider}` is the provider, and `{model}` the model.
///
/// protocol/specs/src/worker/messages.json, /logged/19/fields/model.
pub fn worker_messages_logged_not_an_object_fields_model(model: &str) -> String {
    [model].concat()
}

/// An answer that holds more than the one asked for (`details`' `several`): `{provider}` is the provider, `{model}` the model, `{stopReason}` why the model stopped, as `unreadable` says it, and `{count}` how many it holds, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/20/fields/provider.
pub fn worker_messages_logged_several_fields_provider(provider: &str) -> String {
    [provider].concat()
}

/// An answer that holds more than the one asked for (`details`' `several`): `{provider}` is the provider, `{model}` the model, `{stopReason}` why the model stopped, as `unreadable` says it, and `{count}` how many it holds, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/20/fields/model.
pub fn worker_messages_logged_several_fields_model(model: &str) -> String {
    [model].concat()
}

/// An answer that holds more than the one asked for (`details`' `several`): `{provider}` is the provider, `{model}` the model, `{stopReason}` why the model stopped, as `unreadable` says it, and `{count}` how many it holds, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/20/fields/stopReason.
pub fn worker_messages_logged_several_fields_stop_reason(stop_reason: &str) -> String {
    [stop_reason].concat()
}

/// An answer that holds more than the one asked for (`details`' `several`): `{provider}` is the provider, `{model}` the model, `{stopReason}` why the model stopped, as `unreadable` says it, and `{count}` how many it holds, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/20/fields/answers.
pub fn worker_messages_logged_several_fields_answers(count: &str) -> String {
    [count].concat()
}

/// An answer the provider withheld (`withheld`): `{model}` is the model, and `{reason}` the provider's word for why, as `withheld` fills it. `category` is an Anthropic answer's `stop_details.category`, or null where it states none or is another provider's.
///
/// protocol/specs/src/worker/messages.json, /logged/21/fields/model.
pub fn worker_messages_logged_withheld_fields_model(model: &str) -> String {
    [model].concat()
}

/// An answer the provider withheld (`withheld`): `{model}` is the model, and `{reason}` the provider's word for why, as `withheld` fills it. `category` is an Anthropic answer's `stop_details.category`, or null where it states none or is another provider's.
///
/// protocol/specs/src/worker/messages.json, /logged/21/fields/stopReason.
pub fn worker_messages_logged_withheld_fields_stop_reason(reason: &str) -> String {
    [reason].concat()
}

/// An answer asked for as an array of objects that has a text and cannot be read as one (`unreadable`): `{model}` is the model, `{textLength}` the length of its text in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `reason` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/22/fields/model.
pub fn worker_messages_logged_unreadable_fields_model(model: &str) -> String {
    [model].concat()
}

/// An answer asked for as an array of objects that has a text and cannot be read as one (`unreadable`): `{model}` is the model, `{textLength}` the length of its text in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `reason` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/22/fields/textLength.
pub fn worker_messages_logged_unreadable_fields_text_length(text_length: &str) -> String {
    [text_length].concat()
}

/// An answer asked for as an array of objects that has a text and cannot be read as one (`unreadable`): `{model}` is the model, `{textLength}` the length of its text in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `reason` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/22/fields/stopReason.
pub fn worker_messages_logged_unreadable_fields_stop_reason(stop_reason: &str) -> String {
    [stop_reason].concat()
}

/// An engine whose limits could not be learned, and are not stated (WORKER-SERVICE.md M3, LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its model. `reason` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/23/fields/engine.
pub fn worker_messages_logged_limits_unlearned_fields_engine(
    provider: &str,
    model: &str,
) -> String {
    [provider, " ", model].concat()
}

/// An engine left out of a limits answer because its limits were not learned in time (LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its model, and `{budgetMs}` is `inferenceLimitsTimeoutMs` of definitions/tables/client/timing.ml, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/24/fields/engine.
pub fn worker_messages_logged_limits_late_fields_engine(provider: &str, model: &str) -> String {
    [provider, " ", model].concat()
}

/// An engine left out of a limits answer because its limits were not learned in time (LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its model, and `{budgetMs}` is `inferenceLimitsTimeoutMs` of definitions/tables/client/timing.ml, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/24/fields/budgetMs.
pub fn worker_messages_logged_limits_late_fields_budget_ms(budget_ms: &str) -> String {
    [budget_ms].concat()
}

/// Requests a service never read, because it fell behind the stream that carries them, where it answers limits (LIBRARIAN.md § Limits): `{missed}` is how many, in decimal digits. Which they were is not known, so none is answered, and each asker's own wait ends its request.
///
/// protocol/specs/src/worker/messages.json, /logged/25/fields/missed.
pub fn worker_messages_logged_limits_missed_fields_missed(missed: &str) -> String {
    [missed].concat()
}

/// A limits answer the bus did not take, after which the service goes on answering: `{operation}` is the request's channel, `match:limits-requested` or `gather:limits-requested`. `error` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/26/fields/operation.
pub fn worker_messages_logged_limits_unsent_fields_operation(operation: &str) -> String {
    [operation].concat()
}

/// A PDF's source the compiler refused, handed back to the model (Y12): `{attempt}` is which repair it is, `1` or `2`. `error` is what the compiler said, or its first 500 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/27/fields/attempt.
pub fn worker_messages_logged_pdf_repaired_fields_attempt(attempt: &str) -> String {
    [attempt].concat()
}

/// A PDF whose source compiles, and does not with each claim's end marked, so that it is uploaded without its citations (Y13): `{citations}` is how many there were, in decimal digits. `error` is what the compiler said, or its first 500 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/28/fields/citations.
pub fn worker_messages_logged_citations_unmarked_fields_citations(citations: &str) -> String {
    [citations].concat()
}

/// A citation of a PDF the compiler gives no point for (Y13): `{citedResourceId}` is the resource it cites. `exactPreview` is its claim, or the claim's first 80 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/29/fields/citedResourceId.
pub fn worker_messages_logged_citation_unlanded_fields_cited_resource_id(
    cited_resource_id: &str,
) -> String {
    [cited_resource_id].concat()
}

/// A PDF the job made whose text is not to be had, so that none of its citations is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there were, in decimal digits. `reason` says why: the decline's, or `other-content`, or the failure's words where the text could not be made, added or read.
///
/// protocol/specs/src/worker/messages.json, /logged/30/fields/jobId.
pub fn worker_messages_logged_pdf_text_absent_fields_job_id(job_id: &str) -> String {
    [job_id].concat()
}

/// A PDF the job made whose text is not to be had, so that none of its citations is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there were, in decimal digits. `reason` says why: the decline's, or `other-content`, or the failure's words where the text could not be made, added or read.
///
/// protocol/specs/src/worker/messages.json, /logged/30/fields/resourceId.
pub fn worker_messages_logged_pdf_text_absent_fields_resource_id(resource_id: &str) -> String {
    [resource_id].concat()
}

/// A PDF the job made whose text is not to be had, so that none of its citations is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there were, in decimal digits. `reason` says why: the decline's, or `other-content`, or the failure's words where the text could not be made, added or read.
///
/// protocol/specs/src/worker/messages.json, /logged/30/fields/citations.
pub fn worker_messages_logged_pdf_text_absent_fields_citations(citations: &str) -> String {
    [citations].concat()
}

/// A process that reads a file for its text ended before its answer was whole, or was ended, and is started again (WORKER-SERVICE.md W6): `{program}` is its program's name, `{jobId}` the job, and `{resourceId}` the resource. `error` is how it ended.
///
/// protocol/specs/src/worker/messages.json, /logged/31/fields/program.
pub fn worker_messages_logged_reader_ended_fields_program(program: &str) -> String {
    [program].concat()
}

/// A process that reads a file for its text ended before its answer was whole, or was ended, and is started again (WORKER-SERVICE.md W6): `{program}` is its program's name, `{jobId}` the job, and `{resourceId}` the resource. `error` is how it ended.
///
/// protocol/specs/src/worker/messages.json, /logged/31/fields/jobId.
pub fn worker_messages_logged_reader_ended_fields_job_id(job_id: &str) -> String {
    [job_id].concat()
}

/// A process that reads a file for its text ended before its answer was whole, or was ended, and is started again (WORKER-SERVICE.md W6): `{program}` is its program's name, `{jobId}` the job, and `{resourceId}` the resource. `error` is how it ended.
///
/// protocol/specs/src/worker/messages.json, /logged/31/fields/resourceId.
pub fn worker_messages_logged_reader_ended_fields_resource_id(resource_id: &str) -> String {
    [resource_id].concat()
}

/// A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is the claim, or its first 80 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/32/fields/jobId.
pub fn worker_messages_logged_citation_unfound_fields_job_id(job_id: &str) -> String {
    [job_id].concat()
}

/// A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is the claim, or its first 80 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/32/fields/resourceId.
pub fn worker_messages_logged_citation_unfound_fields_resource_id(resource_id: &str) -> String {
    [resource_id].concat()
}

/// A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is the claim, or its first 80 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/32/fields/citedResourceId.
pub fn worker_messages_logged_citation_unfound_fields_cited_resource_id(
    cited_resource_id: &str,
) -> String {
    [cited_resource_id].concat()
}

/// A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is the claim, or its first 80 code points.
///
/// protocol/specs/src/worker/messages.json, /logged/32/fields/landedPage.
pub fn worker_messages_logged_citation_unfound_fields_landed_page(landed_page: &str) -> String {
    [landed_page].concat()
}

/// A claim, or a list of the workers, refused for any reason but `none-pending` (P3): `{domain}` is the knowledge base's domain. `code` is the refusal's code as the SDK says it, or null where the refusal was the worker's own, and `refusal` what it said.
///
/// protocol/specs/src/worker/messages.json, /logged/33/fields/domain.
pub fn worker_messages_logged_claim_declined_fields_domain(domain: &str) -> String {
    [domain].concat()
}

/// A stop asked for of the job an engine holds, as the engine hears of it (Q4): `{jobId}` is the job.
///
/// protocol/specs/src/worker/messages.json, /logged/34/fields/jobId.
pub fn worker_messages_logged_cancel_requested_fields_job_id(job_id: &str) -> String {
    [job_id].concat()
}

/// What stopped a job's work, or the settling of it (F1): `{jobId}` is the job. `error` is the failure's words, and `failureClass` its class, or null where it has none.
///
/// protocol/specs/src/worker/messages.json, /logged/35/fields/jobId.
pub fn worker_messages_logged_job_failed_fields_job_id(job_id: &str) -> String {
    [job_id].concat()
}

/// An end of a job that the dispatcher did not take, or that nobody answered while the client was open (F1): `{jobId}` is the job. `error` is why, in words.
///
/// protocol/specs/src/worker/messages.json, /logged/36/fields/jobId.
pub fn worker_messages_logged_failure_unsent_fields_job_id(job_id: &str) -> String {
    [job_id].concat()
}

/// A generation ended because it was not answered in its time (F9): `{provider}` is the engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/37/fields/provider.
pub fn worker_messages_logged_generation_out_of_time_fields_provider(provider: &str) -> String {
    [provider].concat()
}

/// A generation ended because it was not answered in its time (F9): `{provider}` is the engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/37/fields/model.
pub fn worker_messages_logged_generation_out_of_time_fields_model(model: &str) -> String {
    [model].concat()
}

/// A generation ended because it was not answered in its time (F9): `{provider}` is the engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/37/fields/label.
pub fn worker_messages_logged_generation_out_of_time_fields_label(
    provider: &str,
    model: &str,
) -> String {
    [provider, ":", model].concat()
}

/// A generation ended because it was not answered in its time (F9): `{provider}` is the engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/37/fields/boundMs.
pub fn worker_messages_logged_generation_out_of_time_fields_bound_ms(bound_ms: &str) -> String {
    [bound_ms].concat()
}

/// A piece that is asked about again in halves (F6, F7): `{depth}` is how many halvings make a half, `1` for a half of a piece of the text, `{pieceChars}` the piece's length in code points, and `{size}` the size its halves are cut at, in tokens, each in decimal digits. `error` is why, in words.
///
/// protocol/specs/src/worker/messages.json, /logged/38/fields/depth.
pub fn worker_messages_logged_piece_halved_fields_depth(depth: &str) -> String {
    [depth].concat()
}

/// A piece that is asked about again in halves (F6, F7): `{depth}` is how many halvings make a half, `1` for a half of a piece of the text, `{pieceChars}` the piece's length in code points, and `{size}` the size its halves are cut at, in tokens, each in decimal digits. `error` is why, in words.
///
/// protocol/specs/src/worker/messages.json, /logged/38/fields/pieceChars.
pub fn worker_messages_logged_piece_halved_fields_piece_chars(piece_chars: &str) -> String {
    [piece_chars].concat()
}

/// A piece that is asked about again in halves (F6, F7): `{depth}` is how many halvings make a half, `1` for a half of a piece of the text, `{pieceChars}` the piece's length in code points, and `{size}` the size its halves are cut at, in tokens, each in decimal digits. `error` is why, in words.
///
/// protocol/specs/src/worker/messages.json, /logged/38/fields/nextChunkSizeTokens.
pub fn worker_messages_logged_piece_halved_fields_next_chunk_size_tokens(size: &str) -> String {
    [size].concat()
}

/// A piece that cannot be cut smaller, whose answer was cut off and which is asked about once more (F5): `{pieceChars}` is its length in code points, and `{pieceTokens}` its tokens (D3), each in decimal digits. `error` is why, in words.
///
/// protocol/specs/src/worker/messages.json, /logged/39/fields/pieceChars.
pub fn worker_messages_logged_piece_asked_again_fields_piece_chars(piece_chars: &str) -> String {
    [piece_chars].concat()
}

/// A piece that cannot be cut smaller, whose answer was cut off and which is asked about once more (F5): `{pieceChars}` is its length in code points, and `{pieceTokens}` its tokens (D3), each in decimal digits. `error` is why, in words.
///
/// protocol/specs/src/worker/messages.json, /logged/39/fields/pieceTokens.
pub fn worker_messages_logged_piece_asked_again_fields_piece_tokens(piece_tokens: &str) -> String {
    [piece_tokens].concat()
}

/// A piece that cannot be cut smaller, whose extraction is taken to have missed mentions and is kept all the same (K5): `{pieceChars}` is its length in code points, `{pieceTokens}` its tokens (D3), and `{mentions}` how many mentions it found, each in decimal digits. `error` says what was found and what was counted.
///
/// protocol/specs/src/worker/messages.json, /logged/40/fields/pieceChars.
pub fn worker_messages_logged_piece_kept_fields_piece_chars(piece_chars: &str) -> String {
    [piece_chars].concat()
}

/// A piece that cannot be cut smaller, whose extraction is taken to have missed mentions and is kept all the same (K5): `{pieceChars}` is its length in code points, `{pieceTokens}` its tokens (D3), and `{mentions}` how many mentions it found, each in decimal digits. `error` says what was found and what was counted.
///
/// protocol/specs/src/worker/messages.json, /logged/40/fields/pieceTokens.
pub fn worker_messages_logged_piece_kept_fields_piece_tokens(piece_tokens: &str) -> String {
    [piece_tokens].concat()
}

/// A piece that cannot be cut smaller, whose extraction is taken to have missed mentions and is kept all the same (K5): `{pieceChars}` is its length in code points, `{pieceTokens}` its tokens (D3), and `{mentions}` how many mentions it found, each in decimal digits. `error` says what was found and what was counted.
///
/// protocol/specs/src/worker/messages.json, /logged/40/fields/salvaged.
pub fn worker_messages_logged_piece_kept_fields_salvaged(mentions: &str) -> String {
    [mentions].concat()
}

/// An entity type of a linking job, before its first piece is asked about (K4): `{entityType}` is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer is given (D3, D21), each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/41/fields/entityTypes.
pub fn worker_messages_logged_extraction_asked_fields_entity_types(entity_type: &str) -> String {
    [entity_type].concat()
}

/// An entity type of a linking job, before its first piece is asked about (K4): `{entityType}` is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer is given (D3, D21), each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/41/fields/chars.
pub fn worker_messages_logged_extraction_asked_fields_chars(text_length: &str) -> String {
    [text_length].concat()
}

/// An entity type of a linking job, before its first piece is asked about (K4): `{entityType}` is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer is given (D3, D21), each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/41/fields/openingChunkSizeTokens.
pub fn worker_messages_logged_extraction_asked_fields_opening_chunk_size_tokens(
    size: &str,
) -> String {
    [size].concat()
}

/// An entity type of a linking job, before its first piece is asked about (K4): `{entityType}` is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer is given (D3, D21), each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/41/fields/ceilingChunkSizeTokens.
pub fn worker_messages_logged_extraction_asked_fields_ceiling_chunk_size_tokens(
    ceiling: &str,
) -> String {
    [ceiling].concat()
}

/// An entity type of a linking job, before its first piece is asked about (K4): `{entityType}` is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer is given (D3, D21), each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/41/fields/outputBudget.
pub fn worker_messages_logged_extraction_asked_fields_output_budget(output: &str) -> String {
    [output].concat()
}

/// An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and `{items}` how many elements the answer holds, each in decimal digits, and each length and place in code points.
///
/// protocol/specs/src/worker/messages.json, /logged/42/fields/at.
pub fn worker_messages_logged_extraction_answered_fields_at(at: &str) -> String {
    [at].concat()
}

/// An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and `{items}` how many elements the answer holds, each in decimal digits, and each length and place in code points.
///
/// protocol/specs/src/worker/messages.json, /logged/42/fields/totalChars.
pub fn worker_messages_logged_extraction_answered_fields_total_chars(text_length: &str) -> String {
    [text_length].concat()
}

/// An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and `{items}` how many elements the answer holds, each in decimal digits, and each length and place in code points.
///
/// protocol/specs/src/worker/messages.json, /logged/42/fields/chunkSizeTokens.
pub fn worker_messages_logged_extraction_answered_fields_chunk_size_tokens(size: &str) -> String {
    [size].concat()
}

/// An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and `{items}` how many elements the answer holds, each in decimal digits, and each length and place in code points.
///
/// protocol/specs/src/worker/messages.json, /logged/42/fields/pieceChars.
pub fn worker_messages_logged_extraction_answered_fields_piece_chars(piece_chars: &str) -> String {
    [piece_chars].concat()
}

/// An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and `{items}` how many elements the answer holds, each in decimal digits, and each length and place in code points.
///
/// protocol/specs/src/worker/messages.json, /logged/42/fields/items.
pub fn worker_messages_logged_extraction_answered_fields_items(items: &str) -> String {
    [items].concat()
}

/// A count that failed, and so checked nothing (K6): `{pieceChars}` is the length of its piece in code points, in decimal digits. `error` is why, in words.
///
/// protocol/specs/src/worker/messages.json, /logged/43/fields/pieceChars.
pub fn worker_messages_logged_count_failed_fields_piece_chars(piece_chars: &str) -> String {
    [piece_chars].concat()
}

/// A count whose answer answers no count, and so checked nothing (K6): `{pieceChars}` is the length of its piece in code points, and `{elements}` how many elements the answer holds, each in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
///
/// protocol/specs/src/worker/messages.json, /logged/44/fields/pieceChars.
pub fn worker_messages_logged_count_unanswered_fields_piece_chars(piece_chars: &str) -> String {
    [piece_chars].concat()
}

/// A count whose answer answers no count, and so checked nothing (K6): `{pieceChars}` is the length of its piece in code points, and `{elements}` how many elements the answer holds, each in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
///
/// protocol/specs/src/worker/messages.json, /logged/44/fields/stopReason.
pub fn worker_messages_logged_count_unanswered_fields_stop_reason(stop_reason: &str) -> String {
    [stop_reason].concat()
}

/// A count whose answer answers no count, and so checked nothing (K6): `{pieceChars}` is the length of its piece in code points, and `{elements}` how many elements the answer holds, each in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.
///
/// protocol/specs/src/worker/messages.json, /logged/44/fields/elements.
pub fn worker_messages_logged_count_unanswered_fields_elements(elements: &str) -> String {
    [elements].concat()
}

/// A commenting or a tagging job's answer, read (D8): `{motivation}` is the job's motivation, `{proposals}` how many of the answer's elements are proposals, and `{elements}` how many it holds, each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/45/fields/motivation.
pub fn worker_messages_logged_proposals_read_fields_motivation(motivation: &str) -> String {
    [motivation].concat()
}

/// A commenting or a tagging job's answer, read (D8): `{motivation}` is the job's motivation, `{proposals}` how many of the answer's elements are proposals, and `{elements}` how many it holds, each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/45/fields/proposals.
pub fn worker_messages_logged_proposals_read_fields_proposals(proposals: &str) -> String {
    [proposals].concat()
}

/// A commenting or a tagging job's answer, read (D8): `{motivation}` is the job's motivation, `{proposals}` how many of the answer's elements are proposals, and `{elements}` how many it holds, each number in decimal digits.
///
/// protocol/specs/src/worker/messages.json, /logged/45/fields/elements.
pub fn worker_messages_logged_proposals_read_fields_elements(elements: &str) -> String {
    [elements].concat()
}

/// A mention of another entity type than the one asked for (K4): `{exact}` is its text as the model quoted it, and `{entityType}` the type the model gave it.
///
/// protocol/specs/src/worker/messages.json, /logged/47/fields/text.
pub fn worker_messages_logged_mention_of_another_type_fields_text(exact: &str) -> String {
    [exact].concat()
}

/// A mention of another entity type than the one asked for (K4): `{exact}` is its text as the model quoted it, and `{entityType}` the type the model gave it.
///
/// protocol/specs/src/worker/messages.json, /logged/47/fields/entityType.
pub fn worker_messages_logged_mention_of_another_type_fields_entity_type(
    entity_type: &str,
) -> String {
    [entity_type].concat()
}

/// A mention whose text is nowhere in the resource (D8): `{exact}` is its text as the model quoted it, and `{entityType}` its type.
///
/// protocol/specs/src/worker/messages.json, /logged/48/fields/text.
pub fn worker_messages_logged_mention_unfound_fields_text(exact: &str) -> String {
    [exact].concat()
}

/// A mention whose text is nowhere in the resource (D8): `{exact}` is its text as the model quoted it, and `{entityType}` its type.
///
/// protocol/specs/src/worker/messages.json, /logged/48/fields/entityType.
pub fn worker_messages_logged_mention_unfound_fields_entity_type(entity_type: &str) -> String {
    [entity_type].concat()
}

/// A proposal of a highlighting, a commenting or an assessing job whose text is nowhere in the resource (D8): `{motivation}` is the job's motivation, and `{exact}` the text as the model quoted it.
///
/// protocol/specs/src/worker/messages.json, /logged/49/fields/motivation.
pub fn worker_messages_logged_proposal_unfound_fields_motivation(motivation: &str) -> String {
    [motivation].concat()
}

/// A proposal of a highlighting, a commenting or an assessing job whose text is nowhere in the resource (D8): `{motivation}` is the job's motivation, and `{exact}` the text as the model quoted it.
///
/// protocol/specs/src/worker/messages.json, /logged/49/fields/text.
pub fn worker_messages_logged_proposal_unfound_fields_text(exact: &str) -> String {
    [exact].concat()
}

/// A proposal of a tagging job whose text is nowhere in the resource (D8): `{category}` is the category asked for, and `{exact}` the text as the model quoted it.
///
/// protocol/specs/src/worker/messages.json, /logged/50/fields/motivation.
pub fn worker_messages_logged_tag_unfound_fields_motivation() -> String {
    "tagging".to_owned()
}

/// A proposal of a tagging job whose text is nowhere in the resource (D8): `{category}` is the category asked for, and `{exact}` the text as the model quoted it.
///
/// protocol/specs/src/worker/messages.json, /logged/50/fields/category.
pub fn worker_messages_logged_tag_unfound_fields_category(category: &str) -> String {
    [category].concat()
}

/// A proposal of a tagging job whose text is nowhere in the resource (D8): `{category}` is the category asked for, and `{exact}` the text as the model quoted it.
///
/// protocol/specs/src/worker/messages.json, /logged/50/fields/text.
pub fn worker_messages_logged_tag_unfound_fields_text(exact: &str) -> String {
    [exact].concat()
}

/// A span whose place may not be the one the model meant (D8): `{label}` is what it is, as `xynolog.detection.anchors` counts it under `detection.label` (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as the model quoted it, and `{anchorMethod}` how its place was found, `first-of-many` or `fuzzy-match` (definitions/tables/annotations/reconcile_cases.ml).
///
/// protocol/specs/src/worker/messages.json, /logged/51/fields/label.
pub fn worker_messages_logged_anchored_in_doubt_fields_label(label: &str) -> String {
    [label].concat()
}

/// A span whose place may not be the one the model meant (D8): `{label}` is what it is, as `xynolog.detection.anchors` counts it under `detection.label` (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as the model quoted it, and `{anchorMethod}` how its place was found, `first-of-many` or `fuzzy-match` (definitions/tables/annotations/reconcile_cases.ml).
///
/// protocol/specs/src/worker/messages.json, /logged/51/fields/text.
pub fn worker_messages_logged_anchored_in_doubt_fields_text(exact: &str) -> String {
    [exact].concat()
}

/// A span whose place may not be the one the model meant (D8): `{label}` is what it is, as `xynolog.detection.anchors` counts it under `detection.label` (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as the model quoted it, and `{anchorMethod}` how its place was found, `first-of-many` or `fuzzy-match` (definitions/tables/annotations/reconcile_cases.ml).
///
/// protocol/specs/src/worker/messages.json, /logged/51/fields/anchorMethod.
pub fn worker_messages_logged_anchored_in_doubt_fields_anchor_method(
    anchor_method: &str,
) -> String {
    [anchor_method].concat()
}

/// A yield job whose `task` is none of the `tasks` of definitions/tables/worker/generation_choices.ml, and is the instruction its prompt gives, as it is written (Y2): `{task}` is the task.
///
/// protocol/specs/src/worker/messages.json, /logged/52/fields/task.
pub fn worker_messages_logged_task_unknown_fields_task(task: &str) -> String {
    [task].concat()
}

/// A yield job whose `structure` is not empty and none of the `structures` of definitions/tables/worker/generation_choices.ml, and is what its prompt asks the document to be organized as, as it is written (Y2): `{structure}` is the structure.
///
/// protocol/specs/src/worker/messages.json, /logged/53/fields/structure.
pub fn worker_messages_logged_structure_unknown_fields_structure(structure: &str) -> String {
    [structure].concat()
}

/// A citation of a resource the context did not show (Y4): `{resourceId}` is the id the model wrote.
///
/// protocol/specs/src/worker/messages.json, /logged/54/fields/resourceId.
pub fn worker_messages_logged_citation_unshown_fields_resource_id(resource_id: &str) -> String {
    [resource_id].concat()
}

/// A citation of a resource the context showed, by an annotation it did not (Y4): `{resourceId}` is the resource, and `{annotationId}` the annotation's id as the model wrote it.
///
/// protocol/specs/src/worker/messages.json, /logged/55/fields/resourceId.
pub fn worker_messages_logged_citation_annotation_unshown_fields_resource_id(
    resource_id: &str,
) -> String {
    [resource_id].concat()
}

/// A citation of a resource the context showed, by an annotation it did not (Y4): `{resourceId}` is the resource, and `{annotationId}` the annotation's id as the model wrote it.
///
/// protocol/specs/src/worker/messages.json, /logged/55/fields/annotationId.
pub fn worker_messages_logged_citation_annotation_unshown_fields_annotation_id(
    annotation_id: &str,
) -> String {
    [annotation_id].concat()
}

/// A mark without a claim whose source the context named only by its id (Y4): `{resourceId}` is the source.
///
/// protocol/specs/src/worker/messages.json, /logged/56/fields/resourceId.
pub fn worker_messages_logged_citation_unnamed_fields_resource_id(resource_id: &str) -> String {
    [resource_id].concat()
}

/// A citation that comes to the annotation another of the document's citations made, as where a claim names one source twice (Y7): `{resourceId}` is the resource it cites.
///
/// protocol/specs/src/worker/messages.json, /logged/57/fields/resourceId.
pub fn worker_messages_logged_citation_repeated_fields_resource_id(resource_id: &str) -> String {
    [resource_id].concat()
}

/// A citation of an annotation that was not to be read when the citations were made, so that its body names the cited resource alone (Y7): `{resourceId}` is the resource, and `{annotationId}` the annotation. `reason` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/58/fields/resourceId.
pub fn worker_messages_logged_citation_passage_unread_fields_resource_id(
    resource_id: &str,
) -> String {
    [resource_id].concat()
}

/// A citation of an annotation that was not to be read when the citations were made, so that its body names the cited resource alone (Y7): `{resourceId}` is the resource, and `{annotationId}` the annotation. `reason` is the failure's words.
///
/// protocol/specs/src/worker/messages.json, /logged/58/fields/annotationId.
pub fn worker_messages_logged_citation_passage_unread_fields_annotation_id(
    annotation_id: &str,
) -> String {
    [annotation_id].concat()
}

/// A document whose `storageUri` does not end in its media type's `extension` (definitions/tables/media_types/registry.ml), in capital letters or small (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}` the document's media type, and `{extension}` that extension.
///
/// protocol/specs/src/worker/messages.json, /logged/59/fields/jobId.
pub fn worker_messages_logged_extension_of_another_format_fields_job_id(job_id: &str) -> String {
    [job_id].concat()
}

/// A document whose `storageUri` does not end in its media type's `extension` (definitions/tables/media_types/registry.ml), in capital letters or small (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}` the document's media type, and `{extension}` that extension.
///
/// protocol/specs/src/worker/messages.json, /logged/59/fields/storageUri.
pub fn worker_messages_logged_extension_of_another_format_fields_storage_uri(
    storage_uri: &str,
) -> String {
    [storage_uri].concat()
}

/// A document whose `storageUri` does not end in its media type's `extension` (definitions/tables/media_types/registry.ml), in capital letters or small (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}` the document's media type, and `{extension}` that extension.
///
/// protocol/specs/src/worker/messages.json, /logged/59/fields/format.
pub fn worker_messages_logged_extension_of_another_format_fields_format(
    media_type: &str,
) -> String {
    [media_type].concat()
}

/// A document whose `storageUri` does not end in its media type's `extension` (definitions/tables/media_types/registry.ml), in capital letters or small (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}` the document's media type, and `{extension}` that extension.
///
/// protocol/specs/src/worker/messages.json, /logged/59/fields/expectedExtension.
pub fn worker_messages_logged_extension_of_another_format_fields_expected_extension(
    extension: &str,
) -> String {
    [extension].concat()
}
