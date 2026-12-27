# Generated from the services' tables of protocol/specs/src; do not edit.
# Regenerate: make generate (codegen/lib/python_types/python_types.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""The tables the services keep to, each read as its schema's model: the variables a service reads
and why it refuses to start, what it tells OpenTelemetry and logs, its messages, its jobs'
budgets, the bounds of the bus's replies, and the rest. `SERVICE_TABLES` holds each by its file.
"""

from collections.abc import Mapping
from types import MappingProxyType
from typing import Final

from xynolog.model import WireModel
from xynolog.types import (
    ArchivistDefaultEntityTypes,
    ArchivistLayout,
    ArchivistMessages,
    BusReplyBounds,
    DispatcherMessages,
    EmbeddingRequests,
    GatewayMediaToken,
    GatewayMessages,
    GatewayResponseHeaders,
    GraphSchema,
    InferenceProviderKeys,
    JobsBudgets,
    JobsStorage,
    LibrarianAnswerFormats,
    LibrarianFollowed,
    LibrarianMessages,
    LibrarianPlaces,
    ServiceEnvironmentBootRefusals,
    ServiceEnvironmentVariables,
    ServiceTelemetryLogLines,
    ServiceTelemetryMessages,
    ServiceTelemetryTelemetry,
    SmelterApplied,
    SmelterMessages,
    StewardFollowed,
    StewardRules,
    StewardWords,
    WeaverFolded,
    WeaverMessages,
    WorkerAnswerFormats,
    WorkerGenerationChoices,
    WorkerMessages,
)

__all__ = [
    "ARCHIVIST_DEFAULT_ENTITY_TYPES",
    "ARCHIVIST_LAYOUT",
    "ARCHIVIST_MESSAGES",
    "BUS_REPLY_BOUNDS",
    "DISPATCHER_MESSAGES",
    "EMBEDDING_REQUESTS",
    "GATEWAY_MEDIA_TOKEN",
    "GATEWAY_MESSAGES",
    "GATEWAY_RESPONSE_HEADERS",
    "GRAPH_SCHEMA",
    "INFERENCE_PROVIDER_KEYS",
    "JOBS_BUDGETS",
    "JOBS_STORAGE",
    "LIBRARIAN_ANSWER_FORMATS",
    "LIBRARIAN_FOLLOWED",
    "LIBRARIAN_MESSAGES",
    "LIBRARIAN_PLACES",
    "SERVICE_ENVIRONMENT_BOOT_REFUSALS",
    "SERVICE_ENVIRONMENT_VARIABLES",
    "SERVICE_TABLES",
    "SERVICE_TELEMETRY_LOG_LINES",
    "SERVICE_TELEMETRY_MESSAGES",
    "SERVICE_TELEMETRY_TELEMETRY",
    "SMELTER_APPLIED",
    "SMELTER_MESSAGES",
    "STEWARD_FOLLOWED",
    "STEWARD_RULES",
    "STEWARD_WORDS",
    "WEAVER_FOLDED",
    "WEAVER_MESSAGES",
    "WORKER_ANSWER_FORMATS",
    "WORKER_GENERATION_CHOICES",
    "WORKER_MESSAGES",
]

ARCHIVIST_DEFAULT_ENTITY_TYPES: Final = ArchivistDefaultEntityTypes.model_validate_json(
    '{"$comment":"The vocabulary an Archivist seeds at boot (ARCHIVIST.md \\u00a7 Boot'
    " and shutdown, step 8): each of `entityTypes` that the vocabulary's stream has n"
    "ot recorded is added, in this order, as a `frame:entity-type-added` sent by the "
    "knowledge base itself (`did:web:<domain>`), before the Archivist subscribes to i"
    'ts channels; its facts are the first it publishes.","entityTypes":["Person","Org'
    'anization","Location","Event","Concept","Product","Technology","Date","Author"]}'
)
"""protocol/specs/src/archivist/default-entity-types.json, read as `ArchivistDefaultEntityTypes`."""

ARCHIVIST_LAYOUT: Final = ArchivistLayout.model_validate_json(
    '{"$comment":"Where the Archivist keeps the record on disk (ARCHIVIST.md \\u00a7 T'
    "he record on disk), as far as a reader of its files needs it: each file's tree, "
    "`root` (the working tree) or `stateHome` (the state directory), and its path in "
    "that tree. A path's `{resourceId}` is the resource's id, `{conversationId}` the "
    "conversation's, `{didHash}` the SHA-256 of a principal's DID, and `{uriHash}` of"
    " a storage-uri entry's `uri`, each of its UTF-8 bytes and in lowercase hex, and "
    "its `{shard}` the two-level shard, `<ab>/<cd>`, of the key the file is filed by "
    "(the resource id, the conversation's, the DID, or the entry's `uri`), as definit"
    "ions/tables/archivist/shard_cases.ml states the arithmetic. `streams` is each ki"
    "nd of stream: its `name`, whose `{resourceId}` is the resource's id, whose `{pri"
    "ncipalDid}` is the principal's DID, as it is spelled, and whose `{conversationId"
    "}` is the conversation's id, and its directory, at `path`. A stream is the event"
    " files of its directory, named by `eventFile`, numbered from `first` in `digits`"
    " decimal digits, each holding at most `maxEvents` events, the next event opening"
    " the next file; each line of one is a stored event, compact JSON ended by a sing"
    "le newline, as `storedEvent` names it. A conversation's directory also holds its"
    " messages' files, and no other stream's holds anything else. `chosenFiles` is wh"
    "ere the file of a resource is when the Archivist chooses its place: a `message`'"
    "s, filed by its conversation's id, a `givenText`'s, which is not sharded, and an"
    " `anchoredText`'s, filed by the id of the resource it is of and named by the con"
    "tent it was read from, whose checksum is its `{contentChecksum}`. A given text's"
    " is its own. A resource's view is JSON indented by two spaces, as `view.schema` "
    "names it, and so is each of `projections`, what the vocabulary's stream and the "
    "principals' add up to, as its `schema` names it, and each entry of the storage-u"
    "ri index, as `storageUriIndex.schema` names it; a projection file that is absent"
    ' reads as empty.","streams":{"resource":{"name":"resources/{resourceId}","tree":'
    '"root","path":".xynolog/events/{shard}/{resourceId}"},"vocabulary":{"name":"voca'
    'bulary","tree":"root","path":".xynolog/vocabulary"},"principal":{"name":"princip'
    'als/{principalDid}","tree":"root","path":".xynolog/principals/{shard}/{didHash}"'
    '},"conversation":{"name":"conversations/{conversationId}","tree":"root","path":"'
    '.xynolog/conversations/{shard}/{conversationId}"}},"chosenFiles":{"message":{"tr'
    'ee":"root","path":".xynolog/conversations/{shard}/{conversationId}/{resourceId}"'
    '},"givenText":{"tree":"root","path":".xynolog/conversations/given/{contentChecks'
    'um}"},"anchoredText":{"tree":"root","path":".xynolog/anchored-text/{shard}/{reso'
    'urceId}/{contentChecksum}.json"}},"eventFile":{"name":"events-{number}.jsonl","d'
    'igits":6,"first":1,"maxEvents":10000},"storedEvent":{"$ref":"https://xynolog.org'
    '/protocol/StoredEventResponse.json"},"view":{"tree":"stateHome","path":"resource'
    's/{shard}/{resourceId}.json","schema":{"$ref":"https://xynolog.org/protocol/Reso'
    'urceView.json"}},"projections":{"tree":"stateHome","path":"projections","files":'
    '[{"name":"entitytypes.json","schema":{"$ref":"https://xynolog.org/protocol/Entit'
    'yTypesProjection.json"}},{"name":"tagschemas.json","schema":{"$ref":"https://xyn'
    'olog.org/protocol/TagSchemasProjection.json"}},{"name":"profiles.json","schema":'
    '{"$ref":"https://xynolog.org/protocol/ProfilesProjection.json"}}]},"storageUriIn'
    'dex":{"tree":"stateHome","path":"projections/storage-uri/{shard}/{uriHash}.json"'
    ',"schema":{"$ref":"https://xynolog.org/protocol/StorageUriEntry.json"}}}'
)
"""protocol/specs/src/archivist/layout.json, read as `ArchivistLayout`."""

ARCHIVIST_MESSAGES: Final = ArchivistMessages.model_validate_json(
    '{"$comment":"The words of the Archivist\'s own refusals and of the messages it lo'
    "gs that a reader of its output relies on (ARCHIVIST.md), word for word. A text's"
    " `{name}` is filled as the row's `situation` says, and nothing else in it varies"
    ". `boot` is each refusal to start of the Archivist's own, beside the document an"
    "d account refusals of definitions/tables/service_environment/boot_refusals.ml: w"
    "ritten in that table's `line`, once, to stderr, before it exits with that table'"
    "s `exitCode`; unlike those, these name what the Archivist was pointed at, the ga"
    "teway and the working tree. `unsent` is the failure a reply that cannot be sent "
    "is answered with instead, on the operation's failure channel. `refusals` is each"
    " refusal of an operation, the `message` of its failure, and its `code` where it "
    "carries one; `{channel}` is the operation's request channel. `unauthorized` is t"
    "he refusal of every route of the HTTP surface but `/health`. `http` is each othe"
    "r error a route answers with: its status and the body's `error`, and its `code` "
    "where the body carries one. `logged` is each message the Archivist logs, at its "
    '`level`, with the fields named in `fields`, each of the form given.","boot":[{"n'
    'ame":"no-project-file","situation":"The working tree commits no `.xynolog/config'
    '.yaml`, so it declares no `site.domain` (step 3).","refusal":"The knowledge base'
    " commits no .xynolog/config.yaml, so declares no site.domain: it is the identity"
    ' this knowledge base acts under, and the audience it accepts tokens for"},{"name'
    '":"misplaced-events","situation":"The tree holds an event file, one named as `ev'
    "entFile` in definitions/tables/archivist/layout.ml says, somewhere under `.xynol"
    "og/` where no stream is (step 3): `{root}` is the document's `root`, and `{file}"
    '` the file\'s path from it, `/`-separated. Of several, any one is named.","refusa'
    'l":"The knowledge base at {root} holds events where no log is kept, in {file}. N'
    'othing was changed. Move that log to its place, or delete it, and start again."}'
    ',{"name":"not-a-checkout","situation":"The project file says `git.sync` is true,'
    " and git cannot be run in the root or says it is not inside a work tree (step 6)"
    ": `{root}` is the document's `root`, and `{why}` git's or the system's reason, w"
    'hich varies.","refusal":"The knowledge base\'s project file says git.sync is true'
    ", and {root} is not a git checkout ({why}). Make it one (git init), or set git.s"
    'ync to false."},{"name":"gateway-silent","situation":"The gateway does not answe'
    "r its protected-resource metadata (step 5): `{gateway}` is the document's `gatew"
    'ayUrl`, and `{reason}` why, which varies.","refusal":"The gateway at {gateway} d'
    "id not say which knowledge base it serves (/.well-known/oauth-protected-resource"
    '): {reason}"},{"name":"gateway-elsewhere","situation":"The gateway serves anothe'
    "r knowledge base than the tree (step 5): `{gateway}` is the document's `gatewayU"
    "rl`, `{served}` the `resource` its metadata names, `{root}` the document's `root"
    "`, `{tree}` the tree's audience (`https://<domain>`, each `:` written `/`), and "
    '`{did}` the tree\'s DID.","refusal":"The gateway at {gateway} serves {served}, an'
    'd the tree at {root} is {tree} ({did})"}],"unsent":[{"name":"too-large","situati'
    'on":"A reply whose JSON is larger than a bus message may be: `{bytes}` is its si'
    "ze in bytes, and `{maxBodyBytes}` `POST /bus/emit`'s `x-xynolog-limits.maxBodyBy"
    'tes` in the gateway\'s API.","message":"The answer could not be sent: it is {byte'
    's} bytes, and a bus message may be {maxBodyBytes}"},{"name":"not-sent","situatio'
    'n":"Any other reply that cannot be sent, once the transport gives up, but a `mar'
    "k:commit-ok`, which is logged and not answered (ARCHIVIST.md \\u00a7 Commands): `"
    '{why}` is why, which varies.","message":"The answer could not be sent: {why}"}],'
    '"refusals":[{"name":"uncited-worker","operations":["yield:create","mark:commit"]'
    ',"situation":"A sender holding the worker role whose command cites no `jobId`.",'
    '"message":"{channel} refused: a worker-role emitter must cite the job it fulfils'
    ' in `jobId`"},{"name":"unassigned-job","operations":["yield:create","mark:commit'
    '"],"situation":"A command citing a job that the log of the resource it is checke'
    "d against holds no `job:assigned` of, and that did not make the resource: `{jobI"
    'd}` is the cited job, and `{resourceId}` that resource.","message":"{channel} re'
    "fused: cites job {jobId}, but the log of {resourceId} holds no assignment of it,"
    ' and the job did not make it"},{"name":"not-the-holder","operations":["yield:cre'
    'ate","mark:commit"],"situation":"A command citing a job whose recorded holder is'
    " not its sender: `{jobId}` is the cited job, `{holder}` the assignment's `holder"
    "` or the sender of the `yield:created` the job made, and `{writer}` the command'"
    's sender.","message":"{channel} refused: job {jobId}\'s recorded holder is {holde'
    'r}, not the writer {writer}"},{"name":"sourceless-create","operations":["yield:c'
    'reate"],"situation":"A `yield:create` that cites a job and names no `generatedFr'
    'om.resourceId`.","message":"yield:create refused: a create citing a job must nam'
    'e the source resource its job was assigned on (generatedFrom.resourceId)"},{"nam'
    'e":"annotation-with-provenance","operations":["mark:commit"],"situation":"An ann'
    "otation that arrives with a member the knowledge base sets: `{member}` is the fi"
    "rst it has of `creator`, `generator`, `wasAttributedTo`, `instrument`, in that o"
    "rder, and `{annotationId}` is its `id`. What it was made with is said beside it,"
    ' in the command\'s own `instrument`.","message":"{channel} refused: `{member}` on'
    " annotation {annotationId} is set by the knowledge base, never sent on an annota"
    'tion"},{"name":"not-annotatable","operations":["mark:create-request"],"situation'
    '":"A target whose resource\'s content cannot be annotated: `{mediaType}` is its m'
    'edia type.","message":"\\"{mediaType}\\" cannot be annotated"},{"name":"update-not'
    '-the-display","operations":["yield:update"],"situation":"New content at a place '
    "the resource's display is not at, or for a resource the record holds no display "
    'of: `{uri}` is the URI.","message":"The resource\'s display is not at this storag'
    'e URI: {uri}"},{"name":"storage-uri-scheme","operations":["yield:create","yield:'
    'clone-persist","yield:clone-create","yield:update"],"situation":"A storage URI t'
    'hat does not begin `file://`: `{uri}` is the URI.","message":"Invalid storage UR'
    'I (must start with file://): {uri}"},{"name":"storage-uri-outside","operations":'
    '["yield:create","yield:clone-persist","yield:clone-create","yield:update"],"situ'
    'ation":"A storage URI that begins `file://` and either names the working tree\'s '
    'root or has a `..` part: `{uri}` is the URI.","message":"Invalid storage URI (mu'
    'st name a file inside the working tree): {uri}"},{"name":"storage-uri-hidden","o'
    'perations":["yield:create","yield:clone-persist","yield:clone-create","yield:upd'
    'ate"],"situation":"A storage URI that is neither `storage-uri-scheme`\'s nor `sto'
    "rage-uri-outside`'s and has a part that begins `.`, what prints nothing passed o"
    "ver, and is not `.` alone: the event log, the project file and git's own files a"
    're in such places. `{uri}` is the URI.","message":"Invalid storage URI (must not'
    ' name a hidden file or directory): {uri}"},{"name":"storage-uri-taken","operatio'
    'ns":["yield:create","yield:clone-persist","yield:clone-create"],"situation":"A n'
    "ew resource at a place a resource holds, by whatever name of the place, though t"
    "hat resource be archived or its file be gone: `{uri}` is the URI the command nam"
    'es.","message":"Another resource is at this storage URI: {uri}"},{"name":"checks'
    'um-mismatch","operations":["yield:create","yield:clone-persist","yield:clone-cre'
    'ate","yield:update"],"situation":"Content registered whose file is not the check'
    "sum expected: `{uri}` is the URI, `{expected}` the first 8 characters of the che"
    'cksum expected, and `{actual}` the first 8 of the file\'s.","message":"Checksum m'
    "ismatch for {uri}: expected {expected}... but got {actual}...\\nThe file on disk "
    'differs from the recorded checksum. Has it been modified since staging?"},{"name'
    '":"entity-type-not-registered","operations":["mark:update-entity-types"],"situat'
    'ion":"Types to add that are not in the vocabulary: `{types}` is each that is not'
    ', in the order the command names them, joined by `, `.","message":"Entity type n'
    'ot registered: {types}"},{"name":"resource-not-found","operations":["browse:reso'
    'urce-requested","browse:events-requested","mark:create-request"],"code":"not-fou'
    'nd","situation":"A resource with no events; and, for `mark:create-request`, a ta'
    "rget whose resource the Archivist holds no view of, or whose view holds no displ"
    'ay, so names no media type to annotate.","message":"Resource not found"},{"name"'
    ':"annotated-resource-not-found","operations":["browse:annotation-requested","bro'
    'wse:annotation-history-requested"],"code":"not-found","situation":"An annotation'
    " asked for on a resource the Archivist holds no view of: `{resourceId}` is the r"
    'esource\'s id.","message":"Resource {resourceId} not found in view storage"},{"na'
    'me":"annotation-not-found","operations":["browse:annotation-requested","browse:a'
    'nnotation-history-requested"],"code":"not-found","situation":"An annotation the '
    'resource\'s view does not hold.","message":"Annotation not found"},{"name":"path-'
    'escapes","operations":["browse:directory-requested"],"situation":"A path outside'
    ' the working tree.","message":"path escapes project root"},{"name":"path-not-fou'
    'nd","operations":["browse:directory-requested"],"situation":"A path of the worki'
    'ng tree that is not there.","message":"path not found"},{"name":"clone-source-no'
    't-found","operations":["yield:clone-token-requested"],"situation":"A token asked'
    ' for a resource with no view.","message":"Resource not found"},{"name":"clone-co'
    'ntent-not-found","operations":["yield:clone-token-requested"],"situation":"A tok'
    'en asked for a resource whose content is not in the working tree.","message":"Re'
    'source content not found"},{"name":"invalid-token","operations":["yield:clone-re'
    'source-requested","yield:clone-create"],"situation":"A token the Archivist did n'
    'ot issue, or has forgotten or spent.","message":"Invalid or expired token"},{"na'
    'me":"token-expired","operations":["yield:clone-resource-requested","yield:clone-'
    'create"],"situation":"A token issued more than fifteen minutes before.","message'
    '":"Token expired"},{"name":"token-source-not-found","operations":["yield:clone-r'
    'esource-requested","yield:clone-create"],"situation":"A token whose resource is '
    'no longer held.","message":"Source resource not found"},{"name":"conversation-no'
    't-found","operations":["mark:name-conversation","conversation:start-run","conver'
    'sation:call-tools","conversation:return-tool","conversation:end-run"],"code":"no'
    't-found","situation":"A conversation that has no turn: only a turn begins one.",'
    '"message":"Conversation not found"},{"name":"run-not-found","operations":["yield'
    ':add-turn","conversation:call-tools","conversation:return-tool","conversation:en'
    'd-run"],"code":"not-found","situation":"A run the conversation does not have: `{'
    'runId}` is the run.","message":"Run {runId} is not in the conversation"},{"name"'
    ':"turn-not-found","operations":["yield:add-turn","conversation:start-run"],"code'
    '":"not-found","situation":"A turn to come after, to answer or to show from that '
    "the conversation does not have: `{turnId}` is the turn. A conversation that has "
    'no turn yet has none to come after.","message":"Turn {turnId} is not in the conv'
    'ersation"},{"name":"message-not-found","operations":["yield:add-turn"],"code":"n'
    'ot-found","situation":"A turn whose message is a resource with no view.","messag'
    'e":"Resource not found"},{"name":"id-taken","operations":["yield:add-turn","conv'
    'ersation:start-run","conversation:call-tools","conversation:return-tool"],"situa'
    'tion":"An id the conversation has for something else, or for what another princi'
    "pal sent: `{kind}` is `turn`, `run` or `call`, and `{id}` the id. For `conversat"
    "ion:return-tool` it is a call that has another result. For `conversation:call-to"
    "ols` it is the first call, in the command's order, whose id its run has, where t"
    'he command is not the very one recorded; or whose id the command has twice.","me'
    'ssage":"Another {kind} is recorded under this id: {id}"},{"name":"run-over","ope'
    'rations":["yield:add-turn","conversation:call-tools","conversation:return-tool",'
    '"conversation:end-run"],"situation":"A run that is over, by its turn or by its e'
    'nd, and whose ending is not this command: `{runId}` is the run.","message":"Run '
    '{runId} is over"},{"name":"answer-elsewhere","operations":["yield:add-turn"],"si'
    'tuation":"A turn made by a run that does not come after the turn the run answers'
    ", next or further on: `{turnId}` is the turn the run answers, and `{runId}` the "
    'run.","message":"The turn does not come after turn {turnId}, which run {runId} a'
    'nswers"},{"name":"shown-elsewhere","operations":["conversation:start-run"],"situ'
    'ation":"A turn to show from that is not the turn the run answers, nor on the way'
    " back from it: `{turnId}` is the turn to show from, and `{answersTurnId}` the on"
    'e the run answers.","message":"Turn {turnId} is not on the way back from turn {a'
    'nswersTurnId}"},{"name":"not-a-given-text","operations":["conversation:start-run'
    '"],"situation":"A text the model is given by a resource that is not there, or wa'
    "s made as neither instructions nor tool definitions: `{resourceId}` is the resou"
    'rce.","message":"Resource {resourceId} holds no text given to a model"},{"name":'
    '"call-not-found","operations":["conversation:return-tool"],"code":"not-found","s'
    'ituation":"A result of a call the run did not make: `{callId}` is the call, and '
    '`{runId}` the run.","message":"Run {runId} made no call {callId}"},{"name":"cont'
    'ent-fixed","operations":["yield:update"],"situation":"New content for a resource'
    " made for a conversation: `{resourceId}` is the resource, and `{madeAs}` what it"
    ' was made as.","message":"The content of resource {resourceId} does not change: '
    'it was made as {madeAs}"}],"unauthorized":{"status":401,"error":"unauthorized","'
    'presented":"Bearer error=\\"invalid_token\\"","absent":"Bearer"},"http":[{"name":"'
    'stream-listing-failed","method":"GET","route":"/events","status":500,"situation"'
    ':"A listing of the log\'s streams that failed.","error":"stream listing failed"},'
    '{"name":"resource-events-bad-request","method":"GET","route":"/events/resources/'
    '{resourceId}","status":400,"situation":"A `fromSequence` that is not an integer '
    'of at least 1 in decimal digits, or an id that is not one.","error":"resourceId '
    'path segment and integer fromSequence >= 1 are required"},{"name":"resource-even'
    'ts-read-failed","method":"GET","route":"/events/resources/{resourceId}","status"'
    ':500,"situation":"A read of the stream that failed.","error":"event read failed"'
    '},{"name":"vocabulary-events-bad-request","method":"GET","route":"/events/vocabu'
    'lary","status":400,"situation":"A `fromSequence` that is not an integer of at le'
    'ast 1 in decimal digits.","error":"integer fromSequence >= 1 is required"},{"nam'
    'e":"vocabulary-events-read-failed","method":"GET","route":"/events/vocabulary","'
    'status":500,"situation":"A read of the stream that failed.","error":"event read '
    'failed"},{"name":"principal-events-bad-request","method":"GET","route":"/events/'
    'principals/{principalDid}","status":400,"situation":"A `fromSequence` that is no'
    't an integer of at least 1 in decimal digits, or an id that is not one.","error"'
    ':"principalDid path segment and integer fromSequence >= 1 are required"},{"name"'
    ':"principal-events-read-failed","method":"GET","route":"/events/principals/{prin'
    'cipalDid}","status":500,"situation":"A read of the stream that failed.","error":'
    '"event read failed"},{"name":"conversation-events-bad-request","method":"GET","r'
    'oute":"/events/conversations/{conversationId}","status":400,"situation":"A `from'
    "Sequence` that is not an integer of at least 1 in decimal digits, or an id that "
    'is not one.","error":"conversationId path segment and integer fromSequence >= 1 '
    'are required"},{"name":"conversation-events-read-failed","method":"GET","route":'
    '"/events/conversations/{conversationId}","status":500,"situation":"A read of the'
    ' stream that failed.","error":"event read failed"},{"name":"content-read-failed"'
    ',"method":"GET","route":"/resources/{id}/content","status":500,"situation":"A fi'
    'le missing from the working tree.","error":"content read failed"},{"name":"conte'
    'nt-no-resource","method":"GET","route":"/resources/{id}/content","status":404,"c'
    'ode":"resource","situation":"No view of the resource: `{id}` is the path\'s id.",'
    '"error":"Resource not found: {id}"},{"name":"content-no-representation","method"'
    ':"GET","route":"/resources/{id}/content","status":404,"code":"representation","s'
    'ituation":"A view with no display, or one with no storage URI: `{id}` is the pat'
    'h\'s id.","error":"Resource representation not found: no storageUri for {id}"},{"'
    'name":"content-no-checksum","method":"GET","route":"/resources/{id}/content","st'
    'atus":404,"code":"representation","situation":"A `checksum` that none of the res'
    "ource's representations has: `{id}` is the path's id, and `{checksum}` the check"
    'sum as it was asked.","error":"Resource representation not found: {id} holds non'
    'e with checksum {checksum}"},{"name":"content-range-not-satisfiable","method":"G'
    'ET","route":"/resources/{id}/content","status":416,"situation":"A `Range` that i'
    "s answered 416 by contract/TRANSPORT-HTTP.md \\u00a7 A range of a resource's byte"
    's: `{length}` is how many bytes the representation holds.","error":"Range not sa'
    'tisfiable: the representation holds {length} bytes"},{"name":"jsonld-not-found",'
    '"method":"GET","route":"/resources/{id}/jsonld","status":404,"situation":"A reso'
    'urce with no events.","error":"Resource not found"},{"name":"annotations-not-fou'
    'nd","method":"GET","route":"/resources/{id}/annotations","status":404,"situation'
    '":"No view of the resource, or an id that is not one.","error":"Resource not fou'
    'nd"},{"name":"upload-unattributed","method":"POST","route":"/resources","status"'
    ':400,"situation":"An upload without `Xynolog-Principal`.","error":"Xynolog-Princ'
    'ipal is required: the record attributes every resource to someone"},{"name":"upl'
    'oad-not-multipart","method":"POST","route":"/resources","status":400,"situation"'
    ':"A body that is not `multipart/form-data`.","error":"The body is not multipart/'
    'form-data"},{"name":"upload-unsupported-media","method":"POST","route":"/resourc'
    'es","status":400,"situation":"A `format`, the display\'s or a further file\'s, who'
    'se media type is not one Xynolog knows: `{type}` is the media type.","error":"Un'
    'supported media type: {type}"},{"name":"upload-key-reused","method":"POST","rout'
    'e":"/resources","status":422,"situation":"An `Idempotency-Key` whose resource wa'
    "s recorded from other fields or other bytes of the display, a copy's key sent wi"
    'th no clone token, or a new resource\'s sent with one.","error":"This Idempotency'
    '-Key names a resource recorded from other fields or other bytes"},{"name":"uploa'
    'd-refused","method":"POST","route":"/resources","status":500,"situation":"Bytes '
    "that could not be stored, the display's or a further file's, or a record that is"
    " refused: `{refusal}` says why. For a file that could not be stored it has the f"
    "ile's `storageUri`, and for a refused resource it is as `refusals` states it for"
    ' `yield:create`, or `yield:clone-create` with a clone token.","error":"{refusal}'
    '"},{"name":"representation-unattributed","method":"POST","route":"/resources/{id'
    '}/representations","status":400,"situation":"A file added without `Xynolog-Princ'
    'ipal`.","error":"Xynolog-Principal is required: the record attributes every reso'
    'urce to someone"},{"name":"representation-not-multipart","method":"POST","route"'
    ':"/resources/{id}/representations","status":400,"situation":"A body that is not '
    '`multipart/form-data`.","error":"The body is not multipart/form-data"},{"name":"'
    'representation-unsupported-media","method":"POST","route":"/resources/{id}/repre'
    'sentations","status":400,"situation":"A `format` whose media type is not one Xyn'
    'olog knows: `{type}` is the media type.","error":"Unsupported media type: {type}'
    '"},{"name":"representation-not-an-anchored-text","method":"POST","route":"/resou'
    'rces/{id}/representations","status":400,"situation":"An anchored text whose byte'
    "s do not unpack, as definitions/tables/text/unpack_cases.ml says: `{why}` is why"
    ', which varies.","error":"The file is not an anchored text: {why}"},{"name":"rep'
    'resentation-text-uncited","method":"POST","route":"/resources/{id}/representatio'
    'ns","status":403,"situation":"An anchored text from a principal holding the work'
    'er role, whose upload cites no `jobId`.","error":"A worker cites the job an anch'
    'ored text is for"},{"name":"representation-text-unassigned","method":"POST","rou'
    'te":"/resources/{id}/representations","status":403,"situation":"An anchored text'
    " citing a job that the resource's log holds no `job:assigned` of, and that did n"
    "ot make the resource: `{jobId}` is the cited job, and `{resourceId}` the resourc"
    'e.","error":"The log of {resourceId} holds no assignment of job {jobId}, and the'
    ' job did not make it"},{"name":"representation-text-not-the-holder","method":"PO'
    'ST","route":"/resources/{id}/representations","status":403,"situation":"An ancho'
    "red text citing a job whose recorded holder is not its sender: `{jobId}` is the "
    "cited job, `{holder}` the assignment's `holder` or the sender of the `yield:crea"
    'ted` the job made, and `{writer}` the upload\'s sender.","error":"Job {jobId}\'s r'
    'ecorded holder is {holder}, not {writer}"},{"name":"representation-text-of-anoth'
    'er-job","method":"POST","route":"/resources/{id}/representations","status":403,"'
    'situation":"An anchored text citing a job that its sender holds, whose `job:assi'
    "gned` does not say that it `yields` an anchored text: `{jobId}` is the cited job"
    '.","error":"Job {jobId} yields no anchored text"},{"name":"representation-text-n'
    'ot-derived","method":"POST","route":"/resources/{id}/representations","status":4'
    '00,"situation":"An anchored text for a resource whose display has none: `{type}`'
    ' is the display\'s media type, or `no display`.","error":"This resource\'s text is'
    ' not derived: {type}"},{"name":"representation-text-of-other-content","method":"'
    'POST","route":"/resources/{id}/representations","status":400,"situation":"An anc'
    "hored text whose `contentChecksum` is that of no content the resource's log has "
    'given its display.","error":"This text was read from content the resource never '
    'had"},{"name":"representation-text-replaced","method":"POST","route":"/resources'
    '/{id}/representations","status":409,"situation":"An anchored text whose `replace'
    "s` is not the checksum of the one its content has, or that has none where its co"
    "ntent has one: `{checksum}` is the checksum of the one that content has, or `non"
    'e`.","error":"This content has another anchored text: {checksum}"},{"name":"repr'
    'esentation-no-resource","method":"POST","route":"/resources/{id}/representations'
    '","status":404,"situation":"No view of the resource, or an id that is not one.",'
    '"error":"Resource not found"},{"name":"representation-refused","method":"POST","'
    'route":"/resources/{id}/representations","status":500,"situation":"Bytes that co'
    "uld not be stored, or a record that is refused: `{refusal}` says why, and has th"
    'e `storageUri` of a file that could not be stored.","error":"{refusal}"},{"name"'
    ':"message-unattributed","method":"PUT","route":"/conversations/{conversationId}/'
    'turns/{turnId}","status":400,"situation":"A message without `Xynolog-Principal`.'
    '","error":"Xynolog-Principal is required: the record attributes every resource t'
    'o someone"},{"name":"message-not-an-id","method":"PUT","route":"/conversations/{'
    'conversationId}/turns/{turnId}","status":400,"situation":"An id of the path that'
    ' is not one: `{name}` is the path\'s parameter, `conversationId` or `turnId`.","e'
    'rror":"{name} is not an id"},{"name":"message-not-multipart","method":"PUT","rou'
    'te":"/conversations/{conversationId}/turns/{turnId}","status":400,"situation":"A'
    ' body that is not `multipart/form-data`.","error":"The body is not multipart/for'
    'm-data"},{"name":"message-unsupported-media","method":"PUT","route":"/conversati'
    'ons/{conversationId}/turns/{turnId}","status":400,"situation":"A `format` whose '
    'media type is not one Xynolog knows: `{type}` is the media type.","error":"Unsup'
    'ported media type: {type}"},{"name":"message-misplaced","method":"PUT","route":"'
    '/conversations/{conversationId}/turns/{turnId}","status":409,"situation":"A turn'
    " the conversation cannot take: `{refusal}` is as `refusals` states it for `yield"
    ":add-turn`, where that is `turn-not-found`, `run-not-found`, `run-over` or `answ"
    'er-elsewhere`.","error":"{refusal}"},{"name":"message-another","method":"PUT","r'
    'oute":"/conversations/{conversationId}/turns/{turnId}","status":422,"situation":'
    '"A turn the conversation has, sent by another principal, with other fields or wi'
    "th other bytes: `{turnId}` is the turn. What was sent with the same two ids and "
    'recorded without its turn is held to the same.","error":"Another turn is recorde'
    'd under this id: {turnId}"},{"name":"message-refused","method":"PUT","route":"/c'
    'onversations/{conversationId}/turns/{turnId}","status":500,"situation":"Bytes th'
    'at could not be stored, or a record that is refused: `{refusal}` says why.","err'
    'or":"{refusal}"},{"name":"given-unattributed","method":"POST","route":"/given-te'
    'xts","status":400,"situation":"A text without `Xynolog-Principal`.","error":"Xyn'
    'olog-Principal is required: the record attributes every resource to someone"},{"'
    'name":"given-not-multipart","method":"POST","route":"/given-texts","status":400,'
    '"situation":"A body that is not `multipart/form-data`.","error":"The body is not'
    ' multipart/form-data"},{"name":"given-no-text","method":"POST","route":"/given-t'
    'exts","status":400,"situation":"A text that is empty or not UTF-8.","error":"The'
    ' text is empty, or is not UTF-8"},{"name":"given-not-json","method":"POST","rout'
    'e":"/given-texts","status":400,"situation":"Tool definitions that are not JSON."'
    ',"error":"The tool definitions are not JSON"},{"name":"given-made-otherwise","me'
    'thod":"POST","route":"/given-texts","status":422,"situation":"A text the record '
    'holds as the other kind: `{madeAs}` is what it was made as.","error":"This text '
    'is recorded as another kind: {madeAs}"},{"name":"given-refused","method":"POST",'
    '"route":"/given-texts","status":500,"situation":"A text that could not be stored'
    ', or a record that is refused: `{refusal}` says why.","error":"{refusal}"},{"nam'
    'e":"conversation-read-not-found","method":"GET","route":"/conversations/{convers'
    'ationId}","status":404,"situation":"A conversation that has no turn, or an id th'
    'at is not one.","error":"Conversation not found"},{"name":"run-read-no-conversat'
    'ion","method":"GET","route":"/conversations/{conversationId}/runs/{runId}","stat'
    'us":404,"situation":"A conversation that has no turn, or an id that is not one."'
    ',"error":"Conversation not found"},{"name":"run-read-not-found","method":"GET","'
    'route":"/conversations/{conversationId}/runs/{runId}","status":404,"situation":"'
    'A run the conversation does not have, or an id that is not one.","error":"Run no'
    't found"},{"name":"upload-anchored-text-type","method":"POST","route":"/resource'
    's","status":400,"situation":"The display, or a further, file whose `format` is t'
    "he media type of an anchored text, and which is not added as one: `{type}` is th"
    'e media type.","error":"This media type is an anchored text\'s: {type}"},{"name":'
    '"upload-place-invalid","method":"POST","route":"/resources","status":400,"situat'
    "ion\":\"The display's, or a `representation` part's, `storageUri` that names no pl"
    "ace an upload may: `{refusal}` is the refusal's message, as `refusals` states it"
    ' for `storage-uri-scheme`, `storage-uri-outside` or `storage-uri-hidden`.","erro'
    'r":"{refusal}"},{"name":"upload-place-taken","method":"POST","route":"/resources'
    '","status":409,"situation":"The display\'s, or a `representation` part\'s, `storag'
    "eUri` where another file is, by whatever name of the place: the storage-uri inde"
    "x has an entry for it, or the working tree has something there that is neither a"
    " file of these bytes nor an empty one, or a file or a link to nothing where one "
    "of its directories would be. Another file of the same upload that is to be there"
    ', inside it or around it, is such a file too. `{uri}` is the URI.","error":"Anot'
    'her file is at this storage URI: {uri}"},{"name":"upload-place-empty","method":"'
    'POST","route":"/resources","status":409,"situation":"The display\'s, or a `repres'
    "entation` part's, `storageUri` where an empty file is that no resource holds, an"
    'd the bytes sent are not empty. `{uri}` is the URI.","error":"An empty file is a'
    't this storage URI: {uri}"},{"name":"representation-anchored-text-type","method"'
    ':"POST","route":"/resources/{id}/representations","status":400,"situation":"A fi'
    "le whose `format` is the media type of an anchored text, and which is not added "
    'as one: `{type}` is the media type.","error":"This media type is an anchored tex'
    't\'s: {type}"},{"name":"message-anchored-text-type","method":"PUT","route":"/conv'
    'ersations/{conversationId}/turns/{turnId}","status":400,"situation":"A message\'s'
    " file whose `format` is the media type of an anchored text, and which is not add"
    'ed as one: `{type}` is the media type.","error":"This media type is an anchored '
    'text\'s: {type}"},{"name":"representation-place-invalid","method":"POST","route":'
    '"/resources/{id}/representations","status":400,"situation":"A `storageUri` that '
    "names no place an upload may: `{refusal}` is the refusal's message, as `refusals"
    "` states it for `storage-uri-scheme`, `storage-uri-outside` or `storage-uri-hidd"
    'en`.","error":"{refusal}"},{"name":"representation-place-taken","method":"POST",'
    '"route":"/resources/{id}/representations","status":409,"situation":"A `storageUr'
    "i` where another file is, by whatever name of the place: the storage-uri index h"
    "as an entry for it, or the working tree has something there that is neither a fi"
    "le of these bytes nor an empty one, or a file or a link to nothing where one of "
    'its directories would be. `{uri}` is the URI.","error":"Another file is at this '
    'storage URI: {uri}"},{"name":"representation-place-empty","method":"POST","route'
    '":"/resources/{id}/representations","status":409,"situation":"A `storageUri` whe'
    "re an empty file is that no resource holds, and the bytes sent are not empty. `{"
    'uri}` is the URI.","error":"An empty file is at this storage URI: {uri}"}],"logg'
    'ed":[{"name":"not-an-event","level":"warn","situation":"A line of the log that i'
    "s not an event, found when the views are rebuilt: `{path}` is its event file's p"
    'ath, and `{line}` its line number, counted from 1.","message":"The event log hol'
    'ds something that is not an event","fields":{"what":"{path} line {line} is not a'
    'n event"}},{"name":"generated-not-linked","level":"warn","situation":"A generate'
    "d resource recorded, whose link from the annotation it was generated for could n"
    'ot be recorded.","message":"A generated resource was not linked from its annotat'
    'ion","fields":{}},{"name":"directory-not-flushed","level":"warn","situation":"Th'
    "e first directory in the life of the process that the storage under it cannot fl"
    "ush, as the system says with `EINVAL`: `{directory}` is its path. The Archivist "
    'flushes the root when it starts, so each start on such storage logs this.","mess'
    'age":"This storage cannot flush a directory: a power cut may take files made sho'
    'rtly before it, new resources and their history among them","fields":{"directory'
    '":"{directory}"}},{"name":"completion-of-another-verb","level":"warn","situation'
    '":"A `job:complete` whose `jobType` is not the one the stream records for the jo'
    'b, which is not recorded.","message":"job:complete of another verb than the job\''
    's","fields":{}},{"name":"completion-of-another-yield","level":"warn","situation"'
    ":\"A `yield` job's `job:complete` whose `result` is of another thing than the str"
    'eam records that the job `yields`, which is not recorded.","message":"job:comple'
    'te of another thing than the job yields","fields":{}}]}'
)
"""protocol/specs/src/archivist/messages.json, read as `ArchivistMessages`."""

DISPATCHER_MESSAGES: Final = DispatcherMessages.model_validate_json(
    '{"$comment":"The words of the dispatcher\'s own refusals (JOBS.md \\u00a7 Channels'
    "): for each situation it refuses an operation in itself, the operation, the `mes"
    "sage` of the CommandError it replies with on the operation's failure channel, an"
    "d its `code` where it carries one, word for word. A refusal the dispatcher relay"
    "s carries the relayed words, not these: a vocabulary read's failure (for an Arch"
    "ivist that is not connected, definitions/tables/gateway/messages.ml's failure `p"
    "eer-unavailable`), and the store's error. A text's `{name}` is filled as the row"
    "'s `situation` says. `errors` is each error the dispatcher writes into a job's r"
    'ecord on its own, with its failure class.","refusals":[{"name":"create-without-u'
    'ser","operation":"job:create","situation":"A `job:create` with no `_userId` (che'
    "ck 1). The gateway stamps `_userId` on every frame it accepts, so only a frame t"
    'hat reached the bus around it is refused so.","message":"_userId is required (in'
    'jected by bus gateway)"},{"name":"entity-type-not-registered","operation":"job:c'
    'reate","situation":"A `mark` linking job, or a `yield` job, naming entity types '
    "that are not registered (checks 2 and 5): `{types}` is each that is not, in the "
    'order the job names them, joined by `, `.","message":"Entity type not registered'
    ': {types}"},{"name":"tag-schema-not-registered","operation":"job:create","situat'
    'ion":"A `mark` tagging job whose `schemaId` names no registered tag schema (chec'
    'k 3): `{schemaId}` is the `schemaId`.","message":"Tag schema not registered: {sc'
    'hemaId}"},{"name":"yield-parameter","operation":"job:create","situation":"A `yie'
    "ld` job that yields a resource, given parameters GenerationJobParams does not na"
    "me (check 4): `{params}` is each, in the order the job gives them, joined by `, "
    '`.","message":"a yield job takes no parameter {params}"},{"name":"not-a-worker",'
    '"operation":"job:claim","code":"unauthorized","situation":"A `job:claim` whose `'
    '_roles` does not hold the worker role, checked before the queue is consulted.","'
    'message":"job:claim refused: the caller is not a worker for this knowledge base"'
    '},{"name":"none-pending","operation":"job:claim","code":"none-pending","situatio'
    'n":"A `job:claim` from a worker that no pending job matches: a decline, not an e'
    'rror.","message":"No pending job matches the claim"},{"name":"claim-without-user'
    '","operation":"job:claim","situation":"A `job:claim` from a worker with no `_use'
    "rId`, checked after the transition, which leaves the job `running`. The gateway "
    "stamps `_userId` on every frame it accepts, so only a frame that reached the bus"
    ' around it is refused so.","message":"job:claim missing _userId (gateway injecti'
    'on)"},{"name":"cancel-without-user","operation":"job:cancel-requested","situatio'
    'n":"A `job:cancel-requested` with no `_userId`, checked before the queue is cons'
    "ulted: a request to cancel names who asks. The gateway stamps `_userId` on every"
    " frame it accepts, so only a frame that reached the bus around it is refused so."
    '","message":"job:cancel-requested missing _userId (gateway injection)"},{"name":'
    '"job-not-found","operation":"job:status-requested","code":"not-found","situation'
    '":"A `job:status-requested` naming a job the queue holds no record of, never cre'
    'ated or deleted by retention, or one it keeps no longer and has yet to delete.",'
    '"message":"Job not found"},{"name":"list-not-sent","operation":"job:list-request'
    'ed","situation":"A page of a `job:list-requested` that could not be sent, once t'
    'he transport gives up: `{why}` is why.","message":"The page could not be sent: {'
    'why}"}],"errors":[{"name":"presumed-dead","situation":"The dead-worker sweep\'s, '
    "for a running job with no write for `staleRunningMs`: `{minutes}` is `staleRunni"
    "ngMs` divided by 60000, as the shortest decimal that reads back as that number, "
    'with no `.0` when it is whole.","error":"worker presumed dead \\u2014 no progress'
    ' within {minutes} minutes","failureClass":"transient"}]}'
)
"""protocol/specs/src/dispatcher/messages.json, read as `DispatcherMessages`."""

EMBEDDING_REQUESTS: Final = EmbeddingRequests.model_validate_json(
    '{"$comment":"How a service asks its embedding provider for vectors (SMELTER.md \\'
    "u00a7 The embedding provider), as `xynolog-vectors` asks for every service that "
    "embeds. `providers` states, for each kind of provider, how many texts a request "
    "carries and how many requests are made of it at once. `requestSeconds` is each r"
    "equest's own time. `busy` is which statuses say a provider is busy, and how long"
    " a request for documents waits before each asking again. `startAgain` is how man"
    "y times a starting service asks again a provider that is still fetching its mode"
    'l, or still starting.","providers":{"ollama":{"textsPerRequest":128,"atOnce":1},'
    '"voyage":{"textsPerRequest":128,"atOnce":4}},"requestSeconds":15,"busy":{"status'
    'es":[429,503],"againAfterSeconds":[1,2,4]},"startAgain":12}'
)
"""protocol/specs/src/embedding/requests.json, read as `EmbeddingRequests`."""

GATEWAY_MEDIA_TOKEN: Final = GatewayMediaToken.model_validate_json(
    '{"$comment":"The media token (the `mediaToken` scheme of the gateway\'s document)'
    ": what `POST /api/tokens/media` answers, and the one credential `GET /api/resour"
    "ces/{id}` takes in its `token` query parameter. It is a JSON Web Token with `hea"
    "der`, signed by HS256 with the first key of the gateway's `JWT_SECRET` ring, whi"
    "ch signs nothing else; it is accepted under any key of the ring. Its claims are "
    "`claims`, with `{domain}` the domain the gateway's document names, `{resourceId}"
    "` the resource it was asked for and `{checksum}` the checksum of the one file of"
    " it that it was asked for, and `iat`, the second it was minted, and `exp`, `life"
    "timeSeconds` later. The gateway accepts one with no leeway on `exp`, whose `purp"
    "ose`, `iss`, `sub` and `checksum` are these, `sub` the resource the path names a"
    "nd `checksum` the one the query names; anything else is refused (definitions/tab"
    "les/gateway/messages.ml, `refused-media-token`), and anywhere else a media token"
    ' is no credential.","header":{"alg":"HS256","typ":"JWT"},"claims":{"purpose":"me'
    'dia","iss":"{domain}","sub":"{resourceId}","checksum":"{checksum}"},"lifetimeSec'
    'onds":3600}'
)
"""protocol/specs/src/gateway/media-token.json, read as `GatewayMediaToken`."""

GATEWAY_MESSAGES: Final = GatewayMessages.model_validate_json(
    '{"$comment":"The words of the gateway\'s own refusals (TRANSPORT-HTTP.md \\u00a7 E'
    "rrors): for each situation it refuses a request in itself, the status, the Error"
    "Response's (or LimitRefusal's) `error`, and its `code` and `hint` where it carri"
    "es them, word for word. A refusal the gateway relays from the Archivist carries "
    "the Archivist's words, not these, and a refusal of one of these situations carri"
    "es no other text. A text's `{name}` is filled as the row's `situation` says. Wha"
    "t the gateway logs of a refusal is its own: a refused token is told only that it"
    " was refused, and its log says why. `failures` is each failure frame the gateway"
    " delivers itself on the stream of the client whose request it answers, in place "
    "of an answer nobody can give. `challenges` is the `WWW-Authenticate` of each 401"
    ", in the form the Unauthorized response states; a 429 that replaces a 401 carrie"
    's none.","messages":[{"name":"no-credential","status":401,"situation":"A protect'
    "ed operation, asked with no credential: no `Authorization` header, a scheme that"
    " is not `Bearer`, a `Bearer` with no token, or a media token anywhere it is not "
    'accepted.","error":"Unauthorized","hint":"Authentication required: send an `Auth'
    "orization: Bearer <token>` header. A raw browser navigation to a protected resou"
    'rce is unauthenticated."},{"name":"refused-token","status":401,"situation":"A be'
    'arer token the gateway does not accept.","error":"Invalid token"},{"name":"refus'
    'ed-media-token","status":401,"situation":"A media token `GET /api/resources/{id}'
    "` does not accept: expired, of another knowledge base, of another resource, of a"
    'nother file than the read names or on a read that names none, or not one.","erro'
    'r":"Invalid media token"},{"name":"refusal-rate","status":429,"code":"refusal-ra'
    'te","situation":"Any of the 401s above, once the refusals its holder has had hav'
    'e used their allowance.","error":"The credential was refused, and its holder\'s r'
    'efused requests have used their allowance"},{"name":"not-json","status":400,"sit'
    'uation":"An operation whose body is JSON, given one that is not.","error":"The b'
    'ody is not JSON"},{"name":"no-idempotency-key","status":400,"situation":"An oper'
    'ation that requires an `Idempotency-Key`, asked without one.","error":"The reque'
    'st carries no Idempotency-Key"},{"name":"idempotency-key-not-text","status":400,'
    '"situation":"An `Idempotency-Key` with a character that is not visible ASCII.","'
    'error":"The Idempotency-Key is not text: only visible ASCII characters"},{"name"'
    ':"idempotency-key-length","status":400,"situation":"An `Idempotency-Key` shorter'
    " or longer than its parameter allows: `{minLength}` and `{maxLength}` are its sc"
    'hema\'s.","error":"The Idempotency-Key must be {minLength} to {maxLength} charact'
    'ers"},{"name":"not-an-id","status":400,"situation":"An upload to a conversation '
    "or a turn whose id in the path is not one: `{name}` is the path's parameter, `co"
    'nversationId` or `turnId`. The Archivist is not asked.","error":"{name} is not a'
    'n id"},{"name":"unknown-channel","status":400,"situation":"An emit on a channel '
    'the bus registry does not register: `{channel}` is the one it named.","error":"U'
    'nknown channel: {channel}"},{"name":"not-emitted","status":400,"situation":"An e'
    "mit on a channel no principal may emit through the gateway: one that never leave"
    "s a process, or one the gateway publishes itself (the bus registry's `mayEmit`)."
    ' `{channel}` is the one it named.","error":"{channel} is not emitted through the'
    ' gateway"},{"name":"emit-forbidden","status":403,"situation":"An emit on a chann'
    "el only a principal holding a role may emit, by one whose token does not carry i"
    "t (the bus registry's `mayEmit`): `{channel}` is the channel, and `{role}` the r"
    'ole.","error":"Only a principal holding {role} may emit {channel}"},{"name":"inv'
    'alid-payload","status":400,"situation":"An emit whose payload its channel\'s sche'
    "ma refuses: `{channel}` is the channel, and `{problems}` each refusal, as `<the "
    "JSON Pointer of what is refused, or root>: <the refusal>`, joined by `; `. A mem"
    "ber that is missing, or that its object may not have, is refused of the object, "
    "and the refusal names the member. Where a schema is one of several, the refusals"
    " are those of the one the value says it is. An object says it by the member the "
    "schema's `discriminator` names; where that member is missing, or says none of th"
    "em, that is the one refusal. Any other value says it by what it is and holds: on"
    "e of the several is ruled out by the value's JSON type, by a member of the value"
    " that it has not and another has, and by what a member holds, where it refuses t"
    "hat and another takes it. Where none is left, or more than one, the one refusal "
    'is that the value is none of them.","error":"Invalid payload for {channel}: {pro'
    'blems}"},{"name":"correlation-without-client","status":400,"situation":"An emit '
    'that carries a `correlationId` and no `clientId`: `{channel}` is its channel.","'
    'error":"clientId is required to emit {channel} with a correlationId"},{"name":"n'
    'o-subscription","status":400,"situation":"A subscription with no global channel '
    'and no scoped entry.","error":"At least one global channel or scoped entry is re'
    'quired"},{"name":"duplicate-scope","status":400,"situation":"A subscription whos'
    'e `scoped` names one scope twice: `{scope}` is that scope.","error":"duplicate s'
    'cope \\"{scope}\\" in matrix"},{"name":"not-found","status":404,"situation":"A pat'
    'h the gateway does not serve, or a method a path it serves does not take.","erro'
    'r":"Not found"},{"name":"resource-not-found","status":404,"situation":"A resourc'
    "e the knowledge base does not hold: an `{id}` that is no ResourceId, one the Arc"
    "hivist holds no view of, or one whose bytes the Archivist answers it does not ho"
    'ld the resource of.","error":"Resource not found"},{"name":"conversation-not-fou'
    'nd","status":404,"situation":"A conversation the knowledge base does not hold: a'
    " `{conversationId}` that is no ConversationId, or one the Archivist answers it d"
    'oes not hold.","error":"Conversation not found"},{"name":"run-not-found","status'
    '":404,"situation":"A run a conversation the knowledge base holds does not have: '
    "a `{runId}` that is no RunId, or one the Archivist answers the conversation does"
    ' not have.","error":"Run not found"},{"name":"representation-not-found","status"'
    ':404,"situation":"A resource the knowledge base holds, whose bytes the Archivist'
    " answers it does not hold, or which has no representation with the `checksum` as"
    'ked for.","error":"Resource representation not found"},{"name":"correlation-clai'
    'med","status":409,"situation":"An emit whose `correlationId` another client has '
    'claimed: `{correlationId}` is it.","error":"correlationId {correlationId} is alr'
    'eady claimed"},{"name":"too-large","status":413,"situation":"A body larger than '
    'its operation\'s `maxBodyBytes`, which `{maxBodyBytes}` is.","error":"The body is'
    ' larger than {maxBodyBytes} bytes, this operation\'s maxBodyBytes"},{"name":"idem'
    'potency-key-reused","status":422,"code":"unprocessable","situation":"An emit sen'
    't again under its `Idempotency-Key` with another body.","error":"This Idempotenc'
    'y-Key was first sent with another body"},{"name":"emit-rate","status":429,"code"'
    ':"emit-rate","situation":"An emit past its principal\'s emit-rate bucket.","error'
    '":"This principal\'s emits have used its bucket"},{"name":"unanswered-requests","'
    'status":429,"code":"unanswered-requests","situation":"A request on the bus past '
    'its client\'s unanswered requests: `{max}` is the most it may hold.","error":"cli'
    'ent has {max} unanswered requests; retry when one settles"},{"name":"streams","s'
    'tatus":429,"code":"streams","situation":"A subscription past the streams its pri'
    'ncipal may hold.","error":"This principal holds as many streams as it may"},{"na'
    'me":"internal","status":500,"situation":"A fault of the gateway\'s own; its log s'
    'ays what.","error":"Internal server error"},{"name":"content-store-unavailable",'
    '"status":503,"situation":"A read or an upload the Archivist did not answer as it'
    "s API states: it could not be reached, it did not answer in time, it refused the"
    " gateway, or it answered what its API does not; or the gateway could not get its"
    ' own service token to ask it with.","error":"Content store unavailable"},{"name"'
    ':"plane-unavailable","status":503,"situation":"An emit, or anything that reads o'
    "r writes a table the replicas share, while the signal plane's broker is not conn"
    'ected.","error":"The signal plane is unavailable: its broker is not connected"},'
    '{"name":"capacity","status":503,"code":"capacity","situation":"A subscription pa'
    'st the queued bytes the gateway can hold.","error":"The gateway holds as many qu'
    'eued bytes as it can"}],"failures":[{"name":"peer-unavailable","code":"peer-unav'
    'ailable","situation":"A request on the bus that no subscriber answers: `{channel'
    '}` is the request\'s channel. Its payload carries no stamp.","message":"No subscr'
    'iber for {channel}: the service that answers it is not connected"}],"challenges"'
    ':{"noCredential":"Bearer resource_metadata=\\"{origin}/.well-known/oauth-protecte'
    'd-resource\\"","refused":"Bearer error=\\"invalid_token\\", resource_metadata=\\"{or'
    'igin}/.well-known/oauth-protected-resource\\""}}'
)
"""protocol/specs/src/gateway/messages.json, read as `GatewayMessages`."""

GATEWAY_RESPONSE_HEADERS: Final = GatewayResponseHeaders.model_validate_json(
    '{"$comment":"The headers the gateway puts on every response it sends (TRANSPORT-'
    "HTTP.md \\u00a7 Every response): on every route, whatever its status, a success, "
    "an error, bytes and a stream alike. `every` is each header every response carrie"
    "s, with its value, exactly: the security headers, and CORS that is open to every"
    " origin. `requestId` is the header that names the request: a new UUID for each r"
    "equest, in lower case with hyphens, which each line the gateway logs while it an"
    "swers the request carries as its `requestId` (definitions/tables/service_telemet"
    "ry/log_lines.ml). `absent` is each header no response carries: the API is bearer"
    "-only, so no origin can ride a browser's ambient credentials. `preflight` is how"
    " the gateway answers an `OPTIONS` request, before it routes it and whatever its "
    "path: with its `status` and no body, every header of `every` and `requestId`, ea"
    "ch of its `headers`, and, when the request carries the header an `echoes` entry "
    "names, that entry's header with the request header's value, and then a `Vary` of"
    ' `vary`.","every":[{"name":"Access-Control-Allow-Origin","value":"*"},{"name":"X'
    '-Frame-Options","value":"DENY"},{"name":"X-Content-Type-Options","value":"nosnif'
    'f"},{"name":"Strict-Transport-Security","value":"max-age=31536000; includeSubDom'
    'ains"},{"name":"Content-Security-Policy","value":"default-src \'none\'; frame-ance'
    "stors 'none'; base-uri 'none'; form-action 'none'\"},{\"name\":\"X-XSS-Protection\",\""
    'value":"1; mode=block"},{"name":"Referrer-Policy","value":"no-referrer"},{"name"'
    ':"Permissions-Policy","value":"camera=(), geolocation=(), microphone=(), payment'
    '=(), usb=(), interest-cohort=()"}],"requestId":"X-Request-ID","absent":["Access-'
    'Control-Allow-Credentials"],"preflight":{"status":204,"headers":[{"name":"Access'
    '-Control-Allow-Methods","value":"GET,HEAD,PUT,POST,DELETE,PATCH"}],"echoes":[{"n'
    'ame":"Access-Control-Allow-Headers","of":"Access-Control-Request-Headers"}],"var'
    'y":"Access-Control-Request-Headers"}}'
)
"""protocol/specs/src/gateway/response-headers.json, read as `GatewayResponseHeaders`."""

GRAPH_SCHEMA: Final = GraphSchema.model_validate_json(
    '{"$comment":"The shape of the graph every store keeps (WEAVER.md \\u00a7 What the'
    " graph holds), as a reader of a store finds it: each kind of node by its label, "
    "the property it is one of its kind by (`key`) and the properties a reader finds "
    "one by (`lookups`); each kind of relationship by its type, the kind of node it g"
    "oes from and the kind it goes to; and the stub. What a node holds is its codec r"
    "ow, the `properties` and `json` of definitions/tables/graph/codec_cases.ml's par"
    "t that `row` names; a node without a row holds its key alone. How a store spells"
    " a node, a list or a property is its own dialect, as definitions/tables/graph/co"
    "dec_cases.ml says of a row. What a link, a turn or a conversation goes to and th"
    "e graph has not been given yet is a stub: a node holding its key and the marker,"
    " `true`, and nothing else. It is not a resource the graph holds: no read answers"
    " it, lists it, counts it or follows it. Storing the resource fills it in, and th"
    "e marker goes. A store makes what else it likes of its own, such as a second lab"
    'el or an index; no reader reads it.","nodes":{"resource":{"label":"Resource","ro'
    'w":"resourceStored","key":"id","lookups":["name","entityTypes"]},"annotation":{"'
    'label":"Annotation","row":"annotationStored","key":"id","lookups":["resourceId"]'
    '},"entityType":{"label":"EntityType","key":"name","lookups":[]},"conversation":{'
    '"label":"Conversation","row":"conversationStored","key":"id","lookups":[]},"turn'
    '":{"label":"Turn","row":"turnStored","key":"id","lookups":["conversationId"]}},"'
    'relationships":{"belongsTo":{"type":"BELONGS_TO","from":"annotation","to":"resou'
    'rce","says":"The resource the annotation is on, the one its row\'s `resourceId` n'
    'ames. An annotation has one."},"references":{"type":"REFERENCES","from":"annotat'
    'ion","to":"resource","says":"The resource the annotation links to, the one its r'
    "ow's `source` names, held or a stub. An annotation has one where its row has a `"
    'source`, and none where it has not."},"taggedAs":{"type":"TAGGED_AS","from":"ann'
    'otation","to":"entityType","says":"One of the annotation\'s entity tags, the enti'
    'ty type of that name. An annotation has one to each of its tags."},"partOf":{"ty'
    'pe":"PART_OF","from":"turn","to":"conversation","says":"The conversation the tur'
    'n is in, the one its row\'s `conversationId` names. A turn has one."},"comesAfter'
    '":{"type":"COMES_AFTER","from":"turn","to":"turn","says":"The turn, of the same '
    "conversation, that the turn comes after. A turn has one, or none where it begins"
    ' its conversation. Two turns that come after one are two branches."},"hasMessage'
    '":{"type":"HAS_MESSAGE","from":"turn","to":"resource","says":"The resource that '
    'is the turn\'s message, held or a stub. A turn has one."},"wasGiven":{"type":"WAS'
    '_GIVEN","from":"conversation","to":"resource","says":"A text a model was given i'
    "n the conversation, held or a stub. A conversation has one to each text, however"
    ' many of its runs were given it."}},"stub":{"node":"resource","marker":"stub"}}'
)
"""protocol/specs/src/graph/schema.json, read as `GraphSchema`."""

INFERENCE_PROVIDER_KEYS: Final = InferenceProviderKeys.model_validate_json(
    '{"$comment":"Which inference providers take a key (WORKER-SERVICE.md B4, LIBRARI'
    "AN.md \\u00a7 Settings), as each factory that makes an engine's client decides it"
    ": a key is the value of the variable an engine's `apiKeyEnv` names. A client of "
    "a provider that `always` takes one is refused where none is given (definitions/t"
    "ables/worker/messages.ml's `key-required`). The companies' APIs always take one."
    " A llama.cpp server and a vLLM server take one where whoever runs it set one. An"
    " Ollama takes none. `called` is what a service's words call a provider, `key-req"
    'uired`\'s `{called}` among them.","providers":{"anthropic":{"key":"always","calle'
    'd":"Anthropic"},"google":{"key":"always","called":"Google"},"llamacpp":{"key":"w'
    'here-set","called":"llama.cpp"},"ollama":{"key":"never","called":"Ollama"},"open'
    'ai":{"key":"always","called":"OpenAI"},"together":{"key":"always","called":"Toge'
    'ther"},"vllm":{"key":"where-set","called":"vLLM"}}}'
)
"""protocol/specs/src/inference/provider-keys.json, read as `InferenceProviderKeys`."""

JOBS_BUDGETS: Final = JobsBudgets.model_validate_json(
    '{"$comment":"The retry budget of each kind of job (JOBS.md \\u00a7 The record): t'
    "he `maxRetries` the dispatcher writes into a new job's record. One row for `mark"
    "` jobs, and one for each thing a `yield` job yields (JobYield). Whether a failed"
    " attempt is retried within the budget is definitions/tables/jobs/retry_cases.ml'"
    's.","budgets":[{"jobType":"mark","maxRetries":1},{"jobType":"yield","yields":"re'
    'source","maxRetries":0},{"jobType":"yield","yields":"anchored-text","maxRetries"'
    ":1}]}"
)
"""protocol/specs/src/jobs/budgets.json, read as `JobsBudgets`."""

JOBS_STORAGE: Final = JobsStorage.model_validate_json(
    '{"$comment":"Where the job queue keeps its state on the broker: the names and su'
    "bjects every implementation of the queue must use, so that work queued by one su"
    "rvives a switch to another. The queue is JetStream. A job is published once, whe"
    "n it is created, on `<subjectRoot>.<jobType>` into the work-queue stream `stream"
    ".name`, which captures every subject under the root; the durable consumer `consu"
    "mer.durableName` delivers each message to the dispatcher that holds it as the jo"
    "b's lease. The job itself lives in the KV bucket `bucket.name`, one JobRecord pe"
    "r job keyed by the job's id, and every change to a record is a compare-and-swap "
    "on its revision. The stream is a work queue; the consumer acknowledges explicitl"
    "y, delivers from the start, and never gives a message up on its own count (the q"
    "ueue decides retries), nor holds one back for want of an acknowledgement, since "
    "each waiting job is a message the dispatcher has not acknowledged; the bucket ke"
    "eps one revision per key. The dispatcher creates the stream, the consumer and th"
    "e bucket when they are missing, and at each start changes a consumer that is not"
    " as it would have made it. The stream and the bucket it never updates, so a chan"
    'ged setting of either takes effect only on a broker that has not seen it.","stre'
    'am":{"name":"JOBS","subjectRoot":"jobs"},"consumer":{"durableName":"dispatcher-l'
    'eases","maxAckPending":-1},"bucket":{"name":"jobs","record":"JobRecord"}}'
)
"""protocol/specs/src/jobs/storage.json, read as `JobsStorage`."""

LIBRARIAN_ANSWER_FORMATS: Final = LibrarianAnswerFormats.model_validate_json(
    '{"$comment":"What the Librarian asks a model to answer in (LIBRARIAN.md \\u00a7 T'
    "he prompts): the JSON Schema of one element of the array a prompt asks for. `for"
    "mats` has one row for each prompt definitions/tables/librarian/prompt_cases.ml's"
    " `elements` names, named by it. Each `element` is the schema `elements` names fo"
    "r its prompt (librarian/elements/) without its `$schema` and `$id`: a provider i"
    "s handed the schema's body, and nothing that names it, written as it is here, me"
    "mber for member, but for OpenAI, whose form of it is definitions/tables/inferenc"
    'e/driver_cases.ml\'s.","formats":[{"name":"score","about":"A score: a candidate\'s'
    ' number as `candidate`, and how well it answers the reference as `score`.","elem'
    'ent":{"type":"object","properties":{"candidate":{"type":"number"},"score":{"type'
    '":"number"}},"required":["candidate","score"],"additionalProperties":false}},{"n'
    'ame":"reference-suggestions","about":"A suggestion of what to look at next for a'
    ' reference, as `suggestion`.","element":{"type":"object","properties":{"suggesti'
    'on":{"type":"string"}},"required":["suggestion"],"additionalProperties":false}}]'
    "}"
)
"""protocol/specs/src/librarian/answer-formats.json, read as `LibrarianAnswerFormats`."""

LIBRARIAN_FOLLOWED: Final = LibrarianFollowed.model_validate_json(
    '{"$comment":"The signals a Librarian follows (LIBRARIAN.md \\u00a7 What it answer'
    "s, \\u00a7 The waits). Following a signal is naming its channel on the Librarian'"
    "s stream and noting each frame of it the moment it is delivered, behind no reque"
    "st, as how far another service's store has got for a resource; a signal whose pa"
    "yload is not its channel's is logged and passed by. `signals` is each channel it"
    " follows, a channel of definitions/tables/bus/registry.ml, and none is a recorde"
    'd event. It follows no other.","signals":["weave:applied","smelt:settled"]}'
)
"""protocol/specs/src/librarian/followed.json, read as `LibrarianFollowed`."""

LIBRARIAN_MESSAGES: Final = LibrarianMessages.model_validate_json(
    '{"$comment":"The words of a Librarian\'s refusals to start on its document or its'
    " environment (LIBRARIAN.md \\u00a7 Settings), and of the messages it logs that a "
    "reader of its output relies on, word for word. A text's `{name}` is filled as th"
    "e row's `situation` says, and nothing else in it varies. `boot` is each such ref"
    "usal, written in definitions/tables/service_environment/boot_refusals.ml's `line"
    "`, once, to stderr, before the service exits with that table's `exitCode`: a row"
    " that names `bootRefusal` is that table's refusal of that name, its `{service}` "
    "`librarian` and its `{schema}` `LibrarianConfig`; any other row is the Librarian"
    "'s own. A refusal names the member of the document that is refused, and never a "
    "variable the document names: a secret written where its variable's name belongs "
    "is a value found in the document. `failures` is each failure of a request that i"
    "s the Librarian's own, as its `message`, on the request's failure channel. `logg"
    "ed` is each such message of its own it logs, at its `level`, with the facts name"
    "d in `fields`, each of the form given, and the facts named in `carries` beside t"
    "hem. What other services log too is stated once for all of them: `confirmed` in "
    "definitions/tables/service_telemetry/messages.ml, and what a driver of a model a"
    'nd a limits answer log in definitions/tables/worker/messages.ml.","boot":[{"name'
    '":"unnamed","situation":"Started without `--config <path>` or `--config=<path>` '
    'naming a path.","bootRefusal":"unnamed"},{"name":"unreadable","situation":"The p'
    'ath names no file the service can read.","bootRefusal":"unreadable"},{"name":"no'
    't-json","situation":"The file is not JSON.","bootRefusal":"not-json"},{"name":"i'
    'nvalid","situation":"The document is not a LibrarianConfig.","bootRefusal":"inva'
    'lid"},{"name":"graph-in-memory","situation":"A graph whose `type` is `memory`.",'
    '"refusal":"graph.type is memory: a graph held in the librarian\'s own memory is n'
    'ot the graph the Weaver writes"},{"name":"vectors-in-memory","situation":"A vect'
    'or index whose `type` is `memory`.","refusal":"vectors.type is memory: an index '
    'held in the librarian\'s own memory is not the index the Smelter writes"},{"name"'
    ':"settle-too-long","situation":"A `gather.settleTimeoutMs` that, with the millis'
    "econds a gather can wait for the graph (LIBRARIAN.md \\u00a7 The knowledge graph)"
    ", is not less than `heldJobStallMs` of definitions/tables/client/timing.ml: `{he"
    "ldJobStallMs}` is that, `{graphWaitMs}` the wait for the graph, and `{bound}` th"
    'e first less the second, each in decimal digits.","refusal":"gather.settleTimeou'
    "tMs must be less than {bound}: with the {graphWaitMs} milliseconds a gather can "
    "wait for the graph, it is to end before a held job is called stalled (heldJobSta"
    'llMs, {heldJobStallMs})"},{"name":"service-account-unset","situation":"`XYNOLOG_'
    "OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is unset or empty: `{variable}` "
    'is the first of the two that is, in that order.","refusal":"{variable} is not se'
    't in the librarian\'s environment: a librarian signs in as a service account"},{"'
    'name":"secret-unset","situation":"A member of the document names a variable that'
    " is unset or empty: `{member}` is that member, `graph.passwordEnv`, `embedding.a"
    'piKeyEnv`, `vectors.tokenEnv`, `matcher.apiKeyEnv` or `gatherer.apiKeyEnv`.","re'
    'fusal":"{member} names a variable that is not set in the librarian\'s environment'
    '"},{"name":"api-key-unnamed","situation":"An actor whose provider always takes a'
    " key (definitions/tables/inference/provider_keys.ml) names no variable for one b"
    "y its `apiKeyEnv`: `{actor}` is the actor, `matcher` or `gatherer`, `{provider}`"
    " its provider, and `{refused}` definitions/tables/worker/messages.ml's `factory`"
    ' row `key-required`.","refusal":"{actor}.apiKeyEnv is not stated, and {actor}.en'
    'gine.provider is {provider}: {refused}"},{"name":"catalogue-refused","situation"'
    ':"An actor whose client is made with what the model catalogue says of its model,'
    " where the file `modelCatalogue` names cannot be read, states nothing of the mod"
    "el, or names a least reasoning effort the provider has no level for: `{catalogue"
    "}` is `modelCatalogue`, `{actor}` the actor, `matcher` or `gatherer`, and `{refu"
    "sed}` definitions/tables/worker/messages.ml's `factory` row `catalogue-unreadabl"
    'e`, `catalogue-lacks-model` or `effort-unsendable`.","refusal":"modelCatalogue n'
    'ames {catalogue}, which does not serve the {actor}: {refused}"},{"name":"provide'
    'r-unmade","situation":"An actor of a provider the implementation makes no client'
    " of, or can make none of: `{actor}` is the actor, `matcher` or `gatherer`, `{pro"
    "vider}` its provider, and `{refused}` definitions/tables/worker/messages.ml's `f"
    'actory` row `not-made` or `unready`.","refusal":"{actor}.engine.provider is {pro'
    'vider}: {refused}"},{"name":"schema-unheld","situation":"An actor whose model\'s '
    "provider says that it does not hold a reply to a schema, or does not say that it"
    " does (LIBRARIAN.md \\u00a7 Boot): `{actor}` is the actor, `matcher` or `gatherer"
    "`, `{model}` its model, and `{refused}` definitions/tables/worker/messages.ml's "
    '`errors` row `no-structured-outputs` or `catalogue-no-structured-outputs`.","ref'
    'usal":"{actor}.engine.model is {model}: {refused}"}],"failures":[{"name":"busy",'
    '"situation":"A request that arrives while as many of its channel wait as definit'
    "ions/tables/librarian/places.ml lets wait: `{channel}` is the channel, and `{wai"
    'ting}` how many wait, in decimal digits.","message":"The librarian is busy: {wai'
    'ting} requests on {channel} already wait to be answered. Ask again later"}],"log'
    'ged":[{"name":"schema-unanswered","level":"warn","situation":"An actor whose mod'
    "el's provider did not say, within `inferenceSchemaTimeoutMs` of definitions/tabl"
    "es/client/timing.ml, whether the model holds a reply to a schema, or failed to ("
    "LIBRARIAN.md \\u00a7 Boot): `{actor}` is the actor, `matcher` or `gatherer`, and "
    '`{model}` its model. `error` says why.","message":"Not known whether a model hol'
    'ds a reply to a schema: the Librarian starts without knowing","fields":{"actor":'
    '"{actor}","model":"{model}"},"carries":["error"]},{"name":"request-malformed","l'
    'evel":"error","situation":"A request whose payload is not its channel\'s (LIBRARI'
    "AN.md \\u00a7 What it answers), answered or not: `{channel}` is the channel, and "
    "`{fault}` the frame's first fault, in the words of definitions/tables/client/fau"
    'lt_words.ml.","message":"A request that is not its channel\'s was not handled","f'
    'ields":{"channel":"{channel}","fault":"{fault}"},"carries":[]},{"name":"signal-m'
    'alformed","level":"error","situation":"A signal it follows (definitions/tables/l'
    "ibrarian/followed.ml) whose payload is not its channel's: `{channel}` is the cha"
    "nnel, and `{fault}` the frame's first fault, in the words of definitions/tables/"
    'client/fault_words.ml.","message":"A signal that is not its channel\'s was passed'
    ' by","fields":{"channel":"{channel}","fault":"{fault}"},"carries":[]},{"name":"v'
    'iew-unread","level":"warn","situation":"A view that only adds to an answer and c'
    "annot be read (LIBRARIAN.md \\u00a7 What a failed read does): `{resourceId}` is t"
    'he resource it is the view of. `error` says why.","message":"A resource\'s view c'
    'ould not be read: the answer is made without it","fields":{"resourceId":"{resour'
    'ceId}"},"carries":["error"]},{"name":"profiles-unread","level":"warn","situation'
    '":"A reply whose principals are to be named, where the profiles of those it ment'
    'ions cannot be read (LIBRARIAN.md \\u00a7 Names). `error` says why.","message":"P'
    'rofiles projection unreadable: this reply names no one","fields":{},"carries":["'
    'error"]},{"name":"preview-unread","level":"warn","situation":"A resource of a le'
    "xical page whose bytes, which are its text, cannot be read or decoded (LIBRARIAN"
    '.md \\u00a7 Text search): `{resourceId}` is the resource. `error` says why.","mes'
    'sage":"A resource\'s text could not be read: it is found without a preview","fiel'
    'ds":{"resourceId":"{resourceId}"},"carries":["error"]},{"name":"reply-unsent","l'
    'evel":"error","situation":"A reply that cannot be sent, once the transport gives'
    " up (LIBRARIAN.md \\u00a7 Order): `{channel}` is the channel of the request. `cor"
    'relationId` is the request\'s, and `error` says why.","message":"A reply could no'
    't be sent","fields":{"channel":"{channel}"},"carries":["correlationId","error"]}'
    ',{"name":"failure-unsent","level":"error","situation":"The failure that tells wh'
    "oever asked of a `reply-unsent`, where it cannot be sent either: `{channel}` is "
    "the channel of the request. `correlationId` is the request's, and `error` says w"
    'hy.","message":"Nor was the failure that says so","fields":{"channel":"{channel}'
    '"},"carries":["correlationId","error"]},{"name":"search-without-vectors","level"'
    ':"warn","situation":"A reference search whose embedding or whose read of the vec'
    'tor index failed (LIBRARIAN.md \\u00a7 Reference search). `error` says why.","mes'
    'sage":"Vector search failed, falling back to structural search","fields":{},"car'
    'ries":["error"]},{"name":"search-without-scores","level":"warn","situation":"A r'
    "eference search whose model gave no scores (LIBRARIAN.md \\u00a7 Reference search"
    '). `error` says why.","message":"Inference semantic scoring failed, using struct'
    'ural scores only","fields":{},"carries":["error"]},{"name":"neighbours-from-view'
    's","level":"info","situation":"A reference search (LIBRARIAN.md \\u00a7 Reference'
    " search) that had neighbours the graph does not hold, or could not read, and the"
    " views do, so that each is described from its view: `{count}` is how many, in de"
    'cimal digits.","message":"[graph lag] neighborhood candidates hydrated from view'
    '","fields":{"count":"{count}"},"carries":[]},{"name":"vector-hits-from-views","l'
    'evel":"info","situation":"A reference search (LIBRARIAN.md \\u00a7 Reference sear'
    "ch) that had resources the vector index answered the graph does not hold, or cou"
    "ld not read, and the views do, so that each is described from its view: `{count}"
    '` is how many, in decimal digits.","message":"[graph lag] semantic candidates hy'
    'drated from view","fields":{"count":"{count}"},"carries":[]},{"name":"text-hits-'
    'from-views","level":"info","situation":"A text search answered by meaning (LIBRA'
    "RIAN.md \\u00a7 Text search) that had resources on its page the graph does not ho"
    "ld, or could not read, and the views do, so that each is described from its view"
    ': `{count}` is how many, in decimal digits.","message":"[graph lag] text search '
    'hits hydrated from view","fields":{"count":"{count}"},"carries":[]},{"name":"tex'
    't-scores","level":"debug","situation":"A text search the vector index answered ('
    "LIBRARIAN.md \\u00a7 Text search): `{chunkHits}` is how many chunks it answered, "
    "`{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloo"
    "r}` how many of those are kept and are not, each in decimal digits. `topScore` a"
    "nd `bottomScore` are the highest and the lowest score of those resources, each n"
    'ull where there are none, and `floor` the semantic floor: three numbers.","messa'
    'ge":"Semantic score distribution of a text search","fields":{"chunkHits":"{chunk'
    'Hits}","resources":"{resources}","aboveFloor":"{aboveFloor}","belowFloor":"{belo'
    'wFloor}"},"carries":["topScore","bottomScore","floor"]},{"name":"text-unanswered'
    '-by-meaning","level":"warn","situation":"A text search whose embedding or whose '
    "read of the vector index failed (LIBRARIAN.md \\u00a7 Text search). `reason` says"
    ' why.","message":"A text search could not be answered by meaning, and is answere'
    'd as finding nothing","fields":{},"carries":["reason"]},{"name":"graph-behind","'
    'level":"warn","situation":"A gather of a resource the views hold, and the graph '
    "did not come to hold within the wait for it (LIBRARIAN.md \\u00a7 The two waits):"
    " `{resourceId}` is the resource, and `{lastSequence}` the sequence number its vi"
    'ew states, in decimal digits.","message":"Gather degraded: the graph did not com'
    'e to hold a resource its view holds","fields":{"resourceId":"{resourceId}","last'
    'Sequence":"{lastSequence}"},"carries":[]},{"name":"index-unsettled","level":"war'
    'n","situation":"A gather of a resource whose bytes the Smelter decided nothing o'
    "f within the settle bound (LIBRARIAN.md \\u00a7 The waits): `{resourceId}` is the"
    ' resource.","message":"Gather degraded: no similar passages, the vector index di'
    'd not settle within the bound","fields":{"resourceId":"{resourceId}"},"carries":'
    '[]},{"name":"citations-sought","level":"debug","situation":"A request for what r'
    "efers to a resource, before anything is read (LIBRARIAN.md \\u00a7 What refers to"
    " a resource): `{resourceId}` is the resource, and `{motivation}` the motivation "
    'the request names, or `all` where it names none.","message":"Looking for annotat'
    'ions referencing resource","fields":{"resourceId":"{resourceId}","motivation":"{'
    'motivation}"},"carries":[]},{"name":"citing-from-view","level":"info","situation'
    '":"A resource a page\'s annotations are on (LIBRARIAN.md \\u00a7 What refers to a '
    "resource) that the graph does not hold, or could not read, and the views do: `{r"
    'esourceId}` is the resource.","message":"A citing resource was read from its vie'
    'w: the graph does not hold it","fields":{"resourceId":"{resourceId}"},"carries":'
    '[]},{"name":"citing-undescribed","level":"warn","situation":"A resource a page\'s'
    " annotations are on that neither the graph nor a view that can be read describes"
    ", so that its entries state no name (LIBRARIAN.md \\u00a7 What refers to a resour"
    "ce): `{resourceId}` is the resource. Where its view could not be read, `view-unr"
    'ead` is logged too.","message":"Referenced resource not found in graph or view",'
    '"fields":{"resourceId":"{resourceId}"},"carries":[]},{"name":"conversations-unti'
    'tled","level":"warn","situation":"What a page\'s conversations are called could n'
    "ot be read from the Archivist, so that their entries state no title (LIBRARIAN.m"
    "d \\u00a7 What refers to a resource): `{resourceId}` is the resource they refer t"
    'o. `error` says why.","message":"Conversation titles unread: a page\'s conversati'
    'ons are answered without","fields":{"resourceId":"{resourceId}"},"carries":["err'
    'or"]}]}'
)
"""protocol/specs/src/librarian/messages.json, read as `LibrarianMessages`."""

LIBRARIAN_PLACES: Final = LibrarianPlaces.model_validate_json(
    '{"$comment":"How much a Librarian takes on at once (LIBRARIAN.md \\u00a7 Order). '
    "Each channel of `requests` has places of its own: `atOnce` of its requests are a"
    "nswered at once, at most, and `waiting` more wait, at most, for one of those to "
    "end. A gather that waits for an earlier gather of the same resource is one of th"
    "e waiting. A request that arrives while as many wait is not taken: it is answere"
    "d at once on its failure channel, with the row `busy` of definitions/tables/libr"
    "arian/messages.ml's `failures`. `requests` is every request a Librarian answers "
    'but the two that ask for limits, which read no store and make no generation.","r'
    'equests":["match:search-requested","match:resources-requested","gather:requested'
    '","gather:resource-requested","gather:summary-requested","gather:referenced-by-r'
    'equested"],"atOnce":8,"waiting":64}'
)
"""protocol/specs/src/librarian/places.json, read as `LibrarianPlaces`."""

SERVICE_ENVIRONMENT_BOOT_REFUSALS: Final = ServiceEnvironmentBootRefusals.model_validate_json(
    '{"$comment":"What a service that reads a configuration document writes when it w'
    "ill not start on that document or on its environment: `line`, once, to stderr, w"
    "ith the refusal in place of `{refusal}`, and then it exits with `exitCode` witho"
    "ut ever serving. `services` is each service that refuses so; each refusal is one"
    " of `refusals`, word for word, with each `{name}` filled as the row's `situation"
    "` says and nothing else varying. `{service}` is the service's name, as `services"
    "` writes it, and `{schema}` its document's schema: `GatewayConfig`, `ArchivistCo"
    "nfig`, `DispatcherConfig` or `SmelterConfig`. A Worker service, a Librarian and "
    "a Weaver refuse in `line` too, and exit with `exitCode`, in the words of their o"
    "wn tables' `boot` (definitions/tables/worker/messages.ml, definitions/tables/lib"
    "rarian/messages.ml, definitions/tables/weaver/messages.ml), a row of which may b"
    "e one of `refusals`, with `{service}` `worker`, `librarian` or `weaver` and `{sc"
    "hema}` `WorkerConfig`, `LibrarianConfig` or `WeaverConfig`. Some refusals of the"
    " Smelter and of the Weaver have no row, and their words are the implementation's"
    ". The refusals are checked in the order they are listed, and the first that fail"
    "s is the one written. A refusal never carries a value of the document or of the "
    'environment: it names members and variables.","services":["gateway","archivist",'
    '"dispatcher","smelter"],"line":"[fatal] {refusal}","exitCode":1,"refusals":[{"na'
    'me":"unnamed","situation":"Started without `--config <path>` or `--config=<path>'
    '` naming a path.","refusal":"The {service}\'s configuration document is not named'
    ': start it with --config <path>"},{"name":"unreadable","situation":"The path nam'
    "es no file the service can read: `{path}` is the path as it was given, and `{rea"
    'son}` the system\'s reason, which varies.","refusal":"Cannot read the {service}\'s'
    " configuration document at {path} ({reason}). The launcher writes it; a {service"
    '} started another way is given one ({schema} in protocol/specs/)."},{"name":"not'
    '-json","situation":"The file is not JSON: `{path}` is the path as it was given, '
    'and `{reason}` the parser\'s reason, which varies.","refusal":"{path} is not JSON'
    ': {reason}"},{"name":"invalid","situation":"The document is not its schema\'s: `{'
    "path}` is the path as it was given, and `{fault}` the document's first fault, na"
    "med as a payload's is (TRANSPORT-CONTRACT.md \\u00a7 Identity), in the words defi"
    "nitions/tables/client/fault_words.ml says one in. A Gateway's `signal` of `nats`"
    ' with no `servers`, which its schema does not refuse, `lacks` `signal.servers`."'
    ',"refusal":"{path} is not a {service} configuration document ({schema}): {fault}'
    '"},{"name":"no-service-account","situation":"`XYNOLOG_OIDC_CLIENT_ID` or `XYNOLO'
    "G_OIDC_CLIENT_SECRET` is unset or empty: `{missing}` is each that is, in that or"
    'der, joined by ` and `.","refusal":"{missing} not set \\u2014 this {service} has '
    "no service account to sign in with.\\nThe launcher passes both for each service i"
    "t starts; a {service} started another way needs the client its realm registers f"
    'or it (XYNOLOG_OIDC_CLIENT_ID=xynolog-{service})."},{"name":"unset","situation":'
    '"A member of the document names an environment variable that is unset or empty: '
    '`{field}` is the member\'s JSON pointer, and `{name}` the variable.","refusal":"{'
    'field} names the environment variable {name}, which is not set"}]}'
)
"""protocol/specs/src/service-environment/boot-refusals.json, read as
`ServiceEnvironmentBootRefusals`.
"""

SERVICE_ENVIRONMENT_VARIABLES: Final = ServiceEnvironmentVariables.model_validate_json(
    '{"$comment":"Every environment variable a Xynolog service reads, beside its conf'
    "iguration document (GatewayConfig, DispatcherConfig, ArchivistConfig, LibrarianC"
    "onfig, WeaverConfig, SmelterConfig, WorkerConfig) and the variables that documen"
    "t names (the gateway's signal.userEnv and signal.passwordEnv, the dispatcher's q"
    "ueue.userEnv and queue.passwordEnv, the Librarian's, the Weaver's and the Smelte"
    "r's secrets for their stores and providers, and the keys a worker's engines name"
    " by apiKeyEnv). A service, in any language, reads the rows that list it and no v"
    "ariable the table does not list for it \\u2014 beyond the standard OTEL_* variabl"
    "es an OpenTelemetry SDK reads on its own, and the options variable of the alloca"
    "tor it links (jemalloc's _RJEM_MALLOC_CONF, which it reads before any of its cod"
    "e runs), which the table neither promises nor refuses. `services` names the serv"
    "ices that read each. `readBy` says what reads it: `service`, the service's own c"
    "ode, Xynolog's SDK and libraries among it \\u2014 which, for a service written in"
    " Rust, the images repository's `scripts/check-service-environment.mjs`, which it"
    "s CI runs, scans in both directions, over its crate and every workspace and SDK "
    "crate it links: a read not listed for that service fails it, and so does a row n"
    "othing in it reads; `opentelemetry`, the OpenTelemetry SDK. `sdk` says whether e"
    "very Xynolog SDK reads it, in every process it runs in, a service's or any other"
    ": an SDK, in any language, reads the rows that say so and no other variable of t"
    "he table's, so a census can hold each SDK's reader to them. `providedBy` says wh"
    "at sets each where the launcher runs the service: `launcher`, `image` (the image"
    " or its supervisor sets it; checked there), or `operator` (nothing sets it; an o"
    "perator may). A service's conformance suite sets only the rows that list it, and"
    " exercises each by name; one gateway case also sets a variable a runtime would r"
    'ead for itself (TOKIO_WORKER_THREADS), to show that it changes nothing.","variab'
    'les":[{"name":"JWT_SECRET","services":["gateway"],"readBy":"service","sdk":false'
    ',"providedBy":"launcher","required":true,"effect":"The gateway\'s signing key rin'
    "g: comma-separated keys of at least 32 characters, whitespace around each ignore"
    "d. Media tokens are signed with the first key, and a media token signed with any"
    " key is accepted. Unset, or with a key shorter than 32 characters, the gateway r"
    'efuses to start."},{"name":"XYNOLOG_OIDC_CLIENT_ID","services":["gateway","dispa'
    'tcher","archivist","librarian","weaver","smelter"],"readBy":"service","sdk":fals'
    'e,"providedBy":"launcher","required":true,"effect":"The client id of the service'
    "'s own account at the issuer, whose token the service signs in with: the gateway"
    "'s reaches the Archivist, and every other service's is its bearer at the bus. Un"
    'set, the service refuses to start."},{"name":"XYNOLOG_OIDC_CLIENT_SECRET","servi'
    'ces":["gateway","dispatcher","archivist","librarian","weaver","smelter"],"readBy'
    '":"service","sdk":false,"providedBy":"launcher","required":true,"effect":"That a'
    "ccount's secret. Unset, the service refuses to start, and its output never carri"
    'es the value."},{"name":"XYNOLOG_OIDC_CLIENT_KEY","services":["worker"],"readBy"'
    ':"service","sdk":false,"providedBy":"launcher","required":true,"effect":"The wor'
    "ker's key: an RSA private key, PEM and unencrypted, whose public half each knowl"
    "edge base's issuer holds on the client the worker's document names there. Each s"
    "ign-in carries an assertion signed with it (private_key_jwt), and no secret. Uns"
    "et or empty, a key it cannot read, or one that is not RSA, the worker refuses to"
    ' start (WORKER-SERVICE.md B3)."},{"name":"OTEL_EXPORTER_OTLP_ENDPOINT","services'
    '":["gateway","dispatcher","archivist","librarian","weaver","smelter","worker"],"'
    'readBy":"service","sdk":false,"providedBy":"launcher","required":false,"effect":'
    '"The OTLP/HTTP collector spans and metrics are exported to. Unset, with OTEL_CON'
    'SOLE_EXPORTER not `true`, nothing is exported."},{"name":"OTEL_SERVICE_NAME","se'
    'rvices":["gateway","dispatcher","archivist","librarian","weaver","smelter","work'
    'er"],"readBy":"service","sdk":false,"providedBy":"operator","required":false,"ef'
    'fect":"The `service.name` exported spans and metrics carry; `xynolog-` and the s'
    'ervice\'s name, such as `xynolog-gateway`, when unset."},{"name":"OTEL_SDK_DISABL'
    'ED","services":["gateway","dispatcher","archivist","librarian","weaver","smelter'
    '","worker"],"readBy":"service","sdk":false,"providedBy":"operator","required":fa'
    'lse,"effect":"`true` exports nothing, whatever else is set."},{"name":"OTEL_CONS'
    'OLE_EXPORTER","services":["gateway","dispatcher","archivist","librarian","weaver'
    '","smelter","worker"],"readBy":"service","sdk":false,"providedBy":"operator","re'
    'quired":false,"effect":"`true`, with no OTEL_EXPORTER_OTLP_ENDPOINT, writes span'
    's and metrics to the service\'s output instead of exporting them."},{"name":"OTEL'
    '_METRICS_EXPORTER","services":["gateway","dispatcher","archivist","librarian","w'
    'eaver","smelter","worker"],"readBy":"service","sdk":false,"providedBy":"operator'
    '","required":false,"effect":"`console` writes metrics to the service\'s output, w'
    'hile spans still go to OTEL_EXPORTER_OTLP_ENDPOINT."},{"name":"OTEL_METRIC_EXPOR'
    'T_INTERVAL","services":["gateway","dispatcher","archivist","librarian","weaver",'
    '"smelter","worker"],"readBy":"service","sdk":false,"providedBy":"operator","requ'
    'ired":false,"effect":"Milliseconds between metric exports; 30000 when unset or n'
    'ot a positive integer."},{"name":"OTEL_BSP_SCHEDULE_DELAY","services":["gateway"'
    ',"dispatcher","archivist","librarian","weaver","smelter","worker"],"readBy":"ope'
    'ntelemetry","sdk":false,"providedBy":"operator","required":false,"effect":"Milli'
    'seconds a finished span waits to be exported in a batch; 5000 when unset."},{"na'
    'me":"XYNOLOG_BUS_LOG","services":["gateway","dispatcher","archivist","librarian"'
    ',"weaver","smelter","worker"],"readBy":"service","sdk":true,"providedBy":"operat'
    'or","required":false,"effect":"Any non-empty value writes one `[bus <op>] <chann'
    "el> \\u2026` line to the process's stderr for each frame it sends, accepts, recei"
    "ves or delivers, and each content read: a service's, and any other process an SD"
    "K runs in, a client's or a script's (contract/EVENT-BUS.md \\u00a7 Wire format: t"
    'he bus log)."},{"name":"SUPERVISE_EVENTS","services":["gateway","dispatcher","ar'
    'chivist","librarian","weaver","smelter","worker"],"readBy":"service","sdk":false'
    ',"providedBy":"image","required":false,"effect":"The supervisor\'s events log, on'
    "e `starting <SUPERVISE_NAME>` line per life of the process. With SUPERVISE_NAME,"
    " the service reports `xynolog.process.restarts` from it: its lives, less one. Wi"
    'thout either, the metric does not exist."},{"name":"SUPERVISE_NAME","services":['
    '"gateway","dispatcher","archivist","librarian","weaver","smelter","worker"],"rea'
    'dBy":"service","sdk":false,"providedBy":"image","required":false,"effect":"The n'
    'ame the supervisor records each life under, in SUPERVISE_EVENTS."},{"name":"PATH'
    '","services":["worker"],"readBy":"service","sdk":false,"providedBy":"image","req'
    'uired":false,"effect":"Where a worker whose document has an entry that reads fil'
    "es finds `tesseract`, the first of that name (contract/WORKER-SERVICE.md W5). Wi"
    "thout one there it refuses to start. It finds no other program by it, and hands "
    'it to none."}]}'
)
"""protocol/specs/src/service-environment/variables.json, read as `ServiceEnvironmentVariables`."""

SERVICE_TELEMETRY_LOG_LINES: Final = ServiceTelemetryLogLines.model_validate_json(
    '{"$comment":"The lines a service writes to its log, and the supervisor\'s line it'
    " reads. THE LOGGER of a service whose document names a LogFormat writes one line"
    " to stdout for each thing it logs at or above its LogLevel. A `json` line is one"
    " JSON object: its `first` members, the level's name in lower case and the messag"
    "e; then the fields the line was logged with; then `requestId`, the request's id "
    "(definitions/tables/gateway/response_headers.ml's `requestId`), on a line logged"
    " while a request was answered; then the active trace's id and span's id in lower"
    "-case hex, 32 and 16 digits, on a line logged inside one; and `last`, the moment"
    " in UTC as RFC 3339 with milliseconds. A `simple` line is `simple`, with `{times"
    "tamp}` the moment in UTC as `YYYY-MM-DD hh:mm:ss`, `{LEVEL}` the level's name in"
    " upper case and `{message}` the message, and then, when the line has any fields,"
    " a space and the JSON object of them, `requestId` and the trace's among them. TH"
    "E BUS LOG (EVENT-BUS.md \\u00a7 Wire format: the bus log), switched on by XYNOLOG"
    "_BUS_LOG, writes to stderr one line for each frame its process sends or receives"
    ": `line`, with `{op}` one of `ops` and `{channel}` the frame's channel, or `cont"
    "ent` for an upload or a read of bytes; then each of `parts` there is one of, wit"
    "h the first `characters` of it; then a space and the payload, as definitions/tab"
    "les/bus/log_cases.ml says it is shown. A line's trace is the one its frame or re"
    "quest travels in: for what is sent (an emit, an upload, a read), the trace the t"
    "raceparent it is sent with names; for a frame received, the trace it is delivere"
    "d in (EVENT-BUS.md \\u00a7 Trace context on a relayed frame). A line of what trav"
    "els in no trace has no trace part. A frame received on a connection a handoff re"
    "tired, which is read for lingerMs after the new one opens (contract/TRANSPORT-HT"
    "TP.md \\u00a7 Abort discipline), is written once as any received frame is, and th"
    "en once more as `LINGER`: `line`, with `{channel}` the frame's channel, then a s"
    "pace and `lingerNote`, and nothing else. THE SUPERVISOR writes `line` each time "
    "it starts the service, with `{time}` the moment in UTC as `YYYY-MM-DDThh:mm:ssZ`"
    ", `{name}` SUPERVISE_NAME and `{count}` the rapid failures so far, to the file S"
    "UPERVISE_EVENTS names; a service counts each line of that file that holds `count"
    'ed` as one of its lives.","logger":{"services":["archivist","dispatcher","gatewa'
    'y"],"json":{"first":["level","message"],"requestId":"requestId","trace":["trace_'
    'id","span_id"],"last":"timestamp"},"simple":"{timestamp} [{LEVEL}] {message}"},"'
    'bus":{"line":"[bus {op}] {channel}","parts":[{"part":"the frame\'s scope","text":'
    '" scope={scope}"},{"part":"the frame\'s correlationId","text":" cid={correlationI'
    'd}","characters":8},{"part":"the trace the frame or request travels in","text":"'
    ' trace={traceId}","characters":8}],"ops":["EMIT","RECV","SSE","PUT","GET","LINGE'
    'R"],"lingerNote":"delivered on superseded connection"},"supervisor":{"line":"[su'
    'pervise {time}] starting {name} (rapid failures so far: {count})","counted":"sta'
    'rting {name}"}}'
)
"""protocol/specs/src/service-telemetry/log-lines.json, read as `ServiceTelemetryLogLines`."""

SERVICE_TELEMETRY_MESSAGES: Final = ServiceTelemetryMessages.model_validate_json(
    '{"$comment":"The messages more than one service logs that a reader of its output'
    " relies on, word for word: each service's own messages.ml in definitions/tables/"
    " holds the messages it alone logs, and definitions/tables/worker/messages.ml hol"
    "ds what the inference drivers and a limits answer log, which a Worker service an"
    "d a Librarian both log. `services` is each service that logs every row of `logge"
    "d`. `logged` is each such message, at its `level`, with the facts named in `fiel"
    "ds`, each of the form given, and the facts named in `carries` beside them. A fie"
    "ld's `{name}` is filled as the row's `situation` says, and nothing else in it va"
    'ries.","services":["librarian","smelter","weaver","worker"],"logged":[{"name":"c'
    'onfirmed","level":"info","situation":"A knowledge base that answered `browse:kb-'
    "requested` with the domain the service's document names for it, which the servic"
    "e then serves (LIBRARIAN.md \\u00a7 Boot, SMELTER.md \\u00a7 Boot, WEAVER.md \\u00a"
    "7 Boot, WORKER-SERVICE.md R1): `{domain}` is that domain, and `{did}` the DID th"
    'e knowledge base names the service\'s agent by.","message":"Knowledge base confir'
    'med","fields":{"domain":"{domain}","did":"{did}"},"carries":[]}]}'
)
"""protocol/specs/src/service-telemetry/messages.json, read as `ServiceTelemetryMessages`."""

SERVICE_TELEMETRY_TELEMETRY: Final = ServiceTelemetryTelemetry.model_validate_json(
    '{"$comment":"The telemetry each Xynolog service exports over OTLP, in any langua'
    "ge: every span and metric, the services that export it, its kind, and the attrib"
    "utes it carries. A service exports the rows that list it and no others. Each ser"
    "vice's conformance suite holds it to this table from outside, in both directions"
    ": every span and metric its observability cases receive must be a row listing th"
    "e service, of the listed kind, carrying only listed attribute keys (and, where a"
    " row lists values, only those values); and every row listing it whose `when` is "
    "`export` or `traffic` must arrive, with every attribute not marked `only`. `when"
    "`: `export` \\u2014 whenever export is on; `traffic` \\u2014 once the service's ob"
    "servability cases' traffic has run; `supervised` \\u2014 only under the superviso"
    "r (SUPERVISE_EVENTS and SUPERVISE_NAME set), checked by the environment cases; `"
    "fatal` \\u2014 only on a fatal error, which no case causes. `planes`, where given"
    ", names the only signal planes a gateway row arrives on. `sdk` names the service"
    "s that reach the bus through an SDK, and for each the SDK transports it uses, or"
    ", of a transport it uses part of, the rows it exports, by name: such a service a"
    "lso exports the rows definitions/tables/sdk_telemetry/telemetry.ml lists for tho"
    "se transports, and those rows, and its suite holds it to both tables as one. In "
    "a span name, `{channel}` is the bus channel. `{jobType}` is the job's type. Span"
    " kinds are OTLP's; a metric's `instrument` is `counter` (a monotonic sum), `up-d"
    "own counter` (a non-monotonic sum), `gauge` or `histogram`. `resource` lists the"
    " attributes of the resource every span and metric of a service is exported under"
    ", and the services that carry each: a service's resource carries exactly the key"
    's listed for it.","sdk":{"dispatcher":["bus"],"archivist":["bus"],"worker":["bus'
    '","content.put","content.get"],"weaver":["bus"],"smelter":["bus"],"librarian":["'
    'bus","content.get"]},"resource":[{"key":"service.name","services":["archivist","'
    'dispatcher","gateway","librarian","smelter","weaver","worker"],"meaning":"The se'
    "rvice's name: what `OTEL_SERVICE_NAME` says, or, when it is unset, `default` wit"
    'h `{service}` the service\'s name.","default":"xynolog-{service}"},{"key":"servic'
    'e.version","services":["archivist","dispatcher","gateway","librarian","smelter",'
    '"weaver","worker"],"meaning":"The version of Xynolog the service was built as."}'
    ',{"key":"xynolog.kb","services":["gateway","dispatcher","archivist","librarian",'
    '"smelter","weaver"],"meaning":"The DID of the knowledge base the service serves:'
    " `kb_did` of its document's `kb.domain`, or, for the Archivist, which reads what"
    " the knowledge base says of itself from its tree, of the `site.domain` its commi"
    "tted `.xynolog/config.yaml` names. A service that serves several knowledge bases"
    " names none in its resource, and carries `xynolog.kb` instead on each span and d"
    "ata point of its own rows that list it: the DID of the knowledge base whose job "
    'the work was."}],"spans":[{"name":"bus.dispatch:{channel}","services":["gateway"'
    '],"kind":"server","when":"traffic","meaning":"An emit the gateway accepted, in t'
    'he caller\'s trace when the request carried one.","attributes":[{"key":"bus.chann'
    'el"}]},{"name":"sse.deliver:{channel}","services":["gateway"],"kind":"producer",'
    '"when":"traffic","meaning":"A correlated reply written to the stream of the clie'
    'nt whose request it answers.","attributes":[{"key":"bus.channel"},{"key":"bus.ci'
    'd"},{"key":"bus.scope","only":"on a reply in a resource scope"}]},{"name":"conte'
    'nt.get.server","services":["gateway"],"kind":"server","when":"traffic","meaning"'
    ':"A read of a resource\'s bytes.","attributes":[{"key":"resource.id"}]},{"name":"'
    'content.put.server","services":["gateway"],"kind":"server","when":"traffic","mea'
    'ning":"An upload.","attributes":[]},{"name":"archivist.resources.record","servic'
    'es":["gateway"],"kind":"client","when":"traffic","meaning":"An upload forwarded '
    'to the Archivist.","attributes":[{"key":"peer.service","values":["archivist"]}]}'
    ',{"name":"archivist.resources.describe","services":["gateway"],"kind":"client","'
    'when":"traffic","meaning":"A JSON-LD description asked of the Archivist.","attri'
    'butes":[{"key":"peer.service","values":["archivist"]}]},{"name":"archivist.resou'
    'rces.annotations","services":["gateway"],"kind":"client","when":"traffic","meani'
    'ng":"A resource\'s annotations asked of the Archivist.","attributes":[{"key":"pee'
    'r.service","values":["archivist"]}]},{"name":"archivist.conversations.get","serv'
    'ices":["gateway"],"kind":"client","when":"traffic","meaning":"A conversation, or'
    ' a run of one, asked of the Archivist.","attributes":[{"key":"peer.service","val'
    'ues":["archivist"]}]},{"name":"archivist.content.get","services":["gateway"],"ki'
    'nd":"client","when":"traffic","meaning":"Bytes read from the Archivist.","attrib'
    'utes":[{"key":"peer.service","values":["archivist"]}]},{"name":"archivist.events'
    '.replay","services":["gateway"],"kind":"client","when":"traffic","meaning":"A sc'
    'ope\'s persisted events read from the Archivist for a replay.","attributes":[{"ke'
    'y":"peer.service","values":["archivist"]}]},{"name":"job:{jobType}","services":['
    '"worker"],"kind":"consumer","when":"traffic","meaning":"A job a worker held, fro'
    'm the claim that handed it over to its conclusion.","attributes":[{"key":"job.ty'
    'pe","values":["mark","yield"]},{"key":"job.motivation","only":"on a mark job","v'
    'alues":["highlighting","commenting","assessing","linking","tagging"]},{"key":"jo'
    'b.yields","only":"on a yield job","values":["resource","anchored-text"]},{"key":'
    '"job.id"},{"key":"resource.id"},{"key":"xynolog.kb"}]},{"name":"detection:prepar'
    'e","services":["worker"],"kind":"internal","when":"traffic","meaning":"A mark jo'
    "b's reading of its resource: the description's media type, and the text read by "
    'it.","attributes":[{"key":"resource.id"},{"key":"media.type"},{"key":"xynolog.kb'
    '"}]},{"name":"inference:structured","services":["worker"],"kind":"internal","whe'
    'n":"traffic","meaning":"One generation a worker asked of its provider for an arr'
    'ay of objects, from the request to its answer or its time bound.","attributes":['
    '{"key":"inference.provider","values":["anthropic","google","llamacpp","ollama","'
    'openai","together","vllm"]},{"key":"inference.model"},{"key":"inference.max_toke'
    'ns"},{"key":"xynolog.kb"}]},{"name":"inference:text","services":["worker"],"kind'
    '":"internal","when":"traffic","meaning":"One generation a worker asked of its pr'
    'ovider for text, from the request to its answer or its time bound.","attributes"'
    ':[{"key":"inference.provider","values":["anthropic","google","llamacpp","ollama"'
    ',"openai","together","vllm"]},{"key":"inference.model"},{"key":"inference.max_to'
    'kens"},{"key":"xynolog.kb"}]}],"metrics":[{"name":"xynolog.bus.emit","services":'
    '["gateway"],"instrument":"counter","when":"traffic","meaning":"Emits the gateway'
    ' accepted.","attributes":[{"key":"bus.channel"},{"key":"bus.scope","only":"on an'
    ' emit in a resource scope"}]},{"name":"xynolog.bus.reply.suppressed","services":'
    '["gateway"],"instrument":"counter","when":"traffic","meaning":"Correlated replie'
    's withheld from a subscriber that did not ask for them.","attributes":[{"key":"b'
    'us.channel"}]},{"name":"xynolog.bus.resume_gap","services":["gateway"],"instrume'
    'nt":"counter","when":"traffic","meaning":"Resumes answered with a gap, by the ga'
    'p\'s reason.","attributes":[{"key":"bus.resume_gap.reason"}]},{"name":"xynolog.bu'
    's.unanswerable","services":["gateway"],"instrument":"counter","when":"traffic","'
    'planes":["in-process"],"meaning":"Requests no participant could answer; only a p'
    'lane that can count subscribers counts them.","attributes":[{"key":"bus.channel"'
    '}]},{"name":"xynolog.sse.subscribers","services":["gateway"],"instrument":"up-do'
    'wn counter","when":"traffic","meaning":"Open bus streams.","attributes":[]},{"na'
    'me":"xynolog.gateway.refused","services":["gateway"],"instrument":"counter","whe'
    'n":"traffic","meaning":"Requests a limit refused \\u2014 a principal\'s streams or'
    " emit bucket, a client's unanswered requests, the process's queued bytes, the re"
    "quests a holder has had refused \\u2014 and connections closed at its connection "
    'cap.","attributes":[{"key":"refused.reason","values":["streams","emit-rate","una'
    'nswered-requests","capacity","refusal-rate","connections"]}]},{"name":"xynolog.g'
    'ateway.unauthenticated","services":["gateway"],"instrument":"counter","when":"tr'
    'affic","meaning":"Requests answered 401, by why: no bearer token, a bearer token'
    ' refused, a media token refused.","attributes":[{"key":"unauthenticated.reason",'
    '"values":["missing_token","invalid_token","invalid_media_token"]}]},{"name":"xyn'
    'olog.bus.correlation.size","services":["gateway"],"instrument":"gauge","when":"e'
    'xport","meaning":"Outstanding request claims, and the cap on them.","attributes"'
    ':[{"key":"correlation.kind","values":["claims","claims_max"]}]},{"name":"xynolog'
    '.process.start_time","services":["gateway","dispatcher","archivist","worker","we'
    'aver","smelter","librarian"],"instrument":"gauge","unit":"s","when":"export","me'
    'aning":"When the process started.","attributes":[]},{"name":"xynolog.runtime.eve'
    'nt_loop.lag","services":["gateway","dispatcher","archivist","worker","weaver","s'
    'melter","librarian"],"instrument":"gauge","unit":"ms","when":"export","meaning":'
    '"Time the process could not serve anything, over the last export interval.","att'
    'ributes":[{"key":"lag.stat","values":["mean","p99","max"]}]},{"name":"xynolog.ru'
    'ntime.heap","services":["gateway","dispatcher","archivist","worker","weaver","sm'
    'elter","librarian"],"instrument":"gauge","unit":"By","when":"export","meaning":"'
    'Memory in use, allocated, allowed, and resident.","attributes":[{"key":"heap.sta'
    't","values":["used","total","limit","rss"]}]},{"name":"xynolog.process.restarts"'
    ',"services":["gateway","dispatcher","archivist","worker","weaver","smelter","lib'
    'rarian"],"instrument":"gauge","when":"supervised","meaning":"Lives the superviso'
    'r recorded, less one.","attributes":[]},{"name":"xynolog.process.abnormal_exit",'
    '"services":["gateway","dispatcher","archivist","worker","weaver","smelter","libr'
    'arian"],"instrument":"counter","when":"fatal","meaning":"A fatal error, just bef'
    'ore the process exits.","attributes":[{"key":"reason","values":["uncaughtExcepti'
    'on","unhandledRejection"]}]},{"name":"xynolog.job.queue.size","services":["dispa'
    'tcher"],"instrument":"gauge","when":"export","meaning":"The jobs in the queue, b'
    'y status.","attributes":[{"key":"job.status","values":["pending","running","comp'
    'lete","failed","cancelled"]}]},{"name":"xynolog.steward.resources","services":["'
    'dispatcher"],"instrument":"gauge","when":"export","meaning":"The resources that '
    "lack what a rule says must hold, by what the Steward last found of each. `waits`"
    ": a job that makes it so is open. `later`: it is asked for again, by the rule's "
    "`retry` or once the rule goes on. `gives-up`: it is not asked for again, which i"
    "s the number to watch. `unread`: what the rule wants to know of it could not be "
    'read, and is read again at each tick.","attributes":[{"key":"job.rule"},{"key":"'
    'job.rule.outcome","values":["waits","later","gives-up","unread"]}]},{"name":"xyn'
    'olog.vector.index.size","services":["smelter"],"instrument":"gauge","when":"expo'
    'rt","meaning":"Points the vector index holds, of resources and of annotations to'
    'gether.","attributes":[]},{"name":"xynolog.archivist.fact_pump.depth","services"'
    ':["archivist"],"instrument":"gauge","when":"export","meaning":"Events appended t'
    "o the record and not yet published on the bus. Zero at rest; a rising floor mean"
    's publishing is behind its transport.","attributes":[]},{"name":"xynolog.git.dur'
    'ation","services":["archivist"],"instrument":"histogram","unit":"ms","when":"tra'
    'ffic","meaning":"How long each git command the staging driver ran took, the fail'
    'ing ones too.","attributes":[{"key":"git.command","values":["add","rev-parse"]}]'
    '},{"name":"xynolog.git.staging.failures","services":["archivist"],"instrument":"'
    'counter","when":"traffic","meaning":"Staging degradations: changes recorded and '
    'not staged, by why.","attributes":[{"key":"reason","values":["index-lock","other'
    '"]}]},{"name":"xynolog.job.outcome","services":["worker"],"instrument":"counter"'
    ',"when":"traffic","meaning":"The jobs a worker concluded, by how.","attributes":'
    '[{"key":"job.type","values":["mark","yield"]},{"key":"job.motivation","only":"on'
    ' a mark job","values":["highlighting","commenting","assessing","linking","taggin'
    'g"]},{"key":"job.yields","only":"on a yield job","values":["resource","anchored-'
    'text"]},{"key":"job.outcome","values":["completed","failed","cancelled"]},{"key"'
    ':"xynolog.kb"}]},{"name":"xynolog.job.duration","services":["worker"],"instrumen'
    't":"histogram","unit":"ms","when":"traffic","meaning":"How long a worker held a '
    'job.","attributes":[{"key":"job.type","values":["mark","yield"]},{"key":"job.mot'
    'ivation","only":"on a mark job","values":["highlighting","commenting","assessing'
    '","linking","tagging"]},{"key":"job.yields","only":"on a yield job","values":["r'
    'esource","anchored-text"]},{"key":"job.outcome","values":["completed","failed","'
    'cancelled"]},{"key":"xynolog.kb"}]},{"name":"xynolog.inference.calls","services"'
    ':["worker","librarian"],"instrument":"counter","when":"traffic","meaning":"The g'
    'enerations a service asked of its providers, by how each ended.","attributes":[{'
    '"key":"inference.provider","values":["anthropic","google","llamacpp","ollama","o'
    'penai","together","vllm"]},{"key":"inference.model"},{"key":"inference.outcome",'
    '"values":["success","error"]}]},{"name":"xynolog.inference.duration","services":'
    '["worker","librarian"],"instrument":"histogram","unit":"ms","when":"traffic","me'
    'aning":"How long each generation took, the failing ones too.","attributes":[{"ke'
    'y":"inference.provider","values":["anthropic","google","llamacpp","ollama","open'
    'ai","together","vllm"]},{"key":"inference.model"},{"key":"inference.outcome","va'
    'lues":["success","error"]}]},{"name":"xynolog.inference.tokens","services":["wor'
    'ker","librarian"],"instrument":"counter","when":"traffic","meaning":"The tokens '
    "a provider reported for a generation, read and written. A generation whose provi"
    'der reports none adds nothing.","attributes":[{"key":"inference.provider","value'
    's":["anthropic","google","llamacpp","ollama","openai","together","vllm"]},{"key"'
    ':"inference.model"},{"key":"inference.direction","values":["input","output"]}]},'
    '{"name":"xynolog.detection.calls","services":["worker"],"instrument":"counter","'
    'when":"traffic","meaning":"The generations a mark job made, by what asked, how e'
    "ach ended, how many times its piece had been halved, and whether it was the seco"
    'nd asking of a piece too small to halve.","attributes":[{"key":"detection.label"'
    ',"values":["highlight","comment","assessment","tag","reference"]},{"key":"detect'
    'ion.outcome","values":["success","truncated","timeout","collapsed","error"]},{"k'
    'ey":"detection.depth"},{"key":"detection.reroll","values":[true,false]},{"key":"'
    'xynolog.kb"}]},{"name":"xynolog.detection.call.duration","services":["worker"],"'
    'instrument":"histogram","unit":"ms","when":"traffic","meaning":"How long each of'
    ' those generations took, the failing ones too.","attributes":[{"key":"detection.'
    'label","values":["highlight","comment","assessment","tag","reference"]},{"key":"'
    'detection.outcome","values":["success","truncated","timeout","collapsed","error"'
    ']},{"key":"detection.depth"},{"key":"detection.reroll","values":[true,false]},{"'
    'key":"xynolog.kb"}]},{"name":"xynolog.detection.call.items","services":["worker"'
    '],"instrument":"histogram","when":"traffic","meaning":"The proposals each of tho'
    'se generations returned; none, for one that failed.","attributes":[{"key":"detec'
    'tion.label","values":["highlight","comment","assessment","tag","reference"]},{"k'
    'ey":"detection.outcome","values":["success","truncated","timeout","collapsed","e'
    'rror"]},{"key":"detection.depth"},{"key":"detection.reroll","values":[true,false'
    ']},{"key":"xynolog.kb"}]},{"name":"xynolog.detection.call.tokens","services":["w'
    'orker"],"instrument":"histogram","when":"traffic","meaning":"The tokens a provid'
    "er reported for each of those generations, read and written. A generation whose "
    'provider reports none adds nothing.","attributes":[{"key":"detection.label","val'
    'ues":["highlight","comment","assessment","tag","reference"]},{"key":"detection.o'
    'utcome","values":["success","truncated","timeout","collapsed","error"]},{"key":"'
    'detection.depth"},{"key":"detection.reroll","values":[true,false]},{"key":"detec'
    'tion.direction","values":["input","output"]},{"key":"xynolog.kb"}]},{"name":"xyn'
    'olog.detection.anchors","services":["worker"],"instrument":"counter","when":"tra'
    'ffic","meaning":"The spans a mark job anchored in its text, by how each was foun'
    'd.","attributes":[{"key":"detection.label","values":["highlight","comment","asse'
    'ssment","tag","reference"]},{"key":"anchor.method","values":["unique-match","con'
    'text-recovered","first-of-many","fuzzy-match"]},{"key":"xynolog.kb"}]},{"name":"'
    'xynolog.gather.degraded","services":["librarian"],"instrument":"counter","when":'
    '"traffic","meaning":"Gathers that went without something, by what each went with'
    "out: the graph, which did not come to hold the resource; the vector index, which"
    " failed or did not settle in time; or what a model failed to give, which is the "
    "summary and suggestions of a resource, the summary of the resource an annotation"
    ' links to, or the relationship sentence.","attributes":[{"key":"projection","val'
    'ues":["graph","vectors","suggestions","summary","relationship"]}]},{"name":"xyno'
    'log.search.degraded","services":["librarian"],"instrument":"counter","when":"tra'
    'ffic","meaning":"Searches answered without something, by what each went without:'
    " what the vector index holds, where the embedding or the index failed; or the sc"
    'ores a model gives the candidates of a reference, where the model failed.","attr'
    'ibutes":[{"key":"source","values":["vectors","scores"]}]}]}'
)
"""protocol/specs/src/service-telemetry/telemetry.json, read as `ServiceTelemetryTelemetry`."""

SMELTER_APPLIED: Final = SmelterApplied.model_validate_json(
    '{"$comment":"The events of the record a Smelter applies (SMELTER.md \\u00a7 What '
    "it follows, \\u00a7 What each event does). Applying an event is doing what SMELTE"
    "R.md \\u00a7 What each event does says of it, as the Smelter takes its resource's"
    " log in order. `follows` is the logs it follows, by what they are of, and `event"
    "s` each event it applies, a recorded event of definitions/tables/bus/registry.ml"
    " (a `storedEvent` channel) in a log of a kind it follows. Every other event of a"
    " log it follows is taken as nothing: it changes nothing, is not counted among th"
    'e events processed, and its cursor passes it.","follows":["resource"],"events":['
    '"yield:created","yield:cloned","yield:updated","yield:representation-added","mar'
    'k:archived","mark:unarchived","mark:added","mark:body-updated","mark:removed","m'
    'ark:entity-tag-added","mark:entity-tag-removed"]}'
)
"""protocol/specs/src/smelter/applied.json, read as `SmelterApplied`."""

SMELTER_MESSAGES: Final = SmelterMessages.model_validate_json(
    '{"$comment":"The words of the messages the Smelter logs that a reader of its out'
    "put relies on (SMELTER.md), word for word. A text's `{name}` is filled as the ro"
    "w's `situation` says, and nothing else in it varies. `logged` is each message th"
    "e Smelter logs, at its `level`, with the facts named in `fields`, each of the fo"
    'rm given, and the facts named in `carries` beside them.","logged":[{"name":"not-'
    'indexed","level":"warn","situation":"A resource the Smelter decided not to index'
    " (SMELTER.md \\u00a7 What it decides): `{resourceId}` is the resource, `{reason}`"
    " the `reason` its `smelt:settled` carries, `{mediaType}` the media type its byte"
    's were read as, and `{checksum}` the checksum of those bytes.","message":"Smelte'
    'r did not index resource","fields":{"resourceId":"{resourceId}","reason":"{reaso'
    'n}","contentType":"{mediaType}","contentChecksum":"{checksum}"},"carries":[]},{"'
    'name":"content-unread","level":"warn","situation":"A resource whose bytes the Sm'
    "elter could not read (SMELTER.md \\u00a7 What it decides): `{resourceId}` is the "
    'resource. `error` says why.","message":"Smelter could not read resource content"'
    ',"fields":{"resourceId":"{resourceId}"},"carries":["error"]},{"name":"event-fail'
    'ed","level":"error","situation":"An event the Smelter could not apply because it'
    "s embedding provider failed a request (SMELTER.md \\u00a7 The embedding provider)"
    ": `{resourceId}` is the event's resource, `{provider}` the provider's `type` (Em"
    "beddingConfig), `{model}` the model it was asked for, and `{status}` the status "
    "it answered with. `slice` is which request of the batch it was, and `error` says"
    ' why.","message":"Smelter failed to process event","fields":{"resourceId":"{reso'
    'urceId}","provider":"{provider}","model":"{model}","status":"{status}"},"carries'
    '":["slice","error"]}]}'
)
"""protocol/specs/src/smelter/messages.json, read as `SmelterMessages`."""

STEWARD_FOLLOWED: Final = StewardFollowed.model_validate_json(
    '{"$comment":"The events of the record that have the Steward look at a resource ('
    "STEWARD.md \\u00a7 When it looks): each that may have given it a text, taken one "
    "from it, changed its display, or brought it in or out of the archive. An event i"
    "s a reason to look at the resource it names, and nothing it says is acted on. On"
    'e that is missed is made up for by the next look at everything.","events":["yiel'
    'd:created","yield:cloned","yield:updated","yield:representation-added","yield:re'
    'presentation-removed","mark:archived","mark:unarchived"]}'
)
"""protocol/specs/src/steward/followed.json, read as `StewardFollowed`."""

STEWARD_RULES: Final = StewardRules.model_validate_json(
    '{"$comment":"The rules by which the Steward asks for jobs (STEWARD.md \\u00a7 The'
    " rules). A rule is an implication and what makes its conclusion so: wherever `wh"
    "ere` is so, `holds` must be, and where it is not, `make` is asked for. Each is w"
    "hole, and knows of no other. Its words are those of definitions/tables/steward/w"
    "ords.ml. STEWARD.md shows each rule as it is printed from here, and the compiler"
    " refuses a page that shows it otherwise. The Steward carries out what is here an"
    'd knows no rule by its name.","rules":[{"name":"resource-text","where":[{"word":'
    '"resource","of":["r"]},{"not":true,"word":"archived","of":["r"]},{"word":"conten'
    't","of":["r","c"]},{"word":"textual","of":["c"]}],"holds":{"word":"text","of":["'
    'r","c"]},"make":{"jobType":"yield","yields":"anchored-text","of":["r","c"]},"for'
    '":{"word":"creator","of":["r"]},"retry":{"count":3,"everyMs":86400000}}],"pauseA'
    'fterCount":3}'
)
"""protocol/specs/src/steward/rules.json, read as `StewardRules`."""

STEWARD_WORDS: Final = StewardWords.model_validate_json(
    '{"$comment":"The words a rule of the Steward\'s may use, and what each says (STEW'
    "ARD.md \\u00a7 The words). The list is closed: a rule made of these words is no c"
    "ode, and a new word is a change of Protocol, with cases in definitions/tables/st"
    "eward/rule_cases.ml. A resource is one the record has. A content is what a file "
    "holds: its bytes, by their checksum, and the media type they are read as, which "
    "is taken without its parameters and in lower case, since the record has it as it"
    ' was given.","predicates":[{"word":"resource","of":["resource"],"means":"The rec'
    'ord has the resource r."},{"word":"archived","of":["resource"],"means":"r is arc'
    'hived."},{"word":"content","of":["resource","content"],"means":"c is what r\'s di'
    'splay holds now. A resource with no display has none."},{"word":"textual","of":['
    '"content"],"means":"A file of c\'s media type has a text: its `textSource` in def'
    "initions/tables/media_types/registry.ml is `decode` or `derived`. A `text/` type"
    ' that has no row there is decoded, and any other that has none has no text."},{"'
    'word":"text","of":["resource","content"],"means":"r has the text of c. Where the'
    " `textSource` of c's media type is `decode`, c is its own text. Where it is `der"
    "ived`, r has an anchored text whose `contentChecksum` is c's, whoever added it a"
    'nd with whatever it was read. A decline is one: it says why there are no words."'
    ',"madeBy":{"jobType":"yield","yields":"anchored-text"}}],"people":[{"word":"crea'
    'tor","of":["resource"],"means":"Whoever is behind r: the `creator` of the first '
    'event of its log, its `yield:created` or its `yield:cloned`."}]}'
)
"""protocol/specs/src/steward/words.json, read as `StewardWords`."""

WEAVER_FOLDED: Final = WeaverFolded.model_validate_json(
    '{"$comment":"The events of the record a Weaver\'s fold applies (WEAVER.md \\u00a7 '
    "The fold). Applying an event is changing the graph as WEAVER.md \\u00a7 The fold "
    "says that event changes it, and as definitions/tables/weaver/fold_cases.ml state"
    "s it. `follows` is the logs it follows, by what they are of, and `events` each e"
    "vent the fold applies, a recorded event of definitions/tables/bus/registry.ml (a"
    " `storedEvent` channel) in a log of a kind it follows. Every other event of a lo"
    "g it follows is taken as nothing: it changes nothing in the graph, and its curso"
    'r passes it.","follows":["resource","conversation"],"events":["yield:created","m'
    'ark:archived","mark:unarchived","mark:added","mark:removed","mark:body-updated",'
    '"mark:entity-tag-added","mark:entity-tag-removed","yield:turn-added","conversati'
    'on:run-started"]}'
)
"""protocol/specs/src/weaver/folded.json, read as `WeaverFolded`."""

WEAVER_MESSAGES: Final = WeaverMessages.model_validate_json(
    '{"$comment":"The words of the Weaver\'s refusals to start and of the messages it '
    "logs that a reader of its output relies on (WEAVER.md), word for word. `boot` is"
    " each refusal to start whose words are stated, written in definitions/tables/ser"
    "vice_environment/boot_refusals.ml's `line`, once, to stderr, before the service "
    "exits with that table's `exitCode`: a row that names `bootRefusal` is that table"
    "'s refusal of that name, its `{service}` `weaver` and its `{schema}` `WeaverConf"
    "ig`. A refusal to start with no row here is the implementation's to word. `logge"
    "d` is each message of its own it logs, at its `level`, with the facts named in `"
    "fields`, each of the form given, and the facts named in `carries` beside them. A"
    " field's `{name}` is filled as the row's `situation` says, and nothing else in i"
    "t varies. A message other services log too, such as `confirmed`, is definitions/"
    "tables/service_telemetry/messages.ml's. Reconcile's divergence has a row for eac"
    "h `reason` it gives, and a resource or a conversation that differs in several wa"
    'ys is logged once, with one of them.","boot":[{"name":"unnamed","situation":"Sta'
    'rted without `--config <path>` or `--config=<path>` naming a path.","bootRefusal'
    '":"unnamed"},{"name":"unreadable","situation":"The path names no file the servic'
    'e can read.","bootRefusal":"unreadable"},{"name":"not-json","situation":"The fil'
    'e is not JSON.","bootRefusal":"not-json"},{"name":"invalid","situation":"The doc'
    'ument is not a WeaverConfig.","bootRefusal":"invalid"},{"name":"no-service-accou'
    'nt","situation":"`XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is uns'
    'et or empty.","bootRefusal":"no-service-account"},{"name":"unset","situation":"T'
    'he variable `graph.passwordEnv` names is unset or empty.","bootRefusal":"unset"}'
    '],"logged":[{"name":"frame-unrecorded","level":"error","situation":"A frame on a'
    " channel of the record that carries no recorded event (WEAVER.md \\u00a7 What it "
    'follows): `{channel}` is the channel. `error` says why it carries none.","messag'
    'e":"A frame on a channel of the record is not a recorded event","fields":{"chann'
    'el":"{channel}"},"carries":["error"]},{"name":"divergent-missing-node","level":"'
    'warn","situation":"A resource of the catalog that the graph does not have (WEAVE'
    'R.md \\u00a7 Reconcile), before it is healed: `{resourceId}` is the resource.","m'
    'essage":"Reconcile divergence: healing from the record","fields":{"resourceId":"'
    '{resourceId}","reason":"missing-node"},"carries":[]},{"name":"divergent-archived'
    '-mismatch","level":"warn","situation":"A resource of the catalog whose archived '
    "flag in the graph is not the record's (WEAVER.md \\u00a7 Reconcile), before it is"
    ' healed: `{resourceId}` is the resource.","message":"Reconcile divergence: heali'
    'ng from the record","fields":{"resourceId":"{resourceId}","reason":"archived-mis'
    'match"},"carries":[]},{"name":"divergent-entity-types-mismatch","level":"warn","'
    'situation":"A resource of the catalog whose entity types in the graph are not th'
    "e record's (WEAVER.md \\u00a7 Reconcile), before it is healed: `{resourceId}` is "
    'the resource.","message":"Reconcile divergence: healing from the record","fields'
    '":{"resourceId":"{resourceId}","reason":"entity-types-mismatch"},"carries":[]},{'
    '"name":"divergent-annotation-set-mismatch","level":"warn","situation":"A resourc'
    "e of the catalog of which the graph and the record do not hold the same annotati"
    "ons (WEAVER.md \\u00a7 Reconcile), before it is healed: `{resourceId}` is the res"
    'ource.","message":"Reconcile divergence: healing from the record","fields":{"res'
    'ourceId":"{resourceId}","reason":"annotation-set-mismatch"},"carries":[]},{"name'
    '":"divergent-annotation-creator-unrecorded","level":"warn","situation":"A resour'
    "ce of the catalog with an annotation in the graph whose creator the record does "
    "not state (WEAVER.md \\u00a7 Reconcile), before it is healed: `{resourceId}` is t"
    'he resource.","message":"Reconcile divergence: healing from the record","fields"'
    ':{"resourceId":"{resourceId}","reason":"annotation-creator-unrecorded"},"carries'
    '":[]},{"name":"divergent-annotation-content-mismatch","level":"warn","situation"'
    ':"A resource of the catalog with an annotation in the graph that is not what the'
    " graph is to hold of the record's (WEAVER.md \\u00a7 Reconcile), before it is hea"
    'led: `{resourceId}` is the resource.","message":"Reconcile divergence: healing f'
    'rom the record","fields":{"resourceId":"{resourceId}","reason":"annotation-conte'
    'nt-mismatch"},"carries":[]},{"name":"divergent-missing-conversation","level":"wa'
    'rn","situation":"A conversation of the knowledge base that the graph does not ha'
    "ve (WEAVER.md \\u00a7 Reconcile), before it is healed: `{conversationId}` is the "
    'conversation.","message":"Reconcile divergence: healing from the record","fields'
    '":{"conversationId":"{conversationId}","reason":"missing-conversation"},"carries'
    '":[]},{"name":"divergent-conversation-turns-mismatch","level":"warn","situation"'
    ':"A conversation of the knowledge base of which the graph and the record do not '
    "hold the same turns, each after the same one and with the same message (WEAVER.m"
    "d \\u00a7 Reconcile), before it is healed: `{conversationId}` is the conversation"
    '.","message":"Reconcile divergence: healing from the record","fields":{"conversa'
    'tionId":"{conversationId}","reason":"conversation-turns-mismatch"},"carries":[]}'
    ',{"name":"divergent-conversation-given-mismatch","level":"warn","situation":"A c'
    "onversation of the knowledge base in which the graph and the record do not say a"
    " model was given the same texts (WEAVER.md \\u00a7 Reconcile), before it is heale"
    'd: `{conversationId}` is the conversation.","message":"Reconcile divergence: hea'
    'ling from the record","fields":{"conversationId":"{conversationId}","reason":"co'
    'nversation-given-mismatch"},"carries":[]},{"name":"rebuild-malformed","level":"e'
    'rror","situation":"A `weave:rebuild` whose payload is not its channel\'s (WEAVER.'
    "md \\u00a7 Rebuild): `{fault}` is the payload's first fault, in the words TRANSPO"
    'RT-CONTRACT.md \\u00a7 Identity says a fault in.","message":"A weave:rebuild that'
    ' is no rebuild command was passed by","fields":{"error":"{fault}"},"carries":[]}'
    "]}"
)
"""protocol/specs/src/weaver/messages.json, read as `WeaverMessages`."""

WORKER_ANSWER_FORMATS: Final = WorkerAnswerFormats.model_validate_json(
    '{"$comment":"What a Worker service asks a model to answer in (WORKER-SERVICE.md '
    "\\u00a7 The request, \\u00a7 The five kinds of mark job): the JSON Schema of one e"
    "lement of the array a detection asks for. `formats` has one row for each motivat"
    "ion a `mark` job takes (MarkJobParams), named by it, and `count`, the count a li"
    "nking job asks of each piece beside its extraction. A request asks for an array "
    'of `element`: on an Ollama engine as `format`, `{\\"type\\": \\"array\\", \\"items\\":'
    ' <element>}` (D1), and on an Anthropic one as `output_config`, `{\\"format\\": {\\"'
    'type\\": \\"json_schema\\", \\"schema\\": {\\"type\\": \\"array\\", \\"items\\": <element>}'
    "}}` (D20), the element written as it is here, member for member. What a Google, "
    "an OpenAI or a Together engine is sent of each (D23 to D25) is made of it in def"
    "initions/tables/inference/driver_cases.ml's `requests`. A generation (a `yield` "
    'job) asks for no format: its answer is the document.","formats":[{"name":"highli'
    'ghting","about":"A highlight: the passage, and up to 64 characters before and af'
    'ter it (K1).","element":{"type":"object","properties":{"exact":{"type":"string"}'
    ',"prefix":{"type":"string"},"suffix":{"type":"string"}},"required":["exact"],"ad'
    'ditionalProperties":false}},{"name":"commenting","about":"A comment: the passage'
    ', the comment, and what stands before and after (K2).","element":{"type":"object'
    '","properties":{"exact":{"type":"string"},"comment":{"type":"string"},"prefix":{'
    '"type":"string"},"suffix":{"type":"string"}},"required":["exact","comment"],"add'
    'itionalProperties":false}},{"name":"assessing","about":"An assessment: the passa'
    'ge, the assessment, and what stands before and after (K3).","element":{"type":"o'
    'bject","properties":{"exact":{"type":"string"},"assessment":{"type":"string"},"p'
    'refix":{"type":"string"},"suffix":{"type":"string"}},"required":["exact","assess'
    'ment"],"additionalProperties":false}},{"name":"linking","about":"A mention: the '
    "passage, the entity type it is a mention of, and what stands before and after (K"
    '4).","element":{"type":"object","properties":{"exact":{"type":"string"},"entityT'
    'ype":{"type":"string"},"prefix":{"type":"string"},"suffix":{"type":"string"}},"r'
    'equired":["exact","entityType"],"additionalProperties":false}},{"name":"tagging"'
    ',"about":"A passage of the category asked for, and what stands before and after '
    '(K7).","element":{"type":"object","properties":{"exact":{"type":"string"},"prefi'
    'x":{"type":"string"},"suffix":{"type":"string"}},"required":["exact"],"additiona'
    'lProperties":false}},{"name":"count","about":"The count a linking job asks of a '
    "piece beside its extraction: how many mentions of the type it holds (K4). It sta"
    "tes no `minimum` and no `maximum`, which not every provider takes in a schema: t"
    "he Worker reads a whole number of 0 or more, and anything else as no count (K6)."
    '","element":{"type":"object","properties":{"count":{"type":"integer"}},"required'
    '":["count"],"additionalProperties":false}}]}'
)
"""protocol/specs/src/worker/answer-formats.json, read as `WorkerAnswerFormats`."""

WORKER_GENERATION_CHOICES: Final = WorkerGenerationChoices.model_validate_json(
    '{"$comment":"What a generation can be asked to make, and how it can be organized'
    ": the values of GenerationJobRequest's `task` and `structure` a worker has words"
    " of its own for (WORKER-SERVICE.md Y2), each with the label a client offers it b"
    "y. A client that offers them derives its choices from here, in this order. Both "
    "stay strings: any other value goes to the model as it is written. The words each"
    " value puts in the prompt are definitions/tables/worker/prompt_cases.ml's, which"
    ' has a yield case stating each.","tasks":[{"value":"resource","label":"Article",'
    '"asks":"A concise, informative resource about the job\'s title."},{"value":"answe'
    'r","label":"Answer","asks":"A direct, concise answer to the question the job\'s t'
    'itle is, from the context."},{"value":"summary","label":"Summary","asks":"A conc'
    'ise summary of what the job\'s title names."}],"unsetTask":"resource","structures'
    '":[{"value":"prose","label":"Prose","asks":"Flowing paragraphs, with no section '
    'headings."},{"value":"sections","label":"Sections","asks":"Titled sections of pa'
    'ragraphs."},{"value":"chat","label":"Chat transcript","asks":"Alternating turns,'
    ' each labeled with its speaker."}]}'
)
"""protocol/specs/src/worker/generation-choices.json, read as `WorkerGenerationChoices`."""

WORKER_MESSAGES: Final = WorkerMessages.model_validate_json(
    '{"$comment":"The words of a Worker service\'s refusals to start, of the errors it'
    " fails a job with, and of the messages it logs that a reader of its output relie"
    "s on (WORKER-SERVICE.md), word for word. A text's `{name}` is filled as the row'"
    "s `situation` says, and nothing else in it varies; a hole whose words the situat"
    "ion says vary is some text on one line. `boot` is each refusal to start, written"
    " in definitions/tables/service_environment/boot_refusals.ml's `line`, once, to s"
    "tderr, before the service exits with that table's `exitCode`: a row that names `"
    "bootRefusal` is that table's refusal of that name, its `{service}` `worker` and "
    "its `{schema}` `WorkerConfig`; any other row is the worker's own. `job` is how a"
    "n error names the job, by its type, as `{job}`. `errors` is each error a job is "
    "failed with whose words a clause of WORKER-SERVICE.md names; an error no clause "
    "names is the implementation's to word; an error that repeats what another said ("
    "the record's refusal of a resource or of a commit, the claim's of a job the work"
    "er stopped holding) is that one's words, not these. `factory` is each refusal of"
    " the factory that makes an engine's client, carried as the `{refused}` of a refu"
    "sal to start, of this table's `boot` and of definitions/tables/librarian/message"
    "s.ml's. `details`, `waits`, `said` and `stopDetails` are the words a hole of an "
    "error is made of: `unreadable`'s `{detail}`, `wait-stated`'s `{said}`, the `{sou"
    "rce}` of `limits-refused`, `limits-unanswered` and `limits-unstated` and the `{s"
    "aid}` of `pdf-cut-off` and `pdf-uncompiled`, and the `{why}` of `withheld` and `"
    "generation-failed`. `logged` is each message a Worker service logs that no other"
    " service logs, at its `level`, with the facts named in `fields`, each of the for"
    "m given, and the facts named in `carries` beside them. A message other services "
    "log too, such as `confirmed`, is definitions/tables/service_telemetry/messages.m"
    "l's, but for what an engine's driver logs of its generations and what a limits a"
    "nswer logs of the engines it leaves out: a Librarian asks its models through the"
    " same drivers and answers its limits requests the same way, and logs these rows "
    "as they are, as an error a driver fails with is one of `errors` in a Librarian t"
    'oo.","boot":[{"name":"unnamed","situation":"Started without `--config <path>` or'
    ' `--config=<path>` naming a path.","bootRefusal":"unnamed"},{"name":"unreadable"'
    ',"situation":"The path names no file the service can read.","bootRefusal":"unrea'
    'dable"},{"name":"not-json","situation":"The file is not JSON.","bootRefusal":"no'
    't-json"},{"name":"invalid","situation":"The document is not a WorkerConfig.","bo'
    'otRefusal":"invalid"},{"name":"key-unset","situation":"`XYNOLOG_OIDC_CLIENT_KEY`'
    ' is unset or empty.","refusal":"XYNOLOG_OIDC_CLIENT_KEY is not set in the worker'
    '\'s environment: a worker signs in as a service account"},{"name":"key-unreadable'
    '","situation":"`XYNOLOG_OIDC_CLIENT_KEY` is not a PEM private key the service ca'
    'n read without a passphrase.","refusal":"XYNOLOG_OIDC_CLIENT_KEY in the worker\'s'
    ' environment is not an unencrypted PEM private key"},{"name":"key-not-rsa","situ'
    'ation":"`XYNOLOG_OIDC_CLIENT_KEY` is a private key that is not RSA.","refusal":"'
    "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not an RSA key: a worker "
    'signs its assertions with RS256"},{"name":"api-key-unset","situation":"An engine'
    " names, by its `apiKeyEnv`, a variable that is unset or empty: `{knowledgeBase}`"
    " is the index of its knowledge base in `knowledgeBases`, and `{engine}` its inde"
    'x in that one\'s `engines`, each in decimal digits.","refusal":"knowledgeBases[{k'
    "nowledgeBase}].engines[{engine}].apiKeyEnv names a variable that is not set in t"
    'he worker\'s environment"},{"name":"api-key-unnamed","situation":"An engine whose'
    " provider always takes a key (definitions/tables/inference/provider_keys.ml) nam"
    "es no variable for one by its `apiKeyEnv`: `{knowledgeBase}` is the index of its"
    " knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `eng"
    "ines`, each in decimal digits, `{provider}` its provider, and `{refused}` `facto"
    'ry`\'s `key-required`.","refusal":"knowledgeBases[{knowledgeBase}].engines[{engin'
    "e}].apiKeyEnv is not stated, and knowledgeBases[{knowledgeBase}].engines[{engine"
    '}].engine.provider is {provider}: {refused}"},{"name":"catalogue-refused","situa'
    'tion":"An engine whose client is made with what the model catalogue says of its '
    "model, where the file `modelCatalogue` names cannot be read, states nothing of t"
    "he model, or names a least reasoning effort the provider has no level for: `{cat"
    "alogue}` is `modelCatalogue`, `{knowledgeBase}` the index of the engine's knowle"
    "dge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, "
    "each in decimal digits, and `{refused}` `factory`'s `catalogue-unreadable`, `cat"
    'alogue-lacks-model` or `effort-unsendable`.","refusal":"modelCatalogue names {ca'
    "talogue}, which does not serve knowledgeBases[{knowledgeBase}].engines[{engine}]"
    ': {refused}"},{"name":"provider-unmade","situation":"An engine of a provider the'
    " implementation makes no client of, or can make none of: `{knowledgeBase}` is th"
    "e index of its knowledge base in `knowledgeBases`, and `{engine}` its index in t"
    "hat one's `engines`, each in decimal digits, `{provider}` its provider, and `{re"
    'fused}` `factory`\'s `not-made` or `unready`.","refusal":"knowledgeBases[{knowled'
    'geBase}].engines[{engine}].engine.provider is {provider}: {refused}"},{"name":"d'
    'omain-twice","situation":"Two of `knowledgeBases` name one `domain`: `{later}` i'
    "s the index of the later, and `{earlier}` of the earlier, each in decimal digits"
    '.","refusal":"knowledgeBases[{later}].domain is the domain of knowledgeBases[{ea'
    'rlier}]: a worker serves a knowledge base once"},{"name":"text-by-a-model","situ'
    'ation":"An engine with a model whose `jobs` name one that yields an anchored tex'
    "t: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, `{e"
    "ngine}` its index in that one's `engines`, and `{filter}` that of the first such"
    ' filter in its `jobs`, each in decimal digits.","refusal":"knowledgeBases[{knowl'
    "edgeBase}].engines[{engine}].jobs[{filter}] is for an anchored text, which is re"
    "ad from a file and not asked of a model: an engine that `reads` that type of fil"
    'e gives it"},{"name":"reader-unready","situation":"An engine that reads files, w'
    "here a process the service opens them in cannot be started, or its program does "
    "not say its version: `{knowledgeBase}` is the index of its knowledge base in `kn"
    "owledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal"
    " digits, `{program}` the program's name, and `{why}` the system's reason, which "
    'varies.","refusal":"knowledgeBases[{knowledgeBase}].engines[{engine}] reads file'
    's with {program}, which cannot be run: {why}"},{"name":"none-admits","situation"'
    ':"Every knowledge base refused the service before any was confirmed.","refusal":'
    '"No knowledge base admits this worker: each of its knowledgeBases refused it"},{'
    '"name":"cannot-listen","situation":"The service cannot listen on its `port`: `{p'
    "ort}` is the port, in decimal digits, and `{why}` the system's reason, which var"
    'ies.","refusal":"Cannot listen on port {port}: {why}"}],"job":{"mark":"mark ({mo'
    'tivation})","yield":"yield ({yields})"},"errors":[{"name":"unextractable","situa'
    'tion":"A job on a resource whose media type has no text the worker can read: `{r'
    'esourceId}` is the resource, and `{mediaType}` its media type.","error":"Cannot '
    "run {job} on resource {resourceId}: media type '{mediaType}' has no extractable "
    'text to analyze"},{"name":"text-not-yet","situation":"A mark job on a resource w'
    "hose text is derived, and that has no text read from its display's bytes: `{reso"
    'urceId}` is the resource.","error":"Cannot run {job} on resource {resourceId}: i'
    't has no anchored text yet"},{"name":"display-changed","situation":"A mark job o'
    "n a resource whose text was derived by the description the job read first, and i"
    's not by a later one: `{resourceId}` is the resource.","error":"Cannot run {job}'
    " on resource {resourceId}: its content was replaced while the job was reading it"
    '"},{"name":"reader-unstarted","situation":"A job for a resource\'s anchored text,'
    " where a process that reads the file cannot be started (WORKER-SERVICE.md W6): `"
    "{resourceId}` is the resource, `{program}` the program's name, and `{why}` the s"
    'ystem\'s reason, which varies.","error":"Cannot run {job} on resource {resourceId'
    '}: {program} could not be started: {why}"},{"name":"reader-ended-again","situati'
    'on":"A job for a resource\'s anchored text, where a process that reads the file e'
    "nded before its answer was whole, or was ended, and so did the one started after"
    " it (WORKER-SERVICE.md W6): `{resourceId}` is the resource, `{program}` the prog"
    'ram\'s name, and `{why}` how the second ended, which varies.","error":"Cannot run'
    " {job} on resource {resourceId}: {program} ended twice before its answer was who"
    'le: {why}"},{"name":"document-overdue","situation":"A job for a resource\'s ancho'
    "red text, where the document was not read to its end in the time it has, which g"
    "oes by its pages and by the size of its images (WORKER-SERVICE.md W6): `{resourc"
    'eId}` is the resource, and `{pages}` how many pages it has, in decimal digits.",'
    '"error":"Cannot run {job} on resource {resourceId}: it was not read to its end i'
    'n the time that its {pages} pages have"},{"name":"not-served","situation":"A job'
    ' the filters of the engine that took it do not take.","error":"Worker not config'
    'ured for job: {job}"},{"name":"no-processor","situation":"A tagging job handed o'
    'ver without the schema it names.","error":"No processor for job: {job}"},{"name"'
    ':"window-too-small","situation":"A model whose window leaves a piece 64 tokens o'
    "r fewer: `{contextTokens}` is the window, `{scaffoldTokens}` the tokens of the p"
    "rompt without its piece, and `{inputBudget}` what is left, each in decimal digit"
    's.","error":"Inference window too small for detection: context {contextTokens} t'
    "okens minus scaffold {scaffoldTokens} leaves an input budget of {inputBudget} (n"
    "eed > 64). Use a model with a larger context window or reduce the prompt scaffol"
    'd."},{"name":"refused","situation":"A generation the provider refused: `{called}'
    "` is the provider's `called` in definitions/tables/inference/provider_keys.ml, `"
    "{status}` the refusal's status, in decimal digits, and `{message}` the words of "
    "its body's `error.message`, or the body as it was sent where it is not JSON whos"
    'e `error` has a `message` that is a text.","error":"{called} API error ({status}'
    '): {message}"},{"name":"generation-unanswered","situation":"A generation that en'
    "ded with no status and no whole answer, on every asking it was given (WORKER-SER"
    "VICE.md F10): its connection was not made, or ended first, as one that ends part"
    " of the way through a stream does, or with no message in it, or it held an event"
    " that is not JSON. `{model}` is the model, and `{called}` is the provider's `cal"
    'led` in definitions/tables/inference/provider_keys.ml.","error":"Failed to gener'
    'ate with \'{model}\' from {called}: no whole answer came"},{"name":"generation-fai'
    'led","situation":"A generation the provider says failed, for a reason that withh'
    "olds nothing (WORKER-SERVICE.md F15): an OpenAI answer with a `status` of `faile"
    "d`, or an `error` event in the stream an Anthropic answer is. `{called}` is the "
    "provider's `called` in definitions/tables/inference/provider_keys.ml, `{code}` t"
    "he OpenAI answer's `error.code` or the Anthropic event's `error.type`, or `unkno"
    "wn` where it states none, and `{why}` `stopDetails`' `explanation`, where its si"
    'tuation holds.","error":"{called} reported that the generation failed: {code}{wh'
    'y}"},{"name":"unreadable","situation":"An answer that cannot be read: `{detail}`'
    " is one of `details`, and `{stopReason}` why the model stopped: `end_turn` where"
    " it finished, `max_tokens` where it was cut off, the provider's own word for any"
    ' other reason, and `unknown` where the provider states none.","error":"Structure'
    'd response could not be read: {detail} (stop_reason: {stopReason})"},{"name":"wa'
    'it-stated","situation":"A refusal whose stated wait is over 120 seconds: `{failu'
    "re}` is the refusal's error, `refused` or `limits-refused`, and `{said}` one of "
    '`waits`.","error":"{failure}; the provider said to wait ({said}), which is longe'
    'r than the 120 seconds this driver waits"},{"name":"withheld","situation":"An an'
    "swer the provider withheld (WORKER-SERVICE.md F12): `{reason}` is the provider's"
    " word for why, and `{why}` is made of `stopDetails`' parts, each where its situa"
    "tion holds. The word is `refusal` of an Anthropic answer whose `stop_reason` is "
    "that, and of an OpenAI answer that holds a part of `type` `refusal`; `content_fi"
    "lter` of an OpenAI answer that is incomplete for that reason, and the `error.cod"
    "e` of one that failed for what was asked; and of a Google answer its `promptFeed"
    "back.blockReason`, or its candidate's `finishReason`. A streamed Anthropic answe"
    "r states its `stop_details` on its `message_delta` event, beside its `stop_reaso"
    'n`.","error":"The provider withheld its answer: {reason}{why}"},{"name":"no-stru'
    'ctured-outputs","situation":"A mark job on an Anthropic model the Models API doe'
    's not report strict structured outputs for: `{model}` is the model.","error":"Mo'
    "del '{model}' does not report support for strict structured outputs (Models API "
    "capabilities.structured_outputs). It is refused: a generation the provider does "
    "not hold to the schema can come back unreadable. Give the agent that does this w"
    'ork a model that reports supported: true."},{"name":"catalogue-no-structured-out'
    'puts","situation":"A generation of an array of objects on a Google, an OpenAI or'
    " a Together engine whose model the model catalogue does not say holds a reply to"
    " a schema, whether it says that it does not or says nothing of it: `{model}` is "
    'the model.","error":"Model \'{model}\' is not known to hold a reply to a JSON Sche'
    "ma: the model catalogue does not say that it does. It is refused: a generation t"
    "he provider does not hold to the schema can come back unreadable. Give the agent"
    ' that does this work a model the catalogue says holds a reply to a schema."},{"n'
    'ame":"limits-refused","situation":"A request that learns a model\'s limits refuse'
    "d: `{model}` is the model, `{source}` what was asked, `said`'s row for the provi"
    "der, `{status}` the status, in decimal digits, and `{message}` what `refused` fi"
    'lls its `{message}` with.","error":"Failed to discover model limits for \'{model}'
    '\' from {source}: refused with status {status}: {message}"},{"name":"limits-unans'
    'wered","situation":"A request that learns a model\'s limits that ended with no st'
    "atus and no whole answer, on every asking it was given: `{model}` is the model, "
    'and `{source}` what was asked, `said`\'s row for the provider.","error":"Failed t'
    "o discover model limits for '{model}' from {source}: no whole answer came\"},{\"na"
    'me":"limits-unstated","situation":"A request that learns a model\'s limits answer'
    "ed without them: `{model}` is the model, and `{source}` what was asked, `said`'s"
    " row for the provider. An Ollama's `/api/show` states no context length (WORKER-"
    "SERVICE.md M2). Anthropic's Models API states no `max_input_tokens` or no `max_t"
    "okens`, or either as null (M5). Google's `models.get` states no `inputTokenLimit"
    "` or no `outputTokenLimit` (M6). Together's model list is no array, or has no en"
    'try for the model (M8).","error":"Failed to discover model limits for \'{model}\' '
    'from {source}: its answer states none"},{"name":"unsupported-output","situation"'
    ':"A yield job for a media type the worker does not generate: `{mediaType}` is th'
    "e job's `outputMediaType`, and `{generatable}` each media type definitions/table"
    's/media_types/registry.ml says is generatable, in its order, joined by ` or `.",'
    '"error":"Unsupported outputMediaType for generation: {mediaType}. Generation pro'
    'duces {generatable}."},{"name":"over-window","situation":"A generation on an Oll'
    "ama engine whose prompt and length are together over its model's window, in toke"
    "ns as WORKER-SERVICE.md D3 counts them, refused before it is asked: a yield job'"
    "s (Y2), and any other the engine's driver is asked for, a Librarian's among them"
    ". `{promptTokens}` is the tokens of the prompt, `{maxTokens}` the tokens asked f"
    "or, a yield job's `maxTokens`, `{model}` the model, and `{contextTokens}` its wi"
    'ndow, each number in decimal digits.","error":"The prompt (~{promptTokens} token'
    "s) and the {maxTokens} tokens asked for are together over the context window of "
    '\'{model}\' ({contextTokens} tokens)"},{"name":"pdf-cut-off","situation":"A yield '
    "job to PDF whose model was cut off in a source that does not compile (Y12): `{ma"
    "xTokens}` is the tokens asked for, in decimal digits, and `{said}` what the comp"
    "iler said, which varies, or `said`'s `compile-timed-out` or `compile-outgrew`.\","
    '"error":"Generation stopped at the maxTokens ceiling ({maxTokens} tokens) and th'
    "e cut-off Typst source does not compile \\u2014 repair cannot help; raise maxToke"
    'ns. Compile error: {said}"},{"name":"pdf-uncompiled","situation":"A yield job to'
    " PDF whose source did not compile, and neither did either repair of it (Y12): `{"
    "said}` is what the compiler said of the last, which varies, or `said`'s `compile"
    '-timed-out` or `compile-outgrew`.","error":"Typst compilation failed after 2 rep'
    'air attempts: {said}"},{"name":"output-too-large","situation":"A yield job that '
    "made a document of more than 209715200 bytes (Y14): `{bytes}` is how many it is,"
    ' in decimal digits.","error":"Generated artifact exceeds the output byte budget:'
    ' {bytes} bytes > 209715200. Refusing a runaway generation."}],"factory":[{"name"'
    ':"key-required","situation":"A provider that always takes a key, given none: `{c'
    "alled}` is the provider's `called` in definitions/tables/inference/provider_keys"
    '.ml.","refused":"api_key is required for the {called} inference client"},{"name"'
    ':"catalogue-unreadable","situation":"A provider whose client is made with what t'
    "he model catalogue says of its model, where the catalogue's file cannot be read "
    'as one: `{why}` is the reader\'s reason, which varies.","refused":"the model cata'
    'logue cannot be read: {why}"},{"name":"catalogue-lacks-model","situation":"A pro'
    "vider whose client is made with what the model catalogue says of its model, wher"
    "e the catalogue states nothing of that model: `{generatedAt}` is when the catalo"
    "gue says it was made, as it says it, `{model}` the model, and `{provider}` the p"
    'rovider.","refused":"the model catalogue (models.dev, {generatedAt}) states noth'
    'ing of the model {model} of the provider {provider}"},{"name":"effort-unsendable'
    '","situation":"A provider whose client is made with what the model catalogue say'
    "s of its model, where the least reasoning effort the catalogue names is one the "
    "provider's API has no level for: `{effort}` is the effort, `{model}` the model, "
    "and `{called}` is the provider's `called` in definitions/tables/inference/provid"
    'er_keys.ml.","refused":"the model catalogue names {effort} as the least reasonin'
    'g effort of the model {model}, which {called}\'s API has no level for"},{"name":"'
    'not-made","situation":"A provider the implementation makes no client of: `{provi'
    'der}` is the provider.","refused":"this implementation makes no client of the pr'
    'ovider {provider}"},{"name":"unready","situation":"A process that can make no cl'
    "ient to send the provider's requests with, as one on a machine with no certifica"
    "tes to trust: `{called}` is the provider's `called` in definitions/tables/infere"
    'nce/provider_keys.ml, and `{why}` is the reason, which varies.","refused":"no cl'
    'ient can be made to ask {called} with: {why}"}],"details":[{"name":"not-json","s'
    'ituation":"An answer that is not JSON.","detail":"response is not valid JSON"},{'
    '"name":"not-array","situation":"An answer that is JSON and not an array: `{kind}'
    '` is what it is, `object`, `string`, `number`, `boolean` or `null`.","detail":"p'
    'arsed to {kind}, not an array"},{"name":"empty","situation":"An answer with no t'
    'ext.","detail":"response is empty"},{"name":"not-an-object","situation":"An answ'
    "er given whole, and not as a stream, whose body is not a JSON object, so that it"
    ' states no text and no reason the model stopped, which is then `unknown`.","deta'
    'il":"the provider\'s answer is not a JSON object"},{"name":"several","situation":'
    '"An answer that holds more than the one asked for, none of which is chosen: `{co'
    "unt}` is how many, in decimal digits: a Google answer's candidates, an OpenAI an"
    'swer\'s final texts, or a Together answer\'s choices.","detail":"the reply holds {'
    'count} answers, not one"},{"name":"no-elements","situation":"An OpenAI engine\'s '
    "answer that is JSON, and is not an object whose `elements` is an array (WORKER-S"
    'ERVICE.md D24).","detail":"the reply is no object whose `elements` is an array"}'
    '],"waits":[{"name":"seconds","situation":"A `retry-after` of `{seconds}`, as it '
    'was sent.","said":"retry-after: {seconds}"},{"name":"milliseconds","situation":"'
    'A `retry-after-ms` of `{milliseconds}`, as it was sent.","said":"retry-after-ms:'
    ' {milliseconds}"},{"name":"delay","situation":"A `retryDelay` of `{delay}`, as i'
    't was sent, in the `google.rpc.RetryInfo` of a Google refusal\'s body.","said":"r'
    'etryDelay: {delay}"}],"said":[{"name":"limits-from-ollama","situation":"What is '
    "asked of an Ollama model's limits (WORKER-SERVICE.md M2): the `{source}` of each"
    ' error of learning them.","said":"Ollama\'s /api/show"},{"name":"limits-from-anth'
    'ropic","situation":"What is asked of an Anthropic model\'s limits (WORKER-SERVICE'
    '.md M5): the `{source}` of each error of learning them.","said":"the Models API"'
    '},{"name":"limits-from-google","situation":"What is asked of a Google model\'s li'
    'mits (WORKER-SERVICE.md M6): the `{source}` of each error of learning them.","sa'
    'id":"Google\'s models.get"},{"name":"limits-from-together","situation":"What is a'
    "sked of a Together model's limits (WORKER-SERVICE.md M8): the `{source}` of each"
    ' error of learning them.","said":"Together\'s model list"},{"name":"compile-timed'
    '-out","situation":"A PDF\'s source whose compile was ended for its time (Y19), in'
    " the place of what the compiler says of one it refuses, wherever that is said: `"
    "{seconds}` is `pdfCompileTimeoutMs` in definitions/tables/client/timing.ml, in s"
    'econds, in decimal digits.","said":"error: the source was still compiling after '
    '{seconds} seconds and was stopped. Look for a loop that runs too long"},{"name":'
    '"compile-outgrew","situation":"A PDF\'s source whose compile was ended for the me'
    "mory it took or for how much it wrote, or that ended by itself before it had sai"
    "d whether the source compiles (Y19), in the place of what the compiler says of o"
    'ne it refuses, wherever that is said.","said":"error: compiling the source took '
    "more memory, or wrote more, than a compile may, and it was stopped. Look for a l"
    'oop that builds too much"}],"stopDetails":[{"name":"category","situation":"The w'
    "ithheld answer's `stop_details.category` is a text that is not empty, as an Anth"
    "ropic one's can be: `{category}` is that text. It is null or absent where the re"
    'fusal maps to no category the provider names.","said":" ({category})"},{"name":"'
    'prompt-blocked","situation":"What a Google engine\'s provider withheld it withhel'
    'd for its prompt: the answer\'s `promptFeedback` states a `blockReason`.","said":'
    '" (the prompt was blocked)"},{"name":"explanation","situation":"The provider exp'
    "lains why in a text that is not empty: `{explanation}` is that text. It is an An"
    "thropic answer's `stop_details.explanation`, a Google candidate's `finishMessage"
    "`, the `refusal` of an OpenAI answer's part of that `type`, or the `error.messag"
    "e` of an OpenAI answer that failed or of an `error` event in an Anthropic stream"
    '.","said":": {explanation}"}],"logged":[{"name":"refused","level":"error","situa'
    'tion":"A knowledge base that refused the worker: `{domain}` is its domain. `reas'
    'on` says why.","message":"Knowledge base refused the worker","fields":{"domain":'
    '"{domain}"},"carries":["reason"]},{"name":"trouble","level":"warn","situation":"'
    "A knowledge base in trouble, which the worker starts again: `{domain}` is its do"
    "main. `error` says what the trouble was, and `waitMs` how long it waits, in mill"
    'iseconds.","message":"Knowledge base in trouble \\u2014 starting it again","field'
    's":{"domain":"{domain}"},"carries":["error","waitMs"]},{"name":"ollama-asked","l'
    'evel":"debug","situation":"An Ollama engine\'s generation, before it is asked (WO'
    "RKER-SERVICE.md D1): `{model}` is the model, `{promptLength}` the prompt's lengt"
    "h in code points, and `{maxTokens}` the tokens asked for, each number in decimal"
    " digits. `temperature` is the temperature asked for, and `structured` whether th"
    'e answer is to be an array of objects.","message":"Generating text with Ollama",'
    '"fields":{"model":"{model}","promptLength":"{promptLength}","maxTokens":"{maxTok'
    'ens}"},"carries":["temperature","structured"]},{"name":"ollama-thinking","level"'
    ':"warn","situation":"An Ollama engine\'s answer that carries a `thinking` althoug'
    "h it was asked with `think: false`, said once for the answer: `{model}` is the m"
    "odel, and `{thinkingChars}` the length of its `thinking` in code points, in deci"
    'mal digits.","message":"Model produced hidden thinking despite think:false","fie'
    'lds":{"model":"{model}","thinkingChars":"{thinkingChars}"},"carries":[]},{"name"'
    ':"ollama-empty","level":"error","situation":"An Ollama engine\'s answer with no t'
    "ext (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the mod"
    "el stopped, as `unreadable` says it. `thinkingChars` is the length of its `think"
    'ing` in code points, or null where it carries none.","message":"Empty response f'
    'rom Ollama","fields":{"model":"{model}","stopReason":"{stopReason}"},"carries":['
    '"thinkingChars"]},{"name":"ollama-answered","level":"info","situation":"An Ollam'
    "a engine's generation answered with text: `{model}` is the model, `{textLength}`"
    " the text's length in code points, in decimal digits, and `{stopReason}` why the"
    ' model stopped, as `unreadable` says it.","message":"Text generation completed",'
    '"fields":{"model":"{model}","textLength":"{textLength}","stopReason":"{stopReaso'
    'n}"},"carries":[]},{"name":"asked","level":"debug","situation":"A generation of '
    "text on an engine of any provider but Ollama, before it is asked (WORKER-SERVICE"
    ".md D20, D23, Y9): `{model}` is the model, `{promptLength}` the prompt's length "
    "in code points, and `{maxTokens}` the tokens asked for, each number in decimal d"
    "igits. `temperature` is the temperature the caller asked for, whether or not it "
    'is sent.","message":"Generating text with inference client","fields":{"model":"{'
    'model}","promptLength":"{promptLength}","maxTokens":"{maxTokens}"},"carries":["t'
    'emperature"]},{"name":"asked-structured","level":"debug","situation":"A generati'
    "on of an array of objects on an engine of any provider but Ollama, once its mode"
    "l is known to hold a reply to a schema (F13) and before it is asked (D20, D23): "
    "`{model}` is the model, `{promptLength}` the prompt's length in code points, and"
    " `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature"
    '` is the temperature the caller asked for, whether or not it is sent.","message"'
    ':"Generating structured output with inference client","fields":{"model":"{model}'
    '","promptLength":"{promptLength}","maxTokens":"{maxTokens}"},"carries":["tempera'
    'ture"]},{"name":"answered","level":"info","situation":"A generation of text answ'
    "ered, whether asked for as a stream or not, on an engine of any provider but Oll"
    "ama: `{model}` is the model, `{textLength}` the text's length in code points, in"
    " decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says "
    "it. `providerRequestId` is what the provider names the answer by: an Anthropic a"
    "nswer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google "
    "answer's `responseId`, or a Together answer's `id`; or null where it has none.\","
    '"message":"Text generation completed","fields":{"model":"{model}","textLength":"'
    '{textLength}","stopReason":"{stopReason}"},"carries":["providerRequestId"]},{"na'
    'me":"answered-structured","level":"info","situation":"A generation of an array o'
    "f objects answered with one, on an engine of any provider but Ollama: `{model}` "
    "is the model, `{items}` how many objects it holds, in decimal digits, and `{stop"
    "Reason}` why the model stopped, as `unreadable` says it. `providerRequestId` is "
    "what the provider names the answer by: an Anthropic answer's `request-id` header"
    ", an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a"
    ' Together answer\'s `id`; or null where it has none.","message":"Structured gener'
    'ation completed","fields":{"model":"{model}","items":"{items}","stopReason":"{st'
    'opReason}"},"carries":["providerRequestId"]},{"name":"anthropic-empty","level":"'
    'error","situation":"An Anthropic engine\'s answer with no text block, or an empty'
    " one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the mo"
    "del stopped, as `unreadable` says it. `contentTypes` is the `type` of each block"
    ' of its `content`, in order.","message":"Empty response from Anthropic","fields"'
    ':{"model":"{model}","stopReason":"{stopReason}"},"carries":["contentTypes"]},{"n'
    'ame":"google-empty","level":"error","situation":"A Google engine\'s answer with n'
    "o text but the model's thoughts, or none (`details`' `empty`): `{model}` is the "
    "model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thoug"
    "htsTokens` is the answer's `thoughtsTokenCount`, or null where it states none.\","
    '"message":"Empty response from Google","fields":{"model":"{model}","stopReason":'
    '"{stopReason}"},"carries":["thoughtsTokens"]},{"name":"openai-empty","level":"er'
    'ror","situation":"An OpenAI engine\'s answer with no final text, or an empty one '
    "(`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model s"
    "topped, as `unreadable` says it. `outputTypes` is the `type` of each item of its"
    ' `output`, in order.","message":"Empty response from OpenAI","fields":{"model":"'
    '{model}","stopReason":"{stopReason}"},"carries":["outputTypes"]},{"name":"togeth'
    'er-empty","level":"error","situation":"A Together engine\'s answer with no `conte'
    "nt`, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopRea"
    "son}` why the model stopped, as `unreadable` says it. `thinkingChars` is the len"
    "gth of its `reasoning`, or of its `reasoning_content`, in code points, or null w"
    'here it carries neither.","message":"Empty response from Together","fields":{"mo'
    'del":"{model}","stopReason":"{stopReason}"},"carries":["thinkingChars"]},{"name"'
    ':"together-thinking","level":"warn","situation":"A Together engine\'s answer that'
    " carries a `reasoning` or a `reasoning_content` although it was asked with `reas"
    "oning.enabled` false, said once for the answer: `{model}` is the model, and `{th"
    'inkingChars}` its length in code points, in decimal digits.","message":"Model pr'
    'oduced hidden thinking despite reasoning.enabled:false","fields":{"model":"{mode'
    'l}","thinkingChars":"{thinkingChars}"},"carries":[]},{"name":"together-window","'
    'level":"warn","situation":"A Together model whose entry in the model list states'
    " no context length, so that its window is the model catalogue's (WORKER-SERVICE."
    "md M8): `{model}` is the model, and `{contextTokens}` that window, in decimal di"
    'gits.","message":"Together\'s model list states no context length for the model: '
    'its window is the model catalogue\'s word","fields":{"model":"{model}","contextTo'
    'kens":"{contextTokens}"},"carries":[]},{"name":"generation-refused","level":"err'
    'or","situation":"A generation the provider refused, once it is not to be asked a'
    "gain (`refused`): `{provider}` is the provider, `{model}` the model, `{status}` "
    "the status, in decimal digits, and `{message}` what `refused` fills its `{messag"
    'e}` with.","message":"The provider refused a generation","fields":{"provider":"{'
    'provider}","model":"{model}","status":"{status}","said":"{message}"},"carries":['
    ']},{"name":"generation-unanswered","level":"error","situation":"A generation tha'
    "t ended with no status and no whole answer, once it is not to be asked again (`g"
    "eneration-unanswered`): `{provider}` is the provider, and `{model}` the model. `"
    'reason` is the failure\'s words and those of what caused it.","message":"The prov'
    'ider left a generation unanswered","fields":{"provider":"{provider}","model":"{m'
    'odel}"},"carries":["reason"]},{"name":"generation-failed","level":"error","situa'
    'tion":"A generation the provider answered as failed (`generation-failed`): `{pro'
    "vider}` is the provider, `{model}` the model, and `{code}` the code it states, o"
    'r `unknown` where it states none.","message":"The provider reported that a gener'
    'ation failed","fields":{"provider":"{provider}","model":"{model}","code":"{code}'
    '"},"carries":[]},{"name":"not-an-object","level":"error","situation":"An answer '
    "given whole, and not as a stream, whose body is not a JSON object (`details`' `n"
    'ot-an-object`): `{provider}` is the provider, and `{model}` the model.","message'
    '":"The provider\'s answer is not a JSON object","fields":{"provider":"{provider}"'
    ',"model":"{model}"},"carries":[]},{"name":"several","level":"error","situation":'
    "\"An answer that holds more than the one asked for (`details`' `several`): `{prov"
    "ider}` is the provider, `{model}` the model, `{stopReason}` why the model stoppe"
    'd, as `unreadable` says it, and `{count}` how many it holds, in decimal digits."'
    ',"message":"The provider answered with more than the one answer asked for","fiel'
    'ds":{"provider":"{provider}","model":"{model}","stopReason":"{stopReason}","answ'
    'ers":"{count}"},"carries":[]},{"name":"withheld","level":"error","situation":"An'
    " answer the provider withheld (`withheld`): `{model}` is the model, and `{reason"
    "}` the provider's word for why, as `withheld` fills it. `category` is an Anthrop"
    "ic answer's `stop_details.category`, or null where it states none or is another "
    'provider\'s.","message":"The provider withheld its answer","fields":{"model":"{mo'
    'del}","stopReason":"{reason}"},"carries":["category"]},{"name":"unreadable","lev'
    'el":"error","situation":"An answer asked for as an array of objects that has a t'
    "ext and cannot be read as one (`unreadable`): `{model}` is the model, `{textLeng"
    "th}` the length of its text in code points, in decimal digits, and `{stopReason}"
    "` why the model stopped, as `unreadable` says it. `reason` is the failure's word"
    's.","message":"Structured response could not be read","fields":{"model":"{model}'
    '","textLength":"{textLength}","stopReason":"{stopReason}"},"carries":["reason"]}'
    ',{"name":"limits-unlearned","level":"debug","situation":"An engine left out of a'
    " limits answer because its limits could not be learned (WORKER-SERVICE.md M3, LI"
    "BRARIAN.md \\u00a7 Limits): `{provider}` is its provider and `{model}` its model."
    ' `reason` is the failure\'s words.","message":"Limits report: consult failed \\u20'
    '14 engine left out","fields":{"engine":"{provider} {model}"},"carries":["reason"'
    ']},{"name":"limits-late","level":"debug","situation":"An engine left out of a li'
    "mits answer because its limits were not learned in time (WORKER-SERVICE.md M4, L"
    "IBRARIAN.md \\u00a7 Limits): `{provider}` is its provider and `{model}` its model"
    ", and `{budgetMs}` is `inferenceLimitsTimeoutMs` of definitions/tables/client/ti"
    'ming.ml, in decimal digits.","message":"Limits report: consult exceeded budget \\'
    'u2014 engine left out","fields":{"engine":"{provider} {model}","budgetMs":"{budg'
    'etMs}"},"carries":[]},{"name":"limits-missed","level":"warn","situation":"Reques'
    "ts a service never read, because it fell behind the stream that carries them, wh"
    "ere it answers limits (WORKER-SERVICE.md M3, LIBRARIAN.md \\u00a7 Limits): `{miss"
    "ed}` is how many, in decimal digits. Which they were is not known, so none is an"
    'swered, and each asker\'s own wait ends its request.","message":"Limits report fe'
    'll behind the requests for limits","fields":{"missed":"{missed}"},"carries":[]},'
    '{"name":"limits-unsent","level":"error","situation":"A limits answer the bus did'
    " not take, after which the service goes on answering: `{operation}` is the reque"
    "st's channel, `job:limits-requested`, `match:limits-requested` or `gather:limits"
    '-requested`. `error` is the failure\'s words.","message":"Limits report could not'
    ' be sent","fields":{"operation":"{operation}"},"carries":["error"]},{"name":"pdf'
    '-repaired","level":"warn","situation":"A PDF\'s source the compiler refused, hand'
    "ed back to the model (Y12): `{attempt}` is which repair it is, `1` or `2`. `erro"
    'r` is what the compiler said, or its first 500 code points.","message":"Typst co'
    'mpile failed \\u2014 feeding the error back for repair","fields":{"attempt":"{att'
    'empt}"},"carries":["error"]},{"name":"citations-unmarked","level":"warn","situat'
    'ion":"A PDF whose source compiles, and does not with each claim\'s end marked, so'
    " that it is uploaded without its citations (Y13): `{citations}` is how many ther"
    "e were, in decimal digits. `error` is what the compiler said, or its first 500 c"
    'ode points.","message":"PDF citations dropped \\u2014 the source does not compile'
    ' with each claim\'s end marked","fields":{"citations":"{citations}"},"carries":["'
    'error"]},{"name":"citation-unlanded","level":"warn","situation":"A citation of a'
    " PDF the compiler gives no point for (Y13): `{citedResourceId}` is the resource "
    'it cites. `exactPreview` is its claim, or the claim\'s first 80 code points.","me'
    'ssage":"PDF citation dropped \\u2014 the compiler gave no point on its page for w'
    'here the claim ended","fields":{"citedResourceId":"{citedResourceId}"},"carries"'
    ':["exactPreview"]},{"name":"pdf-text-absent","level":"warn","situation":"A PDF t'
    "he job made whose text is not to be had, so that none of its citations is made ("
    "Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}`"
    " how many there were, in decimal digits. `reason` says why: the decline's, or `o"
    "ther-content`, or the failure's words where the text could not be made, added or"
    ' read.","message":"PDF citations dropped \\u2014 the generated artifact\'s text is'
    ' not to be had","fields":{"jobId":"{jobId}","resourceId":"{resourceId}","citatio'
    'ns":"{citations}"},"carries":["reason"]},{"name":"reader-ended","level":"warn","'
    'situation":"A process that reads a file for its text ended before its answer was'
    " whole, or was ended, and is started again (WORKER-SERVICE.md W6): `{program}` i"
    "s its program's name, `{jobId}` the job, and `{resourceId}` the resource. `error"
    '` is how it ended.","message":"The process reading a file ended: it is started a'
    'gain","fields":{"program":"{program}","jobId":"{jobId}","resourceId":"{resourceI'
    'd}"},"carries":["error"]},{"name":"citation-unfound","level":"warn","situation":'
    "\"A citation whose claim is not in the PDF's text where the compiler says it ende"
    "d (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourc"
    "eId}` the resource it cites, and `{landedPage}` the page the compiler says, in d"
    'ecimal digits. `exactPreview` is the claim, or its first 80 code points.","messa'
    'ge":"PDF citation dropped \\u2014 the claim is not in the rendered text where the'
    ' compiler says it ended","fields":{"jobId":"{jobId}","resourceId":"{resourceId}"'
    ',"citedResourceId":"{citedResourceId}","landedPage":"{landedPage}"},"carries":["'
    'exactPreview"]},{"name":"claim-declined","level":"warn","situation":"A claim ref'
    "used for any reason but `unauthorized`, after which the engine claims again at i"
    "ts next idle moment (P3): `{domain}` is the knowledge base's domain. `code` is t"
    "he refusal's code as the SDK says it, or null where the refusal was the worker's"
    ' own, and `refusal` what it said.","message":"Claim declined; parked until the n'
    'ext wake-up","fields":{"domain":"{domain}"},"carries":["code","refusal"]},{"name'
    '":"cancel-requested","level":"info","situation":"A cancellation that names the j'
    'ob an engine holds, as it arrives (Q4): `{jobId}` is the job.","message":"Cancel'
    ' requested for active job \\u2014 stopping at its next stopping place","fields":{'
    '"jobId":"{jobId}"},"carries":[]},{"name":"job-failed","level":"error","situation'
    '":"What stopped a job\'s work, or the settling of it (F1): `{jobId}` is the job. '
    "`error` is the failure's words, and `failureClass` its class, or null where it h"
    'as none.","message":"Job failed","fields":{"jobId":"{jobId}"},"carries":["error"'
    ',"failureClass"]},{"name":"failure-unsent","level":"error","situation":"A `job:f'
    'ail` the bus did not take (F1): `{jobId}` is the job. `error` is why, in words."'
    ',"message":"Job failure could not be reported","fields":{"jobId":"{jobId}"},"car'
    'ries":["error"]},{"name":"generation-out-of-time","level":"warn","situation":"A '
    "generation ended because it was not answered in its time (F9): `{provider}` is t"
    "he engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` "
    'in definitions/tables/client/timing.ml, in decimal digits.","message":"Aborting '
    'in-flight inference call at the timeout bound","fields":{"provider":"{provider}"'
    ',"model":"{model}","label":"{provider}:{model}","boundMs":"{boundMs}"},"carries"'
    ':[]},{"name":"piece-halved","level":"warn","situation":"A piece that is asked ab'
    "out again in halves (F6, F7): `{depth}` is how many halvings make a half, `1` fo"
    "r a half of a piece of the text, `{pieceChars}` the piece's length in code point"
    "s, and `{size}` the size its halves are cut at, in tokens, each in decimal digit"
    's. `error` is why, in words.","message":"Chunk call failed at a size-shaped boun'
    'd \\u2014 subdividing and retrying smaller","fields":{"depth":"{depth}","pieceCha'
    'rs":"{pieceChars}","nextChunkSizeTokens":"{size}"},"carries":["error"]},{"name":'
    '"piece-asked-again","level":"warn","situation":"A piece that cannot be cut small'
    "er, whose answer was cut off and which is asked about once more (F5): `{pieceCha"
    "rs}` is its length in code points, and `{pieceTokens}` its tokens (D3), each in "
    'decimal digits. `error` is why, in words.","message":"Floor-size piece truncated'
    ' \\u2014 re-rolling once before giving up","fields":{"pieceChars":"{pieceChars}",'
    '"pieceTokens":"{pieceTokens}"},"carries":["error"]},{"name":"piece-kept","level"'
    ':"warn","situation":"A piece that cannot be cut smaller, whose extraction is tak'
    "en to have missed mentions and is kept all the same (K5): `{pieceChars}` is its "
    "length in code points, `{pieceTokens}` its tokens (D3), and `{mentions}` how man"
    "y mentions it found, each in decimal digits. `error` says what was found and wha"
    't was counted.","message":"Floor-size piece still flagged as collapsed \\u2014 ac'
    'cepting its under-reported salvage and continuing","fields":{"pieceChars":"{piec'
    'eChars}","pieceTokens":"{pieceTokens}","salvaged":"{mentions}"},"carries":["erro'
    'r"]},{"name":"extraction-asked","level":"debug","situation":"An entity type of a'
    " linking job, before its first piece is asked about (K4): `{entityType}` is the "
    "type, `{textLength}` the text's length in code points, `{size}` the size its pie"
    "ces open at, `{ceiling}` the most that size may become (D7), and `{output}` the "
    'tokens an answer is given (D3, D21), each number in decimal digits.","message":"'
    'Sending entity extraction request","fields":{"entityTypes":"{entityType}","chars'
    '":"{textLength}","openingChunkSizeTokens":"{size}","ceilingChunkSizeTokens":"{ce'
    'iling}","outputBudget":"{output}"},"carries":[]},{"name":"extraction-answered","'
    'level":"debug","situation":"An extraction\'s answer, whatever is then made of it '
    "(K4): `{at}` is where its piece of the text starts, `{textLength}` the text's le"
    "ngth, `{size}` the size the piece was cut at, in tokens, `{pieceChars}` the leng"
    "th of what was asked about, the piece or a half of it, and `{items}` how many el"
    "ements the answer holds, each in decimal digits, and each length and place in co"
    'de points.","message":"Got entity extraction response","fields":{"at":"{at}","to'
    'talChars":"{textLength}","chunkSizeTokens":"{size}","pieceChars":"{pieceChars}",'
    '"items":"{items}"},"carries":[]},{"name":"count-failed","level":"warn","situatio'
    'n":"A count that failed, and so checked nothing (K6): `{pieceChars}` is the leng'
    'th of its piece in code points, in decimal digits. `error` is why, in words.","m'
    'essage":"Count-verifier call failed \\u2014 yield check skipped for this chunk","'
    'fields":{"pieceChars":"{pieceChars}"},"carries":["error"]},{"name":"count-unansw'
    'ered","level":"warn","situation":"A count whose answer answers no count, and so '
    "checked nothing (K6): `{pieceChars}` is the length of its piece in code points, "
    "and `{elements}` how many elements the answer holds, each in decimal digits, and"
    ' `{stopReason}` why the model stopped, as `unreadable` says it.","message":"Coun'
    't-verifier answer carried no count \\u2014 yield check skipped for this chunk","f'
    'ields":{"pieceChars":"{pieceChars}","stopReason":"{stopReason}","elements":"{ele'
    'ments}"},"carries":[]},{"name":"proposals-read","level":"debug","situation":"A c'
    "ommenting or a tagging job's answer, read (D8): `{motivation}` is the job's moti"
    "vation, `{proposals}` how many of the answer's elements are proposals, and `{ele"
    'ments}` how many it holds, each number in decimal digits.","message":"Read the p'
    'roposals of a reply","fields":{"motivation":"{motivation}","proposals":"{proposa'
    'ls}","elements":"{elements}"},"carries":[]},{"name":"mention-malformed","level":'
    '"debug","situation":"An element of an extraction\'s answer that is no proposal (D'
    '8). `entity` is the element, as the model answered it.","message":"Dropped malfo'
    'rmed LLM entity","fields":{},"carries":["entity"]},{"name":"mention-of-another-t'
    'ype","level":"warn","situation":"A mention of another entity type than the one a'
    "sked for (K4): `{exact}` is its text as the model quoted it, and `{entityType}` "
    'the type the model gave it.","message":"Mention dropped \\u2014 not of an entity '
    'type that was asked for","fields":{"text":"{exact}","entityType":"{entityType}"}'
    ',"carries":[]},{"name":"mention-unfound","level":"error","situation":"A mention '
    "whose text is nowhere in the resource (D8): `{exact}` is its text as the model q"
    'uoted it, and `{entityType}` its type.","message":"Entity dropped \\u2014 text no'
    't found in source","fields":{"text":"{exact}","entityType":"{entityType}"},"carr'
    'ies":[]},{"name":"proposal-unfound","level":"warn","situation":"A proposal of a '
    "highlighting, a commenting or an assessing job whose text is nowhere in the reso"
    "urce (D8): `{motivation}` is the job's motivation, and `{exact}` the text as the"
    ' model quoted it.","message":"Proposal dropped \\u2014 text not found in source",'
    '"fields":{"motivation":"{motivation}","text":"{exact}"},"carries":[]},{"name":"t'
    'ag-unfound","level":"warn","situation":"A proposal of a tagging job whose text i'
    "s nowhere in the resource (D8): `{category}` is the category asked for, and `{ex"
    'act}` the text as the model quoted it.","message":"Proposal dropped \\u2014 text '
    'not found in source","fields":{"motivation":"tagging","category":"{category}","t'
    'ext":"{exact}"},"carries":[]},{"name":"anchored-in-doubt","level":"warn","situat'
    'ion":"A span whose place may not be the one the model meant (D8): `{label}` is w'
    "hat it is, as `xynolog.detection.anchors` counts it under `detection.label` (def"
    "initions/tables/service_telemetry/telemetry.ml), `{exact}` its text as the model"
    " quoted it, and `{anchorMethod}` how its place was found, `first-of-many` or `fu"
    'zzy-match` (definitions/tables/annotations/reconcile_cases.ml).","message":"Anno'
    'tation anchored via degraded method","fields":{"label":"{label}","text":"{exact}'
    '","anchorMethod":"{anchorMethod}"},"carries":[]},{"name":"task-unknown","level":'
    '"warn","situation":"A yield job whose `task` is none of the `tasks` of definitio'
    "ns/tables/worker/generation_choices.ml, and is the instruction its prompt gives,"
    ' as it is written (Y2): `{task}` is the task.","message":"Unknown task \\u2014 us'
    'ing it verbatim as the framing instruction","fields":{"task":"{task}"},"carries"'
    ':[]},{"name":"structure-unknown","level":"warn","situation":"A yield job whose `'
    "structure` is not empty and none of the `structures` of definitions/tables/worke"
    "r/generation_choices.ml, and is what its prompt asks the document to be organize"
    'd as, as it is written (Y2): `{structure}` is the structure.","message":"Unknown'
    ' structure \\u2014 passing it through as freeform organization guidance","fields"'
    ':{"structure":"{structure}"},"carries":[]},{"name":"citation-unshown","level":"w'
    'arn","situation":"A citation of a resource the context did not show (Y4): `{reso'
    'urceId}` is the id the model wrote.","message":"Citation token references an id '
    'absent from the provided context \\u2014 dropped","fields":{"resourceId":"{resour'
    'ceId}"},"carries":[]},{"name":"citation-annotation-unshown","level":"warn","situ'
    'ation":"A citation of a resource the context showed, by an annotation it did not'
    " (Y4): `{resourceId}` is the resource, and `{annotationId}` the annotation's id "
    'as the model wrote it.","message":"Citation token references an annotation absen'
    't from the provided context \\u2014 dropped","fields":{"resourceId":"{resourceId}'
    '","annotationId":"{annotationId}"},"carries":[]},{"name":"citation-unnamed","lev'
    'el":"warn","situation":"A mark without a claim whose source the context named on'
    'ly by its id (Y4): `{resourceId}` is the source.","message":"Citation token name'
    's a source the context gave no name but its id \\u2014 dropped","fields":{"resour'
    'ceId":"{resourceId}"},"carries":[]},{"name":"citation-repeated","level":"warn","'
    'situation":"A citation that comes to the annotation another of the document\'s ci'
    "tations made, as where a claim names one source twice (Y7): `{resourceId}` is th"
    'e resource it cites.","message":"Citation token repeats a citation its claim alr'
    'eady makes \\u2014 dropped","fields":{"resourceId":"{resourceId}"},"carries":[]},'
    '{"name":"citation-passage-unread","level":"warn","situation":"A citation of an a'
    "nnotation that was not to be read when the citations were made, so that its body"
    " names the cited resource alone (Y7): `{resourceId}` is the resource, and `{anno"
    'tationId}` the annotation. `reason` is the failure\'s words.","message":"Citation'
    " names its resource and no passage \\u2014 the annotation it cites was not to be "
    'read","fields":{"resourceId":"{resourceId}","annotationId":"{annotationId}"},"ca'
    'rries":["reason"]},{"name":"extension-of-another-format","level":"warn","situati'
    'on":"A document whose `storageUri` does not end in its media type\'s `extension` '
    "(definitions/tables/media_types/registry.ml), in capital letters or small (Y5): "
    "`{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}` the documen"
    't\'s media type, and `{extension}` that extension.","message":"Storage URI extens'
    'ion does not match the generated format \\u2014 writing it as requested","fields"'
    ':{"jobId":"{jobId}","storageUri":"{storageUri}","format":"{mediaType}","expected'
    'Extension":"{extension}"},"carries":[]}]}'
)
"""protocol/specs/src/worker/messages.json, read as `WorkerMessages`."""

BUS_REPLY_BOUNDS: Final = BusReplyBounds.model_validate_json(
    '{"$comment":"How large each answer on the bus can be. A bus message is bounded b'
    "y its question: an answer whose size follows a document or a collection is read "
    "over HTTP. Every list or map an operation's reply carries is bounded by its own "
    "schema (`maxItems`, `maxProperties`), or is named here: `by` a member of the req"
    "uest (an array, so the answer is no larger than what was asked, or an integer wi"
    "th a `maximum`), named by the members it is within and its own, joined by dots; "
    "as one the operation `never` states, saying why, where its reply's schema is ano"
    "ther operation's too; or as one that `grows`, saying with what. A `grows` entry "
    "is an answer not yet bounded. Lists inside a resource's descriptor or an annotat"
    "ion are the record's, bounded by the write that made them, and are not walked. T"
    "he compiler in compiler/ holds the registry to this table both ways: a list it n"
    "ames that is gone or bounded fails, and so does a reply's list it does not name."
    '","replies":{"browse:resources-requested":{"response.resources":{"grows":"with t'
    'he knowledge base: a page whose `limit` states no maximum"}},"browse:conversatio'
    'ns-requested":{"response.conversations":{"by":"limit"}},"browse:annotation-histo'
    'ry-requested":{"response.events":{"grows":"with the annotation\'s history"}},"bro'
    'wse:events-requested":{"response.events":{"grows":"with the resource\'s history: '
    'the request\'s `limit` states no maximum"}},"browse:entity-types-requested":{"res'
    'ponse.entityTypes":{"grows":"with the knowledge base\'s entity types"}},"browse:t'
    'ag-schemas-requested":{"response.tagSchemas":{"grows":"with the knowledge base\'s'
    ' tag schemas"}},"browse:engines-requested":{"response.engines":{"grows":"with th'
    'e knowledge base\'s engines"}},"browse:profiles-requested":{"response.profiles":{'
    '"by":"dids"}},"browse:directory-requested":{"response.entries":{"grows":"with on'
    'e directory of the working tree"}},"gather:requested":{"response.semanticContext'
    '.excludedEntityTypes":{"never":"since a gather around an annotation excludes no '
    'entity type"}},"gather:resource-requested":{"response.semanticContext.excludedEn'
    'tityTypes":{"by":"options.excludeEntityTypes"}},"gather:referenced-by-requested"'
    ':{"response.referencedBy":{"by":"limit"}},"gather:limits-requested":{"response.l'
    'imits":{"grows":"with the engines the service holds a client for"}},"job:limits-'
    'requested":{"response.limits":{"grows":"with the engines the service holds a cli'
    'ent for"}},"match:limits-requested":{"response.limits":{"grows":"with the engine'
    's the service holds a client for"}},"job:status-requested":{"response.metadata.c'
    'ompletedUnits":{"grows":"with the units the job has finished"},"response.metadat'
    'a.unitCursors":{"grows":"with the units the job has begun"},"response.params.sch'
    'ema.tags":{"grows":"with the tag schema\'s tags"},"response.progress.completedIte'
    'ms":{"grows":"with the items the job has finished"},"response.progress.requestPa'
    'rams":{"grows":"with the job\'s parameters"},"response.result.byCategory":{"grows'
    '":"with the tagging job\'s categories"}},"job:list-requested":{"response.jobs":{"'
    'by":"limit"}},"job:claim":{"response.metadata.completedUnits":{"grows":"with the'
    ' units the job has finished"},"response.metadata.unitCursors":{"grows":"with the'
    ' units the job has begun"},"response.params.schema.tags":{"grows":"with the tag '
    'schema\'s tags"},"response.progress.completedItems":{"grows":"with the items the '
    'job has finished"},"response.progress.requestParams":{"grows":"with the job\'s pa'
    'rameters"}},"mark:commit":{"response.annotationIds":{"by":"annotations"}},"match'
    ':search-requested":{"response":{"by":"limit"}},"match:resources-requested":{"res'
    'ponse.resources":{"by":"limit"}}}}'
)
"""protocol/specs/src/bus/reply-bounds.json, read as `BusReplyBounds`."""

# Every table, by its file under protocol/specs/src.
SERVICE_TABLES: Final[Mapping[str, WireModel]] = MappingProxyType(
    {
        "archivist/default-entity-types.json": ARCHIVIST_DEFAULT_ENTITY_TYPES,
        "archivist/layout.json": ARCHIVIST_LAYOUT,
        "archivist/messages.json": ARCHIVIST_MESSAGES,
        "dispatcher/messages.json": DISPATCHER_MESSAGES,
        "embedding/requests.json": EMBEDDING_REQUESTS,
        "gateway/media-token.json": GATEWAY_MEDIA_TOKEN,
        "gateway/messages.json": GATEWAY_MESSAGES,
        "gateway/response-headers.json": GATEWAY_RESPONSE_HEADERS,
        "graph/schema.json": GRAPH_SCHEMA,
        "inference/provider-keys.json": INFERENCE_PROVIDER_KEYS,
        "jobs/budgets.json": JOBS_BUDGETS,
        "jobs/storage.json": JOBS_STORAGE,
        "librarian/answer-formats.json": LIBRARIAN_ANSWER_FORMATS,
        "librarian/followed.json": LIBRARIAN_FOLLOWED,
        "librarian/messages.json": LIBRARIAN_MESSAGES,
        "librarian/places.json": LIBRARIAN_PLACES,
        "service-environment/boot-refusals.json": SERVICE_ENVIRONMENT_BOOT_REFUSALS,
        "service-environment/variables.json": SERVICE_ENVIRONMENT_VARIABLES,
        "service-telemetry/log-lines.json": SERVICE_TELEMETRY_LOG_LINES,
        "service-telemetry/messages.json": SERVICE_TELEMETRY_MESSAGES,
        "service-telemetry/telemetry.json": SERVICE_TELEMETRY_TELEMETRY,
        "smelter/applied.json": SMELTER_APPLIED,
        "smelter/messages.json": SMELTER_MESSAGES,
        "steward/followed.json": STEWARD_FOLLOWED,
        "steward/rules.json": STEWARD_RULES,
        "steward/words.json": STEWARD_WORDS,
        "weaver/folded.json": WEAVER_FOLDED,
        "weaver/messages.json": WEAVER_MESSAGES,
        "worker/answer-formats.json": WORKER_ANSWER_FORMATS,
        "worker/generation-choices.json": WORKER_GENERATION_CHOICES,
        "worker/messages.json": WORKER_MESSAGES,
        "bus/reply-bounds.json": BUS_REPLY_BOUNDS,
    }
)
