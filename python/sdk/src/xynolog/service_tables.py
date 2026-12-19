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
    ServiceEnvironmentBootRefusals,
    ServiceEnvironmentVariables,
    ServiceTelemetryLogLines,
    ServiceTelemetryMessages,
    ServiceTelemetryTelemetry,
    SmelterApplied,
    SmelterMessages,
    WeaverFolded,
    WeaverMessages,
    WorkerAnswerFormats,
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
    "SERVICE_ENVIRONMENT_BOOT_REFUSALS",
    "SERVICE_ENVIRONMENT_VARIABLES",
    "SERVICE_TABLES",
    "SERVICE_TELEMETRY_LOG_LINES",
    "SERVICE_TELEMETRY_MESSAGES",
    "SERVICE_TELEMETRY_TELEMETRY",
    "SMELTER_APPLIED",
    "SMELTER_MESSAGES",
    "WEAVER_FOLDED",
    "WEAVER_MESSAGES",
    "WORKER_ANSWER_FORMATS",
    "WORKER_MESSAGES",
]

ARCHIVIST_DEFAULT_ENTITY_TYPES: Final = ArchivistDefaultEntityTypes.model_validate_json(
    '{"$comment":"The vocabulary an Archivist seeds at boot (ARCHIVIST.md \\u00a7 Boot'
    " and shutdown, step 8): each of `entityTypes` that the `__system__` stream has n"
    "ot recorded is added, in this order, as a `frame:entity-type-added` sent by the "
    "knowledge base itself (`did:web:<domain>`), before the Archivist subscribes to i"
    'ts channels; its facts are the first it publishes.","entityTypes":["Person","Org'
    'anization","Location","Event","Concept","Product","Technology","Date","Author"]}'
)
"""protocol/specs/src/archivist/default-entity-types.json, read as `ArchivistDefaultEntityTypes`."""

ARCHIVIST_LAYOUT: Final = ArchivistLayout.model_validate_json(
    '{"$comment":"Where the Archivist keeps the record on disk (ARCHIVIST.md \\u00a7 T'
    "he record on disk), as far as a reader of its files needs it: each file's tree, "
    "`root` (the working tree), `stateHome` (the state directory) or `anchoredTextDir"
    "` (the anchored-text store), and its path in that tree. A path's `{resourceId}` "
    "is the resource's id, `{uriHash}` the SHA-256 of a storage URI's UTF-8 bytes in "
    "lowercase hex, `{contentChecksum}` a content checksum, and its `{shard}` the two"
    "-level shard, `<ab>/<cd>`, of the key the file is filed by (the resource id, the"
    " URI, or the checksum), as definitions/tables/archivist/shard_cases.ml states th"
    "e arithmetic. A stream is a directory of event files, named by `eventFile`, numb"
    "ered from `first` in `digits` decimal digits, each holding at most `maxEvents` e"
    "vents, the next event opening the next file; each line of one is a stored event,"
    " compact JSON ended by a single newline, as `storedEvent` names it. A resource's"
    " view is JSON indented by two spaces, as `view.schema` names it, and so is each "
    "projection of what the `__system__` stream adds up to, as its `schema` names it,"
    " and each entry of the storage-uri index, as `storageUriIndex.schema` names it; "
    "a projection file that is absent reads as empty. An anchored-text entry is compa"
    "ct JSON, as `anchoredTextEntry.schema` names it. The stamp its entries are taken"
    " under is the file `anchoredTextStamp`: the stamp alone, as AnchoredTextStamp's "
    '`stamp` is, followed by a newline.","eventStream":{"tree":"root","path":".xynolo'
    'g/events/{shard}/{resourceId}"},"systemStream":{"tree":"root","path":".xynolog/e'
    'vents/__system__"},"eventFile":{"name":"events-{number}.jsonl","digits":6,"first'
    '":1,"maxEvents":10000},"storedEvent":{"$ref":"https://xynolog.org/protocol/Store'
    'dEventResponse.json"},"view":{"tree":"stateHome","path":"resources/{shard}/{reso'
    'urceId}.json","schema":{"$ref":"https://xynolog.org/protocol/ResourceView.json"}'
    '},"systemProjections":{"tree":"stateHome","path":"projections/__system__","files'
    '":[{"name":"entitytypes.json","schema":{"$ref":"https://xynolog.org/protocol/Ent'
    'ityTypesProjection.json"}},{"name":"tagschemas.json","schema":{"$ref":"https://x'
    'ynolog.org/protocol/TagSchemasProjection.json"}},{"name":"profiles.json","schema'
    '":{"$ref":"https://xynolog.org/protocol/ProfilesProjection.json"}}]},"storageUri'
    'Index":{"tree":"stateHome","path":"projections/storage-uri/{shard}/{uriHash}.jso'
    'n","schema":{"$ref":"https://xynolog.org/protocol/StorageUriEntry.json"}},"ancho'
    'redTextEntry":{"tree":"anchoredTextDir","path":"{shard}/{contentChecksum}.json",'
    '"schema":{"$ref":"https://xynolog.org/protocol/AnchoredTextEntry.json"}},"anchor'
    'edTextStamp":{"tree":"anchoredTextDir","path":"STAMP"}}'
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
    '":"not-a-checkout","situation":"The project file says `git.sync` is true, and gi'
    "t cannot be run in the root or says it is not inside a work tree (step 6): `{roo"
    "t}` is the document's `root`, and `{why}` git's or the system's reason, which va"
    'ries.","refusal":"The knowledge base\'s project file says git.sync is true, and {'
    "root} is not a git checkout ({why}). Make it one (git init), or set git.sync to "
    'false."},{"name":"gateway-silent","situation":"The gateway does not answer its p'
    "rotected-resource metadata (step 5): `{gateway}` is the document's `gatewayUrl`,"
    ' and `{reason}` why, which varies.","refusal":"The gateway at {gateway} did not '
    "say which knowledge base it serves (/.well-known/oauth-protected-resource): {rea"
    'son}"},{"name":"gateway-elsewhere","situation":"The gateway serves another knowl'
    "edge base than the tree (step 5): `{gateway}` is the document's `gatewayUrl`, `{"
    "served}` the `resource` its metadata names, `{root}` the document's `root`, `{tr"
    "ee}` the tree's audience (`https://<domain>`, each `:` written `/`), and `{did}`"
    ' the tree\'s DID.","refusal":"The gateway at {gateway} serves {served}, and the t'
    'ree at {root} is {tree} ({did})"}],"unsent":[{"name":"too-large","situation":"A '
    "reply whose JSON is larger than a bus message may be: `{bytes}` is its size in b"
    "ytes, and `{maxBodyBytes}` `POST /bus/emit`'s `x-xynolog-limits.maxBodyBytes` in"
    ' the gateway\'s API.","message":"The answer could not be sent: it is {bytes} byte'
    's, and a bus message may be {maxBodyBytes}"},{"name":"not-sent","situation":"Any'
    " other reply that cannot be sent, once the transport gives up: `{why}` is why, w"
    'hich varies.","message":"The answer could not be sent: {why}"}],"refusals":[{"na'
    'me":"uncited-worker","operations":["yield:create","mark:commit"],"situation":"A '
    'sender holding the worker role whose command cites no `jobId`.","message":"{chan'
    'nel} refused: a worker-role emitter must cite the job it fulfils in `jobId`"},{"'
    'name":"unassigned-job","operations":["yield:create","mark:commit"],"situation":"'
    "A command citing a job that the log of the resource it is checked against holds "
    "no `job:assigned` of, and that did not make the resource: `{jobId}` is the cited"
    ' job, and `{resourceId}` that resource.","message":"{channel} refused: cites job'
    " {jobId}, but the log of {resourceId} holds no assignment of it, and the job did"
    ' not make it"},{"name":"not-the-holder","operations":["yield:create","mark:commi'
    't"],"situation":"A command citing a job whose recorded holder is not its sender:'
    " `{jobId}` is the cited job, `{holder}` the assignment's `holder` or the sender "
    'of the `yield:created` the job made, and `{writer}` the command\'s sender.","mess'
    'age":"{channel} refused: job {jobId}\'s recorded holder is {holder}, not the writ'
    'er {writer}"},{"name":"sourceless-create","operations":["yield:create"],"situati'
    'on":"A `yield:create` that cites a job and names no `generatedFrom.resourceId`."'
    ',"message":"yield:create refused: a create citing a job must name the source res'
    'ource its job was assigned on (generatedFrom.resourceId)"},{"name":"multi-agent-'
    'create","operations":["yield:create"],"situation":"A `yield:create` whose `gener'
    'ator` is a list.","message":"yield:create refused: a multi-agent generator is no'
    't supported; derivation binds one generator to the executor"},{"name":"generator'
    '-not-executor","operations":["yield:create","mark:commit"],"situation":"A suppli'
    "ed generator that is not the command's sender: `{generator}` is the generator's "
    '`@id`, and `{executor}` the sender.","message":"{channel} refused: generator {ge'
    'nerator} is not the executor {executor}"},{"name":"executor-not-software","opera'
    'tions":["yield:create","mark:commit"],"situation":"A supplied generator from a s'
    'ender that is not software: `{executor}` is the sender.","message":"{channel} re'
    'fused: a generator was supplied, but the executor {executor} is not software"},{'
    '"name":"annotation-with-creator","operations":["mark:commit"],"situation":"An an'
    'notation that arrives with a `creator`: `{annotationId}` is its `id`.","message"'
    ':"{channel} refused: `creator` on annotation {annotationId} is derived by the kn'
    'owledge base, never sent"},{"name":"multi-agent-annotation","operations":["mark:'
    'commit"],"situation":"An annotation whose `generator` is a list: `{annotationId}'
    '` is its `id`.","message":"{channel} refused: annotation {annotationId} carries '
    'a multi-agent generator; derivation binds one generator to the executor"},{"name'
    '":"not-annotatable","operations":["mark:create-request"],"situation":"A target w'
    'hose resource\'s content cannot be annotated: `{mediaType}` is its media type.","'
    'message":"\\"{mediaType}\\" cannot be annotated"},{"name":"storage-uri-scheme","op'
    'erations":["yield:create","yield:clone-persist","yield:update","yield:clone-crea'
    'te","mark:archive","mark:unarchive"],"situation":"A storage URI that does not be'
    'gin `file://`: `{uri}` is the URI.","message":"Invalid storage URI (must start w'
    'ith file://): {uri}"},{"name":"storage-uri-outside","operations":["yield:create"'
    ',"yield:clone-persist","yield:update","yield:clone-create","mark:archive","mark:'
    'unarchive"],"situation":"A storage URI naming a place outside the working tree: '
    '`{uri}` is the URI.","message":"Invalid storage URI (must name a file inside the'
    ' working tree): {uri}"},{"name":"checksum-mismatch","operations":["yield:create"'
    ',"yield:clone-persist","yield:update","yield:clone-create"],"situation":"Content'
    " registered whose file is not the checksum expected: `{uri}` is the URI, `{expec"
    "ted}` the first 8 characters of the checksum expected, and `{actual}` the first "
    '8 of the file\'s.","message":"Checksum mismatch for {uri}: expected {expected}...'
    " but got {actual}...\\nThe file on disk differs from the recorded checksum. Has i"
    't been modified since staging?"},{"name":"unarchive-without-file","operations":['
    '"mark:unarchive"],"situation":"A `mark:unarchive` naming a storage URI with no f'
    'ile at it: `{uri}` is the URI.","message":"Cannot unarchive: file not found at {'
    'uri}"},{"name":"entity-type-not-registered","operations":["mark:update-entity-ty'
    'pes"],"situation":"Types to add that are not in the vocabulary: `{types}` is eac'
    'h that is not, in the order the command names them, joined by `, `.","message":"'
    'Entity type not registered: {types}"},{"name":"resource-not-found","operations":'
    '["browse:resource-requested","mark:create-request"],"code":"not-found","situatio'
    'n":"A resource the Archivist holds no view of, one with no events; and, for `mar'
    "k:create-request`, a target whose resource's view holds no representation, so na"
    'mes no media type to annotate.","message":"Resource not found"},{"name":"annotat'
    'ion-not-found","operations":["browse:annotation-requested","browse:annotation-hi'
    'story-requested"],"situation":"An annotation the resource\'s view does not hold."'
    ',"message":"Annotation not found"},{"name":"path-escapes","operations":["browse:'
    'directory-requested"],"situation":"A path outside the working tree.","message":"'
    'path escapes project root"},{"name":"path-not-found","operations":["browse:direc'
    'tory-requested"],"situation":"A path of the working tree that is not there.","me'
    'ssage":"path not found"},{"name":"clone-source-not-found","operations":["yield:c'
    'lone-token-requested"],"situation":"A token asked for a resource with no view.",'
    '"message":"Resource not found"},{"name":"clone-content-not-found","operations":['
    '"yield:clone-token-requested"],"situation":"A token asked for a resource whose c'
    'ontent is not in the working tree.","message":"Resource content not found"},{"na'
    'me":"invalid-token","operations":["yield:clone-resource-requested","yield:clone-'
    'create"],"situation":"A token the Archivist did not issue, or has forgotten or s'
    'pent.","message":"Invalid or expired token"},{"name":"token-expired","operations'
    '":["yield:clone-resource-requested","yield:clone-create"],"situation":"A token i'
    'ssued more than fifteen minutes before.","message":"Token expired"},{"name":"tok'
    'en-source-not-found","operations":["yield:clone-resource-requested","yield:clone'
    '-create"],"situation":"A token whose resource is no longer held.","message":"Sou'
    'rce resource not found"}],"unauthorized":{"status":401,"error":"unauthorized","p'
    'resented":"Bearer error=\\"invalid_token\\"","absent":"Bearer"},"http":[{"name":"s'
    'tream-listing-failed","method":"GET","route":"/events","status":500,"situation":'
    '"A listing of the log\'s streams that failed.","error":"stream listing failed"},{'
    '"name":"events-bad-request","method":"GET","route":"/events/{resourceId}","statu'
    's":400,"situation":"A `fromSequence` that is not an integer of at least 1 in dec'
    'imal digits, or an id that is not one.","error":"resourceId path segment and int'
    'eger fromSequence >= 1 are required"},{"name":"event-read-failed","method":"GET"'
    ',"route":"/events/{resourceId}","status":500,"situation":"A read of the stream t'
    'hat failed.","error":"event read failed"},{"name":"content-read-failed","method"'
    ':"GET","route":"/resources/{id}/content","status":500,"situation":"A file missin'
    'g from the working tree.","error":"content read failed"},{"name":"content-no-res'
    'ource","method":"GET","route":"/resources/{id}/content","status":404,"code":"res'
    'ource","situation":"No view of the resource: `{id}` is the path\'s id.","error":"'
    'Resource not found: {id}"},{"name":"content-no-representation","method":"GET","r'
    'oute":"/resources/{id}/content","status":404,"code":"representation","situation"'
    ':"A view with no storage URI: `{id}` is the path\'s id.","error":"Resource repres'
    'entation not found: no storageUri for {id}"},{"name":"jsonld-not-found","method"'
    ':"GET","route":"/resources/{id}/jsonld","status":404,"situation":"A resource wit'
    'h no events.","error":"Resource not found"},{"name":"annotations-not-found","met'
    'hod":"GET","route":"/resources/{id}/annotations","status":404,"situation":"No vi'
    'ew of the resource, or an id that is not one.","error":"Resource not found"},{"n'
    'ame":"anchored-text-read-failed","method":"GET","route":"/resources/{id}/anchore'
    'd-text","status":500,"situation":"A read of the store that failed.","error":"anc'
    'hored-text read failed"},{"name":"anchored-text-not-a-write","method":"PUT","rou'
    'te":"/resources/{id}/anchored-text","status":400,"situation":"A body that is not'
    ' an AnchoredTextWrite: `{why}` is why, which varies.","error":"The body is no An'
    'choredTextWrite: {why}"},{"name":"anchored-text-write-not-found","method":"PUT",'
    '"route":"/resources/{id}/anchored-text","status":404,"situation":"No view of the'
    ' resource, or an id that is not one.","error":"Resource not found"},{"name":"anc'
    'hored-text-stored-not-found","method":"GET","route":"/resources/{id}/anchored-te'
    'xt/stored","status":404,"situation":"No view of the resource, or an id that is n'
    'ot one.","error":"Resource not found"},{"name":"anchored-text-no-entry","method"'
    ':"GET","route":"/resources/{id}/anchored-text/stored","status":404,"situation":"'
    'No entry stored for the resource\'s content under the stamp stated.","error":"No '
    'entry is stored for this content"},{"name":"upload-unattributed","method":"POST"'
    ',"route":"/resources","status":400,"situation":"An upload without `Xynolog-Princ'
    'ipal`.","error":"Xynolog-Principal is required: the record attributes every reso'
    'urce to someone"},{"name":"upload-not-multipart","method":"POST","route":"/resou'
    'rces","status":400,"situation":"A body that is not `multipart/form-data`.","erro'
    'r":"The body is not multipart/form-data"},{"name":"upload-unsupported-media","me'
    'thod":"POST","route":"/resources","status":400,"situation":"A `format` whose med'
    'ia type is not one Xynolog knows: `{type}` is the media type.","error":"Unsuppor'
    'ted media type: {type}"},{"name":"upload-key-reused","method":"POST","route":"/r'
    'esources","status":422,"situation":"An `Idempotency-Key` whose resource was reco'
    "rded from other fields or other bytes, a copy's key sent with no clone token, or"
    ' a new resource\'s sent with one.","error":"This Idempotency-Key names a resource'
    ' recorded from other fields or other bytes"},{"name":"upload-refused","method":"'
    'POST","route":"/resources","status":500,"situation":"A record that is refused: `'
    "{refusal}` is the refusal's message, as `refusals` states it for `yield:create`,"
    ' or `yield:clone-create` with a clone token.","error":"{refusal}"}],"logged":[{"'
    'name":"not-an-event","level":"warn","situation":"A line of the log that is not a'
    "n event, found when the views are rebuilt: `{path}` is its event file's path, an"
    'd `{line}` its line number, counted from 1.","message":"The event log holds some'
    'thing that is not an event","fields":{"what":"{path} line {line} is not an event'
    '"}},{"name":"generated-not-linked","level":"warn","situation":"A generated resou'
    "rce recorded, whose link from the annotation it was generated for could not be r"
    'ecorded.","message":"A generated resource was not linked from its annotation","f'
    'ields":{}},{"name":"completion-of-another-verb","level":"warn","situation":"A `j'
    "ob:complete` whose `jobType` is not the one the stream records for the job, whic"
    'h is not recorded.","message":"job:complete of another verb than the job\'s","fie'
    'lds":{}}]}'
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
    "ld` job given parameters GenerationJobParams does not name (check 4): `{params}`"
    ' is each, in the order the job gives them, joined by `, `.","message":"a yield j'
    'ob takes no parameter {params}"},{"name":"not-a-worker","operation":"job:claim",'
    '"code":"unauthorized","situation":"A `job:claim` whose `_roles` does not hold th'
    'e worker role, checked before the queue is consulted.","message":"job:claim refu'
    'sed: the caller is not a worker for this knowledge base"},{"name":"none-pending"'
    ',"operation":"job:claim","code":"none-pending","situation":"A `job:claim` from a'
    ' worker that no pending job matches: a decline, not an error.","message":"No pen'
    'ding job matches the claim"},{"name":"claim-without-user","operation":"job:claim'
    '","situation":"A `job:claim` from a worker with no `_userId`, checked after the '
    "transition, which leaves the job `running`. The gateway stamps `_userId` on ever"
    "y frame it accepts, so only a frame that reached the bus around it is refused so"
    '.","message":"job:claim missing _userId (gateway injection)"},{"name":"job-not-f'
    'ound","operation":"job:status-requested","situation":"A `job:status-requested` n'
    "aming a job the queue holds no record of: never created, or deleted by retention"
    '.","message":"Job not found"}],"errors":[{"name":"presumed-dead","situation":"Th'
    "e dead-worker sweep's, for a running job with no write for `staleRunningMs`: `{m"
    "inutes}` is `staleRunningMs` divided by 60000, as the shortest decimal that read"
    's back as that number, with no `.0` when it is whole.","error":"worker presumed '
    'dead \\u2014 no progress within {minutes} minutes","failureClass":"transient"}]}'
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
    "`claims`, with `{domain}` the domain the gateway's document names and `{resource"
    "Id}` the resource it was asked for, and `iat`, the second it was minted, and `ex"
    "p`, `lifetimeSeconds` later. The gateway accepts one with no leeway on `exp`, wh"
    "ose `purpose`, `iss` and `sub` are these, and `sub` the resource the path names;"
    " anything else is refused (definitions/tables/gateway/messages.ml, `refused-medi"
    'a-token`), and anywhere else a media token is no credential.","header":{"alg":"H'
    'S256","typ":"JWT"},"claims":{"purpose":"media","iss":"{domain}","sub":"{resource'
    'Id}"},"lifetimeSeconds":300}'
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
    "` does not accept: expired, of another knowledge base, of another resource, or n"
    'ot one.","error":"Invalid media token"},{"name":"refusal-rate","status":429,"cod'
    'e":"refusal-rate","situation":"Any of the 401s above, once the refusals its hold'
    'er has had have used their allowance.","error":"The credential was refused, and '
    'its holder\'s refused requests have used their allowance"},{"name":"not-json","st'
    'atus":400,"situation":"An operation whose body is JSON, given one that is not.",'
    '"error":"The body is not JSON"},{"name":"no-idempotency-key","status":400,"situa'
    'tion":"An operation that requires an `Idempotency-Key`, asked without one.","err'
    'or":"The request carries no Idempotency-Key"},{"name":"idempotency-key-not-text"'
    ',"status":400,"situation":"An `Idempotency-Key` with a character that is not vis'
    'ible ASCII.","error":"The Idempotency-Key is not text: only visible ASCII charac'
    'ters"},{"name":"idempotency-key-length","status":400,"situation":"An `Idempotenc'
    "y-Key` shorter or longer than its parameter allows: `{minLength}` and `{maxLengt"
    'h}` are its schema\'s.","error":"The Idempotency-Key must be {minLength} to {maxL'
    'ength} characters"},{"name":"unknown-channel","status":400,"situation":"An emit '
    "on a channel the bus registry does not register: `{channel}` is the one it named"
    '.","error":"Unknown channel: {channel}"},{"name":"not-emitted","status":400,"sit'
    'uation":"An emit on a channel no principal may emit through the gateway: one tha'
    "t never leaves a process, or one the gateway publishes itself (the bus registry'"
    's `mayEmit`). `{channel}` is the one it named.","error":"{channel} is not emitte'
    'd through the gateway"},{"name":"emit-forbidden","status":403,"situation":"An em'
    "it on a channel only a principal holding a role may emit, by one whose token doe"
    "s not carry it (the bus registry's `mayEmit`): `{channel}` is the channel, and `"
    '{role}` the role.","error":"Only a principal holding {role} may emit {channel}"}'
    ',{"name":"invalid-payload","status":400,"situation":"An emit whose payload its c'
    "hannel's schema refuses: `{channel}` is the channel, and `{problems}` each refus"
    'al, as `<the member\'s JSON Pointer, or root>: <the refusal>`, joined by `; `.","'
    'error":"Invalid payload for {channel}: {problems}"},{"name":"correlation-without'
    '-client","status":400,"situation":"An emit that carries a `correlationId` and no'
    ' `clientId`: `{channel}` is its channel.","error":"clientId is required to emit '
    '{channel} with a correlationId"},{"name":"no-subscription","status":400,"situati'
    'on":"A subscription with no global channel and no scoped entry.","error":"At lea'
    'st one global channel or scoped entry is required"},{"name":"duplicate-scope","s'
    'tatus":400,"situation":"A subscription whose `scoped` names one scope twice: `{s'
    'cope}` is that scope.","error":"duplicate scope \\"{scope}\\" in matrix"},{"name":'
    '"not-found","status":404,"situation":"A path the gateway does not serve, or a me'
    'thod a path it serves does not take.","error":"Not found"},{"name":"resource-not'
    '-found","status":404,"situation":"A resource the knowledge base does not hold: a'
    "n `{id}` that is no ResourceId, one the Archivist holds no view of, or one whose"
    ' bytes the Archivist answers it does not hold the resource of.","error":"Resourc'
    'e not found"},{"name":"representation-not-found","status":404,"situation":"A res'
    "ource the knowledge base holds, whose bytes the Archivist answers it does not ho"
    'ld.","error":"Resource representation not found"},{"name":"correlation-claimed",'
    '"status":409,"situation":"An emit whose `correlationId` another client has claim'
    'ed: `{correlationId}` is it.","error":"correlationId {correlationId} is already '
    'claimed"},{"name":"too-large","status":413,"situation":"A body larger than its o'
    'peration\'s `maxBodyBytes`, which `{maxBodyBytes}` is.","error":"The body is larg'
    'er than {maxBodyBytes} bytes, this operation\'s maxBodyBytes"},{"name":"idempoten'
    'cy-key-reused","status":422,"code":"unprocessable","situation":"An emit sent aga'
    'in under its `Idempotency-Key` with another body.","error":"This Idempotency-Key'
    ' was first sent with another body"},{"name":"emit-rate","status":429,"code":"emi'
    't-rate","situation":"An emit past its principal\'s emit-rate bucket.","error":"Th'
    'is principal\'s emits have used its bucket"},{"name":"unanswered-requests","statu'
    's":429,"code":"unanswered-requests","situation":"A request on the bus past its c'
    'lient\'s unanswered requests: `{max}` is the most it may hold.","error":"client h'
    'as {max} unanswered requests; retry when one settles"},{"name":"streams","status'
    '":429,"code":"streams","situation":"A subscription past the streams its principa'
    'l may hold.","error":"This principal holds as many streams as it may"},{"name":"'
    'internal","status":500,"situation":"A fault of the gateway\'s own; its log says w'
    'hat.","error":"Internal server error"},{"name":"content-store-unavailable","stat'
    'us":503,"situation":"A read or an upload the Archivist did not answer as its API'
    " states: it could not be reached, it did not answer in time, it refused the gate"
    "way, or it answered what its API does not; or the gateway could not get its own "
    'service token to ask it with.","error":"Content store unavailable"},{"name":"pla'
    'ne-unavailable","status":503,"situation":"An emit, or anything that reads or wri'
    "tes a table the replicas share, while the signal plane's broker is not connected"
    '.","error":"The signal plane is unavailable: its broker is not connected"},{"nam'
    'e":"capacity","status":503,"code":"capacity","situation":"A subscription past th'
    'e queued bytes the gateway can hold.","error":"The gateway holds as many queued '
    'bytes as it can"}],"failures":[{"name":"peer-unavailable","code":"peer-unavailab'
    'le","situation":"A request on the bus that no subscriber answers: `{channel}` is'
    ' the request\'s channel. Its payload carries no stamp.","message":"No subscriber '
    'for {channel}: the service that answers it is not connected"}],"challenges":{"no'
    'Credential":"Bearer resource_metadata=\\"{origin}/.well-known/oauth-protected-res'
    'ource\\"","refused":"Bearer error=\\"invalid_token\\", resource_metadata=\\"{origin}'
    '/.well-known/oauth-protected-resource\\""}}'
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
    "dec_cases.ml says of a row. A link's target the graph has not been given yet is "
    "a stub: a node holding its key and the marker, `true`, and nothing else. It is n"
    "ot a resource the graph holds: no read answers it, lists it, counts it or follow"
    "s it. Storing the resource fills it in, and the marker goes. A store makes what "
    "else it likes of its own, such as a second label or an index; no reader reads it"
    '.","nodes":{"resource":{"label":"Resource","row":"resourceStored","key":"id","lo'
    'okups":["name","entityTypes"]},"annotation":{"label":"Annotation","row":"annotat'
    'ionStored","key":"id","lookups":["resourceId"]},"entityType":{"label":"EntityTyp'
    'e","key":"name","lookups":[]}},"relationships":{"belongsTo":{"type":"BELONGS_TO"'
    ',"from":"annotation","to":"resource","says":"The resource the annotation is on, '
    'the one its row\'s `resourceId` names. An annotation has one."},"references":{"ty'
    'pe":"REFERENCES","from":"annotation","to":"resource","says":"The resource the an'
    "notation links to, the one its row's `source` names, held or a stub. An annotati"
    'on has one where its row has a `source`, and none where it has not."},"taggedAs"'
    ':{"type":"TAGGED_AS","from":"annotation","to":"entityType","says":"One of the an'
    "notation's entity tags, the entity type of that name. An annotation has one to e"
    'ach of its tags."}},"stub":{"node":"resource","marker":"stub"}}'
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
    '{"$comment":"The retry budget of each job type (JOBS.md \\u00a7 The record): the '
    "`maxRetries` the dispatcher writes into a new job's record, by its type. One row"
    " for each JobType. Whether a failed attempt is retried within the budget is defi"
    'nitions/tables/jobs/retry_cases.ml\'s.","budgets":[{"jobType":"mark","maxRetries"'
    ':1},{"jobType":"yield","maxRetries":0}]}'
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
    "ueue decides retries); the bucket keeps one revision per key. The dispatcher cre"
    "ates the stream, the consumer and the bucket when they are missing and never upd"
    "ates them, so a changed setting takes effect only on a broker that has not seen "
    'them.","stream":{"name":"JOBS","subjectRoot":"jobs"},"consumer":{"durableName":"'
    'dispatcher-leases"},"bucket":{"name":"jobs","record":"JobRecord"}}'
)
"""protocol/specs/src/jobs/storage.json, read as `JobsStorage`."""

LIBRARIAN_ANSWER_FORMATS: Final = LibrarianAnswerFormats.model_validate_json(
    '{"$comment":"What the Librarian asks a model to answer in (LIBRARIAN.md \\u00a7 T'
    "he prompts): the JSON Schema of one element of the array a prompt asks for. `for"
    "mats` has one row for each prompt definitions/tables/librarian/prompt_cases.ml's"
    " `elements` names, named by it. Each `element` is the schema `elements` names fo"
    "r its prompt (librarian/elements/) without its `$schema` and `$id`: a provider i"
    "s handed the schema's body, and nothing that names it, written as it is here, me"
    'mber for member.","formats":[{"name":"score","about":"A score: a candidate\'s num'
    'ber as `candidate`, and how well it answers the reference as `score`.","element"'
    ':{"type":"object","properties":{"candidate":{"type":"number"},"score":{"type":"n'
    'umber"}},"required":["candidate","score"],"additionalProperties":false}},{"name"'
    ':"reference-suggestions","about":"A suggestion of what to look at next for a ref'
    'erence, as `suggestion`.","element":{"type":"object","properties":{"suggestion":'
    '{"type":"string"}},"required":["suggestion"],"additionalProperties":false}}]}'
)
"""protocol/specs/src/librarian/answer-formats.json, read as `LibrarianAnswerFormats`."""

LIBRARIAN_FOLLOWED: Final = LibrarianFollowed.model_validate_json(
    '{"$comment":"The signals a Librarian follows (LIBRARIAN.md \\u00a7 What it answer'
    "s, \\u00a7 The two waits). Following a signal is naming its channel on the Librar"
    "ian's stream and noting each frame of it the moment it is delivered, behind no r"
    "equest, as how far another service's store has got for a resource; a signal whos"
    "e payload is not its channel's is logged and passed by. `signals` is each channe"
    "l it follows, a channel of definitions/tables/bus/registry.ml, and none is a rec"
    'orded event. It follows no other.","signals":["weave:applied","smelt:settled"]}'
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
    "is a value found in the document. `logged` is each such message of its own it lo"
    "gs, at its `level`, with the facts named in `fields`, each of the form given, an"
    "d the facts named in `carries` beside them. What other services log too is state"
    "d once for all of them: `confirmed` in definitions/tables/service_telemetry/mess"
    "ages.ml, and what a driver of a model and a limits answer log in definitions/tab"
    'les/worker/messages.ml.","boot":[{"name":"unnamed","situation":"Started without '
    '`--config <path>` or `--config=<path>` naming a path.","bootRefusal":"unnamed"},'
    '{"name":"unreadable","situation":"The path names no file the service can read.",'
    '"bootRefusal":"unreadable"},{"name":"not-json","situation":"The file is not JSON'
    '.","bootRefusal":"not-json"},{"name":"invalid","situation":"The document is not '
    'a LibrarianConfig.","bootRefusal":"invalid"},{"name":"graph-in-memory","situatio'
    'n":"A graph whose `type` is `memory`.","refusal":"graph.type is memory: a graph '
    'held in the librarian\'s own memory is not the graph the Weaver writes"},{"name":'
    '"vectors-in-memory","situation":"A vector index whose `type` is `memory`.","refu'
    'sal":"vectors.type is memory: an index held in the librarian\'s own memory is not'
    ' the index the Smelter writes"},{"name":"settle-too-long","situation":"A `gather'
    ".settleTimeoutMs` that, with the milliseconds a gather can wait for the graph (L"
    "IBRARIAN.md \\u00a7 The knowledge graph), is not less than `heldJobStallMs` of de"
    "finitions/tables/client/timing.ml: `{heldJobStallMs}` is that, `{graphWaitMs}` t"
    "he wait for the graph, and `{bound}` the first less the second, each in decimal "
    'digits.","refusal":"gather.settleTimeoutMs must be less than {bound}: with the {'
    "graphWaitMs} milliseconds a gather can wait for the graph, it is to end before a"
    ' held job is called stalled (heldJobStallMs, {heldJobStallMs})"},{"name":"servic'
    'e-account-unset","situation":"`XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_S'
    "ECRET` is unset or empty: `{variable}` is the first of the two that is, in that "
    'order.","refusal":"{variable} is not set in the librarian\'s environment: a libra'
    'rian signs in as a service account"},{"name":"secret-unset","situation":"A membe'
    "r of the document names a variable that is unset or empty: `{member}` is that me"
    "mber, `graph.passwordEnv`, `embedding.apiKeyEnv`, `vectors.tokenEnv`, `matcher.a"
    'piKeyEnv` or `gatherer.apiKeyEnv`.","refusal":"{member} names a variable that is'
    ' not set in the librarian\'s environment"},{"name":"api-key-unnamed","situation":'
    '"An actor whose provider always takes a key (definitions/tables/inference/provid'
    "er_keys.ml) names no variable for one by its `apiKeyEnv`: `{actor}` is the actor"
    ", `matcher` or `gatherer`, `{provider}` its provider, and `{refused}` definition"
    's/tables/worker/messages.ml\'s `factory` row `key-required`.","refusal":"{actor}.'
    'apiKeyEnv is not stated, and {actor}.engine.provider is {provider}: {refused}"},'
    '{"name":"catalogue-refused","situation":"An actor whose client is made with what'
    " the model catalogue says of its model, where the file `modelCatalogue` names ca"
    "nnot be read or states nothing of the model: `{catalogue}` is `modelCatalogue`, "
    "`{actor}` the actor, `matcher` or `gatherer`, and `{refused}` definitions/tables"
    "/worker/messages.ml's `factory` row `catalogue-unreadable` or `catalogue-lacks-m"
    'odel`.","refusal":"modelCatalogue names {catalogue}, which does not serve the {a'
    'ctor}: {refused}"},{"name":"provider-unmade","situation":"An actor of a provider'
    " the implementation makes no client of: `{actor}` is the actor, `matcher` or `ga"
    "therer`, `{provider}` its provider, and `{refused}` definitions/tables/worker/me"
    'ssages.ml\'s `factory` row `not-made`.","refusal":"{actor}.engine.provider is {pr'
    'ovider}: {refused}"}],"logged":[{"name":"request-malformed","level":"error","sit'
    'uation":"A request whose payload is not its channel\'s (LIBRARIAN.md \\u00a7 What '
    "it answers), answered or not: `{channel}` is the channel, and `{fault}` the fram"
    'e\'s first fault, in the words of definitions/tables/client/fault_words.ml.","mes'
    'sage":"A request that is not its channel\'s was not handled","fields":{"channel":'
    '"{channel}","fault":"{fault}"},"carries":[]},{"name":"signal-malformed","level":'
    '"error","situation":"A signal it follows (definitions/tables/librarian/followed.'
    "ml) whose payload is not its channel's: `{channel}` is the channel, and `{fault}"
    "` the frame's first fault, in the words of definitions/tables/client/fault_words"
    '.ml.","message":"A signal that is not its channel\'s was passed by","fields":{"ch'
    'annel":"{channel}","fault":"{fault}"},"carries":[]},{"name":"view-unread","level'
    '":"warn","situation":"A view that only adds to an answer and cannot be read (LIB'
    "RARIAN.md \\u00a7 What a failed read does): `{resourceId}` is the resource it is "
    'the view of. `error` says why.","message":"A resource\'s view could not be read: '
    'the answer is made without it","fields":{"resourceId":"{resourceId}"},"carries":'
    '["error"]},{"name":"profiles-unread","level":"warn","situation":"A reply whose p'
    "rincipals are to be named, where the profiles of those it mentions cannot be rea"
    'd (LIBRARIAN.md \\u00a7 Names). `error` says why.","message":"Profiles projection'
    ' unreadable: this reply names no one","fields":{},"carries":["error"]},{"name":"'
    'neighbours-from-views","level":"info","situation":"A reference search (LIBRARIAN'
    ".md \\u00a7 Reference search) that had neighbours the graph does not hold, or cou"
    "ld not read, and the views do, so that each is described from its view: `{count}"
    '` is how many, in decimal digits.","message":"[graph lag] neighborhood candidate'
    's hydrated from view","fields":{"count":"{count}"},"carries":[]},{"name":"vector'
    '-hits-from-views","level":"info","situation":"A reference search (LIBRARIAN.md \\'
    "u00a7 Reference search) that had resources the vector index answered the graph d"
    "oes not hold, or could not read, and the views do, so that each is described fro"
    'm its view: `{count}` is how many, in decimal digits.","message":"[graph lag] se'
    'mantic candidates hydrated from view","fields":{"count":"{count}"},"carries":[]}'
    ',{"name":"text-hits-from-views","level":"info","situation":"A text search answer'
    "ed by meaning (LIBRARIAN.md \\u00a7 Text search) that had resources on its page t"
    "he graph does not hold, or could not read, and the views do, so that each is des"
    'cribed from its view: `{count}` is how many, in decimal digits.","message":"[gra'
    'ph lag] text search hits hydrated from view","fields":{"count":"{count}"},"carri'
    'es":[]},{"name":"text-scores","level":"debug","situation":"A text search the vec'
    "tor index answered (LIBRARIAN.md \\u00a7 Text search): `{chunkHits}` is how many "
    "chunks it answered, `{resources}` how many resources they are of, and `{aboveFlo"
    "or}` and `{belowFloor}` how many of those are kept and are not, each in decimal "
    "digits. `topScore` and `bottomScore` are the highest and the lowest score of tho"
    "se resources, each null where there are none, and `floor` the semantic floor: th"
    'ree numbers.","message":"Semantic score distribution of a text search","fields":'
    '{"chunkHits":"{chunkHits}","resources":"{resources}","aboveFloor":"{aboveFloor}"'
    ',"belowFloor":"{belowFloor}"},"carries":["topScore","bottomScore","floor"]},{"na'
    'me":"text-unanswered-by-meaning","level":"warn","situation":"A text search whose'
    " embedding or whose read of the vector index failed (LIBRARIAN.md \\u00a7 Text se"
    'arch). `reason` says why.","message":"A text search could not be answered by mea'
    'ning, and is answered as finding nothing","fields":{},"carries":["reason"]},{"na'
    'me":"graph-behind","level":"warn","situation":"A gather of a resource the views '
    "hold, and the graph did not come to hold within the wait for it (LIBRARIAN.md \\u"
    "00a7 The two waits): `{resourceId}` is the resource, and `{lastSequence}` the se"
    'quence number its view states, in decimal digits.","message":"Gather degraded: t'
    'he graph did not come to hold a resource its view holds","fields":{"resourceId":'
    '"{resourceId}","lastSequence":"{lastSequence}"},"carries":[]},{"name":"index-uns'
    'ettled","level":"warn","situation":"A gather of a resource whose bytes the Smelt'
    "er decided nothing of within the settle bound (LIBRARIAN.md \\u00a7 The two waits"
    '): `{resourceId}` is the resource.","message":"Gather degraded: no similar passa'
    'ges, the vector index did not settle within the bound","fields":{"resourceId":"{'
    'resourceId}"},"carries":[]},{"name":"citations-sought","level":"debug","situatio'
    'n":"A request for what refers to a resource, before anything is read (LIBRARIAN.'
    "md \\u00a7 What refers to a resource): `{resourceId}` is the resource, and `{moti"
    'vation}` the motivation the request names, or `all` where it names none.","messa'
    'ge":"Looking for annotations referencing resource","fields":{"resourceId":"{reso'
    'urceId}","motivation":"{motivation}"},"carries":[]},{"name":"citing-from-view","'
    'level":"info","situation":"A resource a page\'s annotations are on (LIBRARIAN.md '
    "\\u00a7 What refers to a resource) that the graph does not hold, or could not rea"
    'd, and the views do: `{resourceId}` is the resource.","message":"A citing resour'
    'ce was read from its view: the graph does not hold it","fields":{"resourceId":"{'
    'resourceId}"},"carries":[]},{"name":"citing-undescribed","level":"warn","situati'
    'on":"A resource a page\'s annotations are on that neither the graph nor a view th'
    "at can be read describes, so that its entries state no name (LIBRARIAN.md \\u00a7"
    " What refers to a resource): `{resourceId}` is the resource. Where its view coul"
    'd not be read, `view-unread` is logged too.","message":"Referenced resource not '
    'found in graph or view","fields":{"resourceId":"{resourceId}"},"carries":[]}]}'
)
"""protocol/specs/src/librarian/messages.json, read as `LibrarianMessages`."""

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
    'ame the supervisor records each life under, in SUPERVISE_EVENTS."}]}'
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
    '","content.put","content.get","content.get_anchored_text"],"weaver":["bus"],"sme'
    'lter":["bus"],"librarian":["bus","content.get_anchored_text"]},"resource":[{"key'
    '":"service.name","services":["archivist","dispatcher","gateway","librarian","sme'
    'lter","weaver","worker"],"meaning":"The service\'s name: what `OTEL_SERVICE_NAME`'
    ' says, or, when it is unset, `default` with `{service}` the service\'s name.","de'
    'fault":"xynolog-{service}"},{"key":"service.version","services":["archivist","di'
    'spatcher","gateway","librarian","smelter","weaver","worker"],"meaning":"The vers'
    'ion of Xynolog the service was built as."},{"key":"xynolog.kb","services":["gate'
    'way","dispatcher","archivist","librarian","smelter","weaver"],"meaning":"The DID'
    " of the knowledge base the service serves: `kb_did` of its document's `kb.domain"
    "`, or, for the Archivist, which reads what the knowledge base says of itself fro"
    "m its tree, of the `site.domain` its committed `.xynolog/config.yaml` names. A s"
    "ervice that serves several knowledge bases names none in its resource, and carri"
    "es `xynolog.kb` instead on each span and data point of its own rows that list it"
    ': the DID of the knowledge base whose job the work was."}],"spans":[{"name":"bus'
    '.dispatch:{channel}","services":["gateway"],"kind":"server","when":"traffic","me'
    'aning":"An emit the gateway accepted, in the caller\'s trace when the request car'
    'ried one.","attributes":[{"key":"bus.channel"}]},{"name":"sse.deliver:{channel}"'
    ',"services":["gateway"],"kind":"producer","when":"traffic","meaning":"A correlat'
    'ed reply written to the stream of the client whose request it answers.","attribu'
    'tes":[{"key":"bus.channel"},{"key":"bus.cid"},{"key":"bus.scope","only":"on a re'
    'ply in a resource scope"}]},{"name":"content.get.server","services":["gateway"],'
    '"kind":"server","when":"traffic","meaning":"A read of a resource\'s bytes.","attr'
    'ibutes":[{"key":"resource.id"}]},{"name":"content.put.server","services":["gatew'
    'ay"],"kind":"server","when":"traffic","meaning":"An upload.","attributes":[]},{"'
    'name":"archivist.resources.record","services":["gateway"],"kind":"client","when"'
    ':"traffic","meaning":"An upload forwarded to the Archivist.","attributes":[{"key'
    '":"peer.service","values":["archivist"]}]},{"name":"archivist.resources.describe'
    '","services":["gateway"],"kind":"client","when":"traffic","meaning":"A JSON-LD d'
    'escription asked of the Archivist.","attributes":[{"key":"peer.service","values"'
    ':["archivist"]}]},{"name":"archivist.resources.annotations","services":["gateway'
    '"],"kind":"client","when":"traffic","meaning":"A resource\'s annotations asked of'
    ' the Archivist.","attributes":[{"key":"peer.service","values":["archivist"]}]},{'
    '"name":"archivist.resources.anchored_text","services":["gateway"],"kind":"client'
    '","when":"traffic","meaning":"A resource\'s anchored text asked of the Archivist.'
    '","attributes":[{"key":"peer.service","values":["archivist"]}]},{"name":"archivi'
    'st.content.get","services":["gateway"],"kind":"client","when":"traffic","meaning'
    '":"Bytes read from the Archivist.","attributes":[{"key":"peer.service","values":'
    '["archivist"]}]},{"name":"archivist.events.replay","services":["gateway"],"kind"'
    ':"client","when":"traffic","meaning":"A scope\'s persisted events read from the A'
    'rchivist for a replay.","attributes":[{"key":"peer.service","values":["archivist'
    '"]}]},{"name":"job:{jobType}","services":["worker"],"kind":"consumer","when":"tr'
    'affic","meaning":"A job a worker held, from the claim that handed it over to its'
    ' conclusion.","attributes":[{"key":"job.type","values":["mark","yield"]},{"key":'
    '"job.motivation","only":"on a mark job","values":["highlighting","commenting","a'
    'ssessing","linking","tagging"]},{"key":"job.id"},{"key":"resource.id"},{"key":"x'
    'ynolog.kb"}]},{"name":"detection:prepare","services":["worker"],"kind":"internal'
    '","when":"traffic","meaning":"A mark job\'s reading of its resource: the descript'
    'ion\'s media type, and the text read by it.","attributes":[{"key":"resource.id"},'
    '{"key":"media.type"},{"key":"xynolog.kb"}]},{"name":"inference:structured","serv'
    'ices":["worker"],"kind":"internal","when":"traffic","meaning":"One generation a '
    "worker asked of its provider for an array of objects, from the request to its an"
    'swer or its time bound.","attributes":[{"key":"inference.provider","values":["an'
    'thropic","google","llamacpp","ollama","openai","together","vllm"]},{"key":"infer'
    'ence.model"},{"key":"inference.max_tokens"},{"key":"xynolog.kb"}]},{"name":"infe'
    'rence:text","services":["worker"],"kind":"internal","when":"traffic","meaning":"'
    "One generation a worker asked of its provider for text, from the request to its "
    'answer or its time bound.","attributes":[{"key":"inference.provider","values":["'
    'anthropic","google","llamacpp","ollama","openai","together","vllm"]},{"key":"inf'
    'erence.model"},{"key":"inference.max_tokens"},{"key":"xynolog.kb"}]}],"metrics":'
    '[{"name":"xynolog.bus.emit","services":["gateway"],"instrument":"counter","when"'
    ':"traffic","meaning":"Emits the gateway accepted.","attributes":[{"key":"bus.cha'
    'nnel"},{"key":"bus.scope","only":"on an emit in a resource scope"}]},{"name":"xy'
    'nolog.bus.reply.suppressed","services":["gateway"],"instrument":"counter","when"'
    ':"traffic","meaning":"Correlated replies withheld from a subscriber that did not'
    ' ask for them.","attributes":[{"key":"bus.channel"}]},{"name":"xynolog.bus.resum'
    'e_gap","services":["gateway"],"instrument":"counter","when":"traffic","meaning":'
    '"Resumes answered with a gap, by the gap\'s reason.","attributes":[{"key":"bus.re'
    'sume_gap.reason"}]},{"name":"xynolog.bus.unanswerable","services":["gateway"],"i'
    'nstrument":"counter","when":"traffic","planes":["in-process"],"meaning":"Request'
    "s no participant could answer; only a plane that can count subscribers counts th"
    'em.","attributes":[{"key":"bus.channel"}]},{"name":"xynolog.sse.subscribers","se'
    'rvices":["gateway"],"instrument":"up-down counter","when":"traffic","meaning":"O'
    'pen bus streams.","attributes":[]},{"name":"xynolog.gateway.refused","services":'
    '["gateway"],"instrument":"counter","when":"traffic","meaning":"Requests a limit '
    "refused \\u2014 a principal's streams or emit bucket, a client's unanswered reque"
    "sts, the process's queued bytes, the requests a holder has had refused \\u2014 an"
    'd connections closed at its connection cap.","attributes":[{"key":"refused.reaso'
    'n","values":["streams","emit-rate","unanswered-requests","capacity","refusal-rat'
    'e","connections"]}]},{"name":"xynolog.gateway.unauthenticated","services":["gate'
    'way"],"instrument":"counter","when":"traffic","meaning":"Requests answered 401, '
    'by why: no bearer token, a bearer token refused, a media token refused.","attrib'
    'utes":[{"key":"unauthenticated.reason","values":["missing_token","invalid_token"'
    ',"invalid_media_token"]}]},{"name":"xynolog.bus.correlation.size","services":["g'
    'ateway"],"instrument":"gauge","when":"export","meaning":"Outstanding request cla'
    'ims, and the cap on them.","attributes":[{"key":"correlation.kind","values":["cl'
    'aims","claims_max"]}]},{"name":"xynolog.process.start_time","services":["gateway'
    '","dispatcher","archivist","worker","weaver","smelter","librarian"],"instrument"'
    ':"gauge","when":"export","meaning":"When the process started.","attributes":[]},'
    '{"name":"xynolog.runtime.event_loop.lag","services":["gateway","dispatcher","arc'
    'hivist","worker","weaver","smelter","librarian"],"instrument":"gauge","when":"ex'
    'port","meaning":"Time the process could not serve anything, over the last export'
    ' interval.","attributes":[{"key":"lag.stat","values":["mean","p99","max"]}]},{"n'
    'ame":"xynolog.runtime.heap","services":["gateway","dispatcher","archivist","work'
    'er","weaver","smelter","librarian"],"instrument":"gauge","when":"export","meanin'
    'g":"Memory in use, allocated, allowed, and resident.","attributes":[{"key":"heap'
    '.stat","values":["used","total","limit","rss"]}]},{"name":"xynolog.process.resta'
    'rts","services":["gateway","dispatcher","archivist","worker","weaver","smelter",'
    '"librarian"],"instrument":"gauge","when":"supervised","meaning":"Lives the super'
    'visor recorded, less one.","attributes":[]},{"name":"xynolog.process.abnormal_ex'
    'it","services":["gateway","dispatcher","archivist","worker","weaver","smelter","'
    'librarian"],"instrument":"counter","when":"fatal","meaning":"A fatal error, just'
    ' before the process exits.","attributes":[{"key":"reason","values":["uncaughtExc'
    'eption","unhandledRejection"]}]},{"name":"xynolog.job.queue.size","services":["d'
    'ispatcher"],"instrument":"gauge","when":"export","meaning":"The jobs in the queu'
    'e, by status.","attributes":[{"key":"job.status","values":["pending","running","'
    'complete","failed","cancelled"]}]},{"name":"xynolog.vector.index.size","services'
    '":["smelter"],"instrument":"gauge","when":"export","meaning":"Points the vector '
    'index holds, of resources and of annotations together.","attributes":[]},{"name"'
    ':"xynolog.archivist.fact_pump.depth","services":["archivist"],"instrument":"gaug'
    'e","when":"export","meaning":"Events appended to the record and not yet publishe'
    "d on the bus. Zero at rest; a rising floor means publishing is behind its transp"
    'ort.","attributes":[]},{"name":"xynolog.git.duration","services":["archivist"],"'
    'instrument":"histogram","when":"traffic","meaning":"How long each git command th'
    'e staging driver ran took, in milliseconds, the failing ones too.","attributes":'
    '[{"key":"git.command","values":["add","rm","rev-parse"]}]},{"name":"xynolog.git.'
    'staging.failures","services":["archivist"],"instrument":"counter","when":"traffi'
    'c","meaning":"Staging degradations: changes recorded and not staged, by why.","a'
    'ttributes":[{"key":"reason","values":["index-lock","other"]}]},{"name":"xynolog.'
    'job.outcome","services":["worker"],"instrument":"counter","when":"traffic","mean'
    'ing":"The jobs a worker concluded, by how.","attributes":[{"key":"job.type","val'
    'ues":["mark","yield"]},{"key":"job.motivation","only":"on a mark job","values":['
    '"highlighting","commenting","assessing","linking","tagging"]},{"key":"job.outcom'
    'e","values":["completed","failed","cancelled"]},{"key":"xynolog.kb"}]},{"name":"'
    'xynolog.job.duration","services":["worker"],"instrument":"histogram","when":"tra'
    'ffic","meaning":"How long a worker held a job, in milliseconds.","attributes":[{'
    '"key":"job.type","values":["mark","yield"]},{"key":"job.motivation","only":"on a'
    ' mark job","values":["highlighting","commenting","assessing","linking","tagging"'
    ']},{"key":"job.outcome","values":["completed","failed","cancelled"]},{"key":"xyn'
    'olog.kb"}]},{"name":"xynolog.inference.calls","services":["worker","librarian"],'
    '"instrument":"counter","when":"traffic","meaning":"The generations a service ask'
    'ed of its providers, by how each ended.","attributes":[{"key":"inference.provide'
    'r","values":["anthropic","google","llamacpp","ollama","openai","together","vllm"'
    ']},{"key":"inference.model"},{"key":"inference.outcome","values":["success","err'
    'or"]}]},{"name":"xynolog.inference.duration","services":["worker","librarian"],"'
    'instrument":"histogram","when":"traffic","meaning":"How long each generation too'
    'k, in milliseconds, the failing ones too.","attributes":[{"key":"inference.provi'
    'der","values":["anthropic","google","llamacpp","ollama","openai","together","vll'
    'm"]},{"key":"inference.model"},{"key":"inference.outcome","values":["success","e'
    'rror"]}]},{"name":"xynolog.inference.tokens","services":["worker","librarian"],"'
    'instrument":"counter","when":"traffic","meaning":"The tokens a provider reported'
    " for a generation, read and written. A generation whose provider reports none ad"
    'ds nothing.","attributes":[{"key":"inference.provider","values":["anthropic","go'
    'ogle","llamacpp","ollama","openai","together","vllm"]},{"key":"inference.model"}'
    ',{"key":"inference.direction","values":["input","output"]}]},{"name":"xynolog.de'
    'tection.calls","services":["worker"],"instrument":"counter","when":"traffic","me'
    'aning":"The generations a mark job made, by what asked, how each ended, how many'
    " times its piece had been halved, and whether it was the second asking of a piec"
    'e too small to halve.","attributes":[{"key":"detection.label","values":["highlig'
    'ht","comment","assessment","tag","reference"]},{"key":"detection.outcome","value'
    's":["success","truncated","timeout","collapsed","error"]},{"key":"detection.dept'
    'h"},{"key":"detection.reroll","values":[true,false]},{"key":"xynolog.kb"}]},{"na'
    'me":"xynolog.detection.call.duration","services":["worker"],"instrument":"histog'
    'ram","when":"traffic","meaning":"How long each of those generations took, in mil'
    'liseconds, the failing ones too.","attributes":[{"key":"detection.label","values'
    '":["highlight","comment","assessment","tag","reference"]},{"key":"detection.outc'
    'ome","values":["success","truncated","timeout","collapsed","error"]},{"key":"det'
    'ection.depth"},{"key":"detection.reroll","values":[true,false]},{"key":"xynolog.'
    'kb"}]},{"name":"xynolog.detection.call.items","services":["worker"],"instrument"'
    ':"histogram","when":"traffic","meaning":"The proposals each of those generations'
    ' returned; none, for one that failed.","attributes":[{"key":"detection.label","v'
    'alues":["highlight","comment","assessment","tag","reference"]},{"key":"detection'
    '.outcome","values":["success","truncated","timeout","collapsed","error"]},{"key"'
    ':"detection.depth"},{"key":"detection.reroll","values":[true,false]},{"key":"xyn'
    'olog.kb"}]},{"name":"xynolog.detection.call.tokens","services":["worker"],"instr'
    'ument":"histogram","when":"traffic","meaning":"The tokens a provider reported fo'
    "r each of those generations, read and written. A generation whose provider repor"
    'ts none adds nothing.","attributes":[{"key":"detection.label","values":["highlig'
    'ht","comment","assessment","tag","reference"]},{"key":"detection.outcome","value'
    's":["success","truncated","timeout","collapsed","error"]},{"key":"detection.dept'
    'h"},{"key":"detection.reroll","values":[true,false]},{"key":"detection.direction'
    '","values":["input","output"]},{"key":"xynolog.kb"}]},{"name":"xynolog.detection'
    '.anchors","services":["worker"],"instrument":"counter","when":"traffic","meaning'
    '":"The spans a mark job anchored in its text, by how each was found.","attribute'
    's":[{"key":"detection.label","values":["highlight","comment","assessment","tag",'
    '"reference"]},{"key":"anchor.method","values":["unique-match","context-recovered'
    '","first-of-many","fuzzy-match"]},{"key":"xynolog.kb"}]},{"name":"xynolog.gather'
    '.degraded","services":["librarian"],"instrument":"counter","when":"traffic","mea'
    'ning":"Gathers that went without something, by what each went without: the graph'
    ", which did not come to hold the resource; the vector index, which failed or did"
    " not settle in time; or what a model failed to give, which is the summary and su"
    "ggestions of a resource, the summary of the resource an annotation links to, or "
    'the relationship sentence.","attributes":[{"key":"projection","values":["graph",'
    '"vectors","suggestions","summary","relationship"]}]}]}'
)
"""protocol/specs/src/service-telemetry/telemetry.json, read as `ServiceTelemetryTelemetry`."""

SMELTER_APPLIED: Final = SmelterApplied.model_validate_json(
    '{"$comment":"The events of the record a Smelter applies (SMELTER.md \\u00a7 What '
    "it follows, \\u00a7 What each event does). Applying an event is doing to the inde"
    "x, and to the anchored-text store, what SMELTER.md \\u00a7 What each event does s"
    "ays that event does, as the Smelter takes its resource's log in order. `events` "
    "is each event it applies, a recorded event of definitions/tables/bus/registry.ml"
    " (a `storedEvent` channel). Every other event of the record is taken as nothing:"
    " it changes nothing, is not counted among the events processed, and its cursor p"
    'asses it.","events":["yield:created","yield:cloned","yield:updated","yield:repre'
    'sentation-added","mark:archived","mark:unarchived","mark:added","mark:body-updat'
    'ed","mark:removed","mark:entity-tag-added","mark:entity-tag-removed"]}'
)
"""protocol/specs/src/smelter/applied.json, read as `SmelterApplied`."""

SMELTER_MESSAGES: Final = SmelterMessages.model_validate_json(
    '{"$comment":"The words of the Smelter\'s refusals and of the messages it logs tha'
    "t a reader of its output relies on (SMELTER.md), word for word. A text's `{name}"
    "` is filled as the row's `situation` says, and nothing else in it varies. `refus"
    "als` is each refusal of an operation, the `message` of its failure. `logged` is "
    "each message the Smelter logs, at its `level`, with the facts named in `fields`,"
    ' each of the form given, and the facts named in `carries` beside them.","refusal'
    's":[{"name":"rebuild-incomplete","operation":"smelt:rebuild-anchors","situation"'
    ':"A rebuild of anchored text that could not do every resource it set out to (SME'
    "LTER.md \\u00a7 Rebuild): `{failed}` is how many it could not do, and `{total}` h"
    'ow many it set out to do, each in decimal digits.","message":"{failed} of {total'
    '} resources failed to re-anchor: see the Smelter\'s log"}],"logged":[{"name":"not'
    '-indexed","level":"warn","situation":"A resource the Smelter decided not to inde'
    "x (SMELTER.md \\u00a7 What it decides): `{resourceId}` is the resource, `{reason}"
    "` the `reason` its `smelt:settled` carries, `{mediaType}` the media type its byt"
    'es were read as, and `{checksum}` the checksum of those bytes.","message":"Smelt'
    'er did not index resource","fields":{"resourceId":"{resourceId}","reason":"{reas'
    'on}","contentType":"{mediaType}","contentChecksum":"{checksum}"},"carries":[]},{'
    '"name":"content-unread","level":"warn","situation":"A resource whose bytes the S'
    "melter could not read (SMELTER.md \\u00a7 What it decides): `{resourceId}` is the"
    ' resource. `error` says why.","message":"Smelter could not read resource content'
    '","fields":{"resourceId":"{resourceId}"},"carries":["error"]},{"name":"event-fai'
    'led","level":"error","situation":"An event the Smelter could not apply because i'
    "ts embedding provider failed a request (SMELTER.md \\u00a7 The embedding provider"
    "): `{resourceId}` is the event's resource, `{provider}` the provider's `type` (E"
    "mbeddingConfig), `{model}` the model it was asked for, and `{status}` the status"
    " it answered with. `slice` is which request of the batch it was, and `error` say"
    's why.","message":"Smelter failed to process event","fields":{"resourceId":"{res'
    'ourceId}","provider":"{provider}","model":"{model}","status":"{status}"},"carrie'
    's":["slice","error"]}]}'
)
"""protocol/specs/src/smelter/messages.json, read as `SmelterMessages`."""

WEAVER_FOLDED: Final = WeaverFolded.model_validate_json(
    '{"$comment":"The events of the record a Weaver\'s fold applies (WEAVER.md \\u00a7 '
    "The fold). Applying an event is changing the graph as WEAVER.md \\u00a7 The fold "
    "says that event changes it, and as definitions/tables/weaver/fold_cases.ml state"
    "s it. `events` is each event the fold applies, a recorded event of definitions/t"
    "ables/bus/registry.ml (a `storedEvent` channel). Every other event of a resource"
    "'s log is taken as nothing: it changes nothing in the graph, and its cursor pass"
    'es it.","events":["yield:created","mark:archived","mark:unarchived","mark:added"'
    ',"mark:removed","mark:body-updated","mark:entity-tag-added","mark:entity-tag-rem'
    'oved"]}'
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
    "h `reason` it gives, and a resource that differs in several ways is logged once,"
    ' with one of them.","boot":[{"name":"unnamed","situation":"Started without `--co'
    'nfig <path>` or `--config=<path>` naming a path.","bootRefusal":"unnamed"},{"nam'
    'e":"unreadable","situation":"The path names no file the service can read.","boot'
    'Refusal":"unreadable"},{"name":"not-json","situation":"The file is not JSON.","b'
    'ootRefusal":"not-json"},{"name":"invalid","situation":"The document is not a Wea'
    'verConfig.","bootRefusal":"invalid"},{"name":"no-service-account","situation":"`'
    'XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is unset or empty.","boo'
    'tRefusal":"no-service-account"},{"name":"unset","situation":"The variable `graph'
    '.passwordEnv` names is unset or empty.","bootRefusal":"unset"}],"logged":[{"name'
    '":"frame-unrecorded","level":"error","situation":"A frame on a channel of the re'
    "cord that carries no recorded event (WEAVER.md \\u00a7 What it follows): `{channe"
    'l}` is the channel. `error` says why it carries none.","message":"A frame on a c'
    'hannel of the record is not a recorded event","fields":{"channel":"{channel}"},"'
    'carries":["error"]},{"name":"divergent-missing-node","level":"warn","situation":'
    '"A resource of the catalog that the graph does not have (WEAVER.md \\u00a7 Reconc'
    'ile), before it is healed: `{resourceId}` is the resource.","message":"Reconcile'
    ' divergence: healing from the record","fields":{"resourceId":"{resourceId}","rea'
    'son":"missing-node"},"carries":[]},{"name":"divergent-archived-mismatch","level"'
    ':"warn","situation":"A resource of the catalog whose archived flag in the graph '
    "is not the record's (WEAVER.md \\u00a7 Reconcile), before it is healed: `{resourc"
    'eId}` is the resource.","message":"Reconcile divergence: healing from the record'
    '","fields":{"resourceId":"{resourceId}","reason":"archived-mismatch"},"carries":'
    '[]},{"name":"divergent-entity-types-mismatch","level":"warn","situation":"A reso'
    "urce of the catalog whose entity types in the graph are not the record's (WEAVER"
    '.md \\u00a7 Reconcile), before it is healed: `{resourceId}` is the resource.","me'
    'ssage":"Reconcile divergence: healing from the record","fields":{"resourceId":"{'
    'resourceId}","reason":"entity-types-mismatch"},"carries":[]},{"name":"divergent-'
    'annotation-set-mismatch","level":"warn","situation":"A resource of the catalog o'
    "f which the graph and the record do not hold the same annotations (WEAVER.md \\u0"
    '0a7 Reconcile), before it is healed: `{resourceId}` is the resource.","message":'
    '"Reconcile divergence: healing from the record","fields":{"resourceId":"{resourc'
    'eId}","reason":"annotation-set-mismatch"},"carries":[]},{"name":"divergent-annot'
    'ation-creator-unrecorded","level":"warn","situation":"A resource of the catalog '
    "with an annotation in the graph whose creator the record does not state (WEAVER."
    'md \\u00a7 Reconcile), before it is healed: `{resourceId}` is the resource.","mes'
    'sage":"Reconcile divergence: healing from the record","fields":{"resourceId":"{r'
    'esourceId}","reason":"annotation-creator-unrecorded"},"carries":[]},{"name":"div'
    'ergent-annotation-content-mismatch","level":"warn","situation":"A resource of th'
    "e catalog with an annotation in the graph that is not what the graph is to hold "
    "of the record's (WEAVER.md \\u00a7 Reconcile), before it is healed: `{resourceId}"
    '` is the resource.","message":"Reconcile divergence: healing from the record","f'
    'ields":{"resourceId":"{resourceId}","reason":"annotation-content-mismatch"},"car'
    'ries":[]},{"name":"rebuild-malformed","level":"error","situation":"A `weave:rebu'
    "ild` whose payload is not its channel's (WEAVER.md \\u00a7 Rebuild): `{fault}` is"
    " the payload's first fault, in the words TRANSPORT-CONTRACT.md \\u00a7 Identity s"
    'ays a fault in.","message":"A weave:rebuild that is no rebuild command was passe'
    'd by","fields":{"error":"{fault}"},"carries":[]}]}'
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
    "}}` (D20), the element written as it is here, member for member. A generation (a"
    ' `yield` job) asks for no format: its answer is the document.","formats":[{"name'
    '":"highlighting","about":"A highlight: the passage, and up to 64 characters befo'
    're and after it (K1).","element":{"type":"object","properties":{"exact":{"type":'
    '"string"},"prefix":{"type":"string"},"suffix":{"type":"string"}},"required":["ex'
    'act"],"additionalProperties":false}},{"name":"commenting","about":"A comment: th'
    'e passage, the comment, and what stands before and after (K2).","element":{"type'
    '":"object","properties":{"exact":{"type":"string"},"comment":{"type":"string"},"'
    'prefix":{"type":"string"},"suffix":{"type":"string"}},"required":["exact","comme'
    'nt"],"additionalProperties":false}},{"name":"assessing","about":"An assessment: '
    'the passage, the assessment, and what stands before and after (K3).","element":{'
    '"type":"object","properties":{"exact":{"type":"string"},"assessment":{"type":"st'
    'ring"},"prefix":{"type":"string"},"suffix":{"type":"string"}},"required":["exact'
    '","assessment"],"additionalProperties":false}},{"name":"linking","about":"A ment'
    "ion: the passage, the entity type it is a mention of, and what stands before and"
    ' after (K4).","element":{"type":"object","properties":{"exact":{"type":"string"}'
    ',"entityType":{"type":"string"},"prefix":{"type":"string"},"suffix":{"type":"str'
    'ing"}},"required":["exact","entityType"],"additionalProperties":false}},{"name":'
    '"tagging","about":"A passage of the category asked for, and what stands before a'
    'nd after (K7).","element":{"type":"object","properties":{"exact":{"type":"string'
    '"},"prefix":{"type":"string"},"suffix":{"type":"string"}},"required":["exact"],"'
    'additionalProperties":false}},{"name":"count","about":"The count a linking job a'
    "sks of a piece beside its extraction: how many mentions of the type it holds (K4"
    "). It states no `minimum` and no `maximum`, which not every provider takes in a "
    "schema: the Worker reads a whole number of 0 or more, and anything else as no co"
    'unt (K6).","element":{"type":"object","properties":{"count":{"type":"integer"}},'
    '"required":["count"],"additionalProperties":false}}]}'
)
"""protocol/specs/src/worker/answer-formats.json, read as `WorkerAnswerFormats`."""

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
    "error is made of: `unreadable`'s `{detail}`, `wait-stated`'s `{said}`, the `{sai"
    "d}` of `anthropic-refused`, of `pdf-cut-off` and of `pdf-uncompiled`, and `withh"
    "eld`'s `{why}`. `logged` is each message a Worker service logs that no other ser"
    "vice logs, at its `level`, with the facts named in `fields`, each of the form gi"
    "ven, and the facts named in `carries` beside them. A message other services log "
    "too, such as `confirmed`, is definitions/tables/service_telemetry/messages.ml's,"
    " but for what an engine's driver logs of its generations and what a limits answe"
    "r logs of the engines it leaves out: a Librarian asks its models through the sam"
    "e drivers and answers its limits requests the same way, and logs these rows as t"
    'hey are, as an error a driver fails with is one of `errors` in a Librarian too."'
    ',"boot":[{"name":"unnamed","situation":"Started without `--config <path>` or `--'
    'config=<path>` naming a path.","bootRefusal":"unnamed"},{"name":"unreadable","si'
    'tuation":"The path names no file the service can read.","bootRefusal":"unreadabl'
    'e"},{"name":"not-json","situation":"The file is not JSON.","bootRefusal":"not-js'
    'on"},{"name":"invalid","situation":"The document is not a WorkerConfig.","bootRe'
    'fusal":"invalid"},{"name":"key-unset","situation":"`XYNOLOG_OIDC_CLIENT_KEY` is '
    'unset or empty.","refusal":"XYNOLOG_OIDC_CLIENT_KEY is not set in the worker\'s e'
    'nvironment: a worker signs in as a service account"},{"name":"key-unreadable","s'
    'ituation":"`XYNOLOG_OIDC_CLIENT_KEY` is not a PEM private key the service can re'
    'ad without a passphrase.","refusal":"XYNOLOG_OIDC_CLIENT_KEY in the worker\'s env'
    'ironment is not an unencrypted PEM private key"},{"name":"key-not-rsa","situatio'
    'n":"`XYNOLOG_OIDC_CLIENT_KEY` is a private key that is not RSA.","refusal":"XYNO'
    "LOG_OIDC_CLIENT_KEY in the worker's environment is not an RSA key: a worker sign"
    's its assertions with RS256"},{"name":"api-key-unset","situation":"An engine nam'
    "es, by its `apiKeyEnv`, a variable that is unset or empty: `{knowledgeBase}` is "
    "the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in"
    ' that one\'s `engines`, each in decimal digits.","refusal":"knowledgeBases[{knowl'
    "edgeBase}].engines[{engine}].apiKeyEnv names a variable that is not set in the w"
    'orker\'s environment"},{"name":"api-key-unnamed","situation":"An engine whose pro'
    "vider always takes a key (definitions/tables/inference/provider_keys.ml) names n"
    "o variable for one by its `apiKeyEnv`: `{knowledgeBase}` is the index of its kno"
    "wledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines"
    "`, each in decimal digits, `{provider}` its provider, and `{refused}` `factory`'"
    's `key-required`.","refusal":"knowledgeBases[{knowledgeBase}].engines[{engine}].'
    "apiKeyEnv is not stated, and knowledgeBases[{knowledgeBase}].engines[{engine}].e"
    'ngine.provider is {provider}: {refused}"},{"name":"catalogue-refused","situation'
    '":"An engine whose client is made with what the model catalogue says of its mode'
    "l, where the file `modelCatalogue` names cannot be read or states nothing of the"
    " model: `{catalogue}` is `modelCatalogue`, `{knowledgeBase}` the index of the en"
    "gine's knowledge base in `knowledgeBases`, and `{engine}` its index in that one'"
    "s `engines`, each in decimal digits, and `{refused}` `factory`'s `catalogue-unre"
    'adable` or `catalogue-lacks-model`.","refusal":"modelCatalogue names {catalogue}'
    ", which does not serve knowledgeBases[{knowledgeBase}].engines[{engine}]: {refus"
    'ed}"},{"name":"provider-unmade","situation":"An engine of a provider the impleme'
    "ntation makes no client of: `{knowledgeBase}` is the index of its knowledge base"
    " in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in "
    "decimal digits, `{provider}` its provider, and `{refused}` `factory`'s `not-made"
    '`.","refusal":"knowledgeBases[{knowledgeBase}].engines[{engine}].engine.provider'
    ' is {provider}: {refused}"},{"name":"domain-twice","situation":"Two of `knowledg'
    "eBases` name one `domain`: `{later}` is the index of the later, and `{earlier}` "
    'of the earlier, each in decimal digits.","refusal":"knowledgeBases[{later}].doma'
    "in is the domain of knowledgeBases[{earlier}]: a worker serves a knowledge base "
    'once"},{"name":"none-admits","situation":"Every knowledge base refused the servi'
    'ce before any was confirmed.","refusal":"No knowledge base admits this worker: e'
    'ach of its knowledgeBases refused it"},{"name":"cannot-listen","situation":"The '
    "service cannot listen on its `port`: `{port}` is the port, in decimal digits, an"
    'd `{why}` the system\'s reason, which varies.","refusal":"Cannot listen on port {'
    'port}: {why}"}],"job":{"mark":"mark ({motivation})","yield":"yield"},"errors":[{'
    '"name":"unextractable","situation":"A job on a resource whose media type has no '
    "text the worker can read: `{resourceId}` is the resource, and `{mediaType}` its "
    'media type.","error":"Cannot run {job} on resource {resourceId}: media type \'{me'
    'diaType}\' has no extractable text to analyze"},{"name":"not-settled","situation"'
    ':"A job on a resource whose anchored text the Smelter has not yet settled: `{res'
    'ourceId}` is the resource.","error":"Anchored text not yet derived for resource '
    '{resourceId} \\u2014 Smelter has not settled; retrying"},{"name":"anchored-declin'
    'ed","situation":"A job on a resource the anchored-text consult declines: `{resou'
    "rceId}` is the resource, and `{declined}` what the consult answered, `no-map` or"
    ' `unknown`.","error":"Cannot run {job} on resource {resourceId}: anchored-text c'
    'onsult returned \'{declined}\'"},{"name":"not-served","situation":"A job of a moti'
    'vation the engine that took it does not serve.","error":"Worker not configured f'
    'or job: {job}"},{"name":"no-processor","situation":"A tagging job handed over wi'
    'thout the schema it names.","error":"No processor for job: {job}"},{"name":"wind'
    'ow-too-small","situation":"A model whose window leaves a piece 64 tokens or fewe'
    "r: `{contextTokens}` is the window, `{scaffoldTokens}` the tokens of the prompt "
    'without its piece, and `{inputBudget}` what is left, each in decimal digits.","e'
    'rror":"Inference window too small for detection: context {contextTokens} tokens '
    "minus scaffold {scaffoldTokens} leaves an input budget of {inputBudget} (need > "
    '64). Use a model with a larger context window or reduce the prompt scaffold."},{'
    '"name":"ollama-refused","situation":"An Ollama engine\'s generation refused: `{st'
    'atus}` is the status, and `{body}` the body, as it was sent.","error":"Ollama AP'
    'I error ({status}): {body}"},{"name":"anthropic-refused","situation":"An Anthrop'
    'ic engine\'s request refused: `{said}` is `said`\'s `anthropic`.","error":"{said}"'
    '},{"name":"unreadable","situation":"An answer that cannot be read: `{detail}` is'
    " one of `details`, and `{stopReason}` why the model stopped, `end_turn` where an"
    ' Ollama engine\'s says `stop`.","error":"Structured response could not be read: {'
    'detail} (stop_reason: {stopReason})"},{"name":"wait-stated","situation":"A refus'
    "al whose stated wait is over 120 seconds: `{failure}` is the refusal's error, `a"
    'nthropic-refused` or `anthropic-limits-refused`, and `{said}` one of `waits`.","'
    'error":"{failure}; the provider said to wait ({said}), which is longer than the '
    '120 seconds this driver waits"},{"name":"withheld","situation":"An answer the pr'
    "ovider withheld, an Anthropic `stop_reason` of `refusal`: `{why}` is made of `st"
    "opDetails`' parts, each where its situation holds. A streamed answer states its "
    '`stop_details` on its `message_delta` event, beside its `stop_reason`.","error":'
    '"The provider withheld its answer: refusal{why}"},{"name":"no-structured-outputs'
    '","situation":"A mark job on an Anthropic model the Models API does not report s'
    'trict structured outputs for: `{model}` is the model.","error":"Model \'{model}\' '
    "does not report support for strict structured outputs (Models API capabilities.s"
    "tructured_outputs). It is refused: a generation the provider does not hold to th"
    "e schema can come back unreadable. Give the agent that does this work a model th"
    'at reports supported: true."},{"name":"ollama-limits-refused","situation":"`/api'
    "/show` refused: `{model}` is the model, `{status}` the status, and `{said}` the "
    'body, as it was sent.","error":"Failed to discover model limits for \'{model}\' fr'
    'om Ollama\'s /api/show: refused with status {status}: {said}"},{"name":"anthropic'
    '-limits-refused","situation":"The Models API refused: `{model}` is the model, `{'
    'status}` the status, and `{said}` what `anthropic-refused` says of the refusal."'
    ',"error":"Failed to discover model limits for \'{model}\' from the Models API: ref'
    'used with status {status}: {said}"},{"name":"no-context-length","situation":"`/a'
    'pi/show` answered with no context length: `{model}` is the model.","error":"/api'
    '/show reports no context length for \'{model}\'"},{"name":"no-ceilings","situation'
    '":"The Models API answered without a `max_input_tokens` or without a `max_tokens'
    '`, or with either null: `{model}` is the model.","error":"Models API reports no '
    'context/output ceilings for \'{model}\'"},{"name":"anthropic-limits-unanswered","s'
    'ituation":"A request that learns an Anthropic model\'s limits that ended with no '
    "answer and no status on every asking, as a connection that ends unanswered does:"
    ' `{model}` is the model.","error":"Failed to discover model limits for \'{model}\''
    ' from the Models API"},{"name":"unsupported-output","situation":"A yield job for'
    " a media type the worker does not generate: `{mediaType}` is the job's `outputMe"
    "diaType`, and `{generatable}` each media type definitions/tables/media_types/reg"
    'istry.ml says is generatable, in its order, joined by ` or `.","error":"Unsuppor'
    "ted outputMediaType for generation: {mediaType}. Generation produces {generatabl"
    'e}."},{"name":"over-window","situation":"A generation on an Ollama engine whose '
    "prompt and length are together over its model's window, in tokens as WORKER-SERV"
    "ICE.md D3 counts them, refused before it is asked: a yield job's (Y2), and any o"
    "ther the engine's driver is asked for, a Librarian's among them. `{promptTokens}"
    "` is the tokens of the prompt, `{maxTokens}` the tokens asked for, a yield job's"
    " `maxTokens`, `{model}` the model, and `{contextTokens}` its window, each number"
    ' in decimal digits.","error":"The prompt (~{promptTokens} tokens) and the {maxTo'
    "kens} tokens asked for are together over the context window of '{model}' ({conte"
    'xtTokens} tokens)"},{"name":"pdf-cut-off","situation":"A yield job to PDF whose '
    "model was cut off in a source that does not compile (Y12): `{maxTokens}` is the "
    "tokens asked for, in decimal digits, and `{said}` what the compiler said, which "
    'varies, or `said`\'s `compile-timed-out`.","error":"Generation stopped at the max'
    "Tokens ceiling ({maxTokens} tokens) and the cut-off Typst source does not compil"
    'e \\u2014 repair cannot help; raise maxTokens. Compile error: {said}"},{"name":"p'
    'df-uncompiled","situation":"A yield job to PDF whose source did not compile, and'
    " neither did either repair of it (Y12): `{said}` is what the compiler said of th"
    'e last, which varies, or `said`\'s `compile-timed-out`.","error":"Typst compilati'
    'on failed after 2 repair attempts: {said}"},{"name":"output-too-large","situatio'
    'n":"A yield job that made a document of more than 209715200 bytes (Y14): `{bytes'
    '}` is how many it is, in decimal digits.","error":"Generated artifact exceeds th'
    'e output byte budget: {bytes} bytes > 209715200. Refusing a runaway generation."'
    '}],"factory":[{"name":"key-required","situation":"A provider that always takes a'
    " key, given none: `{called}` is the provider's `called` in definitions/tables/in"
    'ference/provider_keys.ml.","refused":"api_key is required for the {called} infer'
    'ence client"},{"name":"catalogue-unreadable","situation":"A provider whose clien'
    "t is made with what the model catalogue says of its model, where the catalogue's"
    ' file cannot be read as one: `{why}` is the reader\'s reason, which varies.","ref'
    'used":"the model catalogue cannot be read: {why}"},{"name":"catalogue-lacks-mode'
    'l","situation":"A provider whose client is made with what the model catalogue sa'
    "ys of its model, where the catalogue states nothing of that model: `{generatedAt"
    "}` is when the catalogue says it was made, as it says it, `{model}` the model, a"
    'nd `{provider}` the provider.","refused":"the model catalogue (models.dev, {gene'
    'ratedAt}) states nothing of the model {model} of the provider {provider}"},{"nam'
    'e":"not-made","situation":"A provider the implementation makes no client of: `{p'
    'rovider}` is the provider.","refused":"this implementation makes no client of th'
    'e provider {provider}"}],"details":[{"name":"not-json","situation":"An answer th'
    'at is not JSON.","detail":"response is not valid JSON"},{"name":"not-array","sit'
    'uation":"An answer that is JSON and not an array: `{kind}` is what it is, `objec'
    't`, `string`, `number`, `boolean` or `null`.","detail":"parsed to {kind}, not an'
    ' array"},{"name":"empty","situation":"An answer with no text.","detail":"respons'
    'e is empty"},{"name":"not-an-object","situation":"An Ollama engine\'s answer whos'
    "e body is not a JSON object, so that it states no text and no reason the model s"
    'topped, which is then `unknown`.","detail":"the provider\'s answer is not a JSON '
    'object"}],"waits":[{"name":"seconds","situation":"A `retry-after` of `{seconds}`'
    ', as it was sent.","said":"retry-after: {seconds}"},{"name":"milliseconds","situ'
    'ation":"A `retry-after-ms` of `{milliseconds}`, as it was sent.","said":"retry-a'
    'fter-ms: {milliseconds}"}],"said":[{"name":"anthropic","situation":"An Anthropic'
    " engine's request refused: `{status}` is the refusal's status, in decimal digits"
    ", and `{message}` the words of its body's `error.message`, or the body as it was"
    ' sent where it is not JSON whose `error` has a `message` that is a text.","said"'
    ':"Anthropic API error ({status}): {message}"},{"name":"compile-timed-out","situa'
    'tion":"A PDF\'s source whose compile was ended (Y19), in the place of what the co'
    "mpiler says of one it refuses, wherever that is said: `{seconds}` is `pdfCompile"
    "TimeoutMs` in definitions/tables/client/timing.ml, in seconds, in decimal digits"
    '.","said":"error: the source was still compiling after {seconds} seconds and was'
    ' stopped. Look for a loop that runs too long"}],"stopDetails":[{"name":"category'
    '","situation":"The withheld answer\'s `stop_details.category` is a text that is n'
    "ot empty: `{category}` is that text. It is null or absent where the refusal maps"
    ' to no category the provider names.","said":" ({category})"},{"name":"explanatio'
    'n","situation":"The withheld answer\'s `stop_details.explanation` is a text that '
    "is not empty: `{explanation}` is that text. It is null or absent where the refus"
    'al maps to no category the provider names.","said":": {explanation}"}],"logged":'
    '[{"name":"refused","level":"error","situation":"A knowledge base that refused th'
    'e worker: `{domain}` is its domain. `reason` says why.","message":"Knowledge bas'
    'e refused the worker","fields":{"domain":"{domain}"},"carries":["reason"]},{"nam'
    'e":"trouble","level":"warn","situation":"A knowledge base in trouble, which the '
    "worker starts again: `{domain}` is its domain. `error` says what the trouble was"
    ', and `waitMs` how long it waits, in milliseconds.","message":"Knowledge base in'
    ' trouble \\u2014 starting it again","fields":{"domain":"{domain}"},"carries":["er'
    'ror","waitMs"]},{"name":"ollama-asked","level":"debug","situation":"An Ollama en'
    "gine's generation, before it is asked (WORKER-SERVICE.md D1): `{model}` is the m"
    "odel, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the"
    " tokens asked for, each number in decimal digits. `temperature` is the temperatu"
    're asked for, and `structured` whether the answer is to be an array of objects."'
    ',"message":"Generating text with Ollama","fields":{"model":"{model}","promptLeng'
    'th":"{promptLength}","maxTokens":"{maxTokens}"},"carries":["temperature","struct'
    'ured"]},{"name":"ollama-thinking","level":"warn","situation":"An Ollama engine\'s'
    " answer that carries a `thinking` although it was asked with `think: false`, sai"
    "d once for the answer: `{model}` is the model, and `{thinkingChars}` the length "
    'of its `thinking` in code points, in decimal digits.","message":"Model produced '
    'hidden thinking despite think:false","fields":{"model":"{model}","thinkingChars"'
    ':"{thinkingChars}"},"carries":[]},{"name":"ollama-refused","level":"error","situ'
    'ation":"An Ollama engine\'s generation refused (`ollama-refused`): `{model}` is t'
    "he model, `{status}` the status, in decimal digits, and `{body}` the body, as it"
    ' was sent.","message":"Ollama API error","fields":{"model":"{model}","status":"{'
    'status}","body":"{body}"},"carries":[]},{"name":"ollama-empty","level":"error","'
    "situation\":\"An Ollama engine's answer with no text (`details`' `empty`): `{model"
    "}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says "
    "it. `thinkingChars` is the length of its `thinking` in code points, or null wher"
    'e it carries none.","message":"Empty response from Ollama","fields":{"model":"{m'
    'odel}","stopReason":"{stopReason}"},"carries":["thinkingChars"]},{"name":"ollama'
    '-answered","level":"info","situation":"An Ollama engine\'s generation answered wi'
    "th text: `{model}` is the model, `{textLength}` the text's length in code points"
    ", in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` s"
    'ays it.","message":"Text generation completed","fields":{"model":"{model}","text'
    'Length":"{textLength}","stopReason":"{stopReason}"},"carries":[]},{"name":"anthr'
    'opic-asked","level":"debug","situation":"An Anthropic engine\'s generation of tex'
    "t, before it is asked (WORKER-SERVICE.md D20, Y9): `{model}` is the model, `{pro"
    "mptLength}` the prompt's length in code points, and `{maxTokens}` the tokens ask"
    "ed for, each number in decimal digits. `temperature` is the temperature the call"
    'er asked for, which is not sent.","message":"Generating text with inference clie'
    'nt","fields":{"model":"{model}","promptLength":"{promptLength}","maxTokens":"{ma'
    'xTokens}"},"carries":["temperature"]},{"name":"anthropic-asked-structured","leve'
    'l":"debug","situation":"An Anthropic engine\'s generation of an array of objects,'
    " once its model is known to hold a reply to a schema (F13) and before it is aske"
    "d (D20): `{model}` is the model, `{promptLength}` the prompt's length in code po"
    "ints, and `{maxTokens}` the tokens asked for, each number in decimal digits. `te"
    'mperature` is the temperature the caller asked for, which is not sent.","message'
    '":"Generating structured output with inference client","fields":{"model":"{model'
    '}","promptLength":"{promptLength}","maxTokens":"{maxTokens}"},"carries":["temper'
    'ature"]},{"name":"anthropic-answered","level":"info","situation":"An Anthropic e'
    "ngine's generation of text answered, whether asked with `stream` or not: `{model"
    "}` is the model, `{textLength}` the text's length in code points, in decimal dig"
    "its, and `{stopReason}` its `stop_reason`. `requestId` is the answer's `request-"
    'id` header, or null where it has none.","message":"Text generation completed","f'
    'ields":{"model":"{model}","textLength":"{textLength}","stopReason":"{stopReason}'
    '"},"carries":["requestId"]},{"name":"anthropic-answered-structured","level":"inf'
    'o","situation":"An Anthropic engine\'s generation of an array of objects answered'
    " with one: `{model}` is the model, `{items}` how many objects it holds, in decim"
    "al digits, and `{stopReason}` its `stop_reason`. `requestId` is the answer's `re"
    'quest-id` header, or null where it has none.","message":"Structured generation c'
    'ompleted","fields":{"model":"{model}","items":"{items}","stopReason":"{stopReaso'
    'n}"},"carries":["requestId"]},{"name":"anthropic-empty","level":"error","situati'
    'on":"An Anthropic engine\'s answer with no text block, or an empty one (`details`'
    "' `empty`): `{model}` is the model, and `{stopReason}` its `stop_reason`. `conte"
    'ntTypes` is the `type` of each block of its `content`, in order.","message":"Emp'
    'ty response from Anthropic","fields":{"model":"{model}","stopReason":"{stopReaso'
    'n}"},"carries":["contentTypes"]},{"name":"withheld","level":"error","situation":'
    '"An answer the provider withheld (`withheld`): `{model}` is the model. `category'
    '` is its `stop_details.category`, or null where it states none.","message":"The '
    'provider withheld its answer","fields":{"model":"{model}","stopReason":"refusal"'
    '},"carries":["category"]},{"name":"unreadable","level":"error","situation":"An a'
    "nswer an Ollama or an Anthropic engine was asked for as an array of objects that"
    " cannot be read as one (`unreadable`): `{model}` is the model, `{textLength}` th"
    "e length of its text in code points, in decimal digits, and `{stopReason}` why t"
    'he model stopped, as `unreadable` says it. `reason` is the failure\'s words.","me'
    'ssage":"Structured response could not be read","fields":{"model":"{model}","text'
    'Length":"{textLength}","stopReason":"{stopReason}"},"carries":["reason"]},{"name'
    '":"limits-unlearned","level":"debug","situation":"An engine left out of a limits'
    " answer because its limits could not be learned (WORKER-SERVICE.md M3, LIBRARIAN"
    ".md \\u00a7 Limits): `{provider}` is its provider and `{model}` its model. `reaso"
    'n` is the failure\'s words.","message":"Limits report: consult failed \\u2014 engi'
    'ne left out","fields":{"engine":"{provider} {model}"},"carries":["reason"]},{"na'
    'me":"limits-late","level":"debug","situation":"An engine left out of a limits an'
    "swer because its limits were not learned within 1.5 seconds (WORKER-SERVICE.md M"
    "4, LIBRARIAN.md \\u00a7 Limits): `{provider}` is its provider and `{model}` its m"
    'odel.","message":"Limits report: consult exceeded budget \\u2014 engine left out"'
    ',"fields":{"engine":"{provider} {model}","budgetMs":"1500"},"carries":[]},{"name'
    '":"limits-unsent","level":"error","situation":"A limits answer the bus did not t'
    "ake, after which the service goes on answering: `{operation}` is the request's c"
    "hannel, `job:limits-requested`, `match:limits-requested` or `gather:limits-reque"
    'sted`. `error` is the failure\'s words.","message":"Limits report could not be se'
    'nt","fields":{"operation":"{operation}"},"carries":["error"]},{"name":"pdf-repai'
    'red","level":"warn","situation":"A PDF\'s source the compiler refused, handed bac'
    "k to the model (Y12): `{attempt}` is which repair it is, `1` or `2`. `error` is "
    'what the compiler said, or its first 500 code points.","message":"Typst compile '
    'failed \\u2014 feeding the error back for repair","fields":{"attempt":"{attempt}"'
    '},"carries":["error"]},{"name":"citations-unmarked","level":"warn","situation":"'
    "A PDF whose source compiles, and does not with each claim's end marked, so that "
    "it is uploaded without its citations (Y13): `{citations}` is how many there were"
    ", in decimal digits. `error` is what the compiler said, or its first 500 code po"
    'ints.","message":"PDF citations dropped \\u2014 the source does not compile with '
    'each claim\'s end marked","fields":{"citations":"{citations}"},"carries":["error"'
    ']},{"name":"citation-unlanded","level":"warn","situation":"A citation of a PDF t'
    "he compiler gives no point for (Y13): `{citedResourceId}` is the resource it cit"
    'es. `exactPreview` is its claim, or the claim\'s first 80 code points.","message"'
    ':"PDF citation dropped \\u2014 the compiler gave no point on its page for where t'
    'he claim ended","fields":{"citedResourceId":"{citedResourceId}"},"carries":["exa'
    'ctPreview"]},{"name":"pdf-text-absent","level":"warn","situation":"A PDF the job'
    " made whose text is not to be had, so that none of its citations is made (Y15): "
    "`{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how m"
    "any there were, in decimal digits. `reason` says why: the answer's `declined`, o"
    "r its `kind` where it states none, or the failure's words where the asking faile"
    'd.","message":"PDF citations dropped \\u2014 the generated artifact\'s text is not'
    ' to be had","fields":{"jobId":"{jobId}","resourceId":"{resourceId}","citations":'
    '"{citations}"},"carries":["reason"]},{"name":"citation-unfound","level":"warn","'
    'situation":"A citation whose claim is not in the PDF\'s text where the compiler s'
    "ays it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{c"
    "itedResourceId}` the resource it cites, and `{landedPage}` the page the compiler"
    " says, in decimal digits. `exactPreview` is the claim, or its first 80 code poin"
    'ts.","message":"PDF citation dropped \\u2014 the claim is not in the rendered tex'
    't where the compiler says it ended","fields":{"jobId":"{jobId}","resourceId":"{r'
    'esourceId}","citedResourceId":"{citedResourceId}","landedPage":"{landedPage}"},"'
    'carries":["exactPreview"]}]}'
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
    'he knowledge base: a page whose `limit` states no maximum"}},"browse:annotation-'
    'history-requested":{"response.events":{"grows":"with the annotation\'s history"}}'
    ',"browse:events-requested":{"response.events":{"grows":"with the resource\'s hist'
    'ory: the request\'s `limit` states no maximum"}},"browse:entity-types-requested":'
    '{"response.entityTypes":{"grows":"with the knowledge base\'s entity types"}},"bro'
    'wse:tag-schemas-requested":{"response.tagSchemas":{"grows":"with the knowledge b'
    'ase\'s tag schemas"}},"browse:engines-requested":{"response.engines":{"grows":"wi'
    'th the knowledge base\'s engines"}},"browse:profiles-requested":{"response.profil'
    'es":{"by":"dids"}},"browse:directory-requested":{"response.entries":{"grows":"wi'
    'th one directory of the working tree"}},"gather:requested":{"response.semanticCo'
    'ntext.excludedEntityTypes":{"never":"since a gather around an annotation exclude'
    's no entity type"}},"gather:resource-requested":{"response.semanticContext.exclu'
    'dedEntityTypes":{"by":"options.excludeEntityTypes"}},"gather:referenced-by-reque'
    'sted":{"response.referencedBy":{"by":"limit"}},"gather:limits-requested":{"respo'
    'nse.limits":{"grows":"with the engines the service holds a client for"}},"job:li'
    'mits-requested":{"response.limits":{"grows":"with the engines the service holds '
    'a client for"}},"match:limits-requested":{"response.limits":{"grows":"with the e'
    'ngines the service holds a client for"}},"job:status-requested":{"response.progr'
    'ess.completedItems":{"grows":"with the items the job has finished"},"response.pr'
    'ogress.requestParams":{"grows":"with the job\'s parameters"},"response.result.byC'
    'ategory":{"grows":"with the tagging job\'s categories"}},"job:claim":{"response.m'
    'etadata.completedUnits":{"grows":"with the units the job has finished"},"respons'
    'e.metadata.unitCursors":{"grows":"with the units the job has begun"},"response.p'
    'arams.schema.tags":{"grows":"with the tag schema\'s tags"},"response.progress.com'
    'pletedItems":{"grows":"with the items the job has finished"},"response.progress.'
    'requestParams":{"grows":"with the job\'s parameters"}},"mark:commit":{"response.a'
    'nnotationIds":{"by":"annotations"}},"match:search-requested":{"response":{"by":"'
    'limit"}},"match:resources-requested":{"response.resources":{"by":"limit"}}}}'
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
        "service-environment/boot-refusals.json": SERVICE_ENVIRONMENT_BOOT_REFUSALS,
        "service-environment/variables.json": SERVICE_ENVIRONMENT_VARIABLES,
        "service-telemetry/log-lines.json": SERVICE_TELEMETRY_LOG_LINES,
        "service-telemetry/messages.json": SERVICE_TELEMETRY_MESSAGES,
        "service-telemetry/telemetry.json": SERVICE_TELEMETRY_TELEMETRY,
        "smelter/applied.json": SMELTER_APPLIED,
        "smelter/messages.json": SMELTER_MESSAGES,
        "weaver/folded.json": WEAVER_FOLDED,
        "weaver/messages.json": WEAVER_MESSAGES,
        "worker/answer-formats.json": WORKER_ANSWER_FORMATS,
        "worker/messages.json": WORKER_MESSAGES,
        "bus/reply-bounds.json": BUS_REPLY_BOUNDS,
    }
)
