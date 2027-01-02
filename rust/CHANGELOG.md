# Changelog

The changes to the Xynolog SDK for Rust, release by release. A release's
version is the SDK's, the same in all nine languages. The latest section is
the coming release's, and gathers its changes as they land.

## 0.8.6

### Changed

- **Breaking:** a file of a resource always has its checksum (protocol#350). Of
  a `types::Representation`, its `checksum` is a `String`, where it was an
  `Option`, and `Representation::new` takes it.
- **Breaking:** `service_tables::archivist_layout` states every kind of file
  there is in a knowledge base's folder, as `files`: where it is, how it is
  written, the schema it keeps to, and who writes it (protocol#343). Its
  project file and the files that had a table of their own, `chosen_files`, are
  among them. A log's place is its `directory`, where it was its `path`, and
  `stack_directory` is where the stack's documents are. What the Archivist
  makes again from the record is a table of its own,
  `service_tables::archivist_derived`.
- **Breaking:** of the functions of `service_texts`,
  `archivist_layout_files_inference_path` takes the place of
  `archivist_layout_stack_inference`,
  `archivist_layout_streams_resource_directory` that of
  `archivist_layout_streams_resource_path`, and so of a principal's and a
  conversation's, `archivist_layout_files_anchored_text_path` that of
  `archivist_layout_chosen_files_anchored_text_path`, and so of a message's and
  a given text's, `archivist_derived_files_view_path` that of
  `archivist_layout_view_path`, and `archivist_derived_files_storage_uri_path`
  that of `archivist_layout_storage_uri_index_path`.
  `archivist_layout_files_resource_events_path` and three more give the place
  of a file of events.
- **Breaking:** what a word of the Steward's rules means is stated with the
  rules (protocol#351). `service_tables::steward_rules` has `definitions`: each
  word that is defined, and each way for it to be so.
  `service_tables::steward_words` has `facts`, the words that need code of
  their own, where it had `predicates`. A part of a rule is a
  `types::StewardRulePart`, whose word is any there is.
- **Breaking:** a `FrameHub` gives each frame to the client's own buses, to its
  channel's readers and to the request that awaits it: `FrameHub::new` takes
  the `ReplyRouter`, `FrameHub::bridge_into` takes a bus, and
  `ReplyRouter::route` and `FrameHub`'s `Default` are gone. A transport of a
  program's own gives what it receives to its hub alone.
- The launcher's control API is described as it is now (protocol#356), and no
  type changed. Of an `ErrorData`, `may_still_run` is there for every
  `control.cancelled`, not for a cancelled `stack.start` alone, and tells
  whether the operation had begun. A request of an exclusive `ControlMethod`
  waits for its turn, and holds the other exclusive requests off while it has
  it. One that has given its turn up goes on beside the next.

### Fixed

- A client's own bus is given a reply before the request that awaits it has it,
  by `HttpTransport` and by `FaultyTransport`. What a program published as soon
  as its request was answered could be heard before the reply.

## 0.8.5

### Added

- `types::ResourceOrigin`: the address a resource came from (`address`, an
  absolute URI) and how that address was learned (`learned`, the new
  `types::OriginLearned`: `Given`, `Read` or `Stated`). An upload states one
  as `PutBinaryRequest`'s `originated_from`, and its form carries it as JSON
  text in the field `originatedFrom`. One that states none sends no such field
  (Protocol c307272, protocol#267).
- The sdk conformance driver's `put` takes `originatedFrom`, an object, for
  Protocol's `sdk/wire/content-upload`.
- A job is for anyone, and has a holder (protocol#328). Whoever asks may name
  the one who is to do it, somebody takes it, and only they can end it.
  `job.create(job, asked_of)` asks for a job, a `types::JobDescription`, and
  answers with the job, which its caller need not follow. `job.take(job,
  instrument)` takes one that waits, and `job.complete(job, result, instrument)`
  and `job.release(job, reached, instrument)` end the attempt of whoever holds
  it. Each is answered with whether it was `accepted` and the `job` as it
  stands, so somebody who comes too late is told who has it, and nothing fails.
- `job.workers()`: the accounts whose programs take jobs, and what each of their
  workers accepts. `browse.profiles(dids)`: everybody a knowledge base knows by
  name, or those of some DIDs, for whoever is to ask somebody by name.
- `mark.delegate`, `yield_.delegate` and `yield_.delegate_anchored_text` take
  `asked_of`, whom the job is asked of, `None` for anybody.
- `claims::Worker`: one of the things a program runs that take jobs, with the
  id it was made with, what it `accepts`, and its `engine` and `limits` where it
  has them. A program makes each once, when it starts, and gives it to
  `job.claim` of whatever client it has. So the job in hand, and an end that was
  not answered, outlive a client that is replaced. A client tells the queue which
  workers it runs before any of them claims, and again when that changes, and
  ends what a killed run of the program left.
- A held job is given back with `release`, with the units it reached: it waits
  for somebody again, and no try is spent.
- What was made for a job, by the record and by nobody's word: the `made` of a
  `types::Job` that ended, a `types::JobMade`, which counts the annotations or
  names the resource or the text.
- `job_description`: what a job asks for, read from the job.
- A resource's scope carries the recorded cancellation of a job,
  `channels::JobCancelled`, whose event is a `types::JobCancelledPayload`
  (protocol#273), and that a job was given back, `channels::JobReleased`, whose
  event is a `types::JobReleasedPayload` (protocol#328).
- `state::JobsStateUnit`: every job of a knowledge base, or of one of its
  resources, as one `types::JobsState` a program reads and watches: this
  client's own and everyone else's, the open ones and each that ended in the
  last day (protocol#290). It lists them each time the stream opens and takes
  each change as the dispatcher announces it.
- `job.list(page)`: one page of the jobs a knowledge base's queue has, or of
  one resource's, oldest first, the ended among them (protocol#274 and
  protocol#290). Its `types::JobListRequest` states a `limit`, 1 to 200, and
  the place the page begins `after`: the `next` of the page before. A page with
  no `next` is the last.
- `job.announce()`: every `job:announce`, a `types::JobAnnouncement`: a job as
  the queue has it after a change, or the id of one the queue has let go of
  (protocol#290).
- A job's `metadata` has a `revision`, which each change of the job raises, and
  the `params` of a job of one annotation name it, as `annotation_id`
  (protocol#290).
- Who asked for a stop, and when: `cancel_requested` of a `types::JobRunning`
  and of a job that ended after it was asked for, a `types::JobStopRequested`
  (protocol#273, protocol#276 and protocol#328).
- `types::SpecificResource` has a `selector`: the passage of its source it
  names, as a generation's citation states it (protocol#271).
- `service_tables::worker_generation_choices`: the tasks and the structures a
  generation can be asked for, each with the label a client offers it by
  (protocol#272).
- A resource can hold several files, and a representation's `rel` says what each
  is for (protocol#277). `PutBinaryRequest` has `representations`, a new
  resource's further files, each a `types::PutRepresentationRequest`: its
  source, `format`, `rel` (a `types::AddedRepresentationRole`), `storage_uri`
  and `language`. They are sent in the upload's one request, and its size and
  its progress are of all its files together, with a total only when the source
  of each states its length.
- `yield_.representation(resource_id, data)`, and
  `ContentTransport::put_representation`: one more file of a resource that is
  there. It is an upload as `yield_.resource` is, and awaited it gives a
  `types::AddRepresentationResponse`, the representation as the resource holds
  it.
- `browse.resource_representation`, `browse.resource_representation_stream`, and
  `get_binary` and `get_binary_stream` of a `ContentTransport` take a
  `checksum`, and read the representation of the resource that has it. `None`
  reads the display. A gateway from before protocol#277 answers a read by
  checksum with the display's bytes.
- `gateway_http::representation_target`: the path and query a read of a
  resource's bytes asks for, with a checksum or without.
- The media type `application/vnd.apple.drawing`, which a knowledge base
  stores, in `media_types`.
- `testing::InMemoryContent` keeps a resource's further files, reads each by
  its checksum, and records a `ContentCall::PutRepresentation`.
- The sdk conformance driver's `put` and its uploads take `representations`, a
  resource's further files, for Protocol's
  `sdk/wire/content-upload-representations`.
- `types::ServiceStatus` has a `container`, a `types::ServiceContainer`: the
  container a service runs in, by its name, the image it was started from, the
  most memory it may use and when it was started (protocol#281).
- `service_texts` gains a function for each answer the Archivist gives a file
  added to a resource, such as
  `archivist_messages_http_representation_place_taken`, and for its refusal of
  new content sent to another place than the display's (protocol#277).
- `types::Instrument` (protocol#279): one thing an act was done with, such as a
  model, a text extractor, an application or a pen. It has a `name`, and may
  have a `provider`, a `version` and `settings`: numbers, texts, and true or
  false, each a `types::InstrumentSettingsValue`, under names of the writer's
  choosing. It is the caller's own word, which the knowledge base records beside
  who acted, and never checks. A `types::Annotation`, a
  `types::ResourceDescriptor` and a `types::Representation` have the
  `instrument` of the act that made them, and a `types::StoredEventResponse`
  its own.
- The calls that record something take an `instrument`, last, `None` for none:
  `frame.add_entity_type`, `frame.add_entity_types`, `frame.add_tag_schema`,
  `mark.annotation`, `mark.delete`, `mark.archive`, `mark.unarchive`,
  `mark.update_entity_types` and `bind.body`, and a held job's
  `commit`, `complete`, `fail` and `release`. An upload states one as
  `PutBinaryRequest`'s `instrument`, each further file its own as
  `PutRepresentationRequest`'s, and a clone as `CreateFromTokenOptions`'. Each
  call says its own, and none is kept for the next. A failure the SDK says of
  itself carries none.
- The sdk conformance driver's `put` and its uploads take an `instrument`, and
  so does each of their `representations`. The worker conformance driver's
  `commit`, `complete`, `fail` and `release` take one.
- `types::PrincipalDid` (protocol#296): the DID of a person or of an agent, a
  kind of id of its own, which parses from its text.
- `types::ArchivistStreamName` (protocol#296): what a log of a knowledge base's
  record is called: `resources/` and a resource's id, `vocabulary`, or
  `principals/` and the DID of a person or an agent. The Archivist's routes
  gain those that read the last two, `GET /events/vocabulary` and
  `GET /events/principals/{principalDid}`.
- `service_texts` gains a function for the Archivist's refusal to start over an
  event file that is in no log, `archivist_messages_boot_misplaced_events`, and
  those for what its two new routes refuse (protocol#296).
- The sdk conformance driver adds to a vocabulary through a running gateway, as
  `addEntityType`, `addEntityTypes` and `addTagSchema`, for Protocol's
  `sdk/live/vocabulary-added`.
- The sdk conformance driver takes `put-representation`, a file added to a
  resource, and its `get` and `get-stream` a `checksum`, for Protocol's
  `sdk/wire/content-add-representation`, `sdk/wire/representation-answer-lost`
  and `sdk/wire/representation-refused` (protocol#301).
  `ConformanceStepBackendBackend` gains `Added`.
- `service_texts` gains a function for the path of a directory that the
  Archivist's storage cannot flush, which the Archivist logs when it starts,
  `archivist_messages_logged_directory_not_flushed_fields_directory`
  (protocol#300).
- Conversations are kept in the knowledge base (protocol#303). A conversation
  is turns, each naming the one it comes after, and each turn's message is a
  resource. `yield_.message` uploads one as a turn, `yield_.turn` makes a
  resource the knowledge base has a turn, and `mark.name_conversation` names
  the conversation. Their ids are kinds of their own, `types::ConversationId`,
  `types::TurnId`, `types::RunId` and `types::CallId`, and the caller makes
  them.
- `client.conversation`, whose methods are `prelude::ConversationNamespace`'s:
  what is recorded of a model run over a conversation (protocol#303).
  `start_run` says what the model is given and shown, `call_tools` each tool it
  calls, with its arguments, a `types::ToolArguments` of any JSON,
  `return_tool` what came of one, and `end_run` that the run ended with no
  answer. `yield_.given_text` keeps a text a model is given, its instructions
  or the definitions of its tools: the same text is one resource.
- `browse.conversations`, `browse.conversation` and `browse.conversation_run`:
  live queries of the conversations a knowledge base has, of one, as a
  `types::Conversation`, and of one run over it, as a
  `types::ConversationRunDetail` (protocol#303). They are asked again when a
  turn is added, a conversation is named, and a run starts or ends.
- `types::ResourceDescriptor` and `types::ResourceCreatedPayload` have
  `made_as`, which says that a resource was made as a `message`, as
  `instructions` or as `tool-definitions`, and `browse.resources` takes
  `made_for_conversation`, which admits those alone, or none of them
  (protocol#303).
- `gateway_http::Route` says whether an operation takes an `Idempotency-Key`, as
  `keyed`, and gives the path of a conversation, a turn or a run.
  `gateway_http::given_text_format` is the media type of each text a model is
  given.
- `testing::InMemoryContent` keeps a message and a given text as resources, and
  gives a conversation and a run as `seed_conversation` and
  `seed_conversation_run` stored them.
- The sdk conformance drivers take `put-message`, `put-given-text`,
  `conversation` and `conversation-run`, and observe the three queries.
- `channels::CHANNEL_FACTS`: every channel, by its name and in the order of the
  bus registry's event map, with its `channels::ChannelFacts`. A channel's
  facts are what its payload is (`shape`, a `ChannelShape`), the schema a
  payload emitted on it is validated against (`validate`), its `kind`,
  `audience` and `effect`, whether it never crosses the wire (`in_process`),
  who may emit it (`may_emit`), whether its emitter may say what they did it
  with (`instrument`), how it is delivered (`delivery`), and the stamps its
  payload's schema declares (`stamps`). An event of the record's `shape` gives
  its `RecordStream`: what the stream it is in is of (`kind`, a
  `RecordStreamKind`), and the member of the event that says which one
  (`named_by`). `ChannelKind`, `ChannelAudience` and `ChannelEffect` are the
  words the others take.
- `channels::facts` gives the facts of the channel a name is of, or none.
- Where the bus registry says something of a channel itself, its type in
  `channels` says it too: `MarkCommit`, `WeaveApplied` and `BusResumeGap`.
- `gateway_http::representation_target_with_media_token`: the path and query of
  an address that opens one file of a resource, and
  `gateway_http::QUERY_MEDIA_TOKEN`, the query parameter its token goes in
  (protocol#314).
- `types::GatewayMediaTokenClaims` has the `checksum` of the file a media token
  opens, a `types::GatewayMediaTokenClaimsChecksum`, and `service_texts` gains a
  function for it, `gateway_media_token_claims_checksum` (protocol#314).
- `yield_.anchored_text(resource_id, data)`, and
  `ContentTransport::put_anchored_text`: the text of a file whose bytes are not
  its text, such as a PDF, with the place of each word, added as one of its
  resource's files (protocol#307). A
  `types::PutAnchoredTextRequest` says which bytes it was read from, as
  `content_checksum`, and, where those have a text already, which one it
  `replaces`. A `types::Representation` has a `content_checksum`, which says of
  an anchored text what it was read from.
- `yield_.delegate_anchored_text(resource_id, params, asked_of)`: asks a worker to read a
  file for its text, and follows the job (protocol#308). Its result, a
  `types::AnchoredTextJobDone`, says what became of the text.
- `anchored_text::anchored_text_checksum`: which of a resource's files is the
  text of what it now shows, or why there is none, for a program that has to know
  without reading it.
- `anchored_text::unpack_anchored_text`: the text and the place of each word
  that such a file holds, or the decline that says why there is none.
- `anchored_text::text_under`: the text under a rectangle on a page, for the
  quote of an annotation drawn there. It refuses a text with an item outside it,
  as `annotations::annotation_of_span` does.
- `annotations::pdf_fragment` and `annotations::pdf_rectangle`: the
  `types::FragmentSelector` that holds a rectangle on a page of a PDF, and the
  rectangle one holds, or `None` (protocol#329). A rectangle that no reader would
  find is an `errors::InvalidRectangle`.
- `testing::InMemoryContent` takes an anchored text, records a
  `ContentCall::PutAnchoredText`, and refuses one as a knowledge base does. Its
  `representations` gives what a resource holds, for a test to answer the
  resource's description with.
- `job:ask`, by which a service has the queue hold a job that a rule asks for,
  and `types::JobRule`, the rule: a job's `metadata` and the events of its attempts
  name it where nobody asked for the job (protocol#311). `service_tables` gains
  what the service that asks goes by: `steward_followed`, `steward_rules` and
  `steward_words`.
- `service_texts` gains a function for each refusal of an anchored text, such as
  `archivist_messages_http_representation_text_replaced`, and for what a worker
  says of a file it reads.
- `timing::READER_TIMEOUT`, how long what reads a file for a worker may take
  over one page, and `timing::MAX_GENERATED_BYTES_COUNT`, how large a file a
  worker makes may be (protocol#308).
- The sdk conformance drivers take `put-anchored-text` and `anchoredText`, for
  Protocol's `sdk/wire/content-add-anchored-text` and
  `sdk/live/anchored-text-read`.
- The launcher's control API has eight more methods, for the workers of a
  machine (protocol#295). `control::WorkersList`, `control::WorkersAdd`,
  `control::WorkersRemove`, `control::WorkersGive` and
  `control::WorkersWithdraw` are for the workers this machine runs: each is a
  `types::MachineWorker`, which can be added, removed, and switched on or off
  for one knowledge base. `control::IdentityWorkersList`,
  `control::IdentityWorkersGrant` and `control::IdentityWorkersRevoke` are for
  the workers that other people run and one knowledge base lets in, each an
  `types::IdentityWorker`.
- `types::StackStartParams`, `types::StackStopParams` and
  `types::LogsFollowParams` take a `worker`, the name of the one worker that is
  meant. `types::ServiceStatus` and `types::LogRecord` have it too, for a
  worker's row and a worker's line (protocol#295).
- `types::WorkerPool` states the `workers` a machine provides beside those of
  its knowledge bases, each with the engine of each kind of job, as
  `types::JobEngines` has them (protocol#295).
- The control API's codes `control.unknown-worker` and
  `control.worker-name-taken` (protocol#295).
- `types::RepresentationNotAcceptable` and its
  `RepresentationNotAcceptableCode`: a 406's body, which says why a resource has
  nothing of the media type asked for (protocol#339), with the words of its two
  reasons in `service_texts`, `archivist_messages_http_content_text_not_yet` and
  `archivist_messages_http_content_no_such_type`. `gateway_http` names the
  headers `RESPONSE_HEADER_CONTENT_LOCATION` and `RESPONSE_HEADER_VARY`, and a
  description read with a media token,
  `GET_RESOURCE_REPRESENTATION_WITH_MEDIA_TOKEN_AS_LD_JSON`.

### Changed

- **Breaking:** a knowledge base's folder is called `.xyno`.
  `service_tables::archivist_layout` names it, as `folder`, and says where its
  project file and its stack's documents are, as `project_file` and `stack`.
  `service_texts::archivist_layout_stack_inference` gives the place of an
  Inference document by its name.
- **Breaking:** a knowledge base keeps a resource's events and the texts read
  from its files in one folder, the resource's own.
  `service_texts::archivist_layout_streams_resource_path` and
  `service_texts::archivist_layout_chosen_files_anchored_text_path` give the
  paths.
- **Breaking:** `browse.resource_anchored_text` reads the text from the
  resource's files, and never waits (protocol#307). It is one request, for the
  resource with `Accept: application/vnd.xynolog.anchored-text+json`, and the
  knowledge base chooses the text that was read from the display's present bytes
  (protocol#339). An answer is never `unknown`: a resource nobody has is a
  request that fails.
- `browse.resource_graph` asks for the resource with `Accept:
  application/ld+json` (protocol#339). What it gives is the same.
- **Breaking:** a `yield` job yields a resource or an anchored text
  (protocol#308). A `claims::HeldYieldJob`'s `description` is a
  `types::YieldJobParams`, the `params` of a `types::YieldJobDescription` are
  too, and a `types::JobResult` may be an `AnchoredTextJobDone`, so a match on
  one states it. A `types::GenerationJobParams` states `yields`, which `new`
  gives it, and one read from JSON without it is refused.
- **Breaking:** a `types::YieldJobFilter` has `params`, which say what the jobs
  it admits yield and, of a text, from which media type (protocol#308).
- **Breaking:** the `engine` of a `types::WorkerEngineHealth` is an `Option`,
  and `Claims::health` takes none, for the `Worker` states it: a worker's engine
  that reads files for their text has no model. A `types::WorkerEngineConfig` is one of the two
  (protocol#308).
- **Breaking:** a media type's text is `media_types::TextSource::Derived` where
  it was `PdfTextLayer` (protocol#307), and the anchored text's own type,
  `application/vnd.xynolog.anchored-text+json`, is a
  `types::SupportedMediaType`.
- **Breaking:** a struct literal of each of these states its new members:
  a `types::Representation` its `content_checksum` and its `generator`, a
  `types::JobDeclined` its `content_checksum`, a
  `types::RepresentationAddedPayload` its `job_id`, and a `types::JobMetadata`
  its `rule`. An event of a job has what a `yield` job yields and the rule that
  asked for the job, where they apply (protocol#307, protocol#308 and
  protocol#311).
- **Breaking:** `types::ExtractionMethod` has `Transcribed`, a text somebody
  wrote out, and no longer `TextPassthrough` (protocol#307).

- **Breaking:** `xynolog::protocol_data` is gone from the crate: only tests read
  Protocol's printed tree. The tests of Xynolog's own repositories read it
  through `xynolog-protocol-data`, a crate that is only in the SDK's artifact
  bundle and that crates.io does not hold. The types of the tables the SDK
  carries stay.
- **Breaking:** Protocol c307272 (protocol#267): the `originated_from` of a
  `types::ResourceDescriptor` and of a `types::ScoredResource` is a
  `ResourceOrigin`, where it was a `String` that no released service wrote. A
  reader built on an SDK of 0.8.4 or earlier refuses a reply that holds one.
  `PutBinaryRequest`, `ResourceUpload`, `YieldCreateCommand` and
  `ResourceCreatedPayload` gain an `originated_from`, so a struct literal of
  any of them states it.
- **Breaking:** a job's status is the job as the queue holds it (protocol#268):
  `job.status` gives a `types::Job`, where it gave a
  `types::JobStatusResponse`, which is gone, as `JobStatusResponseStatus` is. A
  match on it gives the state the job is in, such as a `JobComplete`. Its id,
  type, requester and creation time are in its `metadata`, and its `params` are
  there too. A dispatcher that answers the old shape is refused: a follower that
  asks one for a job's status ends with `error`.
- **Breaking:** a `types::YieldJobDone` states its `citations`, those made, and
  its `citations_dropped`, those the model wrote that were not (protocol#271).
  A worker that completes a `yield` job states both, and a completion without
  them is refused.
- **Breaking:** a struct literal of a `types::JobCancelled`, a
  `types::JobRunning` or a `types::SpecificResource` states its new member, and
  one of a `types::JobCancelRequest` the `_user_id` the gateway stamps.
  `JobCancelRequest::new` makes one without it.
- **Breaking:** `prelude::JobNamespace` has `announce`, `create`, `list`,
  `release`, `take` and `workers`, and a `complete` that ends a job, and
  `prelude::BrowseNamespace` has `profiles`, so what implements one states
  those too. `types::ChannelName`,
  `ScopedChannelName`, `UnscopedChannelName` and `OperationName` name the new
  channels, so a match that lists every one of them states those too.
- **Breaking:** the `rel` of a `types::Representation` says only what it is for
  (protocol#277): `types::RepresentationRel` is `Display`, `Source`,
  `Thumbnail`, `Preview`, `Optimized`, `AnchoredText` or `Other`, and `Original`
  and `Derived` are gone. `resources::primary_representation` gives the display,
  wherever it is among a resource's representations, and `None` for a resource
  with none: no other stands in for it, where it gave the first.
  `primary_media_type` reads the same one. An SDK at this version refuses a
  resource whose representation a service still calls `original`, and an SDK of
  0.8.4 or earlier refuses every resource whose display says `display`: services
  and clients move together.
- **Breaking:** the `memory` of a stack document's `types::ResourcesLimits` is a
  `types::MemoryLimit`, where it was a `String`, and a struct literal of a
  `types::ServiceStatus` states its `container` (protocol#281).
- **Breaking:** `transport::ContentTransport` has `put_representation`, and its
  `get_binary` and `get_binary_stream` take a `checksum`, so what implements it
  states each. `prelude::YieldNamespace` has `representation`, and
  `prelude::BrowseNamespace`'s `resource_representation` and
  `resource_representation_stream` take a `checksum`. A caller that reads the
  display passes `None`.
- **Breaking:** `transport::Upload` is `Upload<T>`, of what it gives when
  awaited: `yield_.resource` and `put_binary` give an
  `Upload<CreateResourceResponse>`. What `Upload::new` is given to perform the
  upload answers with the id of the resource it is of, which `finished`
  reports, and that `T`.
- **Breaking:** a struct literal of a `types::PutBinaryRequest` states
  `representations`, and one of a `types::ResourceUpload` its `representation`
  and `representation_fields`. `new` makes each without them. A match that
  lists every `types::SupportedMediaType` states `ApplicationVndAppleDrawing`.
- **Breaking:** `gateway_http::UploadField` is `ResourceUploadField`, beside the
  new `RepresentationUploadField`: the members of each upload's form.
- **Breaking:** a `testing::ContentCall::PutBinary` has the bytes of its
  `representations`, and `GetBinary` and `GetBinaryStream` are of a
  `resource_id` and the `checksum` the read was given.
- `browse.resource`, `browse.resources` and `match_.resources` ask again when a
  representation is added to a resource or removed from it. A match that lists
  every `refresh::RefreshTrigger` states the two.
- **Breaking:** a `prelude::Delegation` gives the job itself (protocol#328): a
  `types::Job` each time the queue has changed it, as it was asked for first,
  and awaited, the `types::JobComplete`. It gave a `types::JobEvent` for each
  frame a worker sent. A job that waits again after a failure is given as that,
  with its `last_attempt`, and a job that failed or was cancelled is given
  before the follower fails with it. A follower gives up on no job by itself:
  whoever has it may be a person. So `yield_.delegate` takes no stall deadline.
- **Breaking:** `job.claim(&worker, options)` takes a `claims::Worker`, and
  `types::ClaimOptions` holds waits alone, so it is `None` or
  `ClaimOptions::default()` with some stated. It took what the worker accepts
  (protocol#328).
- **Breaking:** a held job has no `start`: claiming it is what starts it. Its
  `complete` and `fail` return a `types::JobReply` once the queue has answered,
  and say the end again until it does, where they returned once it was sent. A
  held job has no `cancel`: asked to stop, it says `release`. Its `annotation_id`
  is gone, and `cancelled()` turns true as well when the queue no longer has the
  job held in this attempt (protocol#328).
- **Breaking:** a worker that stops gives its job back, so the job waits for
  somebody again and has spent no try. It failed it (protocol#328).
- **Breaking:** `job.status` answers with the `types::Job`, and `job.cancel`,
  which takes an `instrument`, with a `types::JobReply` (protocol#328).
- **Breaking:** a `types::MarkJobDone` states what was `found` and not what was
  `persisted`, and a `types::YieldJobDone` names no resource: the job's `made`
  says what the record has (protocol#328).
- **Breaking:** the event of the end of a job says who held it and in which
  attempt, and `instrument` is what the holder says of the end alone. The
  command that creates an annotation or uploads a file for a job names the
  `attempt` beside the `job_id` (protocol#328).
- **Breaking:** `mark.annotation` takes a `types::MarkAnnotationRequest`, which
  has what a `types::CreateAnnotationRequest` has, and the `job_id` and the
  `attempt` of the job the annotation is for, where it is for one
  (protocol#332).
- **Breaking:** a `state::MarkStateUnit` and a `state::YieldStateUnit` hold the
  `job` as it stands, which `dismiss_job` lets go of, in place of its id, its
  progress and its outcome, and `request_delegate` and `generate` take
  `asked_of` (protocol#328).
- **Breaking:** `errors::BusRequestErrorCode` has `NotRegistered`, of a claim by
  a worker the queue was not told of, and no `Unauthorized`: no account is
  refused a claim for what it is (protocol#328).
- The conformance drivers run what Protocol's suites ask of a worker, of whoever
  holds a job and of whoever follows one (protocol#328).
- **Breaking:** a `types::EngineEntry` and a `types::EngineWithLimits` have no
  `jobs`: `job.workers()` says what each worker accepts (protocol#328).
- **Breaking:** a held job that commits is not stalled: a commit is activity, as
  a progress report and a checkpoint are (protocol#328).
- **Breaking:** a held job sends a batch again when the record's answer is lost
  (protocol#302), for up to twice `mark_commit_timeout_ms`, where it asked the
  record whether the batch's last annotation was there. The record's refusal
  fails the commit at once. `ClaimOptions` states how long it waits to send the
  batch again after any failure but a timeout, which is followed at once, as
  `mark_commit_again_ms`. `DurabilityEvidence` is gone, and the
  `durability` of a completion and of a failure with it, and
  `JOB_COMMIT_CHANNELS` names the replies of `mark:commit` alone: a worker that
  asks for an annotation names `browse:annotation-requested`'s itself.
- A `mark:commit-ok` that cannot be read establishes no commit. The batch is
  sent again, once.
- `Claims::stop` ends a commit that waits for the record, which fails as
  `bus.closed`.
- A line break in the name of a file an upload sends is written in its part's
  header as `%0D` and `%0A`. It ended the header, so what followed it in the
  name was read as another.
- An upload of a file whose `format` holds a line break fails as `error` before
  it begins. The rest of the format was sent as a header of the file's part.
- GIF, WebP, SVG, BMP, TIFF and ICO are viewed and annotated as PNG and JPEG are
  (Protocol 9068158, protocol#282): in `media_types` the `render` of each is
  `RenderMode::Image` and its `anchoring` `AnchoringModel::Spatial`, where both
  were `None`.
- **Breaking:** Protocol 869db68 (protocol#284): audio and video can be
  annotated, at a span of their time. In `media_types` the `render` of each of
  their types is `RenderMode::Audio` or `RenderMode::Video` and its `anchoring`
  `AnchoringModel::MediaFragment`, where both were `None`. A `match` that must
  name each needs arms for the three.
- **Breaking:** Protocol 869db68 (protocol#305): a `.m4a` file is `audio/mp4`,
  which `types::SupportedMediaType` gains as `AudioMp4`. A match that lists
  every one states it.
- **Breaking:** Protocol 9c22d47 (protocol#285): an archive and an unarchive
  name no file. `types::MarkArchiveCommand` has no `storage_uri` and no
  `keep_file`, and `types::MarkUnarchiveCommand` has no `storage_uri`.
  `mark.archive` and `mark.unarchive` never sent one. The service text
  `archivist_messages_refusals_unarchive_without_file` is gone with them.
- Protocol 9c22d47 (protocol#287): the Archivist refuses a file in a hidden
  place, one whose path has a part that begins with a `.` and is not `.` alone.
  `yield_.resource` and `yield_.create_from_token` fail for such a place, and a
  generation that names one fails once its content is made. `service_texts`
  gains the words of the refusal,
  `archivist_messages_refusals_storage_uri_hidden`.
- Protocol f801b06 (protocol#291): a gateway gives a caller that asks for one a
  range of a resource's bytes. The SDK reads them whole, as before.
  `gateway_http` names its headers: `REQUEST_HEADER_RANGE`,
  `REQUEST_HEADER_IF_RANGE`, `RESPONSE_HEADER_ACCEPT_RANGES`,
  `RESPONSE_HEADER_CONTENT_LENGTH` and `RESPONSE_HEADER_CONTENT_RANGE`.
  `service_texts` gains the words of the refusal,
  `archivist_messages_http_content_range_not_satisfiable`.
- **Breaking:** who made something is never sent (protocol#279): the knowledge
  base names the maker, a person or software alike, from the account that made
  the call. `annotation_of_span` and `annotation_of_resource` take no
  `generator`, and a `types::PutBinaryRequest` and a
  `types::YieldCreateCommand` have none. An annotation that states a `creator`,
  a `generator`, a `was_attributed_to` or an `instrument` of its own is refused.
  What a generator's `provider`, `model` and `parameters` said, a
  `types::Instrument` says in its `provider`, `name` and `settings`.
- **Breaking:** an agent is who it is, and nothing else (protocol#279). A
  `types::AgentSoftware` has no `provider`, `model` or `parameters`, and a
  `types::AgentPerson` no `nickname`, `email`, `email_sha1` or `homepage`;
  neither has a `rest`. `types::AgentOrganization` is gone. An agent's `id` is
  required, and its `new` takes it. The `generator` of a `types::Annotation`, a
  `types::ResourceDescriptor` and a `types::ResourceCreatedPayload` is one
  `types::Agent`, never a list, and a `types::ResourceClonedPayload` has one;
  both payloads always state `generator`, `creator` and `was_attributed_to`.
  This SDK refuses an agent that has any other member, as a log written by an
  earlier release may hold.
- **Breaking:** an agent does not say what it is called (protocol#289): its
  issuer does, in the `name` claim of its token, by which readers name it, as
  they name a person. Nobody may emit `principal:profile`, `session:joined` or
  `session:left`: their `may_emit` is `channels::MayEmit::Nobody`, their
  `validate` is `None`, and the gateway refuses an emit of one. A worker's
  account needs no role.
- **Breaking:** each call that takes an `instrument` states it, `None` for none,
  and what implements `prelude::FrameNamespace`, `prelude::MarkNamespace` or
  `prelude::BindNamespace` takes it too. A struct literal of a type that has
  gained one states it. A type that can hold one, such as a
  `types::Annotation`, is not `Eq` or `Hash`, for a setting can be a number. A
  match that lists every `gateway_http::ResourceUploadField` states
  `Instrument`, where it stated `Generator`.
- `service_texts::archivist_messages_refusals_annotation_with_provenance` takes
  the place of `archivist_messages_refusals_annotation_with_creator`,
  `archivist_messages_refusals_executor_not_software`,
  `archivist_messages_refusals_generator_not_executor`,
  `archivist_messages_refusals_multi_agent_annotation` and
  `archivist_messages_refusals_multi_agent_create`.
- **Breaking:** Protocol 31b32cb (protocol#298): whoever makes a clone says
  where its file goes. `CreateFromTokenOptions` requires a `storage_uri`, the
  fourth argument of its `new`, and `yield_.create_from_token` sends it as it is
  given. The SDK made the place from the clone's title, at the root of the
  working tree, so two clones with one title shared a file, and a title with no
  letter a to z and no digit failed. `media_types::derive_storage_uri`, which
  made it, is gone. `media_types::storage_file_name` still makes a file name
  from a title, for a program that proposes a place.
- **Breaking:** the calls that add to a vocabulary say whether they changed it
  (protocol#296); they gave `()`. `frame.add_entity_type` gives `true` for a
  type the knowledge base did not have, and `frame.add_tag_schema` for a schema
  that is new or differs from the one under its id; each gives `false` where
  there was nothing to change. `frame.add_entity_types` gives the types that
  were new, in the order they were given. The trait `FrameNamespace` says so
  too, for a type of a caller's own that implements it. An Archivist that does
  not say is refused.
- **Breaking:** an add that changes nothing is not recorded, and
  `frame:entity-type-added` or `frame:tag-schema-added` does not follow it
  (protocol#296). Go by what the call gives, and do not wait for the event.
- **Breaking:** the record has a log for each resource, one for the vocabulary,
  and one for each person and agent, where the last two shared one under
  `__system__` (protocol#296). `types::ArchivistLayoutStreams` takes the place
  of `types::ArchivistLayoutEventStream` and
  `types::ArchivistLayoutSystemStream`, `types::ArchivistLayoutProjections`
  that of `types::ArchivistLayoutSystemProjections`, and
  `types::ArchivistLayoutStreamsResourceTree` that of
  `types::ArchivistLayoutEventStreamTree`. An `types::ArchivistStream` has the
  `name` of its log, where it had a `resource_id`. `types::SmelterApplied` and
  `types::WeaverFolded` state which kinds of log each service follows, as
  `follows`.
- **Breaking:** the Archivist's `getResourceEvents` is at
  `GET /events/resources/{resourceId}`, where it was at
  `GET /events/{resourceId}` (protocol#296).
- Of the functions of `service_texts`, `archivist_layout_streams_resource_path`
  takes the place of `archivist_layout_event_stream_path`,
  `archivist_messages_http_resource_events_bad_request` that of
  `archivist_messages_http_events_bad_request`, and
  `archivist_messages_http_resource_events_read_failed` that of
  `archivist_messages_http_event_read_failed`.
- Protocol 922c28a (protocol#304): a new resource replaces no file.
  `yield_.resource` and `yield_.create_from_token` fail as `conflict` for a
  place where a file of other bytes is, or where a resource has one, though it
  be archived or its file gone, and a generation that names such a place fails
  once its content is made. The Archivist replaced the file that was there.
  `service_texts` gains the words of the refusals,
  `archivist_messages_refusals_storage_uri_taken`,
  `archivist_messages_http_upload_place_empty` and
  `archivist_messages_http_representation_place_empty`.
- `testing::InMemoryContent` replaces no file either: bytes a resource does not
  hold yet, sent to a `storage_uri` where a file is already, fail as
  `conflict`, as they do at a gateway, and nothing of that upload is stored. A
  test that uploads twice gives each upload a `storage_uri` of its own.
- **Breaking:** what refers to a resource is an annotation or a conversation
  (protocol#303): the `referenced_by` of a `types::GetReferencedByResponse` is
  of `types::IncomingReference`s, each an `AnnotationReference`, which takes the
  place of `GetReferencedByResponseReferencedByItem`, or a
  `ConversationReference`. Each says which it is by its `kind`, and a reply
  whose references have none is refused.
- **Breaking:** `transport::ContentTransport` has `put_message`,
  `put_given_text`, `get_conversation` and `get_conversation_run`, and
  `prelude::BrowseNamespace`, `prelude::MarkNamespace` and
  `prelude::YieldNamespace` have the methods above, so what implements one
  states each. `refresh::RefreshNames` has the way to a `conversation` and to a
  `run`. A match that lists every `refresh::CacheQuery`,
  `refresh::RefreshTrigger`, `gateway_http::Method` or `testing::ContentCall`
  states the new ones.
- An upload carries an `Idempotency-Key` where its route takes one. A message's
  path names it, so it carries none and is sent again as any other; a text a
  model is given carries none, and the client does not send it again but with a
  renewed credential.
- **Breaking:** `channels::CHANNEL_FACTS` takes the place of
  `channels::CHANNEL_ATTRIBUTES` and `channels::CHANNEL_SCHEMAS`, which are
  gone, as `ChannelAttributes` and `ChannelDirection` are. `CHANNEL_SCHEMAS`
  gave a channel's `validate`. Of an attribute, `may_emit` and `delivery` are
  fields of the same name and type; `writes` was `Some(true)` where `effect` is
  `Some(ChannelEffect::Writes)`, `Some(false)` where it is
  `Some(ChannelEffect::Reads)`, and `None` where it is `None`; `recorded` was a
  `shape` of `ChannelShape::StoredEvent`; and `direction` was outbound for a
  channel with an `effect`, in-process for one that is `in_process`, and
  inbound for every other.
- **Breaking:** `channels::Channel` has no `STAMPS`. The stamps a channel's
  payload declares are its facts' `stamps`.
- `channels::BRIDGED_CHANNELS` and `channels::RESOURCE_SCOPED_CHANNELS` name the
  channels they did, in the order of the bus registry's event map.
- **Breaking:** the client makes the address a player is given, and it opens one
  file (protocol#314). `auth.media_url(resource_id, checksum)` takes the place
  of `auth.media_token(resource_id)`, and `get_media_url` that of
  `get_media_token` in `transport::GatewayOperations`, so what implements
  `prelude::AuthNamespace` or `GatewayOperations` states the new one. It gives a
  `types::MediaUrl`, whose `url` opens the file of the resource that has that
  checksum, for an image, a media player or a download link, which are given an
  address and nothing else. The address is good for its `expires_in_seconds`,
  counted from when it was asked for. A media token opened every file of its
  resource, and the caller wrote the address it went in. A struct literal of a
  `types::MediaTokenRequest` or a `types::GatewayMediaTokenClaims` states its
  `checksum`, and one of a `types::MediaTokenResponse` its `expires_in_seconds`.
  It needs a gateway of the same Protocol: the answer of an earlier one is
  refused.
- **Breaking:** `testing::StubGateway::media_url` scripts the `MediaUrl` that
  `get_media_url` answers, in place of `media_token`, and `calls` records the
  resource and the checksum each was asked for, as `get_media_url res-1 9f86`.
- The sdk conformance driver takes `media-url` in place of `media-token`, for
  Protocol's `sdk/wire/media-url`, and `ConformanceStepBackendBackend` gains
  `AddressOpened` (protocol#314).
- `mark.delegate` and `yield_.delegate` are told how their job goes, by
  `job:announce`, and ask for its status on no timer (protocol#309). They ask
  only where they may have missed something: the stream opened again after a
  drop, an announcement was refused, their reader fell behind, or the queue let
  go of the job. An ask that failed and may yet be answered is made again after
  `job_ask_again`.
- **Breaking:** the `job_id` of an `errors::JobError` is a `JobId`, where it was
  an `Option` that a generation which stalled could leave `None` (protocol#309).
- **Breaking:** the `job_status_poll` of `ClientTiming` is `job_ask_again`, and
  how long a `state::JobsStateUnit` waits to list again after a failure that may
  pass, as before (protocol#309).
- **Breaking:** a client learns of what was added to a resource just as it
  opened it (protocol#333). The gateway says where a resource's scope begins
  on the first stream that carries it, in a `bus:resume-gap` for a new reason,
  `BusResumeGapReason::NoLastEventId`. The client asks once more for what it
  holds of the resource, and resumes from there afterwards. It learns the same
  way of what was recorded while its stream was down, or while nobody observed
  the resource, where nothing had come on the scope before. That gap carries
  no `lastEventId`, so `last_seen_id` of a `types::BusResumeGap` is an
  `Option`. `metadata`, an `Option<types::BusResumeGapMetadata>`, is new, and
  its `sequence_number` is the last event the gap stands for.
- **Breaking:** a struct literal of each of these states its new member: a
  `types::StackStartParams`, a `types::StackStopParams`, a
  `types::LogsFollowParams`, a `types::ServiceStatus` and a `types::LogRecord`
  its `worker`, and a `types::WorkerPoolSpec` its `workers` (protocol#295).
- **Breaking:** `ControlErrorCode` has `UnknownWorker` and `WorkerNameTaken`,
  so a `match` that names every one of its codes names those too
  (protocol#295).
- A resource's name has at least one character and at most 1,024
  (protocol#338): the `name` of a `types::PutBinaryRequest` and of a
  `types::CreateFromTokenOptions`, and the `title` of a
  `types::GenerationJobRequest`, which the document a job writes is called by.
  What an act was done with is bounded too: at most 16 of `types::Instrument`,
  each with at most 64 `settings`, whose names have at most 64 characters, and
  at most 256 characters in its `name`, its `provider`, its `version` and each
  text among its settings. The `model` of a `types::Engine` has at most 256
  too. A knowledge base refuses what is longer.
- **Breaking:** a scan is read in the language its resource is in, and one in a
  language that nothing can read is declined for that (protocol#336):
  `types::ExtractionDeclinedReason`, `types::JobDeclinedReason` and
  `types::SmeltSettledReason` gain `LanguageNotTaken`. An SDK of 0.8.4 or
  earlier refuses a reply that says so.

### Removed

- **Breaking:** the path `/resources/{id}/jsonld` and the `Link` header that
  named it (protocol#339), with `gateway_http::GET_RESOURCE_JSON_LD`,
  `archivist_http`'s, `gateway_http::RESPONSE_HEADER_LINK` and
  `service_texts::archivist_messages_http_jsonld_not_found`. A resource's own
  address gives its description to who asks for `application/ld+json`:
  `gateway_http::GET_RESOURCE_REPRESENTATION_AS_LD_JSON`.
- **Breaking:** the separate store of anchored texts (protocol#307): the
  gateway's route that read it, and the Archivist's five; `types::AnchoredTextEntry` and the other types of an entry,
  its stamp and its write; the word `Unknown` of `types::AnchoredTextAbsentKind`;
  `timing::ANCHORED_TEXT_REASK` and `timing::GENERATED_TEXT_ASKS_COUNT`; the
  channels `smelt:rebuild-anchors`, `-ok` and `-failed`; `pdfs_at_once` and
  `anchored_text_dir` of the services' settings; and the functions of
  `service_texts` for what is gone, `archivist_layout_anchored_text_entry_path`,
  `archivist_messages_http_anchored_text_*`,
  `smelter_messages_refusals_rebuild_incomplete`,
  `worker_messages_errors_anchored_declined` and
  `worker_messages_errors_not_settled`. `xynolog-telemetry` no longer has
  `content_get_anchored_text`.
- **Breaking:** `job.poll_until_complete`, which `prelude::JobNamespace` no
  longer has, `types::JobPollOptions`, `timing::JOB_POLL`,
  `timing::JOB_POLL_TIMEOUT` and the `job_silence` of `ClientTiming`
  (protocol#309). `mark.delegate` and `yield_.delegate` give a job's end when it
  comes, and a `state::JobsStateUnit` each change of every job.
- **Breaking:** what a worker said of a job for whoever followed it to put
  together (protocol#328): `job.queued`, `job.progress`, `job.complete` and
  `job.fail`, the streams of them, with `types::JobEvent`,
  `types::JobCompleteCommand` and `types::JobFailCommand`; `job.stalled`, of
  `errors::JobErrorCode`; the stall deadline of a generation, with
  `timing::GENERATION_STALL_FLOOR`, `timing::GENERATION_STALL_PER_TOKEN` and
  `timing::GENERATION_STALL_ASSUMED_TOKENS_COUNT`; and `claims::will_retry_after`, for the dispatcher alone
  decides whether a job is tried again. `job.announce()` gives each job as it
  stands.
- **Breaking:** the realm's role `xynolog-worker`, and
  `roles::XYNOLOG_WORKER_ROLE` with it (protocol#328): the queue asks who a
  worker is, and for no role.
- **Breaking:** the module `discovery` of `xynolog`, and that of
  `xynolog-http-transport` (protocol#317). They read the document a launcher
  wrote of the knowledge bases it manages, for Xynolog's web app, and both are
  gone. The document's types leave `types` with them: `DiscoveryDocument`,
  `DiscoveryState`, `DiscoveryRead`, `DiscoveryManaged`, `DiscoveryAbsent`,
  `DiscoveryAbsentReason`, `DiscoveryUnchanged` and `DiscoveryDiff`; and so do
  `ClientDiscoveryAbsent`, the table of those reasons, and
  `timing::DISCOVERY_INTERVAL`. What a launcher manages is its control API's to
  say, in a `types::KnowledgeBaseStatus`.
- **Breaking:** the service role `browser` (protocol#317):
  `types::ServiceRole::Browser` and
  `types::SettingsPathParamsDocument::Browser`, and its stack document's types,
  `types::Browser` and `types::BrowserSpec`. A launcher released before this
  still names the role in its status, so a program that reads one moves with
  its launcher.

### Fixed

- `serde_json` is 1.0.157 or later in all three crates, past RUSTSEC-2026-0649
  and RUSTSEC-2026-0650. 0.8.4 took it from 1.0.151, so a crate built on the
  SDK could resolve one the advisories cover. Both need `serde_json`'s
  `raw_value` feature, which the SDK does not turn on, but Cargo turns a
  feature on for every crate in a build that shares the dependency.
- A number that is a power of two is written in digits that read back as it.
  46 of them, such as 2^-24, were written as the double just below.

## 0.8.4

### Added

- `xynolog::protocol_data`: Protocol's printed tree, laid over a Protocol
  checkout, read into this crate's types, given the checkout's directory: a
  loader for each table, as the type `types` declares of it where it declares
  one and else as one declared beside the loader (`retry_cases` reads a
  `RetryCases`); `schema`, each schema by its `$id`; `openapi` and
  `archivist_openapi`, the OpenAPI documents; and `sdk_suite` and
  `worker_suite`, every case of the conformance corpus's suites, each by name.
  `TABLES` and `table` list the tables, and `schema_ids` the schemas. The
  crates' tests read Protocol through it.
- `xynolog::knowledge_graph_views::derive_views`: the views of a knowledge
  graph's main resource, read off the graph: its `connections`, the resources
  that cite it (`cited_by`, `cited_by_count`) and the entity types of the
  other annotations on it (`sibling_entity_types`), as the generated
  `types::KnowledgeGraphViews`, of `GraphConnection`s and `GraphCiter`s. Each
  one's `resource_id` is a `ResourceId`, so it fails with an
  `InvalidIdentifier` on a citer or a connection's target that is no
  resource's id. Protocol's
  `librarian/derive-views-cases.json` holds it to the views every
  implementation reads.
- `xynolog::locales`, generated from `locales/registry.json`: `LOCALES`, each
  supported language's code, native name and English name, as a `LocaleInfo`,
  in the registry's order. A worker tells a model which language a text is in
  by its English name.
- `SignInStoreNames`: the type of Protocol's `sign-in-store/names.json`
  table, by the table's own schema, with a type for each of its entries.
- `KnowledgeGraphViews`, `GraphConnection` and `GraphCiter`: the types of
  Protocol's component schemas of a knowledge graph's views (protocol#176),
  generated as every component's is.
- `sign_in_store::LOCK_NAME`: the name of the lock every writer of the store
  takes beside it, generated from that table, as `FILE_NAME` is.
- The sdk conformance driver's `emit` takes `continuing`, a W3C traceparent,
  and makes the emit in a span of its own, `caller`, whose parent is that
  trace context, and given `child` as well, in caller's child, `callee`, for
  Protocol's `sdk/wire/emit-trace-dropped`.
- `types::ConformanceHeldJob`, with its `description` of either verb:
  the job a worker driver's claimed line reports (protocol#184), every member of
  `types::HeldJobRecord` and the held job's `description`.
- `channels::PERSISTED_EVENT_TYPES`: the channels of the events of the
  record, in the registry's order, generated from it as the other eight SDKs'
  lists are. A follower of the record subscribes to each by its name, which
  the `Recorded` trait, telling one channel's events apart, cannot list.
- `xynolog::text_offsets::Offsets`, public: where an offset into a text,
  in Unicode code points, meets the index of a `&str`, in bytes of UTF-8.
  `Offsets::of(text)` is made once for a text, and answers its length in
  code points (`len`, `is_empty`), an offset's index (`index_at`), an
  index's offset (`offset_at`) and the text between two offsets
  (`between`), as TypeScript's `textOffsets` does. The builders of an
  annotation convert with it, and a service that reads a text by its
  offsets need not count them itself.

- `AgentSignInError::retry_facts`, public, as a service account's
  `SignInError::retry_facts` is: what a retry rule asks of why an agent could
  not be signed in. A service that keeps trying an agent's sign-in, and stops
  at a verdict, asks `retry::REFRESH` of it.

### Changed

- **Breaking:** Protocol 330d400 (protocol#263): a knowledge base's DID has one
  spelling, and `types::KbDid` refuses every other. A part of its domain is
  ASCII letters, digits, `.`, `-` and `_`, written as themselves, and any other
  character percent-encoded in upper case, but for `~`, which it never holds;
  and none is empty, `.` or `..`. So `did:web:localhost%3a4000`,
  `did:web:example.org:%72esearch` and `did:web:bücher.example`, which it took,
  it refuses. The `domain` a project file states, `roots init` is given and a
  knowledge base's identity holds is held to the same rule.
- **Breaking:** an account has one token in a process (protocol#221).
  `AgentToken::sign_in` takes its `ServiceToken` in an `Arc`, which a client
  the process makes as the same account shares. `ServiceToken::token(renewed)`
  is gone: `ServiceToken::token()` gives the token held until it is due, and
  `ServiceToken::renew(refused)` renews a token of the account that was
  refused or fell due, while it is the one held, and otherwise gives the one
  held with no grant. The agent renews by naming the token it holds, on its
  schedule and when the gateway refuses it, where it made a grant of its own
  each time. So a token that falls due, or that the agent and another client
  of the account are both refused, is renewed for both by one grant, however
  many times it is named.
- **Breaking:** Protocol 88fd682 (protocol#225): a Neo4j graph is reached at
  one uri, whose scheme picks Bolt or the Query API, and Neptune goes.
  `Neo4jUri` is new: the type of `Neo4jGraphConfig`'s `uri` and of a knowledge
  base's external graph store's, each a string before. `NeptuneGraphConfig`
  and `GraphConfig`'s Neptune variant are gone, and Protocol's graph codec
  cases have no `referenceResolved` part.
- Protocol 88fd682 (protocol#226): `protocol_data::graph_store_cases` reads
  Protocol's new `graph/store-cases.json`, what a graph store answers after a
  history of writes, as `GraphStoreCases`. No SDK reaches a graph store, so
  the SDK runs none of its cases. protocol#223 and protocol#224 change nothing
  the SDK holds.
- Protocol ae8a5b1 (protocol#228, protocol#231): the inference drivers' words
  and log lines, the providers that take a key and what each is called, and a
  Librarian's refusals to start are rows. `WorkerMessages::factory` is new, of
  `WorkerMessagesFactoryItem`: the refusals of the factory that makes an
  engine's client. So are `WorkerMessages::said`, of `WorkerMessagesSaidItem`,
  and `WorkerMessages::stop_details`, of `WorkerMessagesStopDetailsItem`: the
  words an Anthropic refusal's `{said}` and a withheld answer's `{why}` are
  made of. `service_tables::librarian_messages()`, a `LibrarianMessages`,
  holds the words of the Librarian's refusals to start.
  `service_tables::inference_provider_keys()`, an `InferenceProviderKeys`,
  says of each provider, by its name, whether it takes a key (`always`,
  `where-set` or `never`) and what it is called, each an
  `InferenceProviderKeysProvidersValue` whose `key` is an
  `InferenceProviderKeysProvidersValueKey` and whose `called` is a text.
  `protocol_data::librarian_messages` and
  `protocol_data::inference_provider_keys` read the two tables from Protocol's
  tree. `service_texts` gains a function for each new text: the factory's,
  such as `worker_messages_factory_key_required(called)`; the Librarian's own
  refusals to start, `librarian_messages_boot_*`; the Worker's
  `worker_messages_boot_api_key_unnamed`, `_catalogue_refused` and
  `_provider_unmade`; `worker_messages_errors_no_ceilings`,
  `worker_messages_errors_anthropic_limits_unanswered` and
  `worker_messages_details_not_an_object`; `worker_messages_said_anthropic`,
  `worker_messages_stop_details_category` and
  `worker_messages_stop_details_explanation`; and the fields of the inference
  drivers' and limits answers' logged rows. The doc comments of
  `InferenceLimits`, `InferenceProvider`, a generation's `temperature` and
  each engine's `apiKeyEnv` say more, as Protocol does. protocol#227 and
  protocol#229 leave `Neo4jUri`'s pattern as it was, and its doc comment says
  why no `bolt+ssc://` is reached.
- Protocol a8f430c (protocol#232, protocol#233): the Weaver's refusal to start
  without a service account and the messages it logs that a reader relies on
  are rows, and so are the words every SDK says a value's first fault in.
  `service_tables::weaver_messages()`, a `WeaverMessages`, holds the Weaver's,
  and `protocol_data::weaver_messages` reads it from Protocol's tree.
  `service_texts` gains a function for each placeholder of a logged field,
  `weaver_messages_logged_*`, such as
  `weaver_messages_logged_rebuild_malformed_fields_error(fault)`. `Fault`'s
  `Display` is generated from Protocol's new `client/fault-words.json`, word
  for word what it was. The SDK types no table of them.
- **Breaking:** Protocol 10e0798 (protocol#234): what refers to a resource is a
  page. `gather.referenced_by` takes filters, an `Option<ReferencedByFilters>`
  of `motivation`, `offset` and `limit`, after the resource, and answers a
  `Cached<GetReferencedByResponse>`, where it answered the list of them all. A
  page has 50 of them where no limit is stated, and 100 at most, and its
  `total` counts them all. The live query is kept per resource and filters, and
  an event that asks again for what refers to a resource asks again for each
  page of it held. The `browse_related` tool takes `limit` and `offset`, and
  answers `total`, `offset` and `limit` beside its page. A `GatheredContext`
  states the most nodes, edges, related texts, similar passages, suggested
  references and entity types it holds: one with more is refused as malformed,
  as is any object with more members than its schema's `maxProperties`, which
  the SDK now reads.
- Protocol 07ea031 (protocol#237 to protocol#241): a worker's messages for a
  `yield` job to PDF are rows. `service_texts` gains a function for each new
  text: its three errors, such as
  `worker_messages_errors_pdf_uncompiled(said)`, what is said of a compile that
  was ended, and the fields of its logged rows. `timing::PDF_COMPILE_TIMEOUT`
  is how long one run of the `typst` program may go on. The worker's prompt
  cases hold a prompt that asks again for a PDF whose source did not compile,
  with what it hands back (`WorkerPromptCasesRepair`). The `count` element of
  `worker/answer-formats.json` states no `minimum` and no `maximum`. The doc
  comments of the worker's messages say more, as Protocol does.
- Protocol 31a720e (protocol#243): the messages a Librarian logs that a reader
  of its output relies on are rows. `LibrarianMessages` gains `logged`, and
  `service_texts` a function for each text a row fills, such as
  `librarian_messages_logged_text_scores_fields_resources(resources)`.
- **Breaking:** Protocol 31a720e (protocol#236, protocol#242): a service
  refuses a configuration document that is not its schema's in one line.
  `service_environment_boot_refusals_refusals_invalid` of `service_texts`
  writes that line, and its last parameter is `fault`, where it was `members`:
  what `Fault`'s `Display` writes of the document's first fault, in place of a
  line for each way the document is not its schema's. A call that gives its
  arguments by position still compiles, and says the wrong thing until it is
  given the fault. The functions that wrote those lines are gone:
  `service_environment_boot_refusals_members_missing`,
  `service_environment_boot_refusals_members_undeclared`,
  `service_environment_boot_refusals_members_other`,
  `worker_messages_reasons_missing` and `worker_messages_reasons_other`. So are
  `worker_messages_boot_invalid` and `librarian_messages_boot_invalid`:
  `service_environment_boot_refusals_refusals_invalid` writes a Worker's
  refusal, given `worker` and `WorkerConfig`, and a Librarian's, given
  `librarian` and `LibrarianConfig`. The types
  `ServiceEnvironmentBootRefusalsMembersItem` and `WorkerMessagesReasonsItem`
  are gone with `members` of `ServiceEnvironmentBootRefusals` and `reasons` of
  `WorkerMessages`. The table of the shared refusals lists the Smelter among
  its `services`, and the Weaver's `boot` has the rows `unnamed`, `unreadable`,
  `not-json`, `invalid` and `unset`.
- Protocol ce5d8f8 (protocol#244): the messages a Worker logs that a reader of
  its output relies on are rows, and `service_texts` gains a function for each
  text a row fills, such as
  `worker_messages_logged_claim_declined_fields_domain`.
  `timing::INFERENCE_TIMEOUT` is how long a worker gives one generation, and
  `timing::INFERENCE_HEARTBEAT` how often it says again where a detection
  stands while it awaits one.
- **Breaking:** Protocol ce5d8f8 (protocol#245): what every inference
  provider's driver says is one set of rows, where Ollama's and Anthropic's had
  rows of their own. Of `service_texts`, `worker_messages_errors_refused` is
  the error of a generation a provider refused, given what the provider is
  called, the status and the message, in place of
  `worker_messages_errors_ollama_refused`,
  `worker_messages_errors_anthropic_refused` and
  `worker_messages_said_anthropic`. `worker_messages_errors_limits_refused`,
  `worker_messages_errors_limits_unanswered` and
  `worker_messages_errors_limits_unstated` are the errors of learning a model's
  limits, given what was asked, such as
  `worker_messages_said_limits_from_ollama`, in place of
  `worker_messages_errors_ollama_limits_refused`,
  `worker_messages_errors_anthropic_limits_refused`,
  `worker_messages_errors_anthropic_limits_unanswered`,
  `worker_messages_errors_no_context_length` and
  `worker_messages_errors_no_ceilings`. `worker_messages_errors_withheld` takes
  `reason`, the provider's word for why, before `why`, and
  `worker_messages_logged_withheld_fields_stop_reason` takes it too, where it
  took nothing. The functions of the log lines of a generation asked for and
  answered no longer name Anthropic, so
  `worker_messages_logged_anthropic_asked_fields_model` is
  `worker_messages_logged_asked_fields_model`, and those of a refused one are
  named `worker_messages_logged_generation_refused_fields_status` and the like,
  where they were named `worker_messages_logged_ollama_refused_fields_status`.
  The keys of `providers` in `InferenceProviderKeys` are each an inference
  provider, a string before.
- Protocol ce5d8f8 (protocol#245): `protocol_data::inference_driver_cases`
  reads Protocol's new `inference/driver-cases.json`, what a driver of Google,
  OpenAI or Together sends and how it reads each answer, as
  `InferenceDriverCases`. No SDK calls a provider, so the SDK runs none of its
  cases. `ServiceTelemetryTelemetryMetricsItem` gains `unit`, what a metric's
  values are in. `timing::INFERENCE_LIMITS_TIMEOUT` is how long a service asked
  for its engines' limits waits for what a provider says of one.
- Protocol 77a4fb7 (protocol#249): a job that fails on a 409, a conflict with
  what something else holds just then, is tried again. `retry::JOB` is the rule
  that says so, and it answers that the status is worth another attempt, where
  it answered that it was not.
- **Breaking:** Protocol cf5c3f7 (protocol#256): a Librarian's health says more
  than that it is up. `types::LibrarianHealth` requires `stream`, `stores` and
  `models`, and its `new` takes them: the state of its stream of the bus, and
  how the last thing it asked of each store and of each model ended, as
  `LibrarianStoreAsked` and `LibrarianModelAsked`.
- Protocol cf5c3f7 (protocol#256):
  `service_texts::librarian_messages_boot_schema_unheld` is a Librarian's
  refusal to start with a model that holds no reply to a schema.
  `timing::INFERENCE_SCHEMA_TIMEOUT` is how long one that starts waits to learn
  whether its models hold a reply to a schema.
  `service_tables::librarian_places` is `librarian/places.json`, how many
  requests of a channel it answers at once and how many wait, and
  `service_texts::librarian_messages_failures_busy` is what it says to one
  more. The other messages it logs of its own have a function for each text
  they fill.
- Protocol cf5c3f7 (protocol#255) and 330d400 (protocol#263):
  `protocol_data::identifiers_link_cases` reads Protocol's new
  `identifiers/link-cases.json`, how a link to a knowledge base, a resource or
  an annotation (`xyno:` and the knowledge base's DID, then `/resources/<id>`,
  then `/annotations/<id>`) is written and read, as `IdentifiersLinkCases`. The
  SDK writes and reads no link yet, so it runs none of its cases.
- Protocol 1e7bd6e (protocol#257): `types::InferenceLimits::context_tokens` is
  the most input a model takes, which is its window but for a model of OpenAI's
  or Together's that the model catalogue says reads less.
  `protocol_data::InferenceDriverCasesModelsValue` gains `max_input_tokens`, the
  most input a case's model reads, where the case states it.
- **Breaking:** `retry::retry_with_backoff` takes `give_up`, a future that is
  ready once its caller gives up, as Python's takes an `asyncio.Event`,
  TypeScript's an `AbortSignal` and Go's a context. Once it is ready no
  further attempt is made and a wait in progress ends at once, with the
  failure that began it; the attempt in flight finishes, and what it ends
  with is returned. A `CancellationToken`'s `cancelled()` is one. A caller
  with nothing to give up on but dropping the retry passes
  `std::future::pending()`, as the transport's emit and both renewals do.
- **Breaking:** `channels::ChannelAttributes` gains `may_emit`, a
  `channels::MayEmit`: who may emit the channel through the gateway's
  `POST /bus/emit`, as the bus registry's `mayEmit` decides it (protocol#194,
  protocol#195). It is `Anyone`, `Role` with the role a principal's token
  must carry, or `Nobody`. An operation's result and failure need the role
  `mayEmit.replies` names, and an in-process channel is emitted by nobody. A
  gateway reads it to refuse an emit by a principal the channel does not
  admit. A `ChannelAttributes` written as a literal, or destructured whole,
  names it.
- **Breaking:** Protocol 870ead1 (protocol#196): a knowledge base's DID is a
  kind of id. `xynolog::identity::kb_did` returns `Result<KbDid,
  InvalidIdentifier>`, the type `LibrarianHealth`, `SmelterHealth` and
  `WeaverHealth` take for `kb`, where it returned a `String`. `KbDid` is made by
  `KbDid::new`, `parse` and `TryFrom<String>`, which refuse text that is not
  `did:web:` and a domain; its field is private. `ConnectionIdentity::did` is a
  `KbDid`, and `XynologBrowser::signed_in` refuses a description whose domain
  no did can hold, as the other SDKs do. Protocol now pins d4dc079
  (protocol#198), where every DID a knowledge base reported or a person
  expected is a `KbDid`: `NewKnowledgeBase::did`, `KnowledgeBase::did`,
  `Expected::did`, `DiscoveredKB::did`, the `did` of `CodespaceRoot`,
  `LocalRoot` and `KnowledgeBaseStatus`, `expected_did` in
  `BeginAuthorizationOptions`, `SignedIn` and `PendingAuthorization`,
  `KbReadVerdictConflict::observed_did`, and `KbIdentityConflict::expected_did`
  and `observed_did`, where each was a `String`.
- The published crates no longer carry their tests, which run from the
  repository's checkout and read Protocol's printed tree there through
  `protocol_data`; the `specs/` links they read it through before are gone.
- A `SignInStore` locks `LOCK_NAME` beside its file, as every other SDK's
  store does, rather than its file's name with `.lock` for its extension. A
  store at a path not named `FILE_NAME` now takes the same lock as another
  SDK's store at that path.
- Protocol 73edfc4 (protocol#176 to protocol#179, and protocol#181):
  Protocol is written as OCaml values in `definitions/`, and the generator
  reads that model, not Protocol's files. The schema texts, the MCP tools' schemas and the carried
  tables are the JSON Protocol's printer writes: the same values, with each
  object's members in the printer's order, and the descriptions as Protocol
  now words them. The names of the sign-in store's files and the byte a
  Windows writer locks come from Protocol's `sign-in-store/names.json` table,
  with its docs, and no longer from the store's README. Nothing the SDK does
  changes.
- `types::ConformanceDriverLineClaimed`'s `claimed` is now
  `types::ConformanceHeldJob`, not `types::HeldJobRecord`: a worker driver's claimed
  line carries the held job's `description` (protocol#184).
- Protocol 92dff01 (protocol#183, protocol#184): a wire case holds the
  number each row of `json/number-cases.json` is written as, and a
  worker driver's claimed line carries the held job's description. The
  schema texts change with them. Nothing the SDK does changes.
- Protocol 56ea5eb (protocol#185 to protocol#189): a held job sends every
  message in its own trace, whatever trace its code is in, which
  `worker/job-trace-elsewhere` holds a worker to, and Protocol's descriptions
  name the module each printed file is written of. The schema texts change
  with them.
- Protocol 9ea42e9 (protocol#190): an emit made in a span its sampler
  dropped carries that span's trace, unsampled, which
  `sdk/wire/emit-trace-dropped` holds an SDK to.
- Protocol 736a630 (protocol#191, protocol#192): Protocol commits none of
  the JSON its compiler prints, and the conformance harness holds a wire
  step until its answer has reached the client, so a step that cuts the
  connection next cannot end it unread. Nothing the SDK does changes.
- Protocol 339b2db (protocol#193): the conformance harness runs each case
  with SIGPIPE ignored, so a write to a peer that has closed fails in the
  fiber that made it, and no longer ends the case unfinished. Nothing the
  SDK does changes.
- Protocol a1ea887 (protocol#194, protocol#195): the bus registry states who
  may emit each channel through the gateway (`mayEmit`), and the gateway
  answers 403 to an emit by a principal without the role and 400 to one on a
  channel no principal emits; and `annotations/region-cases.json` states how
  an SvgSelector's markup and a FragmentSelector's value are read.
  `xynolog::protocol_data::BusRegistry` gains `may_emit`,
  `xynolog::protocol_data::annotations_region_cases` reads the new table,
  and `service_texts` gains `gateway_messages_messages_not_emitted` and
  `gateway_messages_messages_emit_forbidden`. The SDK reads no selector's
  region, so it runs none of the table's cases. What the SDK sends does not
  change.
- **Breaking:** an annotation's id takes each whole number its body holds at
  the value it holds, never as the double nearest it, and a body that holds
  one past 2^53 in magnitude (`9007199254740993`, `9007199254740994`, 2^63,
  `1e21`), as an integer or as a double, has no id, as
  `annotations/id-cases.json` now states. Nor does a body that holds a
  number that is not whole (`1.5`), which the rule states no way to write,
  where it was written as `serde_json` writes it. A whole double within 2^53 is
  written as its digits (`9007199254740992.0` as `9007199254740992`), where
  it was written with its `.0`. The builders' bodies hold no number, so no
  builder is refused and none changes. `protocol_data::annotations_id_cases`
  reads a case as an `AnnotationsIdCasesCasesItem`, now `Derived` (an
  `AnnotationsIdCasesDerived`, the case before) or `Refused` (an
  `AnnotationsIdCasesRefused`), and `protocol_data` reads a number written
  with a fraction or an exponent whose value is a whole number a 64-bit
  integer holds, and its double is not, as that integer
  (`9.007199254740993e15` as 9007199254740993); every other number it reads
  as before.

### Fixed

- `XynologBrowser` changes its knowledge bases one change at a time. One removed
  while another was being recorded on another thread, as a session that comes up
  records what its knowledge base says of itself, came back, held and stored.
- Text of any length is held to its schema's pattern. Where a pattern repeats a
  group, as base64's does, a function called itself once for each repetition,
  so a long text could exhaust the stack.
- What a caller asks for in a span leaves in that span's trace where the SDK
  sends it from a task of its own: a cached read's question, a report nobody
  awaits (`browse.resource_viewed`), and the cancellation of a job its
  follower gave up on as stalled. Each left in no trace, so a worker's reads
  for a job were missing from the job's trace. Callers who ask for one value
  while it is being fetched share the one fetch, which is in the trace of who
  asked first.
- A held job sends every message in its own trace, whatever trace the code
  that sends it is in (Protocol's WORKER-CONTRACT T1): its `job:start`,
  progress, checkpoints and settle, its commits, and the
  `browse:annotation-requested` question a commit nobody acknowledged asks.
  Sent from inside a span of the job's trace, it keeps that span as its
  parent, so a worker's own spans for the job still nest; sent from inside a
  span of another trace, or of none, it continues the trace the job states.
  It was sent in the trace of whatever span was active, and in the job's
  only when none was.
- The worker conformance driver runs `start`, `progress`, `checkpoint`,
  `commit`, `complete`, `fail` and `cancel` given `continuing`, a W3C
  `traceparent`, in a span `elsewhere` whose parent is that trace context,
  not in its span for the job, as a worker's code serving something else
  does.
- `xynolog-http-transport` builds with no warnings without its `sign-in`
  feature, as a service builds it. Two things only a person's session uses
  were compiled without the feature, where nothing used them: its ask of
  who its token is, which it sends again only when unanswered, and its
  restoring of a stream's kept places. They are now compiled only with
  `sign-in`, as the sessions are. Nothing the crate does changes.

## 0.8.3

### Added

- `xynolog::schema_texts`: the texts a service or the launcher validates
  against, each JSON as Protocol states it. `GATEWAY_OPENAPI` and
  `ARCHIVIST_OPENAPI` are the two OpenAPI documents, bundled whole, as the
  gateway serves its own. `SERVICE_SCHEMAS` is the component schemas and the
  services' own, as JSON Schema draft 7. `CONTROL_SCHEMAS` is every schema a
  control message is read against, and every schema those refer to, by its
  `$id`. `STACK_SCHEMAS` is the same for a stack document, and
  `STACK_KIND_SCHEMAS` gives the `$id` of each kind's schema, with the project
  file's by its title.
- `xynolog::control`: `ControlMethod::PARAMS_SCHEMA` and `RESULT_SCHEMA`,
  `ControlNotification::PARAMS_SCHEMA`, and the rows' `params_schema` and
  `result_schema`: the `$id` of each schema a message is read against.
  `CONTROL_ERROR_DATA_SCHEMA` is the error data's.
- `xynolog::archivist_http::CONNECT_SECONDS` and `READ_SECONDS`: how long a
  caller waits for the Archivist, its document's `x-xynolog-limits`.
- `xynolog::mcp_tools`: the tools `xynolog mcp` serves, from Protocol's
  `mcp/tools.json`. `TOOLS` is every `Tool` in the order `tools/list` gives
  them, each with its name, title and description, the client methods it
  calls, its read-only and destructive hints, and its input and output schema
  as JSON text.
- `types::McpTools` and its parts, the type of Protocol's `mcp/tools.json`.
- `xynolog::channels::CHANNEL_SCHEMAS`: each channel, by its name, and the
  component schema the gateway validates a payload emitted on it against,
  `None` where it validates none, for every channel of Protocol's
  `bus/registry.json`.

### Changed

- **Breaking:** `ControlMethod` requires `PARAMS_SCHEMA` and `RESULT_SCHEMA`,
  `ControlNotification` requires `PARAMS_SCHEMA`, and `ControlMethodRow` and
  `ControlNotificationRow` have the fields that state them.

## 0.8.2

### Added

- `xynolog::errors::CODE_VOCABULARIES`, each vocabulary of Protocol's
  `errors/codes.json` by the name a schema's `x-xynolog-codes` names it by, with
  its codes in its order: a text such a schema states is a code of the
  vocabularies it names when it is one of their codes. The shape cases'
  `x-xynolog-codes` rows hold each code to it.
- `xynolog::service_groups::control_service_groups()`, Protocol's
  `control/service-groups.json`: the group each service role is in, as `xynolog
  status` shows them together and `--group` starts and stops them, each group's
  roles in the order status reads them.
- Protocol 0900589 (protocol#158): the services' followed and applied channels
  are tables, `service_tables::librarian_followed()`,
  `service_tables::smelter_applied()` and `service_tables::weaver_folded()`,
  and the messages more than one service logs are
  `service_tables::service_telemetry_messages()`. A confirmed knowledge base
  is logged from that shared row, so
  `service_texts::service_telemetry_messages_logged_confirmed_fields_domain`
  and its `did` beside it take the place of
  `worker_messages_logged_confirmed_fields_domain` and its `did`. The logger's
  simple line states its {message}, so
  `service_texts::service_telemetry_log_lines_logger_simple` fills it.
- `service_texts`: a function for each text of the services' tables that is
  filled, beside `service_tables`. Each of the text's placeholders is a
  parameter, in the order they appear, and the function answers the text
  filled: `archivist_messages_refusals_unassigned_job(channel, job_id,
  resource_id)`. An event file's number is a `u64`, written in the table's
  `digits`: `archivist_layout_event_file_name(7)` is `events-000007.jsonl`.
- The Librarian's answer formats (protocol#157),
  `service_tables::librarian_answer_formats()`, a `LibrarianAnswerFormats`,
  with the other tables the services keep to: the schema of one element a
  prompt asks a model for, by the prompt's name (`score`,
  `reference-suggestions`), as it is sent: the schema's body, without its
  `$schema` and `$id`.
- `bus::heard::<C>(carried)`, Protocol's `bus.heard` (protocol#156): what a
  typed read of the channel `C` gives for one thing its transport carried. A
  program that reads several channels as one stream, in the order they were
  delivered, reads each frame as its channel's with it. What names another
  channel is a `TransportError` (`error`).
- `types::JobEventKind`, Protocol's kinds of a delegation's event.
- `option_defaults`, what an option the client decides is when its caller
  leaves it out, generated from Protocol's `client/option-defaults.json`.
- A type for ten of Protocol's tables that no service keeps, each typed by
  the table's own schema: `ClientDiscoveryAbsent`, `ClientRefresh`,
  `ClientTesting`, `ControlCli`, `ErrorsCodes`, `IdentifiersKinds`,
  `MediaTypesRegistry`, `SdkTelemetryTelemetry`, `SessionOauth` and
  `SignInStoreOwnerOnly`.
- `service_environment`: every environment variable a Xynolog service reads,
  beside its configuration document, a constant of its name
  (`service_environment::XYNOLOG_BUS_LOG`). The bus log reads its variable by
  it.
- A type for every schema Protocol states, not only the gateway's components:
  the Control API's methods, notifications and errors (`AboutParams`,
  `ErrorData`, `RequestId`, …), the stack's kinds (`Inference`, `Issuer`,
  `KnowledgeIndex`, `Runner`, …), `ProjectConfig`, `FollowerFollowing`, the
  conformance documents, and the rest.
- What a value is held to before it is read takes in more of its schema: a
  pattern's groups and alternatives (`^(GET|POST) /`), a set of members an
  object may not carry together, the fewest members it carries, and what its
  members' names must be.
- A generated type derives `Eq` and `Hash` wherever none of its members is a
  floating-point number, and `Default` when every member is optional.
- `Claims::health(engine)` composes the generated `WorkerEngineHealth` from the
  engine, the jobs the worker claims and its vitals, with times at the
  millisecond.
- `Route::path_for(resource_id)` fills a gateway route's path for a resource.
- `bus.answer::<R, _>(asked, handle)`, Protocol's `wire.answer`: the side of
  an operation a service answers, held by `bus/answer-cases.json`. `asked` is
  what `heard::<R>` gives, a request or the refusal in its place. A request is
  handed to `handle` in the trace it was delivered in; what `handle` answers
  with goes on the result channel, and what it fails with, a `HandlerError`,
  on the failure channel: a `CommandError` as it is, any other error as a
  `CommandError` with its message. A failure states again what its operation's
  `FAILURE_NAMES` name, as the request states them. A refusal is answered
  with its first fault when it carries a correlation id and states what the
  failure names. What is sent carries the request's correlation id, and
  `answer` fails with the send's error.
- `xynolog::control`: the launcher's control API, from
  `control/methods.json`. Each method and notification is a marker whose
  associated types are what it carries (`LauncherAbout`, `RootsInit`,
  `NotificationsProgress`, …), and `CONTROL_METHODS`, `CONTROL_NOTIFICATIONS`
  and `control_method(name)` state the table by name.
- `xynolog::service_tables`: each table the services keep to (the services'
  own tables, `service-environment`, `service-telemetry`, `jobs` and
  `bus/reply-bounds.json`), read as the generated type of its own schema by a
  function named as the type is (`jobs_budgets()`), and every one by its file
  (`SERVICE_TABLE_FILES`, `service_table(file)`). The types are in
  `xynolog::types` (`JobsBudgets`, `ArchivistLayout`, …).
- `xynolog::archivist_http`: each operation of the Archivist as an
  `ArchivistRoute` constant, with its `ArchivistMethod` and its path.
- `ControlErrorCode`, the control vocabulary of `errors/codes.json`. Every
  vocabulary's enum states its codes as `ALL`.
- `read_as::<T>(value)` reads a value as the schema `T` is generated from,
  refused for its first fault as `fault_said` says it. `bounds_of::<T>(member)`
  gives the sizes and bounds the schema states of a member.
- `stored_session_of(client_id, issuer, tokens)` in `xynolog-http-transport`:
  the session a completed sign-in keeps.
- A held job's `accepted()`: whether a filter it was claimed with accepts it.
- `telemetry::table` names each span, metric and attribute key of the SDK
  telemetry table (`SPAN_CONTENT_GET`, `METRIC_XYNOLOG_BUS_SENT`,
  `ATTR_RESOURCE_ID`, …, and `CHANNEL`, what stands for the channel in a
  span's name), and the spans and count of `telemetry::bus_recv` and of
  `xynolog-telemetry` are named by them.
- `errors::CONTROL_RPC_*`, each code of `control/rpc-codes.json`, and
  `ControlErrorCode::rpc` and `retryable`: the JSON-RPC code each control
  error code is answered with, and whether a request it failed is worth
  sending again, generated from `control/rpc-codes.json` and
  `errors/codes.json`.
- `discovery::DISCOVERY_URL_PATH`, where a launcher's discovery document is,
  generated from `client/surface.json`.
- A newtype that holds a text, an integer, a boolean or bytes (`AccessToken`,
  `Binary`, `ContentFormat`, `CursorsPath`, `EphemeralEventId`, `HttpStatus`,
  `Image`, `KbDid`, `PersistedEventId`, `ReplyEventId`, `RunInstance`) is
  `PartialOrd` and `Ord`, as a kind of id is, so a value of one can key a
  `BTreeMap`.
- The wire driver's `upload-held`, an upload of `bytes` the driver writes to
  a file of its own and gives as `ByteSource::Held`, and `resize-held`, which
  rewrites that file.
- `json_number::to_string(value)`, JSON text with each number in it written
  as every Xynolog SDK writes a number.
- The wire driver's frame line states `trace`, the trace the frame was
  delivered in (`Frame::trace`, Protocol's `Delivered.trace`), when it was
  delivered in one (protocol#151).

### Changed

- Protocol 716b8d1 (protocol#170): the SDK runs its new rows. The frame-cases
  runner holds each refusal to the payload its row states, the frame's
  payload as it came or none, and a reply that is no JSON reaches no
  request; the number-cases and session rows read a number below the least
  positive double as 0, refuse an exponent no 64-bit integer holds, and give
  a token whose `exp` is NaN, Infinity or `1e400` no expiry. The SDK already
  did each: nothing it does changes.
- **Breaking:** Protocol 5c4b99d: a `types::Root` is one of two, told apart by
  its `placement`: a `types::LocalRoot`, a clone on this machine, which always
  states its path and whether it is present; or a `types::CodespaceRoot`, a
  codespace stack, which states its repository and codespace. Each holds only
  what its placement has, where one record held each member as optional.
- **Breaking:** a service is named by a `types::ServiceRole`, not a text:
  `LogRecord::service` and `LogsFollowResult::services` hold them.
- **Breaking:** the gateway's headers are two groups, those its operations are
  asked with (`REQUEST_HEADER_IDEMPOTENCY_KEY`, `REQUEST_HEADER_TRACEPARENT`,
  `REQUEST_HEADER_TRACESTATE`) and those they answer with
  (`RESPONSE_HEADER_CACHE_CONTROL`, `RESPONSE_HEADER_LINK`,
  `RESPONSE_HEADER_RETRY_AFTER`, `RESPONSE_HEADER_WWW_AUTHENTICATE`), in place
  of `gateway_http`'s one group (`CACHE_CONTROL`, `IDEMPOTENCY_KEY`, `LINK`,
  `RETRY_AFTER`, `WWW_AUTHENTICATE`).
- **Breaking:** a `types::Binary` is read from and written as the standard
  base64 of its bytes, padded, as Protocol's `json/binary-cases.json` states,
  which every SDK runs, where serde wrote its bytes as an array of numbers and
  read a text as its UTF-8. A `Binary` is made from its text with
  `TryFrom<String>`, and its text is `String::from` it.
- **Breaking:** the SDK takes Protocol 539279b (protocol#164, protocol#166).
  The HTTP transport's stream refuses a frame whose payload holds a number
  that rounds past the greatest finite double to an infinity (`1e400`,
  `-1e400`, an integer of 400 digits), `malformed` at the member that holds
  it, where serde_json refused the whole line and the failure report was
  told `the stream carried what is not a frame: it is malformed`. The
  member is named as any fault's is, an array adding no step
  (`payload.items.share`). A fault of the frame's own is found first, and
  of two such numbers the first the line holds. The `FrameRefusal` goes to
  the channel's readers with its channel, scope and correlation id and no
  payload, as does a refusal for a fault of the frame's own whose payload
  holds one, and a request awaiting the frame's correlation id fails at
  once. `1.7976931348623157e308` is delivered.
- **Breaking:** the SDK takes protocol#163 and protocol#165. Every integer
  Protocol states has a least value, so a typed read and the Required table
  refuse one below it: a count, size, index or delay below 0; an
  `attempt`, a page, a format version, a sequence number or a `limit` below
  1; a `RequestId` below -(2^53 - 1). A generated integer whose least value
  is 0 or more is a `u64`, where it was an `i64`: the fields of
  `AnchoredTextExtractedEntry`, `AnchoredTextExtractedEntryLinesItem`,
  `AttributedEvent`, `BrowseEventsRequest`, `BrowseResourceReorderEvent`,
  `EnrichedResourceEvent`, `EventMetadata`, `ExtractedText`, `FileEntry`,
  `GatheredContextMetadata`, `JobCompletedPayload`, `JobFailCommand`,
  `JobFailedPayload`, `JobProgress`, `JobProgressCompleteCreated`,
  `JobProgressCompletedItemsItem`,
  `JobProgressCompletedItemsItemUnderReported`,
  `JobProgressCreatingAnnotations`, `JobProgressCreatingTagAnnotations`,
  `JobReportProgressCommand`, `JobStartCommand`, `JobStartedPayload`,
  `MarkCommitOkResponse`, `MarkJobCompleteCommand`, `MarkJobDone`,
  `OcrConfidence`, `PdfCoordinate`, `PdfTextItem`, `ResourceClonedPayload`,
  `ResourceCreatedPayload`, `ResourceUpdatedPayload`, `Root`,
  `SettingsHoverDelayChangedEvent`, `StoredEventResponse`, `WeaveApplied`,
  `YieldCloneCreateCommand`, `YieldClonePersistCommand`,
  `YieldCreateCommand`, `YieldJobCompleteCommand` and `YieldUpdateCommand`
  that hold one, their `new` constructors' parameters, and the constants
  `AnchoredTextDeclinedEntryV`, `AnchoredTextExtractedEntryV` and
  `DiscoveryDocumentVersion`. `Held::attempt` and `HeldJob::attempt` return
  a `u64`. The `status` of `ConformanceFailure` and of
  `ConformanceStepWire` is an `Option<HttpStatus>`, where it was an
  `Option<i64>`.
- The Required table states a `Binary` text (`format: binary`) as the
  base64 of its bytes (RFC 4648 §4): padded to a whole four, and the bits a
  padded last four leaves unused zero. A value whose `Binary` member is any
  other text is refused by the table, alike in all nine SDKs; before, only
  the SDKs whose decoding reads base64 refused it.
- **Breaking:** `testing::FaultyTransport` marks each frame's arrival as
  the HTTP transport does, and delivers it in the trace that marking
  answers. A reply, sent under none, is in the trace its
  `bus.recv:{channel}` span began when the installed tracer records it, so
  a job held over the double is in that trace, and a parent-based sampler
  records what is done for it. It was delivered in no trace, and the job
  held in an unsampled one of its own. So that the double and the transport
  mark it with one function, `bus_recv` and `on_the_bus` move from
  `xynolog_telemetry` to the SDK's new `telemetry` module
  (`xynolog::telemetry::bus_recv`, `xynolog::telemetry::on_the_bus`), with
  the table's names and `telemetry::SCOPE`, the instrumentation scope.
- **Breaking:** the SDK takes protocol#150, which states the bus log's ops as
  an enum. `ServiceTelemetryLogLinesBusOpsItem` is that enum, generated with
  the other Protocol types, and the log-lines table's `bus.ops` holds it,
  where it held strings. `bus_log::BusOp` is gone: `bus_log` takes the enum.
- **Breaking:** a bus log line shows the trace what it says travels in, as
  Protocol's `service-telemetry/log-lines.json` states: an emit's, an
  upload's and a read's, the trace the traceparent it is sent with names; a
  frame's, the trace it is delivered in. `bus_log::bus_log` takes that trace
  (`Option<&TraceCarrier>`) where it read the active span's, and each line is
  written inside the span of what it says. `trace::active_trace_id` is gone.
- **Breaking:** a `number` member is written as ECMA-262's Number::toString
  writes the double it holds, as RFC 8785 writes a number and every Xynolog
  SDK writes it (protocol#153, Protocol's `json/number-cases.json`): a whole
  number below 10^21 in magnitude as its digits (`3`, not `3.0`;
  `123456789012345680000`, not `1.2345678901234568e+20`), a number of at
  least 10^-6 and below 10^21 as a decimal with no trailing zero
  (`0.000001`, not `1e-6`), any other with a signed exponent (`1e+21`,
  `1e-7`), each in the fewest digits that read back as its double, and
  `-0.0` as `0`. Each generated field that holds a number (`f64`,
  `Option<f64>`, `Vec<Vec<f64>>`) is serialized by one function of the
  SDK's, so a `JobProgress` of `40.0` is sent as `{"percentage":40}`, where
  it was `{"percentage":40.0}`, and the HTTP transport writes an emit's body
  with `json_number::to_string`, where it wrote it with serde_json's own
  writer. Every float an emitted payload holds is written so, one the
  payload carries without reading it among them: an open extension's
  `1.0` is sent as `1`. A number is read as the double nearest its text:
  the workspace takes serde_json's `float_roundtrip`, without which a
  number of many digits could be read one unit in the last place off it.
- **Breaking:** a trace is read and written as the wire carries one, W3C
  Trace Context, whatever OpenTelemetry propagator the process installed,
  or none (EVENT-BUS § Trace context on a relayed frame).
  `trace::continued` and `trace::continuing` continue a carried trace with
  no propagator installed, or one that writes no W3C Trace Context, where
  they read it with the installed one and, with none, continued nothing.
  `trace::active_trace` is the active span's trace written as W3C writes
  it, and so is what every request the HTTP transport sends, an emit among
  them, carries as `traceparent` and `tracestate`, where it took what the
  installed propagator wrote, and with none, or one that writes no
  `traceparent`, a request carried no trace. A carried trace is read by
  the one W3C reader a frame's trace is read by (`trace::received`), as W3C
  Trace Context reads one: each field of a `traceparent` is lowercase hex of
  its length; version `ff`, an all-zero trace-id or parent-id, and a `00` of
  other than four fields are no trace; a higher version is read as `00` for
  its first four fields when what follows its flags begins with `-`; of its
  flags, `sampled` and `random` are kept and the rest dropped; and a
  `tracestate` that does not parse is discarded, never the trace with it.
  The conformance driver installs no propagator.
- **Breaking:** the `"refused"` branch of a conformance step's `turnedAway` is
  a type of its one value, generated from Protocol's `ConformanceStep.json`,
  so no other text reads as it: `ConformanceStepBackendTurnedAway::Refused`
  holds a `ConformanceStepBackendTurnedAwayRefused`, where
  `ConformanceStepBackendTurnedAway::Text` held a `String`.
- A test counts at a gateway on a real socket what a session's ask of who
  its token is, and a read, send when the connection the `reqwest::Client`
  pooled is closed with no answer, and again on the next: each reaches the
  gateway twice, so the SDK's one resend is the only one and reqwest sends
  none beneath it (`TRANSPORT-CONTRACT.md` § Failures).
- The corpus walk holds every case of Protocol's conformance corpora to
  `ConformanceCase`, through the Required table (`required::read_as`), as
  the OCaml SDK's does.
- A service account's client secret form posts the grant the generated
  `ClientSecretFormGrantType::ClientCredentials` names, where it spelled
  `client_credentials` by hand.
- `XynologBrowser` follows what another context writes to its storage, as
  protocol#140 states it (`session/registry-cases.json`, `writtenElsewhere`):
  it holds the knowledge bases the storage holds; when the active one is
  removed elsewhere it makes the first left active, or none; when the active
  one's sign-in is deleted elsewhere its session ends and it stays active
  with none; and when a sign-in is stored elsewhere for the active one while
  it holds no session, it opens one. Another context's `activeKey`, and the
  sign-ins of knowledge bases not active, change nothing it holds. It
  followed only what is open and last viewed. What it does in answer runs on
  the runtime the browser was built in, whichever thread the storage tells
  of a change on.
- A kind of id's rule reads `\S` as the spec's ECMAScript does, every code
  point but ECMA-262's white space, as the table reads it and the other SDKs
  do: a `UserId` holds U+0085 and refuses U+FEFF, which Rust's
  `char::is_whitespace` read the other way about.
- `XynologBrowser::signed_in` reports an empty name believed as `""`, as the
  other SDKs do: `expected.name` is the label of the entry signed in to
  again, or the `expected_name` given, though it is empty, where an empty one
  was `None`.
- **Breaking:** a session's `errors()` is `Events<SessionSaid>`, a new enum
  of `Session(SessionError)` and `Transport(TransportError)`, where it was
  `Events<XynologError>`.
- **Breaking:** a delegated job's follower fails with a `DelegationFailure`,
  a new enum of `Job(JobError)`, `Bus(BusRequestError)` and
  `Transport(TransportError)`, where it failed with a `XynologError`:
  `Delegation<C>` is `Running<JobEvent<C>, DelegationFailure, C>`, and the
  mark and yield state units' `failure()` is
  `watch::Receiver<Option<DelegationFailure>>`. Its `code()` is the
  `DelegationFailureCode` that `XynologError::delegation_failure_code()`
  gave, which is gone. It becomes a `XynologError` by `?`.
- **Breaking:** `Running` names what it fails with: `Running<T, E, F = T>`,
  where it was `Running<T, F = T>` and failed with a `XynologError`. Gather's
  `annotation` and match's `search` are `Running<_, XynologError>`.
- **Breaking:** `Bus::request` and `bus::request` fail with a
  `RequestFailure`, a new enum of `Bus(BusRequestError)` and
  `Transport(TransportError)` whose `code()` is its `RequestFailureCode`,
  where they failed with a `XynologError`. It becomes a `XynologError` by
  `?`.
- A test matches every `RequestFailureCode` and `DelegationFailureCode` to
  the `RequestFailure` and `DelegationFailure` that carries it, one arm for
  each vocabulary with no other, so a vocabulary Protocol adds to either
  union fails the build.
- A test walks Protocol's conformance corpora (`sdk/wire`, `sdk/live` and
  `worker/cases`) with no gateway, as the Haskell, Kotlin, C#, Swift and
  OCaml tests do: every payload a frame states is read as every typed read of
  its channel reads it and written back as it was, and a recorded event's
  payload as its event's own. Which type each channel is read as is the
  generated `src/generated/channel_readers.rs`'s, from the registry. A
  failure whose code no client knows (`failure-codes.json`, `asked6`) is read
  with its code left out, as TypeScript and OCaml read it.
- **Breaking:** The testing kit builds no timing record of its own: a caller
  states it, as a real client and session take it. `TestClientOptions` and
  `TestSessionOptions` no longer implement `Default`:
  `TestClientOptions::new(timing)` is one over a client that keeps `timing`,
  `TestSessionOptions` holds the session's `transport_timing`, and
  `TestSessionOptions::new(client_timing, transport_timing)` is one with no
  knowledge base and no storage given. `ScriptedSessions::new` and
  `ScriptedSessions::answering` take the `ClientTiming` and the
  `TransportTiming` their sessions keep, after `random`.
- A request to an issuer, the gateway's question of who an agent is, and the
  read of a launcher's discovery document keep their deadline on the SDK's
  own timer, over the request and the read of its answer, and no longer
  hand it to reqwest. A timeout the caller's own `reqwest::Client` keeps
  (its `connect_timeout` or `read_timeout`) fails as that client's error,
  where it was reported as the SDK's deadline (`within 30000ms`).
- The generated docs read as their prose under rustdoc: a `<name>` in
  Protocol's text is escaped, where rustdoc took it for an unclosed HTML tag,
  and a bare URL is a link. `cargo doc` builds with `-D warnings`.
- **Breaking:** A claimed job whose params are not its job type's is
  never run: `MarkJobParams` for `mark`, `GenerationJobParams` for `yield`,
  with the dispatcher's `resourceId` and `schema` left out. `Claims` fails
  it at once with `job:fail`, as `Deterministic`, with "the params of a
  `<jobType>` job are not `<schema>`'s: " and the first fault as its error.
  It sends no `job:start`, hands the job to no one, and claims again
  (Protocol's WORKER-CONTRACT R3). A `yield` job's `annotation_id` is read
  from its `GenerationJobParams`, not from a `context` member by name.
- **Breaking:** `continued`, `continuing`, `active_trace` and
  `active_trace_id` are the SDK's own, in `xynolog::trace`, as Go's,
  Kotlin's and Python's are; `xynolog_telemetry` no longer has them.
  `bus_log::set_trace_id_provider` is gone: the bus log's `trace=` is the
  active span's trace without it. The `xynolog` crate depends on the
  OpenTelemetry API (`opentelemetry`, its traces only) for them.
  `FaultyTransport` emits each frame in the trace of the span it was sent
  from, as a wire transport does. The `job:fail` that `Claims` sends
  itself, for a job whose params are not its job type's, a job held when
  its worker stops, or one dropped unsettled, is sent in the trace the
  job's reply arrived in, as every message a job sends is (Protocol's
  WORKER-CONTRACT T1). It was sent in no trace.
- **Breaking:** a component schema whose value is a text, a number, bytes,
  a list or a map is a newtype, no longer a `type` alias of what it holds:
  `AccessToken`, `Binary`, `ContentFormat`, `CursorsPath`,
  `EnginesWithLimits`, `EphemeralEventId`, `HttpStatus`, `Image`, `KbDid`,
  `LastEventIds`, `PersistedEventId`, `ReplyEventId` and `RunInstance`. Each
  holds its value as its one public field (`AccessToken(text)`, `token.0`),
  is written and read as that value, and names its schema (`Schema`). Each is
  `Held` as its own schema, where `String` was held only as its kind and
  `u16` not at all: a `StoragePersister` of one, and `read_as`, hold a value
  to that schema, so an empty `AccessToken`, or an `HttpStatus` below 100, is
  an entry the cache never kept.
- **Breaking:** Every request waits the timing its caller stated. The eleven
  rows of the timing table a caller sets have no constant of their own:
  `timing::BUS_REQUEST_TIMEOUT`, `INVALIDATION_WINDOW`, `JOB_SILENCE`,
  `JOB_STATUS_POLL`, `EMIT_RETRY`, `HTTP_REQUEST_TIMEOUT`,
  `STREAM_OPEN_TIMEOUT`, `RECONNECT`, `LINGER`, `SEEN_EVENT_IDS_COUNT` and
  `LAZY_REMOVE` are gone, and `ClientTiming::default()` and
  `TransportTiming::default()` are their one value. Neither crate builds a
  default record: a census of their library source fails on one.
  - Each maker that makes a request takes the caller's record, and it is
    required. `oauth::discover_issuer`, `begin_authorization`,
    `complete_authorization`, `sign_in_with_device_grant`,
    `refresh_at_issuer`, `renew_kept` and `revoke_at_issuer`,
    `session::sign_in_device`, `sign_out` and `begin_sign_in`,
    `ServiceToken::new`, `AgentToken::sign_in` and
    `discovery::http_discovery` take a `&TransportTiming`;
    `session::describe_connection` and `complete_sign_in` take a
    `ClientTiming` and a `&TransportTiming`. `XynologSessionConfig` has a
    `transport_timing`. `ClientOptions` has no `Default`: a caller states its
    `timing` and its `cache_persistence`.
  - A caller's `http_request_timeout` now bounds every request Protocol says
    it bounds. Each request to the issuer (its discovery, every grant, a
    renewal, a revocation, the device grant), a service account's discovery
    and grant, an agent's "who a token is", a launcher's discovery document,
    and the resource metadata `discover_issuer` reads waited the table's 30 s
    whatever the caller set, and so did a kept session's renewals and a
    registry's revocations. `describe_connection`'s client waited the
    table's timing on both records; it waits the caller's.
  - A session's renewal that got no answer is tried again on the backoff
    that steps from its `transport_timing.reconnect`, where it stepped from
    the table's.
  - `Bus::new(transport, timing)` takes the client's `ClientTiming`, and
    `Bus::request(payload, within)` takes `within` as an `Option<Duration>`:
    with none it waits the bus's `bus_request_timeout`, as Protocol's
    `wire.request` does with its deadline left out. `client.wire()` is made
    with the client's timing, and a worker's claims use it, where they made a
    bus of their own. `bus::request` takes its deadline as before.
  - A request that got no answer says the deadline that applied, in
    milliseconds (`got no answer within 30000ms`), where it said the table's
    in whole seconds (`within 30s`), so a deadline under a second read
    `0s`. So does a launcher's discovery document that was not served
    (`the document was not served within 30000ms`). A response body whose read times out by the caller's own
    `reqwest::Client` says reqwest's words, not a deadline it did not have.
- **Breaking:** `Bus` is typed alone. `Bus::emit_on` and `Bus::frames_on`
  are gone: a channel named at run time is emitted on and read with the
  transport's own `emit` and `frames`. `Bus::request_of` is
  `bus::request(transport, operation, payload, within)`, over a transport,
  as Python's and Kotlin's untyped request is. Protocol's wire leaves these
  untyped members to the transport.
- `SearchState` is generated from Protocol's `client/types/SearchState.json`
  as `xynolog::types::SearchState<R>`, which reads as well as writes and
  refuses a member the schema does not state. `xynolog::state::SearchState`
  is gone. Its own census is gone.
- A frame's envelope is `types::Envelope`, the type of Protocol's
  `client/types/Envelope.json`, where it was `transport::Envelope`; its
  members are unchanged.
- **Breaking:** `Delivered` is generated from Protocol's
  `client/types/Delivered.json` as `xynolog::types::Delivered<P>`, of a
  payload, where `xynolog::bus::Delivered<C>` was of a channel; a typed read
  of `C` gives a `Delivered<C::Payload>`. Its `user_id` is a `UserId`, where
  it was the stamp's `String`, and a stamp that is no `UserId` is none. It
  reads as well as writes. Its own census is gone.
- **Breaking:** `CacheState` is generated from Protocol's
  `client/types/CacheState.json` as `xynolog::types::CacheState<V>`, where it
  was `xynolog::cache::CacheState<T>`. Its states hold what they hold by
  name: `Ready { value }` and `Failed { error }`, where they were
  `Ready(value)` and `Failed(error)`; `Pending` is unchanged. Its `ready`,
  `is_ready`, `map` and its equality, a failure equal only to itself, are as
  they were. Its census is gone.
- **Breaking:** `JobEvent` is generated from Protocol's
  `client/types/JobEvent.json` as `xynolog::types::JobEvent<C>`, where it was
  `xynolog::namespaces::JobEvent<C>`. Each event holds what it carries as
  `data`: `Created { data }`, `Progress { data }`, `Failed { data }`,
  `Complete { data }`, and `Refused { data }`, a `types::JobEventRefusedData`
  of its `channel`, `member` and `reason`. Its JSON is unchanged. Its census
  is gone.
- **Breaking:** `ContentTransport::get_binary_stream` and
  `BrowseNamespace::resource_representation_stream` give Protocol's
  `types::ResourceRepresentationStream`, whose `stream` is a
  `types::ByteStream`, where they gave `transport::ContentStream`, whose
  bytes were `bytes`. `ContentStream` is gone.
- **Breaking:** `SessionFromKept`'s `validate` is an `Option<bool>`. Left
  `None`, a session over a kept sign-in asks the gateway who its token is, as
  `option_defaults::KEPT_SIGN_IN_SESSION_FROM_KEPT_VALIDATE` says. A caller
  who set `validate: true` may leave it out; one who set `false` writes
  `Some(false)`.
- The sign-in store reads each entry with `required::read_as`, held to the
  Required table's `SignIn`, as every SDK does: an entry with a fault as
  Protocol's `SignIn` states it, such as an empty access token (an
  `AccessToken` is at least one character), is no sign-in.
- **Breaking:** `read_as` takes any `Held` type, as Go's `required.ReadAs`
  does: a type generated from a component schema, an id among them, a `Vec`
  of one, or a `String`, `bool`, `i64`, `u64` or `f64`. `StoragePersister`'s
  value is `Held`, and it holds each stored value to the table before it
  decodes it: one with a fault there, such as a null where its schema allows
  only a text, is an entry the cache never kept, where serde read the null
  as absent. A job's stored result is read as its verb's the same way.
- **Breaking:** a type is `Held` only when the Required table states its
  schema, as in Swift and Haskell: a type generated from a schema the table
  does not state, such as `RetryRules`, `ArchivistLayout` or `WorkerMessages`,
  is no longer `Held`, so `read_as` and a `StoragePersister` of one do not
  compile. They were `Held` as every `Schema` type was, and read as having no
  fault. `Recorded::Event` is `Held`, where it was a `Schema`.
- Two more reads are held to the Required table, as every SDK holds them.
  A key holder's report of its engines' limits is held to its result
  channel: one with a fault there, such as a null where `InferenceLimits`
  allows only a boolean, is a mistaken holder's, and its engines show no
  limits. The failure that tells the asker of a refused request why is held
  to its failure channel: one with a fault there is not sent.
- A map whose schema names its keys by a schema of their own is keyed by that
  schema's type: `InferenceSpec::providers` is a
  `BTreeMap<InferenceProvider, Provider>`, and
  `ServiceTelemetryTelemetry::sdk` is keyed by
  `ServiceTelemetryTelemetrySpansItemServicesItem`.
- Each `DiscoveryAbsentReason` variant says what it means, as
  `client/discovery-absent.json` says it.
- What browsing files, gathering a resource's context, searching for a match
  and a test session take for an option left out is generated from
  Protocol's `client/option-defaults.json`. The values are as they were.
- A frame's refusal is `types::FrameRefusal`, the type of Protocol's
  `client/types/FrameRefusal.json`, where it was `transport::FrameRefusal`.
  It says itself as before, and is `FrameRefusal::of` a frame as before.
- A value's first fault is `types::Fault`, the type of Protocol's
  `client/types/Fault.json`, which the SDK held privately. It says itself in
  every SDK's words (`Display`): "it has no `member`", "its `member` is
  malformed", or "it is malformed". `testing::schema_fault` gives a `Fault`,
  where it gave a `(String, FrameRefusalReason)`.
- What a worker says of itself and of its claims is the generated client
  types, in `xynolog::types` as Protocol states them: `ClaimRefusal`,
  `WorkerVitals` and its `WorkerActiveJob` (where `ActiveJob` was; its job's
  kind is `r#type`), `HeldJobStall`, `JobFailure` and `TraceCarrier`, where
  `claims` and `transport` declared their own. A vitals stamp is the RFC 3339
  `String` the wire carries, to the millisecond, where it was a `SystemTime`;
  a stall's `silent_for_ms` and `threshold_ms` are its milliseconds, where
  `silent_for` and `threshold` were `Duration`s.
- A held job keeps the `HeldJobRecord` its claim handed it, as `record()`,
  and its `job_id`, `job_type`, `resource_id`, `params`, `completed_units`,
  `unit_cursors`, `retry_count` and `max_retries` are the record's, generated
  from `client/surface.json` and typed as the record types them.
- `KbPlacement` names where a knowledge base's stack runs, in place of
  `DiscoveredKBPlacement`, `RootPlacement`, `KnowledgeBaseStatusPlacement`
  and `TargetKind`; `InferenceProvider` names an inference provider, in
  place of `EngineProvider`.
- A schema a `$ref` names at a place within a file is one type, named where
  that place is stated, wherever it is referred to: the Archivist layout's
  trees are all `ArchivistLayoutEventStreamTree`, every error vocabulary
  whose codes state only their docs is `ErrorsCodesJob`, the SDK's telemetry
  instruments are `ServiceTelemetryTelemetryMetricsItemInstrument`, and the
  rest. The type each reference was given of its own
  (`ArchivistLayoutViewTree`, `ErrorsCodesSession`, …) is gone.
- An upload is a `types::PutBinaryRequest`, the type of Protocol's
  `client/types/PutBinaryRequest.json`, where it was
  `transport::PutBinaryRequest`: its bytes are its `file`, a `types::Binary`,
  where they were `bytes`; `entity_types` is an `Option<Vec<String>>`, `None`
  when it is left out, where it was a `Vec` that was empty; and `generator` is
  an `Option<types::OneOrMoreAgents>`, where it was an
  `Option<serde_json::Value>`. `PutBinaryRequest::new` takes what it took.
  What an upload sends is as it was.
- A resource's bytes, read whole, are a `types::ResourceRepresentation`, the
  type of Protocol's `client/types/ResourceRepresentation.json`, where they
  were `transport::Content`: `browse.resource_representation` and
  `ContentTransport::get_binary` answer one, and its bytes are its `data`,
  where they were `bytes`.
- `BrowseNamespace::engines` is a `Cached<types::EnginesWithLimits>`, the type
  of Protocol's `client/types/EnginesWithLimits.json`, where it was of
  `namespaces::EngineWithLimits`: an engine's `engine` and `jobs` are its own
  fields, where they were its `entry`'s.
- A retry budget is `types::RetryBudget`, the type of Protocol's
  `client/RetryBudget.json`, where it was `retry::RetryPolicy`:
  `timing::REFRESH_RETRY` is one, `TransportTiming::emit_retry` is one, and
  `retry_with_backoff` takes one by reference. Its delays are whole
  milliseconds, `initial_delay_ms` and `max_delay_ms`, as Protocol states
  them, where they were `Duration`s, `initial_delay` and `max_delay`, and its
  `attempts` is a `u64`.
  `TransportTiming` is not `Copy`.
- `ResourceUpload::file` is a `types::Binary`, the type of Protocol's bytes
  held whole, which is a `bytes::Bytes`, the type the SDK's transport holds
  bytes as, where `file` was a `String`; `ResourceUpload::new` takes one.
- The keys a registry keeps what it keeps under, and the prefixes of the
  keys made per knowledge base, are generated from Protocol's
  `session/stored.json`, with the names and values they had
  (`xynolog::session::KNOWLEDGE_BASES_KEY`,
  `xynolog_http_transport::oauth::PENDING_AUTHORIZATION_KEY`, …).
- The version of a kept query's document is generated from
  `session/stored.json` too, where the cache module stated it.
- A union's variant for a schema it names is that schema's own name
  (`Job::JobPending`, `ConformanceStep::ConformanceBusFetch`,
  `Agent::AgentPerson`), as every SDK names it, where the prefix its members'
  names share was stripped (`Job::Pending`).
- A property that admits one integer or boolean is a type of that value
  alone (`DiscoveryDocumentVersion`, `JobDeclinedDeclined`), as Go declares
  it: it is written as that value, and a value stating another is refused
  where it was read. Its value is the type's `VALUE`
  (`DiscoveryDocumentVersion::VALUE`), and the struct's constructor states it
  (`ConformanceDriverLineAbandoned::new(id)`).
- A union is decoded as the one member that admits a value, by what each
  member's schema states, where one whose members do not each state one
  value of a property (`AnchoredTextAnswer`) was decoded as the first member
  that fit. A value that no member admits, but that one member names by its
  kind and the values it states, is refused for what is wrong with it as that
  member. Each union states what its members admit (`Job::MEMBERS`).
- A member that holds null where its schema does not allow null is refused
  as malformed, where it was read as absent.
- So is one in what the SDK reads beside a request's answer: a stored event's
  payload, the discovery document, the stored session and knowledge bases,
  tabs, and the job anchor. Each takes the way it already had for what does
  not read.
- `GetAnnotationsResponse::motivation` is an `Option<Motivation>`, where it
  was an `Option<Option<Motivation>>`, and carries Protocol's description of
  it. Protocol no longer allows it to be null: a null for it is refused as
  malformed.
- The smelter's and the weaver's health name how far they have followed the
  record as `FollowerFollowing`, the type Protocol states, in place of
  `SmelterHealthFollowing`, `WeaverHealthFollowing` and their `…Sweep` types.
- A schema of one integer, number or boolean is an alias of that type
  (`HttpStatus`).
- `OpenResource` is `xynolog::types::OpenResource`, the type Protocol states,
  in place of `xynolog::session::OpenResource`.
- **Breaking:** `browse.resources` takes an `Option` of the generated
  `BrowseResourcesRequest`, and `match.resources` an `Option` of
  `ResourceSearchFilters`, `None` for every resource. `ResourceFilters` is
  gone.
- **Breaking:** `gather.resource` takes an `Option` of the generated
  `GatherResourceOptions`, each member of which a caller may leave out, in
  place of `GatherResourceRequestOptions`, which no longer has a `Default`.
  `match.search` takes the resource, the reference, its context and an
  `Option` of the generated `MatchSearchOptions`, in place of a whole
  `MatchSearchRequest`. Both follow surface.json, and so does
  `gather.annotation`, which takes an `Option` of its
  `GatherAnnotationOptions`.
- **Breaking:** `job.poll_until_complete` takes an `Option` of the generated
  `JobPollOptions` in place of two durations, and its `on_status` is optional,
  an `Option<&mut (dyn FnMut(&JobStatusResponse) + Send)>`, where it was an
  `impl FnMut(&JobStatusResponse)` a caller always gave.
- **Breaking:** A client's namespaces are called through their traits, which
  the generator writes from Protocol's `client/surface.json` into
  `xynolog::prelude` (`BrowseNamespace`, `MarkNamespace`, …): a caller
  imports them (`use xynolog::prelude::*;`). A namespace's own type is the
  crate's, and has no public method beside its trait's: the names
  `namespaces::BrowseNamespace`, `namespaces::MarkNamespace`, … are gone, and
  so is `namespaces::stall_deadline`. Each method
  takes the parameters its row states, text and an id borrowed and any other
  value owned, so:
  - `frame.add_entity_types` takes a `Vec<String>`, where it took a
    `&[String]`;
  - `browse.click` takes its `anchor_rect` as an `Option<AnchorRect>`, where
    it was an `Option<&AnchorRect>`;
  - `mark.delegate` takes a `MarkJobParams`, where it took any
    `impl Into<MarkJobParams>`: a job's own parameters are given `.into()`;
  - `yield_.delegate` takes its `stall_deadline_ms` as an `Option<u64>` of
    milliseconds, where it was an `Option<Duration>`, and so does the yield
    state unit's `generate`.
- A delivered `Frame` holds the generated `BusFrame` as `bus_frame`, beside its
  `trace` and `stream_id`, in place of restating its members.
- A held yield job is anchored by its `GenerationJobParams`' focus.
- The conformance drivers write each line as a generated
  `ConformanceDriverLine` and each failure as a `ConformanceFailure`.
- A pending sign-in is `xynolog::types::PendingAuthorization`, the type
  Protocol states, in place of `oauth::PendingAuthorization`, and its issuer is
  `PendingAuthorizationIssuer` in place of `oauth::IssuerEndpoints`, which
  `discover_issuer`, `stored_session_of` and `sign_in_with_device_grant` take
  and give. `CoupledBookmarks::load` gives the generated `LastEventIds`.
- `xynolog::resume::is_place(scope, event_id)`, whether `LastEventIds` holds
  the id as the place reached in the scope, in place of
  `is_persisted_event_id(id)`. The stream and the places kept both ask it.
- A held job's `checkpoint` takes the generated `JobCheckpoint`, in place of
  its units and cursors: `checkpoint(checkpoint: JobCheckpoint)` where it was
  `checkpoint(completed_units: Vec<String>, unit_cursors:
  Option<BTreeMap<String, UnitCursor>>)`. Its `cancel` takes the generated
  `JobReached`: `cancel(reached: Option<JobReached>)` where it was
  `cancel(completed_units: Option<Vec<String>>, unit_cursors:
  Option<BTreeMap<String, UnitCursor>>)`. Both on `Held<V>` and `HeldJob`.
- The HTTP transport reads a frame's trace as `TraceCarrier` by the required
  table (`read_as`): one the table refuses, such as one whose tracestate is
  empty, is no trace, and is still taken off the payload.
- A default the service decides is no longer sent for it (protocol#109).
  `browse.resources` and `match.resources` send no `limit` of 100 and no
  `offset` of 0, `gather.annotation` no `contextWindow` of 2000, and
  `match.search` no `useSemanticScoring` of true, when the caller leaves them
  out: the service's own default applies. Options to `gather.annotation` that
  state nothing are not sent.
- `sign_in_store::System` is Protocol's `types::System`, and
  `System::of_this_build()` is `sign_in_store::this_system()`. `System::named`
  is gone: a system is read as the type's own serde.
- `roles`' constants are generated from `principals/roles.json`.
  `SERVICE_ROLE` and `WORKER_ROLE` are `XYNOLOG_SERVICE_ROLE` and
  `XYNOLOG_WORKER_ROLE`.
- `control::ControlSender` is `types::ControlSender`, the type of its schema.
- Discovery's types are the generated ones, in `xynolog::types` as Protocol
  states them, where `discovery` declared its own: `parse_discovery_document`
  gives `DiscoveryState` (`DiscoveryAbsent` or `DiscoveryManaged`), a
  `DiscoveryTransport` reads a `DiscoveryRead` (those two, or
  `DiscoveryUnchanged`, where it was `State` or `Unchanged`), and
  `subscribe_discovery` tells of each `DiscoveryDiff`. A `DiscoveryState` is
  a `DiscoveryRead` by `From`.
- `DiscoveryAbsentReason` is the generated client type, in `xynolog::types`,
  where `discovery` declared it from the table of reasons.
- An upload's `UploadProgressStarted` and `UploadProgressProgress` state
  `total_bytes` as an `Option<u64>`: a source of unstated length states none.
  Every upload today holds its bytes whole, and states its total.
- The timing a caller may set is two records generated from
  `client/timing.json`, `timing::ClientTiming` and `timing::TransportTiming`,
  each member named as its row is. `client::ClientTiming` is the first, whose
  `bus_request` is now `bus_request_timeout`. The second,
  `transport::TransportTiming` in `xynolog-http-transport`, replaces
  `transport::Timing`: `http_request` is now `http_request_timeout`,
  `stream_open` is `stream_open_timeout`, and `seen_event_ids` is
  `seen_event_ids_count`.
- A session over HTTP is built with that timing: `SessionFromKept` has the
  fields `client_timing` and `transport_timing`, `session::HttpSession` the
  field `transport_timing`, and `HttpSessionFactory::new` takes
  `client_timing` and `transport_timing` between its `http` and its `random`.
- `Cache::persisted` no longer takes `save_debounce`: it saves
  `timing::SAVE_DEBOUNCE` after its values last changed.
- `StoragePersister::new` no longer takes `max_bytes`: a document larger than
  `timing::MAX_STORED_BYTES_COUNT` loses the entries received longest ago,
  until it fits.
- Each rule of `retry` reads Protocol's `retry/rules.json`, which the crate
  carries as the generated `types::RetryRules`, where it restated the table's
  statuses and methods.
- `client_assertion::JWT_BEARER` and `LIFETIME_SECONDS` are generated from
  `session/client-assertion-cases.json`. Their values are unchanged.
- **Breaking:** `bus_log::bus_log` takes its op as the generated
  `bus_log::BusOp` (`BusOp::Emit`, `BusOp::Recv`, …), where it took a
  `&str`. A line is written from the table's `bus` in
  `service-telemetry/log-lines.json`: its head is the table's `line`, and
  each part (`bus_log::BusPart`) follows in the table's order, cut to the
  table's `characters`, where the head and the ` scope=`, ` cid=` and
  ` trace=` parts and their eight characters were typed by hand. The line
  `bus_lingered` writes takes its head from the table under `BusOp::Linger`.
- Protocol is pinned at protocol#134:
  - `types::RequestFailureCode` (a `BusRequestErrorCode` or a
    `TransportErrorCode`) is why a request failed, and
    `types::DelegationFailureCode` (one of those, or a `JobErrorCode`) is why
    a delegated job's follower ended without its result. Each has a variant
    per vocabulary, reads and writes as the code's text, and is `From` each
    vocabulary's code. `XynologError::request_failure_code` and
    `delegation_failure_code` read them from an error.
  - `retry::FOLLOW`, the table's `follow` rule, which `RETRY_RULES` holds, is
    asked about `RetryFacts`'s new `code`. `RetryRules` requires `follow`.
  - **Breaking:** a follower whose ask for its job's status fails asks again
    at its next `job_status_poll` only when `FOLLOW` names the code
    (`bus.timeout`, `bus.peer-unavailable`, `rate-limited`, `unavailable`).
    Any other failure ends `mark.delegate` and `yield_.delegate` with that
    bus or transport error, and the job is not cancelled. It used to ask
    again after any failure.
  - **Breaking:** `XynologBrowser::set_active_kb` and `sign_in` refuse an id
    the registry holds no entry of with `XynologError::UnknownKb`, an
    `errors::UnknownKbError` that names it (`kb_id`) and has no code, and
    change nothing it holds or keeps. `set_active_kb` used to store the id
    as the active one and build no session, and `sign_in` kept tokens for
    it.
  - **Breaking:** `XynologError` has the variant `UnknownKb`, so a match on
    it names one more, and `XynologError::code()` is gone: each variant that
    has a code carries it (`error.code`), and `request_failure_code()` and
    `delegation_failure_code()` read a request's and a follower's.
  - **Breaking:** `RetryFacts` has a `code` member, so a struct literal of it
    states one, and `RETRY_RULES` is an array of five.
  - **Breaking:** `types::BrowseFilesResponse` is gone, as it is from
    Protocol. `browse.files` returns `BrowseDirectoryResultResponse`, which
    now refuses a member its schema does not state.
  - **Breaking:** `BrowsePanelOpenEvent` carries an optional `anchor_rect`,
    and so no longer derives `Eq` and `Hash`.
  - **Breaking:** an upload's bytes are a `types::ByteSource`: `open`, which
    gives them from the first byte each time it is called, and `length`,
    stated when it is known. An opening is a `ByteStream`, the stream type a
    resource read as a stream is, so a caller's source reports a failed read
    as a `TransportError`. `types::byte_source_of` makes one of bytes held
    whole. `PutBinaryRequest.file` is one, with no form that still takes
    `Bytes`, so `PutBinaryRequest` no longer derives `PartialEq`, `Eq`, `Hash`
    or serde's traits. The HTTP content transport opens the source afresh for
    each sending, a retry and the resend after a renewed credential included,
    and releases each opening on success, on failure and on cancel. With no
    length it sends no `Content-Length`, the body goes chunked, and progress
    states no `total_bytes`. `testing::ContentCall`'s `PutBinary` is
    `{ request, bytes }`, the bytes the double read from the source, and it
    no longer derives `PartialEq`. The double fails a source as the HTTP
    transport does, with the same `TransportError`, keeps nothing and records
    no call of it, and releases what it opened.
  - **Breaking:** an upload's progress counts its source's bytes, never the
    multipart form around them. `total_bytes` is the source's length, and the
    last report is all of the source. An empty source reports its start and
    then a report of 0 bytes.
  - **Breaking:** a source that fails ends the upload, and it is not sent
    again. It fails if a read of it fails, or if it gives more or fewer bytes
    than the length it states, which the SDK checks itself. The upload ends
    with a `TransportError` with code `error`, no status, and a message that
    says the source failed, and it is reported on the error stream.
    `TransportError` has a new member, `cause`, which holds the source's own
    failure and is what `Error::source` gives, so a struct literal of
    `TransportError` states it too. It used to be sent once more and then
    fail `unavailable`. A failure of the network is unchanged.
  - **Breaking:** `xynolog_telemetry::content_put` takes the size as an
    `Option<u64>`, and `content.size_bytes` is recorded only when the source
    states a length. The bus log's `sizeBytes` is likewise left out then.
- Protocol is pinned at protocol#136:
  - **Breaking:** `types::ByteSource` is an enum of two kinds.
    `ByteSource::Held(std::path::PathBuf)` is a file the host holds, and
    `ByteSource::Produced { open, length }` is what the struct was. A struct
    literal of a source is `ByteSource::Produced { .. }`, and
    `types::byte_source_of` makes a produced one.
  - **Breaking:** the SDK opens a held file with tokio for each sending, and
    states the size it has when the upload begins as its length. A file
    that gives other than that size, because it grew or shrank while it was
    sent, fails as any source that gives other than its length does. A file that
    cannot be opened, measured or read fails the upload as `error`, with its
    `std::io::Error` as the cause, and it is not sent again. A file that
    opens and is not a regular file, a directory among them, cannot be
    opened as one, with no cause, on every platform alike. A file that
    cannot be opened fails before anything is sent: the upload reports
    `Started` with no `total_bytes`, in a `content.put` span with no
    `content.size_bytes`, then its failure, as the content double does too.
    What the SDK opened is closed when the sending ends, whether it
    succeeded, failed or was cancelled.
  - **Breaking:** `ByteSource::read` is gone. `ByteSource::open` is async, and
    gives an `Opened`: its `length` and its `bytes`, held to that length. The
    opening as the upload begins gives the upload's size, so `Started`, the
    bus log and `content.size_bytes` state a held file's size.
  - **Breaking:** `TransportError.cause` is an
    `Option<Arc<dyn std::error::Error + Send + Sync>>`. A produced source's
    failure downcasts to `TransportError`, and a held file's to
    `std::io::Error`. Two `TransportError`s are equal when every member is,
    with their causes the same failure (`Arc::ptr_eq`) or both absent.
- Protocol is pinned at protocol#137:
  - The bytes constructor is the free function `types::byte_source_of`,
    Protocol's `byteSource.byteSourceOf`, spelled as every SDK spells a
    function. It makes a produced source, its length stated. No release had
    another name for it.
  - One upload has one length. A held file states the size it has as the
    upload begins, which `Started` and every `Progress` report as its total.
    A sending that opens it at another size, as one sent again after a
    sending that went unanswered can, fails the upload as `error`, "the
    upload's source failed: it is N bytes, not the M it states", reported on
    the error stream and not sent again. No release sent a held file
    otherwise.
  - **Breaking:** `XynologBrowser::sign_out` and `remove_kb` refuse an id the
    registry holds no entry of and no sign-in is stored for, with
    `XynologError::UnknownKb` naming it, as activation does, and change
    nothing. A sign-in stored for an id with no entry, as another context's
    removal or a write cut short can leave one, is forgotten as any is: a
    sign-out deletes it and has the issuer told, and a removal deletes it.
    Both accepted every id.
- Protocol is pinned at protocol#142, which takes in protocol#138:
  - **Breaking:** `HeldJob::trace` and `Held::trace` give a `&TraceCarrier`,
    where they gave an `Option<&TraceCarrier>`. A job whose reply arrived in
    no trace is given a trace of its own, begun as the SDK reads the reply,
    which is no claim's and no other job's (WORKER-CONTRACT T1). The job
    never sends under no trace: what it sends from code in none is sent in
    its trace, and so are the `job:fail` `Claims` sends when its params are
    not its job type's and the one sent at a stop, which was the stopper's.
    What it sends from inside a span stays in that span. A worker runs a job
    in its trace with `xynolog::trace::continuing(Some(job.trace()), work)`.
  - A session over HTTP asks the gateway who the token it starts with is
    once more only when the ask got no answer at all, its connection failed
    or closed before any response, and the two are one ask. An ask answered
    with a status, a 503 among them, is not sent again: it sent a GET the
    gateway answered 503 a second time, as the transport's other reads are.
  - `XynologBrowser::remove_kb` has the issuer of every sign-in it forgets
    told, as `sign_out` does: in the background and best effort, at the
    stored sign-in's `revocationEndpoint`, only where it states one. An
    issuer that refuses or never answers changes nothing held or kept, and
    the removal never waits on it.
  - A live patch keeps the annotations list's `total`: an annotation the
    list lacks is appended and counted, and one it holds is replaced, its
    `total` unchanged. It appended without counting.
  - **Breaking:** `bus_log::bus_note(op, channel, note)` is gone. A frame
    delivered on a connection a handoff retired is written to the bus log a
    second time by `bus_log::bus_lingered(channel)`, with the generated
    table's `lingerNote`, where the note was typed by hand.
  - The corpus walk reads a payload a client turns away off the case's own
    `emit` step (`turnedAway`, on the generated `ConformanceStep`): one
    `refused` fails to decode, and one read `readWithout` members is read
    without exactly those. The walk's hand table of them is gone.
  - The worker conformance driver reads only the timing rows a worker case
    may override, the transport's and `ClaimOptions`' members, and a test
    holds that set to `client/timing.json`. It read the client's too.
- Protocol is pinned at protocol#148, which takes in protocol#143 to #147:
  - **Breaking:** a count is a `u64`, where it was an `f64`:
    `ListResourcesResponse`'s `total`, `offset` and `limit`, the `total` of
    `GetAnnotationsResponse`, `GetEventsResponse` and
    `GetAnnotationHistoryResponse`, `InferenceLimits`' `context_tokens` and
    `max_output_tokens`, and the `max_tokens` of `GenerationJobParams` and
    `GenerationJobRequest`. `GetAnnotationsResponse::new` and
    `InferenceLimits::new` take them so. A count is written as an integer
    (`2`, never `2.0`), and one with a fraction, or out of its schema's
    bounds (a page's `limit` of 0), is malformed. The types that hold them
    now derive `Eq` and `Hash`.
  - A frame sent under no trace is received in its `bus.recv:{channel}` span
    with no parent, never under the span active as it arrives, and is
    handed on in that span's trace when the span is recorded, so a claim's
    reply in no trace arrives in its own, sampled as the installed sampler
    says. A frame's trace is read, and the span's written, as W3C writes
    them, whatever propagator the process installed (`trace::received`,
    `trace::written`). A job whose reply arrived in no recorded span is
    given a fresh trace written unsampled (`-00`), its ids drawn from the
    system's random source, where it was written sampled; the SDK begins no
    span for it.
  - The corpus walk holds a member its channel's schema says is an integer
    to be written back as the integer the corpus states, never a float that
    equals it. It compared every number by its value alone.
  - **Breaking:** a held job is typed by its description, its params as its
    verb's schema read them when it was claimed, without the resource the
    dispatcher adds: `Held<MarkJobParams>` (`HeldMarkJob`) and
    `Held<GenerationJobParams>` (`HeldYieldJob`), each with
    `description()`. Whoever holds the job reads its params there, never
    decoding `params()` again. The verb markers `claims::Mark` and
    `claims::Yield` are gone.
- Protocol is pinned at protocol#149:
  - **Breaking:** a frame the HTTP transport, or `FaultyTransport`, publishes
    into the client's own bus is published in the trace it is delivered in
    to the transport's readers, so a subscriber of that bus is handed it as
    `Delivered::trace`: its recorded `bus.recv:{channel}` span's, else the
    one it carried, else none. A frame sent under no trace is handed on in
    its span's trace when the installed tracer records the span, and in
    none when no tracer is installed or the sampler drops it. It was
    published there in no trace, whatever it carried.
- The sign-in tests of a request the gateway holds unanswered run on a
  clock that moves only when the test moves it: the gateway says when it
  holds the request, which is pending a millisecond before its deadline and
  ended at it. They ran on a clock moved a quarter second for each real
  millisecond, and allowed two seconds of it past the deadline, which a
  loaded host could outrun. The surface test runs on a paused clock, so a
  wait for what is published ends only once nothing is left to run. The
  exactly-once test over the wire settles once the client has let go of
  every stream but its live one and an event written last to that one is
  delivered, where it waited for a quarter second in which nothing came,
  and the breadcrumb test waits for a frame on the new stream, not 100 ms.
  The test of an upload cancelled while its connection is stalled holds,
  at the gateway's stall, that the source was opened once and its opening
  is held, and that it is released once as the upload is cancelled.
- **Breaking:** every JSON text the SDK writes that holds a number of its
  own is written by `json_number::to_string`, each number in it as every
  Xynolog SDK writes one (protocol#153), where it was written by
  serde_json's own writer: a `StoragePersister`'s stored cache document, a
  bus log line's payload, an upload's `entityTypes` and `generator` fields,
  a conformance driver's output line, and the knowledge bases, open
  resources and pending sign-in a session stores. Each writes `0.000001`
  where serde_json wrote `1e-6`, `1e+21` where it wrote `1e21`, and `0`
  where it wrote `-0.0`. Every float it holds is written so, as an emit's
  are, one it carries without reading it among them: a stored cache's
  value whose open extension holds `1.0` is stored as `1`.
- **Breaking:** a NaN or an infinity is refused wherever the SDK writes
  JSON, as RFC 8785 refuses one (§ 3.2.2.3), where serde_json wrote it as
  `null`. A generated `number` member and a caller's own `f64` or `f32`, at
  any depth, are each refused: an emit's or a request's payload with the
  `TransportError` of code `error` that `bus::payload_of` gives a payload
  that does not serialize, `json_number::to_string` with its error, and a
  `StoragePersister`'s save with the error it is refused with. A
  `serde_json::Value` holds no such number, so a payload made of one is
  unchanged.
- **Breaking:** a cache that keeps its values writes each as its persister
  keeps it when it is put in, and keeps that text beside the value; a save
  is given the texts, so each value is written once. `CachePersister` has
  a required `written(key, value)`, the value as it is kept under the key,
  the error for one it cannot write, and `save` takes `HashMap<K, String>`,
  each value as `written` wrote it. `StoragePersister` writes a value with
  `json_number::to_string`, its members in the order its type states them,
  where they were sorted. `Cache::set` and `Cache::patch` return a
  `Result`, and refuse a value the persister cannot write with its error,
  leaving the cache as it was (a refused patch is not kept with the fetch
  in flight either): a value holding a NaN or an infinity, in a cache kept
  by a `StoragePersister`, is refused in the call that puts it in, where
  the debounced save stored the number as `null`. A fetch's answer the
  persister cannot write is the fetch's failure, and a value the
  persister cannot write when a cache is given it (`persisted`, or a
  client's `attach_persistence`) leaves the cache kept nowhere, told as a
  save it refused is.
- **Breaking:** a stored value that does not serialize is an error, where
  it was written as an empty text (or, for a sign-in store's entry, as
  `null`, and the stream's places were deleted): `StoredSession::written`
  returns a `serde_json::Result`, and `save_knowledge_bases`,
  `begin_authorization`'s pending sign-in, the browser session's open
  resources and last viewed resources, the stream's places, a renewal and a
  person's key kept in storage, and the sign-in store's `keep` and
  `renewed` each return the error, leaving what was stored as it was.
- **Breaking:** the sign-in store is written in the one layout every
  Xynolog SDK writes it in, the text Protocol states (protocol#160): each
  object's members sorted by key at every depth, by UTF-16 code unit as RFC
  8785 sorts them (§ 3.2.3), indented by two spaces, `"key": value`, each
  number as every SDK writes one, and a newline at the end. Its keys were
  sorted by code point, which puts a key past U+FFFF after one of
  U+E000–U+FFFF, and its numbers, which only a member it carries without
  reading holds, were serde_json's: `1.0` is written `1`, `-0.0` `0` and
  `1e21` `1e+21`. The store's tests run Protocol's `layout` table: the text
  written for each document, and each file the store never writes over.
- A read of the sign-in store fails on a file that is no document, one that
  holds a number no double holds (`1e400`) anywhere among them, as Protocol
  now states (protocol#168); the store's read refused it already, and its
  tests check that each `layout` row it never writes over is not read
  either. Forgetting a stack held as JSON `null` removes it, as before.
- **Breaking:** a number a payload carries without reading it, as an open
  extension carries a member it does not name, is written by the rule a
  `number` member is (protocol#154, Protocol's `json/number-cases.json`)
  when serde_json holds it as an integer too: one past 2^53 in magnitude is
  written as the double nearest it, `9007199254740993` as
  `9007199254740992` and `18446744073709551615` as `18446744073709552000`,
  where its digits were written as they were read. One of 2^53 or less is
  written as its digits, as before. `json_number::to_string` writes every
  JSON text the SDK writes so, an emit's body, a stored cache and the
  sign-in store among them. A payload is a JSON value by the time it is
  written, where a generated `integer` member and a carried integer are
  one, so the rule reaches both: every `integer` schema of Protocol's
  bounds its member at 2^53 - 1 above, and one within its bounds keeps its
  digits, but for a member whose schema states no minimum, below -2^53.
- **Breaking:** a signal returns the refusal of a payload that cannot be
  written, in the caller's own call, as Protocol's `client/surface.json`
  states a call fails (protocol#155), where it published nothing and
  returned nothing.
  `browse.click`, `browse.open_resource`, `browse.resource_viewed`,
  `mark.request`, `mark.submit`, `mark.report_delete_error`,
  `bind.initiate`, `bind.report_body_error`, `match_.request_search`,
  `yield_.clone`, `beckon.hover` and `beckon.sparkle` each return
  `Result<(), XynologError>`: the `TransportError` of code `error` that
  `bus::payload_of` gives a payload holding a NaN or an infinity, and then
  nothing is published or sent. A report over the wire
  (`browse.resource_viewed`) that is written and then not sent is still
  said on the transport's failure stream.

## 0.8.1

### Added

- The crates declare `rust-version = "1.89"`, the oldest Rust that builds
  them, which Cargo's MSRV-aware resolver reads.

### Changed

- docs.rs documents `xynolog` and `xynolog-http-transport` with every
  feature, and labels each feature-gated item with the feature it needs.
- Each crate's README reads as its crates.io page: what the crate is, how to
  install it (`cargo add`, whose requirement takes releases up to the next
  minor), and, for `xynolog`, a first program before connecting and the
  eight verbs. How the crates' own READMEs are held to their tests moved to
  the repository's CONTRIBUTING.md, which each README's last line links to.
- Each crate's README links to the repository's files at the release's tag,
  so its links resolve on crates.io and show the files as of the release.
- Each crate's coverage badge reads that crate: `make test-rust` measures
  the tests under `cargo llvm-cov`, and CI uploads the report to Codecov.
  The Rust README no longer lists the crates the Rust services share, which
  images holds.
