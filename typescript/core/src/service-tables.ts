// Generated from the services' tables of protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/typescript_types/table_modules.ml)

import type { tables } from './types';

import { HttpStatus } from './held-kinds';

/** protocol/specs/src/archivist/default-entity-types.json, as `ArchivistDefaultEntityTypes` types it. */
export const ARCHIVIST_DEFAULT_ENTITY_TYPES: tables['ArchivistDefaultEntityTypes'] =
  {
    $comment:
      "The vocabulary an Archivist seeds at boot (ARCHIVIST.md § Boot and shutdown, step 8): each of `entityTypes` that the vocabulary's stream has not recorded is added, in this order, as a `frame:entity-type-added` sent by the knowledge base itself (`did:web:<domain>`), before the Archivist subscribes to its channels; its facts are the first it publishes.",
    entityTypes: [
      'Person',
      'Organization',
      'Location',
      'Event',
      'Concept',
      'Product',
      'Technology',
      'Date',
      'Author',
    ],
  };

/** protocol/specs/src/archivist/derived.json, as `ArchivistDerived` types it. */
export const ARCHIVIST_DERIVED: tables['ArchivistDerived'] = {
  $comment:
    "What the Archivist makes of the record, in its state directory (ARCHIVIST.md § The views): it can make every file here again from what is in the knowledge base's folder, and none of them is part of a knowledge base. `files` is each kind, and `holes` says what fills each part of a path that is in braces: `{shard}`, `{resourceId}` and `{uriHash}`. Each file is JSON indented by two spaces. One of the vocabulary's or the principals' that is absent reads as empty.",
  files: {
    view: {
      what: "A resource's view: its descriptor and its annotations, as the events of its stream leave them.",
      path: 'resources/{shard}/{resourceId}.json',
      shardedBy: 'resourceId',
      schema: {
        $ref: 'https://xynolog.org/protocol/ResourceView.json',
      },
    },
    entityTypes: {
      what: 'Every entity type of the vocabulary.',
      path: 'projections/entitytypes.json',
      schema: {
        $ref: 'https://xynolog.org/protocol/EntityTypesProjection.json',
      },
    },
    tagSchemas: {
      what: 'Every tag schema of the vocabulary.',
      path: 'projections/tagschemas.json',
      schema: {
        $ref: 'https://xynolog.org/protocol/TagSchemasProjection.json',
      },
    },
    profiles: {
      what: 'What each principal is called, and since when.',
      path: 'projections/profiles.json',
      schema: {
        $ref: 'https://xynolog.org/protocol/ProfilesProjection.json',
      },
    },
    storageUri: {
      what: 'An entry of the storage-uri index: which resource holds the file at a storage URI, as its display or as another of its representations.',
      path: 'projections/storage-uri/{shard}/{uriHash}.json',
      shardedBy: 'uri',
      schema: {
        $ref: 'https://xynolog.org/protocol/StorageUriEntry.json',
      },
    },
  },
  holes: [
    {
      name: 'shard',
      what: 'The two-level shard, `<ab>/<cd>`, of the key the file is filed by, as definitions/tables/archivist/shard_cases.ml states the arithmetic.',
      schema: {
        type: 'string',
        pattern: '^[0-9a-f][0-9a-f]/[0-9a-f][0-9a-f]$',
      },
    },
    {
      name: 'resourceId',
      what: "The resource's id.",
      schema: {
        $ref: 'https://xynolog.org/protocol/ResourceId.json',
      },
    },
    {
      name: 'uriHash',
      what: "The SHA-256 of the UTF-8 bytes of the entry's `uri`, in lowercase hex.",
      schema: {
        type: 'string',
        minLength: 64,
        maxLength: 64,
        pattern: '^[0-9a-f]+$',
      },
    },
  ],
};

/** protocol/specs/src/archivist/layout.json, as `ArchivistLayout` types it. */
export const ARCHIVIST_LAYOUT: tables['ArchivistLayout'] = {
  $comment:
    "What a knowledge base's folder is called, and every kind of file in it. `folder` is at the top of the working tree, and a directory that holds it is a knowledge base's root. `files` is the whole list: a file in the folder that is of no kind there is no part of a knowledge base, and whoever reads the folder passes over it, but for an event file where no stream is, which the Archivist refuses to start on (ARCHIVIST.md § Boot and shutdown). `holes` says what fills each part of a path that is in braces: `{shard}`, `{resourceId}`, `{conversationId}`, `{didHash}`, `{contentChecksum}`, `{inferenceName}` and `{eventFile}`. `streams` is each kind of stream: its `name`, whose `{resourceId}` is the resource's id, whose `{principalDid}` is the principal's DID, as it is spelled, and whose `{conversationId}` is the conversation's id, and the `directory` its event files are in. An event file is named as `eventFile` says, its `{number}` counted from `first` in `digits` decimal digits. It holds at most `maxEvents` events, and the next event opens the next file. Beside a resource's event files are its anchored texts, and beside a conversation's its messages: neither is ever named as an event file is. What the Archivist makes of the record is in no knowledge base's folder: definitions/tables/archivist/derived.ml lists it.",
  folder: '.xyno',
  files: {
    projectFile: {
      what: "The project file: the knowledge base's name, its identity, and whether its changes are staged in git. The Archivist starts on a folder that holds this alone.",
      path: '.xyno/config.yaml',
      encoding: 'yaml',
      schema: {
        $ref: 'https://xynolog.org/protocol/ProjectConfig.json',
      },
      writtenBy: 'person',
      change: 'writtenOver',
      required: true,
    },
    knowledgeBase: {
      what: "The stack's KnowledgeBase document. The launcher starts no stack without this one, the KnowledgeIndex and an Inference.",
      path: '.xyno/stack/knowledge-base.yaml',
      encoding: 'yaml',
      schema: {
        $ref: 'https://xynolog.org/protocol/StackKnowledgeBase.json',
      },
      writtenBy: 'person',
      change: 'writtenOver',
      required: false,
    },
    knowledgeIndex: {
      what: "The stack's KnowledgeIndex document.",
      path: '.xyno/stack/index.yaml',
      encoding: 'yaml',
      schema: {
        $ref: 'https://xynolog.org/protocol/KnowledgeIndex.json',
      },
      writtenBy: 'person',
      change: 'writtenOver',
      required: false,
    },
    inference: {
      what: "An Inference document of the stack's. There may be several, each named by its `metadata.name`.",
      path: '.xyno/stack/inference/{inferenceName}.yaml',
      encoding: 'yaml',
      schema: {
        $ref: 'https://xynolog.org/protocol/Inference.json',
      },
      writtenBy: 'person',
      change: 'writtenOver',
      required: false,
    },
    resourceEvents: {
      what: 'The events of one resource: what was made, marked and done of it.',
      path: '.xyno/resources/{shard}/{resourceId}/{eventFile}',
      shardedBy: 'resourceId',
      encoding: 'jsonLines',
      schema: {
        $ref: 'https://xynolog.org/protocol/StoredEventResponse.json',
      },
      writtenBy: 'archivist',
      change: 'appended',
      required: false,
    },
    vocabularyEvents: {
      what: "The events of the knowledge base's vocabulary: its entity types and its tag schemas.",
      path: '.xyno/vocabulary/{eventFile}',
      encoding: 'jsonLines',
      schema: {
        $ref: 'https://xynolog.org/protocol/StoredEventResponse.json',
      },
      writtenBy: 'archivist',
      change: 'appended',
      required: false,
    },
    principalEvents: {
      what: 'The events of one principal, a person or an agent: what they are called. The events say whose they are.',
      path: '.xyno/principals/{shard}/{didHash}/{eventFile}',
      shardedBy: 'principalDid',
      encoding: 'jsonLines',
      schema: {
        $ref: 'https://xynolog.org/protocol/StoredEventResponse.json',
      },
      writtenBy: 'archivist',
      change: 'appended',
      required: false,
    },
    conversationEvents: {
      what: 'The events of one conversation: its turns and its runs.',
      path: '.xyno/conversations/{shard}/{conversationId}/{eventFile}',
      shardedBy: 'conversationId',
      encoding: 'jsonLines',
      schema: {
        $ref: 'https://xynolog.org/protocol/StoredEventResponse.json',
      },
      writtenBy: 'archivist',
      change: 'appended',
      required: false,
    },
    message: {
      what: "A message of a conversation, in the conversation's directory: its name is the id of the resource it is.",
      path: '.xyno/conversations/{shard}/{conversationId}/{resourceId}',
      shardedBy: 'conversationId',
      encoding: 'bytes',
      writtenBy: 'archivist',
      change: 'never',
      required: false,
    },
    givenText: {
      what: 'A text given to a model: its instructions, byte for byte as they were sent, or its tool definitions, as canonical JSON. It is named by its own checksum.',
      path: '.xyno/conversations/given/{contentChecksum}',
      encoding: 'text',
      writtenBy: 'archivist',
      change: 'never',
      required: false,
    },
    anchoredText: {
      what: "The anchored text of one content of a resource, which has at most one: it is in the resource's directory, named by that content's checksum.",
      path: '.xyno/resources/{shard}/{resourceId}/{contentChecksum}.json',
      shardedBy: 'resourceId',
      encoding: 'json',
      schema: {
        $ref: 'https://xynolog.org/protocol/PageAnchoredText.json',
      },
      writtenBy: 'archivist',
      change: 'writtenOver',
      required: false,
    },
  },
  holes: [
    {
      name: 'shard',
      what: 'The two-level shard, `<ab>/<cd>`, of the key the file is filed by, as definitions/tables/archivist/shard_cases.ml states the arithmetic.',
      schema: {
        type: 'string',
        pattern: '^[0-9a-f][0-9a-f]/[0-9a-f][0-9a-f]$',
      },
    },
    {
      name: 'resourceId',
      what: "The resource's id.",
      schema: {
        $ref: 'https://xynolog.org/protocol/ResourceId.json',
      },
    },
    {
      name: 'conversationId',
      what: "The conversation's id.",
      schema: {
        $ref: 'https://xynolog.org/protocol/ConversationId.json',
      },
    },
    {
      name: 'didHash',
      what: "The SHA-256 of the UTF-8 bytes of the principal's DID, in lowercase hex.",
      schema: {
        type: 'string',
        minLength: 64,
        maxLength: 64,
        pattern: '^[0-9a-f]+$',
      },
    },
    {
      name: 'contentChecksum',
      what: "The SHA-256 of the content's bytes, in lowercase hex.",
      schema: {
        type: 'string',
        minLength: 64,
        maxLength: 64,
        pattern: '^[0-9a-f]+$',
      },
    },
    {
      name: 'inferenceName',
      what: "The document's `metadata.name`.",
      schema: {
        $ref: 'https://xynolog.org/protocol/Metadata.json#/properties/name',
      },
    },
    {
      name: 'eventFile',
      what: "An event file's name, as `eventFile` says.",
      schema: {
        type: 'string',
        pattern: '^events-[0-9][0-9][0-9][0-9][0-9][0-9]\\.jsonl$',
      },
    },
  ],
  stackDirectory: '.xyno/stack',
  streams: {
    resource: {
      name: 'resources/{resourceId}',
      directory: '.xyno/resources/{shard}/{resourceId}',
    },
    vocabulary: {
      name: 'vocabulary',
      directory: '.xyno/vocabulary',
    },
    principal: {
      name: 'principals/{principalDid}',
      directory: '.xyno/principals/{shard}/{didHash}',
    },
    conversation: {
      name: 'conversations/{conversationId}',
      directory: '.xyno/conversations/{shard}/{conversationId}',
    },
  },
  eventFile: {
    name: 'events-{number}.jsonl',
    digits: 6,
    first: 1,
    maxEvents: 10000,
  },
};

/** protocol/specs/src/archivist/messages.json, as `ArchivistMessages` types it. */
export const ARCHIVIST_MESSAGES: tables['ArchivistMessages'] = {
  $comment:
    "The words of the Archivist's own refusals and of the messages it logs that a reader of its output relies on (ARCHIVIST.md), word for word. A text's `{name}` is filled as the row's `situation` says, and nothing else in it varies. `boot` is each refusal to start of the Archivist's own, beside the document and account refusals of definitions/tables/service_environment/boot_refusals.ml: written in that table's `line`, once, to stderr, before it exits with that table's `exitCode`; unlike those, these name what the Archivist was pointed at, the gateway and the working tree. `unsent` is the failure a reply that cannot be sent is answered with instead, on the operation's failure channel. `refusals` is each refusal of an operation, the `message` of its failure, and its `code` where it carries one; `{channel}` is the operation's request channel. `unauthorized` is the refusal of every route of the HTTP surface but `/health`. `http` is each other error a route answers with: its status and the body's `error`, and its `code` where the body carries one. `logged` is each message the Archivist logs, at its `level`, with the fields named in `fields`, each of the form given.",
  boot: [
    {
      name: 'no-project-file',
      situation:
        'The working tree commits no project file, so it declares no `site.domain` (step 3).',
      refusal:
        'The knowledge base commits no .xyno/config.yaml, so declares no site.domain: it is the identity this knowledge base acts under, and the audience it accepts tokens for',
    },
    {
      name: 'misplaced-events',
      situation:
        "The tree holds an event file, one named as `eventFile` in definitions/tables/archivist/layout.ml says, somewhere in the knowledge base's folder where no stream is (step 3): `{root}` is the document's `root`, and `{file}` the file's path from it, `/`-separated. Of several, any one is named.",
      refusal:
        'The knowledge base at {root} holds events where no log is kept, in {file}. Nothing was changed. Move that log to its place, or delete it, and start again.',
    },
    {
      name: 'not-a-checkout',
      situation:
        "The project file says `git.sync` is true, and git cannot be run in the root or says it is not inside a work tree (step 6): `{root}` is the document's `root`, and `{why}` git's or the system's reason, which varies.",
      refusal:
        "The knowledge base's project file says git.sync is true, and {root} is not a git checkout ({why}). Make it one (git init), or set git.sync to false.",
    },
    {
      name: 'gateway-silent',
      situation:
        "The gateway does not answer its protected-resource metadata (step 5): `{gateway}` is the document's `gatewayUrl`, and `{reason}` why, which varies.",
      refusal:
        'The gateway at {gateway} did not say which knowledge base it serves (/.well-known/oauth-protected-resource): {reason}',
    },
    {
      name: 'gateway-elsewhere',
      situation:
        "The gateway serves another knowledge base than the tree (step 5): `{gateway}` is the document's `gatewayUrl`, `{served}` the `resource` its metadata names, `{root}` the document's `root`, `{tree}` the tree's audience (`https://<domain>`, each `:` written `/`), and `{did}` the tree's DID.",
      refusal:
        'The gateway at {gateway} serves {served}, and the tree at {root} is {tree} ({did})',
    },
  ],
  unsent: [
    {
      name: 'too-large',
      situation:
        "A reply whose JSON is larger than a bus message may be: `{bytes}` is its size in bytes, and `{maxBodyBytes}` `POST /bus/emit`'s `x-xynolog-limits.maxBodyBytes` in the gateway's API.",
      message:
        'The answer could not be sent: it is {bytes} bytes, and a bus message may be {maxBodyBytes}',
    },
    {
      name: 'not-sent',
      situation:
        'Any other reply that cannot be sent, once the transport gives up, but a `mark:commit-ok`, which is logged and not answered (ARCHIVIST.md § Commands): `{why}` is why, which varies.',
      message: 'The answer could not be sent: {why}',
    },
  ],
  refusals: [
    {
      name: 'job-half-cited',
      operations: ['yield:create', 'mark:commit', 'mark:create-request'],
      situation:
        'A command that has one of `jobId` and `attempt` and not the other.',
      message:
        '{channel} refused: a write for a job names both `jobId` and `attempt`',
    },
    {
      name: 'unassigned-job',
      operations: ['yield:create', 'mark:commit', 'mark:create-request'],
      situation:
        'A command citing a job that the log of the resource it is checked against holds no `job:assigned` of, and that did not make the resource: `{jobId}` is the cited job, and `{resourceId}` that resource.',
      message:
        '{channel} refused: cites job {jobId}, but the log of {resourceId} holds no assignment of it, and the job did not make it',
    },
    {
      name: 'not-the-holder',
      operations: ['yield:create', 'mark:commit', 'mark:create-request'],
      situation:
        "A command citing a job that its sender was not the last to take: `{jobId}` is the cited job, `{holder}` the `holder` of its last `job:assigned`, and `{writer}` the command's sender.",
      message:
        "{channel} refused: job {jobId}'s recorded holder is {holder}, not the writer {writer}",
    },
    {
      name: 'attempt-not-open',
      operations: ['yield:create', 'mark:commit', 'mark:create-request'],
      situation:
        "A command citing an attempt of its sender's that is not the job's last, or is over: `{attempt}` is the attempt, and `{jobId}` the cited job.",
      message:
        '{channel} refused: attempt {attempt} of job {jobId} is not open',
    },
    {
      name: 'job-not-for-this',
      operations: ['yield:create', 'mark:commit', 'mark:create-request'],
      situation:
        'A command that writes what the cited job is not for (ARCHIVIST.md § What a job is for): `{jobId}` is the cited job, and `{resourceId}` the resource the command writes on, or, for `yield:create`, names in `generatedFrom`.',
      message:
        '{channel} refused: job {jobId} does not ask for this of {resourceId}',
    },
    {
      name: 'job-made-another',
      operations: ['yield:create'],
      situation:
        'A command citing a job that has made its resource, and that would record another than the one there: `{jobId}` is the cited job, and `{resourceId}` the resource it made.',
      message:
        '{channel} refused: job {jobId} has made {resourceId}, from other fields or other content',
    },
    {
      name: 'annotation-elsewhere',
      operations: ['mark:commit', 'mark:create-request'],
      situation:
        "An annotation whose target is not the resource the command names: `{source}` is the target's, and `{resourceId}` the command's.",
      message:
        '{channel} refused: an annotation is recorded on the resource it targets, {source}, and not on {resourceId}',
    },
    {
      name: 'sourceless-create',
      operations: ['yield:create'],
      situation:
        'A `yield:create` that cites a job and names no `generatedFrom.resourceId`.',
      message:
        'yield:create refused: a create citing a job must name the source resource its job was assigned on (generatedFrom.resourceId)',
    },
    {
      name: 'annotation-with-provenance',
      operations: ['mark:commit'],
      situation:
        "An annotation that arrives with a member the knowledge base sets: `{member}` is the first it has of `creator`, `generator`, `wasAttributedTo`, `instrument`, in that order, and `{annotationId}` is its `id`. What it was made with is said beside it, in the command's own `instrument`.",
      message:
        '{channel} refused: `{member}` on annotation {annotationId} is set by the knowledge base, never sent on an annotation',
    },
    {
      name: 'not-annotatable',
      operations: ['mark:create-request'],
      situation:
        "A target whose resource's content cannot be annotated: `{mediaType}` is its media type.",
      message: '"{mediaType}" cannot be annotated',
    },
    {
      name: 'update-not-the-display',
      operations: ['yield:update'],
      situation:
        "New content at a place the resource's display is not at, or for a resource the record holds no display of: `{uri}` is the URI.",
      message: "The resource's display is not at this storage URI: {uri}",
    },
    {
      name: 'storage-uri-scheme',
      operations: [
        'yield:create',
        'yield:clone-persist',
        'yield:clone-create',
        'yield:update',
      ],
      situation:
        'A storage URI that does not begin `file://`: `{uri}` is the URI.',
      message: 'Invalid storage URI (must start with file://): {uri}',
    },
    {
      name: 'storage-uri-outside',
      operations: [
        'yield:create',
        'yield:clone-persist',
        'yield:clone-create',
        'yield:update',
      ],
      situation:
        "A storage URI that begins `file://` and either names the working tree's root or has a `..` part: `{uri}` is the URI.",
      message:
        'Invalid storage URI (must name a file inside the working tree): {uri}',
    },
    {
      name: 'storage-uri-hidden',
      operations: [
        'yield:create',
        'yield:clone-persist',
        'yield:clone-create',
        'yield:update',
      ],
      situation:
        "A storage URI that is neither `storage-uri-scheme`'s nor `storage-uri-outside`'s and has a part that begins `.`, what prints nothing passed over, and is not `.` alone: the event log, the project file and git's own files are in such places. `{uri}` is the URI.",
      message:
        'Invalid storage URI (must not name a hidden file or directory): {uri}',
    },
    {
      name: 'storage-uri-taken',
      operations: ['yield:create', 'yield:clone-persist', 'yield:clone-create'],
      situation:
        'A new resource at a place a resource holds, by whatever name of the place, though that resource be archived or its file be gone: `{uri}` is the URI the command names.',
      message: 'Another resource is at this storage URI: {uri}',
    },
    {
      name: 'checksum-mismatch',
      operations: [
        'yield:create',
        'yield:clone-persist',
        'yield:clone-create',
        'yield:update',
      ],
      situation:
        "Content registered whose file is not the checksum expected: `{uri}` is the URI, `{expected}` the first 8 characters of the checksum expected, and `{actual}` the first 8 of the file's.",
      message:
        'Checksum mismatch for {uri}: expected {expected}... but got {actual}...\nThe file on disk differs from the recorded checksum. Has it been modified since staging?',
    },
    {
      name: 'entity-type-not-registered',
      operations: ['mark:update-entity-types'],
      situation:
        'Types to add that are not in the vocabulary: `{types}` is each that is not, in the order the command names them, joined by `, `.',
      message: 'Entity type not registered: {types}',
    },
    {
      name: 'resource-not-found',
      operations: [
        'browse:resource-requested',
        'browse:events-requested',
        'mark:create-request',
        'mark:commit',
        'mark:delete',
        'mark:archive',
        'mark:unarchive',
        'mark:update-entity-types',
        'bind:update-body',
        'job:append',
        'yield:create',
      ],
      code: 'not-found',
      situation:
        'A resource with no events; for `mark:create-request`, also one whose view holds no display, so names no media type to annotate; and for `yield:create`, one whose annotation `generatedFrom` names, which the new resource would be linked from.',
      message: 'Resource not found',
    },
    {
      name: 'annotated-resource-not-found',
      operations: [
        'browse:annotation-requested',
        'browse:annotation-history-requested',
      ],
      code: 'not-found',
      situation:
        "An annotation asked for on a resource the Archivist holds no view of: `{resourceId}` is the resource's id.",
      message: 'Resource {resourceId} not found in view storage',
    },
    {
      name: 'annotation-not-found',
      operations: [
        'browse:annotation-requested',
        'browse:annotation-history-requested',
      ],
      code: 'not-found',
      situation: "An annotation the resource's view does not hold.",
      message: 'Annotation not found',
    },
    {
      name: 'path-escapes',
      operations: ['browse:directory-requested'],
      situation: 'A path outside the working tree.',
      message: 'path escapes project root',
    },
    {
      name: 'path-not-found',
      operations: ['browse:directory-requested'],
      situation: 'A path of the working tree that is not there.',
      message: 'path not found',
    },
    {
      name: 'clone-source-not-found',
      operations: ['yield:clone-token-requested'],
      situation: 'A token asked for a resource with no view.',
      message: 'Resource not found',
    },
    {
      name: 'clone-content-not-found',
      operations: ['yield:clone-token-requested'],
      situation:
        'A token asked for a resource whose content is not in the working tree.',
      message: 'Resource content not found',
    },
    {
      name: 'invalid-token',
      operations: ['yield:clone-resource-requested', 'yield:clone-create'],
      situation:
        'A token the Archivist did not issue, or has forgotten or spent.',
      message: 'Invalid or expired token',
    },
    {
      name: 'token-expired',
      operations: ['yield:clone-resource-requested', 'yield:clone-create'],
      situation: 'A token issued more than fifteen minutes before.',
      message: 'Token expired',
    },
    {
      name: 'token-source-not-found',
      operations: ['yield:clone-resource-requested', 'yield:clone-create'],
      situation: 'A token whose resource is no longer held.',
      message: 'Source resource not found',
    },
    {
      name: 'conversation-not-found',
      operations: [
        'mark:name-conversation',
        'conversation:start-run',
        'conversation:call-tools',
        'conversation:return-tool',
        'conversation:end-run',
      ],
      code: 'not-found',
      situation: 'A conversation that has no turn: only a turn begins one.',
      message: 'Conversation not found',
    },
    {
      name: 'run-not-found',
      operations: [
        'yield:add-turn',
        'conversation:call-tools',
        'conversation:return-tool',
        'conversation:end-run',
      ],
      code: 'not-found',
      situation: 'A run the conversation does not have: `{runId}` is the run.',
      message: 'Run {runId} is not in the conversation',
    },
    {
      name: 'turn-not-found',
      operations: ['yield:add-turn', 'conversation:start-run'],
      code: 'not-found',
      situation:
        'A turn to come after, to answer or to show from that the conversation does not have: `{turnId}` is the turn. A conversation that has no turn yet has none to come after.',
      message: 'Turn {turnId} is not in the conversation',
    },
    {
      name: 'message-not-found',
      operations: ['yield:add-turn'],
      code: 'not-found',
      situation:
        'A turn whose message is a resource with no view, or with no display.',
      message: 'Resource not found',
    },
    {
      name: 'id-taken',
      operations: [
        'yield:add-turn',
        'conversation:start-run',
        'conversation:call-tools',
        'conversation:return-tool',
      ],
      situation:
        "An id the conversation has for something else, or for what another principal sent: `{kind}` is `turn`, `run` or `call`, and `{id}` the id. For `conversation:return-tool` it is a call that has another result. For `conversation:call-tools` it is the first call, in the command's order, whose id its run has, where the command is not the very one recorded; or whose id the command has twice.",
      message: 'Another {kind} is recorded under this id: {id}',
    },
    {
      name: 'run-over',
      operations: [
        'yield:add-turn',
        'conversation:call-tools',
        'conversation:return-tool',
        'conversation:end-run',
      ],
      situation:
        'A run that is over, by its turn or by its end, and whose ending is not this command: `{runId}` is the run.',
      message: 'Run {runId} is over',
    },
    {
      name: 'answer-elsewhere',
      operations: ['yield:add-turn'],
      situation:
        'A turn made by a run that does not come after the turn the run answers, next or further on: `{turnId}` is the turn the run answers, and `{runId}` the run.',
      message:
        'The turn does not come after turn {turnId}, which run {runId} answers',
    },
    {
      name: 'shown-elsewhere',
      operations: ['conversation:start-run'],
      situation:
        'A turn to show from that is not the turn the run answers, nor on the way back from it: `{turnId}` is the turn to show from, and `{answersTurnId}` the one the run answers.',
      message: 'Turn {turnId} is not on the way back from turn {answersTurnId}',
    },
    {
      name: 'not-a-given-text',
      operations: ['conversation:start-run'],
      situation:
        'A text the model is given by a resource that is not there, or was made as neither instructions nor tool definitions: `{resourceId}` is the resource.',
      message: 'Resource {resourceId} holds no text given to a model',
    },
    {
      name: 'call-not-found',
      operations: ['conversation:return-tool'],
      code: 'not-found',
      situation:
        'A result of a call the run did not make: `{callId}` is the call, and `{runId}` the run.',
      message: 'Run {runId} made no call {callId}',
    },
    {
      name: 'content-fixed',
      operations: ['yield:update'],
      situation:
        'New content for a resource made for a conversation: `{resourceId}` is the resource, and `{madeAs}` what it was made as.',
      message:
        'The content of resource {resourceId} does not change: it was made as {madeAs}',
    },
  ],
  unauthorized: {
    status: HttpStatus(401),
    error: 'unauthorized',
    presented: 'Bearer error="invalid_token"',
    absent: 'Bearer',
  },
  http: [
    {
      name: 'stream-listing-failed',
      method: 'GET',
      route: '/events',
      status: HttpStatus(500),
      situation: "A listing of the log's streams that failed.",
      error: 'stream listing failed',
    },
    {
      name: 'resource-events-bad-request',
      method: 'GET',
      route: '/events/resources/{resourceId}',
      status: HttpStatus(400),
      situation:
        'A `fromSequence` that is not an integer of at least 1 in decimal digits, or an id that is not one.',
      error:
        'resourceId path segment and integer fromSequence >= 1 are required',
    },
    {
      name: 'resource-events-read-failed',
      method: 'GET',
      route: '/events/resources/{resourceId}',
      status: HttpStatus(500),
      situation: 'A read of the stream that failed.',
      error: 'event read failed',
    },
    {
      name: 'vocabulary-events-bad-request',
      method: 'GET',
      route: '/events/vocabulary',
      status: HttpStatus(400),
      situation:
        'A `fromSequence` that is not an integer of at least 1 in decimal digits.',
      error: 'integer fromSequence >= 1 is required',
    },
    {
      name: 'vocabulary-events-read-failed',
      method: 'GET',
      route: '/events/vocabulary',
      status: HttpStatus(500),
      situation: 'A read of the stream that failed.',
      error: 'event read failed',
    },
    {
      name: 'principal-events-bad-request',
      method: 'GET',
      route: '/events/principals/{principalDid}',
      status: HttpStatus(400),
      situation:
        'A `fromSequence` that is not an integer of at least 1 in decimal digits, or an id that is not one.',
      error:
        'principalDid path segment and integer fromSequence >= 1 are required',
    },
    {
      name: 'principal-events-read-failed',
      method: 'GET',
      route: '/events/principals/{principalDid}',
      status: HttpStatus(500),
      situation: 'A read of the stream that failed.',
      error: 'event read failed',
    },
    {
      name: 'conversation-events-bad-request',
      method: 'GET',
      route: '/events/conversations/{conversationId}',
      status: HttpStatus(400),
      situation:
        'A `fromSequence` that is not an integer of at least 1 in decimal digits, or an id that is not one.',
      error:
        'conversationId path segment and integer fromSequence >= 1 are required',
    },
    {
      name: 'conversation-events-read-failed',
      method: 'GET',
      route: '/events/conversations/{conversationId}',
      status: HttpStatus(500),
      situation: 'A read of the stream that failed.',
      error: 'event read failed',
    },
    {
      name: 'content-read-failed',
      method: 'GET',
      route: '/resources/{id}/content',
      status: HttpStatus(500),
      situation: 'A file missing from the working tree.',
      error: 'content read failed',
    },
    {
      name: 'content-no-resource',
      method: 'GET',
      route: '/resources/{id}/content',
      status: HttpStatus(404),
      code: 'resource',
      situation: "No view of the resource: `{id}` is the path's id.",
      error: 'Resource not found: {id}',
    },
    {
      name: 'content-no-representation',
      method: 'GET',
      route: '/resources/{id}/content',
      status: HttpStatus(404),
      code: 'representation',
      situation:
        "A view with no display, or one with no storage URI, and a read whose `Accept` does not name `application/ld+json`: `{id}` is the path's id.",
      error: 'Resource representation not found: no storageUri for {id}',
    },
    {
      name: 'content-no-checksum',
      method: 'GET',
      route: '/resources/{id}/content',
      status: HttpStatus(404),
      code: 'representation',
      situation:
        "A `checksum` that none of the resource's representations has: `{id}` is the path's id, and `{checksum}` the checksum as it was asked.",
      error:
        'Resource representation not found: {id} holds none with checksum {checksum}',
    },
    {
      name: 'content-text-not-yet',
      method: 'GET',
      route: '/resources/{id}/content',
      status: HttpStatus(406),
      code: 'not-yet',
      situation:
        "A read with no `checksum` whose `Accept` allows an anchored text and nothing the resource has, where the text of its display's type is derived and none has been read from its present bytes: `{id}` is the path's id.",
      error:
        'Not acceptable: no anchored text of {id} has been read from its present content',
    },
    {
      name: 'content-no-such-type',
      method: 'GET',
      route: '/resources/{id}/content',
      status: HttpStatus(406),
      code: 'no-such-type',
      situation:
        "Any other read with no `checksum` whose `Accept` allows nothing the resource has: `{id}` is the path's id.",
      error:
        'Not acceptable: {id} holds no representation of a media type that Accept allows',
    },
    {
      name: 'content-range-not-satisfiable',
      method: 'GET',
      route: '/resources/{id}/content',
      status: HttpStatus(416),
      situation:
        "A `Range` that is answered 416 by contract/TRANSPORT-HTTP.md § A range of a resource's bytes: `{length}` is how many bytes the representation holds.",
      error: 'Range not satisfiable: the representation holds {length} bytes',
    },
    {
      name: 'annotations-not-found',
      method: 'GET',
      route: '/resources/{id}/annotations',
      status: HttpStatus(404),
      situation: 'No view of the resource, or an id that is not one.',
      error: 'Resource not found',
    },
    {
      name: 'upload-unattributed',
      method: 'POST',
      route: '/resources',
      status: HttpStatus(400),
      situation: 'An upload without `Xynolog-Principal`.',
      error:
        'Xynolog-Principal is required: the record attributes every resource to someone',
    },
    {
      name: 'upload-not-multipart',
      method: 'POST',
      route: '/resources',
      status: HttpStatus(400),
      situation: 'A body that is not `multipart/form-data`.',
      error: 'The body is not multipart/form-data',
    },
    {
      name: 'upload-unsupported-media',
      method: 'POST',
      route: '/resources',
      status: HttpStatus(400),
      situation:
        "A `format`, the display's or a further file's, whose media type is not one Xynolog knows: `{type}` is the media type.",
      error: 'Unsupported media type: {type}',
    },
    {
      name: 'upload-key-reused',
      method: 'POST',
      route: '/resources',
      status: HttpStatus(422),
      situation:
        "An `Idempotency-Key` whose resource was recorded from other fields or other bytes of the display, a copy's key sent with no clone token, or a new resource's sent with one.",
      error:
        'This Idempotency-Key names a resource recorded from other fields or other bytes',
    },
    {
      name: 'upload-source-not-found',
      method: 'POST',
      route: '/resources',
      status: HttpStatus(404),
      situation:
        'An upload that names an annotation it was made for, on a resource with no events.',
      error: 'Resource not found',
    },
    {
      name: 'upload-job-not-held',
      method: 'POST',
      route: '/resources',
      status: HttpStatus(412),
      situation:
        "An upload for a job in an attempt that its sender does not hold or that is over: `{refusal}` is the refusal's message, as `refusals` states it of `yield:create` for `unassigned-job`, `not-the-holder` or `attempt-not-open`.",
      error: '{refusal}',
    },
    {
      name: 'upload-job-not-for-this',
      method: 'POST',
      route: '/resources',
      status: HttpStatus(400),
      situation:
        "An upload that cites a job by one of `jobId` and `attempt`, cites one and names no resource it was made from, or is not what the job is for: `{refusal}` is the refusal's message, as `refusals` states it of `yield:create` for `job-half-cited`, `sourceless-create` or `job-not-for-this`.",
      error: '{refusal}',
    },
    {
      name: 'upload-job-made-another',
      method: 'POST',
      route: '/resources',
      status: HttpStatus(422),
      situation:
        "An upload for a job that has made its resource, from other fields or other bytes of the display: `{refusal}` is the refusal's message, as `refusals` states it of `yield:create` for `job-made-another`.",
      error: '{refusal}',
    },
    {
      name: 'upload-refused',
      method: 'POST',
      route: '/resources',
      status: HttpStatus(500),
      situation:
        "Bytes that could not be stored, the display's or a further file's, or a record that could not be written or is refused, a further file's or a link's among them: `{refusal}` says why. For a file that could not be stored it has the file's `storageUri`, and for a refused copy it is as `refusals` states it for `yield:clone-create`.",
      error: '{refusal}',
    },
    {
      name: 'representation-unattributed',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(400),
      situation: 'A file added without `Xynolog-Principal`.',
      error:
        'Xynolog-Principal is required: the record attributes every resource to someone',
    },
    {
      name: 'representation-not-multipart',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(400),
      situation: 'A body that is not `multipart/form-data`.',
      error: 'The body is not multipart/form-data',
    },
    {
      name: 'representation-unsupported-media',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(400),
      situation:
        'A `format` whose media type is not one Xynolog knows: `{type}` is the media type.',
      error: 'Unsupported media type: {type}',
    },
    {
      name: 'representation-not-an-anchored-text',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(400),
      situation:
        'An anchored text whose bytes do not unpack, as definitions/tables/text/unpack_cases.ml says: `{why}` is why, which varies.',
      error: 'The file is not an anchored text: {why}',
    },
    {
      name: 'representation-text-half-cited',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(400),
      situation:
        'An anchored text whose upload has one of `jobId` and `attempt` and not the other.',
      error: 'A text for a job names both `jobId` and `attempt`',
    },
    {
      name: 'representation-text-unassigned',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(412),
      situation:
        "An anchored text citing a job that the resource's log holds no `job:assigned` of, and that did not make the resource: `{jobId}` is the cited job, and `{resourceId}` the resource.",
      error:
        'The log of {resourceId} holds no assignment of job {jobId}, and the job did not make it',
    },
    {
      name: 'representation-text-not-the-holder',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(412),
      situation:
        "An anchored text citing a job that its sender was not the last to take: `{jobId}` is the cited job, `{holder}` the `holder` of its last `job:assigned`, and `{writer}` the upload's sender.",
      error: "Job {jobId}'s recorded holder is {holder}, not {writer}",
    },
    {
      name: 'representation-text-attempt-not-open',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(412),
      situation:
        "An anchored text citing an attempt of its sender's that is not the job's last, or is over: `{attempt}` is the attempt, and `{jobId}` the cited job.",
      error: 'Attempt {attempt} of job {jobId} is not open',
    },
    {
      name: 'representation-text-of-another-job',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(400),
      situation:
        'An anchored text citing a job that is not for the text of this resource (ARCHIVIST.md § What a job is for): `{jobId}` is the cited job, and `{resourceId}` the resource.',
      error: 'Job {jobId} does not ask for the text of {resourceId}',
    },
    {
      name: 'representation-text-not-derived',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(400),
      situation:
        "An anchored text for a resource whose display has none: `{type}` is the display's media type, or `no display`.",
      error: "This resource's text is not derived: {type}",
    },
    {
      name: 'representation-text-of-other-content',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(400),
      situation:
        "An anchored text whose `contentChecksum` is that of no content the resource's log has given its display.",
      error: 'This text was read from content the resource never had',
    },
    {
      name: 'representation-text-replaced',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(409),
      situation:
        'An anchored text whose `replaces` is not the checksum of the one its content has, or that has none where its content has one: `{checksum}` is the checksum of the one that content has, or `none`.',
      error: 'This content has another anchored text: {checksum}',
    },
    {
      name: 'representation-no-resource',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(404),
      situation: 'No view of the resource, or an id that is not one.',
      error: 'Resource not found',
    },
    {
      name: 'representation-refused',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(500),
      situation:
        'Bytes that could not be stored, or a record that is refused: `{refusal}` says why, and has the `storageUri` of a file that could not be stored.',
      error: '{refusal}',
    },
    {
      name: 'message-unattributed',
      method: 'PUT',
      route: '/conversations/{conversationId}/turns/{turnId}',
      status: HttpStatus(400),
      situation: 'A message without `Xynolog-Principal`.',
      error:
        'Xynolog-Principal is required: the record attributes every resource to someone',
    },
    {
      name: 'message-not-an-id',
      method: 'PUT',
      route: '/conversations/{conversationId}/turns/{turnId}',
      status: HttpStatus(400),
      situation:
        "An id of the path that is not one: `{name}` is the path's parameter, `conversationId` or `turnId`.",
      error: '{name} is not an id',
    },
    {
      name: 'message-not-multipart',
      method: 'PUT',
      route: '/conversations/{conversationId}/turns/{turnId}',
      status: HttpStatus(400),
      situation: 'A body that is not `multipart/form-data`.',
      error: 'The body is not multipart/form-data',
    },
    {
      name: 'message-unsupported-media',
      method: 'PUT',
      route: '/conversations/{conversationId}/turns/{turnId}',
      status: HttpStatus(400),
      situation:
        'A `format` whose media type is not one Xynolog knows: `{type}` is the media type.',
      error: 'Unsupported media type: {type}',
    },
    {
      name: 'message-misplaced',
      method: 'PUT',
      route: '/conversations/{conversationId}/turns/{turnId}',
      status: HttpStatus(409),
      situation:
        'A turn the conversation cannot take: `{refusal}` is as `refusals` states it for `yield:add-turn`, where that is `turn-not-found`, `run-not-found`, `run-over` or `answer-elsewhere`.',
      error: '{refusal}',
    },
    {
      name: 'message-another',
      method: 'PUT',
      route: '/conversations/{conversationId}/turns/{turnId}',
      status: HttpStatus(422),
      situation:
        'A turn the conversation has, sent by another principal, with other fields or with other bytes: `{turnId}` is the turn. What was sent with the same two ids and recorded without its turn is held to the same.',
      error: 'Another turn is recorded under this id: {turnId}',
    },
    {
      name: 'message-refused',
      method: 'PUT',
      route: '/conversations/{conversationId}/turns/{turnId}',
      status: HttpStatus(500),
      situation:
        'Bytes that could not be stored, or a record that is refused: `{refusal}` says why.',
      error: '{refusal}',
    },
    {
      name: 'given-unattributed',
      method: 'POST',
      route: '/given-texts',
      status: HttpStatus(400),
      situation: 'A text without `Xynolog-Principal`.',
      error:
        'Xynolog-Principal is required: the record attributes every resource to someone',
    },
    {
      name: 'given-not-multipart',
      method: 'POST',
      route: '/given-texts',
      status: HttpStatus(400),
      situation: 'A body that is not `multipart/form-data`.',
      error: 'The body is not multipart/form-data',
    },
    {
      name: 'given-no-text',
      method: 'POST',
      route: '/given-texts',
      status: HttpStatus(400),
      situation: 'A text that is empty or not UTF-8.',
      error: 'The text is empty, or is not UTF-8',
    },
    {
      name: 'given-not-json',
      method: 'POST',
      route: '/given-texts',
      status: HttpStatus(400),
      situation: 'Tool definitions that are not JSON.',
      error: 'The tool definitions are not JSON',
    },
    {
      name: 'given-made-otherwise',
      method: 'POST',
      route: '/given-texts',
      status: HttpStatus(422),
      situation:
        'A text the record holds as the other kind: `{madeAs}` is what it was made as.',
      error: 'This text is recorded as another kind: {madeAs}',
    },
    {
      name: 'given-refused',
      method: 'POST',
      route: '/given-texts',
      status: HttpStatus(500),
      situation:
        'A text that could not be stored, or a record that is refused: `{refusal}` says why.',
      error: '{refusal}',
    },
    {
      name: 'conversation-read-not-found',
      method: 'GET',
      route: '/conversations/{conversationId}',
      status: HttpStatus(404),
      situation: 'A conversation that has no turn, or an id that is not one.',
      error: 'Conversation not found',
    },
    {
      name: 'run-read-no-conversation',
      method: 'GET',
      route: '/conversations/{conversationId}/runs/{runId}',
      status: HttpStatus(404),
      situation: 'A conversation that has no turn, or an id that is not one.',
      error: 'Conversation not found',
    },
    {
      name: 'run-read-not-found',
      method: 'GET',
      route: '/conversations/{conversationId}/runs/{runId}',
      status: HttpStatus(404),
      situation:
        'A run the conversation does not have, or an id that is not one.',
      error: 'Run not found',
    },
    {
      name: 'upload-anchored-text-type',
      method: 'POST',
      route: '/resources',
      status: HttpStatus(400),
      situation:
        'The display, or a further, file whose `format` is the media type of an anchored text, and which is not added as one: `{type}` is the media type.',
      error: "This media type is an anchored text's: {type}",
    },
    {
      name: 'upload-place-invalid',
      method: 'POST',
      route: '/resources',
      status: HttpStatus(400),
      situation:
        "The display's, or a `representation` part's, `storageUri` that names no place an upload may: `{refusal}` is the refusal's message, as `refusals` states it for `storage-uri-scheme`, `storage-uri-outside` or `storage-uri-hidden`.",
      error: '{refusal}',
    },
    {
      name: 'upload-place-taken',
      method: 'POST',
      route: '/resources',
      status: HttpStatus(409),
      situation:
        "The display's, or a `representation` part's, `storageUri` where another file is, by whatever name of the place: the storage-uri index has an entry for it, or the working tree has something there that is neither a file of these bytes nor an empty one, or a file or a link to nothing where one of its directories would be. Another file of the same upload that is to be there, inside it or around it, is such a file too. `{uri}` is the URI.",
      error: 'Another file is at this storage URI: {uri}',
    },
    {
      name: 'upload-place-empty',
      method: 'POST',
      route: '/resources',
      status: HttpStatus(409),
      situation:
        "The display's, or a `representation` part's, `storageUri` where an empty file is that no resource holds, and the bytes sent are not empty. `{uri}` is the URI.",
      error: 'An empty file is at this storage URI: {uri}',
    },
    {
      name: 'representation-anchored-text-type',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(400),
      situation:
        'A file whose `format` is the media type of an anchored text, and which is not added as one: `{type}` is the media type.',
      error: "This media type is an anchored text's: {type}",
    },
    {
      name: 'message-anchored-text-type',
      method: 'PUT',
      route: '/conversations/{conversationId}/turns/{turnId}',
      status: HttpStatus(400),
      situation:
        "A message's file whose `format` is the media type of an anchored text, and which is not added as one: `{type}` is the media type.",
      error: "This media type is an anchored text's: {type}",
    },
    {
      name: 'representation-place-invalid',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(400),
      situation:
        "A `storageUri` that names no place an upload may: `{refusal}` is the refusal's message, as `refusals` states it for `storage-uri-scheme`, `storage-uri-outside` or `storage-uri-hidden`.",
      error: '{refusal}',
    },
    {
      name: 'representation-place-taken',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(409),
      situation:
        'A `storageUri` where another file is, by whatever name of the place: the storage-uri index has an entry for it, or the working tree has something there that is neither a file of these bytes nor an empty one, or a file or a link to nothing where one of its directories would be. `{uri}` is the URI.',
      error: 'Another file is at this storage URI: {uri}',
    },
    {
      name: 'representation-place-empty',
      method: 'POST',
      route: '/resources/{id}/representations',
      status: HttpStatus(409),
      situation:
        'A `storageUri` where an empty file is that no resource holds, and the bytes sent are not empty. `{uri}` is the URI.',
      error: 'An empty file is at this storage URI: {uri}',
    },
  ],
  logged: [
    {
      name: 'not-an-event',
      level: 'warn',
      situation:
        "A line of the log that is not an event, found when the views are rebuilt: `{path}` is its event file's path, and `{line}` its line number, counted from 1.",
      message: 'The event log holds something that is not an event',
      fields: {
        what: '{path} line {line} is not an event',
      },
    },
    {
      name: 'directory-not-flushed',
      level: 'warn',
      situation:
        'The first directory in the life of the process that the storage under it cannot flush, as the system says with `EINVAL`: `{directory}` is its path. The Archivist flushes the root when it starts, so each start on such storage logs this.',
      message:
        'This storage cannot flush a directory: a power cut may take files made shortly before it, new resources and their history among them',
      fields: {
        directory: '{directory}',
      },
    },
  ],
};

/** protocol/specs/src/dispatcher/messages.json, as `DispatcherMessages` types it. */
export const DISPATCHER_MESSAGES: tables['DispatcherMessages'] = {
  $comment:
    "The words of the dispatcher's own refusals (JOBS.md § Channels): for each situation it refuses an operation in itself, the operations, the `message` of the CommandError it replies with on the operation's failure channel, and its `code` where it carries one, word for word. A refusal the dispatcher relays carries the relayed words, not these: a vocabulary read's failure (for an Archivist that is not connected, definitions/tables/gateway/messages.ml's failure `peer-unavailable`), and the store's error. A text's `{name}` is filled as the row's `situation` says. `errors` is each error the dispatcher writes into a job's record on its own, with its failure class.",
  refusals: [
    {
      name: 'without-user',
      operations: [
        'job:create',
        'job:take',
        'job:claim',
        'job:settle',
        'job:cancel-requested',
        'job:register-workers',
      ],
      situation:
        "A request with no `_userId`, refused before anything else is looked at: each of these says who asks. The gateway stamps `_userId` on every frame it accepts, so only a frame that reached the bus around it is refused so. `{operation}` is the request's channel.",
      message: '{operation} missing _userId (gateway injection)',
    },
    {
      name: 'entity-type-not-registered',
      operations: ['job:create', 'job:ask'],
      situation:
        'A `mark` linking job, or a `yield` job, naming entity types that are not registered (checks 2 and 5): `{types}` is each that is not, in the order the job names them, joined by `, `.',
      message: 'Entity type not registered: {types}',
    },
    {
      name: 'tag-schema-not-registered',
      operations: ['job:create', 'job:ask'],
      situation:
        'A `mark` tagging job whose `schemaId` names no registered tag schema (check 3): `{schemaId}` is the `schemaId`.',
      message: 'Tag schema not registered: {schemaId}',
    },
    {
      name: 'yield-parameter',
      operations: ['job:create', 'job:ask'],
      situation:
        'A `yield` job that yields a resource, given parameters GenerationJobParams does not name (check 4): `{params}` is each, in the order the job gives them, joined by `, `.',
      message: 'a yield job takes no parameter {params}',
    },
    {
      name: 'job-too-large',
      operations: ['job:create', 'job:ask', 'job:settle'],
      situation:
        'A job that no message could carry to its holder, with its `context` and with all it can gain by its end (check 6). And a `job:settle` that says a job is completed, with a result that the job has no room for.',
      message: 'The job is too large to be told of',
    },
    {
      name: 'none-pending',
      operations: ['job:claim'],
      code: 'none-pending',
      situation:
        'A `job:claim` for a worker that takes none of the jobs that wait: a decline, not an error.',
      message: 'No pending job matches the claim',
    },
    {
      name: 'not-registered',
      operations: ['job:claim'],
      code: 'not-registered',
      situation:
        'A `job:claim` for a worker that its account has not registered, or no longer.',
      message: 'The worker is not registered',
    },
    {
      name: 'job-not-found',
      operations: [
        'job:status-requested',
        'job:take',
        'job:settle',
        'job:cancel-requested',
      ],
      code: 'not-found',
      situation:
        'A request naming a job the queue holds no record of, never created or let go of, or one it keeps no longer and has yet to delete.',
      message: 'Job not found',
    },
    {
      name: 'result-of-another',
      operations: ['job:settle'],
      situation:
        'A `job:settle` that says a job is completed, with the result of another kind of job than it is.',
      message: "The result is another kind of job's",
    },
    {
      name: 'no-answer-in-time',
      operations: [
        'job:take',
        'job:claim',
        'job:settle',
        'job:cancel-requested',
      ],
      code: 'peer-unavailable',
      situation:
        "The Archivist did not answer in time, or the queue's own store did not: `{who}` is `Archivist` or `queue's store`. Where the Archivist answers that it cannot write, the refusal has this code and the Archivist's words.",
      message: 'The {who} did not answer in time',
    },
    {
      name: 'list-not-sent',
      operations: ['job:list-requested'],
      situation:
        'A page of a `job:list-requested` that could not be sent, once the transport gives up: `{why}` is why.',
      message: 'The page could not be sent: {why}',
    },
  ],
  errors: [
    {
      name: 'given-back-once-made',
      situation:
        'Whoever held a job that makes a resource gave it back, with no stop asked for, once its resource was made. Nobody else could make it again, or finish it.',
      error: 'The job was given back after its resource was made',
      failureClass: 'deterministic',
    },
  ],
};

/** protocol/specs/src/embedding/requests.json, as `EmbeddingRequests` types it. */
export const EMBEDDING_REQUESTS: tables['EmbeddingRequests'] = {
  $comment:
    "How a service asks its embedding provider for vectors (SMELTER.md § The embedding provider), as `xynolog-vectors` asks for every service that embeds. `providers` states, for each kind of provider, how many texts a request carries and how many requests are made of it at once. `requestSeconds` is each request's own time. `busy` is which statuses say a provider is busy, and how long a request for documents waits before each asking again. `startAgain` is how many times a starting service asks again a provider that is still fetching its model, or still starting.",
  providers: {
    ollama: {
      textsPerRequest: 128,
      atOnce: 1,
    },
    voyage: {
      textsPerRequest: 128,
      atOnce: 4,
    },
  },
  requestSeconds: 15,
  busy: {
    statuses: [429, 503],
    againAfterSeconds: [1, 2, 4],
  },
  startAgain: 12,
};

/** protocol/specs/src/gateway/media-token.json, as `GatewayMediaToken` types it. */
export const GATEWAY_MEDIA_TOKEN: tables['GatewayMediaToken'] = {
  $comment:
    "The media token (the `mediaToken` scheme of the gateway's document): what `POST /api/tokens/media` answers, and the one credential `GET /api/resources/{id}` takes in its `token` query parameter. It is a JSON Web Token with `header`, signed by HS256 with the first key of the gateway's `JWT_SECRET` ring, which signs nothing else; it is accepted under any key of the ring. Its claims are `claims`, with `{domain}` the domain the gateway's document names, `{resourceId}` the resource it was asked for and `{checksum}` the checksum of the one file of it that it was asked for, and `iat`, the second it was minted, and `exp`, `lifetimeSeconds` later. The gateway accepts one with no leeway on `exp`, whose `purpose`, `iss`, `sub` and `checksum` are these, `sub` the resource the path names and `checksum` the one the query names; anything else is refused (definitions/tables/gateway/messages.ml, `refused-media-token`), and anywhere else a media token is no credential.",
  header: {
    alg: 'HS256',
    typ: 'JWT',
  },
  claims: {
    purpose: 'media',
    iss: '{domain}',
    sub: '{resourceId}',
    checksum: '{checksum}',
  },
  lifetimeSeconds: 3600,
};

/** protocol/specs/src/gateway/messages.json, as `GatewayMessages` types it. */
export const GATEWAY_MESSAGES: tables['GatewayMessages'] = {
  $comment:
    "The words of the gateway's own refusals (TRANSPORT-HTTP.md § Errors): for each situation it refuses a request in itself, the status, the ErrorResponse's (or LimitRefusal's) `error`, and its `code` and `hint` where it carries them, word for word. A refusal the gateway relays from the Archivist carries the Archivist's words, not these, and a refusal of one of these situations carries no other text. A text's `{name}` is filled as the row's `situation` says. What the gateway logs of a refusal is its own: a refused token is told only that it was refused, and its log says why. `failures` is each failure frame the gateway delivers itself on the stream of the client whose request it answers, in place of an answer nobody can give. `challenges` is the `WWW-Authenticate` of each 401, in the form the Unauthorized response states; a 429 that replaces a 401 carries none.",
  messages: [
    {
      name: 'no-credential',
      status: HttpStatus(401),
      situation:
        'A protected operation, asked with no credential: no `Authorization` header, a scheme that is not `Bearer`, a `Bearer` with no token, or a media token anywhere it is not accepted.',
      error: 'Unauthorized',
      hint: 'Authentication required: send an `Authorization: Bearer <token>` header. A raw browser navigation to a protected resource is unauthenticated.',
    },
    {
      name: 'refused-token',
      status: HttpStatus(401),
      situation: 'A bearer token the gateway does not accept.',
      error: 'Invalid token',
    },
    {
      name: 'refused-media-token',
      status: HttpStatus(401),
      situation:
        'A media token `GET /api/resources/{id}` does not accept: expired, of another knowledge base, of another resource, of another file than the read names or on a read that names none, or not one.',
      error: 'Invalid media token',
    },
    {
      name: 'refusal-rate',
      status: HttpStatus(429),
      code: 'refusal-rate',
      situation:
        'Any of the 401s above, once the refusals its holder has had have used their allowance.',
      error:
        "The credential was refused, and its holder's refused requests have used their allowance",
    },
    {
      name: 'not-json',
      status: HttpStatus(400),
      situation: 'An operation whose body is JSON, given one that is not.',
      error: 'The body is not JSON',
    },
    {
      name: 'no-idempotency-key',
      status: HttpStatus(400),
      situation:
        'An operation that requires an `Idempotency-Key`, asked without one.',
      error: 'The request carries no Idempotency-Key',
    },
    {
      name: 'idempotency-key-not-text',
      status: HttpStatus(400),
      situation:
        'An `Idempotency-Key` with a character that is not visible ASCII.',
      error: 'The Idempotency-Key is not text: only visible ASCII characters',
    },
    {
      name: 'idempotency-key-length',
      status: HttpStatus(400),
      situation:
        "An `Idempotency-Key` shorter or longer than its parameter allows: `{minLength}` and `{maxLength}` are its schema's.",
      error:
        'The Idempotency-Key must be {minLength} to {maxLength} characters',
    },
    {
      name: 'not-an-id',
      status: HttpStatus(400),
      situation:
        "An upload to a conversation or a turn whose id in the path is not one: `{name}` is the path's parameter, `conversationId` or `turnId`. The Archivist is not asked.",
      error: '{name} is not an id',
    },
    {
      name: 'unknown-channel',
      status: HttpStatus(400),
      situation:
        'An emit on a channel the bus registry does not register: `{channel}` is the one it named.',
      error: 'Unknown channel: {channel}',
    },
    {
      name: 'not-emitted',
      status: HttpStatus(400),
      situation:
        "An emit on a channel no principal may emit through the gateway: one that never leaves a process, or one the gateway publishes itself (the bus registry's `mayEmit`). `{channel}` is the one it named.",
      error: '{channel} is not emitted through the gateway',
    },
    {
      name: 'emit-forbidden',
      status: HttpStatus(403),
      situation:
        "An emit on a channel only a principal holding a role may emit, by one whose token does not carry it (the bus registry's `mayEmit`): `{channel}` is the channel, and `{role}` the role.",
      error: 'Only a principal holding {role} may emit {channel}',
    },
    {
      name: 'invalid-payload',
      status: HttpStatus(400),
      situation:
        "An emit whose payload its channel's schema refuses: `{channel}` is the channel, and `{problems}` each refusal, as `<the JSON Pointer of what is refused, or root>: <the refusal>`, joined by `; `. A member that is missing, or that its object may not have, is refused of the object, and the refusal names the member. Where a schema is one of several, the refusals are those of the one the value says it is. An object says it by the member the schema's `discriminator` names; where that member is missing, or says none of them, that is the one refusal. Any other value says it by what it is and holds: one of the several is ruled out by the value's JSON type, by a member of the value that it has not and another has, and by what a member holds, where it refuses that and another takes it. Where none is left, or more than one, the one refusal is that the value is none of them.",
      error: 'Invalid payload for {channel}: {problems}',
    },
    {
      name: 'correlation-without-client',
      status: HttpStatus(400),
      situation:
        'An emit that carries a `correlationId` and no `clientId`: `{channel}` is its channel.',
      error: 'clientId is required to emit {channel} with a correlationId',
    },
    {
      name: 'no-subscription',
      status: HttpStatus(400),
      situation: 'A subscription with no global channel and no scoped entry.',
      error: 'At least one global channel or scoped entry is required',
    },
    {
      name: 'duplicate-scope',
      status: HttpStatus(400),
      situation:
        'A subscription whose `scoped` names one scope twice: `{scope}` is that scope.',
      error: 'duplicate scope "{scope}" in matrix',
    },
    {
      name: 'not-found',
      status: HttpStatus(404),
      situation:
        'A path the gateway does not serve, or a method a path it serves does not take.',
      error: 'Not found',
    },
    {
      name: 'resource-not-found',
      status: HttpStatus(404),
      code: 'resource',
      situation:
        'A resource the knowledge base does not hold: an `{id}` that is no ResourceId, one the Archivist holds no view of, or one whose bytes the Archivist answers it does not hold the resource of.',
      error: 'Resource not found',
    },
    {
      name: 'conversation-not-found',
      status: HttpStatus(404),
      situation:
        'A conversation the knowledge base does not hold: a `{conversationId}` that is no ConversationId, or one the Archivist answers it does not hold.',
      error: 'Conversation not found',
    },
    {
      name: 'run-not-found',
      status: HttpStatus(404),
      situation:
        'A run a conversation the knowledge base holds does not have: a `{runId}` that is no RunId, or one the Archivist answers the conversation does not have.',
      error: 'Run not found',
    },
    {
      name: 'representation-not-found',
      status: HttpStatus(404),
      code: 'representation',
      situation:
        'A resource the knowledge base holds, whose bytes the Archivist answers it does not hold, or which has no representation with the `checksum` asked for.',
      error: 'Resource representation not found',
    },
    {
      name: 'correlation-claimed',
      status: HttpStatus(409),
      situation:
        'An emit whose `correlationId` another client has claimed: `{correlationId}` is it.',
      error: 'correlationId {correlationId} is already claimed',
    },
    {
      name: 'too-large',
      status: HttpStatus(413),
      situation:
        "A body larger than its operation's `maxBodyBytes`, which `{maxBodyBytes}` is.",
      error:
        "The body is larger than {maxBodyBytes} bytes, this operation's maxBodyBytes",
    },
    {
      name: 'idempotency-key-reused',
      status: HttpStatus(422),
      code: 'unprocessable',
      situation:
        'An emit sent again under its `Idempotency-Key` with another body.',
      error: 'This Idempotency-Key was first sent with another body',
    },
    {
      name: 'emit-rate',
      status: HttpStatus(429),
      code: 'emit-rate',
      situation: "An emit past its principal's emit-rate bucket.",
      error: "This principal's emits have used its bucket",
    },
    {
      name: 'unanswered-requests',
      status: HttpStatus(429),
      code: 'unanswered-requests',
      situation:
        "A request on the bus past its client's unanswered requests: `{max}` is the most it may hold.",
      error: 'client has {max} unanswered requests; retry when one settles',
    },
    {
      name: 'streams',
      status: HttpStatus(429),
      code: 'streams',
      situation: 'A subscription past the streams its principal may hold.',
      error: 'This principal holds as many streams as it may',
    },
    {
      name: 'internal',
      status: HttpStatus(500),
      situation: "A fault of the gateway's own; its log says what.",
      error: 'Internal server error',
    },
    {
      name: 'content-store-unavailable',
      status: HttpStatus(503),
      situation:
        'A read or an upload the Archivist did not answer as its API states: it could not be reached, it did not answer in time, it refused the gateway, or it answered what its API does not; or the gateway could not get its own service token to ask it with.',
      error: 'Content store unavailable',
    },
    {
      name: 'plane-unavailable',
      status: HttpStatus(503),
      situation:
        "An emit, or anything that reads or writes a table the replicas share, while the signal plane's broker is not connected.",
      error: 'The signal plane is unavailable: its broker is not connected',
    },
    {
      name: 'capacity',
      status: HttpStatus(503),
      code: 'capacity',
      situation: 'A subscription past the queued bytes the gateway can hold.',
      error: 'The gateway holds as many queued bytes as it can',
    },
  ],
  failures: [
    {
      name: 'peer-unavailable',
      code: 'peer-unavailable',
      situation:
        "A request on the bus that no subscriber answers: `{channel}` is the request's channel. Its payload carries no stamp.",
      message:
        'No subscriber for {channel}: the service that answers it is not connected',
    },
  ],
  challenges: {
    noCredential:
      'Bearer resource_metadata="{origin}/.well-known/oauth-protected-resource"',
    refused:
      'Bearer error="invalid_token", resource_metadata="{origin}/.well-known/oauth-protected-resource"',
  },
};

/** protocol/specs/src/gateway/response-headers.json, as `GatewayResponseHeaders` types it. */
export const GATEWAY_RESPONSE_HEADERS: tables['GatewayResponseHeaders'] = {
  $comment:
    "The headers the gateway puts on every response it sends (TRANSPORT-HTTP.md § Every response): on every route, whatever its status, a success, an error, bytes and a stream alike. `every` is each header every response carries, with its value, exactly: the security headers, and CORS that is open to every origin and lets its pages read each header an answer is declared to carry (`Access-Control-Expose-Headers`: a browser hides from them all but the few it shows to any page). `requestId` is the header that names the request: a new UUID for each request, in lower case with hyphens, which each line the gateway logs while it answers the request carries as its `requestId` (definitions/tables/service_telemetry/log_lines.ml). `absent` is each header no response carries: the API is bearer-only, so no origin can ride a browser's ambient credentials. `preflight` is how the gateway answers an `OPTIONS` request, before it routes it and whatever its path: with its `status` and no body, every header of `every` and `requestId`, each of its `headers`, and, when the request carries the header an `echoes` entry names, that entry's header with the request header's value, and then a `Vary` of `vary`.",
  every: [
    {
      name: 'Access-Control-Allow-Origin',
      value: '*',
    },
    {
      name: 'Access-Control-Expose-Headers',
      value:
        'Accept-Ranges, Content-Location, Content-Range, Retry-After, Vary, WWW-Authenticate, X-Request-ID',
    },
    {
      name: 'X-Frame-Options',
      value: 'DENY',
    },
    {
      name: 'X-Content-Type-Options',
      value: 'nosniff',
    },
    {
      name: 'Strict-Transport-Security',
      value: 'max-age=31536000; includeSubDomains',
    },
    {
      name: 'Content-Security-Policy',
      value:
        "default-src 'none'; frame-ancestors 'none'; base-uri 'none'; form-action 'none'",
    },
    {
      name: 'X-XSS-Protection',
      value: '1; mode=block',
    },
    {
      name: 'Referrer-Policy',
      value: 'no-referrer',
    },
    {
      name: 'Permissions-Policy',
      value:
        'camera=(), geolocation=(), microphone=(), payment=(), usb=(), interest-cohort=()',
    },
  ],
  requestId: 'X-Request-ID',
  absent: ['Access-Control-Allow-Credentials'],
  preflight: {
    status: HttpStatus(204),
    headers: [
      {
        name: 'Access-Control-Allow-Methods',
        value: 'GET,HEAD,PUT,POST,DELETE,PATCH',
      },
    ],
    echoes: [
      {
        name: 'Access-Control-Allow-Headers',
        of: 'Access-Control-Request-Headers',
      },
    ],
    vary: 'Access-Control-Request-Headers',
  },
};

/** protocol/specs/src/graph/schema.json, as `GraphSchema` types it. */
export const GRAPH_SCHEMA: tables['GraphSchema'] = {
  $comment:
    "The shape of the graph every store keeps (WEAVER.md § What the graph holds), as a reader of a store finds it: each kind of node by its label, the property it is one of its kind by (`key`) and the properties a reader finds one by (`lookups`); each kind of relationship by its type, the kind of node it goes from and the kind it goes to; and the stub. What a node holds is its codec row, the `properties` and `json` of definitions/tables/graph/codec_cases.ml's part that `row` names; a node without a row holds its key alone. How a store spells a node, a list or a property is its own dialect, as definitions/tables/graph/codec_cases.ml says of a row. What a link, a turn or a conversation goes to and the graph has not been given yet is a stub: a node holding its key and the marker, `true`, and nothing else. It is not a resource the graph holds: no read answers it, lists it, counts it or follows it. Storing the resource fills it in, and the marker goes. A store makes what else it likes of its own, such as a second label or an index; no reader reads it.",
  nodes: {
    resource: {
      label: 'Resource',
      row: 'resourceStored',
      key: 'id',
      lookups: ['name', 'entityTypes'],
    },
    annotation: {
      label: 'Annotation',
      row: 'annotationStored',
      key: 'id',
      lookups: ['resourceId'],
    },
    entityType: {
      label: 'EntityType',
      key: 'name',
      lookups: [],
    },
    conversation: {
      label: 'Conversation',
      row: 'conversationStored',
      key: 'id',
      lookups: [],
    },
    turn: {
      label: 'Turn',
      row: 'turnStored',
      key: 'id',
      lookups: ['conversationId'],
    },
  },
  relationships: {
    belongsTo: {
      type: 'BELONGS_TO',
      from: 'annotation',
      to: 'resource',
      says: "The resource the annotation is on, the one its row's `resourceId` names. An annotation has one.",
    },
    references: {
      type: 'REFERENCES',
      from: 'annotation',
      to: 'resource',
      says: "The resource the annotation links to, the one its row's `source` names, held or a stub. An annotation has one where its row has a `source`, and none where it has not.",
    },
    taggedAs: {
      type: 'TAGGED_AS',
      from: 'annotation',
      to: 'entityType',
      says: "One of the annotation's entity tags, the entity type of that name. An annotation has one to each of its tags.",
    },
    partOf: {
      type: 'PART_OF',
      from: 'turn',
      to: 'conversation',
      says: "The conversation the turn is in, the one its row's `conversationId` names. A turn has one.",
    },
    comesAfter: {
      type: 'COMES_AFTER',
      from: 'turn',
      to: 'turn',
      says: 'The turn, of the same conversation, that the turn comes after. A turn has one, or none where it begins its conversation. Two turns that come after one are two branches.',
    },
    hasMessage: {
      type: 'HAS_MESSAGE',
      from: 'turn',
      to: 'resource',
      says: "The resource that is the turn's message, held or a stub. A turn has one.",
    },
    wasGiven: {
      type: 'WAS_GIVEN',
      from: 'conversation',
      to: 'resource',
      says: 'A text a model was given in the conversation, held or a stub. A conversation has one to each text, however many of its runs were given it.',
    },
  },
  stub: {
    node: 'resource',
    marker: 'stub',
  },
};

/** protocol/specs/src/inference/provider-keys.json, as `InferenceProviderKeys` types it. */
export const INFERENCE_PROVIDER_KEYS: tables['InferenceProviderKeys'] = {
  $comment:
    "Which inference providers take a key (WORKER-SERVICE.md B4, LIBRARIAN.md § Settings), as each factory that makes an engine's client decides it: a key is the value of the variable an engine's `apiKeyEnv` names. A client of a provider that `always` takes one is refused where none is given (definitions/tables/worker/messages.ml's `key-required`). The companies' APIs always take one. A llama.cpp server and a vLLM server take one where whoever runs it set one. An Ollama takes none. `called` is what a service's words call a provider, `key-required`'s `{called}` among them.",
  providers: {
    anthropic: {
      key: 'always',
      called: 'Anthropic',
    },
    google: {
      key: 'always',
      called: 'Google',
    },
    llamacpp: {
      key: 'where-set',
      called: 'llama.cpp',
    },
    ollama: {
      key: 'never',
      called: 'Ollama',
    },
    openai: {
      key: 'always',
      called: 'OpenAI',
    },
    together: {
      key: 'always',
      called: 'Together',
    },
    vllm: {
      key: 'where-set',
      called: 'vLLM',
    },
  },
};

/** protocol/specs/src/jobs/budgets.json, as `JobsBudgets` types it. */
export const JOBS_BUDGETS: tables['JobsBudgets'] = {
  $comment:
    "The retry budget of each kind of job (JOBS.md § The record): the `maxRetries` the dispatcher writes into a new job's record. One row for `mark` jobs, and one for each thing a `yield` job yields (JobYield). Whether a failed attempt is retried within the budget is definitions/tables/jobs/retry_cases.ml's.",
  budgets: [
    {
      jobType: 'mark',
      maxRetries: 1,
    },
    {
      jobType: 'yield',
      yields: 'resource',
      maxRetries: 1,
    },
    {
      jobType: 'yield',
      yields: 'anchored-text',
      maxRetries: 1,
    },
  ],
};

/** protocol/specs/src/jobs/storage.json, as `JobsStorage` types it. */
export const JOBS_STORAGE: tables['JobsStorage'] = {
  $comment:
    "Where the job queue keeps its state on the broker: the names and subjects every implementation of the queue must use, so that work queued by one survives a switch to another. The queue is JetStream. A job is published once, when it is created, on `<subjectRoot>.<jobType>` into the work-queue stream `stream.name`, which captures every subject under the root; the durable consumer `consumer.durableName` delivers each message to the dispatcher that holds it as the job's lease. The job itself lives in the KV bucket `bucket.name`, one JobRecord per job keyed by the job's id, and every change to a record is a compare-and-swap on its revision. What each account said last of its workers lives in the KV bucket `workers.name`, one JobWorkersRecord per account, keyed by the SHA-256 of its DID's UTF-8 bytes in lowercase hex, which a DID itself, with its colons, cannot be. The stream is a work queue; the consumer acknowledges explicitly, delivers from the start, and never gives a message up on its own count (the queue decides retries), nor holds one back for want of an acknowledgement, since each waiting job is a message the dispatcher has not acknowledged; each bucket keeps one revision per key. The dispatcher creates the stream, the consumer and the buckets when they are missing, and at each start changes a consumer that is not as it would have made it. The stream and the buckets it never updates, so a changed setting of either takes effect only on a broker that has not seen it.",
  stream: {
    name: 'JOBS',
    subjectRoot: 'jobs',
  },
  consumer: {
    durableName: 'dispatcher-leases',
    maxAckPending: -1,
  },
  bucket: {
    name: 'jobs',
    record: 'JobRecord',
  },
  workers: {
    name: 'workers',
    record: 'JobWorkersRecord',
  },
};

/** protocol/specs/src/librarian/answer-formats.json, as `LibrarianAnswerFormats` types it. */
export const LIBRARIAN_ANSWER_FORMATS: tables['LibrarianAnswerFormats'] = {
  $comment:
    "What the Librarian asks a model to answer in (LIBRARIAN.md § The prompts): the JSON Schema of one element of the array a prompt asks for. `formats` has one row for each prompt definitions/tables/librarian/prompt_cases.ml's `elements` names, named by it. Each `element` is the schema `elements` names for its prompt (librarian/elements/) without its `$schema` and `$id`: a provider is handed the schema's body, and nothing that names it, written as it is here, member for member, but for OpenAI, whose form of it is definitions/tables/inference/driver_cases.ml's.",
  formats: [
    {
      name: 'score',
      about:
        "A score: a candidate's number as `candidate`, and how well it answers the reference as `score`.",
      element: {
        type: 'object',
        properties: {
          candidate: {
            type: 'number',
          },
          score: {
            type: 'number',
          },
        },
        required: ['candidate', 'score'],
        additionalProperties: false,
      },
    },
    {
      name: 'reference-suggestions',
      about:
        'A suggestion of what to look at next for a reference, as `suggestion`.',
      element: {
        type: 'object',
        properties: {
          suggestion: {
            type: 'string',
          },
        },
        required: ['suggestion'],
        additionalProperties: false,
      },
    },
  ],
};

/** protocol/specs/src/librarian/followed.json, as `LibrarianFollowed` types it. */
export const LIBRARIAN_FOLLOWED: tables['LibrarianFollowed'] = {
  $comment:
    "The signals a Librarian follows (LIBRARIAN.md § What it answers, § The waits). Following a signal is naming its channel on the Librarian's stream and noting each frame of it the moment it is delivered, behind no request, as how far another service's store has got for a resource; a signal whose payload is not its channel's is logged and passed by. `signals` is each channel it follows, a channel of definitions/tables/bus/registry.ml, and none is a recorded event. It follows no other.",
  signals: ['weave:applied', 'smelt:settled'],
};

/** protocol/specs/src/librarian/messages.json, as `LibrarianMessages` types it. */
export const LIBRARIAN_MESSAGES: tables['LibrarianMessages'] = {
  $comment:
    "The words of a Librarian's refusals to start on its document or its environment (LIBRARIAN.md § Settings), and of the messages it logs that a reader of its output relies on, word for word. A text's `{name}` is filled as the row's `situation` says, and nothing else in it varies. `boot` is each such refusal, written in definitions/tables/service_environment/boot_refusals.ml's `line`, once, to stderr, before the service exits with that table's `exitCode`: a row that names `bootRefusal` is that table's refusal of that name, its `{service}` `librarian` and its `{schema}` `LibrarianConfig`; any other row is the Librarian's own. A refusal names the member of the document that is refused, and never a variable the document names: a secret written where its variable's name belongs is a value found in the document. `failures` is each failure of a request that is the Librarian's own, as its `message`, on the request's failure channel. `logged` is each such message of its own it logs, at its `level`, with the facts named in `fields`, each of the form given, and the facts named in `carries` beside them. What other services log too is stated once for all of them: `confirmed` in definitions/tables/service_telemetry/messages.ml, and what a driver of a model and a limits answer log in definitions/tables/worker/messages.ml.",
  boot: [
    {
      name: 'unnamed',
      situation:
        'Started without `--config <path>` or `--config=<path>` naming a path.',
      bootRefusal: 'unnamed',
    },
    {
      name: 'unreadable',
      situation: 'The path names no file the service can read.',
      bootRefusal: 'unreadable',
    },
    {
      name: 'not-json',
      situation: 'The file is not JSON.',
      bootRefusal: 'not-json',
    },
    {
      name: 'invalid',
      situation: 'The document is not a LibrarianConfig.',
      bootRefusal: 'invalid',
    },
    {
      name: 'graph-in-memory',
      situation: 'A graph whose `type` is `memory`.',
      refusal:
        "graph.type is memory: a graph held in the librarian's own memory is not the graph the Weaver writes",
    },
    {
      name: 'vectors-in-memory',
      situation: 'A vector index whose `type` is `memory`.',
      refusal:
        "vectors.type is memory: an index held in the librarian's own memory is not the index the Smelter writes",
    },
    {
      name: 'settle-too-long',
      situation:
        'A `gather.settleTimeoutMs` that, with the milliseconds a gather can wait for the graph (LIBRARIAN.md § The knowledge graph), is not less than `heldJobStallMs` of definitions/tables/client/timing.ml: `{heldJobStallMs}` is that, `{graphWaitMs}` the wait for the graph, and `{bound}` the first less the second, each in decimal digits.',
      refusal:
        'gather.settleTimeoutMs must be less than {bound}: with the {graphWaitMs} milliseconds a gather can wait for the graph, it is to end before a held job is called stalled (heldJobStallMs, {heldJobStallMs})',
    },
    {
      name: 'service-account-unset',
      situation:
        '`XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is unset or empty: `{variable}` is the first of the two that is, in that order.',
      refusal:
        "{variable} is not set in the librarian's environment: a librarian signs in as a service account",
    },
    {
      name: 'secret-unset',
      situation:
        'A member of the document names a variable that is unset or empty: `{member}` is that member, `graph.passwordEnv`, `embedding.apiKeyEnv`, `vectors.tokenEnv`, `matcher.apiKeyEnv` or `gatherer.apiKeyEnv`.',
      refusal:
        "{member} names a variable that is not set in the librarian's environment",
    },
    {
      name: 'api-key-unnamed',
      situation:
        "An actor whose provider always takes a key (definitions/tables/inference/provider_keys.ml) names no variable for one by its `apiKeyEnv`: `{actor}` is the actor, `matcher` or `gatherer`, `{provider}` its provider, and `{refused}` definitions/tables/worker/messages.ml's `factory` row `key-required`.",
      refusal:
        '{actor}.apiKeyEnv is not stated, and {actor}.engine.provider is {provider}: {refused}',
    },
    {
      name: 'catalogue-refused',
      situation:
        "An actor whose client is made with what the model catalogue says of its model, where the file `modelCatalogue` names cannot be read, states nothing of the model, or names a least reasoning effort the provider has no level for: `{catalogue}` is `modelCatalogue`, `{actor}` the actor, `matcher` or `gatherer`, and `{refused}` definitions/tables/worker/messages.ml's `factory` row `catalogue-unreadable`, `catalogue-lacks-model` or `effort-unsendable`.",
      refusal:
        'modelCatalogue names {catalogue}, which does not serve the {actor}: {refused}',
    },
    {
      name: 'provider-unmade',
      situation:
        "An actor of a provider the implementation makes no client of, or can make none of: `{actor}` is the actor, `matcher` or `gatherer`, `{provider}` its provider, and `{refused}` definitions/tables/worker/messages.ml's `factory` row `not-made` or `unready`.",
      refusal: '{actor}.engine.provider is {provider}: {refused}',
    },
    {
      name: 'schema-unheld',
      situation:
        "An actor whose model's provider says that it does not hold a reply to a schema, or does not say that it does (LIBRARIAN.md § Boot): `{actor}` is the actor, `matcher` or `gatherer`, `{model}` its model, and `{refused}` definitions/tables/worker/messages.ml's `errors` row `no-structured-outputs` or `catalogue-no-structured-outputs`.",
      refusal: '{actor}.engine.model is {model}: {refused}',
    },
  ],
  failures: [
    {
      name: 'busy',
      situation:
        'A request that arrives while as many of its channel wait as definitions/tables/librarian/places.ml lets wait: `{channel}` is the channel, and `{waiting}` how many wait, in decimal digits.',
      message:
        'The librarian is busy: {waiting} requests on {channel} already wait to be answered. Ask again later',
    },
  ],
  logged: [
    {
      name: 'schema-unanswered',
      level: 'warn',
      situation:
        "An actor whose model's provider did not say, within `inferenceSchemaTimeoutMs` of definitions/tables/client/timing.ml, whether the model holds a reply to a schema, or failed to (LIBRARIAN.md § Boot): `{actor}` is the actor, `matcher` or `gatherer`, and `{model}` its model. `error` says why.",
      message:
        'Not known whether a model holds a reply to a schema: the Librarian starts without knowing',
      fields: {
        actor: '{actor}',
        model: '{model}',
      },
      carries: ['error'],
    },
    {
      name: 'request-malformed',
      level: 'error',
      situation:
        "A request whose payload is not its channel's (LIBRARIAN.md § What it answers), answered or not: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml.",
      message: "A request that is not its channel's was not handled",
      fields: {
        channel: '{channel}',
        fault: '{fault}',
      },
      carries: [],
    },
    {
      name: 'signal-malformed',
      level: 'error',
      situation:
        "A signal it follows (definitions/tables/librarian/followed.ml) whose payload is not its channel's: `{channel}` is the channel, and `{fault}` the frame's first fault, in the words of definitions/tables/client/fault_words.ml.",
      message: "A signal that is not its channel's was passed by",
      fields: {
        channel: '{channel}',
        fault: '{fault}',
      },
      carries: [],
    },
    {
      name: 'view-unread',
      level: 'warn',
      situation:
        'A view that only adds to an answer and cannot be read (LIBRARIAN.md § What a failed read does): `{resourceId}` is the resource it is the view of. `error` says why.',
      message:
        "A resource's view could not be read: the answer is made without it",
      fields: {
        resourceId: '{resourceId}',
      },
      carries: ['error'],
    },
    {
      name: 'profiles-unread',
      level: 'warn',
      situation:
        'A reply whose principals are to be named, where the profiles of those it mentions cannot be read (LIBRARIAN.md § Names). `error` says why.',
      message: 'Profiles projection unreadable: this reply names no one',
      fields: {},
      carries: ['error'],
    },
    {
      name: 'preview-unread',
      level: 'warn',
      situation:
        'A resource of a lexical page whose bytes, which are its text, cannot be read or decoded (LIBRARIAN.md § Text search): `{resourceId}` is the resource. `error` says why.',
      message:
        "A resource's text could not be read: it is found without a preview",
      fields: {
        resourceId: '{resourceId}',
      },
      carries: ['error'],
    },
    {
      name: 'reply-unsent',
      level: 'error',
      situation:
        "A reply that cannot be sent, once the transport gives up (LIBRARIAN.md § Order): `{channel}` is the channel of the request. `correlationId` is the request's, and `error` says why.",
      message: 'A reply could not be sent',
      fields: {
        channel: '{channel}',
      },
      carries: ['correlationId', 'error'],
    },
    {
      name: 'failure-unsent',
      level: 'error',
      situation:
        "The failure that tells whoever asked of a `reply-unsent`, where it cannot be sent either: `{channel}` is the channel of the request. `correlationId` is the request's, and `error` says why.",
      message: 'Nor was the failure that says so',
      fields: {
        channel: '{channel}',
      },
      carries: ['correlationId', 'error'],
    },
    {
      name: 'search-without-vectors',
      level: 'warn',
      situation:
        'A reference search whose embedding or whose read of the vector index failed (LIBRARIAN.md § Reference search). `error` says why.',
      message: 'Vector search failed, falling back to structural search',
      fields: {},
      carries: ['error'],
    },
    {
      name: 'search-without-scores',
      level: 'warn',
      situation:
        'A reference search whose model gave no scores (LIBRARIAN.md § Reference search). `error` says why.',
      message:
        'Inference semantic scoring failed, using structural scores only',
      fields: {},
      carries: ['error'],
    },
    {
      name: 'neighbours-from-views',
      level: 'info',
      situation:
        'A reference search (LIBRARIAN.md § Reference search) that had neighbours the graph does not hold, or could not read, and the views do, so that each is described from its view: `{count}` is how many, in decimal digits.',
      message: '[graph lag] neighborhood candidates hydrated from view',
      fields: {
        count: '{count}',
      },
      carries: [],
    },
    {
      name: 'vector-hits-from-views',
      level: 'info',
      situation:
        'A reference search (LIBRARIAN.md § Reference search) that had resources the vector index answered the graph does not hold, or could not read, and the views do, so that each is described from its view: `{count}` is how many, in decimal digits.',
      message: '[graph lag] semantic candidates hydrated from view',
      fields: {
        count: '{count}',
      },
      carries: [],
    },
    {
      name: 'text-hits-from-views',
      level: 'info',
      situation:
        'A text search answered by meaning (LIBRARIAN.md § Text search) that had resources on its page the graph does not hold, or could not read, and the views do, so that each is described from its view: `{count}` is how many, in decimal digits.',
      message: '[graph lag] text search hits hydrated from view',
      fields: {
        count: '{count}',
      },
      carries: [],
    },
    {
      name: 'text-scores',
      level: 'debug',
      situation:
        'A text search the vector index answered (LIBRARIAN.md § Text search): `{chunkHits}` is how many chunks it answered, `{resources}` how many resources they are of, and `{aboveFloor}` and `{belowFloor}` how many of those are kept and are not, each in decimal digits. `topScore` and `bottomScore` are the highest and the lowest score of those resources, each null where there are none, and `floor` the semantic floor: three numbers.',
      message: 'Semantic score distribution of a text search',
      fields: {
        chunkHits: '{chunkHits}',
        resources: '{resources}',
        aboveFloor: '{aboveFloor}',
        belowFloor: '{belowFloor}',
      },
      carries: ['topScore', 'bottomScore', 'floor'],
    },
    {
      name: 'text-unanswered-by-meaning',
      level: 'warn',
      situation:
        'A text search whose embedding or whose read of the vector index failed (LIBRARIAN.md § Text search). `reason` says why.',
      message:
        'A text search could not be answered by meaning, and is answered as finding nothing',
      fields: {},
      carries: ['reason'],
    },
    {
      name: 'graph-behind',
      level: 'warn',
      situation:
        'A gather of a resource the views hold, and the graph did not come to hold within the wait for it (LIBRARIAN.md § The two waits): `{resourceId}` is the resource, and `{lastSequence}` the sequence number its view states, in decimal digits.',
      message:
        'Gather degraded: the graph did not come to hold a resource its view holds',
      fields: {
        resourceId: '{resourceId}',
        lastSequence: '{lastSequence}',
      },
      carries: [],
    },
    {
      name: 'index-unsettled',
      level: 'warn',
      situation:
        'A gather of a resource whose bytes the Smelter decided nothing of within the settle bound (LIBRARIAN.md § The waits): `{resourceId}` is the resource.',
      message:
        'Gather degraded: no similar passages, the vector index did not settle within the bound',
      fields: {
        resourceId: '{resourceId}',
      },
      carries: [],
    },
    {
      name: 'citations-sought',
      level: 'debug',
      situation:
        'A request for what refers to a resource, before anything is read (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource, and `{motivation}` the motivation the request names, or `all` where it names none.',
      message: 'Looking for annotations referencing resource',
      fields: {
        resourceId: '{resourceId}',
        motivation: '{motivation}',
      },
      carries: [],
    },
    {
      name: 'citing-from-view',
      level: 'info',
      situation:
        "A resource a page's annotations are on (LIBRARIAN.md § What refers to a resource) that the graph does not hold, or could not read, and the views do: `{resourceId}` is the resource.",
      message:
        'A citing resource was read from its view: the graph does not hold it',
      fields: {
        resourceId: '{resourceId}',
      },
      carries: [],
    },
    {
      name: 'citing-undescribed',
      level: 'warn',
      situation:
        "A resource a page's annotations are on that neither the graph nor a view that can be read describes, so that its entries state no name (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource. Where its view could not be read, `view-unread` is logged too.",
      message: 'Referenced resource not found in graph or view',
      fields: {
        resourceId: '{resourceId}',
      },
      carries: [],
    },
    {
      name: 'conversations-untitled',
      level: 'warn',
      situation:
        "What a page's conversations are called could not be read from the Archivist, so that their entries state no title (LIBRARIAN.md § What refers to a resource): `{resourceId}` is the resource they refer to. `error` says why.",
      message:
        "Conversation titles unread: a page's conversations are answered without",
      fields: {
        resourceId: '{resourceId}',
      },
      carries: ['error'],
    },
  ],
};

/** protocol/specs/src/librarian/places.json, as `LibrarianPlaces` types it. */
export const LIBRARIAN_PLACES: tables['LibrarianPlaces'] = {
  $comment:
    "How much a Librarian takes on at once (LIBRARIAN.md § Order). Each channel of `requests` has places of its own: `atOnce` of its requests are answered at once, at most, and `waiting` more wait, at most, for one of those to end. A gather that waits for an earlier gather of the same resource is one of the waiting. A request that arrives while as many wait is not taken: it is answered at once on its failure channel, with the row `busy` of definitions/tables/librarian/messages.ml's `failures`. `requests` is every request a Librarian answers but the two that ask for limits, which read no store and make no generation.",
  requests: [
    'match:search-requested',
    'match:resources-requested',
    'gather:requested',
    'gather:resource-requested',
    'gather:summary-requested',
    'gather:referenced-by-requested',
  ],
  atOnce: 8,
  waiting: 64,
};

/** protocol/specs/src/service-environment/boot-refusals.json, as `ServiceEnvironmentBootRefusals` types it. */
export const SERVICE_ENVIRONMENT_BOOT_REFUSALS: tables['ServiceEnvironmentBootRefusals'] =
  {
    $comment:
      "What a service that reads a configuration document writes when it will not start on that document or on its environment: `line`, once, to stderr, with the refusal in place of `{refusal}`, and then it exits with `exitCode` without ever serving. `services` is each service that refuses so; each refusal is one of `refusals`, word for word, with each `{name}` filled as the row's `situation` says and nothing else varying. `{service}` is the service's name, as `services` writes it, and `{schema}` its document's schema: `GatewayConfig`, `ArchivistConfig`, `DispatcherConfig` or `SmelterConfig`. A Worker service, a Librarian and a Weaver refuse in `line` too, and exit with `exitCode`, in the words of their own tables' `boot` (definitions/tables/worker/messages.ml, definitions/tables/librarian/messages.ml, definitions/tables/weaver/messages.ml), a row of which may be one of `refusals`, with `{service}` `worker`, `librarian` or `weaver` and `{schema}` `WorkerConfig`, `LibrarianConfig` or `WeaverConfig`. Some refusals of the Smelter and of the Weaver have no row, and their words are the implementation's. The refusals are checked in the order they are listed, and the first that fails is the one written. A refusal never carries a value of the document or of the environment: it names members and variables.",
    services: ['gateway', 'archivist', 'dispatcher', 'smelter'],
    line: '[fatal] {refusal}',
    exitCode: 1,
    refusals: [
      {
        name: 'unnamed',
        situation:
          'Started without `--config <path>` or `--config=<path>` naming a path.',
        refusal:
          "The {service}'s configuration document is not named: start it with --config <path>",
      },
      {
        name: 'unreadable',
        situation:
          "The path names no file the service can read: `{path}` is the path as it was given, and `{reason}` the system's reason, which varies.",
        refusal:
          "Cannot read the {service}'s configuration document at {path} ({reason}). The launcher writes it; a {service} started another way is given one ({schema} in protocol/specs/).",
      },
      {
        name: 'not-json',
        situation:
          "The file is not JSON: `{path}` is the path as it was given, and `{reason}` the parser's reason, which varies.",
        refusal: '{path} is not JSON: {reason}',
      },
      {
        name: 'invalid',
        situation:
          "The document is not its schema's: `{path}` is the path as it was given, and `{fault}` the document's first fault, named as a payload's is (TRANSPORT-CONTRACT.md § Identity), in the words definitions/tables/client/fault_words.ml says one in. A Gateway's `signal` of `nats` with no `servers`, which its schema does not refuse, `lacks` `signal.servers`.",
        refusal:
          '{path} is not a {service} configuration document ({schema}): {fault}',
      },
      {
        name: 'no-service-account',
        situation:
          '`XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is unset or empty: `{missing}` is each that is, in that order, joined by ` and `.',
        refusal:
          '{missing} not set — this {service} has no service account to sign in with.\nThe launcher passes both for each service it starts; a {service} started another way needs the client its realm registers for it (XYNOLOG_OIDC_CLIENT_ID=xynolog-{service}).',
      },
      {
        name: 'unset',
        situation:
          "A member of the document names an environment variable that is unset or empty: `{field}` is the member's JSON pointer, and `{name}` the variable.",
        refusal:
          '{field} names the environment variable {name}, which is not set',
      },
    ],
  };

/** protocol/specs/src/service-environment/variables.json, as `ServiceEnvironmentVariables` types it. */
export const SERVICE_ENVIRONMENT_VARIABLES: tables['ServiceEnvironmentVariables'] =
  {
    $comment:
      "Every environment variable a Xynolog service reads, beside its configuration document (GatewayConfig, DispatcherConfig, ArchivistConfig, LibrarianConfig, WeaverConfig, SmelterConfig, WorkerConfig) and the variables that document names (the gateway's signal.userEnv and signal.passwordEnv, the dispatcher's queue.userEnv and queue.passwordEnv, the Librarian's, the Weaver's and the Smelter's secrets for their stores and providers, and the keys a worker's engines name by apiKeyEnv). A service, in any language, reads the rows that list it and no variable the table does not list for it — beyond the standard OTEL_* variables an OpenTelemetry SDK reads on its own, and the options variable of the allocator it links (jemalloc's _RJEM_MALLOC_CONF, which it reads before any of its code runs), which the table neither promises nor refuses. `services` names the services that read each. `readBy` says what reads it: `service`, the service's own code, Xynolog's SDK and libraries among it — which, for a service written in Rust, the images repository's `scripts/check-service-environment.mjs`, which its CI runs, scans in both directions, over its crate and every workspace and SDK crate it links: a read not listed for that service fails it, and so does a row nothing in it reads; `opentelemetry`, the OpenTelemetry SDK. `sdk` says whether every Xynolog SDK reads it, in every process it runs in, a service's or any other: an SDK, in any language, reads the rows that say so and no other variable of the table's, so a census can hold each SDK's reader to them. `providedBy` says what sets each where the launcher runs the service: `launcher`, `image` (the image or its supervisor sets it; checked there), or `operator` (nothing sets it; an operator may). A service's conformance suite sets only the rows that list it, and exercises each by name; one gateway case also sets a variable a runtime would read for itself (TOKIO_WORKER_THREADS), to show that it changes nothing.",
    variables: [
      {
        name: 'JWT_SECRET',
        services: ['gateway'],
        readBy: 'service',
        sdk: false,
        providedBy: 'launcher',
        required: true,
        effect:
          "The gateway's signing key ring: comma-separated keys of at least 32 characters, whitespace around each ignored. Media tokens are signed with the first key, and a media token signed with any key is accepted. Unset, or with a key shorter than 32 characters, the gateway refuses to start.",
      },
      {
        name: 'XYNOLOG_OIDC_CLIENT_ID',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'librarian',
          'weaver',
          'smelter',
        ],
        readBy: 'service',
        sdk: false,
        providedBy: 'launcher',
        required: true,
        effect:
          "The client id of the service's own account at the issuer, whose token the service signs in with: the gateway's reaches the Archivist, and every other service's is its bearer at the bus. Unset, the service refuses to start.",
      },
      {
        name: 'XYNOLOG_OIDC_CLIENT_SECRET',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'librarian',
          'weaver',
          'smelter',
        ],
        readBy: 'service',
        sdk: false,
        providedBy: 'launcher',
        required: true,
        effect:
          "That account's secret. Unset, the service refuses to start, and its output never carries the value.",
      },
      {
        name: 'XYNOLOG_OIDC_CLIENT_KEY',
        services: ['worker'],
        readBy: 'service',
        sdk: false,
        providedBy: 'launcher',
        required: true,
        effect:
          "The worker's key: an RSA private key, PEM and unencrypted, whose public half each knowledge base's issuer holds on the client the worker's document names there. Each sign-in carries an assertion signed with it (private_key_jwt), and no secret. Unset or empty, a key it cannot read, or one that is not RSA, the worker refuses to start (WORKER-SERVICE.md B3).",
      },
      {
        name: 'OTEL_EXPORTER_OTLP_ENDPOINT',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'librarian',
          'weaver',
          'smelter',
          'worker',
        ],
        readBy: 'service',
        sdk: false,
        providedBy: 'launcher',
        required: false,
        effect:
          'The OTLP/HTTP collector spans and metrics are exported to. Unset, with OTEL_CONSOLE_EXPORTER not `true`, nothing is exported.',
      },
      {
        name: 'OTEL_SERVICE_NAME',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'librarian',
          'weaver',
          'smelter',
          'worker',
        ],
        readBy: 'service',
        sdk: false,
        providedBy: 'operator',
        required: false,
        effect:
          "The `service.name` exported spans and metrics carry; `xynolog-` and the service's name, such as `xynolog-gateway`, when unset.",
      },
      {
        name: 'OTEL_SDK_DISABLED',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'librarian',
          'weaver',
          'smelter',
          'worker',
        ],
        readBy: 'service',
        sdk: false,
        providedBy: 'operator',
        required: false,
        effect: '`true` exports nothing, whatever else is set.',
      },
      {
        name: 'OTEL_CONSOLE_EXPORTER',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'librarian',
          'weaver',
          'smelter',
          'worker',
        ],
        readBy: 'service',
        sdk: false,
        providedBy: 'operator',
        required: false,
        effect:
          "`true`, with no OTEL_EXPORTER_OTLP_ENDPOINT, writes spans and metrics to the service's output instead of exporting them.",
      },
      {
        name: 'OTEL_METRICS_EXPORTER',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'librarian',
          'weaver',
          'smelter',
          'worker',
        ],
        readBy: 'service',
        sdk: false,
        providedBy: 'operator',
        required: false,
        effect:
          "`console` writes metrics to the service's output, while spans still go to OTEL_EXPORTER_OTLP_ENDPOINT.",
      },
      {
        name: 'OTEL_METRIC_EXPORT_INTERVAL',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'librarian',
          'weaver',
          'smelter',
          'worker',
        ],
        readBy: 'service',
        sdk: false,
        providedBy: 'operator',
        required: false,
        effect:
          'Milliseconds between metric exports; 30000 when unset or not a positive integer.',
      },
      {
        name: 'OTEL_BSP_SCHEDULE_DELAY',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'librarian',
          'weaver',
          'smelter',
          'worker',
        ],
        readBy: 'opentelemetry',
        sdk: false,
        providedBy: 'operator',
        required: false,
        effect:
          'Milliseconds a finished span waits to be exported in a batch; 5000 when unset.',
      },
      {
        name: 'XYNOLOG_BUS_LOG',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'librarian',
          'weaver',
          'smelter',
          'worker',
        ],
        readBy: 'service',
        sdk: true,
        providedBy: 'operator',
        required: false,
        effect:
          "Any non-empty value writes one `[bus <op>] <channel> …` line to the process's stderr for each frame it sends, accepts, receives or delivers, and each content read: a service's, and any other process an SDK runs in, a client's or a script's (contract/EVENT-BUS.md § Wire format: the bus log).",
      },
      {
        name: 'SUPERVISE_EVENTS',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'librarian',
          'weaver',
          'smelter',
          'worker',
        ],
        readBy: 'service',
        sdk: false,
        providedBy: 'image',
        required: false,
        effect:
          "The supervisor's events log, one `starting <SUPERVISE_NAME>` line per life of the process. With SUPERVISE_NAME, the service reports `xynolog.process.restarts` from it: its lives, less one. Without either, the metric does not exist.",
      },
      {
        name: 'SUPERVISE_NAME',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'librarian',
          'weaver',
          'smelter',
          'worker',
        ],
        readBy: 'service',
        sdk: false,
        providedBy: 'image',
        required: false,
        effect:
          'The name the supervisor records each life under, in SUPERVISE_EVENTS.',
      },
      {
        name: 'PATH',
        services: ['worker'],
        readBy: 'service',
        sdk: false,
        providedBy: 'image',
        required: false,
        effect:
          'Where a worker whose document has an entry that reads files finds `tesseract`, the first of that name (contract/WORKER-SERVICE.md W5). Without one there it refuses to start. It finds no other program by it, and hands it to none.',
      },
    ],
  };

/** protocol/specs/src/service-telemetry/log-lines.json, as `ServiceTelemetryLogLines` types it. */
export const SERVICE_TELEMETRY_LOG_LINES: tables['ServiceTelemetryLogLines'] = {
  $comment:
    "The lines a service writes to its log, and the supervisor's line it reads. THE LOGGER of a service whose document names a LogFormat writes one line to stdout for each thing it logs at or above its LogLevel. A `json` line is one JSON object: its `first` members, the level's name in lower case and the message; then the fields the line was logged with; then `requestId`, the request's id (definitions/tables/gateway/response_headers.ml's `requestId`), on a line logged while a request was answered; then the active trace's id and span's id in lower-case hex, 32 and 16 digits, on a line logged inside one; and `last`, the moment in UTC as RFC 3339 with milliseconds. A `simple` line is `simple`, with `{timestamp}` the moment in UTC as `YYYY-MM-DD hh:mm:ss`, `{LEVEL}` the level's name in upper case and `{message}` the message, and then, when the line has any fields, a space and the JSON object of them, `requestId` and the trace's among them. THE BUS LOG (EVENT-BUS.md § Wire format: the bus log), switched on by XYNOLOG_BUS_LOG, writes to stderr one line for each frame its process sends or receives: `line`, with `{op}` one of `ops` and `{channel}` the frame's channel, or `content` for an upload or a read of bytes; then each of `parts` there is one of, with the first `characters` of it; then a space and the payload, as definitions/tables/bus/log_cases.ml says it is shown. A line's trace is the one its frame or request travels in: for what is sent (an emit, an upload, a read), the trace the traceparent it is sent with names; for a frame received, the trace it is delivered in (EVENT-BUS.md § Trace context on a relayed frame). A line of what travels in no trace has no trace part. A frame received on a connection a handoff retired, which is read for lingerMs after the new one opens (contract/TRANSPORT-HTTP.md § Abort discipline), is written once as any received frame is, and then once more as `LINGER`: `line`, with `{channel}` the frame's channel, then a space and `lingerNote`, and nothing else. THE SUPERVISOR writes `line` each time it starts the service, with `{time}` the moment in UTC as `YYYY-MM-DDThh:mm:ssZ`, `{name}` SUPERVISE_NAME and `{count}` the rapid failures so far, to the file SUPERVISE_EVENTS names; a service counts each line of that file that holds `counted` as one of its lives.",
  logger: {
    services: ['archivist', 'dispatcher', 'gateway'],
    json: {
      first: ['level', 'message'],
      requestId: 'requestId',
      trace: ['trace_id', 'span_id'],
      last: 'timestamp',
    },
    simple: '{timestamp} [{LEVEL}] {message}',
  },
  bus: {
    line: '[bus {op}] {channel}',
    parts: [
      {
        part: "the frame's scope",
        text: ' scope={scope}',
      },
      {
        part: "the frame's correlationId",
        text: ' cid={correlationId}',
        characters: 8,
      },
      {
        part: 'the trace the frame or request travels in',
        text: ' trace={traceId}',
        characters: 8,
      },
    ],
    ops: ['EMIT', 'RECV', 'SSE', 'PUT', 'GET', 'LINGER'],
    lingerNote: 'delivered on superseded connection',
  },
  supervisor: {
    line: '[supervise {time}] starting {name} (rapid failures so far: {count})',
    counted: 'starting {name}',
  },
};

/** protocol/specs/src/service-telemetry/messages.json, as `ServiceTelemetryMessages` types it. */
export const SERVICE_TELEMETRY_MESSAGES: tables['ServiceTelemetryMessages'] = {
  $comment:
    "The messages more than one service logs that a reader of its output relies on, word for word: each service's own messages.ml in definitions/tables/ holds the messages it alone logs, and definitions/tables/worker/messages.ml holds what the inference drivers and a limits answer log, which a Worker service and a Librarian both log. `services` is each service that logs every row of `logged`. `logged` is each such message, at its `level`, with the facts named in `fields`, each of the form given, and the facts named in `carries` beside them. A field's `{name}` is filled as the row's `situation` says, and nothing else in it varies.",
  services: ['librarian', 'smelter', 'weaver', 'worker'],
  logged: [
    {
      name: 'confirmed',
      level: 'info',
      situation:
        "A knowledge base that answered `browse:kb-requested` with the domain the service's document names for it, which the service then serves (LIBRARIAN.md § Boot, SMELTER.md § Boot, WEAVER.md § Boot, WORKER-SERVICE.md R1): `{domain}` is that domain, and `{did}` the DID the knowledge base names the service's agent by.",
      message: 'Knowledge base confirmed',
      fields: {
        domain: '{domain}',
        did: '{did}',
      },
      carries: [],
    },
  ],
};

/** protocol/specs/src/service-telemetry/telemetry.json, as `ServiceTelemetryTelemetry` types it. */
export const SERVICE_TELEMETRY_TELEMETRY: tables['ServiceTelemetryTelemetry'] =
  {
    $comment:
      "The telemetry each Xynolog service exports over OTLP, in any language: every span and metric, the services that export it, its kind, and the attributes it carries. A service exports the rows that list it and no others. Each service's conformance suite holds it to this table from outside, in both directions: every span and metric its observability cases receive must be a row listing the service, of the listed kind, carrying only listed attribute keys (and, where a row lists values, only those values); and every row listing it whose `when` is `export` or `traffic` must arrive, with every attribute not marked `only`. `when`: `export` — whenever export is on; `traffic` — once the service's observability cases' traffic has run; `supervised` — only under the supervisor (SUPERVISE_EVENTS and SUPERVISE_NAME set), checked by the environment cases; `fatal` — only on a fatal error, which no case causes. `planes`, where given, names the only signal planes a gateway row arrives on. `sdk` names the services that reach the bus through an SDK, and for each the SDK transports it uses, or, of a transport it uses part of, the rows it exports, by name: such a service also exports the rows definitions/tables/sdk_telemetry/telemetry.ml lists for those transports, and those rows, and its suite holds it to both tables as one. In a span name, `{channel}` is the bus channel. `{jobType}` is the job's type. Span kinds are OTLP's; a metric's `instrument` is `counter` (a monotonic sum), `up-down counter` (a non-monotonic sum), `gauge` or `histogram`. `resource` lists the attributes of the resource every span and metric of a service is exported under, and the services that carry each: a service's resource carries exactly the keys listed for it.",
    sdk: {
      dispatcher: ['bus'],
      archivist: ['bus'],
      worker: ['bus', 'content.put', 'content.get'],
      weaver: ['bus'],
      smelter: ['bus'],
      librarian: ['bus', 'content.get'],
    },
    resource: [
      {
        key: 'service.name',
        services: [
          'archivist',
          'dispatcher',
          'gateway',
          'librarian',
          'smelter',
          'weaver',
          'worker',
        ],
        meaning:
          "The service's name: what `OTEL_SERVICE_NAME` says, or, when it is unset, `default` with `{service}` the service's name.",
        default: 'xynolog-{service}',
      },
      {
        key: 'service.version',
        services: [
          'archivist',
          'dispatcher',
          'gateway',
          'librarian',
          'smelter',
          'weaver',
          'worker',
        ],
        meaning: 'The version of Xynolog the service was built as.',
      },
      {
        key: 'xynolog.kb',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'librarian',
          'smelter',
          'weaver',
        ],
        meaning:
          "The DID of the knowledge base the service serves: `kb_did` of its document's `kb.domain`, or, for the Archivist, which reads what the knowledge base says of itself from its tree, of the `site.domain` its committed project file names. A service that serves several knowledge bases names none in its resource, and carries `xynolog.kb` instead on each span and data point of its own rows that list it: the DID of the knowledge base whose job the work was.",
      },
    ],
    spans: [
      {
        name: 'bus.dispatch:{channel}',
        services: ['gateway'],
        kind: 'server',
        when: 'traffic',
        meaning:
          "An emit the gateway accepted, in the caller's trace when the request carried one.",
        attributes: [
          {
            key: 'bus.channel',
          },
        ],
      },
      {
        name: 'sse.deliver:{channel}',
        services: ['gateway'],
        kind: 'producer',
        when: 'traffic',
        meaning:
          'A correlated reply written to the stream of the client whose request it answers.',
        attributes: [
          {
            key: 'bus.channel',
          },
          {
            key: 'bus.cid',
          },
          {
            key: 'bus.scope',
            only: 'on a reply in a resource scope',
          },
        ],
      },
      {
        name: 'content.get.server',
        services: ['gateway'],
        kind: 'server',
        when: 'traffic',
        meaning: "A read of a resource's bytes, or of its description.",
        attributes: [
          {
            key: 'resource.id',
          },
        ],
      },
      {
        name: 'content.put.server',
        services: ['gateway'],
        kind: 'server',
        when: 'traffic',
        meaning: 'An upload.',
        attributes: [],
      },
      {
        name: 'archivist.resources.record',
        services: ['gateway'],
        kind: 'client',
        when: 'traffic',
        meaning: 'An upload forwarded to the Archivist.',
        attributes: [
          {
            key: 'peer.service',
            values: ['archivist'],
          },
        ],
      },
      {
        name: 'archivist.resources.annotations',
        services: ['gateway'],
        kind: 'client',
        when: 'traffic',
        meaning: "A resource's annotations asked of the Archivist.",
        attributes: [
          {
            key: 'peer.service',
            values: ['archivist'],
          },
        ],
      },
      {
        name: 'archivist.conversations.get',
        services: ['gateway'],
        kind: 'client',
        when: 'traffic',
        meaning: 'A conversation, or a run of one, asked of the Archivist.',
        attributes: [
          {
            key: 'peer.service',
            values: ['archivist'],
          },
        ],
      },
      {
        name: 'archivist.content.get',
        services: ['gateway'],
        kind: 'client',
        when: 'traffic',
        meaning:
          "A resource's bytes, or its description, read from the Archivist.",
        attributes: [
          {
            key: 'peer.service',
            values: ['archivist'],
          },
        ],
      },
      {
        name: 'archivist.events.replay',
        services: ['gateway'],
        kind: 'client',
        when: 'traffic',
        meaning:
          "A scope's persisted events read from the Archivist: those a replay sends, or none and the number of the last, which is where the scope begins.",
        attributes: [
          {
            key: 'peer.service',
            values: ['archivist'],
          },
        ],
      },
      {
        name: 'job:{jobType}',
        services: ['worker'],
        kind: 'consumer',
        when: 'traffic',
        meaning:
          'A job a worker held, from the claim that handed it over to the end of its attempt.',
        attributes: [
          {
            key: 'job.type',
            values: ['mark', 'yield'],
          },
          {
            key: 'job.motivation',
            only: 'on a mark job',
            values: [
              'highlighting',
              'commenting',
              'assessing',
              'linking',
              'tagging',
            ],
          },
          {
            key: 'job.yields',
            only: 'on a yield job',
            values: ['resource', 'anchored-text'],
          },
          {
            key: 'job.id',
          },
          {
            key: 'resource.id',
          },
          {
            key: 'xynolog.kb',
          },
        ],
      },
      {
        name: 'detection:prepare',
        services: ['worker'],
        kind: 'internal',
        when: 'traffic',
        meaning:
          "A mark job's reading of its resource: the description's media type, and the text read by it.",
        attributes: [
          {
            key: 'resource.id',
          },
          {
            key: 'media.type',
          },
          {
            key: 'xynolog.kb',
          },
        ],
      },
      {
        name: 'inference:structured',
        services: ['worker'],
        kind: 'internal',
        when: 'traffic',
        meaning:
          'One generation a worker asked of its provider for an array of objects, from the request to its answer or its time bound.',
        attributes: [
          {
            key: 'inference.provider',
            values: [
              'anthropic',
              'google',
              'llamacpp',
              'ollama',
              'openai',
              'together',
              'vllm',
            ],
          },
          {
            key: 'inference.model',
          },
          {
            key: 'inference.max_tokens',
          },
          {
            key: 'xynolog.kb',
          },
        ],
      },
      {
        name: 'inference:text',
        services: ['worker'],
        kind: 'internal',
        when: 'traffic',
        meaning:
          'One generation a worker asked of its provider for text, from the request to its answer or its time bound.',
        attributes: [
          {
            key: 'inference.provider',
            values: [
              'anthropic',
              'google',
              'llamacpp',
              'ollama',
              'openai',
              'together',
              'vllm',
            ],
          },
          {
            key: 'inference.model',
          },
          {
            key: 'inference.max_tokens',
          },
          {
            key: 'xynolog.kb',
          },
        ],
      },
    ],
    metrics: [
      {
        name: 'xynolog.bus.emit',
        services: ['gateway'],
        instrument: 'counter',
        when: 'traffic',
        meaning: 'Emits the gateway accepted.',
        attributes: [
          {
            key: 'bus.channel',
          },
          {
            key: 'bus.scope',
            only: 'on an emit in a resource scope',
          },
        ],
      },
      {
        name: 'xynolog.bus.reply.suppressed',
        services: ['gateway'],
        instrument: 'counter',
        when: 'traffic',
        meaning:
          'Correlated replies withheld from a subscriber that did not ask for them.',
        attributes: [
          {
            key: 'bus.channel',
          },
        ],
      },
      {
        name: 'xynolog.bus.resume_gap',
        services: ['gateway'],
        instrument: 'counter',
        when: 'traffic',
        meaning: "Gaps the streams' scopes were sent, by the gap's reason.",
        attributes: [
          {
            key: 'bus.resume_gap.reason',
          },
        ],
      },
      {
        name: 'xynolog.bus.unanswerable',
        services: ['gateway'],
        instrument: 'counter',
        when: 'traffic',
        planes: ['in-process'],
        meaning:
          'Requests no participant could answer; only a plane that can count subscribers counts them.',
        attributes: [
          {
            key: 'bus.channel',
          },
        ],
      },
      {
        name: 'xynolog.sse.subscribers',
        services: ['gateway'],
        instrument: 'up-down counter',
        when: 'traffic',
        meaning: 'Open bus streams.',
        attributes: [],
      },
      {
        name: 'xynolog.gateway.refused',
        services: ['gateway'],
        instrument: 'counter',
        when: 'traffic',
        meaning:
          "Requests a limit refused — a principal's streams or emit bucket, a client's unanswered requests, the process's queued bytes, the requests a holder has had refused — and connections closed at its connection cap.",
        attributes: [
          {
            key: 'refused.reason',
            values: [
              'streams',
              'emit-rate',
              'unanswered-requests',
              'capacity',
              'refusal-rate',
              'connections',
            ],
          },
        ],
      },
      {
        name: 'xynolog.gateway.unauthenticated',
        services: ['gateway'],
        instrument: 'counter',
        when: 'traffic',
        meaning:
          'Requests answered 401, by why: no bearer token, a bearer token refused, a media token refused.',
        attributes: [
          {
            key: 'unauthenticated.reason',
            values: ['missing_token', 'invalid_token', 'invalid_media_token'],
          },
        ],
      },
      {
        name: 'xynolog.bus.correlation.size',
        services: ['gateway'],
        instrument: 'gauge',
        when: 'export',
        meaning: 'Outstanding request claims, and the cap on them.',
        attributes: [
          {
            key: 'correlation.kind',
            values: ['claims', 'claims_max'],
          },
        ],
      },
      {
        name: 'xynolog.process.start_time',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'worker',
          'weaver',
          'smelter',
          'librarian',
        ],
        instrument: 'gauge',
        unit: 's',
        when: 'export',
        meaning: 'When the process started.',
        attributes: [],
      },
      {
        name: 'xynolog.runtime.event_loop.lag',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'worker',
          'weaver',
          'smelter',
          'librarian',
        ],
        instrument: 'gauge',
        unit: 'ms',
        when: 'export',
        meaning:
          'Time the process could not serve anything, over the last export interval.',
        attributes: [
          {
            key: 'lag.stat',
            values: ['mean', 'p99', 'max'],
          },
        ],
      },
      {
        name: 'xynolog.runtime.heap',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'worker',
          'weaver',
          'smelter',
          'librarian',
        ],
        instrument: 'gauge',
        unit: 'By',
        when: 'export',
        meaning: 'Memory in use, allocated, allowed, and resident.',
        attributes: [
          {
            key: 'heap.stat',
            values: ['used', 'total', 'limit', 'rss'],
          },
        ],
      },
      {
        name: 'xynolog.process.restarts',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'worker',
          'weaver',
          'smelter',
          'librarian',
        ],
        instrument: 'gauge',
        when: 'supervised',
        meaning: 'Lives the supervisor recorded, less one.',
        attributes: [],
      },
      {
        name: 'xynolog.process.abnormal_exit',
        services: [
          'gateway',
          'dispatcher',
          'archivist',
          'worker',
          'weaver',
          'smelter',
          'librarian',
        ],
        instrument: 'counter',
        when: 'fatal',
        meaning: 'A fatal error, just before the process exits.',
        attributes: [
          {
            key: 'reason',
            values: ['uncaughtException', 'unhandledRejection'],
          },
        ],
      },
      {
        name: 'xynolog.job.queue.size',
        services: ['dispatcher'],
        instrument: 'gauge',
        when: 'export',
        meaning: 'The jobs in the queue, by status.',
        attributes: [
          {
            key: 'job.status',
            values: ['pending', 'running', 'complete', 'failed', 'cancelled'],
          },
        ],
      },
      {
        name: 'xynolog.steward.resources',
        services: ['dispatcher'],
        instrument: 'gauge',
        when: 'export',
        meaning:
          "The resources that lack what a rule says must hold, by what the Steward last found of each. `waits`: a job that makes it so is open. `later`: it is asked for again, by the rule's `retry` or once the rule goes on. `gives-up`: it is not asked for again, which is the number to watch. `unread`: what the rule wants to know of it could not be read, and is read again after `askAgainMs`.",
        attributes: [
          {
            key: 'job.rule',
          },
          {
            key: 'job.rule.outcome',
            values: ['waits', 'later', 'gives-up', 'unread'],
          },
        ],
      },
      {
        name: 'xynolog.vector.index.size',
        services: ['smelter'],
        instrument: 'gauge',
        when: 'export',
        meaning:
          'Points the vector index holds, of resources and of annotations together.',
        attributes: [],
      },
      {
        name: 'xynolog.archivist.fact_pump.depth',
        services: ['archivist'],
        instrument: 'gauge',
        when: 'export',
        meaning:
          'Events appended to the record and not yet published on the bus. Zero at rest; a rising floor means publishing is behind its transport.',
        attributes: [],
      },
      {
        name: 'xynolog.git.duration',
        services: ['archivist'],
        instrument: 'histogram',
        unit: 'ms',
        when: 'traffic',
        meaning:
          'How long each git command the staging driver ran took, the failing ones too.',
        attributes: [
          {
            key: 'git.command',
            values: ['add', 'rev-parse'],
          },
        ],
      },
      {
        name: 'xynolog.git.staging.failures',
        services: ['archivist'],
        instrument: 'counter',
        when: 'traffic',
        meaning:
          'Staging degradations: changes recorded and not staged, by why.',
        attributes: [
          {
            key: 'reason',
            values: ['index-lock', 'other'],
          },
        ],
      },
      {
        name: 'xynolog.job.outcome',
        services: ['worker'],
        instrument: 'counter',
        when: 'traffic',
        meaning: 'The attempts a worker ended, by how.',
        attributes: [
          {
            key: 'job.type',
            values: ['mark', 'yield'],
          },
          {
            key: 'job.motivation',
            only: 'on a mark job',
            values: [
              'highlighting',
              'commenting',
              'assessing',
              'linking',
              'tagging',
            ],
          },
          {
            key: 'job.yields',
            only: 'on a yield job',
            values: ['resource', 'anchored-text'],
          },
          {
            key: 'job.outcome',
            values: ['completed', 'failed', 'released'],
          },
          {
            key: 'xynolog.kb',
          },
        ],
      },
      {
        name: 'xynolog.job.duration',
        services: ['worker'],
        instrument: 'histogram',
        unit: 'ms',
        when: 'traffic',
        meaning: 'How long a worker held a job.',
        attributes: [
          {
            key: 'job.type',
            values: ['mark', 'yield'],
          },
          {
            key: 'job.motivation',
            only: 'on a mark job',
            values: [
              'highlighting',
              'commenting',
              'assessing',
              'linking',
              'tagging',
            ],
          },
          {
            key: 'job.yields',
            only: 'on a yield job',
            values: ['resource', 'anchored-text'],
          },
          {
            key: 'job.outcome',
            values: ['completed', 'failed', 'released'],
          },
          {
            key: 'xynolog.kb',
          },
        ],
      },
      {
        name: 'xynolog.inference.calls',
        services: ['worker', 'librarian'],
        instrument: 'counter',
        when: 'traffic',
        meaning:
          'The generations a service asked of its providers, by how each ended.',
        attributes: [
          {
            key: 'inference.provider',
            values: [
              'anthropic',
              'google',
              'llamacpp',
              'ollama',
              'openai',
              'together',
              'vllm',
            ],
          },
          {
            key: 'inference.model',
          },
          {
            key: 'inference.outcome',
            values: ['success', 'error'],
          },
        ],
      },
      {
        name: 'xynolog.inference.duration',
        services: ['worker', 'librarian'],
        instrument: 'histogram',
        unit: 'ms',
        when: 'traffic',
        meaning: 'How long each generation took, the failing ones too.',
        attributes: [
          {
            key: 'inference.provider',
            values: [
              'anthropic',
              'google',
              'llamacpp',
              'ollama',
              'openai',
              'together',
              'vllm',
            ],
          },
          {
            key: 'inference.model',
          },
          {
            key: 'inference.outcome',
            values: ['success', 'error'],
          },
        ],
      },
      {
        name: 'xynolog.inference.tokens',
        services: ['worker', 'librarian'],
        instrument: 'counter',
        when: 'traffic',
        meaning:
          'The tokens a provider reported for a generation, read and written. A generation whose provider reports none adds nothing.',
        attributes: [
          {
            key: 'inference.provider',
            values: [
              'anthropic',
              'google',
              'llamacpp',
              'ollama',
              'openai',
              'together',
              'vllm',
            ],
          },
          {
            key: 'inference.model',
          },
          {
            key: 'inference.direction',
            values: ['input', 'output'],
          },
        ],
      },
      {
        name: 'xynolog.detection.calls',
        services: ['worker'],
        instrument: 'counter',
        when: 'traffic',
        meaning:
          'The generations a mark job made, by what asked, how each ended, how many times its piece had been halved, and whether it was the second asking of a piece too small to halve.',
        attributes: [
          {
            key: 'detection.label',
            values: ['highlight', 'comment', 'assessment', 'tag', 'reference'],
          },
          {
            key: 'detection.outcome',
            values: ['success', 'truncated', 'timeout', 'collapsed', 'error'],
          },
          {
            key: 'detection.depth',
          },
          {
            key: 'detection.reroll',
            values: [true, false],
          },
          {
            key: 'xynolog.kb',
          },
        ],
      },
      {
        name: 'xynolog.detection.call.duration',
        services: ['worker'],
        instrument: 'histogram',
        unit: 'ms',
        when: 'traffic',
        meaning:
          'How long each of those generations took, the failing ones too.',
        attributes: [
          {
            key: 'detection.label',
            values: ['highlight', 'comment', 'assessment', 'tag', 'reference'],
          },
          {
            key: 'detection.outcome',
            values: ['success', 'truncated', 'timeout', 'collapsed', 'error'],
          },
          {
            key: 'detection.depth',
          },
          {
            key: 'detection.reroll',
            values: [true, false],
          },
          {
            key: 'xynolog.kb',
          },
        ],
      },
      {
        name: 'xynolog.detection.call.items',
        services: ['worker'],
        instrument: 'histogram',
        when: 'traffic',
        meaning:
          'The proposals each of those generations returned; none, for one that failed.',
        attributes: [
          {
            key: 'detection.label',
            values: ['highlight', 'comment', 'assessment', 'tag', 'reference'],
          },
          {
            key: 'detection.outcome',
            values: ['success', 'truncated', 'timeout', 'collapsed', 'error'],
          },
          {
            key: 'detection.depth',
          },
          {
            key: 'detection.reroll',
            values: [true, false],
          },
          {
            key: 'xynolog.kb',
          },
        ],
      },
      {
        name: 'xynolog.detection.call.tokens',
        services: ['worker'],
        instrument: 'histogram',
        when: 'traffic',
        meaning:
          'The tokens a provider reported for each of those generations, read and written. A generation whose provider reports none adds nothing.',
        attributes: [
          {
            key: 'detection.label',
            values: ['highlight', 'comment', 'assessment', 'tag', 'reference'],
          },
          {
            key: 'detection.outcome',
            values: ['success', 'truncated', 'timeout', 'collapsed', 'error'],
          },
          {
            key: 'detection.depth',
          },
          {
            key: 'detection.reroll',
            values: [true, false],
          },
          {
            key: 'detection.direction',
            values: ['input', 'output'],
          },
          {
            key: 'xynolog.kb',
          },
        ],
      },
      {
        name: 'xynolog.detection.anchors',
        services: ['worker'],
        instrument: 'counter',
        when: 'traffic',
        meaning:
          'The spans a mark job anchored in its text, by how each was found.',
        attributes: [
          {
            key: 'detection.label',
            values: ['highlight', 'comment', 'assessment', 'tag', 'reference'],
          },
          {
            key: 'anchor.method',
            values: [
              'unique-match',
              'context-recovered',
              'first-of-many',
              'fuzzy-match',
            ],
          },
          {
            key: 'xynolog.kb',
          },
        ],
      },
      {
        name: 'xynolog.gather.degraded',
        services: ['librarian'],
        instrument: 'counter',
        when: 'traffic',
        meaning:
          'Gathers that went without something, by what each went without: the graph, which did not come to hold the resource; the vector index, which failed or did not settle in time; or what a model failed to give, which is the summary and suggestions of a resource, the summary of the resource an annotation links to, or the relationship sentence.',
        attributes: [
          {
            key: 'projection',
            values: [
              'graph',
              'vectors',
              'suggestions',
              'summary',
              'relationship',
            ],
          },
        ],
      },
      {
        name: 'xynolog.search.degraded',
        services: ['librarian'],
        instrument: 'counter',
        when: 'traffic',
        meaning:
          'Searches answered without something, by what each went without: what the vector index holds, where the embedding or the index failed; or the scores a model gives the candidates of a reference, where the model failed.',
        attributes: [
          {
            key: 'source',
            values: ['vectors', 'scores'],
          },
        ],
      },
    ],
  };

/** protocol/specs/src/smelter/applied.json, as `SmelterApplied` types it. */
export const SMELTER_APPLIED: tables['SmelterApplied'] = {
  $comment:
    "The events of the record a Smelter applies (SMELTER.md § What it follows, § What each event does). Applying an event is doing what SMELTER.md § What each event does says of it, as the Smelter takes its resource's log in order. `follows` is the logs it follows, by what they are of, and `events` each event it applies, a recorded event of definitions/tables/bus/registry.ml (a `storedEvent` channel) in a log of a kind it follows. Every other event of a log it follows is taken as nothing: it changes nothing, is not counted among the events processed, and its cursor passes it.",
  follows: ['resource'],
  events: [
    'yield:created',
    'yield:cloned',
    'yield:updated',
    'yield:representation-added',
    'mark:archived',
    'mark:unarchived',
    'mark:added',
    'mark:body-updated',
    'mark:removed',
    'mark:entity-tag-added',
    'mark:entity-tag-removed',
  ],
};

/** protocol/specs/src/smelter/messages.json, as `SmelterMessages` types it. */
export const SMELTER_MESSAGES: tables['SmelterMessages'] = {
  $comment:
    "The words of the messages the Smelter logs that a reader of its output relies on (SMELTER.md), word for word. A text's `{name}` is filled as the row's `situation` says, and nothing else in it varies. `logged` is each message the Smelter logs, at its `level`, with the facts named in `fields`, each of the form given, and the facts named in `carries` beside them.",
  logged: [
    {
      name: 'not-indexed',
      level: 'warn',
      situation:
        'A resource the Smelter decided not to index (SMELTER.md § What it decides): `{resourceId}` is the resource, `{reason}` the `reason` its `smelt:settled` carries, `{mediaType}` the media type its bytes were read as, and `{checksum}` the checksum of those bytes.',
      message: 'Smelter did not index resource',
      fields: {
        resourceId: '{resourceId}',
        reason: '{reason}',
        contentType: '{mediaType}',
        contentChecksum: '{checksum}',
      },
      carries: [],
    },
    {
      name: 'content-unread',
      level: 'warn',
      situation:
        'A resource whose bytes the Smelter could not read (SMELTER.md § What it decides): `{resourceId}` is the resource. `error` says why.',
      message: 'Smelter could not read resource content',
      fields: {
        resourceId: '{resourceId}',
      },
      carries: ['error'],
    },
    {
      name: 'event-failed',
      level: 'error',
      situation:
        "An event the Smelter could not apply because its embedding provider failed a request (SMELTER.md § The embedding provider): `{resourceId}` is the event's resource, `{provider}` the provider's `type` (EmbeddingConfig), `{model}` the model it was asked for, and `{status}` the status it answered with. `slice` is which request of the batch it was, and `error` says why.",
      message: 'Smelter failed to process event',
      fields: {
        resourceId: '{resourceId}',
        provider: '{provider}',
        model: '{model}',
        status: '{status}',
      },
      carries: ['slice', 'error'],
    },
  ],
};

/** protocol/specs/src/steward/followed.json, as `StewardFollowed` types it. */
export const STEWARD_FOLLOWED: tables['StewardFollowed'] = {
  $comment:
    'The events of the record that have the Steward look at a resource (STEWARD.md § When it looks): each that may have given it a text, taken one from it, changed its display, or brought it in or out of the archive. An event is a reason to look at the resource it names, and nothing it says is acted on. One that is missed is made up for by the next look at everything.',
  events: [
    'yield:created',
    'yield:cloned',
    'yield:updated',
    'yield:representation-added',
    'yield:representation-removed',
    'mark:archived',
    'mark:unarchived',
  ],
};

/** protocol/specs/src/steward/rules.json, as `StewardRules` types it. */
export const STEWARD_RULES: tables['StewardRules'] = {
  $comment:
    'The rules by which the Steward asks for jobs (STEWARD.md § The rules). A rule is an implication and what makes its conclusion so: wherever `where` is so, `holds` must be, and where it is not, `make` is asked for. Each is whole, and knows of no other. Its words are the facts of definitions/tables/steward/words.ml, and those that are defined here, by the ways for each to be so. STEWARD.md shows each rule and each definition as it is printed from here, and the compiler refuses a page that shows it otherwise. The Steward carries out what is here, and knows no rule and no word that is defined by its name.',
  definitions: [
    {
      word: 'textual',
      of: ['c'],
      ways: [
        {
          name: 'own',
          where: [
            {
              word: 'decoded',
              of: ['c'],
            },
          ],
        },
        {
          name: 'read',
          where: [
            {
              word: 'derived',
              of: ['c'],
            },
          ],
        },
      ],
    },
    {
      word: 'text',
      of: ['r', 'c'],
      ways: [
        {
          name: 'own',
          where: [
            {
              word: 'content',
              of: ['r', 'c'],
            },
            {
              word: 'decoded',
              of: ['c'],
            },
          ],
        },
        {
          name: 'read',
          where: [
            {
              word: 'derived',
              of: ['c'],
            },
            {
              word: 'anchored',
              of: ['r', 'c'],
            },
          ],
        },
      ],
    },
  ],
  rules: [
    {
      name: 'resource-text',
      where: [
        {
          word: 'resource',
          of: ['r'],
        },
        {
          not: true,
          word: 'archived',
          of: ['r'],
        },
        {
          word: 'content',
          of: ['r', 'c'],
        },
        {
          word: 'textual',
          of: ['c'],
        },
      ],
      holds: {
        word: 'text',
        of: ['r', 'c'],
      },
      make: {
        jobType: 'yield',
        yields: 'anchored-text',
        of: ['r', 'c'],
      },
      for: {
        word: 'creator',
        of: ['r'],
      },
      retry: {
        count: 3,
        everyMs: 86400000,
      },
    },
  ],
  pauseAfterCount: 3,
};

/** protocol/specs/src/steward/words.json, as `StewardWords` types it. */
export const STEWARD_WORDS: tables['StewardWords'] = {
  $comment:
    "The facts: what a Steward reads, and what each says (STEWARD.md § The words). Any other word of a rule's is defined, of these, in definitions/tables/steward/rules.ml. This list is closed: a new rule of these, and a new definition, is no code, and a new fact is a change of Protocol, with cases in definitions/tables/steward/rule_cases.ml. A resource is one the record has. A content is what a file holds: its bytes, by their checksum, and the media type they are read as, which is taken without its parameters and in lower case, since the record has it as it was given.",
  facts: [
    {
      word: 'resource',
      of: ['resource'],
      means: 'The record has the resource r.',
    },
    {
      word: 'archived',
      of: ['resource'],
      means: 'r is archived.',
    },
    {
      word: 'content',
      of: ['resource', 'content'],
      means:
        "c is what r's display holds now. A resource with no display has none.",
    },
    {
      word: 'decoded',
      of: ['content'],
      means:
        "A file of c's media type is its own text: its `textSource` in definitions/tables/media_types/registry.ml is `decode`, or it is a `text/` type that has no row there.",
    },
    {
      word: 'derived',
      of: ['content'],
      means:
        "The text of a file of c's media type has to be read out of it: its `textSource` there is `derived`.",
    },
    {
      word: 'anchored',
      of: ['resource', 'content'],
      means:
        "r has an anchored text whose `contentChecksum` is c's, whoever added it and with whatever it was read. A decline is one: it says why there are no words.",
      madeBy: {
        jobType: 'yield',
        yields: 'anchored-text',
      },
    },
  ],
  people: [
    {
      word: 'creator',
      of: ['resource'],
      means:
        'Whoever is behind r: the `creator` of the first event of its log, its `yield:created` or its `yield:cloned`.',
    },
  ],
};

/** protocol/specs/src/weaver/folded.json, as `WeaverFolded` types it. */
export const WEAVER_FOLDED: tables['WeaverFolded'] = {
  $comment:
    "The events of the record a Weaver's fold applies (WEAVER.md § The fold). Applying an event is changing the graph as WEAVER.md § The fold says that event changes it, and as definitions/tables/weaver/fold_cases.ml states it. `follows` is the logs it follows, by what they are of, and `events` each event the fold applies, a recorded event of definitions/tables/bus/registry.ml (a `storedEvent` channel) in a log of a kind it follows. Every other event of a log it follows is taken as nothing: it changes nothing in the graph, and its cursor passes it.",
  follows: ['resource', 'conversation'],
  events: [
    'yield:created',
    'mark:archived',
    'mark:unarchived',
    'mark:added',
    'mark:removed',
    'mark:body-updated',
    'mark:entity-tag-added',
    'mark:entity-tag-removed',
    'yield:turn-added',
    'conversation:run-started',
  ],
};

/** protocol/specs/src/weaver/messages.json, as `WeaverMessages` types it. */
export const WEAVER_MESSAGES: tables['WeaverMessages'] = {
  $comment:
    "The words of the Weaver's refusals to start and of the messages it logs that a reader of its output relies on (WEAVER.md), word for word. `boot` is each refusal to start whose words are stated, written in definitions/tables/service_environment/boot_refusals.ml's `line`, once, to stderr, before the service exits with that table's `exitCode`: a row that names `bootRefusal` is that table's refusal of that name, its `{service}` `weaver` and its `{schema}` `WeaverConfig`. A refusal to start with no row here is the implementation's to word. `logged` is each message of its own it logs, at its `level`, with the facts named in `fields`, each of the form given, and the facts named in `carries` beside them. A field's `{name}` is filled as the row's `situation` says, and nothing else in it varies. A message other services log too, such as `confirmed`, is definitions/tables/service_telemetry/messages.ml's. Reconcile's divergence has a row for each `reason` it gives, and a resource or a conversation that differs in several ways is logged once, with one of them.",
  boot: [
    {
      name: 'unnamed',
      situation:
        'Started without `--config <path>` or `--config=<path>` naming a path.',
      bootRefusal: 'unnamed',
    },
    {
      name: 'unreadable',
      situation: 'The path names no file the service can read.',
      bootRefusal: 'unreadable',
    },
    {
      name: 'not-json',
      situation: 'The file is not JSON.',
      bootRefusal: 'not-json',
    },
    {
      name: 'invalid',
      situation: 'The document is not a WeaverConfig.',
      bootRefusal: 'invalid',
    },
    {
      name: 'no-service-account',
      situation:
        '`XYNOLOG_OIDC_CLIENT_ID` or `XYNOLOG_OIDC_CLIENT_SECRET` is unset or empty.',
      bootRefusal: 'no-service-account',
    },
    {
      name: 'unset',
      situation: 'The variable `graph.passwordEnv` names is unset or empty.',
      bootRefusal: 'unset',
    },
  ],
  logged: [
    {
      name: 'frame-unrecorded',
      level: 'error',
      situation:
        'A frame on a channel of the record that carries no recorded event (WEAVER.md § What it follows): `{channel}` is the channel. `error` says why it carries none.',
      message: 'A frame on a channel of the record is not a recorded event',
      fields: {
        channel: '{channel}',
      },
      carries: ['error'],
    },
    {
      name: 'divergent-missing-node',
      level: 'warn',
      situation:
        'A resource of the catalog that the graph does not have (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.',
      message: 'Reconcile divergence: healing from the record',
      fields: {
        resourceId: '{resourceId}',
        reason: 'missing-node',
      },
      carries: [],
    },
    {
      name: 'divergent-archived-mismatch',
      level: 'warn',
      situation:
        "A resource of the catalog whose archived flag in the graph is not the record's (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.",
      message: 'Reconcile divergence: healing from the record',
      fields: {
        resourceId: '{resourceId}',
        reason: 'archived-mismatch',
      },
      carries: [],
    },
    {
      name: 'divergent-entity-types-mismatch',
      level: 'warn',
      situation:
        "A resource of the catalog whose entity types in the graph are not the record's (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.",
      message: 'Reconcile divergence: healing from the record',
      fields: {
        resourceId: '{resourceId}',
        reason: 'entity-types-mismatch',
      },
      carries: [],
    },
    {
      name: 'divergent-annotation-set-mismatch',
      level: 'warn',
      situation:
        'A resource of the catalog of which the graph and the record do not hold the same annotations (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.',
      message: 'Reconcile divergence: healing from the record',
      fields: {
        resourceId: '{resourceId}',
        reason: 'annotation-set-mismatch',
      },
      carries: [],
    },
    {
      name: 'divergent-annotation-creator-unrecorded',
      level: 'warn',
      situation:
        'A resource of the catalog with an annotation in the graph whose creator the record does not state (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.',
      message: 'Reconcile divergence: healing from the record',
      fields: {
        resourceId: '{resourceId}',
        reason: 'annotation-creator-unrecorded',
      },
      carries: [],
    },
    {
      name: 'divergent-annotation-content-mismatch',
      level: 'warn',
      situation:
        "A resource of the catalog with an annotation in the graph that is not what the graph is to hold of the record's (WEAVER.md § Reconcile), before it is healed: `{resourceId}` is the resource.",
      message: 'Reconcile divergence: healing from the record',
      fields: {
        resourceId: '{resourceId}',
        reason: 'annotation-content-mismatch',
      },
      carries: [],
    },
    {
      name: 'divergent-missing-conversation',
      level: 'warn',
      situation:
        'A conversation of the knowledge base that the graph does not have (WEAVER.md § Reconcile), before it is healed: `{conversationId}` is the conversation.',
      message: 'Reconcile divergence: healing from the record',
      fields: {
        conversationId: '{conversationId}',
        reason: 'missing-conversation',
      },
      carries: [],
    },
    {
      name: 'divergent-conversation-turns-mismatch',
      level: 'warn',
      situation:
        'A conversation of the knowledge base of which the graph and the record do not hold the same turns, each after the same one and with the same message (WEAVER.md § Reconcile), before it is healed: `{conversationId}` is the conversation.',
      message: 'Reconcile divergence: healing from the record',
      fields: {
        conversationId: '{conversationId}',
        reason: 'conversation-turns-mismatch',
      },
      carries: [],
    },
    {
      name: 'divergent-conversation-given-mismatch',
      level: 'warn',
      situation:
        'A conversation of the knowledge base in which the graph and the record do not say a model was given the same texts (WEAVER.md § Reconcile), before it is healed: `{conversationId}` is the conversation.',
      message: 'Reconcile divergence: healing from the record',
      fields: {
        conversationId: '{conversationId}',
        reason: 'conversation-given-mismatch',
      },
      carries: [],
    },
    {
      name: 'rebuild-malformed',
      level: 'error',
      situation:
        "A `weave:rebuild` whose payload is not its channel's (WEAVER.md § Rebuild): `{fault}` is the payload's first fault, in the words TRANSPORT-CONTRACT.md § Identity says a fault in.",
      message: 'A weave:rebuild that is no rebuild command was passed by',
      fields: {
        error: '{fault}',
      },
      carries: [],
    },
  ],
};

/** protocol/specs/src/worker/answer-formats.json, as `WorkerAnswerFormats` types it. */
export const WORKER_ANSWER_FORMATS: tables['WorkerAnswerFormats'] = {
  $comment:
    'What a Worker service asks a model to answer in (WORKER-SERVICE.md § The request, § The five kinds of mark job): the JSON Schema of one element of the array a detection asks for. `formats` has one row for each motivation a `mark` job takes (MarkJobParams), named by it, and `count`, the count a linking job asks of each piece beside its extraction. A request asks for an array of `element`: on an Ollama engine as `format`, `{"type": "array", "items": <element>}` (D1), and on an Anthropic one as `output_config`, `{"format": {"type": "json_schema", "schema": {"type": "array", "items": <element>}}}` (D20), the element written as it is here, member for member. What a Google, an OpenAI or a Together engine is sent of each (D23 to D25) is made of it in definitions/tables/inference/driver_cases.ml\'s `requests`. A generation (a `yield` job) asks for no format: its answer is the document.',
  formats: [
    {
      name: 'highlighting',
      about:
        'A highlight: the passage, and up to 64 characters before and after it (K1).',
      element: {
        type: 'object',
        properties: {
          exact: {
            type: 'string',
          },
          prefix: {
            type: 'string',
          },
          suffix: {
            type: 'string',
          },
        },
        required: ['exact'],
        additionalProperties: false,
      },
    },
    {
      name: 'commenting',
      about:
        'A comment: the passage, the comment, and what stands before and after (K2).',
      element: {
        type: 'object',
        properties: {
          exact: {
            type: 'string',
          },
          comment: {
            type: 'string',
          },
          prefix: {
            type: 'string',
          },
          suffix: {
            type: 'string',
          },
        },
        required: ['exact', 'comment'],
        additionalProperties: false,
      },
    },
    {
      name: 'assessing',
      about:
        'An assessment: the passage, the assessment, and what stands before and after (K3).',
      element: {
        type: 'object',
        properties: {
          exact: {
            type: 'string',
          },
          assessment: {
            type: 'string',
          },
          prefix: {
            type: 'string',
          },
          suffix: {
            type: 'string',
          },
        },
        required: ['exact', 'assessment'],
        additionalProperties: false,
      },
    },
    {
      name: 'linking',
      about:
        'A mention: the passage, the entity type it is a mention of, and what stands before and after (K4).',
      element: {
        type: 'object',
        properties: {
          exact: {
            type: 'string',
          },
          entityType: {
            type: 'string',
          },
          prefix: {
            type: 'string',
          },
          suffix: {
            type: 'string',
          },
        },
        required: ['exact', 'entityType'],
        additionalProperties: false,
      },
    },
    {
      name: 'tagging',
      about:
        'A passage of the category asked for, and what stands before and after (K7).',
      element: {
        type: 'object',
        properties: {
          exact: {
            type: 'string',
          },
          prefix: {
            type: 'string',
          },
          suffix: {
            type: 'string',
          },
        },
        required: ['exact'],
        additionalProperties: false,
      },
    },
    {
      name: 'count',
      about:
        'The count a linking job asks of a piece beside its extraction: how many mentions of the type it holds (K4). It states no `minimum` and no `maximum`, which not every provider takes in a schema: the Worker reads a whole number of 0 or more, and anything else as no count (K6).',
      element: {
        type: 'object',
        properties: {
          count: {
            type: 'integer',
          },
        },
        required: ['count'],
        additionalProperties: false,
      },
    },
  ],
};

/** protocol/specs/src/worker/generation-choices.json, as `WorkerGenerationChoices` types it. */
export const WORKER_GENERATION_CHOICES: tables['WorkerGenerationChoices'] = {
  $comment:
    "What a generation can be asked to make, and how it can be organized: the values of GenerationJobRequest's `task` and `structure` a worker has words of its own for (WORKER-SERVICE.md Y2), each with the label a client offers it by. A client that offers them derives its choices from here, in this order. Both stay strings: any other value goes to the model as it is written. The words each value puts in the prompt are definitions/tables/worker/prompt_cases.ml's, which has a yield case stating each.",
  tasks: [
    {
      value: 'resource',
      label: 'Article',
      asks: "A concise, informative resource about the job's title.",
    },
    {
      value: 'answer',
      label: 'Answer',
      asks: "A direct, concise answer to the question the job's title is, from the context.",
    },
    {
      value: 'summary',
      label: 'Summary',
      asks: "A concise summary of what the job's title names.",
    },
  ],
  unsetTask: 'resource',
  structures: [
    {
      value: 'prose',
      label: 'Prose',
      asks: 'Flowing paragraphs, with no section headings.',
    },
    {
      value: 'sections',
      label: 'Sections',
      asks: 'Titled sections of paragraphs.',
    },
    {
      value: 'chat',
      label: 'Chat transcript',
      asks: 'Alternating turns, each labeled with its speaker.',
    },
  ],
};

/** protocol/specs/src/worker/messages.json, as `WorkerMessages` types it. */
export const WORKER_MESSAGES: tables['WorkerMessages'] = {
  $comment:
    "The words of a Worker service's refusals to start, of the errors it fails a job with, and of the messages it logs that a reader of its output relies on (WORKER-SERVICE.md), word for word. A text's `{name}` is filled as the row's `situation` says, and nothing else in it varies; a hole whose words the situation says vary is some text on one line. `boot` is each refusal to start, written in definitions/tables/service_environment/boot_refusals.ml's `line`, once, to stderr, before the service exits with that table's `exitCode`: a row that names `bootRefusal` is that table's refusal of that name, its `{service}` `worker` and its `{schema}` `WorkerConfig`; any other row is the worker's own. `job` is how an error names the job, by its type, as `{job}`. `errors` is each error a job is failed with whose words a clause of WORKER-SERVICE.md names; an error no clause names is the implementation's to word; an error that repeats what another said (the record's refusal of a resource or of a commit, the claim's of a job the worker stopped holding) is that one's words, not these. `factory` is each refusal of the factory that makes an engine's client, carried as the `{refused}` of a refusal to start, of this table's `boot` and of definitions/tables/librarian/messages.ml's. `details`, `waits`, `said` and `stopDetails` are the words a hole of an error is made of: `unreadable`'s `{detail}`, `wait-stated`'s `{said}`, the `{source}` of `limits-refused`, `limits-unanswered` and `limits-unstated` and the `{said}` of `pdf-cut-off` and `pdf-uncompiled`, and the `{why}` of `withheld` and `generation-failed`. `logged` is each message a Worker service logs that no other service logs, at its `level`, with the facts named in `fields`, each of the form given, and the facts named in `carries` beside them. A message other services log too, such as `confirmed`, is definitions/tables/service_telemetry/messages.ml's, but for what an engine's driver logs of its generations and what a limits answer logs of the engines it leaves out: a Librarian asks its models through the same drivers and answers its limits requests the same way, and logs these rows as they are, as an error a driver fails with is one of `errors` in a Librarian too.",
  boot: [
    {
      name: 'unnamed',
      situation:
        'Started without `--config <path>` or `--config=<path>` naming a path.',
      bootRefusal: 'unnamed',
    },
    {
      name: 'unreadable',
      situation: 'The path names no file the service can read.',
      bootRefusal: 'unreadable',
    },
    {
      name: 'not-json',
      situation: 'The file is not JSON.',
      bootRefusal: 'not-json',
    },
    {
      name: 'invalid',
      situation: 'The document is not a WorkerConfig.',
      bootRefusal: 'invalid',
    },
    {
      name: 'key-unset',
      situation: '`XYNOLOG_OIDC_CLIENT_KEY` is unset or empty.',
      refusal:
        "XYNOLOG_OIDC_CLIENT_KEY is not set in the worker's environment: a worker signs in as a service account",
    },
    {
      name: 'key-unreadable',
      situation:
        '`XYNOLOG_OIDC_CLIENT_KEY` is not a PEM private key the service can read without a passphrase.',
      refusal:
        "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not an unencrypted PEM private key",
    },
    {
      name: 'key-not-rsa',
      situation: '`XYNOLOG_OIDC_CLIENT_KEY` is a private key that is not RSA.',
      refusal:
        "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not an RSA key: a worker signs its assertions with RS256",
    },
    {
      name: 'api-key-unset',
      situation:
        "An engine names, by its `apiKeyEnv`, a variable that is unset or empty: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits.",
      refusal:
        "knowledgeBases[{knowledgeBase}].engines[{engine}].apiKeyEnv names a variable that is not set in the worker's environment",
    },
    {
      name: 'api-key-unnamed',
      situation:
        "An engine whose provider always takes a key (definitions/tables/inference/provider_keys.ml) names no variable for one by its `apiKeyEnv`: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, `{provider}` its provider, and `{refused}` `factory`'s `key-required`.",
      refusal:
        'knowledgeBases[{knowledgeBase}].engines[{engine}].apiKeyEnv is not stated, and knowledgeBases[{knowledgeBase}].engines[{engine}].engine.provider is {provider}: {refused}',
    },
    {
      name: 'catalogue-refused',
      situation:
        "An engine whose client is made with what the model catalogue says of its model, where the file `modelCatalogue` names cannot be read, states nothing of the model, or names a least reasoning effort the provider has no level for: `{catalogue}` is `modelCatalogue`, `{knowledgeBase}` the index of the engine's knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, and `{refused}` `factory`'s `catalogue-unreadable`, `catalogue-lacks-model` or `effort-unsendable`.",
      refusal:
        'modelCatalogue names {catalogue}, which does not serve knowledgeBases[{knowledgeBase}].engines[{engine}]: {refused}',
    },
    {
      name: 'provider-unmade',
      situation:
        "An engine of a provider the implementation makes no client of, or can make none of: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, `{provider}` its provider, and `{refused}` `factory`'s `not-made` or `unready`.",
      refusal:
        'knowledgeBases[{knowledgeBase}].engines[{engine}].engine.provider is {provider}: {refused}',
    },
    {
      name: 'domain-twice',
      situation:
        'Two of `knowledgeBases` name one `domain`: `{later}` is the index of the later, and `{earlier}` of the earlier, each in decimal digits.',
      refusal:
        'knowledgeBases[{later}].domain is the domain of knowledgeBases[{earlier}]: a worker serves a knowledge base once',
    },
    {
      name: 'text-by-a-model',
      situation:
        "An engine with a model whose `jobs` name one that yields an anchored text: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, `{engine}` its index in that one's `engines`, and `{filter}` that of the first such filter in its `jobs`, each in decimal digits.",
      refusal:
        'knowledgeBases[{knowledgeBase}].engines[{engine}].jobs[{filter}] is for an anchored text, which is read from a file and not asked of a model: an engine that `reads` that type of file gives it',
    },
    {
      name: 'reader-unready',
      situation:
        "An engine that reads files, where a process the service opens them in cannot be started, or its program does not say its version: `{knowledgeBase}` is the index of its knowledge base in `knowledgeBases`, and `{engine}` its index in that one's `engines`, each in decimal digits, `{program}` the program's name, and `{why}` the system's reason, which varies.",
      refusal:
        'knowledgeBases[{knowledgeBase}].engines[{engine}] reads files with {program}, which cannot be run: {why}',
    },
    {
      name: 'none-admits',
      situation:
        'Every knowledge base refused the service before any was confirmed.',
      refusal:
        'No knowledge base admits this worker: each of its knowledgeBases refused it',
    },
    {
      name: 'cannot-listen',
      situation:
        "The service cannot listen on its `port`: `{port}` is the port, in decimal digits, and `{why}` the system's reason, which varies.",
      refusal: 'Cannot listen on port {port}: {why}',
    },
  ],
  job: {
    mark: 'mark ({motivation})',
    yield: 'yield ({yields})',
  },
  errors: [
    {
      name: 'unextractable',
      situation:
        'A job on a resource whose media type has no text the worker can read: `{resourceId}` is the resource, and `{mediaType}` its media type.',
      error:
        "Cannot run {job} on resource {resourceId}: media type '{mediaType}' has no extractable text to analyze",
    },
    {
      name: 'text-not-yet',
      situation:
        "A mark job on a resource whose text is derived, and that has no text read from its display's bytes: `{resourceId}` is the resource.",
      error:
        'Cannot run {job} on resource {resourceId}: it has no anchored text yet',
    },
    {
      name: 'text-not-made',
      situation:
        "Such a job, where the job for that text that ended last has failed (WORKER-SERVICE.md N4): `{resourceId}` is the resource, and `{why}` that job's `error`.",
      error:
        'Cannot run {job} on resource {resourceId}: its text could not be made: {why}',
    },
    {
      name: 'job-stalled',
      situation:
        'A job a worker held that showed no activity for `heldJobStallMs` of definitions/tables/client/timing.ml (WORKER-SERVICE.md R3): `{minutes}` is that, in minutes, in decimal digits.',
      error: 'The job stalled: nothing was heard of it for {minutes} minutes',
    },
    {
      name: 'base-in-trouble',
      situation:
        'A job a worker held when its work at the knowledge base ended for any other trouble (WORKER-SERVICE.md R3): `{why}` is what the trouble was.',
      error: 'The worker had to start again while it did the job: {why}',
    },
    {
      name: 'display-changed',
      situation:
        'A mark job on a resource whose text is derived by the description the job read, and that has no derived text (`no-map`) by the time the job asks for it: `{resourceId}` is the resource.',
      error:
        'Cannot run {job} on resource {resourceId}: its content was replaced while the job was reading it',
    },
    {
      name: 'reader-unstarted',
      situation:
        "A job for a resource's anchored text, where a process that reads the file cannot be started (WORKER-SERVICE.md W6): `{resourceId}` is the resource, `{program}` the program's name, and `{why}` the system's reason, which varies.",
      error:
        'Cannot run {job} on resource {resourceId}: {program} could not be started: {why}',
    },
    {
      name: 'reader-ended-again',
      situation:
        "A job for a resource's anchored text, where a process that reads the file ended before its answer was whole, or was ended, and so did the one started after it (WORKER-SERVICE.md W6): `{resourceId}` is the resource, `{program}` the program's name, and `{why}` how the second ended, which varies.",
      error:
        'Cannot run {job} on resource {resourceId}: {program} ended twice before its answer was whole: {why}',
    },
    {
      name: 'document-overdue',
      situation:
        "A job for a resource's anchored text, where the document was not read to its end in the time it has, which goes by its pages and by the size of its images (WORKER-SERVICE.md W6): `{resourceId}` is the resource, and `{pages}` how many pages it has, in decimal digits.",
      error:
        'Cannot run {job} on resource {resourceId}: it was not read to its end in the time that its {pages} pages have',
    },
    {
      name: 'not-served',
      situation: 'A job the filters of the engine that took it do not take.',
      error: 'Worker not configured for job: {job}',
    },
    {
      name: 'no-processor',
      situation: 'A tagging job handed over without the schema it names.',
      error: 'No processor for job: {job}',
    },
    {
      name: 'window-too-small',
      situation:
        'A model whose window leaves a piece 64 tokens or fewer: `{contextTokens}` is the window, `{scaffoldTokens}` the tokens of the prompt without its piece, and `{inputBudget}` what is left, each in decimal digits.',
      error:
        'Inference window too small for detection: context {contextTokens} tokens minus scaffold {scaffoldTokens} leaves an input budget of {inputBudget} (need > 64). Use a model with a larger context window or reduce the prompt scaffold.',
    },
    {
      name: 'refused',
      situation:
        "A generation the provider refused: `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml, `{status}` the refusal's status, in decimal digits, and `{message}` the words of its body's `error.message`, or the body as it was sent where it is not JSON whose `error` has a `message` that is a text.",
      error: '{called} API error ({status}): {message}',
    },
    {
      name: 'generation-unanswered',
      situation:
        "A generation that ended with no status and no whole answer, on every asking it was given (WORKER-SERVICE.md F10): its connection was not made, or ended first, as one that ends part of the way through a stream does, or with no message in it, or it held an event that is not JSON. `{model}` is the model, and `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml.",
      error:
        "Failed to generate with '{model}' from {called}: no whole answer came",
    },
    {
      name: 'generation-failed',
      situation:
        "A generation the provider says failed, for a reason that withholds nothing (WORKER-SERVICE.md F15): an OpenAI answer with a `status` of `failed`, or an `error` event in the stream an Anthropic answer is. `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml, `{code}` the OpenAI answer's `error.code` or the Anthropic event's `error.type`, or `unknown` where it states none, and `{why}` `stopDetails`' `explanation`, where its situation holds.",
      error: '{called} reported that the generation failed: {code}{why}',
    },
    {
      name: 'unreadable',
      situation:
        "An answer that cannot be read: `{detail}` is one of `details`, and `{stopReason}` why the model stopped: `end_turn` where it finished, `max_tokens` where it was cut off, the provider's own word for any other reason, and `unknown` where the provider states none.",
      error:
        'Structured response could not be read: {detail} (stop_reason: {stopReason})',
    },
    {
      name: 'wait-stated',
      situation:
        "A refusal whose stated wait is over 120 seconds: `{failure}` is the refusal's error, `refused` or `limits-refused`, and `{said}` one of `waits`.",
      error:
        '{failure}; the provider said to wait ({said}), which is longer than the 120 seconds this driver waits',
    },
    {
      name: 'withheld',
      situation:
        "An answer the provider withheld (WORKER-SERVICE.md F12): `{reason}` is the provider's word for why, and `{why}` is made of `stopDetails`' parts, each where its situation holds. The word is `refusal` of an Anthropic answer whose `stop_reason` is that, and of an OpenAI answer that holds a part of `type` `refusal`; `content_filter` of an OpenAI answer that is incomplete for that reason, and the `error.code` of one that failed for what was asked; and of a Google answer its `promptFeedback.blockReason`, or its candidate's `finishReason`. A streamed Anthropic answer states its `stop_details` on its `message_delta` event, beside its `stop_reason`.",
      error: 'The provider withheld its answer: {reason}{why}',
    },
    {
      name: 'no-structured-outputs',
      situation:
        'A mark job on an Anthropic model the Models API does not report strict structured outputs for: `{model}` is the model.',
      error:
        "Model '{model}' does not report support for strict structured outputs (Models API capabilities.structured_outputs). It is refused: a generation the provider does not hold to the schema can come back unreadable. Give the agent that does this work a model that reports supported: true.",
    },
    {
      name: 'catalogue-no-structured-outputs',
      situation:
        'A generation of an array of objects on a Google, an OpenAI or a Together engine whose model the model catalogue does not say holds a reply to a schema, whether it says that it does not or says nothing of it: `{model}` is the model.',
      error:
        "Model '{model}' is not known to hold a reply to a JSON Schema: the model catalogue does not say that it does. It is refused: a generation the provider does not hold to the schema can come back unreadable. Give the agent that does this work a model the catalogue says holds a reply to a schema.",
    },
    {
      name: 'limits-refused',
      situation:
        "A request that learns a model's limits refused: `{model}` is the model, `{source}` what was asked, `said`'s row for the provider, `{status}` the status, in decimal digits, and `{message}` what `refused` fills its `{message}` with.",
      error:
        "Failed to discover model limits for '{model}' from {source}: refused with status {status}: {message}",
    },
    {
      name: 'limits-unanswered',
      situation:
        "A request that learns a model's limits that ended with no status and no whole answer, on every asking it was given: `{model}` is the model, and `{source}` what was asked, `said`'s row for the provider.",
      error:
        "Failed to discover model limits for '{model}' from {source}: no whole answer came",
    },
    {
      name: 'limits-unstated',
      situation:
        "A request that learns a model's limits answered without them: `{model}` is the model, and `{source}` what was asked, `said`'s row for the provider. An Ollama's `/api/show` states no context length (WORKER-SERVICE.md M2). Anthropic's Models API states no `max_input_tokens` or no `max_tokens`, or either as null (M5). Google's `models.get` states no `inputTokenLimit` or no `outputTokenLimit` (M6). Together's model list is no array, or has no entry for the model (M8).",
      error:
        "Failed to discover model limits for '{model}' from {source}: its answer states none",
    },
    {
      name: 'unsupported-output',
      situation:
        "A yield job for a media type the worker does not generate: `{mediaType}` is the job's `outputMediaType`, and `{generatable}` each media type definitions/tables/media_types/registry.ml says is generatable, in its order, joined by ` or `.",
      error:
        'Unsupported outputMediaType for generation: {mediaType}. Generation produces {generatable}.',
    },
    {
      name: 'over-window',
      situation:
        "A generation on an Ollama engine whose prompt and length are together over its model's window, in tokens as WORKER-SERVICE.md D3 counts them, refused before it is asked: a yield job's (Y2), and any other the engine's driver is asked for, a Librarian's among them. `{promptTokens}` is the tokens of the prompt, `{maxTokens}` the tokens asked for, a yield job's `maxTokens`, `{model}` the model, and `{contextTokens}` its window, each number in decimal digits.",
      error:
        "The prompt (~{promptTokens} tokens) and the {maxTokens} tokens asked for are together over the context window of '{model}' ({contextTokens} tokens)",
    },
    {
      name: 'pdf-cut-off',
      situation:
        "A yield job to PDF whose model was cut off in a source that does not compile (Y12): `{maxTokens}` is the tokens asked for, in decimal digits, and `{said}` what the compiler said, which varies, or `said`'s `compile-timed-out` or `compile-outgrew`.",
      error:
        'Generation stopped at the maxTokens ceiling ({maxTokens} tokens) and the cut-off Typst source does not compile — repair cannot help; raise maxTokens. Compile error: {said}',
    },
    {
      name: 'pdf-uncompiled',
      situation:
        "A yield job to PDF whose source did not compile, and neither did either repair of it (Y12): `{said}` is what the compiler said of the last, which varies, or `said`'s `compile-timed-out` or `compile-outgrew`.",
      error: 'Typst compilation failed after 2 repair attempts: {said}',
    },
    {
      name: 'output-too-large',
      situation:
        'A yield job that made a document of more than 209715200 bytes (Y14): `{bytes}` is how many it is, in decimal digits.',
      error:
        'Generated artifact exceeds the output byte budget: {bytes} bytes > 209715200. Refusing a runaway generation.',
    },
  ],
  factory: [
    {
      name: 'key-required',
      situation:
        "A provider that always takes a key, given none: `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml.",
      refused: 'api_key is required for the {called} inference client',
    },
    {
      name: 'catalogue-unreadable',
      situation:
        "A provider whose client is made with what the model catalogue says of its model, where the catalogue's file cannot be read as one: `{why}` is the reader's reason, which varies.",
      refused: 'the model catalogue cannot be read: {why}',
    },
    {
      name: 'catalogue-lacks-model',
      situation:
        'A provider whose client is made with what the model catalogue says of its model, where the catalogue states nothing of that model: `{generatedAt}` is when the catalogue says it was made, as it says it, `{model}` the model, and `{provider}` the provider.',
      refused:
        'the model catalogue (models.dev, {generatedAt}) states nothing of the model {model} of the provider {provider}',
    },
    {
      name: 'effort-unsendable',
      situation:
        "A provider whose client is made with what the model catalogue says of its model, where the least reasoning effort the catalogue names is one the provider's API has no level for: `{effort}` is the effort, `{model}` the model, and `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml.",
      refused:
        "the model catalogue names {effort} as the least reasoning effort of the model {model}, which {called}'s API has no level for",
    },
    {
      name: 'not-made',
      situation:
        'A provider the implementation makes no client of: `{provider}` is the provider.',
      refused: 'this implementation makes no client of the provider {provider}',
    },
    {
      name: 'unready',
      situation:
        "A process that can make no client to send the provider's requests with, as one on a machine with no certificates to trust: `{called}` is the provider's `called` in definitions/tables/inference/provider_keys.ml, and `{why}` is the reason, which varies.",
      refused: 'no client can be made to ask {called} with: {why}',
    },
  ],
  details: [
    {
      name: 'not-json',
      situation: 'An answer that is not JSON.',
      detail: 'response is not valid JSON',
    },
    {
      name: 'not-array',
      situation:
        'An answer that is JSON and not an array: `{kind}` is what it is, `object`, `string`, `number`, `boolean` or `null`.',
      detail: 'parsed to {kind}, not an array',
    },
    {
      name: 'empty',
      situation: 'An answer with no text.',
      detail: 'response is empty',
    },
    {
      name: 'not-an-object',
      situation:
        'An answer given whole, and not as a stream, whose body is not a JSON object, so that it states no text and no reason the model stopped, which is then `unknown`.',
      detail: "the provider's answer is not a JSON object",
    },
    {
      name: 'several',
      situation:
        "An answer that holds more than the one asked for, none of which is chosen: `{count}` is how many, in decimal digits: a Google answer's candidates, an OpenAI answer's final texts, or a Together answer's choices.",
      detail: 'the reply holds {count} answers, not one',
    },
    {
      name: 'no-elements',
      situation:
        "An OpenAI engine's answer that is JSON, and is not an object whose `elements` is an array (WORKER-SERVICE.md D24).",
      detail: 'the reply is no object whose `elements` is an array',
    },
  ],
  waits: [
    {
      name: 'seconds',
      situation: 'A `retry-after` of `{seconds}`, as it was sent.',
      said: 'retry-after: {seconds}',
    },
    {
      name: 'milliseconds',
      situation: 'A `retry-after-ms` of `{milliseconds}`, as it was sent.',
      said: 'retry-after-ms: {milliseconds}',
    },
    {
      name: 'delay',
      situation:
        "A `retryDelay` of `{delay}`, as it was sent, in the `google.rpc.RetryInfo` of a Google refusal's body.",
      said: 'retryDelay: {delay}',
    },
  ],
  said: [
    {
      name: 'limits-from-ollama',
      situation:
        "What is asked of an Ollama model's limits (WORKER-SERVICE.md M2): the `{source}` of each error of learning them.",
      said: "Ollama's /api/show",
    },
    {
      name: 'limits-from-anthropic',
      situation:
        "What is asked of an Anthropic model's limits (WORKER-SERVICE.md M5): the `{source}` of each error of learning them.",
      said: 'the Models API',
    },
    {
      name: 'limits-from-google',
      situation:
        "What is asked of a Google model's limits (WORKER-SERVICE.md M6): the `{source}` of each error of learning them.",
      said: "Google's models.get",
    },
    {
      name: 'limits-from-together',
      situation:
        "What is asked of a Together model's limits (WORKER-SERVICE.md M8): the `{source}` of each error of learning them.",
      said: "Together's model list",
    },
    {
      name: 'compile-timed-out',
      situation:
        "A PDF's source whose compile was ended for its time (Y19), in the place of what the compiler says of one it refuses, wherever that is said: `{seconds}` is `pdfCompileTimeoutMs` in definitions/tables/client/timing.ml, in seconds, in decimal digits.",
      said: 'error: the source was still compiling after {seconds} seconds and was stopped. Look for a loop that runs too long',
    },
    {
      name: 'compile-outgrew',
      situation:
        "A PDF's source whose compile was ended for the memory it took or for how much it wrote, or that ended by itself before it had said whether the source compiles (Y19), in the place of what the compiler says of one it refuses, wherever that is said.",
      said: 'error: compiling the source took more memory, or wrote more, than a compile may, and it was stopped. Look for a loop that builds too much',
    },
  ],
  stopDetails: [
    {
      name: 'category',
      situation:
        "The withheld answer's `stop_details.category` is a text that is not empty, as an Anthropic one's can be: `{category}` is that text. It is null or absent where the refusal maps to no category the provider names.",
      said: ' ({category})',
    },
    {
      name: 'prompt-blocked',
      situation:
        "What a Google engine's provider withheld it withheld for its prompt: the answer's `promptFeedback` states a `blockReason`.",
      said: ' (the prompt was blocked)',
    },
    {
      name: 'explanation',
      situation:
        "The provider explains why in a text that is not empty: `{explanation}` is that text. It is an Anthropic answer's `stop_details.explanation`, a Google candidate's `finishMessage`, the `refusal` of an OpenAI answer's part of that `type`, or the `error.message` of an OpenAI answer that failed or of an `error` event in an Anthropic stream.",
      said: ': {explanation}',
    },
  ],
  logged: [
    {
      name: 'refused',
      level: 'error',
      situation:
        'A knowledge base that refused the worker: `{domain}` is its domain. `reason` says why.',
      message: 'Knowledge base refused the worker',
      fields: {
        domain: '{domain}',
      },
      carries: ['reason'],
    },
    {
      name: 'trouble',
      level: 'warn',
      situation:
        'A knowledge base in trouble, which the worker starts again: `{domain}` is its domain. `error` says what the trouble was, and `waitMs` how long it waits, in milliseconds.',
      message: 'Knowledge base in trouble — starting it again',
      fields: {
        domain: '{domain}',
      },
      carries: ['error', 'waitMs'],
    },
    {
      name: 'ollama-asked',
      level: 'debug',
      situation:
        "An Ollama engine's generation, before it is asked (WORKER-SERVICE.md D1): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature asked for, and `structured` whether the answer is to be an array of objects.",
      message: 'Generating text with Ollama',
      fields: {
        model: '{model}',
        promptLength: '{promptLength}',
        maxTokens: '{maxTokens}',
      },
      carries: ['temperature', 'structured'],
    },
    {
      name: 'ollama-thinking',
      level: 'warn',
      situation:
        "An Ollama engine's answer that carries a `thinking` although it was asked with `think: false`, said once for the answer: `{model}` is the model, and `{thinkingChars}` the length of its `thinking` in code points, in decimal digits.",
      message: 'Model produced hidden thinking despite think:false',
      fields: {
        model: '{model}',
        thinkingChars: '{thinkingChars}',
      },
      carries: [],
    },
    {
      name: 'ollama-empty',
      level: 'error',
      situation:
        "An Ollama engine's answer with no text (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length of its `thinking` in code points, or null where it carries none.",
      message: 'Empty response from Ollama',
      fields: {
        model: '{model}',
        stopReason: '{stopReason}',
      },
      carries: ['thinkingChars'],
    },
    {
      name: 'ollama-answered',
      level: 'info',
      situation:
        "An Ollama engine's generation answered with text: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.",
      message: 'Text generation completed',
      fields: {
        model: '{model}',
        textLength: '{textLength}',
        stopReason: '{stopReason}',
      },
      carries: [],
    },
    {
      name: 'asked',
      level: 'debug',
      situation:
        "A generation of text on an engine of any provider but Ollama, before it is asked (WORKER-SERVICE.md D20, D23, Y9): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent.",
      message: 'Generating text with inference client',
      fields: {
        model: '{model}',
        promptLength: '{promptLength}',
        maxTokens: '{maxTokens}',
      },
      carries: ['temperature'],
    },
    {
      name: 'asked-structured',
      level: 'debug',
      situation:
        "A generation of an array of objects on an engine of any provider but Ollama, once its model is known to hold a reply to a schema (F13) and before it is asked (D20, D23): `{model}` is the model, `{promptLength}` the prompt's length in code points, and `{maxTokens}` the tokens asked for, each number in decimal digits. `temperature` is the temperature the caller asked for, whether or not it is sent.",
      message: 'Generating structured output with inference client',
      fields: {
        model: '{model}',
        promptLength: '{promptLength}',
        maxTokens: '{maxTokens}',
      },
      carries: ['temperature'],
    },
    {
      name: 'answered',
      level: 'info',
      situation:
        "A generation of text answered, whether asked for as a stream or not, on an engine of any provider but Ollama: `{model}` is the model, `{textLength}` the text's length in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none.",
      message: 'Text generation completed',
      fields: {
        model: '{model}',
        textLength: '{textLength}',
        stopReason: '{stopReason}',
      },
      carries: ['providerRequestId'],
    },
    {
      name: 'answered-structured',
      level: 'info',
      situation:
        "A generation of an array of objects answered with one, on an engine of any provider but Ollama: `{model}` is the model, `{items}` how many objects it holds, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `providerRequestId` is what the provider names the answer by: an Anthropic answer's `request-id` header, an OpenAI answer's `x-request-id` header, a Google answer's `responseId`, or a Together answer's `id`; or null where it has none.",
      message: 'Structured generation completed',
      fields: {
        model: '{model}',
        items: '{items}',
        stopReason: '{stopReason}',
      },
      carries: ['providerRequestId'],
    },
    {
      name: 'anthropic-empty',
      level: 'error',
      situation:
        "An Anthropic engine's answer with no text block, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `contentTypes` is the `type` of each block of its `content`, in order.",
      message: 'Empty response from Anthropic',
      fields: {
        model: '{model}',
        stopReason: '{stopReason}',
      },
      carries: ['contentTypes'],
    },
    {
      name: 'google-empty',
      level: 'error',
      situation:
        "A Google engine's answer with no text but the model's thoughts, or none (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thoughtsTokens` is the answer's `thoughtsTokenCount`, or null where it states none.",
      message: 'Empty response from Google',
      fields: {
        model: '{model}',
        stopReason: '{stopReason}',
      },
      carries: ['thoughtsTokens'],
    },
    {
      name: 'openai-empty',
      level: 'error',
      situation:
        "An OpenAI engine's answer with no final text, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `outputTypes` is the `type` of each item of its `output`, in order.",
      message: 'Empty response from OpenAI',
      fields: {
        model: '{model}',
        stopReason: '{stopReason}',
      },
      carries: ['outputTypes'],
    },
    {
      name: 'together-empty',
      level: 'error',
      situation:
        "A Together engine's answer with no `content`, or an empty one (`details`' `empty`): `{model}` is the model, and `{stopReason}` why the model stopped, as `unreadable` says it. `thinkingChars` is the length of its `reasoning`, or of its `reasoning_content`, in code points, or null where it carries neither.",
      message: 'Empty response from Together',
      fields: {
        model: '{model}',
        stopReason: '{stopReason}',
      },
      carries: ['thinkingChars'],
    },
    {
      name: 'together-thinking',
      level: 'warn',
      situation:
        "A Together engine's answer that carries a `reasoning` or a `reasoning_content` although it was asked with `reasoning.enabled` false, said once for the answer: `{model}` is the model, and `{thinkingChars}` its length in code points, in decimal digits.",
      message: 'Model produced hidden thinking despite reasoning.enabled:false',
      fields: {
        model: '{model}',
        thinkingChars: '{thinkingChars}',
      },
      carries: [],
    },
    {
      name: 'together-window',
      level: 'warn',
      situation:
        "A Together model whose entry in the model list states no context length, so that its window is the model catalogue's (WORKER-SERVICE.md M8): `{model}` is the model, and `{contextTokens}` that window, in decimal digits.",
      message:
        "Together's model list states no context length for the model: its window is the model catalogue's word",
      fields: {
        model: '{model}',
        contextTokens: '{contextTokens}',
      },
      carries: [],
    },
    {
      name: 'generation-refused',
      level: 'error',
      situation:
        'A generation the provider refused, once it is not to be asked again (`refused`): `{provider}` is the provider, `{model}` the model, `{status}` the status, in decimal digits, and `{message}` what `refused` fills its `{message}` with.',
      message: 'The provider refused a generation',
      fields: {
        provider: '{provider}',
        model: '{model}',
        status: '{status}',
        said: '{message}',
      },
      carries: [],
    },
    {
      name: 'generation-unanswered',
      level: 'error',
      situation:
        "A generation that ended with no status and no whole answer, once it is not to be asked again (`generation-unanswered`): `{provider}` is the provider, and `{model}` the model. `reason` is the failure's words and those of what caused it.",
      message: 'The provider left a generation unanswered',
      fields: {
        provider: '{provider}',
        model: '{model}',
      },
      carries: ['reason'],
    },
    {
      name: 'generation-failed',
      level: 'error',
      situation:
        'A generation the provider answered as failed (`generation-failed`): `{provider}` is the provider, `{model}` the model, and `{code}` the code it states, or `unknown` where it states none.',
      message: 'The provider reported that a generation failed',
      fields: {
        provider: '{provider}',
        model: '{model}',
        code: '{code}',
      },
      carries: [],
    },
    {
      name: 'not-an-object',
      level: 'error',
      situation:
        "An answer given whole, and not as a stream, whose body is not a JSON object (`details`' `not-an-object`): `{provider}` is the provider, and `{model}` the model.",
      message: "The provider's answer is not a JSON object",
      fields: {
        provider: '{provider}',
        model: '{model}',
      },
      carries: [],
    },
    {
      name: 'several',
      level: 'error',
      situation:
        "An answer that holds more than the one asked for (`details`' `several`): `{provider}` is the provider, `{model}` the model, `{stopReason}` why the model stopped, as `unreadable` says it, and `{count}` how many it holds, in decimal digits.",
      message: 'The provider answered with more than the one answer asked for',
      fields: {
        provider: '{provider}',
        model: '{model}',
        stopReason: '{stopReason}',
        answers: '{count}',
      },
      carries: [],
    },
    {
      name: 'withheld',
      level: 'error',
      situation:
        "An answer the provider withheld (`withheld`): `{model}` is the model, and `{reason}` the provider's word for why, as `withheld` fills it. `category` is an Anthropic answer's `stop_details.category`, or null where it states none or is another provider's.",
      message: 'The provider withheld its answer',
      fields: {
        model: '{model}',
        stopReason: '{reason}',
      },
      carries: ['category'],
    },
    {
      name: 'unreadable',
      level: 'error',
      situation:
        "An answer asked for as an array of objects that has a text and cannot be read as one (`unreadable`): `{model}` is the model, `{textLength}` the length of its text in code points, in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it. `reason` is the failure's words.",
      message: 'Structured response could not be read',
      fields: {
        model: '{model}',
        textLength: '{textLength}',
        stopReason: '{stopReason}',
      },
      carries: ['reason'],
    },
    {
      name: 'limits-unlearned',
      level: 'debug',
      situation:
        "An engine whose limits could not be learned, and are not stated (WORKER-SERVICE.md M3, LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its model. `reason` is the failure's words.",
      message: 'Limits could not be learned — the engine is without them',
      fields: {
        engine: '{provider} {model}',
      },
      carries: ['reason'],
    },
    {
      name: 'limits-late',
      level: 'debug',
      situation:
        'An engine left out of a limits answer because its limits were not learned in time (LIBRARIAN.md § Limits): `{provider}` is its provider and `{model}` its model, and `{budgetMs}` is `inferenceLimitsTimeoutMs` of definitions/tables/client/timing.ml, in decimal digits.',
      message: 'Limits report: consult exceeded budget — engine left out',
      fields: {
        engine: '{provider} {model}',
        budgetMs: '{budgetMs}',
      },
      carries: [],
    },
    {
      name: 'limits-missed',
      level: 'warn',
      situation:
        "Requests a service never read, because it fell behind the stream that carries them, where it answers limits (LIBRARIAN.md § Limits): `{missed}` is how many, in decimal digits. Which they were is not known, so none is answered, and each asker's own wait ends its request.",
      message: 'Limits report fell behind the requests for limits',
      fields: {
        missed: '{missed}',
      },
      carries: [],
    },
    {
      name: 'limits-unsent',
      level: 'error',
      situation:
        "A limits answer the bus did not take, after which the service goes on answering: `{operation}` is the request's channel, `match:limits-requested` or `gather:limits-requested`. `error` is the failure's words.",
      message: 'Limits report could not be sent',
      fields: {
        operation: '{operation}',
      },
      carries: ['error'],
    },
    {
      name: 'pdf-repaired',
      level: 'warn',
      situation:
        "A PDF's source the compiler refused, handed back to the model (Y12): `{attempt}` is which repair it is, `1` or `2`. `error` is what the compiler said, or its first 500 code points.",
      message: 'Typst compile failed — feeding the error back for repair',
      fields: {
        attempt: '{attempt}',
      },
      carries: ['error'],
    },
    {
      name: 'citations-unmarked',
      level: 'warn',
      situation:
        "A PDF whose source compiles, and does not with each claim's end marked, so that it is uploaded without its citations (Y13): `{citations}` is how many there were, in decimal digits. `error` is what the compiler said, or its first 500 code points.",
      message:
        "PDF citations dropped — the source does not compile with each claim's end marked",
      fields: {
        citations: '{citations}',
      },
      carries: ['error'],
    },
    {
      name: 'citation-unlanded',
      level: 'warn',
      situation:
        "A citation of a PDF the compiler gives no point for (Y13): `{citedResourceId}` is the resource it cites. `exactPreview` is its claim, or the claim's first 80 code points.",
      message:
        'PDF citation dropped — the compiler gave no point on its page for where the claim ended',
      fields: {
        citedResourceId: '{citedResourceId}',
      },
      carries: ['exactPreview'],
    },
    {
      name: 'pdf-text-absent',
      level: 'warn',
      situation:
        "A PDF the job made whose text is not to be had, so that none of its citations is made (Y15): `{jobId}` is the job, `{resourceId}` the PDF's resource, and `{citations}` how many there were, in decimal digits. `reason` says why: the decline's, or `other-content`, or the failure's words where the text could not be made, added or read.",
      message:
        "PDF citations dropped — the generated artifact's text is not to be had",
      fields: {
        jobId: '{jobId}',
        resourceId: '{resourceId}',
        citations: '{citations}',
      },
      carries: ['reason'],
    },
    {
      name: 'reader-ended',
      level: 'warn',
      situation:
        "A process that reads a file for its text ended before its answer was whole, or was ended, and is started again (WORKER-SERVICE.md W6): `{program}` is its program's name, `{jobId}` the job, and `{resourceId}` the resource. `error` is how it ended.",
      message: 'The process reading a file ended: it is started again',
      fields: {
        program: '{program}',
        jobId: '{jobId}',
        resourceId: '{resourceId}',
      },
      carries: ['error'],
    },
    {
      name: 'citation-unfound',
      level: 'warn',
      situation:
        "A citation whose claim is not in the PDF's text where the compiler says it ended (Y16): `{jobId}` is the job, `{resourceId}` the PDF's resource, `{citedResourceId}` the resource it cites, and `{landedPage}` the page the compiler says, in decimal digits. `exactPreview` is the claim, or its first 80 code points.",
      message:
        'PDF citation dropped — the claim is not in the rendered text where the compiler says it ended',
      fields: {
        jobId: '{jobId}',
        resourceId: '{resourceId}',
        citedResourceId: '{citedResourceId}',
        landedPage: '{landedPage}',
      },
      carries: ['exactPreview'],
    },
    {
      name: 'claim-declined',
      level: 'warn',
      situation:
        "A claim, or a list of the workers, refused for any reason but `none-pending` (P3): `{domain}` is the knowledge base's domain. `code` is the refusal's code as the SDK says it, or null where the refusal was the worker's own, and `refusal` what it said.",
      message: 'Claim declined',
      fields: {
        domain: '{domain}',
      },
      carries: ['code', 'refusal'],
    },
    {
      name: 'cancel-requested',
      level: 'info',
      situation:
        'A stop asked for of the job an engine holds, as the engine hears of it (Q4): `{jobId}` is the job.',
      message:
        'Stop asked for of the active job — stopping at its next stopping place',
      fields: {
        jobId: '{jobId}',
      },
      carries: [],
    },
    {
      name: 'job-failed',
      level: 'error',
      situation:
        "What stopped a job's work, or the settling of it (F1): `{jobId}` is the job. `error` is the failure's words, and `failureClass` its class, or null where it has none.",
      message: 'Job failed',
      fields: {
        jobId: '{jobId}',
      },
      carries: ['error', 'failureClass'],
    },
    {
      name: 'failure-unsent',
      level: 'error',
      situation:
        'An end of a job that the dispatcher did not take, or that nobody answered while the client was open (F1): `{jobId}` is the job. `error` is why, in words.',
      message: 'The end of a job could not be reported',
      fields: {
        jobId: '{jobId}',
      },
      carries: ['error'],
    },
    {
      name: 'generation-out-of-time',
      level: 'warn',
      situation:
        "A generation ended because it was not answered in its time (F9): `{provider}` is the engine's provider, `{model}` its model, and `{boundMs}` `inferenceTimeoutMs` in definitions/tables/client/timing.ml, in decimal digits.",
      message: 'Aborting in-flight inference call at the timeout bound',
      fields: {
        provider: '{provider}',
        model: '{model}',
        label: '{provider}:{model}',
        boundMs: '{boundMs}',
      },
      carries: [],
    },
    {
      name: 'piece-halved',
      level: 'warn',
      situation:
        "A piece that is asked about again in halves (F6, F7): `{depth}` is how many halvings make a half, `1` for a half of a piece of the text, `{pieceChars}` the piece's length in code points, and `{size}` the size its halves are cut at, in tokens, each in decimal digits. `error` is why, in words.",
      message:
        'Chunk call failed at a size-shaped bound — subdividing and retrying smaller',
      fields: {
        depth: '{depth}',
        pieceChars: '{pieceChars}',
        nextChunkSizeTokens: '{size}',
      },
      carries: ['error'],
    },
    {
      name: 'piece-asked-again',
      level: 'warn',
      situation:
        'A piece that cannot be cut smaller, whose answer was cut off and which is asked about once more (F5): `{pieceChars}` is its length in code points, and `{pieceTokens}` its tokens (D3), each in decimal digits. `error` is why, in words.',
      message: 'Floor-size piece truncated — re-rolling once before giving up',
      fields: {
        pieceChars: '{pieceChars}',
        pieceTokens: '{pieceTokens}',
      },
      carries: ['error'],
    },
    {
      name: 'piece-kept',
      level: 'warn',
      situation:
        'A piece that cannot be cut smaller, whose extraction is taken to have missed mentions and is kept all the same (K5): `{pieceChars}` is its length in code points, `{pieceTokens}` its tokens (D3), and `{mentions}` how many mentions it found, each in decimal digits. `error` says what was found and what was counted.',
      message:
        'Floor-size piece still flagged as collapsed — accepting its under-reported salvage and continuing',
      fields: {
        pieceChars: '{pieceChars}',
        pieceTokens: '{pieceTokens}',
        salvaged: '{mentions}',
      },
      carries: ['error'],
    },
    {
      name: 'extraction-asked',
      level: 'debug',
      situation:
        "An entity type of a linking job, before its first piece is asked about (K4): `{entityType}` is the type, `{textLength}` the text's length in code points, `{size}` the size its pieces open at, `{ceiling}` the most that size may become (D7), and `{output}` the tokens an answer is given (D3, D21), each number in decimal digits.",
      message: 'Sending entity extraction request',
      fields: {
        entityTypes: '{entityType}',
        chars: '{textLength}',
        openingChunkSizeTokens: '{size}',
        ceilingChunkSizeTokens: '{ceiling}',
        outputBudget: '{output}',
      },
      carries: [],
    },
    {
      name: 'extraction-answered',
      level: 'debug',
      situation:
        "An extraction's answer, whatever is then made of it (K4): `{at}` is where its piece of the text starts, `{textLength}` the text's length, `{size}` the size the piece was cut at, in tokens, `{pieceChars}` the length of what was asked about, the piece or a half of it, and `{items}` how many elements the answer holds, each in decimal digits, and each length and place in code points.",
      message: 'Got entity extraction response',
      fields: {
        at: '{at}',
        totalChars: '{textLength}',
        chunkSizeTokens: '{size}',
        pieceChars: '{pieceChars}',
        items: '{items}',
      },
      carries: [],
    },
    {
      name: 'count-failed',
      level: 'warn',
      situation:
        'A count that failed, and so checked nothing (K6): `{pieceChars}` is the length of its piece in code points, in decimal digits. `error` is why, in words.',
      message:
        'Count-verifier call failed — yield check skipped for this chunk',
      fields: {
        pieceChars: '{pieceChars}',
      },
      carries: ['error'],
    },
    {
      name: 'count-unanswered',
      level: 'warn',
      situation:
        'A count whose answer answers no count, and so checked nothing (K6): `{pieceChars}` is the length of its piece in code points, and `{elements}` how many elements the answer holds, each in decimal digits, and `{stopReason}` why the model stopped, as `unreadable` says it.',
      message:
        'Count-verifier answer carried no count — yield check skipped for this chunk',
      fields: {
        pieceChars: '{pieceChars}',
        stopReason: '{stopReason}',
        elements: '{elements}',
      },
      carries: [],
    },
    {
      name: 'proposals-read',
      level: 'debug',
      situation:
        "A commenting or a tagging job's answer, read (D8): `{motivation}` is the job's motivation, `{proposals}` how many of the answer's elements are proposals, and `{elements}` how many it holds, each number in decimal digits.",
      message: 'Read the proposals of a reply',
      fields: {
        motivation: '{motivation}',
        proposals: '{proposals}',
        elements: '{elements}',
      },
      carries: [],
    },
    {
      name: 'mention-malformed',
      level: 'debug',
      situation:
        "An element of an extraction's answer that is no proposal (D8). `entity` is the element, as the model answered it.",
      message: 'Dropped malformed LLM entity',
      fields: {},
      carries: ['entity'],
    },
    {
      name: 'mention-of-another-type',
      level: 'warn',
      situation:
        'A mention of another entity type than the one asked for (K4): `{exact}` is its text as the model quoted it, and `{entityType}` the type the model gave it.',
      message: 'Mention dropped — not of an entity type that was asked for',
      fields: {
        text: '{exact}',
        entityType: '{entityType}',
      },
      carries: [],
    },
    {
      name: 'mention-unfound',
      level: 'error',
      situation:
        'A mention whose text is nowhere in the resource (D8): `{exact}` is its text as the model quoted it, and `{entityType}` its type.',
      message: 'Entity dropped — text not found in source',
      fields: {
        text: '{exact}',
        entityType: '{entityType}',
      },
      carries: [],
    },
    {
      name: 'proposal-unfound',
      level: 'warn',
      situation:
        "A proposal of a highlighting, a commenting or an assessing job whose text is nowhere in the resource (D8): `{motivation}` is the job's motivation, and `{exact}` the text as the model quoted it.",
      message: 'Proposal dropped — text not found in source',
      fields: {
        motivation: '{motivation}',
        text: '{exact}',
      },
      carries: [],
    },
    {
      name: 'tag-unfound',
      level: 'warn',
      situation:
        'A proposal of a tagging job whose text is nowhere in the resource (D8): `{category}` is the category asked for, and `{exact}` the text as the model quoted it.',
      message: 'Proposal dropped — text not found in source',
      fields: {
        motivation: 'tagging',
        category: '{category}',
        text: '{exact}',
      },
      carries: [],
    },
    {
      name: 'anchored-in-doubt',
      level: 'warn',
      situation:
        'A span whose place may not be the one the model meant (D8): `{label}` is what it is, as `xynolog.detection.anchors` counts it under `detection.label` (definitions/tables/service_telemetry/telemetry.ml), `{exact}` its text as the model quoted it, and `{anchorMethod}` how its place was found, `first-of-many` or `fuzzy-match` (definitions/tables/annotations/reconcile_cases.ml).',
      message: 'Annotation anchored via degraded method',
      fields: {
        label: '{label}',
        text: '{exact}',
        anchorMethod: '{anchorMethod}',
      },
      carries: [],
    },
    {
      name: 'task-unknown',
      level: 'warn',
      situation:
        'A yield job whose `task` is none of the `tasks` of definitions/tables/worker/generation_choices.ml, and is the instruction its prompt gives, as it is written (Y2): `{task}` is the task.',
      message: 'Unknown task — using it verbatim as the framing instruction',
      fields: {
        task: '{task}',
      },
      carries: [],
    },
    {
      name: 'structure-unknown',
      level: 'warn',
      situation:
        'A yield job whose `structure` is not empty and none of the `structures` of definitions/tables/worker/generation_choices.ml, and is what its prompt asks the document to be organized as, as it is written (Y2): `{structure}` is the structure.',
      message:
        'Unknown structure — passing it through as freeform organization guidance',
      fields: {
        structure: '{structure}',
      },
      carries: [],
    },
    {
      name: 'citation-unshown',
      level: 'warn',
      situation:
        'A citation of a resource the context did not show (Y4): `{resourceId}` is the id the model wrote.',
      message:
        'Citation token references an id absent from the provided context — dropped',
      fields: {
        resourceId: '{resourceId}',
      },
      carries: [],
    },
    {
      name: 'citation-annotation-unshown',
      level: 'warn',
      situation:
        "A citation of a resource the context showed, by an annotation it did not (Y4): `{resourceId}` is the resource, and `{annotationId}` the annotation's id as the model wrote it.",
      message:
        'Citation token references an annotation absent from the provided context — dropped',
      fields: {
        resourceId: '{resourceId}',
        annotationId: '{annotationId}',
      },
      carries: [],
    },
    {
      name: 'citation-unnamed',
      level: 'warn',
      situation:
        'A mark without a claim whose source the context named only by its id (Y4): `{resourceId}` is the source.',
      message:
        'Citation token names a source the context gave no name but its id — dropped',
      fields: {
        resourceId: '{resourceId}',
      },
      carries: [],
    },
    {
      name: 'citation-repeated',
      level: 'warn',
      situation:
        "A citation that comes to the annotation another of the document's citations made, as where a claim names one source twice (Y7): `{resourceId}` is the resource it cites.",
      message:
        'Citation token repeats a citation its claim already makes — dropped',
      fields: {
        resourceId: '{resourceId}',
      },
      carries: [],
    },
    {
      name: 'citation-passage-unread',
      level: 'warn',
      situation:
        "A citation of an annotation that was not to be read when the citations were made, so that its body names the cited resource alone (Y7): `{resourceId}` is the resource, and `{annotationId}` the annotation. `reason` is the failure's words.",
      message:
        'Citation names its resource and no passage — the annotation it cites was not to be read',
      fields: {
        resourceId: '{resourceId}',
        annotationId: '{annotationId}',
      },
      carries: ['reason'],
    },
    {
      name: 'extension-of-another-format',
      level: 'warn',
      situation:
        "A document whose `storageUri` does not end in its media type's `extension` (definitions/tables/media_types/registry.ml), in capital letters or small (Y5): `{jobId}` is the job, `{storageUri}` its `storageUri`, `{mediaType}` the document's media type, and `{extension}` that extension.",
      message:
        'Storage URI extension does not match the generated format — writing it as requested',
      fields: {
        jobId: '{jobId}',
        storageUri: '{storageUri}',
        format: '{mediaType}',
        expectedExtension: '{extension}',
      },
      carries: [],
    },
  ],
};

/** protocol/specs/src/bus/reply-bounds.json, as `BusReplyBounds` types it. */
export const BUS_REPLY_BOUNDS: tables['BusReplyBounds'] = {
  $comment:
    "How large each answer on the bus can be. A bus message is bounded by its question: an answer whose size follows a document or a collection is read over HTTP. Every list or map an operation's reply carries is bounded by its own schema (`maxItems`, `maxProperties`), or is named here: `by` a member of the request (an array, so the answer is no larger than what was asked, or an integer with a `maximum`), named by the members it is within and its own, joined by dots; as one the operation `never` states, saying why, where its reply's schema is another operation's too; or as one that `grows`, saying with what. A `grows` entry is an answer not yet bounded. Lists inside a resource's descriptor or an annotation are the record's, bounded by the write that made them, and are not walked. The compiler in compiler/ holds the registry to this table both ways: a list it names that is gone or bounded fails, and so does a reply's list it does not name.",
  replies: {
    'browse:resources-requested': {
      'response.resources': {
        grows:
          'with the knowledge base: a page whose `limit` states no maximum',
      },
    },
    'browse:conversations-requested': {
      'response.conversations': {
        by: 'limit',
      },
    },
    'browse:annotation-history-requested': {
      'response.events': {
        grows: "with the annotation's history",
      },
    },
    'browse:events-requested': {
      'response.events': {
        grows:
          "with the resource's history: the request's `limit` states no maximum",
      },
    },
    'browse:entity-types-requested': {
      'response.entityTypes': {
        grows: "with the knowledge base's entity types",
      },
    },
    'browse:tag-schemas-requested': {
      'response.tagSchemas': {
        grows: "with the knowledge base's tag schemas",
      },
    },
    'browse:engines-requested': {
      'response.engines': {
        grows: "with the knowledge base's engines",
      },
    },
    'browse:profiles-requested': {
      'response.profiles': {
        grows:
          'with whom the knowledge base knows by name, where the request states no `dids`',
      },
    },
    'browse:directory-requested': {
      'response.entries': {
        grows: 'with one directory of the working tree',
      },
    },
    'gather:requested': {
      'response.semanticContext.excludedEntityTypes': {
        never: 'since a gather around an annotation excludes no entity type',
      },
    },
    'gather:resource-requested': {
      'response.semanticContext.excludedEntityTypes': {
        by: 'options.excludeEntityTypes',
      },
    },
    'gather:referenced-by-requested': {
      'response.referencedBy': {
        by: 'limit',
      },
    },
    'gather:limits-requested': {
      'response.limits': {
        grows: 'with the engines the service holds a client for',
      },
    },
    'match:limits-requested': {
      'response.limits': {
        grows: 'with the engines the service holds a client for',
      },
    },
    'job:status-requested': {
      'response.metadata.completedUnits': {
        grows: 'with the units the job has finished',
      },
      'response.metadata.unitCursors': {
        grows: 'with the units the job has begun',
      },
      'response.params.schema.tags': {
        grows: "with the tag schema's tags",
      },
      'response.progress.completedItems': {
        grows: 'with the items the job has finished',
      },
      'response.result.byCategory': {
        grows: "with the tagging job's categories",
      },
    },
    'job:list-requested': {
      'response.jobs': {
        by: 'limit',
      },
    },
    'job:create': {
      'response.metadata.completedUnits': {
        grows: 'with the units the job has finished',
      },
      'response.metadata.unitCursors': {
        grows: 'with the units the job has begun',
      },
      'response.params.schema.tags': {
        grows: "with the tag schema's tags",
      },
      'response.progress.completedItems': {
        grows: 'with the items the job has finished',
      },
      'response.result.byCategory': {
        grows: "with the tagging job's categories",
      },
    },
    'job:ask': {
      'response.metadata.completedUnits': {
        grows: 'with the units the job has finished',
      },
      'response.metadata.unitCursors': {
        grows: 'with the units the job has begun',
      },
      'response.params.schema.tags': {
        grows: "with the tag schema's tags",
      },
      'response.progress.completedItems': {
        grows: 'with the items the job has finished',
      },
      'response.result.byCategory': {
        grows: "with the tagging job's categories",
      },
    },
    'job:claim': {
      'response.job.metadata.completedUnits': {
        grows: 'with the units the job has finished',
      },
      'response.job.metadata.unitCursors': {
        grows: 'with the units the job has begun',
      },
      'response.job.params.schema.tags': {
        grows: "with the tag schema's tags",
      },
      'response.job.progress.completedItems': {
        grows: 'with the items the job has finished',
      },
      'response.context.semanticContext.excludedEntityTypes': {
        never:
          "since a job's context is gathered around an annotation, which excludes no entity type",
      },
    },
    'job:take': {
      'response.job.metadata.completedUnits': {
        grows: 'with the units the job has finished',
      },
      'response.job.metadata.unitCursors': {
        grows: 'with the units the job has begun',
      },
      'response.job.params.schema.tags': {
        grows: "with the tag schema's tags",
      },
      'response.job.progress.completedItems': {
        grows: 'with the items the job has finished',
      },
      'response.job.result.byCategory': {
        grows: "with the tagging job's categories",
      },
      'response.context.semanticContext.excludedEntityTypes': {
        never:
          "since a job's context is gathered around an annotation, which excludes no entity type",
      },
    },
    'job:settle': {
      'response.job.metadata.completedUnits': {
        grows: 'with the units the job has finished',
      },
      'response.job.metadata.unitCursors': {
        grows: 'with the units the job has begun',
      },
      'response.job.params.schema.tags': {
        grows: "with the tag schema's tags",
      },
      'response.job.progress.completedItems': {
        grows: 'with the items the job has finished',
      },
      'response.job.result.byCategory': {
        grows: "with the tagging job's categories",
      },
    },
    'job:cancel-requested': {
      'response.job.metadata.completedUnits': {
        grows: 'with the units the job has finished',
      },
      'response.job.metadata.unitCursors': {
        grows: 'with the units the job has begun',
      },
      'response.job.params.schema.tags': {
        grows: "with the tag schema's tags",
      },
      'response.job.progress.completedItems': {
        grows: 'with the items the job has finished',
      },
      'response.job.result.byCategory': {
        grows: "with the tagging job's categories",
      },
    },
    'job:register-workers': {
      'response.held': {
        grows: "with the account's workers",
      },
    },
    'job:workers-requested': {
      'response.accounts': {
        grows: 'with the accounts that take jobs',
      },
    },
    'mark:commit': {
      'response.annotationIds': {
        by: 'annotations',
      },
    },
    'match:search-requested': {
      response: {
        by: 'limit',
      },
    },
    'match:resources-requested': {
      'response.resources': {
        by: 'limit',
      },
    },
  },
};

/** Every table, by its file under protocol/specs/src. */
export const SERVICE_TABLES = {
  'archivist/default-entity-types.json': ARCHIVIST_DEFAULT_ENTITY_TYPES,
  'archivist/derived.json': ARCHIVIST_DERIVED,
  'archivist/layout.json': ARCHIVIST_LAYOUT,
  'archivist/messages.json': ARCHIVIST_MESSAGES,
  'dispatcher/messages.json': DISPATCHER_MESSAGES,
  'embedding/requests.json': EMBEDDING_REQUESTS,
  'gateway/media-token.json': GATEWAY_MEDIA_TOKEN,
  'gateway/messages.json': GATEWAY_MESSAGES,
  'gateway/response-headers.json': GATEWAY_RESPONSE_HEADERS,
  'graph/schema.json': GRAPH_SCHEMA,
  'inference/provider-keys.json': INFERENCE_PROVIDER_KEYS,
  'jobs/budgets.json': JOBS_BUDGETS,
  'jobs/storage.json': JOBS_STORAGE,
  'librarian/answer-formats.json': LIBRARIAN_ANSWER_FORMATS,
  'librarian/followed.json': LIBRARIAN_FOLLOWED,
  'librarian/messages.json': LIBRARIAN_MESSAGES,
  'librarian/places.json': LIBRARIAN_PLACES,
  'service-environment/boot-refusals.json': SERVICE_ENVIRONMENT_BOOT_REFUSALS,
  'service-environment/variables.json': SERVICE_ENVIRONMENT_VARIABLES,
  'service-telemetry/log-lines.json': SERVICE_TELEMETRY_LOG_LINES,
  'service-telemetry/messages.json': SERVICE_TELEMETRY_MESSAGES,
  'service-telemetry/telemetry.json': SERVICE_TELEMETRY_TELEMETRY,
  'smelter/applied.json': SMELTER_APPLIED,
  'smelter/messages.json': SMELTER_MESSAGES,
  'steward/followed.json': STEWARD_FOLLOWED,
  'steward/rules.json': STEWARD_RULES,
  'steward/words.json': STEWARD_WORDS,
  'weaver/folded.json': WEAVER_FOLDED,
  'weaver/messages.json': WEAVER_MESSAGES,
  'worker/answer-formats.json': WORKER_ANSWER_FORMATS,
  'worker/generation-choices.json': WORKER_GENERATION_CHOICES,
  'worker/messages.json': WORKER_MESSAGES,
  'bus/reply-bounds.json': BUS_REPLY_BOUNDS,
} as const;
